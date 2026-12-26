#!/usr/bin/env python3
"""cut.py ADDRESS...      puts files on the clipboard as cut: whoever pastes them, here or in Dolphin, moves them.
Stays until something else is on the clipboard. wl-copy can offer only one kind of data, and a cut needs two: the files, and the sign that they are cut.
"""
import os, socket, struct, sys, threading
OFFER = {'text/uri-list': ''.join(u + '\r\n' for u in sys.argv[1:]), 'application/x-kde-cutselection': '1', 'x-special/gnome-copied-files': '\n'.join(['cut', *sys.argv[1:]])}
DISPLAY, REGISTRY, READY, SEAT, MANAGER, DEVICE, SOURCE = range(1, 8)      # our numbers for the things we talk to
if not sys.argv[1:]: sys.exit(__doc__)

s = socket.socket(socket.AF_UNIX)
s.connect(os.path.join(os.environ.get('XDG_RUNTIME_DIR', ''), os.environ.get('WAYLAND_DISPLAY') or 'wayland-0'))
def num(*n): return struct.pack(f'={len(n)}I', *n)
def text(t): b = t.encode() + b'\0'; return num(len(b)) + b + b'\0' * (-len(b) % 4)
def say(who, what, data=b''): s.sendall(num(who, len(data) + 8 << 16 | what) + data)
def give(fd, data):
    try:
        with open(fd, 'wb') as f: f.write(data)
    except OSError: pass      # whoever asked has gone
def heard():
    """[from whom, what, the rest], and the pipes that came with it"""
    have, pipes = b'', []
    while True:
        new, fds, _, _ = socket.recv_fds(s, 65536, 16)
        if not new: return
        have += new; pipes += fds
        while len(have) >= 8:
            who, size = struct.unpack('=2I', have[:8])
            if len(have) < size >> 16: break
            yield who, size & 0xffff, have[8:size >> 16], pipes
            have = have[size >> 16:]
def word(b): return b[4:3 + struct.unpack('=I', b[:4])[0]].decode()

say(DISPLAY, 1, num(REGISTRY)); say(DISPLAY, 0, num(READY)); there = {}
for who, what, data, pipes in heard():
    if who == REGISTRY and what == 0: there[word(data[4:])] = struct.unpack('=I', data[:4])[0]
    elif who == READY:      # everything has been named
        manager = next((m for m in ('ext_data_control_manager_v1', 'zwlr_data_control_manager_v1') if m in there), None)
        if not manager or 'wl_seat' not in there: sys.exit('the clipboard cannot be reached')
        for name, mine in ('wl_seat', SEAT), (manager, MANAGER): say(REGISTRY, 0, num(there[name]) + text(name) + num(1, mine))
        say(MANAGER, 1, num(DEVICE, SEAT)); say(MANAGER, 0, num(SOURCE))
        for kind in OFFER: say(SOURCE, 0, text(kind))
        say(DEVICE, 0, num(SOURCE))
    elif who == SOURCE and what == 0: threading.Thread(target=give, args=(pipes.pop(0), OFFER.get(word(data), '').encode())).start()
    elif who == SOURCE: break      # something else was copied
    elif who == DISPLAY and what == 0: sys.exit(word(data[8:]))
