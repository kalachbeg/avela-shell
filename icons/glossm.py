"""Materials for the glossy icon style: gradients, light, shadow, plates. Everything is plain SVG that both Qt and librsvg draw the same:
linear and radial gradients and opacity only, no clip paths (Qt leaves them out), no filters.
Colours that follow the chosen accent are the ones of the colour engine's family; light and shade on them are white and black veils, so they survive any hue."""
import hashlib,math,re,colorsys
A0,A1,A2,A3,A4,A5,A6,A7,A8='5f4a37 866a4d a88560 b28d66 b99773 c4a27c cba781 d1b08d d3b492'.split()      # dark -> light, drawn in the master colour
PAPER='f4e9d9'; FOLD='c9baa5'; RULE='b8b0a4'; RULE2='a3968a'                                             # file paper: the engine tints these four
INK=('504c49','2b2927','171615'); BONE=('fdfaf5','e7e0d5','b3aa9d'); ACC=(A8+' '+A5+' '+A2,A1+' '+A0)   # plate materials: top, bottom, lip
_D={}
def f(v): return f'{v:.2f}'.rstrip('0').rstrip('.') if isinstance(v,float) else str(v)
def _reg(t):
    k='g'+hashlib.md5(t.encode()).hexdigest()[:6]; _D[k]=t.replace('ID',k,1); return f'url(#{k})'
def _stops(s):
    it=s.split(); o=''
    for i,t in enumerate(it):
        off=f(i/(len(it)-1)) if len(it)>1 else '0'
        if ':' in t: off,t=t.split(':')
        c,_,a=t.partition('@'); o+=f'<stop offset="{off}" stop-color="#{c}"'+(f' stop-opacity="{a}"' if a else '')+'/>'
    return o
def lg(s,x1=0,y1=0,x2=0,y2=1,user=0):
    return _reg(f'<linearGradient id="ID" x1="{f(x1)}" y1="{f(y1)}" x2="{f(x2)}" y2="{f(y2)}"'+(' gradientUnits="userSpaceOnUse"' if user else '')+f'>{_stops(s)}</linearGradient>')
def rg(s,cx=.5,cy=.5,r=.5,fx=None,fy=None,user=0):
    return _reg(f'<radialGradient id="ID" cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fx="{f(cx if fx is None else fx)}" fy="{f(cy if fy is None else fy)}"'+(' gradientUnits="userSpaceOnUse"' if user else '')+f'>{_stops(s)}</radialGradient>')
def _f(c): return c if c[0] in 'u#n' else '#'+c
def _o(o): return '' if o==1 else f' opacity="{f(float(o))}"'
def p(d,c,o=1,t=''): return f'<path d="{d}" fill="{_f(c)}" fill-rule="evenodd"{_o(o)}'+(f' transform="{t}"' if t else '')+'/>'
def s(d,c,w=1,o=1,cap='round'): return f'<path d="{d}" fill="none" stroke="{_f(c)}" stroke-width="{f(float(w))}" stroke-linecap="{cap}" stroke-linejoin="round"{_o(o)}/>'
def r(x,y,w,h,rx,c,o=1,t=''): return f'<rect x="{f(float(x))}" y="{f(float(y))}" width="{f(float(w))}" height="{f(float(h))}" rx="{f(float(rx))}" fill="{_f(c)}"{_o(o)}'+(f' transform="{t}"' if t else '')+'/>'
def c(x,y,rad,c_,o=1): return f'<circle cx="{f(float(x))}" cy="{f(float(y))}" r="{f(float(rad))}" fill="{_f(c_)}"{_o(o)}/>'
def e(x,y,rx,ry,c_,o=1,t=''): return f'<ellipse cx="{f(float(x))}" cy="{f(float(y))}" rx="{f(float(rx))}" ry="{f(float(ry))}" fill="{_f(c_)}"{_o(o)}'+(f' transform="{t}"' if t else '')+'/>'
def g(b,t='',o=1): return f'<g{_o(o)}'+(f' transform="{t}"' if t else '')+f'>{b}</g>'
def done(body):
    """the drawing with the gradients it uses in front"""
    if body.startswith('<defs>'): return body
    d=''.join(v for k,v in _D.items() if f'#{k})' in body); return (f'<defs>{d}</defs>' if d else '')+body
# ---------- light
def ground(cx=24,y=44.6,rx=18,ry=2.6,o=.5): return e(cx,y,rx,ry,rg(f'000@{o} .55:000@{o*.45:.2f} 000@0'))
def glow(d,o=.4,cx=.5,cy=0,rad=.75): return p(d,rg(f'fff@{o} fff@0',cx,cy,rad))
def shade(d,o=.22,y=.55): return p(d,lg(f'{y}:000@0 1:000@{o}'))
def rim(d,o=.7,w=1,y1=0,y2=.5): return s(d,lg(f'fff@{o} fff@0',0,y1,0,y2),w)
def soft(d,o=.28,dy=1.2,n=3,t=''):
    """soft shadow under a small shape: a few veils, each a little lower"""
    return ''.join(p(d,'000',o/n,f'translate(0 {f(dy*(i+1)/n)}) {t}'.strip()) for i in range(n))
# ---------- shapes
def _cush(x0,y0,x1,y1,rad,b,k):
    mx,my=(x0+x1)/2,(y0+y1)/2
    P=[((x0+rad,y0+b),(mx,y0-b),(x1-rad,y0+b)),((x1-b,y0+rad),(x1+b,my),(x1-b,y1-rad)),((x1-rad,y1-b),(mx,y1+b),(x0+rad,y1-b)),((x0+b,y1-rad),(x0-b,my),(x0+b,y0+rad))]
    def un(a,b_): d=math.hypot(b_[0]-a[0],b_[1]-a[1]); return ((b_[0]-a[0])/d,(b_[1]-a[1])/d)
    side=[]; corner=[]
    for i in range(4):
        a,q,z=P[i]; n=P[(i+1)%4]; t1=un(q,z); t2=un(n[0],n[1]); L=k*rad
        side.append(f'Q{f(q[0])} {f(q[1])} {f(z[0])} {f(z[1])}'); corner.append(f'C{f(z[0]+t1[0]*L)} {f(z[1]+t1[1]*L)} {f(n[0][0]-t2[0]*L)} {f(n[0][1]-t2[1]*L)} {f(n[0][0])} {f(n[0][1])}')
    return P,side,corner
def cushion(x0,y0,x1,y1,rad,b=.55,k=.66):
    """rounded shape with slightly swollen sides: the outline of every plate"""
    P,sd,cn=_cush(x0,y0,x1,y1,rad,b,k); return f'M{f(P[0][0][0])} {f(P[0][0][1])}'+''.join(sd[i]+cn[i] for i in range(4))+'z'
def cap(x0,y0,x1,y1,rad,b=.55,k=.66):
    """the top of a cushion, down to where its corners end"""
    P,sd,cn=_cush(x0,y0,x1,y1,rad,b,k); return f'M{f(P[3][2][0])} {f(P[3][2][1])}'+cn[3]+sd[0]+cn[0]+'z'
def basin(top,x0,y0,x1,y1,rad,b=.55,k=.66):
    """the lower half of a cushion under a contour that runs from its left middle to its right middle"""
    P,sd,cn=_cush(x0,y0,x1,y1,rad,b,k); my=(y0+y1)/2; h=(my+y1-rad)/2
    return f'M{f(x0)} {f(my)}{top}L{f(x1)} {f(my)}Q{f(x1)} {f(h)} {f(x1-b)} {f(y1-rad)}'+cn[1]+sd[2]+cn[2]+f'Q{f(x0)} {f(h)} {f(x0)} {f(my)}z'
TB=(3,3,45,42,10); TILE=cushion(*TB); TILE_IN=cushion(3.4,3.4,44.6,41.6,9.6)
def tile(mat=ACC,glow_=.36,shade_=.2,face=None):
    """the plate programs sit on: a thick rounded slab seen a little from above; face: drawn on it before the light"""
    top,lip=(mat[0]+' '+mat[1],mat[1]+' '+mat[2]) if len(mat)==3 else mat
    o=ground()+p(TILE,lg(lip,0,.55,0,1),1,'translate(0 3)')+p(TILE,lg('.8:000@0 1:000@.35'),1,'translate(0 3)')+s(TILE,'000',.7,.12)+p(TILE,lg(top))+(face or '')
    return o+glow(TILE,glow_)+shade(TILE,shade_,.6)+rim(TILE_IN,.34 if mat is INK else .6,.7,0,.3)
def gear(cx,cy,ro,ri,n=8,tw=.5,hole=0):
    """cog outline; tw: tooth width as part of the pitch"""
    q=[]; st=2*math.pi/n
    for i in range(n):
        a=i*st
        for da,rr in ((-tw*st/2*1.3,ri),(-tw*st/2*.78,ro),(tw*st/2*.78,ro),(tw*st/2*1.3,ri)): q.append((cx+rr*math.sin(a+da),cy-rr*math.cos(a+da)))
    d=f'M{f(q[-1][0])} {f(q[-1][1])}'
    for i in range(n):
        a,b_,c_,e_=q[4*i:4*i+4]; d+=f'L{f(a[0])} {f(a[1])}L{f(b_[0])} {f(b_[1])}L{f(c_[0])} {f(c_[1])}L{f(e_[0])} {f(e_[1])}'
        if i<n-1: nx=q[4*i+4]; d+=f'A{f(ri)} {f(ri)} 0 0 1 {f(nx[0])} {f(nx[1])}'
    d+=f'A{f(ri)} {f(ri)} 0 0 1 {f(q[0][0])} {f(q[0][1])}z'
    if hole: d+=ring(cx,cy,hole)
    return d
def ring(cx,cy,rad): return f'M{f(cx-rad)} {f(cy)}a{f(rad)} {f(rad)} 0 1 0 {f(2*rad)} 0a{f(rad)} {f(rad)} 0 1 0 {f(-2*rad)} 0z'
# ---------- colour
FAMILY='a88560 b28d66 866a4d ad8a65 86694d c4a27c 5f4a37 d3b492 ba9976 d1b08d b08b63 b99773 c3a788 cba781 c0a281'.split(); LEAF='9cb44a'      # as the colour engine has them; the green the set is shown in
def retint(text,acc=LEAF,most=1.75):
    """the engine's own step from the master colour to an accent"""
    hl=lambda x: colorsys.rgb_to_hls(*[int(x[i:i+2],16)/255 for i in (0,2,4)]); h0,l0,s0=hl(A8); h1,l1,s1=hl(acc); k=min(most,s1/s0); d=max(-.2,min(.12,(l1-l0)*.7))
    def one(m): h,l,s=hl(m[0]); return '%02x%02x%02x'%tuple(max(0,min(255,round(v*255))) for v in colorsys.hls_to_rgb((h+h1-h0)%1,max(.06,min(.94,l+d)),min(1,s*k)))
    return re.sub('|'.join(FAMILY),one,text,flags=re.I)
def svg(body): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="48" height="48">{body}</svg>\n'
