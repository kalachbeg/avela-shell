import re
class Ctx: g={}
def _c(c):
    if not c.startswith('~'): return c
    h=c[1:]; k='g'+h; r=[int(h[i:i+2],16) for i in (0,2,4)]
    f=lambda m:'#%02x%02x%02x'%tuple(max(0,min(255,round(v*m))) for v in r)
    Ctx.g[k]=f'<linearGradient id="{k}" x1="0" x2="1"><stop offset="0" stop-color="{f(1.06)}"/><stop offset="1" stop-color="{f(.8)}"/></linearGradient>'
    return f'url(#{k})'
def o(v): return '' if v==1 else f' opacity="{v}"'
def R(x,y,w,h,r,c,a=1,t=''): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{_c(c)}"{o(a)}{" transform=%r"%t if t else ""}/>'
def C(x,y,r,c,a=1): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{_c(c)}"{o(a)}/>'
def P(d,c,a=1,t=''): return f'<path d="{d}" fill="{_c(c)}" fill-rule="evenodd"{o(a)}{" transform=%r"%t if t else ""}/>'
def L(d,c,w=3,a=1): return f'<path d="{d}" fill="none" stroke="{_c(c) if c[0]!="~" else "#"+c[1:]}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"{o(a)}/>'
def T(s,t): return f'<g transform="{t}">{s}</g>'
def svg(body,n=48):
    defs=''.join(v for k,v in Ctx.g.items() if f'#{k})' in body)
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {n} {n}" width="{n}" height="{n}">'+(f'<defs>{defs}</defs>' if defs else '')+body+'</svg>'
