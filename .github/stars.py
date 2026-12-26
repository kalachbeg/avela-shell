#!/usr/bin/env python3
"""Draws docs/images/stars.svg: how the stars of the repository grew. Needs gh. Only the times are read, no names."""
import datetime as dt, json, math, os, subprocess, sys
REPO = 'kalachbeg/avela-shell'; W, H = 1280, 460; L, R, T, B = 84, 56, 150, 62      # the picture and the room around the curve
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'docs/images/stars.svg')
gh = lambda *a: subprocess.run(['gh', 'api', *a], capture_output=True, text=True, check=True).stdout
at = lambda s: dt.datetime.fromisoformat(s.replace('Z', '+00:00')).timestamp()
stars = sorted(at(l) for l in gh('--paginate', '-H', 'Accept: application/vnd.github.star+json', f'repos/{REPO}/stargazers?per_page=100', '--jq', '.[].starred_at').split())
start = at(json.loads(gh(f'repos/{REPO}'))['created_at']); now = dt.datetime.now(dt.timezone.utc).timestamp()
if not stars: sys.exit('no stars yet')

# a round number of steps up to a little above the last value
top = len(stars) * 1.08; step = next(m * 10 ** e for e in range(7) for m in (1, 2, 5) if top / (m * 10 ** e) <= 5); top = math.ceil(top / step) * step
X = lambda t: L + (t - start) / (now - start) * (W - L - R)
Y = lambda v: H - B - v / top * (H - T - B)
n = 30; pts = []
for i in range(n + 1):
    t = start + (now - start) * i / n; pts.append((X(t), Y(sum(s <= t for s in stars))))
# a smooth curve that never swings past its points
d = [(b[1] - a[1]) / (b[0] - a[0]) for a, b in zip(pts, pts[1:])]
m = [d[0]] + [0 if a * b <= 0 else 2 * a * b / (a + b) for a, b in zip(d, d[1:])] + [d[-1]]
curve = f'M{pts[0][0]:.1f} {pts[0][1]:.1f}' + ''.join(
    f'C{a[0] + h:.1f} {a[1] + m[i] * h:.1f} {b[0] - h:.1f} {b[1] - m[i + 1] * h:.1f} {b[0]:.1f} {b[1]:.1f}' for i, (a, b) in enumerate(zip(pts, pts[1:])) for h in [(b[0] - a[0]) / 3])

days = (now - start) / 86400; every = next((x for x in (1, 2, 7, 14, 30, 61, 91, 182) if days / x <= 7), 365)
first = dt.datetime.fromtimestamp(start, dt.timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0); marks = []
while (first := first + dt.timedelta(days=every)).timestamp() < now: marks.append(first)
colours = ('#5a3fd8', 0), ('#2f6be6', .2), ('#17b8b4', .4), ('#f7cc2b', .62), ('#ff8330', .8), ('#f23f66', 1)
stops = ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for c, o in colours)
grid = ''.join(f'<path d="M{L} {Y(v):.1f}H{W - R}"/>' for v in range(0, top + 1, step))
text = ''.join(f'<text x="{L - 16}" y="{Y(v) + 5:.1f}" text-anchor="end">{v}</text>' for v in range(0, top + 1, step))
text += ''.join(f'<text x="{X(t.timestamp()):.1f}" y="{H - 26}" text-anchor="middle">{t.day} {t:%b}{"" if days < 300 else f" {t.year}"}</text>' for t in marks if L + 20 < X(t.timestamp()) < W - R - 20)
x, y = pts[-1]
open(OUT, 'w').write(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-label="{len(stars)} stars">
<defs>
<linearGradient id="c" gradientUnits="userSpaceOnUse" x1="{L}" x2="{W - R}">{stops}</linearGradient>
<linearGradient id="f" x2="0" y2="1"><stop stop-color="#fff" stop-opacity=".34"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<mask id="m"><path d="{curve}V{H - B}H{L}Z" fill="url(#f)"/></mask>
</defs>
<style>
text {{ font: 16px "Adwaita Sans", Inter, -apple-system, "Segoe UI", "Noto Sans", sans-serif; fill: #9a9cab }}
.line {{ stroke-dasharray: 1; animation: draw 2.2s cubic-bezier(.4, 0, .2, 1) both }}
.late {{ animation: come .6s 1.7s ease-out both }}
@keyframes draw {{ from {{ stroke-dashoffset: 1 }} to {{ stroke-dashoffset: 0 }} }}
@keyframes come {{ from {{ opacity: 0 }} }}
@media (prefers-reduced-motion: reduce) {{ .line, .late {{ animation: none }} }}
</style>
<rect width="{W}" height="{H}" rx="28" fill="#12121b"/>
<path d="M0-15 4.4-5 15-4 7 3.4 9.3 14 0 8.4-9.3 14-7 3.4-15-4-4.4-5Z" transform="translate({L} 71) scale(1.25)" fill="#f7cc2b" stroke="#f7cc2b" stroke-width="2" stroke-linejoin="round"/>
<text x="{L + 34}" y="84" style="font-size: 40px; font-weight: 700; fill: #fff; letter-spacing: -1px">{len(stars)}</text>
<text x="{L + 34 + 25 * len(str(len(stars))) + 12}" y="84" style="font-size: 22px; fill: #c9cbd8">stars</text>
<g stroke="#fff" stroke-opacity=".08">{grid}</g>
{text}
<rect class="late" x="{L}" y="{T}" width="{W - L - R}" height="{H - T - B}" fill="url(#c)" mask="url(#m)"/>
<path class="line" pathLength="1" d="{curve}" fill="none" stroke="url(#c)" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>
<g class="late"><circle cx="{x:.1f}" cy="{y:.1f}" r="15" fill="#f23f66" opacity=".25"/><circle cx="{x:.1f}" cy="{y:.1f}" r="7" fill="#fff" stroke="#f23f66" stroke-width="4"/></g>
</svg>
''')
print(len(stars), 'stars')
