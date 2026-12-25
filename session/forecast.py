#!/usr/bin/env python3
"""The weather in the town you picked yourself, from Open-Meteo. Nothing is asked before that, and the place is never guessed.
forecast.py get              what is known already, as JSON
forecast.py refresh          the same, after asking again if the last answer is 30 minutes old
forecast.py search TEXT      towns with this name
forecast.py set JSON         keep a town: name, area, latitude, longitude
forecast.py forget           no town any more
forecast.py bar on|off       show it beside the clock or not
"""
import sys, os
# not from this folder: it holds a file with the name of a module of Python's own
if sys.path and os.path.realpath(sys.path[0] or '.') == os.path.dirname(os.path.realpath(__file__)): sys.path.pop(0)
import json, math, re, time, urllib.error, urllib.request
from datetime import datetime, timezone
from urllib.parse import urlencode
HOME = os.path.expanduser('~')
KEPT = os.environ.get('XDG_CONFIG_HOME', HOME + '/.config') + '/avela/forecast.json'
LAST = os.environ.get('XDG_CACHE_HOME', HOME + '/.cache') + '/avela/forecast.json'
TEST = os.environ.get('AVELA_FORECAST', '')      # recorded answers instead of the network, http://127.0.0.1:PORT
EVERY, AGAIN = 1800, 120

def read(p):
    try:
        with open(p, encoding='utf-8') as f: d = json.load(f)
        return d if isinstance(d, dict) else {}
    except (OSError, ValueError): return {}
def write(p, d):
    os.makedirs(os.path.dirname(p), exist_ok=True); t = p + '.new'
    with os.fdopen(os.open(t, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), 'w', encoding='utf-8') as f: json.dump(d, f, ensure_ascii=False)
    os.replace(t, p)
def text(v, n=80): return re.sub(r'[\x00-\x1f\x7f]', ' ', str(v or ''))[:n].strip()
def num(v): return float(v) if isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(v) else None

def place(d):
    """a town as it is kept: about a kilometre, no closer"""
    a, b = num(d.get('latitude')), num(d.get('longitude'))
    if a is None or b is None or abs(a) > 90 or abs(b) > 180 or not text(d.get('name')): raise ValueError('no town')
    return {'name': text(d['name']), 'area': text(d.get('area')), 'latitude': round(a, 2), 'longitude': round(b, 2)}
def kept():
    d = read(KEPT)
    try: return place(d['town']), bool(d.get('bar'))
    except (KeyError, ValueError, AttributeError, TypeError): return None, False

def ask(host, path, q):
    url = (TEST if re.match(r'http://127\.0\.0\.1:\d+$', TEST) else 'https://' + host) + path + '?' + urlencode(q)
    with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'weather'}), timeout=10) as r: return json.loads(r.read(1 << 20))
def search(q):
    if len(q := text(q)) < 2: return {'towns': []}
    lang = re.match('[a-z]{2}', os.environ.get('LC_ALL') or os.environ.get('LC_MESSAGES') or os.environ.get('LANG') or 'en')
    try: got = ask('geocoding-api.open-meteo.com', '/v1/search', {'name': q, 'count': 8, 'language': lang[0] if lang else 'en', 'format': 'json'})
    except urllib.error.HTTPError: return {'towns': [], 'problem': 'service'}
    except OSError: return {'towns': [], 'problem': 'offline'}
    except ValueError: return {'towns': [], 'problem': 'service'}
    r = []
    for t in (got.get('results') or [])[:8] if isinstance(got, dict) else []:
        try: p = place({**t, 'area': ', '.join(x for x in (text(t.get('admin1')), text(t.get('country'))) if x)})
        except (ValueError, TypeError, AttributeError): continue
        if p not in r: r.append(p)
    return {'towns': r}

def tidy(d):
    """only what is shown, and only if it makes sense"""
    off = int(num(d.get('utc_offset_seconds')) or 0); c, h, y = d['current'], d['hourly'], d['daily']
    if num(c['temperature_2m']) is None: raise ValueError('no temperature')
    at = lambda t: datetime.fromtimestamp(t + off, timezone.utc)
    now = {'t': num(c['temperature_2m']), 'feels': num(c.get('apparent_temperature')), 'wet': num(c.get('relative_humidity_2m')), 'wind': num(c.get('wind_speed_10m')), 'code': int(num(c.get('weather_code')) or 0), 'day': bool(c.get('is_day'))}
    hours = [{'at': int(t), 'hour': f'{at(t):%H:%M}', 't': num(a), 'code': int(num(b) or 0), 'rain': num(p), 'day': bool(s)} for t, a, b, p, s in zip(h['time'], h['temperature_2m'], h['weather_code'], h['precipitation_probability'], h['is_day']) if num(a) is not None]
    days = [{'at': int(t), 'date': f'{at(t):%Y-%m-%d}', 'high': num(a), 'low': num(b), 'code': int(num(k) or 0), 'rain': num(p), 'up': f'{at(u):%H:%M}' if num(u) else '', 'down': f'{at(v):%H:%M}' if num(v) else ''}
            for t, a, b, k, p, u, v in zip(y['time'], y['temperature_2m_max'], y['temperature_2m_min'], y['weather_code'], y['precipitation_probability_max'], y['sunrise'], y['sunset']) if num(a) is not None and num(b) is not None]
    return {'now': now, 'hours': hours, 'days': days}
def state(problem=''):
    town, bar = kept(); d = read(LAST) if town else {}; t = time.time()
    if d.get('for') != town: d = {}
    r = {'town': town, 'bar': bar, 'problem': problem or d.get('problem', ''), 'read': d.get('read', 0), 'now': d.get('now'), 'hours': [], 'days': []}
    try: r['hours'] = [h for h in d.get('hours', []) if h['at'] > t][:24]; r['days'] = [x for x in d.get('days', []) if x['at'] + 86400 > t][:5]
    except (TypeError, KeyError): pass
    return r
def refresh():
    town, _ = kept()
    if not town: return state()
    d = read(LAST); now = time.time()
    if d.get('for') != town: d = {'for': town}
    wait = num(d.get('wait')) or 0
    if now < wait <= now + EVERY: return state()
    try:
        got = tidy(ask('api.open-meteo.com', '/v1/forecast', {'latitude': town['latitude'], 'longitude': town['longitude'], 'timezone': 'auto', 'timeformat': 'unixtime', 'wind_speed_unit': 'ms', 'forecast_days': 6,
            'current': 'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day', 'hourly': 'temperature_2m,weather_code,precipitation_probability,is_day',
            'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset'}))
        d = {'for': town, 'read': int(now), 'wait': now + EVERY, 'problem': '', **got}
    except urllib.error.HTTPError: d.update(problem='service', wait=now + EVERY)
    except OSError: d.update(problem='offline', wait=now + AGAIN)      # nobody was reached
    except (ValueError, KeyError, TypeError, OverflowError, AttributeError): d.update(problem='service', wait=now + EVERY)
    write(LAST, d); return state()

if __name__ == '__main__':
    a = sys.argv[1:]
    try:
        if a == ['get']: r = state()
        elif a == ['refresh']: r = refresh()
        elif len(a) == 2 and a[0] == 'search': r = search(a[1])
        elif len(a) == 2 and a[0] == 'set': write(KEPT, {'town': place(json.loads(a[1])), 'bar': kept()[1]}); r = state()
        elif a == ['forget']:
            for p in (KEPT, LAST):
                if os.path.exists(p): os.unlink(p)
            r = state()
        elif len(a) == 2 and a[0] == 'bar' and a[1] in ('on', 'off') and kept()[0]: write(KEPT, {'town': kept()[0], 'bar': a[1] == 'on'}); r = state()
        else: sys.exit(__doc__)
    except (ValueError, TypeError, AttributeError) as e: sys.exit(str(e))
    print(json.dumps(r, ensure_ascii=False))
