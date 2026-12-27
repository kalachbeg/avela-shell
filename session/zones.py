#!/usr/bin/env python3
"""The time in other towns, from the time zones of the system. Nothing is asked on the net.
zones.py at ZONE ...      {zone: [seconds before Greenwich time, when that changes next]}
zones.py towns [LANG]     every town the system knows: [zone, town, country]"""
import datetime as dt, gettext, json, os, sys, time, zoneinfo
UTC = dt.timezone.utc
def offset(z, t): return int(dt.datetime.fromtimestamp(t, UTC).astimezone(z).utcoffset().total_seconds())
def at(name, now):
    z = zoneinfo.ZoneInfo(name); o = offset(z, now); a = now
    for day in range(1, 400):      # the first day with another time, then the minute
        b = now + day * 86400
        if offset(z, b) != o:
            while b - a > 60: m = (a + b) // 2; a, b = (m, b) if offset(z, m) == o else (a, m)
            return [o, b // 60 * 60]
        a = b
    return [o, now + 399 * 86400]
def table(name):
    for d in (*zoneinfo.TZPATH, '/usr/share/zoneinfo'):
        try: return [l.rstrip('\n').split('\t') for l in open(os.path.join(d, name), encoding='utf-8') if l[0] != '#']
        except OSError: pass
    return []
def main():
    what, *a = sys.argv[1:] or ['']
    if what == 'at':
        r = {}
        for n in a[:20]:
            try: r[n] = at(n, int(time.time()))
            except (zoneinfo.ZoneInfoNotFoundError, ValueError, OSError): r[n] = None      # not known here
        print(json.dumps(r))
    elif what == 'towns':
        say = gettext.translation('iso_3166-1', languages=[a[0]] if a else None, fallback=True).gettext; land = dict(l[:2] for l in table('iso3166.tab'))
        print(json.dumps([[l[2], l[2].split('/')[-1].replace('_', ' '), say(land.get(l[0], ''))] for l in table('zone.tab') if len(l) > 2], ensure_ascii=False))
    else: sys.exit(__doc__)
if __name__ == '__main__': main()
