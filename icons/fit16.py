"""Fits a 22 px line drawing to 16 px: straight lines move to the nearest whole pixel, everything between them follows."""
import re,math
Z=.8; NUM=re.compile(r'-?(?:\d+\.?\d*|\.\d+)'); CMD=re.compile(r'([MLHVCSAZmlhvcsaz])([^MLHVCSAZmlhvcsaz]*)')
SIZE={'M':2,'L':2,'H':1,'V':1,'C':6,'S':4,'A':7}
def points(d):
    """the path with absolute coordinates: [(command, start, numbers)]"""
    x=y=sx=sy=0; r=[]
    for c,a in CMD.findall(d):
        u=c.upper(); rel=c.islower(); v=[float(q) for q in NUM.findall(a)]
        if u=='Z': r.append(('Z',(x,y),[sx,sy])); x,y=sx,sy; continue
        k=SIZE[u]
        for i in range(0,len(v),k):
            p=v[i:i+k]; at=(x,y)
            if u=='H': p=[p[0]+(x if rel else 0),y]; q='L'
            elif u=='V': p=[x,p[0]+(y if rel else 0)]; q='L'
            elif u=='A': p=p[:5]+[p[5]+(x if rel else 0),p[6]+(y if rel else 0)]; q='A'
            else: p=[z+((y if j%2 else x) if rel else 0) for j,z in enumerate(p)]; q='L' if u=='M' and i else u
            x,y=p[-2:]; r.append((q,at,p))
            if q=='M': sx,sy=x,y
    return r
def warp(lines,edges):
    """old place -> new place, fixed at the lines and edges given"""
    pts=[]
    for x in sorted(set(round(v,2) for v in lines)):
        n=math.floor((x-1)*Z)+.5
        if pts and x-pts[-1][0]<1.3: continue
        if pts and n-pts[-1][1]<2 and x-pts[-1][0]>=2.2: n=pts[-1][1]+2
        if n<=14.5: pts.append((x,n))
    for x in sorted(set(round(v,2) for v in edges)):
        n=round((x-1)*Z)
        if all(abs(x-a)>1.6 and (x-a)*(n-b)>0 for a,b in pts): pts=sorted(pts+[(x,n)])
    def f(x):
        if not pts: return (x-1)*Z
        if x<=pts[0][0]: return pts[0][1]+(x-pts[0][0])*Z
        if x>=pts[-1][0]: return pts[-1][1]+(x-pts[-1][0])*Z
        for (a,b),(c,d) in zip(pts,pts[1:]):
            if x<=c: return b+(x-a)*(d-b)/(c-a)
    return f
def path(d,fx,fy):
    o=''; n=lambda *v:' '.join(f'{q:.2f}'.rstrip('0').rstrip('.') for q in v); skip=None
    for c,(x,y),p in points(d):
        if c=='Z': o+='z'
        elif c=='A':
            rx,ry,_,big,way,ex,ey=p; dx,dy=ex-x,ey-y; h=math.hypot(dx,dy)
            if h<.02:                    # a whole ring, drawn from its top
                r=rx*Z; cx,cy=fx(x),fy(y+ry); o+=f'M{n(cx,cy-r)}a{n(r,r)} 0 {int(big)} {int(way)} .01 0'; continue
            gx,gy=fx(ex)-fx(x),fy(ey)-fy(y)
            if abs(abs(dx)-rx)<.02 and abs(abs(dy)-ry)<.02: a,b=abs(gx),abs(gy)
            else: a=rx*math.hypot(gx,gy)/h; b=a
            o+=f'A{n(a,b)} 0 {int(big)} {int(way)} {n(fx(ex),fy(ey))}'
        else: o+=c+n(*[fy(q) if j%2 else fx(q) for j,q in enumerate(p)])
    return o
def turn(b,m):
    """mirror or turn a drawing by quarters, matrix m, written into the coordinates so that it can be fitted too"""
    a,c,e,g,i,j=m; f=lambda x,y:(a*x+e*y+i,c*x+g*y+j); flip=a*g-c*e<0; n=lambda *v:' '.join(f'{q:.3f}'.rstrip('0').rstrip('.') for q in v)
    def d_(d):
        o=''
        for k,(x,y),p in points(d):
            if k=='Z': o+='z'
            elif k=='A' and math.hypot(p[5]-x,p[6]-y)<.02: cx,cy=f(x,y+p[0]); o+=f'M{n(cx,cy-p[0])}a{n(p[0],p[0])} 0 1 0 .01 0'
            elif k=='A': r=(p[1],p[0]) if c else (p[0],p[1]); o+=f'A{n(*r)} 0 {int(p[3])} {int(p[4])^flip} {n(*f(p[5],p[6]))}'
            else: o+=k+n(*[z for q in range(0,len(p),2) for z in f(p[q],p[q+1])])
        return o
    def one(m):
        t=m[0]; at=lambda k: float(re.search(rf' {k}="([^"]*)"',t)[1])
        if t[1]=='p': return re.sub(r' d="([^"]*)"',lambda q:f' d="{d_(q[1])}"',t)
        if t[1]=='c': x,y=f(at('cx'),at('cy')); return re.sub(r' cx="[^"]*" cy="[^"]*"',f' cx="{n(x)}" cy="{n(y)}"',t)
        p,q=f(at('x'),at('y')),f(at('x')+at('width'),at('y')+at('height'))
        return re.sub(r' x="[^"]*" y="[^"]*" width="[^"]*" height="[^"]*"',f' x="{n(min(p[0],q[0]))}" y="{n(min(p[1],q[1]))}" width="{n(abs(p[0]-q[0]))}" height="{n(abs(p[1]-q[1]))}"',t)
    return re.sub(r'<(?:path|circle|rect)[^>]*>',one,b)
def fit(b):
    thin=lambda t: re.sub(r'stroke-width="([\d.]+)"',lambda m:f'stroke-width="{float(m[1])*.79:.2f}"',t)
    if '<g ' in b or 'transform' in b: return f'<g transform="translate(-.8 -.8) scale(.8)">{b}</g>'
    X=[];Y=[];EX=[];EY=[]
    for t in re.findall(r'<path[^>]*>',b):
        if 'stroke=' not in t or 'fill="none"' not in t: continue
        for c,(x,y),p in points(re.search(r' d="([^"]*)"',t)[1]):
            if c not in 'LZ': continue
            if abs(p[0]-x)<.01 and abs(p[1]-y)>=2: X.append(x)
            if abs(p[1]-y)<.01 and abs(p[0]-x)>=2: Y.append(y)
    at=lambda t,k: float(re.search(rf' {k}="([^"]*)"',t)[1])
    for t in re.findall(r'<rect[^>]*>',b): x,y,w,h=(at(t,k) for k in('x','y','width','height')); EX+=[x,x+w]; EY+=[y,y+h]
    fx,fy=warp(X,EX),warp(Y,EY); s=lambda v:f'{v:.2f}'
    def one(m):
        t=m[0]
        if t.startswith('<path'): return thin(re.sub(r' d="([^"]*)"',lambda q:f' d="{path(q[1],fx,fy)}"',t))
        if t.startswith('<circle'): r=at(t,'r')*Z; return re.sub(r' cx="[^"]*" cy="[^"]*" r="[^"]*"',f' cx="{s(fx(at(t,"cx")))}" cy="{s(fy(at(t,"cy")))}" r="{s(r)}"',t)
        x,y,w,h=(at(t,k) for k in('x','y','width','height')); a,c=fx(x),fy(y)
        return re.sub(r' x="[^"]*" y="[^"]*" width="[^"]*" height="[^"]*" rx="[^"]*"',f' x="{s(a)}" y="{s(c)}" width="{s(fx(x+w)-a)}" height="{s(fy(y+h)-c)}" rx="{s(at(t,"rx")*Z)}"',t)
    return re.sub(r'<(?:path|circle|rect)[^>]*>',one,b)
