"""The colours of a picture, and families of tones made from them. Works in OKLCH, where the same lightness looks equally light
in every hue: L 0 to 1, C the strength (0 grey, .1 soft, .2 strong), h the hue in degrees (30 red, 100 yellow, 145 green, 255 blue, 300 purple)."""
import math, subprocess
LOOKS=('natural','calm','vivid','dark','two')
PARTS=('folders','icons','text','terminal','surface')
def lab(r,g,b):
    r,g,b=(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in (r,g,b))
    l=(.4122214708*r+.5363325363*g+.0514459929*b)**(1/3); m=(.2119034982*r+.6806995451*g+.1073969566*b)**(1/3); s=(.0883024619*r+.2817188376*g+.6299787005*b)**(1/3)
    return .2104542553*l+.793617785*m-.0040720468*s,1.9779984951*l-2.428592205*m+.4505937099*s,.0259040371*l+.7827717662*m-.808675766*s
def lch(x):
    x=x.lstrip('#'); L,a,b=lab(*(int(x[i:i+2],16)/255 for i in (0,2,4))); return L,math.hypot(a,b),math.degrees(math.atan2(b,a))%360
def tone(L,C,h):
    """as #rrggbb; a strength the screen cannot show is lowered, lightness and hue stay"""
    L=max(0,min(1,L)); C=max(0,C); x,y=math.cos(math.radians(h)),math.sin(math.radians(h))
    while True:
        a,b=C*x,C*y; l,m,s=(L+.3963377774*a+.2158037573*b)**3,(L-.1055613458*a-.0638541728*b)**3,(L-.0894841775*a-1.291485548*b)**3
        v=(4.0767416621*l-3.3077115913*m+.2309699292*s,-1.2684380046*l+2.6097574011*m-.3413193965*s,-.0041960863*l-.7034186147*m+1.707614701*s)
        if C<=0 or all(-.0005<=q<=1.0005 for q in v): break
        C=max(0,C-.003)
    v=[max(0,min(1,q)) for q in v]; return '#%02x%02x%02x'%tuple(round(255*(12.92*q if q<=.0031308 else 1.055*q**(1/2.4)-.055)) for q in v)
def holds(L,C,h):
    """can the screen show this strength at this lightness?"""
    return lch(tone(L,C,h))[1]>=C*.96-.002
def strong(L,C,h,least,most):
    """the lightness closest to L at which a colour keeps its strength: a strong red is darker than a soft one, a strong yellow lighter"""
    best=(L,lch(tone(L,C,h))[1])
    for i in range(1,31):
        if holds(best[0],C,h): break
        for x in (L-i*.01,L+i*.01):
            if least<=x<=most and (v:=lch(tone(x,C,h))[1])>best[1]+.002: best=(x,v)
    return best[0]
def off(a,b): return (a-b+180)%360-180
def turn(h,to,d):
    """d degrees the short way towards another hue, and never past it"""
    o=off(to,h); return (h+max(-d,min(d,o)))%360
def nearer(x,h,C,keep,most=180):
    """a colour of a drawing beside a family: only its hue comes closer (keep: how much of the distance stays) and its strength fits; greys, paper and ink take a breath of it"""
    L0,C0,h0=lch(x)
    if C0<.045: return tone(L0,min(.03,C*.3)*(1 if L0>.3 else .8),h)
    d=off(h0,h); return tone(L0,C0*max(.25,min(1.1,C/.085)),h0-math.copysign(min(most,abs(d)*(1-keep)),d))

def day(x):
    """a colour of the dark templates as it is on a light ground: what lay near the ground stays near it, what stood out stands out"""
    L,C,h=lch(x); return tone(min(.985,1.17-L) if L<.5 else max(.2,.27+(.955-L)*1.15),C,h)
def slots(main,names,light=False):
    """colours 1 to 6 of a terminal: a fan of lively neighbours around the main colour of the picture, so that they differ and still belong to it.
    1 stays the red of errors and 3 leans to gold; the main colour itself is 5 (4 when it is blue), the folders' colour takes part when they have one"""
    _,C,h=lch(main); _,C2,h2=lch(names); c=max(.03,min(.2,C)); k=min(1,c/.1); L=lambda a,b: b if light else a
    fan=lambda d: h+d; far=lambda d: h2 if C2>=.04 and abs(off(h2,h))>18 else fan(d)
    if abs(off(h,30))<55:      # a red or orange picture: ember, amber, gold, rose; no blue or violet, which it does not have
        r={'1':(.66,.2*k+.02,25),'2':(.8,.13*k,62),'3':(.87,.13*k,88),'4':(.74,.16*k,44),'5':(.7,.17*k,8),'6':(.86,.07*k,40)}
    else: r={'1':(.7,.16,25),'2':(.83,c,fan(-38)),'3':(.86,.11*k+.02,turn(82,h,14)),'4':(.74,c*1.1,h),'5':(.73,c,far(38)),'6':(.88,c*.6,fan(-18))}
    return {n:(L(a,.36+(a-.66)*.7),C,h%360) for n,(a,C,h) in r.items()}

# ---- what is in a picture
def middle(some):
    """hue and strength of many points together"""
    x=sum(c*math.cos(math.radians(h)) for h,c in some); y=sum(c*math.sin(math.radians(h)) for h,c in some); return math.degrees(math.atan2(y,x))%360,math.hypot(x,y)/max(1,len(some))
def peak(near,size):
    """how strong a hue is where it stands out: its strongest points, enough of them to be seen at a glance"""
    l=sorted((c for _,c in near),reverse=True)[:max(6,int(size*.002))]; return sum(l)/len(l)
def seen(src):
    """hues: [hue, strength, share of the picture, strength of its strongest places], the most striking first; colour: how strong the whole is; dark: hue and strength of its shadows; bright and deep: how light its light places are, and its dark ones. Nothing when it cannot be read"""
    o=subprocess.run(['env','LC_ALL=C.UTF-8','magick','-define','jpeg:size=256x256',src,'-alpha','off','-colorspace','sRGB','-sample','96x96!','-depth','8','rgb:-'],capture_output=True).stdout
    size=len(o)//3
    if not size: return {}
    lights=[]; bins=[0]*72; some=[]; shadows=[]; whole=0; known={}
    for i in range(0,size*3,3):
        p=o[i:i+3]; v=known.get(p)
        if v is None: L,a,b=lab(*(x/255 for x in p)); v=known[p]=(L,math.hypot(a,b),math.degrees(math.atan2(b,a))%360)
        L,C,h=v; whole+=C; lights.append(L)
        if .08<L<.42: shadows.append((h,C))
        if C>.022 and L>.12: some.append((h,C)); bins[int(h/5)%72]+=C**2*min(1,L/.3)      # hardly anyone sees colour in the dark
    soft=[sum(bins[(i+d)%72]*w for d,w in ((-3,.25),(-2,.6),(-1,.9),(0,1),(1,.9),(2,.6),(3,.25))) for i in range(72)]; hues=[]
    for i in sorted(range(72),key=lambda i:-soft[i]):
        if soft[i]<=0 or soft[i]<soft[i-1] or soft[i]<soft[(i+1)%72]: continue
        near=[q for q in some if abs(off(q[0],i*5+2.5))<18]
        if len(near)<max(3,size*.0015): continue
        h=middle(near)[0]
        if all(abs(off(h,q[0]))>=28 for q in hues): hues.append([round(h,1),round(sorted(c for _,c in near)[int(len(near)*.8)],3),round(len(near)/size,3),round(peak(near,size),3)])
    d=middle(shadows) if len(shadows)>size*.06 else (0,0)
    return {'hues':hues[:6],'colour':round(whole/max(1,size),3),'dark':[round(d[0],1),round(d[1],3)],'bright':round(sorted(lights)[int(size*.85)],2),'deep':round(sorted(lights)[int(size*.15)],2)}

# ---- a family
def family(look,h,c,colour=1,share=1,others=(),dark=(0,0),light=False,top=0):
    """a main colour and one for each part: related, never the same. h and c as in seen(), colour of the whole picture, share of this hue, the other hues in it, its shadows; light: for a light ground, the same hues deeper; top: how strong this hue is where it stands out, the main colour is as strong"""
    grey=c<.022; far={'calm':.8,'vivid':1.5}.get(look,1)
    if grey: h=255; soft=C=.045 if look=='vivid' else .012
    else: soft=min(.145,(.055+.42*c)*{'calm':.5,'vivid':1.45}.get(look,1)); C=max(soft,min(.065 if look=='calm' else .25,top*{'calm':.45,'vivid':1.2}.get(look,1)))
    def lean(d):
        d*=far; near=[abs(off(q[0],h)) for q in others if 15<=off(q[0],h)*(1 if d>0 else -1)<=60 and q[2]>=.02]      # a neighbour that is really there
        return (h+math.copysign(max(abs(d),min(near[0],abs(d)*1.5)) if near else abs(d),d))%360
    a,b=(lean(-16),lean(14)) if 62<h<100 or 152<h<275 else (lean(18),lean(-12))      # gold: orange folders; blue: turquoise ones, lilac icons; olive leans to green, red to orange, purple to pink
    second,D=a,C
    if look=='two':      # the strongest colour on the other side; without one sand beside cool colours and dusty blue beside warm ones
        other=[q for q in others if abs(off(q[0],h))>=50 and q[2]>=.004]; D=max(.05,C*.95 if other else C*.8); second=other[0][0] if other else 72 if grey or 105<h<330 else 232; a=b=second
    wide=min(1,.45+share*5); body=.5 if grey else 1 if look=='vivid' else min(1,colour/.03)      # a small red lamp in a grey street: red signs, grey folders
    s,sc=(dark[0],min(1,.35+dark[1]*22)) if dark[1]>.006 and look!='vivid' else ((h-8 if 152<h<330 else h)%360,1)      # surfaces are the shadows of the picture
    def t(L,k,q,C=C,red=0,give=0):
        if C<=soft: k*=1.3-.3*min(1,abs(off(q,105))/45)      # yellow needs more to look as strong; what was measured is strong already
        L-=red*max(0,math.cos(math.radians(q-20)))**2
        if give and top and look!='calm': L=strong(L,C*k,q,max(.42 if light else .58,L-give),min(.66 if light else .88,L+give))
        return tone(L,C*k,q)
    f=lambda L,k,q,give=0:t(L,k,q,D,.05,give)
    L,n,i,g=dict(natural=((.76,.69,.81,.87),1.05,.7,(.205,.24)),calm=((.83,.78,.85,.88),1,.8,(.245,.2)),vivid=((.72,.68,.74,.84),1.12,1,(.2,.4)),dark=((.70,.54,.66,.82),1,.85,(.21,0)),two=((.77,.72,.80,.86),1,.75,(.205,.24)))[look]
    if light:
        L,n,i=dict(natural=((.56,.71,.76,.48),1.1,.85),calm=((.58,.74,.78,.48),1,.85),vivid=((.57,.69,.74,.48),1.15,1),dark=((.44,.55,.64,.40),1,.9),two=((.56,.70,.76,.48),1.05,.85))[look]
        lift=.07*max(0,math.cos(math.radians(h-100)))      # a dark yellow is brown
        return dict(accent=t(L[0]+lift,1.05,h,give=.12),folders=t(L[1],n*wide,a,D,give=.08),icons=t(L[2],i*wide,b,D),text=tone(.27,.006,h),terminal=t(L[3],.7,second,D),surface=tone(.925,(.012 if look=='vivid' else min(.005,C*.05))*body*sc,h))
    if look=='dark':      # near black and matt, with colour where something is chosen, switched on or speaks, and on folders and files: there the main colour, a little quieter
        return dict(accent=t(L[0],1,h,red=.07,give=.18),folders=t(.62,.85*wide,h),icons=t(.72,.55*wide,h),text=tone(.955,0,h),terminal=tone(.93,0,h),surface=tone(g[0],0,h))
    deep=.03 if look=='vivid' else .007      # grey with a breath of the picture: windows are not to show that they follow it, what is chosen and the folders do
    return dict(accent=t(L[0],1,h,red=.07,give=.18),folders=f(L[1],n*wide,a,.1),icons=f(L[2],i*wide,b),text=tone(.955,.004,h),terminal=tone(L[3],min(.03 if look=='vivid' else .01,D*.5),second),surface=tone(g[0],min(deep,max(.012,C*g[1])*body*sc),s))
def power(f,k,light=False):
    """the same family weaker or stronger, k as chosen with the slider (1: as it was mixed); text stays, grounds change least"""
    if k==1: return f
    r=dict(f)
    for p in ('accent','folders','icons','terminal','surface'):
        L,C,h=lch(f[p])
        if C<.008: continue      # grey stays grey
        if p=='surface': r[p]=tone(L,min(max(C,.07),C*k),h)
        elif p=='terminal': r[p]=tone(L,min(max(C,.08),C*k),h)
        else: C=min(.3,C*k); r[p]=tone(strong(L,C,h,max(.4 if light else .55,L-.2),min(.7 if light else .88,L+.16)) if k>1 else L,C,h)
    return r
def of_picture(p,pick=0,light=False):
    """every look for what seen() found; pick: another hue of the picture as the main one"""
    q=p['hues']; m=q[min(pick,len(q)-1)] if q else [255,0,0]
    return {n:family(n,m[0],m[1],p['colour'],m[2],[x for x in q if x is not m],p['dark'],light,m[3] if len(m)>3 else 0) for n in LOOKS}
def of_colour(x,light=False):
    """every look for one chosen colour, which stays the main one in the first, on a light ground as dark as it has to be there"""
    L,C,h=lch(x); r={n:family(n,h,min(.24,max(.03,(C-.055)/.42)) if C>.022 else 0,light=light) for n in LOOKS}
    own=x.lower() if not light or L<=.62 else tone(.62,C,h)
    for n in ('natural','dark','two'): r[n]['accent']=own      # what was asked for, exactly
    return r
