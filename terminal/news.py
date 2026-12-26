"""Writes ~/.local/state/avela/terminal/news: how many updates wait, as greet.sh reads it. Asks nobody, it only reads what Avela found out before."""
import json, os, shlex, sys
HOME = os.path.expanduser('~'); CACHE = os.environ.get('XDG_CACHE_HOME') or HOME + '/.cache'; STATE = HOME + '/.local/state/avela/terminal'
def read(p):
    try:
        with open(p, encoding='utf-8') as f: d = json.load(f)
        return d if isinstance(d, dict) else {}
    except (OSError, ValueError): return {}
def main():
    words = read(STATE + '/words.json'); out = []; d = read(CACHE + '/avela/updates.json'); n = sum(len(d[k]) for k in ('packages', 'flatpaks') if isinstance(d.get(k), list))
    if n: out.append('updates=' + shlex.quote(words.get('one update' if n == 1 else 'updates', '%s').replace('%s', str(n))))
    os.makedirs(STATE, exist_ok=True); new = f'{STATE}/news.{os.getpid()}'
    with open(new, 'w', encoding='utf-8') as f: f.write('\n'.join(out) + '\n')
    os.replace(new, STATE + '/news')
if __name__ == '__main__': main()
