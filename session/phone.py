#!/usr/bin/env python3
"""Your phone, through KDE Connect. Talks to its service on the session bus and keeps nothing.
phone.py watch     a line of JSON for every change; answers requests, one JSON per line, until its input ends

requests: {"do": "pair" | "unpair" | "cancel" | "refuse" | "ring" | "clipboard" | "browse", "id": ID}
{"do": "accept", "id": ID, "key": the key that was shown}        {"do": "send", "id": ID, "files": [file links]}
{"do": "choose", "id": ID, "title": TITLE}      asks which files in the usual window, then sends them
{"do": "dismiss", "id": ID, "note": N}   {"do": "clear", "id": ID}   {"do": "reply", "id": ID, "note": N, "text": TEXT}
{"do": "music", "id": ID, "act": "PlayPause" | "Next" | "Previous"}   {"do": "player", "id": ID, "name": NAME}   {"do": "start"}   {"do": "look"}
"""
import json, os, re, sys, unicodedata
from urllib.parse import unquote, urlsplit
K = 'org.kde.kdeconnect'; ROOT = '/modules/kdeconnect'; PROPS = 'org.freedesktop.DBus.Properties'
MOST = 40           # devices, and messages of one device
LINE = 1 << 20      # a longer request is not one of ours
def say(d): print(json.dumps(d), flush=True)
try:
    import gi
    from gi.repository import Gio, GLib
except ImportError: say({'state': 'missing', 'devices': []}); sys.exit()

def clean(t, most=120):
    """text of a stranger: one line, no signs that steer the writing, not longer than most"""
    if not isinstance(t, str): return ''
    t = ''.join(' ' if c.isspace() else c for c in t[:most * 4] if c.isspace() or unicodedata.category(c) not in ('Cc', 'Cf', 'Cs', 'Co') or c == '\u200d')
    t = ' '.join(t.split()); return t if len(t) <= most else t[:most - 1].rstrip() + '…'
def known_id(i): return isinstance(i, str) and re.fullmatch(r'[A-Za-z0-9_]{1,64}', i)
def number(v, low, high, other): return v if type(v) is int and low <= v <= high else other

class Phone:
    def __init__(s):
        s.bus = Gio.bus_get_sync(Gio.BusType.SESSION); s.last = None; s.due = 0; s.rest = b''; s.failed = s.ours = ''; s.asked = 0; s.loop = GLib.MainLoop()
        s.bus.signal_subscribe(K, None, None, None, None, Gio.DBusSignalFlags.NONE, s.heard)
        s.bus.signal_subscribe('org.freedesktop.DBus', 'org.freedesktop.DBus', 'NameOwnerChanged', '/org/freedesktop/DBus', K, Gio.DBusSignalFlags.NONE, lambda *a: s.soon())
    # ---- the bus
    def call(s, path, face, name, args=None, wait=2500):
        return s.bus.call_sync(K, path, face, name, args, None, Gio.DBusCallFlags.NO_AUTO_START, wait, None).unpack()
    def all(s, path, face): return s.call(path, PROPS, 'GetAll', GLib.Variant('(s)', (face,)))[0]
    def daemon(s, name): r = s.bus.call_sync('org.freedesktop.DBus', '/org/freedesktop/DBus', 'org.freedesktop.DBus', name, GLib.Variant('(s)', (K,)) if name == 'NameHasOwner' else None, None, 0, 2500, None).unpack(); return r[0]
    def part(s, i, name): return f'{ROOT}/devices/{i}/{name}', f'{K}.device.{name}'
    def heard(s, bus, who, path, face, name, args):
        if name == 'pairingFailed':
            i = path.rsplit('/', 1)[-1]
            if i == s.ours: s.ours = ''      # it was us who said no
            else: s.failed = i
        s.soon()
    def soon(s):
        if not s.due: s.due = GLib.timeout_add(90, s.show)
    # ---- reading
    def device(s, i):
        p = f'{ROOT}/devices/{i}'; d = s.all(p, K + '.device'); has = set(s.call(p, K + '.device', 'loadedPlugins')[0]) if d.get('isPaired') and d.get('isReachable') else set()
        key = d.get('verificationKey'); key = key if isinstance(key, str) and re.fullmatch(r'[0-9A-Fa-f]{4,16}', key) else ''
        r = {'id': i, 'name': clean(d.get('name'), 60) or '?', 'type': d.get('type') if d.get('type') in ('phone', 'tablet', 'desktop', 'laptop', 'tv') else 'phone', 'paired': d.get('isPaired') is True, 'near': d.get('isReachable') is True,
             'asked': d.get('isPairRequested') is True, 'asks': d.get('isPairRequestedByPeer') is True, 'key': key, 'can': sorted(n[11:] for n in has if n[11:] in ('share', 'findmyphone', 'clipboard', 'sftp', 'notifications')), 'charge': -1, 'charging': False, 'net': '', 'bars': -1, 'notes': [], 'music': None}
        if r['asked'] or r['asks']: s.failed = '' if s.failed == i else s.failed
        r['failed'] = s.failed == i and not r['paired']
        def ask(plugin):
            if 'kdeconnect_' + plugin not in has: return {}
            try: return s.all(*s.part(i, plugin))
            except GLib.Error: return {}
        b = ask('battery')
        if b.get('hasBattery', True): r['charge'] = number(b.get('charge'), 0, 100, -1); r['charging'] = b.get('isCharging') is True
        c = ask('connectivity_report'); net = clean(c.get('cellularNetworkType'), 12); r['net'] = '' if net == 'Unknown' else net; r['bars'] = number(c.get('cellularNetworkStrength'), 0, 4, -1)
        m = ask('mprisremote'); players = [x for x in m.get('playerList', []) if isinstance(x, str)][:12]
        if players: r['music'] = {'player': clean(m.get('player'), 40), 'players': [clean(x, 40) for x in players], 'title': clean(m.get('title')), 'artist': clean(m.get('artist')), 'playing': m.get('isPlaying') is True}
        if 'kdeconnect_notifications' in has:
            try: ids = s.call(*s.part(i, 'notifications'), 'activeNotifications')[0]
            except GLib.Error: ids = []
            for n in ids[-MOST:]:
                if not re.fullmatch(r'[A-Za-z0-9_]{1,64}', n): continue
                path, face = s.part(i, 'notifications')
                try: x = s.all(f'{path}/{n}', face + '.notification')
                except GLib.Error: continue
                r['notes'].append({'note': n, 'app': clean(x.get('appName'), 40), 'title': clean(x.get('title')), 'text': clean(x.get('text') or x.get('ticker'), 400), 'close': x.get('dismissable') is True, 'reply': bool(x.get('replyId'))})
            r['notes'].reverse()
        return r
    def state(s):
        if not s.daemon('NameHasOwner'): return {'state': 'off' if K in s.daemon('ListActivatableNames') else 'missing', 'devices': []}
        try:
            devices = []
            for i in [x for x in s.call(ROOT, K + '.daemon', 'devices')[0] if known_id(x)][:MOST]:
                try: devices.append(s.device(i))
                except GLib.Error as e:
                    if e.matches(Gio.io_error_quark(), Gio.IOErrorEnum.TIMED_OUT): raise      # the others may have gone away meanwhile
            devices.sort(key=lambda d: (not d['near'], d['type'] not in ('phone', 'tablet'), d['name'].lower()))
            return {'state': 'on', 'me': clean(s.call(ROOT, K + '.daemon', 'announcedName')[0], 60), 'devices': [d for d in devices if d['paired'] or d['near'] or d['asks']]}
        except GLib.Error: return {'state': 'silent', 'devices': []}
    def show(s):
        s.due = 0; now = s.state()
        if now != s.last: s.last = now; say(now)
        return False
    # ---- files
    def send(s, i, files):
        files = files if isinstance(files, list) else []; good = [u for u in files[:200] if isinstance(u, str) and u.startswith('file:///') and os.path.isfile(unquote(urlsplit(u).path))]
        if good: s.call(*s.part(i, 'share'), 'shareUrls', GLib.Variant('(as)', (good,)))
        say({'said': 'sent' if good else 'nothing', 'id': i, 'n': len(good), 'left': len(files) - len(good)})
    def choose(s, i, title):
        """the file window of the desktop, through the portal; it may stay open as long as you like"""
        desk = 'org.freedesktop.portal.Desktop'; s.asked += 1; token = f'avela_phone_{os.getpid()}_{s.asked}'
        path = '/org/freedesktop/portal/desktop/request/' + s.bus.get_unique_name()[1:].replace('.', '_') + '/' + token
        def answer(bus, who, where, face, name, args):
            bus.signal_unsubscribe(sub); code, more = args.unpack()
            try: s.send(i, more.get('uris')) if code == 0 else say({'said': 'left', 'id': i})
            except GLib.Error: say({'said': 'failed', 'id': i})
        sub = s.bus.signal_subscribe(desk, 'org.freedesktop.portal.Request', 'Response', path, None, Gio.DBusSignalFlags.NONE, answer)
        def begun(bus, r):
            try: bus.call_finish(r)
            except GLib.Error: bus.signal_unsubscribe(sub); say({'said': 'failed', 'id': i})
        s.bus.call(desk, '/org/freedesktop/portal/desktop', 'org.freedesktop.portal.FileChooser', 'OpenFile', GLib.Variant('(ssa{sv})', ('', title, {'handle_token': GLib.Variant('s', token), 'multiple': GLib.Variant('b', True)})), None, 0, 20000, None, begun)
    # ---- doing
    def do(s, q):
        what, i = q.get('do'), q.get('id')
        if what == 'start': s.bus.call('org.freedesktop.DBus', '/org/freedesktop/DBus', 'org.freedesktop.DBus', 'StartServiceByName', GLib.Variant('(su)', (K, 0)), None, 0, 15000, None, None); return
        if what == 'look': s.call(ROOT, K + '.daemon', 'forceOnNetworkChange'); return
        d = next((x for x in (s.last or {}).get('devices', []) if x['id'] == i), None)
        if not d: return
        own = lambda name: s.call(f'{ROOT}/devices/{i}', K + '.device', name)
        plug = lambda plugin, name, args=None: s.call(*s.part(i, plugin), name, args)
        if what == 'pair' and not d['paired']: s.failed = s.ours = ''; own('requestPairing')
        elif what == 'unpair' and d['paired']: own('unpair')
        elif what == 'cancel' and d['asked'] or what == 'refuse' and d['asks']: s.ours = i; own('cancelPairing')
        elif what == 'accept':      # only while the phone is asking, and only with the key the user has seen: another request may have come in between
            now = s.all(f'{ROOT}/devices/{i}', K + '.device')
            if now.get('isPairRequestedByPeer') is True and q.get('key') and now.get('verificationKey') == q['key']: own('acceptPairing')
        elif not d['paired'] or not d['near']: return
        elif what == 'ring': plug('findmyphone', 'ring')
        elif what == 'clipboard': plug('clipboard', 'sendClipboard')
        elif what == 'browse':
            if s.call(*s.part(i, 'sftp'), 'startBrowsing', wait=20000) == (False,): raise ValueError
        elif what == 'choose': s.choose(i, clean(q.get('title'), 80)); return
        elif what == 'send': s.send(i, q.get('files')); return
        elif what in ('dismiss', 'reply', 'clear'):
            path, face = s.part(i, 'notifications')
            for n in d['notes']:
                if what != 'clear' and n['note'] != q.get('note'): continue
                if what == 'reply' and n['reply'] and isinstance(q.get('text'), str) and q['text'].strip():      # an empty answer would open a window of KDE Connect
                    x = s.all(f'{path}/{n["note"]}', face + '.notification'); s.call(path, face, 'sendReply', GLib.Variant('(ss)', (x['replyId'], q['text'][:4000]))); break
                if what != 'reply' and n['close']: s.call(f'{path}/{n["note"]}', face + '.notification', 'dismiss')
        elif what == 'music' and q.get('act') in ('PlayPause', 'Next', 'Previous'): plug('mprisremote', 'sendAction', GLib.Variant('(s)', (q['act'],)))
        elif what == 'player':
            path, face = s.part(i, 'mprisremote'); name = next((x for x in s.all(path, face).get('playerList', []) if clean(x, 40) == q.get('name')), None)      # the full name, as the phone calls it
            if name: s.call(path, PROPS, 'Set', GLib.Variant('(ssv)', (face, 'player', GLib.Variant('s', name))))
        else: return
        if what in ('ring', 'clipboard', 'browse', 'reply'): say({'said': what, 'id': i})
    def read(s, fd, why):
        got = os.read(fd, 65536)
        if not got: s.loop.quit(); return False
        s.rest += got
        if len(s.rest) > LINE: s.loop.quit(); return False
        *lines, s.rest = s.rest.split(b'\n')
        for x in lines:
            try: q = json.loads(x)
            except (ValueError, RecursionError): continue
            if not isinstance(q, dict): continue
            try: s.do(q)
            except (GLib.Error, KeyError, TypeError, ValueError): say({'said': 'failed', 'id': q.get('id') if known_id(q.get('id')) else ''})      # no word on what it was: nothing of the phone goes to a log
            s.soon()
        return True
    def run(s):
        s.show()
        GLib.io_add_watch(0, 0, GLib.IOCondition.IN | GLib.IOCondition.HUP, s.read); s.loop.run()

if __name__ == '__main__':
    if sys.argv[1:] != ['watch']: sys.exit(__doc__)
    try: Phone().run()
    except GLib.Error: say({'state': 'missing', 'devices': []})      # no bus at all
    except KeyboardInterrupt: pass
