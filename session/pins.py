#!/usr/bin/env python3
"""The first time Avela draws the dock, it gets the programs you had pinned in Plasma's panel, in the same order.

  pins.py [PLASMA'S FILE [OUR FILE]]      does nothing when our file is there already
"""
import json, os, re, subprocess, sys

HOME = os.path.expanduser('~')
THEIRS, OURS = (sys.argv[1:] + [HOME + '/.config/plasma-org.kde.plasma.desktop-appletsrc', HOME + '/.config/avela-pins.json'][len(sys.argv) - 1:])[:2]
KIND = {'browser': 'x-scheme-handler/https', 'filemanager': 'inode/directory', 'mailer': 'x-scheme-handler/mailto'}

OWN = {'systemsettings': 'avela-settings'}      # Avela has settings of its own; KDE's stay in the start menu


def program(entry):
    """The id of one entry of a task manager: "applications:ID.desktop", "preferred://browser" or a file."""
    entry = entry.split('?')[0]
    if entry.startswith('preferred://'):
        kind = KIND.get(entry[12:])
        try:
            entry = subprocess.run(['xdg-mime', 'query', 'default', kind], capture_output=True, text=True, timeout=5).stdout.strip() if kind else ''
        except (OSError, subprocess.TimeoutExpired):
            entry = ''
    m = re.fullmatch(r'(?:applications:|file://.*/)?([^/]+)\.desktop', entry)
    return m[1] if m else ''


def main():
    if os.path.exists(OURS):
        return
    try:
        text = open(THEIRS, errors='replace').read()
    except OSError:
        return
    ids = []
    for line in re.findall(r'^launchers=(.*)$', text, re.M):
        ids += [OWN.get(i, i) for i in map(program, line.split(',')) if i]
    ids = list(dict.fromkeys(ids))
    if not ids:
        return
    with open(OURS + '.new', 'w') as f:
        json.dump({'pins': ids}, f, indent=4)
        f.write('\n')
    os.replace(OURS + '.new', OURS)


main()
