#!/usr/bin/env python3
"""Builds catalog/winget-library.tsv: every package in the WinGet community source.

The curated catalog (catalog/winget.json) is the hand-picked list Wingetter
shows by default. The library is the rest of WinGet, the same packages sites
like winget.run list, so people can find and queue any of them from the app.

How it works:
  1. Reads the community source index (source2.msix from winget's CDN, or a
     copy passed with --index). That gives every package ID, name and tags.
  2. For each package, reads its newest manifest from the same CDN the winget
     client uses (versionData.mszyml, then the merged manifest). That adds the
     publisher, homepage, short description and tags.
  3. Picks a category from the tags, name and description, and a publisher
     domain for the icon (the one in catalog/icons.zip when there is one).
  4. Writes one tab-separated line per package, sorted by ID.

Manifests are cached per package under --cache-dir and keyed by the index's
hash for that package, so a rerun only fetches packages that changed. A
package whose manifest can't be fetched still gets a line from the index.

Needs Python 3.10+ and PyYAML (pip install pyyaml). Run it from anywhere:
  py -3 tools/build_winget_library.py
then tools\\Sync-LauncherManifest.ps1 so the launcher pins the new hash.
"""

import argparse
import concurrent.futures
import json
import os
import re
import sqlite3
import sys
import tempfile
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
import zipfile
import zlib

try:
    import yaml
except ImportError:  # pragma: no cover - reported to the person running it
    sys.exit("PyYAML is required: py -3 -m pip install pyyaml")

# The base loader keeps every scalar a string. The safe loader reads YAML 1.1
# types, so a publisher named 0x192 came back as the number 402.
LOADER = getattr(yaml, "CBaseLoader", yaml.BaseLoader)
CACHE_VERSION = 2
CDN = "https://cdn.winget.microsoft.com/cache/"
USER_AGENT = "Wingetter-library-build"
REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
COLUMNS = ["id", "name", "publisher", "category", "domain", "curated", "tags", "description"]

# Hosts that serve many unrelated projects. Their favicon is the host's own
# logo, so packages that only name one of them get a letter icon instead.
SHARED_HOSTS = {
    "github.com", "gitlab.com", "bitbucket.org", "codeberg.org", "sourceforge.net", "sf.net",
    "apps.microsoft.com", "microsoft.com/store", "pypi.org", "npmjs.com", "www.npmjs.com", "crates.io",
    "marketplace.visualstudio.com", "play.google.com", "itch.io", "store.steampowered.com",
    "gitee.com", "github.io", "gitlab.io", "sourceforge.io", "blogspot.com", "wordpress.com",
    "google.com/site", "sites.google.com", "notion.site", "netlify.app", "vercel.app", "pages.dev",
}
SECOND_LEVEL = {"co", "com", "org", "net", "ac", "gov", "edu", "or", "ne", "go"}

# Category rules. Each word or phrase found in a package's tags counts 3,
# in its name 2 and in its short description 1. The best score wins, and a
# package with no hits goes to Other. Curated apps keep their own category.
CATEGORY_WORDS = {
    "Web Browsers": ["browser", "web browser", "webbrowser", "web-browser"],
    "Messaging & Email": ["chat", "messenger", "messaging", "instant messaging", "email", "e-mail", "mail client",
                          "irc", "xmpp", "matrix", "voip", "sip", "video call", "conferencing", "telegram", "discord"],
    "Media Players": ["media player", "video player", "player", "iptv", "media center", "media server", "dlna", "streaming"],
    "Music & Audio": ["music", "audio", "podcast", "mp3", "flac", "radio", "lyrics", "tagger", "spotify", "sound"],
    "Video Tools": ["video", "video editor", "transcode", "transcoder", "encoder", "ffmpeg", "subtitle", "subtitles",
                    "youtube", "codec", "mkv", "converter video"],
    "Imaging & Design": ["image", "images", "photo", "photos", "photography", "graphics", "drawing", "paint", "design",
                         "svg", "vector", "raster", "icon", "icons", "color picker", "font", "fonts", "illustration", "image viewer"],
    "Screenshot & Recording": ["screenshot", "screen capture", "screen recorder", "screen recording", "capture", "recorder", "gif"],
    "Documents & Office": ["office", "spreadsheet", "word processor", "docx", "xlsx", "presentation", "document", "documents",
                           "latex", "typesetting", "writer", "writing"],
    "PDF & E-Books": ["pdf", "ebook", "e-book", "epub", "ebook reader", "comic", "comics", "kindle", "manga"],
    "Note-Taking": ["note", "notes", "note-taking", "notetaking", "notebook", "journal", "wiki", "knowledge base",
                    "knowledge management", "outliner", "zettelkasten", "markdown"],
    "Cloud Storage": ["cloud storage", "file hosting", "webdav", "nextcloud", "owncloud", "dropbox", "onedrive", "google drive"],
    "Compression": ["zip", "archive", "archiver", "archives", "compression", "compress", "decompress", "7z", "7-zip", "rar", "tar", "extract"],
    "File Management": ["file manager", "file explorer", "file", "files", "rename", "renamer", "duplicate", "duplicates",
                        "file search", "disk usage", "folder", "folders", "copy", "explorer"],
    "Security": ["security", "antivirus", "anti-virus", "malware", "anti-malware", "firewall", "forensics", "pentest",
                 "penetration testing", "vulnerability", "threat", "sandbox", "hacking", "reverse engineering"],
    "Passwords & Encryption": ["password", "passwords", "password manager", "encryption", "encrypt", "gpg", "pgp",
                               "keepass", "2fa", "otp", "authenticator", "two-factor", "secrets"],
    "VPN & Privacy": ["vpn", "privacy", "proxy", "tor", "wireguard", "openvpn", "anonymity", "ad blocker", "adblock",
                      "anonymous", "censorship"],
    "Networking & Remote": ["network", "networking", "remote desktop", "remote access", "remote", "rdp", "vnc", "ftp",
                            "sftp", "download manager", "downloader", "torrent", "bittorrent", "p2p", "wifi", "wi-fi",
                            "lan", "dns", "ip", "packet", "wireshark", "port scanner", "http client"],
    "Code Editors & IDEs": ["ide", "code editor", "text editor", "editor", "vim", "neovim", "emacs", "notepad",
                            "integrated development environment", "jetbrains"],
    "Developer Tools": ["developer", "developers", "development", "git", "debugger", "debug", "api", "rest", "json",
                        "regex", "diff", "merge", "compiler", "build", "lint", "linter", "formatter", "testing",
                        "profiler", "devtools", "version control", "vcs", "hex editor", "programming", "code"],
    "Cloud & DevOps": ["devops", "kubernetes", "k8s", "docker", "container", "containers", "aws", "azure", "gcp",
                       "terraform", "helm", "ci", "cd", "infrastructure", "ansible", "serverless", "deployment", "cloud"],
    "Terminals & Shells": ["terminal", "shell", "console", "powershell", "bash", "zsh", "prompt", "terminal emulator", "tmux", "ssh"],
    "CLI Tools": ["cli", "command-line", "command line", "commandline", "tui", "cli tool"],
    "Runtimes & SDKs": ["runtime", "sdk", "jdk", "jre", "java", "dotnet", ".net", "python", "nodejs", "node.js", "ruby",
                        "golang", "rust", "php", "perl", "lua", "interpreter", "framework", "programming language",
                        "toolchain", "openjdk"],
    "VC++ Redistributables": ["redistributable", "vcredist", "visual c++ redistributable"],
    "System Utilities": ["system", "utility", "utilities", "tweak", "tweaks", "tweaker", "cleaner", "cleanup",
                         "uninstaller", "startup", "registry", "process", "task manager", "windows", "service",
                         "clipboard", "launcher", "hotkey", "hotkeys", "automation", "macro", "keyboard", "productivity tool"],
    "Hardware & Diagnostics": ["hardware", "diagnostics", "diagnostic", "monitoring", "sensor", "temperature", "cpu",
                               "gpu", "benchmark", "driver", "drivers", "disk", "ssd", "hdd", "bios", "firmware",
                               "rgb", "fan", "overclock", "overclocking", "memory", "usb", "bluetooth", "printer", "mouse"],
    "Virtualization": ["virtualization", "virtual machine", "virtual machines", "vm", "hypervisor", "vmware",
                       "virtualbox", "qemu", "wsl", "hyper-v"],
    "Gaming": ["game", "games", "gaming", "steam", "game launcher", "mod", "mods", "modding", "minecraft",
               "controller", "gamepad", "esports", "mod manager"],
    "AI & LLM Tools": ["ai", "llm", "llms", "gpt", "chatgpt", "openai", "ollama", "machine learning", "artificial intelligence",
                       "stable diffusion", "copilot", "chatbot", "neural", "deep learning", "gemini", "claude", "local ai"],
    "Audio Production": ["daw", "digital audio workstation", "vst", "synthesizer", "synth", "midi", "mixing",
                         "mastering", "audio editor", "sampler", "asio", "guitar", "audio plugin"],
    "3D Printing & CAD": ["3d", "cad", "3d printing", "3d-printing", "slicer", "stl", "cnc", "3d modeling",
                          "3d modelling", "mesh", "gcode", "g-code", "pcb", "electronics", "engineering"],
    "Desktop Customization": ["wallpaper", "wallpapers", "theme", "themes", "taskbar", "desktop", "customization",
                              "customize", "start menu", "dock", "widget", "widgets", "rainmeter", "cursor", "skin"],
    "Backup & Sync": ["backup", "backups", "sync", "synchronization", "synchronize", "restore", "snapshot", "clone",
                      "disk imaging", "rsync", "mirror"],
    "Database Tools": ["database", "databases", "sql", "mysql", "postgres", "postgresql", "sqlite", "mongodb", "redis",
                       "nosql", "dbms", "db"],
    "Emulators": ["emulator", "emulators", "emulation", "nintendo", "playstation", "retro", "rom", "roms", "arcade",
                  "mame", "dosbox", "retro gaming"],
    "Science & Education": ["science", "scientific", "math", "mathematics", "education", "educational", "learning",
                            "statistics", "astronomy", "chemistry", "physics", "biology", "research", "gis", "maps",
                            "map", "geography", "flashcards", "typing", "calculator", "language learning"],
    "Productivity": ["productivity", "todo", "to-do", "task", "tasks", "calendar", "time tracking", "time tracker",
                     "timer", "pomodoro", "planner", "project management", "kanban", "reminder", "organizer",
                     "crm", "accounting", "finance", "invoice", "budget"],
    "Package Managers": ["package manager", "package-manager", "winget", "chocolatey", "scoop", "package management"],
}


def normalize_words(text):
    return " " + re.sub(r"[^a-z0-9.+#]+", " ", (text or "").lower()).strip() + " "


def score_categories(tags, name, description):
    tag_text = normalize_words(" ".join(tags) + " " + " ".join(t.replace("-", " ") for t in tags))
    name_text = normalize_words(name)
    desc_text = normalize_words(description)
    best, best_score = "Other", 0
    for category, words in CATEGORY_WORDS.items():
        score = 0
        for word in words:
            needle = normalize_words(word)
            if needle in tag_text:
                score += 3
            if needle in name_text:
                score += 2
            if needle in desc_text:
                score += 1
        if score > best_score:
            best, best_score = category, score
    return best


def clean(text, limit=0):
    value = re.sub(r"\s+", " ", str(text or "")).strip()
    if limit and len(value) > limit:
        cut = value[:limit].rsplit(" ", 1)[0].rstrip(",.;:")
        value = cut + "..."
    return value


def http_get(url, attempts=3, timeout=25):
    last = None
    for attempt in range(attempts):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(request, timeout=timeout) as response:
                return response.read()
        except urllib.error.HTTPError as error:
            if error.code in (403, 404):
                raise
            last = error
        except (urllib.error.URLError, TimeoutError, ConnectionError, OSError) as error:
            last = error
        time.sleep(1.5 * (attempt + 1))
    raise last


def first_mszip_block(data):
    """Inflates the first block of a versionData.mszyml. The newest version is
    listed first, so it's always in that block."""
    if len(data) < 30 or data[28:30] != b"CK":
        start = data.find(b"CK")
        if start < 0:
            raise ValueError("not an MSZIP file")
    else:
        start = 28
    inflater = zlib.decompressobj(-15)
    return inflater.decompress(data[start + 2:]) + inflater.flush()


def registrable(host):
    labels = host.split(".")
    if len(labels) >= 3 and labels[-2] in SECOND_LEVEL and len(labels[-1]) == 2:
        return ".".join(labels[-3:])
    return ".".join(labels[-2:])


def pick_domain(urls, pack_domains):
    for url in urls:
        match = re.match(r"^[a-z][a-z0-9+.-]*://([^/:?#]+)(/[^?#]*)?", (url or "").strip(), re.I)
        if not match:
            continue
        host = match.group(1).lower().rstrip(".")
        if host.startswith("www."):
            host = host[4:]
        path = (match.group(2) or "").lower()
        if host in SHARED_HOSTS or registrable(host) in SHARED_HOSTS or (host + path[:6]) in SHARED_HOSTS:
            continue
        if not re.match(r"^[a-z0-9][a-z0-9.-]*\.[a-z]{2,}$", host):
            continue
        base = registrable(host)
        for candidate in (host, base):
            if candidate in pack_domains:
                return candidate
        return base
    return ""


def manifest_fields(manifest):
    """Pulls the fields the library needs from a merged manifest, preferring
    its en-US localization when the default locale is another language."""
    fields = {key: manifest.get(key) for key in ("PackageName", "Publisher", "PublisherUrl", "PackageUrl", "ShortDescription", "Tags", "Moniker")}
    if not str(manifest.get("PackageLocale", "en-US")).lower().startswith("en"):
        for localization in manifest.get("Localization") or []:
            if str(localization.get("PackageLocale", "")).lower().startswith("en"):
                for key in ("PackageName", "Publisher", "ShortDescription", "Tags"):
                    if localization.get(key):
                        fields[key] = localization[key]
                break
    tags = fields.get("Tags") or []
    if not isinstance(tags, list):
        tags = [tags]
    fields["Tags"] = [clean(t).lower() for t in tags if clean(t)]
    for key in ("PackageName", "Publisher", "PublisherUrl", "PackageUrl", "ShortDescription", "Moniker"):
        fields[key] = clean(fields.get(key))
    return fields


class Fetcher:
    def __init__(self, cache_dir):
        self.cache_dir = cache_dir
        self.lock = threading.Lock()
        self.fetched = 0
        self.cached = 0
        self.failed = []

    def cache_path(self, package_id):
        safe = re.sub(r"[^A-Za-z0-9._-]", "_", package_id)
        return os.path.join(self.cache_dir, safe + ".json")

    def get(self, package_id, hash8):
        path = self.cache_path(package_id)
        try:
            with open(path, encoding="utf-8") as handle:
                cached = json.load(handle)
            if cached.get("hash8") == hash8 and cached.get("v") == CACHE_VERSION:
                with self.lock:
                    self.cached += 1
                return cached["fields"]
        except (OSError, ValueError, KeyError):
            pass
        try:
            quoted_id = urllib.parse.quote(package_id, safe="")
            version_data = first_mszip_block(http_get(f"{CDN}packages/{quoted_id}/{hash8}/versionData.mszyml")).decode("utf-8", "replace")
            relatives = re.findall(r"^\s*rP:\s*(\S+)", version_data, re.M)
            if not relatives:
                raise ValueError("versionData has no manifest path")
            # Newest first. A version that was pulled from the CDN 404s, so the
            # next one down is tried.
            manifest, last_error = None, None
            for relative in relatives[:4]:
                try:
                    body = http_get(CDN + urllib.parse.quote(relative, safe="/"))
                except urllib.error.HTTPError as error:
                    last_error = error
                    continue
                manifest = yaml.load(body.decode("utf-8-sig", "replace"), Loader=LOADER)
                break
            if manifest is None:
                raise last_error
            if not isinstance(manifest, dict):
                raise ValueError("manifest is not a mapping")
            fields = manifest_fields(manifest)
        except Exception as error:  # one bad package never stops the build
            with self.lock:
                self.failed.append(f"{package_id}: {error}")
            return None
        temp = path + ".tmp"
        with open(temp, "w", encoding="utf-8", newline="\n") as handle:
            json.dump({"v": CACHE_VERSION, "hash8": hash8, "fields": fields}, handle, ensure_ascii=False)
        os.replace(temp, path)
        with self.lock:
            self.fetched += 1
        return fields


def load_index(index_arg, cache_dir):
    if index_arg and index_arg.lower().endswith(".db"):
        return index_arg
    package_path = index_arg
    if not package_path:
        package_path = os.path.join(cache_dir, "source2.msix")
        print("Downloading the WinGet community source index...", flush=True)
        data = http_get(CDN + "source2.msix", timeout=120)
        with open(package_path, "wb") as handle:
            handle.write(data)
    database_path = os.path.join(cache_dir, "index.db")
    with zipfile.ZipFile(package_path) as archive:
        with archive.open("Public/index.db") as source, open(database_path, "wb") as target:
            target.write(source.read())
    return database_path


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--index", help="source2.msix or index.db to read instead of downloading one")
    parser.add_argument("--catalog", default=os.path.join(REPO, "catalog", "winget.json"))
    parser.add_argument("--icons", default=os.path.join(REPO, "catalog", "icons.zip"))
    parser.add_argument("--output", default=os.path.join(REPO, "catalog", "winget-library.tsv"))
    parser.add_argument("--cache-dir", default=os.path.join(tempfile.gettempdir(), "wingetter-library-cache"))
    parser.add_argument("--workers", type=int, default=12)
    parser.add_argument("--limit", type=int, default=0, help="only the first N packages (for a quick test)")
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    manifest_dir = os.path.join(args.cache_dir, "manifests")
    os.makedirs(manifest_dir, exist_ok=True)
    database = sqlite3.connect(load_index(args.index, args.cache_dir))
    index_version = ""
    for key, value in database.execute("select name, value from metadata"):
        if key.lower() in ("lastwritetime", "majorversion", "minorversion"):
            index_version += f"{key}={value} "
    packages = database.execute("select rowid, id, name, hash from packages order by id collate nocase").fetchall()
    tags_by_row = {}
    for rowid, tag in database.execute("select m.package, t.tag from tags2_map m join tags2 t on t.rowid = m.tag"):
        tags_by_row.setdefault(rowid, []).append(tag)
    if args.limit:
        packages = packages[: args.limit]

    with open(args.catalog, encoding="utf-8") as handle:
        catalog = json.load(handle)
    curated = {}
    for category in catalog["categories"]:
        for app in category["apps"]:
            curated[app["wingetId"].lower()] = (category["name"], app["name"], app.get("iconDomain", ""))
    with zipfile.ZipFile(args.icons) as archive:
        pack_domains = {name[:-4] for name in archive.namelist() if name.endswith(".png")}

    fetcher = Fetcher(manifest_dir)
    started = time.time()
    results = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
        futures = {pool.submit(fetcher.get, package_id, (hash_bytes or b"").hex()[:8]): package_id for _, package_id, _, hash_bytes in packages}
        for done, future in enumerate(concurrent.futures.as_completed(futures), 1):
            results[futures[future]] = future.result()
            if done % 1000 == 0:
                print(f"  {done} of {len(packages)} ({int(time.time() - started)} s)", flush=True)

    lines = ["\t".join(COLUMNS)]
    seen = set()
    category_counts = {}
    for rowid, package_id, index_name, _ in packages:
        if package_id.lower() in seen:
            continue
        seen.add(package_id.lower())
        fields = results.get(package_id) or {}
        tags = fields.get("Tags") or [clean(t).lower() for t in tags_by_row.get(rowid, [])]
        name = clean(fields.get("PackageName") or index_name)
        description = clean(fields.get("ShortDescription"), 160)
        if package_id.lower() in curated:
            # WinGet's own name is shown, so searches rank it like any other
            # package. The catalog's shorter name ("VS Code") stays searchable
            # as a tag.
            category, curated_name, domain = curated[package_id.lower()]
            is_curated = "1"
            if curated_name.lower() != name.lower() and curated_name.lower() not in tags:
                tags = [curated_name.lower()] + tags
        else:
            category = score_categories(tags, name, description)
            domain = pick_domain([fields.get("PackageUrl"), fields.get("PublisherUrl")], pack_domains)
            is_curated = ""
        category_counts[category] = category_counts.get(category, 0) + 1
        row = [package_id, name, clean(fields.get("Publisher")), category, domain, is_curated, clean(" ".join(tags), 200), description]
        lines.append("\t".join(value.replace("\t", " ") for value in row))

    header = f"# Wingetter WinGet library: every package in the WinGet community source ({len(lines) - 1} packages). Built by tools/build_winget_library.py from index {index_version.strip()}."
    with open(args.output, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(header + "\n" + "\n".join(lines) + "\n")

    print(f"Library: {len(lines) - 1} packages ({len(curated)} curated), {fetcher.fetched} manifests fetched, {fetcher.cached} cached, {len(fetcher.failed)} failed, {int(time.time() - started)} s.")
    print(f"Wrote {args.output} ({os.path.getsize(args.output) // 1024} KB).")
    for category, count in sorted(category_counts.items(), key=lambda item: -item[1]):
        print(f"  {category}: {count}")
    if fetcher.failed:
        print(f"Packages listed from the index only (manifest not fetched): {len(fetcher.failed)}")
        for line in fetcher.failed[:25]:
            print(f"  {line}")


if __name__ == "__main__":
    main()
