"""Moves the figure of a new terminal for a moment: move.py PLANS SHELL COLUMNS ROWS. Started by greet.sh before anything else, so that it sees what is typed early;
writes to the terminal and ends by itself. It waits until the shell is ready and quiet. Then every picture goes out in one piece, only the places that change, and the cursor comes back;
all is over at the first key, command or change of the window, before anything on the screen can have moved. It never reads what is typed."""
import fcntl, os, signal, struct, sys, termios, time
plan, shell, cols, rows = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
for s in (signal.SIGTTOU, signal.SIGINT, signal.SIGQUIT, signal.SIGTSTP): signal.signal(s, signal.SIG_IGN)
def number(ask, size=4): return struct.unpack('4H' if size == 8 else 'i', fcntl.ioctl(1, ask, bytes(size)))
def look():
    """'wait' before there is a prompt, 'go' at the prompt, 'key' with something typed ahead, 'gone' when the picture may no longer be where it was; and how often the shell has read or written"""
    try:
        h, w = number(termios.TIOCGWINSZ, 8)[:2]; typed = number(termios.FIONREAD)[0]
        if w < cols or h < rows: return 'gone', 0
        if termios.tcgetattr(1)[3] & termios.ICANON or os.tcgetpgrp(1) != int(shell): return 'gone' if typed else 'wait', 0      # only a whole line counts here
        with open(f'/proc/{shell}/io') as f: n = f.read().split(); return 'key' if typed else 'go', int(n[5]) + int(n[7])
    except (OSError, termios.error, ValueError, IndexError): return 'gone', 0
def ready():
    try:
        with open(f'/proc/{shell}/wchan') as f: at = f.read()
        return 'poll' in at or 'select' in at or at == 'wait_woken'      # waits for a key, and not for something it started
    except OSError: return False
def tell(what): os.write(1, f'\x1b7{what}\x1b8'.encode())

plan += '-night' if time.localtime().tm_hour in (23, 0, 1, 2, 3, 4, 5) else '-day'
with open(plan, encoding='utf-8') as f: steps = [s.split('\x1f') for s in f.read().split('\x1e')]
end = time.monotonic() + 6; since = keys = None
while True:
    now = time.monotonic(); state, n = look()
    if now > end or state in ('gone', 'key'): sys.exit()
    if since and (state == 'wait' or n > keys + 1): sys.exit()      # it was waiting for a key, and got one: from here on the screen may move
    if state == 'wait' or not ready() or since and n != keys: since = None
    elif not since: since = now
    elif now - since > .06: break
    keys = n; time.sleep(.007)
with open(f'/proc/{shell}/comm') as f: spare = f.read() == 'fish\n'      # fish wakes up once by itself; a key makes it read more than that
for ms, draw, rest in steps:
    if draw: tell(draw)
    until = time.monotonic() + int(ms) / 1000
    while time.monotonic() < until:
        time.sleep(.012); state, n = look()
        if state in ('gone', 'wait'): sys.exit()
        if spare and n == keys + 1:
            time.sleep(.004); state, n = look()
            if n == keys + 1: spare, keys = False, n
        if state == 'key' or n != keys:      # typed: back to the picture that stays, unless a command has already run
            if rest and n - keys < 24: tell(rest)
            sys.exit()
