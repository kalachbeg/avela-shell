"""Marks of programs: one drawing each, as layered simple shapes in the program's own colours, on a grid of 100.
The plate reaches from 0 to 100; a mark usually stays within 14 and 86. brand_packs.py turns every drawing into the four packs.
Colours: 'rrggbb', or stops for a gradient from top to bottom: 'ffb000 ff5a1f'. A sign in front turns it: > left to right, \\ and / along a diagonal, o from the middle."""
import math
def f(v): return f'{v:.2f}'.rstrip('0').rstrip('.') if isinstance(v,float) else str(v)
# ---------- shapes, as path data
def disc(x,y,r,ry=None,turn=1): ry=r if ry is None else ry; return f'M{f(x-r)} {f(y)}a{f(r)} {f(ry)} 0 1 {turn} {f(2*r)} 0a{f(r)} {f(ry)} 0 1 {turn} {f(-2*r)} 0z'
def hole(x,y,r,ry=None): return disc(x,y,r,ry,0)       # shapes run clockwise, holes the other way: then they stay open however a pack fills
def ring(x,y,r,w): return disc(x,y,r+w/2)+hole(x,y,r-w/2)
def gear(x,y,ro,ri,n=8,tw=.5,eye=0):
    """a cog; tw: how wide a tooth is, as part of the step from tooth to tooth; eye: the hole in the middle"""
    st=2*math.pi/n; q=[(x+rad*math.sin(i*st+da),y-rad*math.cos(i*st+da)) for i in range(n) for da,rad in ((-tw*st*.65,ri),(-tw*st*.39,ro),(tw*st*.39,ro),(tw*st*.65,ri))]
    d=''.join((f'A{f(ri)} {f(ri)} 0 0 1 ' if i%4==0 else 'L')+f'{f(a)} {f(b)}' for i,(a,b) in enumerate(q))
    return 'M'+d[d.index(' 0 0 1 ')+7:]+f'A{f(ri)} {f(ri)} 0 0 1 {f(q[0][0])} {f(q[0][1])}z'+(hole(x,y,eye) if eye else '')
def rr(x,y,w,h,r=0):
    r=min(r,w/2,h/2)
    return f'M{f(x+r)} {f(y)}h{f(w-2*r)}a{f(r)} {f(r)} 0 0 1 {f(r)} {f(r)}v{f(h-2*r)}a{f(r)} {f(r)} 0 0 1 {f(-r)} {f(r)}h{f(-(w-2*r))}a{f(r)} {f(r)} 0 0 1 {f(-r)} {f(-r)}v{f(-(h-2*r))}a{f(r)} {f(r)} 0 0 1 {f(r)} {f(-r)}z' if r else f'M{f(x)} {f(y)}h{f(w)}v{f(h)}h{f(-w)}z'
def at(x,y,r,a): a=math.radians(a); return x+r*math.cos(a),y-r*math.sin(a)       # angles as in a book: 0 right, 90 up
def poly(pts,r=0,closed=True):
    """corners rounded by r; a point may carry its own radius as a third number"""
    n=len(pts); d=''
    for i,p in enumerate(pts):
        q=p[2] if len(p)>2 else r
        if not q or (not closed and i in (0,n-1)): d+=('M' if i==0 else 'L')+f'{f(p[0])} {f(p[1])}'; continue
        def toward(o): dx,dy=o[0]-p[0],o[1]-p[1]; L=math.hypot(dx,dy) or 1; t=min(q,L/2)/L; return p[0]+dx*t,p[1]+dy*t
        a,b=toward(pts[i-1]),toward(pts[(i+1)%n]); d+=('M' if i==0 else 'L')+f'{f(a[0])} {f(a[1])}Q{f(p[0])} {f(p[1])} {f(b[0])} {f(b[1])}'
    return d+('z' if closed else '')
def ngon(x,y,r,n,a=90,q=0,turn=1): return poly([at(x,y,r,a-turn*i*360/n) for i in range(n)],q)       # turn -1: as a hole
def star(x,y,r,r2,n=5,a=90,q=0): return poly([at(x,y,r2 if i%2 else r,a-i*180/n) for i in range(2*n)],q)
def smooth(pts,closed=True,k=1.0):
    n=len(pts); gp=(lambda i:pts[i%n]) if closed else (lambda i:pts[max(0,min(n-1,i))]); d=f'M{f(pts[0][0])} {f(pts[0][1])}'
    for i in range(n if closed else n-1):
        a,b,c,e=gp(i-1),gp(i),gp(i+1),gp(i+2)
        d+=f'C{f(b[0]+(c[0]-a[0])/6*k)} {f(b[1]+(c[1]-a[1])/6*k)} {f(c[0]-(e[0]-b[0])/6*k)} {f(c[1]-(e[1]-b[1])/6*k)} {f(c[0])} {f(c[1])}'
    return d+('z' if closed else '')
def arc(x,y,r,a0,a1,move=True):
    """along a circle from a0 to a1, anticlockwise when a1 is the larger"""
    p,q=at(x,y,r,a0),at(x,y,r,a1); return (f'M{f(p[0])} {f(p[1])}' if move else '')+f'A{f(r)} {f(r)} 0 {int(abs(a1-a0)>180)} {int(a1<a0)} {f(q[0])} {f(q[1])}'
def sector(x,y,r,a0,a1,r0=0):
    if not r0: return f'M{f(x)} {f(y)}L'+arc(x,y,r,a0,a1)[1:]+'z'
    q=at(x,y,r0,a1); return arc(x,y,r,a0,a1)+f'L{f(q[0])} {f(q[1])}'+arc(x,y,r0,a1,a0,False)+'z'
def tri(x,y,r,a=0,q=0,turn=1): return ngon(x,y,r,3,a,q,turn)       # a: where it points
def rot(pts,a,x=50,y=50):
    c,s=math.cos(math.radians(a)),math.sin(math.radians(a)); return [(x+(p-x)*c+(q-y)*s,y-(p-x)*s+(q-y)*c) for p,q in pts]       # points turned anticlockwise round the middle
def bubble(x,y,r,a=225,n=1.45,w=24):
    """a round speech bubble; its tail points along a"""
    p,q,z=at(x,y,r,a+w),at(x,y,r,a-w),at(x,y,r*n,a); return disc(x,y,r)+f'M{f(p[0])} {f(p[1])}L{f(z[0])} {f(z[1])}L{f(q[0])} {f(q[1])}z'
def cloud(x,y,k=1): return f'M{f(x-22*k)} {f(y+14*k)}a{f(11*k)} {f(11*k)} 0 0 1 {f(-1.5*k)} {f(-21.9*k)}a{f(15.5*k)} {f(15.5*k)} 0 0 1 {f(30*k)} {f(-5.6*k)}a{f(12.5*k)} {f(12.5*k)} 0 0 1 {f(17*k)} {f(27.5*k)}z'
def shield(x,y,w,h): a,b=w/2,h/2; return f'M{f(x)} {f(y-b)}L{f(x+a)} {f(y-b*.72)}V{f(y)}C{f(x+a)} {f(y+b*.5)} {f(x+a*.5)} {f(y+b*.85)} {f(x)} {f(y+b)}C{f(x-a*.5)} {f(y+b*.85)} {f(x-a)} {f(y+b*.5)} {f(x-a)} {f(y)}V{f(y-b*.72)}z'
def drop(x,y,r): return f'M{f(x)} {f(y-r*1.7)}C{f(x+r*.5)} {f(y-r)} {f(x+r)} {f(y-r*.5)} {f(x+r)} {f(y)}a{f(r)} {f(r)} 0 0 1 {f(-2*r)} 0C{f(x-r)} {f(y-r*.5)} {f(x-r*.5)} {f(y-r)} {f(x)} {f(y-r*1.7)}z'
def cube(x,y,r):
    """a cube seen from a corner: its top, left and right side"""
    v=[at(x,y,r,90-i*60) for i in range(6)]; P=lambda *i: 'M'+'L'.join(f'{f(q[0])} {f(q[1])}' for q in i)+'z'; c=(x,y)
    return P(v[0],v[1],c,v[5]),P(v[5],c,v[3],v[4]),P(c,v[1],v[2],v[3])
def doc(x,y,w,h,c=12,r=4): return poly([(x,y,r),(x+w-c,y,1),(x+w,y+c,1),(x+w,y+h,r),(x,y+h,r)])
# ---------- letters: an own heavy alphabet, drawn with a pen 1.7 wide on a grid seven high
PEN=1.7
GL={'A':(5.6,'M.6 7L2.8 .3 5 7M1.5 4.9H4.1'),'B':(5,'M.85 .85H2.7A1.45 1.45 0 0 1 2.7 3.75H.85zM.85 3.75H3A1.2 1.2 0 0 1 3 6.15H.85z'),'C':(5.4,'M4.9 2.1A2.55 2.65 0 1 0 4.9 4.9'),'D':(5.5,'M.85 .85H2.3A2.65 2.65 0 0 1 2.3 6.15H.85z'),'E':(4.4,'M4.2 .85H.85V6.15H4.2M.85 3.5H3.8'),'F':(4.2,'M4.2 .85H.85V7M.85 3.7H3.7'),
 'G':(5.7,'M4.9 2.1A2.55 2.65 0 1 0 5 3.9H3'),'H':(5.3,'M.85 0V7M4.45 0V7M.85 3.5H4.45'),'I':(1.7,'M.85 0V7'),'J':(4,'M3.15 0V4.6A1.3 1.55 0 0 1 .5 4.9'),'K':(5.2,'M.85 0V7M4.7 0L.95 3.9M2.2 2.9L4.9 7'),'L':(4.2,'M.85 0V6.15H4.2'),
 'M':(6.5,'M.85 7V.6L3.25 5 5.65 .6V7'),'N':(5.5,'M.85 7V.6L4.65 6.4V0'),'O':(6,'M3 .85A2.15 2.65 0 1 0 3 6.15A2.15 2.65 0 1 0 3 .85z'),'P':(4.9,'M.85 7V.85H2.6A1.6 1.6 0 0 1 2.6 4.05H.85'),'Q':(6,'M3 .85A2.15 2.65 0 1 0 3 6.15A2.15 2.65 0 1 0 3 .85zM3.6 4.9L5.3 7'),
 'R':(5.1,'M.85 7V.85H2.6A1.6 1.6 0 0 1 2.6 4.05H.85M2.5 4.05L4.4 7'),'S':(4.8,'M4.15 1.9C3.9 1.2 3.3 .85 2.5 .85 1.5 .85 .85 1.4 .85 2.15 .85 4 4.1 3 4.1 4.9 4.1 5.65 3.4 6.15 2.45 6.15 1.55 6.15 .9 5.75 .65 5'),'T':(4.8,'M0 .85H4.8M2.4 .85V7'),'U':(5.3,'M.85 0V4.2A1.8 1.95 0 0 0 4.45 4.2V0'),
 'V':(5.6,'M.6 0L2.8 6.7 5 0'),'W':(7.6,'M.6 0L2.2 6.6 3.8 1 5.4 6.6 7 0'),'X':(5.2,'M.7 0L4.5 7M4.5 0L.7 7'),'Y':(5.2,'M.6 0L2.6 3.6 4.6 0M2.6 3.6V7'),'Z':(4.8,'M.3 .85H4.3L.5 6.15H4.6'),'_':(4.6,'M0 6.15H4.6'),' ':(2,'')}
def letters(t,x,y,size,c,gap=.9,**k):
    """words in capitals, upper left corner at x y, size high; drawn with the pen, so every pack can take it"""
    s=size/7; d=''; cx=x
    for ch in t:
        w,p=GL[ch]
        if p: d+=move(p,cx,y,s)
        cx+=(w+gap)*s
    return S(d,c,PEN*s,cap='butt',join='miter',**k)
def width(t,size,gap=.9): return (sum(GL[ch][0] for ch in t)+gap*(len(t)-1))*size/7
def move(d,x,y,s=1):
    """path data moved and scaled (capital commands M L H V C A z)"""
    import re
    o=''
    for cmd,args in re.findall(r'([MLHVCAQz])([^MLHVCAQz]*)',d):
        v=[float(q) for q in re.findall(r'-?\d*\.?\d+',args)]
        if cmd=='H': v=[q*s+x for q in v]
        elif cmd=='V': v=[q*s+y for q in v]
        elif cmd=='A': v=[q for i in range(0,len(v),7) for q in (v[i]*s,v[i+1]*s,v[i+2],int(v[i+3]),int(v[i+4]),v[i+5]*s+x,v[i+6]*s+y)]
        else: v=[q*s+(y if i%2 else x) for i,q in enumerate(v)]
        o+=cmd+' '.join(f(round(q,2)) if isinstance(q,float) else str(q) for q in v)
    return o
# ---------- layers
def F(d,c,o=1,h=1,fine=0): return {'d':d,'c':c,'o':o,'h':h,'fine':fine}                                    # h: 1 lies on the plate as a piece of its own, 0 is printed on what is below
def S(d,c,w,o=1,h=1,fine=0,cap='round',join='round'): return {'d':d,'c':c,'o':o,'h':h,'fine':fine,'w':w,'cap':cap,'join':join}
def I(href,x,y,w,h): return {'img':href,'c':'img','o':1,'h':0,'fine':0,'box':(x,y,w,h)}                           # a picture from outside, for programs nobody drew (plates.py)
B={}; NAMES={}
def app(names,plate,*mark,face=(),small=None,k=1,bleed=0):
    """names: the icon name first, then every other name the program goes by. plate: its colour. mark: the layers.
    face: layers printed over the whole plate, cut by its edge. small: other layers for 16 and 22 px. k: the mark larger or smaller.
    bleed: the mark runs over the edge of the plate and is cut there."""
    n=names.split(); B[n[0]]={'plate':plate,'mark':list(mark),'face':list(face),'small':small,'k':k,'bleed':bleed}; NAMES[n[0]]=n[1:]
