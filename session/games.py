#!/usr/bin/env python3
"""games.py [steam] [lutris]: the games on this computer that were played last, from the files that Steam and Lutris keep here. Only read, nothing is asked on the net,
and nothing about an account leaves this script. Answers [{id, name, picture, minutes, last, run}], the last played first."""
import glob, json, os, re, sqlite3, sys, urllib.parse
HOME = os.path.expanduser('~'); MOST = 8 << 20
STEAM = [(HOME + '/.local/share/Steam', ['steam']), (HOME + '/.steam/steam', ['steam']), (HOME + '/.var/app/com.valvesoftware.Steam/.local/share/Steam', ['flatpak', 'run', 'com.valvesoftware.Steam'])]
LUTRIS = [(HOME + '/.local/share/lutris', HOME + '/.cache/lutris', ['lutris']), (HOME + '/.var/app/net.lutris.Lutris/data/lutris', HOME + '/.var/app/net.lutris.Lutris/cache/lutris', ['flatpak', 'run', 'net.lutris.Lutris'])]
TOOLS = re.compile(r'(Proton( |$)|Steam Linux Runtime|Steamworks|SteamVR$)'); PART = re.compile(r'"((?:[^"\\]|\\.)*)"|([{}])')
NOGAMES = {'431960', '228980', '250820', '365670', '629520'}      # programs that Steam sells too

def vdf(path):
    """Valve's own format: names with a text or with more names in braces"""
    try:
        with open(path, encoding='utf-8', errors='replace') as f: t = f.read(MOST)
    except OSError: return {}
    top = {}; deep = [top]; name = None
    for m in PART.finditer(t):
        if m[2] == '{':
            if name is None or len(deep) > 40: return top
            n = deep[-1].get(name.lower()); n = n if isinstance(n, dict) else {}; deep[-1][name.lower()] = n; deep.append(n); name = None
        elif m[2] == '}':
            if len(deep) > 1: deep.pop()
            name = None
        else:
            v = m[1].replace('\\\\', '\\').replace('\\"', '"')
            if name is None: name = v
            else: deep[-1][name.lower()] = v; name = None
    return top
def inside(d, *names):
    for n in names: d = d.get(n) if isinstance(d, dict) else None
    return d if isinstance(d, dict) else {}
def number(v):
    try: return max(0, min(1 << 40, int(v)))
    except (TypeError, ValueError): return 0
def said(t): return ''.join(c for c in str(t) if c.isprintable())[:120]
def picture(*patterns): return next((p for g in patterns for p in sorted(glob.glob(g)) if os.path.isfile(p)), '')

def steam():
    seen = set()
    for root, run in STEAM:
        root = os.path.realpath(root)
        if root in seen or not os.path.isdir(root + '/steamapps'): continue
        seen.add(root); played = {}; own = {}
        for f in glob.glob(glob.escape(root) + '/userdata/*/config/localconfig.vdf'):
            for k, v in inside(vdf(f), 'userlocalconfigstore', 'software', 'valve', 'steam', 'apps').items():
                if isinstance(v, dict): played[k] = max(played.get(k, 0), number(v.get('playtime'))); own[k] = max(own.get(k, 0), number(v.get('lastplayed')))
        places = [root] + [v['path'] for v in inside(vdf(root + '/steamapps/libraryfolders.vdf'), 'libraryfolders').values() if isinstance(v, dict) and isinstance(v.get('path'), str)]
        cache = glob.escape(root) + '/appcache/librarycache/'
        for place in dict.fromkeys(os.path.realpath(p) for p in places):
            for f in glob.glob(glob.escape(place) + '/steamapps/appmanifest_*.acf'):
                a = inside(vdf(f), 'appstate'); i = str(a.get('appid', '')); name = said(a.get('name', ''))
                if not re.fullmatch(r'[0-9]{1,20}', i) or not name or TOOLS.match(name) or i in NOGAMES or not number(a.get('stateflags')) & 4: continue
                yield dict(id='steam-' + i, name=name, minutes=played.get(i, 0), last=max(number(a.get('lastplayed')), own.get(i, 0)), run=run + ['steam://rungameid/' + i],
                    picture=picture(cache + i + '/library_600x900*.jpg', cache + i + '/*/library_600x900*.jpg', cache + i + '_library_600x900*.jpg'))
def lutris():
    for data, cache, run in LUTRIS:
        if not os.path.isfile(data + '/pga.db'): continue
        try:
            db = sqlite3.connect('file:' + urllib.parse.quote(data + '/pga.db') + '?mode=ro', uri=True, timeout=1); db.row_factory = sqlite3.Row
            rows = [dict(r) for r in db.execute('SELECT * FROM games WHERE installed = 1 LIMIT 2000')]; db.close()
        except sqlite3.Error: continue
        for r in rows:
            if r.get('runner') == 'steam' or not r.get('name'): continue      # Steam has them already
            slug = str(r.get('slug') or ''); slug = slug if re.fullmatch(r'[\w.-]{1,200}', slug) else ''
            try: hours = max(0., float(r.get('playtime') or 0))
            except (TypeError, ValueError): hours = 0
            yield dict(id=f"lutris-{number(r.get('id'))}", name=said(r['name']), minutes=round(min(hours, 1e6) * 60), last=number(r.get('lastplayed')), run=run + [f"lutris:rungameid/{number(r.get('id'))}"],
                picture=picture(*[glob.escape(d) + f'/coverart/{slug}.*' for d in (data, cache)]) if slug else '')
READ = {'steam': steam, 'lutris': lutris}
if __name__ == '__main__':
    l = {g['id']: g for how in dict.fromkeys(sys.argv[1:]) if how in READ for g in READ[how]()}
    print(json.dumps(sorted(l.values(), key=lambda g: (-g['last'], -g['minutes'], g['name'].lower()))[:12], ensure_ascii=False))
