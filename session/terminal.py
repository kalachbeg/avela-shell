#!/usr/bin/env python3
"""Opens the terminal chosen in the settings.
terminal.py type COMMAND [WORDS]    with a command already typed in it; nothing runs before Enter is pressed. WORDS stand above it
terminal.py run COMMAND [ARGS]      with a program in it that needs one
"""
import os, shlex, shutil, sys
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import programs as P
OTHERS = ('konsole', 'kgx', 'ptyxis', 'gnome-terminal', 'kitty', 'alacritty', 'foot', 'ghostty', 'wezterm', 'xfce4-terminal', 'xterm')
FLAG = {'gnome-terminal': '--', 'ptyxis': '--', 'xfce4-terminal': '-x', 'terminator': '-x'}      # what stands before the program; -e for all others
# the line can be changed before Enter; an empty one runs nothing. Afterwards the shell of the person goes on in the same window
TYPE = r'''[ -z "$2" ] || printf '%s\n\n' "$2"
IFS= read -r -e -p '$ ' -i "$1" line && [ -n "$line" ] && eval "$line"
echo; exec "${SHELL:-/bin/bash}"'''

def terminal():
    """the program and what stands before the one that runs in it"""
    apps = P.programs(); e = apps.get(P.terminal(apps), {})
    try: run = [w for w in shlex.split(e.get('Exec', '')) if not w.startswith('%')]
    except ValueError: run = []
    if not run or not shutil.which(run[0]): run = [next((t for t in OTHERS if shutil.which(t)), '')]
    return [*run, e.get('X-TerminalArgExec') or e.get('TerminalArgExec') or FLAG.get(os.path.basename(run[0]), '-e')] if run[0] else None
def main(a):
    if a[:1] == ['type'] and len(a) in (2, 3) and a[1].isprintable(): run = ['bash', '-c', TYPE, 'avela', a[1], a[2] if len(a) > 2 else '']
    elif a[:1] == ['run'] and len(a) > 1: run = a[1:]
    else: sys.exit(__doc__)
    t = terminal()
    if not t: sys.exit('No terminal was found.')
    os.execvp(t[0], [*t, *run])
if __name__ == '__main__': main(sys.argv[1:])
