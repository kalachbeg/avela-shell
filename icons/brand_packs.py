"""The four packs: each takes a drawing from brand.py and gives it its own plate, light and material.
matte: cut paper, flat, each piece throws a short hard shadow. gloss: a thick lit cushion, the mark raised on it.
drawn: ink line and three tones, like the picture book. glass: thin panes that let the background through, bright at the upper edge.
Plain SVG that Qt and librsvg draw alike: gradients, opacity and masks, no clip paths, no filters."""
import re,hashlib,colorsys
import glossm as G
import drawn as DR
from glossm import f,p,s,g,lg,rg
def rgb(c): return [int(c[i:i+2],16) for i in (0,2,4)]
def hx(v): return '%02x%02x%02x'%tuple(max(0,min(255,round(x))) for x in v)
def mix(a,b,t): return hx([x+(y-x)*t for x,y in zip(rgb(a),rgb(b))])
def lite(c,t): return mix(c,'ffffff',t)
def deep(c,t): return mix(c,'000000',t)
def lum(c): return sum(w*x/255 for w,x in zip((.2126,.7152,.0722),rgb(c)))
def hls(c): return colorsys.rgb_to_hls(*[x/255 for x in rgb(c)])
def of(h,l,s_): return hx([x*255 for x in colorsys.hls_to_rgb(h,max(0,min(1,l)),max(0,min(1,s_)))])
HEX=re.compile(r'(?<![0-9a-f])[0-9a-f]{6}(?![0-9a-f])')
def stops(c): return c.lstrip('>\\/o')
def first(c): return HEX.search(c)[0]
def last(c): return HEX.findall(c)[-1]
def mid(c): v=HEX.findall(c); return v[len(v)//2] if len(v)!=2 else mix(v[0],v[1],.5)
SPAN={'>':(10,0,90,0),'\\':(10,10,90,90),'/':(10,90,90,10),'|':(0,10,0,90)}
def paint(c,tone=None,line=False):
    """the colour of a layer as a fill; tone: what the pack does to every colour; line: for a stroke, whose own box may be flat"""
    t=HEX.sub(lambda m:tone(m[0]),stops(c)) if tone else stops(c)
    if ' ' not in t: return t
    if c[0]=='o': return rg(t)
    return lg(t,*SPAN.get(c[0],SPAN['|']),user=1) if line else lg(t,*{'>':(0,0,1,0),'\\':(0,0,1,1),'/':(0,1,1,0)}.get(c[0],(0,0,0,1)))
def fin(body):
    """the drawing with the gradients it uses in front"""
    d=''.join(G._D[k] for k in dict.fromkeys(re.findall(r'url\(#(g[0-9a-f]{6})\)',body)) if k in G._D); return (f'<defs>{d}</defs>' if d else '')+body
def cut(shape,body,box=48):
    k='m'+hashlib.md5((shape+body).encode()).hexdigest()[:6]
    return f'<mask id="{k}" maskUnits="userSpaceOnUse" x="0" y="0" width="{box}" height="{box}"><path d="{shape}" fill="#fff"/></mask><g mask="url(#{k})">{body}</g>'
def squircle(x,y,w,h,r):
    """rounded so that the corner begins gently, as on a pebble"""
    a,b,c,d,e,k,m=(q*r for q in (1.528665,1.08849,.8684,.63149,.37282,.16906,.07491)); X,Y=x+w,y+h
    return (f'M{f(x+a)} {f(y)}L{f(X-a)} {f(y)}C{f(X-b)} {f(y)} {f(X-c)} {f(y)} {f(X-d)} {f(y+m)}C{f(X-e)} {f(y+k)} {f(X-k)} {f(y+e)} {f(X-m)} {f(y+d)}C{f(X)} {f(y+c)} {f(X)} {f(y+b)} {f(X)} {f(y+a)}'
            f'L{f(X)} {f(Y-a)}C{f(X)} {f(Y-b)} {f(X)} {f(Y-c)} {f(X-m)} {f(Y-d)}C{f(X-k)} {f(Y-e)} {f(X-e)} {f(Y-k)} {f(X-d)} {f(Y-m)}C{f(X-c)} {f(Y)} {f(X-b)} {f(Y)} {f(X-a)} {f(Y)}'
            f'L{f(x+a)} {f(Y)}C{f(x+b)} {f(Y)} {f(x+c)} {f(Y)} {f(x+d)} {f(Y-m)}C{f(x+e)} {f(Y-k)} {f(x+k)} {f(Y-e)} {f(x+m)} {f(Y-d)}C{f(x)} {f(Y-c)} {f(x)} {f(Y-b)} {f(x)} {f(Y-a)}'
            f'L{f(x)} {f(y+a)}C{f(x)} {f(y+b)} {f(x)} {f(y+c)} {f(x+m)} {f(y+d)}C{f(x+k)} {f(y+e)} {f(x+e)} {f(y+k)} {f(x+d)} {f(y+m)}C{f(x+c)} {f(y)} {f(x+b)} {f(y)} {f(x+a)} {f(y)}z')
def layers(b,small):
    if not small: return b['mark']
    return b['small'] or [dict(l,w=max(l['w']*1.12,7.5)) if 'w' in l else l for l in b['mark'] if not l['fine']]       # a line thinner than a pixel turns to mist
def put(body,cx,cy,k): return g(body,f'translate({f(cx-50*k)} {f(cy-50*k)}) scale({f(k)})')
def stroke(l,c,w=None,o=1,t=''):
    return f'<path d="{l["d"]}" fill="none" stroke="{G._f(c)}" stroke-width="{f(float(l["w"] if w is None else w))}" stroke-linecap="{l["cap"]}" stroke-linejoin="{l["join"]}"{G._o(o)}'+(f' transform="{t}"' if t else '')+'/>'
def shape(l,c,o=1,t=''): return stroke(l,c,None,o,t) if 'w' in l else p(l['d'],c,o,t)
def col(l,tone=None): return paint(l['c'],tone,'w' in l)
SMALL=1.16      # at 16 px the plate fills the picture and the mark its plate
# ---------- matte
def m_tone(c):
    h,l,s_=hls(c); return mix(of(h,.05+l*.885,s_*.9),'a88560',.05)
M_PLATE=squircle(4,4,40,40,11.5); S_PLATE=squircle(3,3,42,42,11.5)
def matte(b,small=False):
    pc=b['plate']; k=.4*b['k']*(SMALL if small else 1); P=S_PLATE if small else M_PLATE; side=p(P,lg('fff@.07 000@.1',0,0,1,0))
    o=p(P,paint(pc,m_tone))+side
    if b['face']: o+=cut(P,put(''.join(shape(l,col(l,m_tone),l['o']) for l in b['face']),24,24,.42)+side)
    m=''
    for l in layers(b,small):
        if l['h']: m+=shape(l,'000',.2,'translate(1.3 2.6)')
        m+=shape(l,col(l,m_tone),l['o'])
    m=put(m,24,24,k); return fin(o+(cut(P,m) if b['bleed'] else m))
# ---------- gloss
VEIL=dict(x1=0,y1=8,x2=0,y2=92,user=1)
def gloss(b,small=False):
    pc=b['plate']; a,z=first(pc),last(pc); dark=lum(z)<.12; k=.405*b['k']*(SMALL if small else 1)
    mat=((lite(a,.2)+' '+z) if a==z else stops(pc),deep(z,.28)+' '+deep(z,.56))
    face=put(''.join(shape(l,col(l),l['o']) for l in b['face']),24,22.5,.42) if b['face'] else ''
    o=G.ground()+p(G.TILE,lg(mat[1],0,.55,0,1),1,'translate(0 3)')+p(G.TILE,lg('.8:000@0 1:000@.35'),1,'translate(0 3)')+s(G.TILE,'000',.7,.12)+p(G.TILE,lg(mat[0]))+(cut(G.TILE,face) if face else '')
    o+=G.glow(G.TILE,.2 if dark else .34)+G.shade(G.TILE,.2,.6)+G.rim(G.TILE_IN,.34 if dark else .6,.7,0,.3)
    m=''
    for l in layers(b,small):
        if l['h']: m+=''.join(shape(l,'000',.1,f'translate(0 {f(.9*(i+1))})') for i in range(1 if small else 3))
        m+=shape(l,col(l),l['o'])
        if l['h']:
            m+=shape(l,lg('fff@.2 .5:fff@0 1:000@.15',**VEIL))
            if not small and 'w' not in l: m+=s(l['d'],lg('fff@.6 .55:fff@0',**VEIL),1)
    m=put(m,24,22.5,k); return fin(o+(cut(G.TILE,m) if b['bleed'] else m))
# ---------- glass
RIM='fff@.95 .3:fff@.1 .7:fff@.05 fff@.45'      # the bright edge of a pane: strongest upper left, a little again lower right
GP=squircle(3.5,3.5,41,41,11.5); GP_IN=squircle(4,4,40,40,11); GS=squircle(3,3,42,42,11.5); GS_IN=squircle(3.5,3.5,41,41,11)
def glass(b,small=False):
    """only the colours it is given, white and black: so a pane in the accent family can be turned by the colour engine"""
    pc=b['plate']; a,z=first(pc),last(pc); k=.4*b['k']*(SMALL if small else 1); P,IN=(GS,GS_IN) if small else (GP,GP_IN)
    q=.64+.28*lum(z)       # a light pane has to hold more, or a dark ground turns it grey
    o='' if small else p(P,'000',.1,'translate(0 1.1)')+p(P,'000',.07,'translate(0 2.1)')
    o+=p(P,lg(f'{a}@{f(q+.06)} {z}@{f(q+.12)}'))+(p(P,lg('fff@.16 .6:fff@0')) if a==z else '')
    if b['face']: o+=cut(P,put(''.join(shape(l,col(l),l['o']*.8) for l in b['face']),24,24,.43))
    o+=p(P,rg('fff@.16 fff@0',.5,1.05,.55))+p(P,lg('fff@.26 .4:fff@0'))+s(P,'000',.5,.3)+s(IN,lg(RIM,0,0,1,1),.9)
    m=''
    for l in layers(b,small):
        if l['h']: m+=''.join(shape(l,'000',.08,f'translate(0 {f(1.1*(i+1))})') for i in range(1 if small else 3))
        m+=shape(l,col(l),l['o']*(.94 if l['h'] else .88))
        if l['h']:
            m+=shape(l,lg(f'fff@.28 .4:fff@0 .6:{z}@0 1:{z}@.2',**VEIL))
            if not small and 'w' not in l: m+=s(l['d'],lg('fff@.95 .5:fff@0',x1=10,y1=10,x2=70,y2=90,user=1),1.1)
    m=put(m,24,24,k); return fin(o+(cut(P,m) if b['bleed'] else m))
# ---------- drawn
def d_tones(c):
    h,l,s_=hls(c)
    if l>.88 and s_<.4: return DR.CREAM
    if l<.14: return DR.CHAR
    q=mix(of(h,.12+l*.76,s_*.82),'c9a86a',.1); return ('#'+lite(q,.24),'#'+q,'#'+deep(q,.24))
def d_plate(n):
    """a block cut by hand: no two quite alike"""
    v=[(b-128)/128*3.4 for b in hashlib.md5(n.encode()).digest()[:8]]
    return DR.rpoly([(22+v[0],18+v[1]),(234+v[2],19+v[3]),(235+v[4],228+v[5]),(21+v[6],229+v[7])],54)
def drawn(b,small=False,name=''):
    DR._n[0]=0; pc=b['plate']; t=d_tones(last(pc)); k=2.06*b['k']*(SMALL if small else 1); d=d_plate(name)
    def body():
        o=''
        for l in layers(b,small):
            c=d_tones(mid(l['c']))
            if small: o+=shape(l,c[1],l['o'])                                  # no room for the pen at 16 px: flat pieces inside one firm line
            elif 'w' in l: o+=(stroke(l,DR.INK,l['w']+2*DR.D()) if l['h'] else '')+stroke(l,c[1],None,l['o'])
            elif l['h']: o+=DR.form(l['d'],c,s=5,l=0,w=DR.D()*1.15,heavy=False)
            else: o+=DR.fill(l['d'],c[1],l['o'])
        return o
    face=DR.at(lambda:''.join(shape(l,d_tones(mid(l['c']))[1],l['o']) for l in b['face']),128-110,123-110,2.2) if b['face'] else ''
    m=DR.at(body,128-50*k,123-50*k,k)
    if small: return DR.form(DR.rrect(16,16,224,224,56),t,face+m,s=0,l=0,w=15,heavy=False)
    return DR.shadow(128,239,94,8)+(DR.form(d,t,face,s=12,l=7,over=m) if b['bleed'] else DR.form(d,t,face,s=12,l=7)+m)
PACKS={'matte':matte,'gloss':gloss,'drawn':drawn,'glass':glass}
def icon(pack,name,b,small=False):
    if pack=='drawn': return DR.svg(drawn(b,small,name))
    return G.svg(PACKS[pack](b,small))
