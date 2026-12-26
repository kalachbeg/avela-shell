"""Writes ~/.local/state/avela/terminal/news: how many updates wait and the weather of the next hours, as greet.sh reads it. Asks nobody, it only reads what Avela found out before."""
import json, os, shlex, sys, time
HOME = os.path.expanduser('~'); CACHE = os.environ.get('XDG_CACHE_HOME') or HOME + '/.cache'; STATE = HOME + '/.local/state/avela/terminal'
def read(p):
    try:
        with open(p, encoding='utf-8') as f: d = json.load(f)
        return d if isinstance(d, dict) else {}
    except (OSError, ValueError): return {}
def main():
    words = read(STATE + '/words.json'); out = []; d = read(CACHE + '/avela/updates.json'); n = sum(len(d[k]) for k in ('packages', 'flatpaks') if isinstance(d.get(k), list))
    if n: out.append('updates=' + shlex.quote(words.get('one update' if n == 1 else 'updates', '%s').replace('%s', str(n))))
    d = read(CACHE + '/avela/forecast.json'); now = time.time(); sky = words.get('sky', {})
    for h in d.get('hours') or []:
        try:
            if not now - 3600 <= h['at'] < now + 86400 * .9: continue
            code = next((k for k in sorted(sky, key=int) if h['code'] <= int(k)), None); t = round(h['t'] * 1.8 + 32 if words.get('fahrenheit') else h['t'])
            out.append(time.strftime('sky%d%H=', time.localtime(h['at'])) + shlex.quote(f'{t}°' + (f', {sky[code]}' if code else '')))
        except (TypeError, KeyError, ValueError): continue
    os.makedirs(STATE, exist_ok=True); new = f'{STATE}/news.{os.getpid()}'
    with open(new, 'w', encoding='utf-8') as f: f.write('\n'.join(out) + '\n')
    os.replace(new, STATE + '/news')
if __name__ == '__main__': main()
