#!/usr/bin/env python3
"""The little figure of your terminal.
  avela pet                  shows yours, any key lets it go
  avela pet cat              shows another one
  avela pet say "hello"      lets it speak; avela pet cat say "hello" too
  avela pet --watch          stays the whole window, until you press a key; --corner puts it in the corner
  avela pet list             who there is
  avela pet tip              something useful to know about the terminal
  --large --small --letters --blocks      how it is drawn, this once
Choose yours in Avela's settings under Terminal, or draw one: see """
import os, re, select, shutil, sys, termios, textwrap, time, tty
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
import figures as F, greeting as G
SAY = {'who': ('There is no "%s". Try: avela pet list', 'Der er ingen "%s". Prøv: avela pet list', '"%s" diye biri yok. Dene: avela pet list'), 'yours': ('yours', 'din', 'seninki'), 'drawn': ('drawn by you', 'tegnet af dig', 'senin çizimin'),
    'narrow': ('The window is too small for it.', 'Vinduet er for lille til den.', 'Pencere onun için çok küçük.')}
say = lambda k: SAY[k][F.LANGS.index(F.language())]
def depth():
    if os.environ.get('NO_COLOR') or not sys.stdout.isatty(): return 0
    return 24 if os.environ.get('COLORTERM') in ('truecolor', '24bit') else 256
def bubble(text, most):
    """a speech bubble, and its pointer to the left"""
    rows = [l for t in F.plain(text.replace('\n', ' '))[:400].split('  ') for l in textwrap.wrap(t, max(8, most - 6))] or ['...']; w = max(map(len, rows)); mid = len(rows) // 2
    return [' ' + '.' + '-' * (w + 2) + '.', *(('<' if i == mid else ' ') + '| ' + r.ljust(w) + ' |' for i, r in enumerate(rows)), ' ' + "'" + '-' * (w + 2) + "'"]
class Keys:
    """the keys are not shown while it moves; what was typed stays there for the shell"""
    def __enter__(s): s.old = termios.tcgetattr(0); n = termios.tcgetattr(0); n[3] &= ~(termios.ICANON | termios.ECHO); n[6][termios.VMIN], n[6][termios.VTIME] = 1, 0; termios.tcsetattr(0, termios.TCSADRAIN, n); return s
    def wait(s, sec): return bool(select.select([0], [], [], sec)[0])
    def __exit__(s, *_): termios.tcsetattr(0, termios.TCSADRAIN, s.old)
def show(fig, st, words, watch, corner):
    cols, rows = shutil.get_terminal_size(); utf = 'utf' in (sys.stdout.encoding or '').lower(); deep = depth(); kind = st['drawing'] if utf and deep else 'letters'; out = sys.stdout
    kind, pics = F.pictures(fig, st['size'], kind); at = {p: F.cells(kind, v, F.palette(fig, st['colours'], kind)) for p, v in pics.items()}; w, h = len(at['still'][0]), len(at['still'])
    if w + 3 > cols or h + 3 > rows and out.isatty(): sys.exit(say('narrow'))
    box = bubble(words, min(60, cols - w - 4)) if words and cols - w > 16 else []; night = time.localtime().tm_hour in (23, 0, 1, 2, 3, 4, 5) and not words
    acts = F.acts(fig, pics, night, watch); still = 'sleep' if night and 'sleep' in pics and not fig['move'] else 'still'
    live = out.isatty() and sys.stdin.isatty() and deep and (watch or st['movement'] != 'off')
    if watch and not live: watch = False
    if not watch:
        n = max(h, len(box)); up = max(0, (len(box) - h) // 2); beside = max(0, (h - len(box)) // 3); print()
        for i in range(n):
            r = F.line(at[still][i - up], deep, False) if 0 <= i - up < h else ' ' * w; print('  ' + r + (' ' + box[i - beside] if 0 <= i - beside < len(box) else '').rstrip())
        print()
        if not live: return
        with Keys() as k:      # drawn upwards from the line below it
            was = still; top = n + 1 - up
            for p, ms in [*acts, (still, 0)]:
                if shutil.get_terminal_size() != (cols, rows): return
                d = F.change(at[was], at[p], deep, 1, 1)
                if d: out.write('\x1b7' + re.sub(r'\x1b\[(\d+);(\d+)H', lambda m: f'\x1b8\x1b[{top - int(m[1]) + 1}A\x1b[{int(m[2]) + 2}G', d) + '\x1b8\x1b[0m'); out.flush()
                was = p
                if ms and k.wait(ms / 1000): acts = []; d = F.change(at[was], at[still], deep, 1, 1); out.write('\x1b7' + re.sub(r'\x1b\[(\d+);(\d+)H', lambda m: f'\x1b8\x1b[{top - int(m[1]) + 1}A\x1b[{int(m[2]) + 2}G', d) + '\x1b8\x1b[0m'); out.flush(); return
        return
    out.write('\x1b[?1049h\x1b[?25l')
    try:
        with Keys() as k:
            size = None; i = 0
            while True:
                if (now := shutil.get_terminal_size()) != size:
                    size = now; x, y = (max(1, size[0] - w - 1), 2) if corner else (max(1, (size[0] - w) // 2 + 1), max(1, (size[1] - h) // 2 + 1)); out.write('\x1b[2J'); was = None
                p, ms = acts[i % len(acts)]; i += 1
                if w <= size[0] and h <= size[1]:
                    out.write(F.change(at[was], at[p], deep, x, y) if was else ''.join(f'\x1b[{y + n};{x}H' + F.line(r, deep) for n, r in enumerate(at[p]))); was = p
                out.flush()
                if k.wait(ms / 1000): os.read(0, 64); return      # this key was for it, not for the shell
    finally: out.write('\x1b[0m\x1b[?25h\x1b[?1049l'); out.flush()
def main(a):
    st = G.kept(); words = None; watch = corner = False; name = st['figure']; rest = []
    while a:
        x = a.pop(0)
        if x == 'say' and words is None: words = ' '.join(a) or '...'; break
        if x in ('--watch', '-w'): watch = True
        elif x == '--corner': watch = corner = True
        elif x in ('--large', '--small'): st['size'] = x[2:]
        elif x in ('--letters', '--blocks'): st['drawing'] = 'letters' if x == '--letters' else 'points'
        elif x in ('-h', '--help', 'help') or x[0:1] == '-': print(__doc__.strip() + ' ' + F.THEIRS.replace(F.HOME, '~')); return 0 if x in ('-h', '--help', 'help') else 1
        else: rest.append(x.lower())
    if rest == ['list']:
        for n in F.files():
            f = F.load(n)
            if f: print(f'  {n.ljust(12)} {f["title"]}' + (f', {say("yours")}' if n == st['figure'] else '') + (f' ({say("drawn")})' if f['own'] else ''))
        return 0
    if rest == ['tip']:
        import random
        t = random.choice(G.tips() or ['avela pet|']).split('|'); words = f'{t[0]}: {t[1]}'; rest = []
    if rest: name = rest[0]
    fig = F.load(name) if re.fullmatch(r'[\w-]{1,40}', name) else None
    if not fig: fig = next((f for n in F.files() if (f := F.load(n)) and f['title'].lower() == name), None)      # its name in your language
    if not fig and rest: print(say('who') % F.plain(name)[:40], file=sys.stderr); return 1
    show(fig or F.load('avocado'), st, words, watch, corner); return 0
if __name__ == '__main__':
    try: sys.exit(main(sys.argv[1:]))
    except (KeyboardInterrupt, BrokenPipeError): sys.exit(130)
