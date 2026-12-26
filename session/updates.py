#!/usr/bin/env python3
"""Looks for updates, without root and without changing anything. Answers in JSON.
updates.py check [--auto]   goes online and writes ~/.cache/avela/updates.json. --auto: only when the last look is long ago and the connection is not paid by amount
updates.py refresh          the same file again without going online: what was installed meanwhile disappears
updates.py state            what this computer can do, the last updates, whether a restart is due
updates.py flatpak          installs the updates of the Flatpak programs, as you
AVELA_ROOT=folder reads the files of the system from that folder, for tests.
"""
import datetime, fcntl, glob, html, json, os, re, shutil, subprocess, sys, time, urllib.parse, urllib.request, xml.etree.ElementTree as ET

R = os.environ.get("AVELA_ROOT", "")
CACHE = os.path.expanduser("~/.cache/avela"); FILE = CACHE + "/updates.json"; BASE = CACHE + "/updates-db"
AUR = os.environ.get("AVELA_AUR", "https://aur.archlinux.org/rpc/v5/info")
NEWS = os.environ.get("AVELA_NEWS", "https://archlinux.org/feeds/news/")
lang = next((os.environ[k] for k in ("LC_ALL", "LC_MESSAGES", "LANG") if os.environ.get(k)), "").split(".")[0]
KERNEL = re.compile(r"linux(-(lts|zen|hardened|rt|rt-lts|cachyos[a-z0-9-]*))?$")
GRAPHICS = re.compile(r"(lib32-)?(nvidia.*|mesa|vulkan-(radeon|intel|nouveau))$|linux-.*nvidia.*$")
KDE = re.compile(r"(plasma-(desktop|workspace)|kwin)$")
CORE = re.compile(r"(glibc|systemd|systemd-libs|dbus|dbus-broker|linux-firmware.*|(amd|intel)-ucode|wayland|qt6-base)$")
EFFECT = re.compile(r"kwin-effects?-.*")      # built for one version of KWin


def read(p, last=0):
    try:
        with open(p, "rb") as f:
            if last: f.seek(max(0, os.fstat(f.fileno()).st_size - last))
            return f.read().decode(errors="replace")
    except OSError: return ""


def run(*args, wait=60, **env):
    """(exit code, output); a program that is missing or hangs counts as failed"""
    try: r = subprocess.run(args, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=wait, text=True, errors="replace", env={**os.environ, "LC_ALL": "C.UTF-8", **env}, start_new_session=True)
    except (OSError, subprocess.TimeoutExpired): return -1, ""
    return r.returncode, r.stdout


def kept():
    try: d = json.loads(read(FILE))
    except ValueError: d = {}
    return d if isinstance(d, dict) else {}


def keep(d):
    with open(FILE + ".new", "w") as f: json.dump(d, f)
    os.replace(FILE + ".new", FILE)


# ---- what is waiting
def kind(name): return "kernel" if KERNEL.match(name) else "graphics" if GRAPHICS.match(name) else "kde" if KDE.match(name) else "core" if CORE.match(name) else ""


def entry(files):
    """the name and icon a program has in the menu"""
    for f in sorted(files, key=len):
        t = read(R + f).split("\n[Desktop Action")[0]
        get = lambda k: (re.search(r"^%s\s*=\s*(.+)$" % re.escape(k), t, re.M) or ["", ""])[1].strip()
        if get("Type") != "Application" or "true" in (get("NoDisplay"), get("Hidden")): continue
        title = get("Name[%s]" % lang) or get("Name[%s]" % lang.split("_")[0]) or get("Name")
        if title: return title[:80], get("Icon")[:200]
    return "", ""


def packages(online):
    """None when looking failed, otherwise the list; important ones first, then programs you can see, then the parts behind them"""
    code, out = run("checkupdates", "--nocolor", *([] if online else ["--nosync"]), wait=300, CHECKUPDATES_DB=BASE)
    if code not in (0, 2): return None
    found = {m[1]: dict(name=m[1], old=m[2], new=m[3], size=0) for m in re.finditer(r"^(\S+) (\S+) -> (\S+)$", out, re.M)}
    if not found: return []
    # with the new parts they bring along, and what is still to be loaded of each
    for m in re.finditer(r"^(\S+) (\S+) (\d+)$", run("pacman", "-Sup", "--dbpath", BASE, "--print-format", "%n %v %s")[1], re.M):
        found.setdefault(m[1], dict(name=m[1], old="", new=m[2], size=0))["size"] = int(m[3])
    files = {}
    names = [p["name"] for p in found.values() if p["old"]]
    for m in re.finditer(r"^(\S+) (/usr/share/applications/[^/\n]+\.desktop)$", run("pacman", "-Ql", "--", *names)[1], re.M): files.setdefault(m[1], []).append(m[2])
    for p in found.values(): p["kind"] = kind(p["name"]); p["title"], p["icon"] = entry(files.get(p["name"], []))
    return sorted(found.values(), key=lambda p: (["kernel", "graphics", "kde", "core", ""].index(p["kind"]), not p["title"], (p["title"] or p["name"]).lower()))


def newer(a, b):
    """is version b newer than version a, as pacman sees it"""
    return run("vercmp", b, a)[1].strip() == "1"


def aur():
    """None when looking failed. Asks the AUR itself: its helpers do not tell "nothing new" from "not reached" """
    code, out = run("pacman", "-Qm")
    have = dict(l.split(" ", 1) for l in out.splitlines() if " " in l)
    names, found = sorted(have), []
    try:
        for i in range(0, len(names), 50):
            with urllib.request.urlopen(urllib.request.Request(AUR + "?" + urllib.parse.urlencode([("arg[]", n) for n in names[i:i + 50]]), headers={"User-Agent": "avela"}), timeout=15) as r: d = json.loads(r.read(2 ** 23))
            if d.get("type") == "error": return None
            found += [dict(name=x["Name"], old=have[x["Name"]], new=x["Version"]) for x in d["results"] if x["Name"] in have and re.fullmatch(r"[\w.:+~-]{1,80}", x["Version"]) and newer(have[x["Name"]], x["Version"])]
    except Exception: return None
    return sorted(found, key=lambda p: p["name"])


def flatpaks():
    """None when looking failed"""
    if not shutil.which("flatpak"): return []
    code, out = run("flatpak", "remote-ls", "--updates", "--columns=application,branch,name,version,download-size", wait=120)
    if code: return None
    have = {tuple(l.split("\t")[:2]): l.split("\t")[2] for l in run("flatpak", "list", "--columns=application,branch,version")[1].splitlines() if l.count("\t") >= 2}
    found = {}
    for l in out.splitlines():
        p = (l.split("\t") + [""] * 4)[:5]
        if re.fullmatch(r"[\w.-]+", p[0]): found[p[0], p[1]] = dict(id=p[0], title=p[2][:80] or p[0], old=have.get((p[0], p[1]), "")[:40], new=p[3][:40], size=p[4][:20])
    return list(found.values())


def firmware():
    """None when looking failed. What fwupd knows: it fetches its own list from time to time"""
    if not shutil.which("fwupdmgr"): return []
    code, out = run("fwupdmgr", "get-updates", "--json", wait=30)
    if code == 2: return []      # nothing to do
    try: return None if code else [dict(title=str(x.get("Name", ""))[:80], new=str((x.get("Releases") or [{}])[0].get("Version", ""))[:40]) for x in json.loads(out).get("Devices", []) if x.get("Releases")]
    except (ValueError, AttributeError): return None


def arch(): return bool(re.search(r"^ID(_LIKE)?=.*\barch\b", read(R + "/etc/os-release"), re.M))


def news(since):
    """what Arch says to people who update: plain text, only what is newer than your last update"""
    if not arch(): return []
    try:
        with urllib.request.urlopen(urllib.request.Request(NEWS, headers={"User-Agent": "avela"}), timeout=15) as r: items = ET.fromstring(r.read(2 ** 20)).iter("item")
        out = []
        for i in items:
            when = datetime.datetime.strptime(i.findtext("pubDate", "")[5:25].strip(), "%d %b %Y %H:%M:%S").replace(tzinfo=datetime.timezone.utc).timestamp()
            text = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]*>", " ", i.findtext("description", "")))).strip()
            link = i.findtext("link", "")
            if when > since: out.append(dict(title=i.findtext("title", "")[:200], text=text[:500] + ("…" if len(text) > 500 else ""), time=when, link=link if link.startswith("https://archlinux.org/") else ""))
        return out[:5]
    except Exception: return []      # nice to have, never a reason to fail


def metered():
    m = re.search(r"\b(\d)\b", run("busctl", "get-property", "org.freedesktop.NetworkManager", "/org/freedesktop/NetworkManager", "org.freedesktop.NetworkManager", "Metered", wait=5)[1])
    return bool(m) and m[1] in "13"


def check(auto):
    d = kept(); now = time.time()
    if auto and (0 <= now - d.get("time", 0) < 8 * 3600 or 0 <= now - d.get("tried", 0) < 3600 or metered()): return d
    found = dict(packages=packages(True) if shutil.which("pacman") else [], flatpaks=flatpaks(), aur=aur() if shutil.which("pacman") else [], firmware=firmware())
    # what could not be asked keeps its old list and is named: it never counts as "nothing new"
    d.update({k: v for k, v in found.items() if v is not None}, tried=now, missed=[k for k, v in found.items() if v is None])
    for k in found: d.setdefault(k, [])
    d["error"] = "" if found["packages"] is not None else "offline" if shutil.which("checkupdates") else "no-tool"
    if not d["error"]:
        past = history(); d.update(time=now, news=news(past[0]["time"] if past else now - 30 * 86400))
    keep(d); return d


def refresh():
    d = kept()
    if not d.get("time"): return d
    p = packages(False)
    if p is not None: d["packages"] = p
    if d.get("aur"):
        have = dict(l.split(" ", 1) for l in run("pacman", "-Qm")[1].splitlines() if " " in l)
        d["aur"] = [a for a in d["aur"] if have.get(a["name"]) == a["old"]]
    past = history()
    if past: d["news"] = [n for n in d.get("news", []) if n["time"] > past[0]["time"]]
    keep(d); return d


# ---- what was, from pacman's own log, which everybody may read
def actions():
    """every change of a package: [time, snapshot before it, complete, [[name, old, new], ...]], the newest last"""
    out, now, before = [], None, 0
    for l in read(R + "/var/log/pacman.log", 4 * 2 ** 20).splitlines():
        m = re.match(r"\[(\S+)\] \[(ALPM|ALPM-SCRIPTLET|PACMAN)\] (.*)", l)
        if not m: continue
        t = m[3]
        if m[2] == "PACMAN": before = 0
        elif m[2] == "ALPM-SCRIPTLET":
            s = re.match(r"==> \S+: (\d+)$", t)
            if s and now is None: before = int(s[1])
        elif t == "transaction started":
            try: when = datetime.datetime.strptime(m[1], "%Y-%m-%dT%H:%M:%S%z").timestamp()
            except ValueError: when = 0
            now = [when, before, False, []]; out.append(now)
        elif now and t.startswith("transaction completed"): now[2] = True; now = None; before = 0
        elif now and (c := re.match(r"upgraded (\S+) \((\S+) -> (\S+)\)", t)): now[3].append([c[1], c[2], c[3]])
        elif now and (c := re.match(r"(installed|reinstalled|removed) (\S+) \((\S+)\)", t)): now[3].append([c[2], "", c[3]] if c[1] != "removed" else [c[2], c[3], ""])
    return out


def history(all=None):
    """the last times something was updated, the newest first"""
    last = [a for a in all or actions() if any(c[1] and c[2] for c in a[3])][-8:]
    return [dict(time=t, snapshot=s, complete=ok, count=len(c), changes=sorted(c, key=lambda x: (not kind(x[0]), x[0]))[:60]) for t, s, ok, c in reversed(last)]


def way():
    """how this computer goes back: {menu: "limine" | "grub" | "", snapshots, keeps, home: your files go back too, form}"""
    names = re.search(r'^SNAPPER_CONFIGS="?([^"\n]*)', read(R + "/etc/conf.d/snapper"), re.M)
    conf = next((c for c in (read(R + "/etc/snapper/configs/" + os.path.basename(n)) for n in (names[1].split() if names else [])) if re.search(r'^SUBVOLUME="?/"?\s*$', c, re.M)), "")
    keeps = re.search(r'^NUMBER_LIMIT="?(?:\d+-)?(\d+)', conf, re.M)
    menu = "limine" if shutil.which("limine-snapper-sync") else "grub" if os.path.exists(R + "/etc/grub.d/41_snapshots-btrfs") else ""
    form = re.findall(r"^SNAPSHOT_FORMAT_CHOICE=\"?(\d)", read(R + "/etc/limine-snapper-sync.conf") + "\n" + read(R + "/etc/default/limine"), re.M)
    try: together = os.stat(os.path.expanduser("~")).st_dev == os.stat("/").st_dev
    except OSError: together = True
    if R: together = os.path.exists(R + "/home-is-part-of-it")
    return dict(snapshots=bool(conf), menu=menu if conf else "", keeps=int(keeps[1]) if keeps else 10, home=together, form=int(form[-1]) if form else 0)


def state():
    all = actions(); past = history(all)
    boot = float((re.search(r"^btime (\d+)", read("/proc/stat"), re.M) or [0, 0])[1]) if not R else float(read(R + "/booted") or 0)
    since = [c[0] for a in all if a[0] > boot for c in a[3] if c[1] and c[2]]
    restart = sorted({k for k in map(kind, since) if k}, key=["kernel", "graphics", "kde", "core"].index)
    # an effect from the AUR that is older than the KWin it runs in: compared by the first two numbers
    kwin, built = None, {}
    for i, a in enumerate(all):
        for n, old, new in a[3]:
            if n == "kwin" and old.split(".")[:2] != new.split(".")[:2]: kwin = i
            elif EFFECT.fullmatch(n): built[n] = i if new else None
    stale = [n for n, i in built.items() if i is not None and kwin is not None and i < kwin]
    newest = max([a[1] for a in all] or [0])
    w = way()
    for p in past: p["gone"] = not p["snapshot"] or newest - p["snapshot"] >= w["keeps"]      # snapper clears the oldest away
    return dict(pacman=bool(shutil.which("pacman")), tool=bool(shutil.which("checkupdates")), root=os.access(R + "/usr/local/lib/avela/packages", os.X_OK), lock=os.path.lexists(R + "/var/lib/pacman/db.lck"),
                helper=next((h for h in ("paru", "yay") if shutil.which(h)), ""), history=past, way=w, restart=restart, stale=stale)


def flatpak():
    code, _ = run("flatpak", "update", "--noninteractive", wait=3600)
    d = kept(); left = flatpaks()
    if left is not None: d["flatpaks"] = left; keep(d)
    return {"error": "flatpak"} if code else {"done": True}


def main():
    what = sys.argv[1] if len(sys.argv) > 1 else ""
    if what not in ("check", "refresh", "state", "flatpak"): print(__doc__.strip(), file=sys.stderr); return 2
    if what == "state": print(json.dumps(state())); return 0
    os.makedirs(CACHE, exist_ok=True)
    with open(CACHE + "/updates.lock", "w") as one:
        fcntl.flock(one, fcntl.LOCK_EX)      # one at a time, the bar and the settings may both ask
        print(json.dumps(check("--auto" in sys.argv) if what == "check" else refresh() if what == "refresh" else flatpak()))
    return 0


if __name__ == "__main__": sys.exit(main())
