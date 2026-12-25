#!/usr/bin/env python3
"""The calendar: one .ics file (RFC 5545) per entry in ~/.local/share/avela-calendar, open to other programs.
calendar.py serve            answers one JSON request per line, and says when a reminder is due
calendar.py list FROM TO     what happens from one day to another, as JSON
calendar.py save | delete | undo | done ...    the same requests, the JSON as the argument
"""
import sys, os
# this folder must not come first in the search: the file bears the name of a module of Python's own
if sys.path and os.path.realpath(sys.path[0] or '.') == os.path.dirname(os.path.realpath(__file__)): sys.path.pop(0)
import fcntl, json, re, select, stat, time, uuid
from datetime import date, datetime, timedelta, timezone, tzinfo
from zoneinfo import ZoneInfo
HOME = os.path.expanduser('~')
FOLDER = os.environ.get('XDG_DATA_HOME', HOME + '/.local/share') + '/avela-calendar'      # beside Avela, so that removing Avela leaves it alone
STATE = os.environ.get('XDG_STATE_HOME', HOME + '/.local/state') + '/avela'
UTC, DAY, ZERO = timezone.utc, timedelta(days=1), timedelta(0)
NAMES = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU']
BIG = 4 << 20       # a larger file is not an entry

# ---- text of the files

class Prop:
    """one line: NAME;KEY=VALUE:value"""
    def __init__(self, name, value, params=None, raw=None): self.name, self.value, self.params, self.raw = name.upper(), value, params or {}, raw
    def line(self):
        if self.raw is not None: return self.raw
        return self.name + ''.join(f';{k}="{v}"' if re.search('[:;,]', v) else f';{k}={v}' for k, v in self.params.items()) + ':' + self.value
class Comp:
    def __init__(self, name, items=None): self.name, self.items = name.upper(), items or []
    def subs(self, *names): return [x for x in self.items if isinstance(x, Comp) and (not names or x.name in names)]
    def props(self, name): return [x for x in self.items if isinstance(x, Prop) and x.name == name]
    def get(self, name): return next(iter(self.props(name)), None)
    def text(self, name): p = self.get(name); return plain(p.value) if p else ''
    def put(self, name, value, params=None):
        """change, add or (None) remove a line, at the place where it was"""
        at = next((i for i, x in enumerate(self.items) if isinstance(x, Prop) and x.name == name), None)
        self.items = [x for x in self.items if not (isinstance(x, Prop) and x.name == name)]
        if value is None: return
        if at is None: at = next((i for i, x in enumerate(self.items) if isinstance(x, Comp)), len(self.items))
        self.items.insert(at, Prop(name, value, params))
    def lines(self): return ['BEGIN:' + self.name] + [l for x in self.items for l in (x.lines() if isinstance(x, Comp) else [x.line()])] + ['END:' + self.name]

def plain(v): return re.sub(r'\\(.)', lambda m: '\n' if m[1] in 'nN' else m[1], v)
def quoted(v): return v.replace('\\', '\\\\').replace(';', '\\;').replace(',', '\\,').replace('\r\n', '\n').replace('\r', '\n').replace('\n', '\\n')
def fold(line):
    """lines of at most 75 bytes, never cut inside a letter"""
    out, now, room = [], '', 75
    for c in line:
        n = len(c.encode())
        if n > room: out.append(now); now, room = ' ', 74
        now += c; room -= n
    return '\r\n'.join(out + [now])
def write(cal): return '\r\n'.join(map(fold, cal.lines())) + '\r\n'

LINE = re.compile(r'([A-Za-z0-9.-]+)((?:;[^=:;"]+=(?:[^":;]|"[^"]*")*)*):(.*)', re.S)
def parse(data):
    """the VCALENDARs of a file. Lines that make no sense are kept as they are; what is not closed ends with the file."""
    data = re.sub(rb'(\r\n|\r|\n)[ \t]', b'', data.replace(b'\0', b''))
    try: text = data.decode('utf-8-sig')
    except UnicodeDecodeError: text = data.decode('cp1252', 'replace')
    root = Comp(''); open_ = [root]
    for raw in re.split(r'\r\n|\r|\n', text):
        if not raw.strip(): continue
        m = LINE.fullmatch(raw.strip() if raw[:1].isspace() else raw)
        if not m:
            if len(open_) > 1: open_[-1].items.append(Prop('', '', raw=raw))
            continue
        name, value = m[1].rpartition('.')[2].upper(), m[3]
        if name == 'BEGIN':
            c = Comp(value.strip()); open_[-1].items.append(c)
            if len(open_) > 20: raise ValueError('nested too deeply')
            open_.append(c)
        elif name == 'END':
            v = value.strip().upper()
            while len(open_) > 1 and any(c.name == v for c in open_[1:]):
                if open_.pop().name == v: break
        else: open_[-1].items.append(Prop(name, value, {k.upper(): v for k, _, v in (x.replace('"', '').partition('=') for x in re.findall(r';((?:"[^"]*"|[^";])+)', m[2]))}, raw))
    cals = root.subs('VCALENDAR')
    loose = root.subs('VEVENT', 'VTODO', 'VJOURNAL')      # some programs leave the frame out
    return cals + ([Comp('VCALENDAR', loose)] if loose else [])

# ---- time

def local():
    """the time zone of this computer, asked anew each time: people travel"""
    name = os.environ.get('TZ', '').lstrip(':')
    if not name:
        link = os.path.realpath('/etc/localtime'); name = link.partition('zoneinfo/')[2]
    name = re.sub(r'^(posix|right)/', '', name)
    try: return ZoneInfo(name)
    except (KeyError, ValueError, OSError):
        try:
            with open('/etc/localtime', 'rb') as f: return ZoneInfo.from_file(f)
        except (ValueError, OSError): return UTC
def aware(naive, zone):
    """a time on the wall; one that a clock change skips moves on by the hour that is missing"""
    return naive.replace(tzinfo=zone).astimezone(UTC).astimezone(zone)
def moment(value, zone):
    """'20261225' is a date, '20261225T140000' a time in the zone, with Z in UTC"""
    m = re.fullmatch(r'(\d{4})-?(\d\d)-?(\d\d)(?:T(\d\d):?(\d\d):?(\d\d)?(?:[.,]\d+)?(Z|[+-]\d{4})?)?', value.strip().upper())
    if not m: raise ValueError('no date: ' + value[:40])
    y, mo, d = int(m[1]), int(m[2]), int(m[3])
    if m[4] is None: return date(y, mo, d)
    t = datetime(y, mo, d, int(m[4]), int(m[5]), min(59, int(m[6] or 0)))
    if m[7] == 'Z': return t.replace(tzinfo=UTC)
    if m[7]: return t.replace(tzinfo=timezone(offset(m[7])))
    return aware(t, zone)
def offset(v):
    m = re.fullmatch(r'([+-]?)(\d\d)(\d\d)(\d\d)?', v.strip())
    if not m: raise ValueError('no offset')
    return (-1 if m[1] == '-' else 1) * timedelta(hours=int(m[2]), minutes=int(m[3]), seconds=int(m[4] or 0))
def span(v):
    m = re.fullmatch(r'([+-]?)P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?', v.strip().upper())
    if not m: raise ValueError('no duration')
    w, d, h, mi, s = (int(x or 0) for x in m.groups()[1:])
    return (-1 if m[1] == '-' else 1) * timedelta(weeks=w, days=d, hours=h, minutes=mi, seconds=s)

class Drawn(tzinfo):
    """a zone Python does not know, as the file itself describes it"""
    def __init__(self, comp):
        self.parts = []
        for c in comp.subs('STANDARD', 'DAYLIGHT'):
            s = moment(c.get('DTSTART').value.rstrip('Zz'), UTC); s = s.replace(tzinfo=None) if isinstance(s, datetime) else datetime(s.year, s.month, s.day)
            r = c.get('RRULE')
            self.parts.append((s, r and Rule(r.value), offset(c.get('TZOFFSETFROM').value), offset(c.get('TZOFFSETTO').value), [moment(v, UTC).replace(tzinfo=None) for p in c.props('RDATE') for v in p.value.split(',') if 'T' in v.upper()]))
        if not self.parts: raise ValueError('empty zone')
        self.years = {}
    def changes(self, year):
        if year not in self.years:
            r = []
            for s, rule, a, b, more in self.parts:
                if rule and s.year <= year:
                    for t in rule.times(s, datetime(year, 12, 31, 23), since=datetime(year, 1, 1) - timedelta(days=400)): r.append((t, a, b))
                r += [(t, a, b) for t in [s, *more] if t.year <= year]
            self.years[year] = sorted(r, key=lambda x: x[0])
        return self.years[year]
    def utcoffset(self, t):
        naive = t.replace(tzinfo=None); now = None
        for at, a, b in self.changes(naive.year):
            if at + (min if t.fold else max)(ZERO, b - a) <= naive: now = b      # fold: the second reading of an hour that comes twice
            elif now is None: now = a
        return now
    def dst(self, t): return ZERO
    def tzname(self, t): return None
    def fromutc(self, t):
        naive = t.replace(tzinfo=None); now = None
        for at, a, b in self.changes(naive.year):
            if at - a <= naive: now = b
            elif now is None: now = a
        r = naive + now
        back = r.replace(tzinfo=self); return back if back.utcoffset() == now else back.replace(fold=1)

def zone_of(tzid, cal):
    """a name Python knows (also inside a longer one), else the description in the file, else the time here"""
    parts = tzid.strip('/').split('/')
    for i in range(len(parts)):
        try: return ZoneInfo('/'.join(parts[i:]))
        except (KeyError, ValueError, OSError): pass
    for c in cal.subs('VTIMEZONE'):
        if c.text('TZID') == tzid:
            try: z = Drawn(c); z.key = tzid; z.utcoffset(datetime(2026, 1, 1)); return z
            except (ValueError, AttributeError, TypeError, OverflowError): break
    return local()
def when(p, cal): return moment(p.value, zone_of(p.params['TZID'], cal) if 'TZID' in p.params else local())

def turns(zone, year):
    """the clock changes of a year: (UTC, before, after)"""
    r = []; t = datetime(year, 1, 1, tzinfo=UTC); off = lambda x: x.astimezone(zone).utcoffset()
    while t.year == year:
        a, b = 0, 7 * 1440
        if off(t) != off(t + 7 * DAY):
            while b - a > 1:
                m = (a + b) // 2
                if off(t + timedelta(minutes=m)) == off(t): a = m
                else: b = m
            at = t + timedelta(minutes=b); r.append((at, off(t), off(at)))
        t += 7 * DAY
    return [x for x in r if x[0].year == year]
def describe(zone, year):
    """a VTIMEZONE, which every file with a named zone must carry"""
    def off(d): s = int(d.total_seconds()); a = abs(s); return ('-' if s < 0 else '+') + f'{a // 3600:02}{a // 60 % 60:02}' + (f'{a % 60:02}' if a % 60 else '')
    def part(at, a, b, rule=None):
        kind = 'DAYLIGHT' if at.astimezone(zone).dst() else 'STANDARD'
        return Comp(kind, [Prop('DTSTART', f'{(at + a):%Y%m%dT%H%M%S}'), *([Prop('RRULE', rule)] if rule else []), Prop('TZOFFSETFROM', off(a)), Prop('TZOFFSETTO', off(b))])
    def place(at, a): w = (at + a).replace(tzinfo=None); return w.month, w.weekday(), (w.day - 1) // 7 + 1, (w + 7 * DAY).month != w.month, w.time()
    first = turns(zone, year - 1); items = []
    if not first: at = datetime(year - 1, 1, 1, tzinfo=UTC); o = at.astimezone(zone).utcoffset(); items = [part(at - o, o, o)]
    ahead = [turns(zone, y) for y in range(year, year + 6)]
    for i, (at, a, b) in enumerate(first):
        p = place(at, a); same = [place(*y[i][:2]) if len(y) == len(first) and y[i][1:] == (a, b) else None for y in ahead]
        rule = None
        if all(q and q[:2] == p[:2] and q[4] == p[4] for q in same):
            if all(q[3] for q in [p, *same]): rule = '-1'
            elif len({q[2] for q in [p, *same]}) == 1: rule = str(p[2])
        items.append(part(at, a, b, rule and f'FREQ=YEARLY;BYMONTH={p[0]};BYDAY={rule}{NAMES[p[1]]}'))
    if first and not all(x.get('RRULE') for x in items) or not first and any(ahead):
        items = [x for x in items if not x.get('RRULE')] if not first else [part(*t) for t in first]
        items += [part(*t) for y in range(year, year + 12) for t in turns(zone, y)]       # no simple rule: one by one
    return Comp('VTIMEZONE', [Prop('TZID', zone.key), *items])
def stamp(cal, name, comp, m):
    """write a date or a time into an entry, with its zone"""
    if not isinstance(m, datetime): return comp.put(name, f'{m:%Y%m%d}', {'VALUE': 'DATE'})
    key = getattr(m.tzinfo, 'key', None)
    if m.tzinfo is UTC or key in (None, 'UTC', 'Etc/UTC'): return comp.put(name, f'{m.astimezone(UTC):%Y%m%dT%H%M%SZ}')
    known = [c for c in cal.subs('VTIMEZONE') if c.text('TZID') == key]
    if known and isinstance(m.tzinfo, ZoneInfo) and not any(x.get('DTSTART') and x.get('DTSTART').value[:4] < f'{m.year:04}' for c in known for x in c.subs()): cal.items = [x for x in cal.items if x not in known]; known = []      # it begins too late
    if not known:
        cal.items.insert(next((i for i, x in enumerate(cal.items) if isinstance(x, Comp)), len(cal.items)), describe(m.tzinfo, m.year))
    comp.put(name, f'{m:%Y%m%dT%H%M%S}', {'TZID': key})

# ---- repeats

class Rule:
    KEYS = {'FREQ', 'INTERVAL', 'COUNT', 'UNTIL', 'WKST', 'BYDAY', 'BYMONTHDAY', 'BYMONTH', 'BYSETPOS', 'BYYEARDAY', 'BYWEEKNO'}
    def __init__(self, text):
        d = dict(x.strip().upper().split('=', 1) for x in text.strip(' ;').split(';')); self.d = d
        self.freq = d.get('FREQ')
        if self.freq not in ('DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY') or set(k for k in d if not k.startswith('X-')) - self.KEYS: raise ValueError('a rule this calendar does not know')
        nums = lambda k: [int(x) for x in d[k].split(',')] if d.get(k) else []
        self.every = int(d.get('INTERVAL', 1)); self.count = int(d['COUNT']) if 'COUNT' in d else None; self.until = d.get('UNTIL')
        if self.every < 1: raise ValueError('no interval')
        if self.until: moment(self.until, UTC)
        self.week = NAMES.index(d.get('WKST', 'MO')); self.month, self.mday, self.yday, self.pos, self.weekno = map(nums, ('BYMONTH', 'BYMONTHDAY', 'BYYEARDAY', 'BYSETPOS', 'BYWEEKNO'))
        self.days = []
        for x in d['BYDAY'].split(',') if d.get('BYDAY') else []:
            m = re.fullmatch(r'([+-]?\d{1,2})?(MO|TU|WE|TH|FR|SA|SU)', x)
            if not m: raise ValueError('no weekday')
            self.days.append((int(m[1] or 0), NAMES.index(m[2])))
    def period(self, s, n):
        """the days of period n, counted from the one that holds the start"""
        if self.freq == 'DAILY': return [s + n * DAY]
        if self.freq == 'WEEKLY': m = s - ((s.weekday() - self.week) % 7) * DAY + 7 * n * DAY; return [m + i * DAY for i in range(7)]
        if self.freq == 'MONTHLY': y, m = divmod(s.year * 12 + s.month - 1 + n, 12); a = date(y, m + 1, 1); b = date(y + m // 11, (m + 1) % 12 + 1, 1)
        else:
            a, b = date(s.year + n, 1, 1), date(s.year + n + 1, 1, 1)
            if self.weekno: a -= 3 * DAY; b += 3 * DAY
        return [a + i * DAY for i in range((b - a).days)]
    def fits(self, x, s, monthly):
        end = (x.replace(day=28) + 4 * DAY).replace(day=1) - DAY
        if self.month and x.month not in self.month: return False
        if self.mday and x.day not in self.mday and x.day - end.day - 1 not in self.mday: return False
        if self.yday:
            n = x.timetuple().tm_yday; whole = date(x.year, 12, 31).timetuple().tm_yday
            if n not in self.yday and n - whole - 1 not in self.yday: return False
        if self.weekno and x.isocalendar()[1] not in [w if w > 0 else date(x.isocalendar()[0], 12, 28).isocalendar()[1] + 1 + w for w in self.weekno]: return False
        if self.days:
            for n, d in self.days:
                if x.weekday() != d: continue
                if n == 0 or self.freq in ('DAILY', 'WEEKLY'): return True
                if monthly: i, last = x.day, end.day
                else: i, last = x.timetuple().tm_yday, date(x.year, 12, 31).timetuple().tm_yday
                if (n > 0 and (i - 1) // 7 + 1 == n) or (n < 0 and (last - i) // 7 + 1 == -n): return True
            return False
        if self.freq == 'WEEKLY' or self.weekno: return x.weekday() == s.weekday()
        if self.freq == 'MONTHLY': return bool(self.mday) or x.day == s.day
        if self.freq == 'YEARLY' and not self.mday and not self.yday: return x.day == s.day and (bool(self.month) or x.month == s.month)
        return True
    def times(self, start, stop, since=None, until=None):
        """the times on the wall from `start` to `stop`; those before `since` may be left out. `until(t)` says whether t is still inside the rule."""
        s, clock, n, seen = start.date(), start.time(), 0, 0
        if since and since > start and self.count is None:       # go straight to the time in question
            gap = {'DAILY': (since.date() - s).days, 'WEEKLY': (since.date() - s).days // 7, 'MONTHLY': (since.year - s.year) * 12 + since.month - s.month, 'YEARLY': since.year - s.year}[self.freq]
            n = max(0, gap // self.every - 1)
        if until is None and self.until: end = moment(self.until, UTC); end = end.replace(tzinfo=None) if isinstance(end, datetime) else datetime.combine(end, datetime.max.time()); until = lambda t: t <= end
        while True:
            try: days = self.period(s, n * self.every)
            except (ValueError, OverflowError): return
            hit = [x for x in days if self.fits(x, s, self.freq == 'MONTHLY' or bool(self.month))] if self.freq != 'YEARLY' or self.month or self.mday or self.yday or self.weekno or self.days else self.year(s, days[0].year)
            if self.pos: hit = sorted({hit[p - 1 if p > 0 else p] for p in self.pos if p and abs(p) <= len(hit)})
            for x in hit:
                t = datetime.combine(x, clock)
                if t < start: continue
                if t > stop or until and not until(t): return
                seen += 1
                if self.count is not None and seen > self.count: return
                yield t
            if days[0] > stop.date(): return
            n += 1
    @staticmethod
    def year(s, y):
        try: return [s.replace(year=y)]
        except ValueError: return []

# ---- entries

class Entry:
    """one UID of a file: the entry itself and the single days that differ from it"""
    def __init__(self, file, cal, comps):
        self.file, self.cal = file, cal
        self.main = next((c for c in comps if not c.get('RECURRENCE-ID')), None)
        self.other = [c for c in comps if c.get('RECURRENCE-ID')]
        c = self.lead = self.main or self.other[0]
        self.uid, self.todo = c.text('UID'), c.name == 'VTODO'
        self.start, self.length = self.time(c)
        self.whole = not isinstance(self.start, datetime)
        r = c.get('RRULE') if self.main else None; self.rule = None; self.odd = False
        if r:
            try: self.rule = Rule(r.value)
            except (ValueError, KeyError): self.odd = True
        self.id = file + '/' + self.uid
    def time(self, c):
        a, b = c.get('DTSTART'), c.get('DUE' if c.name == 'VTODO' else 'DTEND'); d = c.get('DURATION')
        if not a and not b: raise ValueError('no date')
        s, e = a and when(a, self.cal), b and when(b, self.cal)
        if s is None: return e, ZERO if isinstance(e, datetime) else DAY
        if e is not None and isinstance(e, datetime) != isinstance(s, datetime): e = None
        if e is None and d: e = s + span(d.value)
        if c.name == 'VTODO':       # it stands on the day when it is due
            return (e if e is not None else s), (ZERO if isinstance(s, datetime) else DAY)
        if e is None: return s, ZERO if isinstance(s, datetime) else DAY
        return s, max(ZERO if isinstance(s, datetime) else DAY, e.astimezone(UTC) - s.astimezone(UTC) if isinstance(s, datetime) else e - s)
    def wall(self): return self.start.replace(tzinfo=None) if not self.whole else datetime(self.start.year, self.start.month, self.start.day)
    def back(self, t): return t.date() if self.whole else aware(t.replace(fold=0), self.start.tzinfo)
    def same(self, m):
        """days and times of one kind, to compare them"""
        if self.whole: return m.date() if isinstance(m, datetime) else m
        return m.astimezone(UTC) if isinstance(m, datetime) else m
    def inside(self):
        u = self.rule.until
        if not u: return None
        m = moment(u, UTC if self.whole else self.start.tzinfo)
        if self.whole or not isinstance(m, datetime): d = m.date() if isinstance(m, datetime) else m; return lambda t: t.date() <= d
        return lambda t: self.back(t) <= m
    def all(self, a, b):
        """(start, length, component, id of the day) for what touches the time from a to b, both UTC"""
        zone = UTC if self.whole else self.start.tzinfo; room = self.length + 2 * DAY
        try: lo, hi = (a - room).astimezone(zone).replace(tzinfo=None), (b + 2 * DAY).astimezone(zone).replace(tzinfo=None)
        except OverflowError: return
        starts = [self.start] if self.main else []
        if self.rule: starts = [self.back(t) for t in self.rule.times(self.wall(), hi, lo, self.inside())]
        for p in self.main.props('RDATE') if self.main else []:
            for v in p.value.split(','):
                try: m = moment(v.split('/')[0], zone_of(p.params['TZID'], self.cal) if 'TZID' in p.params else local())
                except ValueError: continue
                if isinstance(m, datetime) == (not self.whole): starts.append(m)
        out = set()
        for p in self.main.props('EXDATE') if self.main else []:
            for v in p.value.split(','):
                try: m = moment(v, zone_of(p.params['TZID'], self.cal) if 'TZID' in p.params else local())
                except ValueError: continue
                out.add(self.same(m))
        for c in self.other:
            try: out.add(self.same(when(c.get('RECURRENCE-ID'), self.cal)))
            except ValueError: continue
            try: s, n = self.time(c)
            except ValueError: s, n = when(c.get('RECURRENCE-ID'), self.cal), self.length
            yield s, n, c, self.name(when(c.get('RECURRENCE-ID'), self.cal))
        seen = set()
        for s in starts:
            k = self.same(s)
            if k in out or k in seen or not self.whole and s.date() in out: continue
            seen.add(k); yield s, self.length, self.main, self.name(s)
    def name(self, m): return f'{m.astimezone(UTC):%Y%m%dT%H%M%SZ}' if isinstance(m, datetime) else f'{m:%Y%m%d}'

    def repeat(self):
        """the rule in the words of the editor"""
        none = {'kind': 'none', 'days': [], 'until': None}
        if not self.main or not self.main.get('RRULE'): return none if not self.main or not self.main.get('RDATE') else {**none, 'kind': 'other'}
        if not self.rule: return {**none, 'kind': 'other'}
        d = {k: v for k, v in self.rule.d.items() if k not in ('UNTIL', 'WKST') and (k, v) != ('INTERVAL', '1')}; f = d.pop('FREQ'); s = self.start; until = None
        if self.rule.until:
            m = moment(self.rule.until, UTC if self.whole else self.start.tzinfo)
            until = (m.astimezone(self.start.tzinfo).date() if isinstance(m, datetime) and not self.whole else m.date() if isinstance(m, datetime) else m).isoformat()
        r = {'days': [], 'until': until}
        if f == 'WEEKLY' and list(d) == ['BYDAY'] and all(n == 0 for n, _ in self.rule.days):
            days = sorted({x for _, x in self.rule.days}); return {**r, 'kind': 'weekly'} if days == [s.weekday()] else {**r, 'kind': 'days', 'days': days}
        if not d or f == 'MONTHLY' and d in ({'BYMONTHDAY': str(s.day)}, late(s.day)) or f == 'YEARLY' and d in ({'BYMONTH': str(s.month), 'BYMONTHDAY': str(s.day)}, {'BYMONTH': str(s.month)}, {'BYMONTH': '2', **late(29)}): return {**r, 'kind': f.lower()}
        return {**none, 'kind': 'other', 'until': until}
    def early(self, c):
        """a task of another program may begin before it is due"""
        a, b = c.get('DTSTART'), c.get('DUE')
        if c.name != 'VTODO' or not a or not b: return ZERO
        a, b = when(a, self.cal), when(b, self.cal); return b.astimezone(UTC) - a.astimezone(UTC) if isinstance(a, datetime) and isinstance(b, datetime) else ZERO if isinstance(a, datetime) or isinstance(b, datetime) else b - a
    def reminder(self):
        """minutes before the start, None without one, 'other' for what the editor does not know"""
        al = self.lead.subs('VALARM')
        if not al: return None
        t = al[0].get('TRIGGER'); end = t and t.params.get('RELATED', '').upper() == 'END'
        try: return 'other' if len(al) > 1 or t is None or (not end and self.early(self.lead) if self.todo else end) else int(-span(t.value).total_seconds() // 60)
        except ValueError: return 'other'
    def alarms(self, c, s, n):
        for a in c.subs('VALARM'):
            t = a.get('TRIGGER')
            if a.text('ACTION').upper() == 'EMAIL' or not t: continue
            end = t.params.get('RELATED', '').upper() == 'END'; more = ZERO if end and self.todo else n if end else -self.early(c)
            try:
                d = span(t.value)
                if not isinstance(s, datetime): yield aware(datetime(s.year, s.month, s.day) + more + d, local())
                elif 'T' in t.value.upper(): yield s.astimezone(UTC) + more + d
                else: yield aware((s.astimezone(UTC) + more).astimezone(s.tzinfo).replace(tzinfo=None) + d, s.tzinfo)      # whole days are days on the wall
            except ValueError:
                try: m = moment(t.value, UTC)
                except ValueError: continue
                if isinstance(m, datetime): yield m
    def show(self, s, n, c, rid):
        """one occurrence, in the time of this computer"""
        zone = local(); done = c.text('STATUS').upper() == 'COMPLETED' or bool(self.todo and c.get('COMPLETED'))
        if isinstance(s, datetime):
            a, b = s.astimezone(zone), (s.astimezone(UTC) + n).astimezone(zone)
            first, last = a.date(), (b - timedelta(seconds=1)).date() if b > a else a.date(); text = lambda x: f'{x:%Y-%m-%dT%H:%M}'
            begin, end, at = text(a), text(b), a.timestamp()
            m = self.start.astimezone(zone); base = [text(m), text((m.astimezone(UTC) + self.length).astimezone(zone))]
        else:
            first, last = s, s + n - DAY; begin, end, at = f'{first}T00:00', f'{last}T00:00', aware(datetime(s.year, s.month, s.day), zone).timestamp()
            base = [f'{self.start}T00:00', f'{self.start + self.length - DAY}T00:00']
        pick = lambda k: c.text(k) or self.lead.text(k)
        return {'id': self.id, 'day': rid, 'title': pick('SUMMARY'), 'text': pick('DESCRIPTION'), 'colour': pick('COLOR').lower(), 'todo': self.todo, 'done': done, 'allday': not isinstance(s, datetime),
                'start': begin, 'end': end, 'first': str(first), 'last': str(last), 'at': int(at), 'series': bool(self.main and (self.main.get('RRULE') or self.main.get('RDATE'))), 'base': base, 'repeat': self.repeat(), 'remind': self.reminder()}

def late(day):
    """the 29th to the 31st: the last day in months that are shorter"""
    return {'BYMONTHDAY': ','.join(map(str, range(28, day + 1))), 'BYSETPOS': '-1'} if day > 28 else {'BYMONTHDAY': str(day)}

# ---- the folder

class Files:
    def __init__(self): self.known, self.bad, self.version = {}, [], 0
    def look(self):
        """read what is new or changed"""
        now, changed = {}, False
        try: names = sorted(e.name for e in os.scandir(FOLDER) if e.name.lower().endswith('.ics') and e.name[0] != '.')
        except OSError: names = []
        self.bad = []; zone = str(local())
        for n in names:
            try:
                st = os.stat(f'{FOLDER}/{n}'); mark = (st.st_mtime_ns, st.st_size, st.st_ino, zone)
                if n in self.known and self.known[n][0] == mark: now[n] = self.known[n]
                else: changed = True; now[n] = (mark, *self.read(n))
                if now[n][3]: self.bad.append(n)
            except OSError: self.bad.append(n)
        self.version += changed or now.keys() != self.known.keys(); self.known = now
    def raw(self, n):
        p = f'{FOLDER}/{n}'; st = os.stat(p)
        if not stat.S_ISREG(st.st_mode) or st.st_size > BIG: raise OSError('not an entry')
        with open(p, 'rb') as f: return f.read(BIG)
    def read(self, n):
        """(calendars, entries, whether something could not be read)"""
        try: cals = parse(self.raw(n))
        except (OSError, ValueError): return [], [], True
        got, bad = [], not cals
        for cal in cals:
            groups = {}
            for c in cal.subs('VEVENT', 'VTODO', 'VJOURNAL'): groups.setdefault((c.name, c.text('UID')), []).append(c)
            for g in groups.values():
                try:
                    if not any(c.get(k) for c in g for k in ('DTSTART', 'DUE', 'DTEND')): continue      # a note or a task without a day
                    e = Entry(n, cal, g); got.append(e)
                except (ValueError, KeyError, TypeError, OverflowError, AttributeError): bad = True
        return cals, got, bad
    def entries(self): return [e for k in self.known.values() for e in k[2]]
    def find(self, ident):
        n = str(ident).partition('/')[0]
        if n != os.path.basename(n) or n[:1] == '.' or not n.lower().endswith('.ics'): raise ValueError('no such entry')
        self.look()
        e = next((e for e in (self.known.get(n) or (0, [], []))[2] if e.id == ident), None)
        if not e: raise ValueError('no such entry')
        return e
    def keep(self, n, cals):
        os.makedirs(FOLDER, mode=0o700, exist_ok=True)
        replace(os.path.realpath(f'{FOLDER}/{n}'), ''.join(write(c) for c in cals).encode())
        self.known.pop(n, None)
    def cals(self, n): return self.known[n][1]

def replace(path, data):
    """all of it or nothing, also when the power goes"""
    tmp = f'{os.path.dirname(path)}/.{os.path.basename(path)}.{os.getpid()}.new'
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o600)
    try:
        with os.fdopen(fd, 'wb') as f: f.write(data); f.flush(); os.fsync(f.fileno())
        os.replace(tmp, path)
    except BaseException:
        try: os.unlink(tmp)
        except OSError: pass
        raise
files = Files()

# ---- requests

def listing(q):
    a, b = date.fromisoformat(q['from']), date.fromisoformat(q['to'])
    if not 0 <= (b - a).days <= 800: raise ValueError('too long')
    files.look(); zone = local(); r = []
    lo, hi = (aware(datetime(d.year, d.month, d.day), zone).astimezone(UTC) for d in (a, b + DAY))
    for e in files.entries():
        try:
            got = [e.show(*o) for o in e.all(lo, hi) if o[2].text('STATUS').upper() != 'CANCELLED']
            r += [x for x in got if x['first'] <= str(b) and x['last'] >= str(a)]
        except (ValueError, KeyError, TypeError, OverflowError, AttributeError): files.bad.append(e.file)
    r.sort(key=lambda x: (x['first'], not x['allday'], x['at'], x['title'].lower(), x['id']))
    return {'entries': r, 'bad': sorted(set(files.bad))}

def clean(v, most, lines=False): return re.sub(r'[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]' if lines else r'[\x00-\x1f\x7f]+', '' if lines else ' ', str(v or '').encode('utf-8', 'replace').decode()).strip()[:most]
def clock(v):
    m = re.fullmatch(r'(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d)', str(v))
    if not m or not 1900 <= int(m[1]) <= 2999: raise ValueError('no time')
    return datetime(*map(int, m.groups()))
def rule_text(q, start, whole):
    """the rule for the choices of the editor, and the first day that fits it"""
    kind = q.get('kind', 'none'); days = sorted({int(x) for x in q.get('days') or [] if 0 <= int(x) <= 6}); s = start
    if kind == 'none': return None, s
    if kind == 'days':
        if not days: return None, s
        while s.weekday() not in days: s += DAY
        r = 'FREQ=WEEKLY;BYDAY=' + ','.join(NAMES[d] for d in days)
    elif kind == 'monthly': r = 'FREQ=MONTHLY' + (''.join(f';{k}={v}' for k, v in late(s.day).items()) if s.day > 28 else '')
    elif kind == 'yearly': r = 'FREQ=YEARLY' + (';BYMONTH=2;BYMONTHDAY=28,29;BYSETPOS=-1' if (s.month, s.day) == (2, 29) else '')
    elif kind in ('daily', 'weekly'): r = 'FREQ=' + kind.upper()
    else: raise ValueError('no such repeat')
    if q.get('until'):
        u = max(date.fromisoformat(q['until']), s.date())
        # a rule for times ends at a time in UTC: the last second of that day
        r += ';UNTIL=' + (f'{u:%Y%m%d}' if whole else f'{(aware(datetime(u.year, u.month, u.day, 23, 59, 59), s.tzinfo)).astimezone(UTC):%Y%m%dT%H%M%SZ}')
    return r, s
def alarm(minutes, title, todo_due):
    s = -int(minutes) * 60; a = abs(s); d, h, m = a // 86400, a // 3600 % 24, a // 60 % 60
    t = ('-' if s < 0 else '') + 'P' + (f'{d}D' if d else '') + ('T' + (f'{h}H' if h else '') + (f'{m}M' if m else '') if h or m else '' if d else 'T0S')
    return Comp('VALARM', [Prop('ACTION', 'DISPLAY'), Prop('DESCRIPTION', quoted(title)), Prop('TRIGGER', t, {'RELATED': 'END'} if todo_due else None)])
def touched(c, new=False):
    now = f'{datetime.now(UTC):%Y%m%dT%H%M%SZ}'; c.put('DTSTAMP', now); c.put('LAST-MODIFIED', now)
    if not new and c.get('SEQUENCE'):
        try: c.put('SEQUENCE', str(int(c.get('SEQUENCE').value) + 1))
        except ValueError: c.put('SEQUENCE', '1')

def save(q):
    """a new entry, or changes to one. Only what is different is written, so that whatever other programs keep in the file stays."""
    title = clean(q.get('title'), 500)
    if not title: raise ValueError('no title')
    text, whole, todo = clean(q.get('text'), 20000, True), bool(q.get('allday')), bool(q.get('todo'))
    s, e = clock(q['start']), clock(q.get('end') or q['start'])
    if whole: s, e = s.replace(hour=0, minute=0), e.replace(hour=0, minute=0)
    if todo: e = s
    if e < s: raise ValueError('it ends before it starts')
    colour = clean(q.get('colour'), 30).lower()
    if not re.fullmatch('[a-z]*', colour) and not q.get('id'): raise ValueError('no such colour')
    remind = q.get('remind'); rep = q.get('repeat') or {'kind': 'none'}
    if remind not in (None, 'other'): remind = max(-1440, min(int(remind), 40320))
    text_ = lambda m: f'{m:%Y-%m-%dT%H:%M}'
    if q.get('id'):
        en = files.find(q['id']); cal, c, n = en.cal, en.lead, en.file; cals = files.cals(n)
        was = en.show(en.start, en.length, c, ''); wall_zone = en.start.tzinfo if not en.whole and getattr(en.start.tzinfo, 'key', None) else local()
    else:
        n, was, en = f'{uuid.uuid4()}.ics', None, None; now = f'{datetime.now(UTC):%Y%m%dT%H%M%SZ}'
        c = Comp('VTODO' if todo else 'VEVENT', [Prop('UID', n[:-4]), Prop('CREATED', now)])
        cal = Comp('VCALENDAR', [Prop('VERSION', '2.0'), Prop('PRODID', '-//Avela//Calendar//EN'), c]); cals = [cal]; wall_zone = local()
    if not was or clean(was['title'], 500) != title: c.put('SUMMARY', quoted(title))
    if not was or clean(was['text'], 20000, True) != text: c.put('DESCRIPTION', quoted(text) if text else None)
    if not was or was['colour'] != colour: c.put('COLOR', colour or None)
    base = was and (was['allday'], was['base'][0], was['base'][1] if not was['todo'] else was['base'][0], was['todo'])
    moved = base != (whole, text_(s), text_(e), todo)
    again = not was or moved and rep.get('kind') != 'other' or was['repeat'] != {'kind': rep.get('kind', 'none'), 'days': sorted(rep.get('days') or []), 'until': rep.get('until')}
    if was and rep.get('kind') == 'other' and was['repeat']['kind'] == 'other': again = False
    if moved or again:
        zone = UTC if whole else wall_zone
        a, b = (s.date(), e.date() + DAY) if whole else (aware(s, local()).astimezone(wall_zone), aware(e, local()).astimezone(wall_zone))
        rule = None
        if again:
            rule, first = rule_text(rep, datetime(a.year, a.month, a.day) if whole else a, whole); move = first - (datetime(a.year, a.month, a.day) if whole else a)
            if move: a, b = a + move, b + move
            if not whole and move: a, b = aware(a.replace(tzinfo=None), wall_zone), aware(b.replace(tzinfo=None), wall_zone)
        c.name = 'VTODO' if todo else 'VEVENT'
        shift = None if not was or not en.main else (en.wall(), datetime(a.year, a.month, a.day) if whole else a.replace(tzinfo=None))
        old = c.get('RRULE') and c.get('RRULE').value
        for k in ('DTSTART', 'DTEND', 'DUE', 'DURATION'): c.put(k, None)
        if todo and not (rule or not again and old): stamp(cal, 'DUE', c, a)
        else:
            stamp(cal, 'DTSTART', c, a)
            if not todo and (b != a): stamp(cal, 'DTEND', c, b)
        if again: c.put('RRULE', rule); c.put('RDATE', None)
        if again and not rule: c.put('EXDATE', None); cal.items = [x for x in cal.items if x not in en.other] if en else cal.items
        elif shift and shift[0] != shift[1] or was and whole != was['allday']: follow(en, cal, c, shift, whole, wall_zone, todo)
        for x in en.other if en else []: x.name = c.name
    ends = todo and not c.get('DTSTART')
    if not was or was['remind'] != remind or moved and todo != was['todo'] or ends != any(a.get('TRIGGER') and a.get('TRIGGER').params.get('RELATED') == 'END' for a in c.subs('VALARM')) and todo or was['title'] != title:
        if remind != 'other':
            c.items = [x for x in c.items if not (isinstance(x, Comp) and x.name == 'VALARM')]
            if remind is not None: c.name = 'VEVENT' if c.name == 'VJOURNAL' else c.name; c.items.append(alarm(remind, title, ends))
    if not todo and was and was['todo']:
        for k in ('STATUS', 'COMPLETED', 'PERCENT-COMPLETE'): c.put(k, None)
    touched(c, not was); files.keep(n, cals)
    return {'id': f'{n}/{c.text("UID")}'}
def follow(en, cal, c, shift, whole, zone, todo):
    """the start of a series moved: the days that were taken out or changed move along"""
    a, b = shift
    def moved(m):
        w = m.astimezone(en.start.tzinfo).replace(tzinfo=None) if isinstance(m, datetime) and not en.whole else datetime(m.year, m.month, m.day)
        w = datetime.combine(w.date() + (b.date() - a.date()), b.time() if w.time() == a.time() or en.whole else w.time())
        return w.date() if whole else aware(w, zone)
    out = []
    for p in c.props('EXDATE'):
        for v in p.value.split(','):
            try: out.append(moved(moment(v, zone_of(p.params['TZID'], cal) if 'TZID' in p.params else local())))
            except ValueError: pass
    c.put('EXDATE', None)
    exclude(cal, c, out)
    for o in en.other:
        rid = when(o.get('RECURRENCE-ID'), cal); own = o.get('DTSTART'); same = own and when(own, cal) == rid; new = moved(rid)
        stamp(cal, 'RECURRENCE-ID', o, new)
        if same or not own:
            for k in ('DTSTART', 'DTEND', 'DUE', 'DURATION'): o.put(k, None)
            stamp(cal, 'DTSTART', o, new)
            if not todo and c.get('DTEND'): d = when(c.get('DTEND'), cal) - when(c.get('DTSTART'), cal); stamp(cal, 'DTEND', o, new + d)
def exclude(cal, c, days):
    """add days to the ones that are left out, one line each"""
    for m in days:
        t = Comp('', []); stamp(cal, 'EXDATE', t, m)
        c.items.insert(next((i for i, x in enumerate(c.items) if isinstance(x, Comp)), len(c.items)), t.items[0])

def occurrence(en, day):
    """the start of the day with this id"""
    m = moment(day, UTC); near = aware(datetime(m.year, m.month, m.day), UTC)
    got = next((o for o in en.all(near - 2 * DAY, near + 3 * DAY) if o[3] == day), None)
    if not got: raise ValueError('no such day')
    return got
def store_undo(n, data):
    d = STATE + '/calendar-undo'; os.makedirs(d, mode=0o700, exist_ok=True); forget({})
    replace(f'{d}/{n}', data)
def forget(q):
    d = STATE + '/calendar-undo'
    for x in os.listdir(d) if os.path.isdir(d) else []: os.unlink(f'{d}/{x}')
    return {}
def delete(q):
    en = files.find(q['id']); n = en.file; cals = files.cals(n); store_undo(n, files.raw(n))
    if q.get('day') and en.series():
        s, _, c, _ = occurrence(en, q['day'])
        if c is not en.main: rid = when(c.get('RECURRENCE-ID'), en.cal); en.cal.items.remove(c); s = rid
        if en.main: exclude(en.cal, en.main, [en.back(s.astimezone(en.start.tzinfo).replace(tzinfo=None)) if isinstance(s, datetime) and not en.whole else s]); touched(en.main)
    else: en.cal.items = [x for x in en.cal.items if x is not en.main and x not in en.other]
    if any(cal.subs('VEVENT', 'VTODO', 'VJOURNAL') for cal in cals): files.keep(n, cals)
    else: os.unlink(f'{FOLDER}/{n}'); files.known.pop(n, None)
    return {'title': en.lead.text('SUMMARY')}
Entry.series = lambda self: bool(self.main and (self.main.get('RRULE') or self.main.get('RDATE')) or self.other)
def undo(q):
    d = STATE + '/calendar-undo'; got = os.listdir(d) if os.path.isdir(d) else []
    if not got: raise ValueError('nothing to bring back')
    with open(f'{d}/{got[0]}', 'rb') as f: data = f.read()
    os.makedirs(FOLDER, mode=0o700, exist_ok=True); replace(os.path.realpath(f'{FOLDER}/{got[0]}'), data); files.known.pop(got[0], None)
    return forget({})
def done(q):
    """tick a task, or one day of a task that repeats"""
    en = files.find(q['id'])
    if not en.todo: raise ValueError('not a task')
    c, on = en.lead, bool(q['on'])
    if en.series():
        s, _, c, _ = occurrence(en, q['day'])
        if c is en.main:
            if not on: return {}
            c = Comp('VTODO', [Prop('UID', quoted(en.uid)), Prop('SUMMARY', quoted(en.lead.text('SUMMARY')))]); en.cal.items.append(c)
            for k in ('RECURRENCE-ID', 'DTSTART'): stamp(en.cal, k, c, s)
        elif not on and not set(x.name for x in c.items if isinstance(x, Prop)) - {'UID', 'SUMMARY', 'RECURRENCE-ID', 'DTSTART', 'STATUS', 'COMPLETED', 'PERCENT-COMPLETE', 'DTSTAMP', 'LAST-MODIFIED'} and c.get('DTSTART') and when(c.get('DTSTART'), en.cal) == when(c.get('RECURRENCE-ID'), en.cal):
            en.cal.items.remove(c)       # nothing but the tick made this day different
    c.put('STATUS', 'COMPLETED' if on else 'NEEDS-ACTION'); c.put('PERCENT-COMPLETE', '100' if on else None); c.put('COMPLETED', f'{datetime.now(UTC):%Y%m%dT%H%M%SZ}' if on else None)
    touched(c); files.keep(en.file, files.cals(en.file)); return {}
DO = {'list': listing, 'save': save, 'delete': delete, 'undo': undo, 'forget': forget, 'done': done}
def answer(q):
    try: r = DO[q['do']](q)
    except (ValueError, KeyError, TypeError, OverflowError, AttributeError) as e: r = {'error': str(e) or type(e).__name__}
    except OSError as e: r = {'error': e.strerror or 'file'}
    if not isinstance(q, dict): return r
    if 'error' in r and q.get('do') != 'list': files.known.clear()       # it may be changed half way in memory
    return {**r, 'do': q.get('do'), 'n': q.get('n')}

# ---- reminders

class Reminders:
    """what is due since the last look, also when the computer slept in between"""
    AHEAD = 3600
    def __init__(self, now):
        os.makedirs(STATE, exist_ok=True); self.path = STATE + '/calendar-seen'
        self.lock = open(STATE + '/calendar.lock', 'w')
        try: fcntl.flock(self.lock, fcntl.LOCK_EX | fcntl.LOCK_NB); self.mine = True
        except OSError: self.mine = False       # another session of this user reminds already
        try: self.seen = min(now, float(open(self.path).read()))
        except (OSError, ValueError): self.seen = now; self.note()
        self.noted = self.seen; self.plan, self.till, self.last = [], 0, now
    def note(self):
        self.noted = self.seen
        if self.mine:
            try: replace(self.path, str(int(self.seen)).encode())
            except OSError: pass
    def due(self, a, b):
        """(time, occurrence) of the reminders after a, up to b"""
        lo, hi = (datetime.fromtimestamp(x, UTC) for x in (a, b)); r = []
        for e in files.entries():
            try:
                alarms = [x for c in [e.lead, *e.other] for x in c.subs('VALARM')]
                if not alarms: continue
                reach = 2 * DAY
                for x in alarms:
                    try: reach = max(reach, abs(span(x.get('TRIGGER').value)) + e.length + 2 * DAY)
                    except (ValueError, AttributeError): reach = max(reach, 60 * DAY)
                for s, n, c, rid in e.all(lo - reach, hi + reach):
                    o = None
                    if c.text('STATUS').upper() in ('CANCELLED', 'COMPLETED'): continue
                    for t in e.alarms(c, s, n):
                        if a < t.timestamp() <= b: o = o or e.show(s, n, c, rid); r.append((t.timestamp(), o))
            except (ValueError, KeyError, TypeError, OverflowError, AttributeError): pass
        return sorted(r, key=lambda x: x[0])
    def look(self, now, changed=False):
        """the reminders to show now"""
        if not self.mine: return []
        if changed or now >= self.till or now < self.last or now - self.last > 120: self.plan, self.till = self.due(self.seen, now + self.AHEAD), now + self.AHEAD
        self.last = now; got, self.plan = [x for x in self.plan if x[0] <= now], [x for x in self.plan if x[0] > now]
        newest = {}
        for t, o in got:
            over = o['at'] + (86400 if o['allday'] else 0)
            if now - t < 86400 or over > now: newest[o['id']] = {**o, 'late': now - t > 120}      # after a long sleep: the last one of a series, and nothing from days ago
        self.seen = now
        if got or abs(now - self.noted) > 21600: self.note()
        return list(newest.values())
    def rest(self, now): return max(.2, min([60, *(t - now for t, _ in self.plan[:1])]))

def serve():
    say = lambda x: print(json.dumps(x), flush=True)
    forget({}); files.look(); mind = Reminders(time.time()); buf = b''; version = -1
    while True:
        now = time.time()
        files.look(); changed = files.version != version; version = files.version
        if changed: say({'do': 'changed'})
        for o in mind.look(now, changed): say({'do': 'remind', 'entry': o})
        if not select.select([0], [], [], mind.rest(time.time()))[0]: continue
        got = os.read(0, 65536)
        if not got: return       # the shell is gone
        *lines, buf = (buf + got).split(b'\n')
        for l in lines:
            try: q = json.loads(l)
            except ValueError: continue
            say(answer(q))

if __name__ == '__main__':
    a = sys.argv[1:]
    try:
        if a == ['serve']: serve()
        elif len(a) == 3 and a[0] == 'list': print(json.dumps(answer({'do': 'list', 'from': a[1], 'to': a[2]}), ensure_ascii=False, indent=1))
        elif len(a) == 2 and a[0] in DO and a[0] != 'list': print(json.dumps(answer({**json.loads(a[1]), 'do': a[0]})))
        else: sys.exit(__doc__)
    except (BrokenPipeError, KeyboardInterrupt): pass
