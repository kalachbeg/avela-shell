#!/usr/bin/env python3
"""What the window has to say before it brings the old desktop back (lib/old.sh). JSON; reads only."""
import importlib.machinery, importlib.util, json, os, pwd, re, subprocess, sys
sys.dont_write_bytecode = True; HERE = os.path.dirname(os.path.realpath(__file__)); sys.path.insert(0, HERE)
import before as B
R = os.environ.get('AVELA_ROOT', '')
# may go although the settings call them parts of the system: Avela brought them, and what still needs one of them keeps it
FREE = set('quickshell xorg-xcursorgen ddcutil brightnessctl imagemagick librsvg layer-shell-qt greetd wl-clipboard bubblewrap python-gobject spectacle konsole kwin-effects-better-blur-dx'.split())
def out(*a): r = B.run(*a); return r.stdout.decode('utf-8', 'replace') if r and not r.returncode else ''
def rules():
    f = os.path.dirname(HERE) + '/session/remove/remove-work'; l = importlib.machinery.SourceFileLoader('work', f); m = importlib.util.module_from_spec(importlib.util.spec_from_loader('work', l)); l.exec_module(m); return m.KEEP
def packages(first):
    """[programs that came with Avela and may go], [those that stay because the desktop runs on them]"""
    was = B.text(first + '/lists/packages.txt') if first else ''
    if not was or not os.path.isfile('/usr/bin/pacman'): return [], []
    ours = subprocess.run(['bash', '-c', '. "$1"; printf "%s\\n" "${on_plasma[@]}" "${apps[@]}" "${aur[@]}" darkly "${on_its_own[@]}" "${nice[@]}" "${greeter[@]}"', 'avela', HERE + '/packages.sh'], capture_output=True, text=True).stdout.split()
    before = {l.split()[0] for l in was.splitlines() if l.strip()}; now = {l.split()[0] for l in out('pacman', '-Q').splitlines() if l.strip()}
    came = [p for p in dict.fromkeys(ours) if p in now and p not in before]; keep = rules(); go = [p for p in came if p in FREE or not keep.fullmatch(p)]
    for _ in range(20):      # what something else needs by now stays
        if not go: break
        r = B.run('pacman', '-Rp', '--print-format', '%n', '--', *go)
        if not r or not r.returncode: break
        held = set(re.findall(r'removing (\S+) breaks dependency', (r.stdout + r.stderr).decode('utf-8', 'replace'))) & set(go)
        if not held: go = []
        go = [p for p in go if p not in held]
    about = {}
    if go:
        t = out('pacman', '-Qi', '--', *go)
        for part in t.split('\n\n'):
            f = dict(re.findall(r'(?m)^(Name|Description|Installed Size)\s*: (.*)$', part))
            if f.get('Name'): about[f['Name']] = [f.get('Description', ''), f.get('Installed Size', '')]
    return [[p, *about.get(p, ['', ''])] for p in go], [p for p in came if p not in go]
def main():
    first = B.first(); own = pwd.getpwuid(os.getuid()).pw_name
    go, stay = packages(next((f for f, d in reversed(B.copies()) if d.get('before') and d.get('why') == 'install'), first))      # a later copy has Avela's programs in its list
    left = subprocess.run([os.path.dirname(HERE) + '/session/system.sh', 'left'], capture_output=True, text=True).stdout.splitlines()
    print(json.dumps({'first': first, 'day': os.path.basename(first)[:10], 'desktop': B.opened(first).get('desktop', '') if first else '', 'off': B.off(), 'system': len(left) + os.path.exists(R + '/etc/plasmalogin.conf.d/avela.conf'), 'login': os.path.exists(R + '/var/lib/avela-login/before'),
                      'people': sum(1 for p in pwd.getpwall() if 1000 <= p.pw_uid < 60000 and p.pw_name != own and not p.pw_shell.endswith(('nologin', 'false'))), 'packages': go, 'stay': stay, 'place': B.PLACE}))
if __name__ == '__main__': main()
