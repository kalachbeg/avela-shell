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
    """colours 1 to 6 of a terminal: red and yellow keep their meaning, the others are neighbours of the main colour, far enough apart to tell them from each other; 4, the names of folders, looks like the folders"""
    _,C,h=lch(main); hf=lch(names)[2]; c=max(.055,min(.125,C)); k=max(.72,min(1.12,c/.09)); warm=35<h<95
    red,gold=(22,95) if warm else (turn(25,h,5),turn(86,h,6)); others=[]      # copper needs its place between the two
    def free(want,to,far=34):      # the nearest hue with room around it, looking first on the side of "to"
        d=1 if off(to,want)>=0 else -1; room=lambda x: abs(off(x,red))>=far and abs(off(x,gold))>=24 and all(abs(off(x,o))>=33 for o in others)
        x=next(x for i in range(181) for x in (want+d*i,want-d*i) if room(x))%360; others.append(x); return x
    if warm: blue=free(hf,58); green=free(h,145,62)      # what is new never looks like an error
    else: green=free(h,145,62); blue=free(hf,250)
    past=lambda x: off(x,h)*off(red,h)>0 and abs(off(x,h))>abs(off(red,h))      # rather not on the other side of red
    for _ in range(2): others.append(min((x for x in range(360) if all(abs(off(x,o))>=33 for o in others) and abs(off(x,red))>=34 and abs(off(x,gold))>=24),key=lambda x:abs(off(x,h))+20*past(x)))
    rest=sorted(others[2:],key=lambda x:abs(off(x,195))-abs(off(x,325)))
    if light: return {'1':(.52,.15*k,red),'2':(.52,c,green),'3':(.55,.105*k,gold),'4':(.5,c*1.1,blue),'5':(.51,c,rest[1]),'6':(.53,c*.85,rest[0])}
    return {'1':(.72,.125*k,red),'2':(.8,c,green),'3':(.85,.1*k,gold),'4':(.74,c,blue),'5':(.76,c*.95,rest[1]),'6':(.86,c*.75,rest[0])}

# ---- what is in a picture
def middle(some):
    """hue and strength of many points together"""
    x=sum(c*math.cos(math.radians(h)) for h,c in some); y=sum(c*math.sin(math.radians(h)) for h,c in some); return math.degrees(math.atan2(y,x))%360,math.hypot(x,y)/max(1,len(some))
def seen(src):
    """hues: [hue, strength, share of the picture], the most striking first; colour: how strong the whole is; dark: hue and strength of its shadows; bright and deep: how light its light places are, and its dark ones. Nothing when it cannot be read"""
    o=subprocess.run(['magick','-define','jpeg:size=256x256',src,'-alpha','off','-colorspace','sRGB','-resize','64x64!','-depth','8','rgb:-'],capture_output=True).stdout
    size=len(o)//3
    if not size: return {}
    lights=[]; bins=[0]*72; some=[]; shadows=[]; whole=0; known={}
    for i in range(0,size*3,3):
        p=o[i:i+3]; v=known.get(p)
        if v is None: L,a,b=lab(*(x/255 for x in p)); v=known[p]=(L,math.hypot(a,b),math.degrees(math.atan2(b,a))%360)
        L,C,h=v; whole+=C; lights.append(L)
        if .08<L<.42: shadows.append((h,C))
        if C>.022 and L>.12: some.append((h,C)); bins[int(h/5)%72]+=C**1.4*min(1,L/.45)      # hardly anyone sees colour in the dark
    soft=[sum(bins[(i+d)%72]*w for d,w in ((-3,.25),(-2,.6),(-1,.9),(0,1),(1,.9),(2,.6),(3,.25))) for i in range(72)]; hues=[]
    for i in sorted(range(72),key=lambda i:-soft[i]):
        if soft[i]<=0 or soft[i]<soft[i-1] or soft[i]<soft[(i+1)%72]: continue
        near=[q for q in some if abs(off(q[0],i*5+2.5))<18]
        if len(near)<max(3,size*.0015): continue
        h=middle(near)[0]
        if all(abs(off(h,q[0]))>=28 for q in hues): hues.append([round(h,1),round(sorted(c for _,c in near)[int(len(near)*.8)],3),round(len(near)/size,3)])
    d=middle(shadows) if len(shadows)>size*.06 else (0,0)
    return {'hues':hues[:6],'colour':round(whole/max(1,size),3),'dark':[round(d[0],1),round(d[1],3)],'bright':round(sorted(lights)[int(size*.85)],2),'deep':round(sorted(lights)[int(size*.15)],2)}

# ---- a family
def family(look,h,c,colour=1,share=1,others=(),dark=(0,0),light=False):
    """a main colour and one for each part: related, never the same. h and c as in seen(), colour of the whole picture, share of this hue, the other hues in it, its shadows; light: for a light ground, the same hues deeper"""
    grey=c<.022; far={'calm':.8,'vivid':1.5}.get(look,1)
    if grey: h=255; C=.045 if look=='vivid' else .012
    else: C=min(.145,(.055+.42*c)*{'calm':.6,'vivid':1.45}.get(look,1))
    def lean(d):
        d*=far; near=[abs(off(q[0],h)) for q in others if 15<=off(q[0],h)*(1 if d>0 else -1)<=60 and q[2]>=.02]      # a neighbour that is really there
        return (h+math.copysign(max(abs(d),min(near[0],abs(d)*1.5)) if near else abs(d),d))%360
    a,b=(lean(-16),lean(14)) if 62<h<100 or 152<h<275 else (lean(18),lean(-12))      # gold: orange folders; blue: turquoise ones, lilac icons; olive leans to green, red to orange, purple to pink
    second,D=a,C
    if look=='two':      # the strongest colour on the other side; without one sand beside cool colours and dusty blue beside warm ones
        other=[q for q in others if abs(off(q[0],h))>=50 and q[2]>=.004]; D=max(.05,C*.95 if other else C*.8); second=other[0][0] if other else 72 if grey or 105<h<330 else 232; a=b=second
    wide=min(1,.45+share*5); body=.5 if grey else 1 if look=='vivid' else min(1,colour/.03)      # a small red lamp in a grey street: red signs, grey folders
    s,sc=(dark[0],min(1,.35+dark[1]*22)) if dark[1]>.006 and look!='vivid' else ((h-8 if 152<h<330 else h)%360,1)      # surfaces are the shadows of the picture
    def t(L,k,q,C=C,red=0):
        k*=1.3-.3*min(1,abs(off(q,105))/45)      # yellow needs more to look as strong
        return tone(L-red*max(0,math.cos(math.radians(q-20)))**2,C*k,q)
    f=lambda L,k,q:t(L,k,q,D,.05)
    L,n,i,g=dict(natural=((.77,.69,.81,.87),1.05,.7,(.215,.3)),calm=((.80,.73,.82,.87),1,.8,(.225,.24)),vivid=((.75,.70,.76,.86),1.12,1,(.215,.34)),dark=((.70,.54,.66,.82),1,.85,(.165,.3)),two=((.78,.73,.81,.87),1,.75,(.215,.28)))[look]
    if light:
        L,n,i=dict(natural=((.56,.71,.76,.48),1.1,.85),calm=((.58,.74,.78,.48),1,.85),vivid=((.57,.69,.74,.48),1.15,1),dark=((.44,.55,.64,.40),1,.9),two=((.56,.70,.76,.48),1.05,.85))[look]
        lift=.07*max(0,math.cos(math.radians(h-100)))      # a dark yellow is brown
        return dict(accent=t(L[0]+lift,1.05,h),folders=t(L[1],n*wide,a,D),icons=t(L[2],i*wide,b,D),text=t(.27,.22,h),terminal=t(L[3],.7,second,D),surface=tone(.955,min(.02,max(.004,C*.16))*body*sc,h))
    return dict(accent=t(L[0],1,h,red=.07),folders=f(L[1],n*wide,a),icons=f(L[2],i*wide,b),text=t(.955,.14,h),terminal=f(L[3],.6,second),surface=tone(g[0],min(.036,max(.012,C*g[1])*body*sc),s))
def of_picture(p,pick=0,light=False):
    """every look for what seen() found; pick: another hue of the picture as the main one"""
    q=p['hues']; m=q[min(pick,len(q)-1)] if q else [255,0,0]
    return {n:family(n,m[0],m[1],p['colour'],m[2],[x for x in q if x is not m],p['dark'],light) for n in LOOKS}
def of_colour(x,light=False):
    """every look for one chosen colour, which stays the main one in the first, on a light ground as dark as it has to be there"""
    L,C,h=lch(x); r={n:family(n,h,min(.24,max(.03,(C-.055)/.42)) if C>.022 else 0,light=light) for n in LOOKS}
    r['natural']['accent']=x.lower() if not light or L<=.62 else tone(.62,C,h); return r
