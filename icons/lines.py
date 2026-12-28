"""The pack line: everything as one thin, even, round line, hollow inside, without a plate.
usage: lines.py [name...]      writes packs/line/<size>.txt and packs/line/<kind>.txt, one line for each: its name and the path of the drawing; needs numpy, scipy, Pillow, rsvg-convert and potrace
packs.py only takes the finished paths, so nobody who installs Avela needs these.
A shape is given as what is filled (cards.py, and shapes.webp for the marks of programs). What is wide gets an outline; what is too narrow for two lines becomes one,
in the shape itself as well as in the gaps that are cut into it. How narrow that is depends on the size it is shown at, so every size is drawn by itself."""
import io,math,os,re,subprocess,sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from packs import WIDTH
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=HERE+'/packs/line'
M=560      # the drawing board
PLAIN=2.2/70      # folders, devices and files have one drawing for all sizes: the share of its width
def far(b): return nd.distance_transform_edt(b)
def grow(b,r): return far(~b)<=r if b.any() else b
def shrink(b,r): return far(b)>r
def opened(b,r): return grow(shrink(b,r),r)&b
def edged(a): return np.pad(a,4)
def thinned(b):
    """the middle line of what is narrow (Zhang and Suen)"""
    b=np.pad(b,1).astype(np.uint8)
    while True:
        gone=0
        for step in (0,1):
            y,x=np.nonzero(b); n=[b[y+i,x+j] for i,j in ((-1,0),(-1,1),(0,1),(1,1),(1,0),(1,-1),(0,-1),(-1,-1))]
            s=sum(v.astype(int) for v in n); t=sum(((n[i]==0)&(n[(i+1)%8]==1)).astype(int) for i in range(8)); a,c,e,g=n[0],n[2],n[4],n[6]
            k=(s>=2)&(s<=6)&(t==1)&((a*c*e==0)&(c*e*g==0) if step==0 else (a*c*g==0)&(a*e*g==0)); b[y[k],x[k]]=0; gone+=int(k.sum())
        if not gone: return b[1:-1,1:-1].astype(bool)
def parts(b):
    lab,n=nd.label(b,np.ones((3,3))); return lab,n
def long_ones(rest,body,least):
    """of what an opening left over, only what reaches further than a corner does"""
    lab,n=parts(rest)
    if not n: return rest
    reach=nd.maximum(far(~body) if body.any() else np.full(rest.shape,1e6),lab,range(1,n+1)); return np.isin(lab,1+np.flatnonzero(np.asarray(reach)>least))
def middle(b,w):
    """one line through the middle of what is narrow; a dot stays a dot"""
    if not b.any(): return b
    s=thinned(b); lab,n=parts(b); size=nd.sum(s,lab,range(1,n+1))
    for i in np.flatnonzero(np.asarray(size)==0): s[tuple(int(v) for v in nd.center_of_mass(lab==i+1))]=True      # a small square may vanish altogether
    dots=np.isin(lab,1+np.flatnonzero(np.asarray(size)<w*.6)); return grow(s&~dots,w/2)|grow(s&dots,w*.68)
def closed(b,r): return ~grow(~grow(b,r),r)|b
def drawn(m,w,narrow=.6,letters=False):
    """what is filled, as a line of the width w"""
    m=np.pad(m,int(w*3)+4); m=opened(m,max(1,w*.16)); hole,k=(None,0) if letters else nd.label(~m)      # a hole that is smaller than the line would be a blot
    if k: m=m|np.isin(hole,1+np.flatnonzero(np.asarray(nd.sum(~m,hole,range(1,k+1)))<4*w*w))
    lab,n=parts(m)
    if not n: return m[int(w*3)+4:-int(w*3)-4,int(w*3)+4:-int(w*3)-4]
    # how thick each piece is, measured along its middle: a letter is one line everywhere, a disc is an outline
    deep=far(m); ridge=(deep>=nd.maximum_filter(deep,3)-.01)&m; wide=np.zeros(n+1,bool)
    for k,box in enumerate(nd.find_objects(lab),1):
        v=deep[box][(lab[box]==k)&ridge[box]]; wide[k]=len(v)>0 and not letters and (np.percentile(v,70)>w*1.55 or v.max()>w*2)
    plates=wide[lab]; strokes=m&~plates; line=middle(strokes,w)
    if plates.any():
        r=w*narrow; full=closed(plates,r); gaps=opened(full&~plates,w*.2); gaps=long_ones(gaps,~full,w*2)
        body=opened(full,w*1.4); thin=long_ones(full&~body,body,w*3.4); body=opened(full&~thin,w*.6)
        rim=body&(far(body)<=w); inside=shrink(body,w*.9)
        if thin.any(): rim|=middle(full&grow(thin,w*1.1),w)&~inside
        if gaps.any(): rim|=middle(gaps,w)
        line|=rim
    q=int(w*3)+4; return line[q:-q,q:-q]
# marks whose cuts read better as one line: how wide a cut may be for that, in widths of the line, by half
NARROW={'spotify':1.5,'viber':1.2,'gimp':.9}
# letters stay one line at every size
LETTERS={n:999 for n in 'pcsx2 dotnet mysql osu qbittorrent'.split()}
# what turned to a blot as an outline of its shape is drawn as lines from the start, on a board of 24
PAGE='M5 1.500h9.500L20 7v15.500H5zM14.500 1.500V7H20'
c=lambda x,y,r:f'M{x-r} {y}a{r} {r} 0 1 0 {2*r} 0a{r} {r} 0 1 0 {-2*r} 0'
box=lambda x,y,w,h,r:f'M{x+r} {y}h{w-2*r}a{r} {r} 0 0 1 {r} {r}v{h-2*r}a{r} {r} 0 0 1 {-r} {r}h{2*r-w}a{r} {r} 0 0 1 {-r} {-r}v{2*r-h}a{r} {r} 0 0 1 {r} {-r}z'
dot=lambda x,y:f'M{x} {y}h.01'
OWN={
'audacity':'M3.500 13.500V11a8.500 8.500 0 0 1 17 0v2.500'+box(1.5,13,4,8,1.6)+box(18.5,13,4,8,1.6)+'M9 15.500v3M12 12.500v9M15 14.500v5',
'podman':'M12 1.500l8.300 4 2.100 9-5.800 7.500H7.400L1.600 14.500l2.100-9z'+'M7 17.500V12a5 5 0 0 1 10 0v5.500M12 14v1.500M9.700 17.300a2.300 2.300 0 0 0 2.300-1.800 2.300 2.300 0 0 0 2.300 1.800'+dot(10,11.5)+dot(14,11.5),
'luanti':'M12 8.500l10 5-10 5-10-5zM2 13.500v4l10 5 10-5v-4M12 18.500v4M12 13.500V9'+c(12,5,3.6),
'lua':c(10.5,13.5,8.7)+c(13.700,10.300,2.6)+c(20.7,3.3,1.9),
'vim':'M12 1.500L22.500 12 12 22.500 1.500 12zM6.500 7.500h4M8.500 7.500v9.500L16.500 7.500M13.500 7.500h4',
'kfontview':c(10,10,8.4)+'M16.200 16.200l6 6M6.500 14L10 5.500l3.500 8.500M7.800 11.200h4.400',
'android-studio':'M5 10.500a7 7 0 0 1 14 0zM7.500 1.500l1.500 2.700M16.500 1.500L15 4.200M11 10.500L6.500 22.500M13 10.500l4.500 12M8.500 17.500h7'+dot(9.3,7.6)+dot(14.7,7.6),
'supertuxkart':c(6,18.5,3.4)+c(18.500,18.500,3.4)+'M9.500 18.500h5.500M2.700 15.500l1.300-4h6l2 3h6.500l3.500 1.500M7 11.500V7a4 4 0 0 1 8 0v7.500M11.500 7.500l3.500 1',
'teams':box(1.5,8,12.5,12.5,2)+'M5 11.500h5.500M7.750 11.500v5.700'+c(17.8,5,2.700)+'M14 10.500h7a1.500 1.500 0 0 1 1.500 1.500v4a5 5 0 0 1-8.500 3.500',
'evince':PAGE+c(9.3,15,2)+c(15.7,15,2)+'M11.300 15a1.200 1.200 0 0 1 2.400 0',
'libreoffice-math':PAGE+'M8 14.500h1.500l1.700 4 2-7.500h4',
'libreoffice-base':PAGE+'M8.500 12c0-.9 1.800-1.600 4-1.600s4 .7 4 1.600-1.800 1.600-4 1.600-4-.7-4-1.600v5.500c0 .9 1.800 1.600 4 1.600s4-.7 4-1.600V12',
'libreoffice-draw':PAGE+c(10.5,12.5,2.3)+box(11.5,14.5,5.5,5,.8),
'libreoffice-impress':PAGE+'M8.500 19v-3.500M12.500 19v-6M16.500 19v-8.500',
'libreoffice-writer':PAGE+'M8.500 11.500h8M8.500 15h8M8.500 18.500h5',
'libreoffice-startcenter':PAGE,
'php':'M1.500 12C1.500 8.410 6.200 5.500 12 5.500S22.500 8.410 22.500 12 17.800 18.500 12 18.500 1.500 15.590 1.500 12zM6 15.500V9.700h1.700a1.700 1.700 0 0 1 0 3.700H6M10.700 7.800v5.700M10.700 10.700a1.300 1.300 0 0 1 2.600 0v2.800M15.500 15.500V9.700h1.700a1.700 1.700 0 0 1 0 3.700h-1.700',
'preferences-security-firewall':box(1.5,3.5,21,17,1.5)+'M1.500 9.200h21M1.500 14.800h21M8.500 3.500v5.700M15.500 3.500v5.700M12 9.200v5.600M5.200 9.200v5.600M18.800 9.200v5.600M8.500 14.800v5.700M15.500 14.800v5.700',
'preferences-system-login':'M9.500 6.500V4a2 2 0 0 1 2-2H19a2 2 0 0 1 2 2v16a2 2 0 0 1-2 2h-7.500a2 2 0 0 1-2-2v-2.500M2 12h12.500M11 8.500l3.500 3.500-3.500 3.500',
'preferences-avela-power':box(1.5,6,18.5,12,2.6)+'M22.700 10.500v3M11.800 8.500L8.500 12.300h4.500l-3.300 3.500',
'preferences-desktop-keyboard':box(1.5,5,21,14,2.4)+'M8 15.300h8'+''.join(dot(x,y) for y in(8.7,12) for x in(5.5,9.8,14.2,18.5)),
'kdenlive':box(1.5,4,21,16,2)+'M6 4v16M18 4v16M1.500 9.300H6M1.500 14.700H6M18 9.300h4.500M18 14.700h4.500M10.300 9l4.500 3-4.500 3z',
}
# the family of JetBrains: its square with the two letters in the middle; from 28 pixels on with the dash below them
ABC={'A':'M0 8L3 0l3 8M1 5.300h4','C':'M6 1.500A3.400 3.400 0 0 0 3.400 0C1.300 0 0 1.700 0 4s1.300 4 3.400 4A3.400 3.400 0 0 0 6 6.500','D':'M0 0v8h2.200C4.600 8 6 6.500 6 4S4.600 0 2.200 0z','F':'M5.500 0H0v8M0 4h4.500','G':'M6 1.500A3.400 3.400 0 0 0 3.400 0C1.300 0 0 1.700 0 4s1.300 4 3.400 4C5 8 6 7 6 4.500H3.700',
'I':'M1.500 0h3M3 0v8M1.500 8h3','J':'M2.500 0h3v5.500A2.500 2.500 0 0 1 .7 7','L':'M.5 0v8h5','M':'M0 8V0l3 4.500L6 0v8','O':'M3 0C1.200 0 0 1.700 0 4s1.200 4 3 4 3-1.700 3-4-1.200-4-3-4z','P':'M.3 8V0h3a2.400 2.400 0 0 1 0 4.800h-3','Q':'M3 0C1.200 0 0 1.700 0 4s1.200 4 3 4 3-1.700 3-4-1.200-4-3-4zM3.800 5.800L6.200 8.400','R':'M.3 8V0h3a2.300 2.300 0 0 1 0 4.600h-3M3 4.600L6 8','S':'M5.500 1.300C5 .4 4.200 0 3 0 1.500 0 .5.800.5 2c0 2.800 5.200 1.300 5.200 4 0 1.200-1.100 2-2.700 2C1.600 8 .7 7.500.2 6.500','T':'M0 0h6M3 0v8','B':'M.3 0v8h3.200a2.200 2.200 0 0 0 0-4.300H.3M.3 0h2.900a1.900 1.900 0 0 1 0 3.700','W':'M0 0l1.500 8L3 2.500 4.500 8 6 0'}
JET={'aqua':'AQ','clion':'CL','datagrip':'DG','dataspell':'DS','dotmemory':'DM','dottrace':'DT','fleet':'FL','goland':'GO','idea':'IJ','jetbrains-gateway':'GW','jetbrains-toolbox':'TB','mps':'MPS','phpstorm':'PS','pycharm':'PC','rider':'RD','rubymine':'RM','rustrover':'RR','webstorm':'WS','writerside':'WS'}
def shifted(d,x,y,k):
    """a path of ABC, moved and scaled; it has only large letters for the start of a part and small ones or curves after them"""
    out=''
    for c,v in re.findall(r'([a-zA-Z])([^a-zA-Z]*)',d):
        v=[float(q) for q in re.findall(r'-?(?:\d+\.\d*|\.\d+|\d+)',v)]
        if c in 'aA': v=[q*k+(0 if c=='a' or i%7<5 else x if i%7==5 else y) if i%7 in (0,1,5,6) else q for i,q in enumerate(v)]
        elif c=='H': v=[q*k+x for q in v]
        elif c=='V': v=[q*k+y for q in v]
        else: v=[q*k+((x,y)[i%2] if c.isupper() else 0) for i,q in enumerate(v)]
        out+=c+' '.join(f'{q:.3f}' if c not in 'aA' or i%7 not in (2,3,4) else str(int(q)) for i,q in enumerate(v))
    return out
def jet(t,big):
    k,gap=(.68,1.5) if len(t)==3 else (.95,2.1); w=len(t)*6*k+(len(t)-1)*gap; y=12-4*k-(1.5 if big else 0)
    return box(1.8,1.8,20.4,20.4,4)+''.join(shifted(ABC[q],12-w/2+i*(6*k+gap),y,k) for i,q in enumerate(t))+('M%.2f 18h5.500'%(12-w/2) if big else '')
OWN['@cachyos']=shifted('M5.301 2.646L0 11.771l5.541 9.583h11.486l2.904 -5.017H8.102l-2.560 -4.429L8.067 7.540h6.063l2.830 -4.893z',1.5,1.5,.875)+c(20.8,14,1.8)+c(17.3,10.1,1.5)+c(19.1,5.6,1.25)      # its bubbles a little larger, or they were dots
def owned(d,w,M,n,size=1,exact=False):
    """the lines of OWN for n pixels, in the width w (a share of the board)"""
    room=n-(2 if n>26 else 0); room=round((room*size-n)/2)*2+n; e=(room-1)/19; return board(stroked(moved(d,lambda x,y:(n/2+(x-12)*e,n/2+(y-12)*e)) if exact else hinted(d,n,room),w*n),M,f'0 0 {n} {n}')
MARKS=HERE+'/../color/templates/marks'; SIGN={20:WIDTH[20],30:WIDTH[30],52:2}
def mark(p):
    """the sign of a system, whatever its colour"""
    x=subprocess.run(['rsvg-convert','-w',str(M),'-h',str(M),'--keep-aspect-ratio',p],capture_output=True,check=True).stdout; a=np.asarray(Image.open(io.BytesIO(x)).convert('RGBA'))[...,3].astype(np.float32)/255
    ys,xs=np.flatnonzero((a>.5).any(1)),np.flatnonzero((a>.5).any(0)); im=Image.fromarray(a[ys[0]:ys[-1]+1,xs[0]:xs[-1]+1]); k=M/max(im.size); im=im.resize((round(im.width*k),round(im.height*k)),Image.BICUBIC)
    o=Image.new('F',(M,M)); o.paste(im,((M-im.width)//2,(M-im.height)//2)); return np.asarray(o)
def path(b,M=M,places=2):
    """a black and white picture as a path on a board of 70"""
    b=nd.gaussian_filter(b.astype(np.float32),1.6)>.5; f=io.BytesIO(); Image.fromarray(~b).save(f,'PPM')
    o=subprocess.run(['potrace','-b','svg','-a','1.2','-O','1','-t','12','-u','10','-o','-','-'],input=f.getvalue(),capture_output=True,check=True).stdout.decode()
    out=''; k=70/M/10; ten=10**places
    def say(v): v=f'{v/ten:.{places}f}'.rstrip('0').rstrip('.'); return '0' if v in ('-0','') else v.replace('0.','.',1) if v.startswith(('0.','-0.')) else v
    for d in re.findall(r' d="([^"]+)"',o):
        # potrace counts from below, in tenths of a pixel, and after the first point only in steps; each step is measured from where the rounded ones led, or the errors would add up
        at=[0,0]; first=[0,0]; told=[0,0]; begun=[0,0]
        for c,v in re.findall(r'([a-zA-Z])([^a-zA-Z]*)',d):
            v=[float(q) for q in v.replace(',',' ').split()]
            if c in 'zZ': out+='z'; at,told=first[:],begun[:]; continue
            n={'c':3,'l':1,'m':1,'M':1}[c]; p=[]
            for q in range(0,len(v),2*n):
                base=[0,0] if c=='M' else at
                for x,y in zip(v[q:q+2*n:2],v[q+1:q+2*n:2]):
                    z=[base[0]+x,base[1]+y]; r=[round(z[0]*k*ten),round((70-z[1]*k)*ten)]; p+=r if c=='M' else [r[0]-told[0],r[1]-told[1]]
                at=z; told=r
            if c in 'mM': first,begun=at[:],told[:]
            out+=c+' '.join(map(say,p)).replace(' -','-')
    return out
def board(s,px=M,view='-3 -3 70 70'):
    x=subprocess.run(['rsvg-convert','-w',str(px),'-h',str(px)],input=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view}"><rect x="-3" y="-3" width="70" height="70" fill="#000"/>{s}</svg>'.encode(),capture_output=True,check=True).stdout
    return np.asarray(Image.open(io.BytesIO(x)).convert('L')).astype(np.float32)/255
# the side bar of the file manager shows folders and drives at 16 and 22 pixels: drawn for these two boards alone, every straight line in the middle of a pixel, as thick as the signs of the toolbars
SMALL={'places':{
'user-home':('M2.500 7.500L8 2l5.500 5.500M3.500 6.500v7h9v-7M6.500 13.500v-4h3v4','M2.500 10.500L11 3l8.500 7.500M4.500 9v9.500h13V9M8.500 18.500v-6h5v6'),
'desktop':(box(1.5,2.5,13,9,1)+'M6.500 11.500v2M9.500 11.500v2M4.500 13.500h7',box(2.5,3.5,17,12,1.5)+'M9.500 15.500v3M12.500 15.500v3M6.500 18.500h9'),
'folder-document':('M3.500 1.500h6l3 3v10h-9zM9.500 1.500v3h3M5.500 7.500h5M5.500 9.500h5M5.500 11.500h3','M4.500 2.500h8l5 5v12h-13zM12.500 2.500v5h5M7.500 10.500h7M7.500 13.500h7M7.500 16.500h4'),
'folder-download':('M7.500 1.500v8M4.500 6.500l3 3 3-3M1.500 10.500v3h12v-3','M10.500 2.500v11M6.500 9.500l4 4 4-4M2.500 14.500v4h16v-4'),
'folder-music':('M5.500 12.500v-10h8v8'+c(3.5,12.5,2)+c(11.5,10.5,2),'M7.500 16.500v-13h10v11'+c(5,16.5,2.5)+c(15,14.5,2.5)),
'folder-image':(box(1.5,2.5,13,11,1)+c(5.5,6,1)+'M1.500 11.500l3.500-2.500 2.500 1.500 3.500-3.500 3.500 3.500',box(2.5,3.5,17,15,1.5)+c(7.5,8.5,1.5)+'M2.500 15.500l4-3.500 3 2.500 5-5.500 5 5.500'),
'folder-video':(box(1.5,4.5,9,7,1)+'M10.500 7.500l4-2v5l-4-2',box(2.5,6.5,12,10,1.5)+'M14.500 10.500l5-3v8l-5-3'),
'folder-remote':(c(7.5,7.5,6)+'M1.500 7.500h12M7.500 1.500c-3.300 3.500-3.300 8.500 0 12M7.500 1.500c3.300 3.500 3.300 8.500 0 12',c(10.5,10.5,8)+'M2.500 10.500h16M10.500 2.500c-4.700 4.500-4.700 11.500 0 16M10.500 2.500c4.700 4.500 4.700 11.500 0 16'),
'user-trash':('M2.500 3.500h11M5.500 3.500v-2h5v2M3.500 3.500v10a1 1 0 0 0 1 1h7a1 1 0 0 0 1-1v-10M6.500 6.500v5M9.500 6.500v5','M3.500 5.500h15M7.500 5.500v-3h7v3M5.500 5.500v12a1 1 0 0 0 1 1h9a1 1 0 0 0 1-1v-12M9.500 8.500v7M12.500 8.500v7'),
'user-trash-full':('M2.500 5.500h11M4.500 5.500l1-3 2.500 1 2.500-2 1 4M3.500 5.500v8a1 1 0 0 0 1 1h7a1 1 0 0 0 1-1v-8M6.500 8.500v3M9.500 8.500v3','M3.500 7.500h15M6.500 7.500l1.500-4 3 1.500 3.500-2.500 1 5M5.500 7.500v10a1 1 0 0 0 1 1h9a1 1 0 0 0 1-1v-10M9.500 10.500v5M12.500 10.500v5'),
'folder-open':('M1.500 13.500v-10a1 1 0 0 1 1-1h3l1.500 2h4.500a1 1 0 0 1 1 1v1M1.500 13.500l2-7h11l-2 7z','M2.500 18.500v-14a1 1 0 0 1 1-1h4.500l2 3h6.500a1 1 0 0 1 1 1v2M2.500 18.500l2.500-9h14.500l-2.500 9z'),
'':('M1.500 12.500v-9a1 1 0 0 1 1-1h3.500l1.500 2h6a1 1 0 0 1 1 1v7a1 1 0 0 1-1 1h-11a1 1 0 0 1-1-1z','M2.500 17.500v-13a1 1 0 0 1 1-1h5l2 3h8a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1h-15a1 1 0 0 1-1-1z'),      # every other folder
},'devices':{
**dict.fromkeys(('drive','drive-multidisk','drive-harddisk-nvme','drive-harddisk-root'),(box(1.5,3.5,13,7,1)+'M3.500 8.500h5M11.500 8.500h1',box(2.5,5.5,17,10,1.5)+'M5.500 12.500h6M15.500 12.500h1')),
**dict.fromkeys(('drive-optical','cdrom'),(c(7.5,7.5,6)+c(7.5,7.5,1.5),c(10.5,10.5,8)+c(10.5,10.5,2))),
'drive-removable-media-usb':(box(3.5,6.5,7,8,1)+'M5.500 6.500v-5h3v5',box(5.5,9.5,9,10,1.5)+'M7.500 9.500v-6h5v6'),
}}
# what the shell shows and no pack has a picture for: hardware, dialogs, the weather. The first name is the file, the others are links to it
P24=lambda n: ''.join(f'M{x} {y}l{dx} {dy}' for x,y,dx,dy in n)
def cloud(x=0,y=0,k=1): return shifted('M7 19.500a4.700 4.700 0 0 1-.4-9.400a5.800 5.800 0 0 1 11-1.300a5.400 5.400 0 0 1 .6 10.700z',x,y,k)
def arc(x,y,r,a,b):
    """a piece of a circle, clockwise, in degrees from the right"""
    p=lambda t:(x+r*math.cos(math.radians(t)),y+r*math.sin(math.radians(t))); (x1,y1),(x2,y2)=p(a),p(b); return f'M{x1:.2f} {y1:.2f}A{r} {r} 0 {int((b-a)%360>180)} 1 {x2:.2f} {y2:.2f}'
def rays(x,y,a,b,which): return ''.join(f'M{x+a*math.cos(math.radians(t)):.2f} {y+a*math.sin(math.radians(t)):.2f}L{x+b*math.cos(math.radians(t)):.2f} {y+b*math.sin(math.radians(t)):.2f}' for t in which)
def moon(x,y,k): return shifted('M20.500 14.200A8.800 8.800 0 1 1 9.800 3.500a7.200 7.200 0 0 0 10.700 10.700z',x,y,k)
PEEK={'':'','-day':arc(8,7.5,3.3,122,352)+rays(8,7.5,5.3,6.6,(180,225,270,315)),'-night':moon(11.5,-1.5,.5)}
def sky(t,low): return PEEK[t]+(cloud(3.2,1.2,.82) if t=='-day' else cloud(-1,1.2,.82) if t=='-night' else cloud(.8,-2.5,.93))+low
drops=lambda *xs: ''.join(f'M{x} 19.500l-1.200 3' for x in xs); flakes=lambda *p: ''.join(c(*q,.45) for q in p); BOLT='M12.800 15.500l-2.800 3.800h4l-2.600 3.700'
WEATHER={
'clear clear-wind':c(12,12,4.6)+rays(12,12,7.6,10.3,range(0,360,45)),'clear-night clear-wind-night':moon(0,0,1),
'few-clouds few-clouds-wind':arc(9,8.5,4.2,118,5)+rays(9,8.5,6.6,8.3,(135,180,225,270,315))+cloud(5.5,6,.75),'few-clouds-night few-clouds-wind-night':moon(9,-1.5,.62)+cloud(-.5,4.5,.82),
'clouds clouds-wind':PEEK['-day']+cloud(3,3.5,.86),'clouds-night clouds-wind-night':moon(12,-1.5,.5)+cloud(-.5,3.5,.88),
'many-clouds many-clouds-wind overcast overcast-wind':cloud(-1,3.5,.85)+'M11.500 6.500a5 5 0 0 1 9.300 1.300a4.300 4.300 0 0 1 .7 7.800',
'fog mist':cloud(.8,-3.5,.93)+'M3.500 18.500h17M6.500 22h11','windy':'M2.500 9h11.500a3.300 3.300 0 1 0-3.300-3.300M2.500 13h16a3.500 3.500 0 1 1-3.500 3.500M2.500 17h7a2.700 2.700 0 1 1-2.700 2.700',
'hail':sky('',flakes((7.5,19.5),(12,19.5),(16.5,19.5),(9.7,22.5),(14.2,22.5))),'none-available':cloud(0,0,1)+'M10 12.500l4 4M14 12.500l-4 4'}
for t in PEEK:
    WEATHER|={f'showers{t} rain{t}':sky(t,drops(8.2,12.7,17.2)),f'showers-scattered{t} freezing-scattered-rain{t}':sky(t,drops(10.2,15.2)),f'snow{t}':sky(t,flakes((7.7,19.7),(12.2,19.7),(16.7,19.7),(10,22.5),(14.4,22.5))),f'snow-scattered{t}':sky(t,flakes((9,19.7),(15.4,19.7),(12.2,22.4))),
        f'freezing-rain{t} snow-rain{t}':sky(t,drops(8.2,17.2)+flakes((12.2,19.7),(12.2,22.6))),f'storm{t} freezing-storm{t}':sky(t,BOLT),f'showers-scattered-storm{t} freezing-scattered-rain-storm{t}':sky(t,BOLT+drops(7.7,18.2)),f'snow-storm{t} snow-scattered-storm{t}':sky(t,BOLT+flakes((7,20.5),(17.7,20.5)))}
RING=c(12,12,9.7); TRI='M12 3.200L22 20.500H2z'
MORE={' '.join('weather-'+q for q in k.split()):v for k,v in WEATHER.items()}|{
'cpu':box(5.2,5.2,13.6,13.6,2)+box(9.3,9.3,5.4,5.4,.9)+'M9 5.200V2M15 5.200V2M9 22v-3.200M15 22v-3.200M5.200 9H2M5.200 15H2M22 9h-3.200M22 15h-3.200',
'video-card':'M2 4.500v16'+box(2,6,20,11,1.6)+c(14.7,11.5,2.9)+'M5.700 9.500h3M5.700 13h3M6 17v2.700h8V17',
'memory':box(1.5,6.5,21,9.5,1.4)+'M6 9.700v3M10 9.700v3M14 9.700v3M18 9.700v3M5 16v2.700M9.700 16v2.700M14.300 16v2.700M19 16v2.700',
'input-touchpad':box(2,4,20,16,2.4)+'M2 14.700h20M12 14.700V20',
'printer-network':'M6.500 8V2h11v6M6.500 17.500H4a2 2 0 0 1-2-2V10a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5.500a2 2 0 0 1-2 2h-2.500M6.500 14h11v8h-11z',
'face-smile':RING+dot(8.5,9.5)+dot(15.5,9.5)+'M7.300 14a5.300 5.300 0 0 0 9.400 0',
'emblem-success emblem-checked':RING+'M7.500 12.300l3.200 3.200 5.900-6.500',
'applications-other applications-all':box(2.5,2.5,8,8,2)+box(13.5,2.5,8,8,2)+box(2.5,13.5,8,8,2)+box(13.5,13.5,8,8,2),
'applications-utilities':'M14.300 7.200a5 5 0 0 1 6.300-4.700l-3 3 .9 2.400 2.400.9 1.100-3a5 5 0 0 1-6.700 6.200L7 20.300a2.300 2.300 0 0 1-3.300-3.300l8.300-8.300z',
'applications-office':box(2,7,20,13,2.2)+'M8.500 7V4.500h7V7M2 12.500h20M12 11.500v2.500',
'dialog-warning':TRI+'M12 9.500v5'+dot(12,17.6),'dialog-information':RING+'M12 11v6'+dot(12,7.3),'dialog-question':RING+'M9 9.300a3 3 0 1 1 4.200 2.900c-.9.400-1.200 1-1.200 1.800'+dot(12,17.2),
'dialog-password':box(3.5,10.5,17,11,2.2)+'M7 10.500V7.500a5 5 0 0 1 10 0v3'+dot(8,16)+dot(12,16)+dot(16,16),
'system-run':RING+'M9.700 7.800l6.600 4.200-6.600 4.200z','system-reboot':'M20.500 12a8.500 8.500 0 1 1-3-6.500L20.500 8M20.500 3v5h-5','system-suspend redshift-status-on':moon(0,0,1),
}
def solid(n):
    """the same for the packs of glass and card: the weather as whole shapes with a gap between them, the rest as broad lines"""
    d=MORE[n]; put=lambda d,fill,line,w=2.3: f'<path d="{d}" fill="{fill}" stroke="{line}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'; g='<g transform="translate(2 2) scale(2.5)">'
    if not n.startswith('weather'): return g+put(d,'none','#fff')+'</g>'
    parts=re.findall('M[^M]*',d); arcs=lambda p:len(re.findall('[aA]',p)); clouds=[p for p in parts if p[-1]=='z' and arcs(p)==4]; back=[p for p in parts if p not in clouds and arcs(p) and 'windy' not in n]; rest=[p for p in parts if p not in clouds+back]
    cut=[p for p in rest if 'none' in n]; r=''.join(put(p,'#fff','#fff',1.2) for p in back)
    for p in clouds: r+=put(p,'#000','#000',4.4)+put(p,'#fff','#fff',1)
    return g+r+''.join(put(p,'none','#000' if p in cut else '#fff',2) for p in rest)+'</g>'
OWN|={'preferences-desktop-font':'M1.500 19.500L7.700 4l6.200 15.500M3.700 14h8'+c(18.7,16,3.300)+'M22 12.500v7','preferences-avela-printers':MORE['printer-network']}
OWN|={k.split()[0]:v for k,v in MORE.items()}
def curves(d):
    """a path as absolute lines and curves; an arc is cut where it runs straight up or across"""
    out=[]; x=y=sx=sy=0.0
    for c,v in re.findall(r'([a-zA-Z])([^a-zA-Z]*)',d):
        v=[float(q) for q in re.findall(r'-?(?:\d+\.\d*|\.\d+|\d+)',v)]; up=c.isupper(); C=c.upper()
        if C=='Z': out.append(('Z',)); x,y=sx,sy; continue
        n={'M':2,'L':2,'H':1,'V':1,'C':6,'S':4,'A':7}[C]
        for i in range(0,len(v),n):
            q=v[i:i+n]; ox,oy=(0,0) if up else (x,y)
            if C=='H': q=[q[0]+ox,y]
            elif C=='V': q=[x,q[0]+oy]
            elif C=='A':
                r,large,sweep,ex,ey=q[0],q[3],q[4],q[5]+ox,q[6]+oy; dx,dy=(ex-x)/2,(ey-y)/2; h=math.hypot(dx,dy); r=max(r,h)
                if h<1e-6: continue
                t=math.sqrt(max(0,r*r-h*h))/h*(-1 if large==sweep else 1); cx,cy=x+dx-dy*t,y+dy+dx*t; a=math.atan2(y-cy,x-cx); b=math.atan2(ey-cy,ex-cx); s=1 if sweep else -1
                while (b-a)*s<1e-9: b+=2*math.pi*s
                stops=[a]+sorted((k*math.pi/2 for k in range(-12,13) if (k*math.pi/2-a)*s>.02 and (b-k*math.pi/2)*s>.02),key=lambda k:k*s)+[b]
                for a1,b1 in zip(stops,stops[1:]):
                    k=4/3*math.tan((b1-a1)/4)*r; p,z=(cx+r*math.cos(a1),cy+r*math.sin(a1)),(cx+r*math.cos(b1),cy+r*math.sin(b1))
                    out.append(('C',p[0]-k*math.sin(a1),p[1]+k*math.cos(a1),z[0]+k*math.sin(b1),z[1]-k*math.cos(b1),*z))
                x,y=ex,ey; continue
            else: q=[p+(ox,oy)[j%2] for j,p in enumerate(q)]
            if C=='S': q=[2*x-out[-1][3],2*y-out[-1][4],*q] if out[-1][0]=='C' else [x,y,*q]      # goes on smoothly
            x,y=q[-2:]; k='M' if C=='M' and i==0 else 'C' if C in 'CS' else 'L'; out.append((k,*q))
            if k=='M': sx,sy=x,y
    return out
def hinted(d,n,room=None):
    """a drawing of the 24 board for n pixels: what runs straight up or across comes to lie in the middle of a pixel, the rest moves along with it"""
    cs=curves(d); room=room or n; at=([],[]); x=y=sx=sy=0
    for q in cs:      # where lines and curves run along the pixels
        if q[0]=='M': x,y=sx,sy=q[1:]; continue
        pts=[(x,y),(sx,sy)] if q[0]=='Z' else [(x,y),*zip(q[1::2],q[2::2])]
        for (a,b),(c1,d1) in ((pts[0],pts[1]),(pts[-1],pts[-2])):
            if abs(a-c1)+abs(b-d1)<.02: at[0].append(a); at[1].append(b)      # a dot
            if abs(a-c1)<.02 and abs(b-d1)>.25: at[0].append(a)
            if abs(b-d1)<.02 and abs(a-c1)>.25: at[1].append(b)
        x,y=pts[-1]
    maps=[]
    for axis in (0,1):
        u=[]
        for a in sorted(at[axis]):
            if not u or a-u[-1]>.12: u.append(a)
        odd=any(abs(a-12)<.12 for a in u) and room%2==0; all_=[p for q in cs for p in q[1+axis::2]]; lo,hi=min(2.5,*all_),max(21.5,*all_); k=(room-1-odd)/(hi-lo); f=lambda a,k=k,lo=lo:.5+(a-lo)*k; out=[]
        for a in u:
            p=math.floor(f(a)+1e-6)+.5
            if out: far=f(a)-f(u[len(out)-1]); p=max(p,out[-1]+(2 if far>=1.4 else 1 if far>.35 else 0))
            out.append(p)
        for i in range(len(out)-1,-1,-1):      # pushed over the edge: everything that touches moves back
            out[i]=min(out[i],room-.5 if i==len(out)-1 else out[i+1]-(1 if u[i+1]-u[i]>.35/k else 0))
        def move(a,u=u,out=out,f=f):
            if not u: return f(a)
            if a<=u[0]: return out[0]+f(a)-f(u[0])
            if a>=u[-1]: return out[-1]+f(a)-f(u[-1])
            i=next(i for i in range(len(u)-1) if u[i]<=a<=u[i+1]); return out[i]+(out[i+1]-out[i])*(a-u[i])/(u[i+1]-u[i])
        maps.append(move)
    o=(n-room)/2; return ''.join(q[0]+' '.join(f'{maps[i%2](p)+o:.2f}'.rstrip('0').rstrip('.') for i,p in enumerate(q[1:])) for q in cs)
def stroked(d,w): return f'<path d="{d}" fill="none" stroke="#fff" stroke-width="{w:g}" stroke-linecap="round" stroke-linejoin="round"/>'
# hardware and settings, drawn as lines for the 24 board; hinted() fits them to the pixels of every size
WAVES='M16 8.500a5 5 0 0 1 0 7M18.700 5.500a9 9 0 0 1 0 13'; HORN='M2.500 9.500h4l6-5v15l-6-5h-4z'; WIFI='M2.500 9.500a13.500 13.500 0 0 1 19 0M6 13.500a8.600 8.600 0 0 1 12 0'+c(12,18.5,1.6); SCREEN=box(2.5,3.5,19,13,2)+'M12 16.500v4M7.500 20.500h9'
GEAR='M10.200 2.500h3.600l.6 2.900 2 1.100 2.800-.9 1.800 3.100-2.200 2v2.600l2.200 2-1.800 3.100-2.800-.9-2 1.100-.6 2.900h-3.600l-.6-2.900-2-1.100-2.800.9L3 15.300l2.200-2v-2.600L3 8.700l1.800-3.100 2.800.9 2-1.100z'+c(12,12,3.2)
CLOCK=c(12,12,9.5)+'M12 6.500V12l4 2.500'; SHIELD='M12 2.500l8 3v6c0 5-3.500 8.300-8 10-4.500-1.700-8-5-8-10v-6z'; BRUSH='M21.500 2.500c-4.500 2-8.500 5.500-11.500 10l2.500 2.500c4.500-3 7.500-7.500 9-12.500zM9 13.500c-2.800 0-4.200 1.700-4.200 4 0 1.700-.8 3-2.300 3.500 5 1.300 9-.5 9-4.500'; LENS=c(10,10,7.5)+'M15.500 15.500l6 6'
CUBE='M12 2.500l8.500 4.700v9.600L12 21.500l-8.500-4.700V7.200zM3.500 7.200L12 12l8.500-4.800M12 12v9.500'; FOUR=box(2.5,2.5,7.5,7.5,1.6)+box(14,2.5,7.5,7.5,1.6)+box(2.5,14,7.5,7.5,1.6); SLIDE='M2.500 6.500h9M18 6.500h3.500M2.500 17.500h3M12 17.500h9.500'+c(14.7,6.5,3)+c(8.7,17.5,3)
PERSON=c(12,7,4.5)+'M3.500 21.500a8.500 8.500 0 0 1 17 0z'; MOUSE=box(6.5,2.5,11,19,5.5)+'M12 6.500v4'; PADS='M7.500 6.500h9a5 5 0 0 1 5 5l.5 5a2.500 2.500 0 0 1-4.500 1.500l-1.500-2.500h-8l-1.500 2.500A2.500 2.500 0 0 1 2 16.500l.5-5a5 5 0 0 1 5-5zM8 9v4M6 11h4'+dot(15,12.3)+dot(17.2,9.8)
PHONE=box(6.5,2.5,11,19,2.2)+'M10.500 18.500h3'; NET=box(2.5,2.5,19,19,2.5)+'M6.500 16.500V8.500h11v8zM9.500 8.500v3M12 8.500v3M14.500 8.500v3'; MIC=box(8.5,2.500,7,12,3.5)+'M4.500 11.500a7.500 7.500 0 0 0 15 0M12 19v2.500M8.500 21.500h7'
TABS=box(6.5,2.5,15,11,1.8)+'M6.500 6.500h15'+box(2.5,9.5,15,12,1.8)+'M2.500 13.500h15'; HP='M3.500 13.500V12a8.500 8.500 0 0 1 17 0v1.500'+box(2.5,13.5,4,7,1.5)+box(17.5,13.5,4,7,1.5); KEYS=c(7.5,16.5,4.500)+'M10.700 13.300L20.500 3.500M16.500 7.500l3 3M19 5l2.500 2.500'; BLUE='M6.500 7.500l11 9-5.500 5v-19l5.500 5-11 9'
SPEAK=box(5.5,2.5,13,19,2)+c(12,14.5,3.5)+dot(12,7); LAP=box(4.5,4.5,15,11,1.8)+'M2.500 19.500h19'; CAMERA='M2.500 8.500a2 2 0 0 1 2-2h3l1.500-3h6l1.500 3h3a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-15a2 2 0 0 1-2-2z'+c(12,12.7,3.7); RACK=box(2.5,3.5,19,7,1.6)+box(2.5,13.5,19,7,1.6)+dot(6.5,7)+dot(6.5,17)+'M12.500 7h5M12.500 17h5'; DISC=c(12,12,9.5)+c(12,12,2.5); DISK=box(2.5,6.5,19,11,2)+'M6.500 13.500h7'+dot(17.5,13.5)
DEVICE={'audio-card':HORN+WAVES,'audio-headphones':HP,'audio-headset':HP+'M19.500 20.500a3 3 0 0 1-3 2h-3','audio-input-microphone':MIC,'microphone':MIC,'audio-speakers':SPEAK,'battery':box(2.5,6.5,17,11,2)+'M22 10.500v3M6.500 10.500v3M10.500 10.500v3M14.500 10.500v3','camera-photo':CAMERA,'camera-video':box(2.5,6.5,13,11,2)+'M15.500 10.500l6-3.500v10l-6-3.500',
'camera-web':c(12,9.5,7)+c(12,9.5,2.5)+'M12 16.500v4M6.500 20.500h11','cdrom':DISC,'drive-optical':DISC,'laptop':LAP,'tv':SCREEN,'drive':DISK,'drive-harddisk-root':DISK,'drive-multidisk':RACK,'drive-harddisk-nvme':box(2.5,7.5,19,9,1)+'M6.500 7.500v9M10.500 10.500h3v3h-3zM17.500 7.500v9',
'drive-removable-media-usb':box(6.5,8.5,11,13,2)+'M8.500 8.500v-6h7v6'+dot(10.5,5.5)+dot(13.5,5.5),'input-gaming':PADS,'input-keyboard':OWN['preferences-desktop-keyboard'],'input-mouse':MOUSE,'input-tablet':box(2.5,4.5,19,15,2)+'M15.500 8.500l-5 5-.8 2.300 2.300-.8 5-5z','media-flash':'M5.500 3.500a1 1 0 0 1 1-1h8l4 4v14a1 1 0 0 1-1 1h-11a1 1 0 0 1-1-1zM8.500 5.500v3M11.500 5.500v3M14.500 6.500v2',
'modem':box(2.5,13.5,19,7,1.8)+'M6.500 13.500v-8M17.500 13.500v-8'+dot(6.5,17)+dot(10.5,17),'phone':PHONE,'tablet':box(4.5,2.5,15,19,2)+'M10.500 18.500h3','network-wired':NET,'network-wireless':WIFI,'printer':MORE['printer-network']}
PROMPT='M3.500 5.500l6.500 6.500-6.500 6.500M12.500 18.500h9'; PICTURE=box(2.5,3.5,19,17,2)+c(8,8.7,1.7)+'M2.500 17l5-4.500 3.500 3 5-5.500 5.500 5.500'
SETTING={'preferences-avela-about':MORE['cpu'],'preferences-avela-backup':'M3.500 5.500v5h5M4 10.500a8.700 8.700 0 1 1-1 4.500M12.500 7.500v5l3.500 2','preferences-avela-bluetooth':BLUE,'preferences-avela-doctor':'M8.500 2.500h7v6h6v7h-6v6h-7v-6h-6v-7h6z','preferences-avela-look':BRUSH,'preferences-desktop':box(2.5,3.5,19,17,2)+'M7.500 17h9','preferences-avela-network':WIFI,'preferences-avela-phone':PHONE,
'preferences-avela-ready':'M3.500 12.500l5.500 6L20.500 5.500','preferences-avela-screen':SCREEN,'preferences-avela-software':FOUR+'M17.500 14.500v7M14.500 17.500h7','preferences-avela-remove':FOUR+'M14.500 17.500h7','preferences-desktop-icons':FOUR+c(17.75,17.75,3.75),'preferences-avela-sound':HORN+WAVES,'preferences-avela-terminal':PROMPT,'konsole':PROMPT,
'preferences-avela-wallpaper':PICTURE,'gwenview':PICTURE,'preferences-desktop-accessibility':RING+dot(12,6.7)+'M7.500 9.700l4.500 1 4.500-1M12 10.700v3l-2.500 4.500M12 13.700l2.500 4.500','preferences-desktop-baloo':LENS,'preferences-desktop-color':c(12,8.2,5.4)+c(8,15.5,5.4)+c(16,15.5,5.4),
'preferences-desktop-cursors':'M5.500 2.500l14 10-6.500 1.500-3.500 6.500z','preferences-desktop-feedback':'M4.500 17.500h15l-1.500-3v-4a6 6 0 0 0-12 0v4zM10 21.500h4','preferences-desktop-gaming':PADS,'preferences-desktop-locale':'M4.500 2.500v19M4.500 4.500c5-3 9 3 15 0v9.500c-6 3-10-3-15 0','preferences-desktop-tablet':DEVICE['input-tablet'],'preferences-desktop-thunderbolt':'M13.500 2.500l-9 11h6.500l-1.500 8 9-11.500H12z',
'preferences-desktop-user':PERSON,'preferences-desktop-virtual':FOUR+box(14,14,7.5,7.5,1.6),'preferences-online-accounts':cloud(-1,-.5,1.08),'preferences-releasenotes':RING+'M12 17.500v-10M7.500 11.500l4.500-4.500 4.500 4.500','preferences-scroll':MOUSE,'preferences-security':SHIELD+'M8.500 11.500l2.700 2.700 4.500-5',
'preferences-smart-status':box(4.5,2.5,15,19,2)+c(12,9.5,4)+'M8.500 17.500h4','preferences-system-network-server':RACK,'preferences-system-network-share':c(5.5,12,3)+c(18.5,5.5,3)+c(18.5,18.5,3)+'M8.200 10.700l7.600-3.900M8.200 13.300l7.600 3.900','preferences-system-network-vpn':SHIELD+box(8.5,10.5,7,5,1)+'M9.500 10.500V9a2.500 2.500 0 0 1 5 0v1.500',
'preferences-system-performance':'M4.500 18.500a9.500 9.500 0 1 1 15 0zM12 13.500l4-4.500'+dot(6.5,13.5)+dot(12,7),'preferences-system-splash':'M10 6.500c.8 4.500 2 5.700 6.500 6.500-4.500.8-5.700 2-6.500 6.500-.8-4.500-2-5.700-6.500-6.500 4.500-.8 5.700-2 6.500-6.500zM18.500 2.500v6M15.500 5.500h6','preferences-system-time':CLOCK,'gnome-clocks':CLOCK,'preferences-system-user-sudo':KEYS,'preferences-tabs':TABS,'preferences-web-browser-cache':TABS,
'preferences-virtualization-vm':CUBE,'preferences':SLIDE,'avela-settings':GEAR,'systemsettings':GEAR,'office-calendar':box(2.5,4.5,19,17,2)+'M2.500 9.500h19M7.500 2.500v4M16.500 2.500v4'+''.join(dot(x,y) for x in (6.5,12,17.5) for y in (13.5,17.5)),'plasmadiscover':'M5 7.500h14l1.500 14h-17zM8.500 10V6a3.500 3.500 0 0 1 7 0v4','org.kde.plasma-systemmonitor':'M2.500 12.500h4l3-8 5 15 3-7h4','org.pulseaudio.pavucontrol':'M5.500 2.500v5M5.500 13.500v8M12 2.500v9M12 17.500v4M18.500 2.500v3M18.500 11.500v10'+c(5.5,10.5,3)+c(12,14.5,3)+c(18.5,8.5,3)}
# the marks met most often, from true circles and lines; with a number, the simpler drawing up to that size
VS='M16.500 2.500l5 2.400v14.200l-5 2.400L3.500 9.700l1.700-1.500 11.300 8.700V7.100L5.200 15.800l-1.700-1.500z'; CHROME=RING+c(12,12,4)+'M12 8h8.600M8.500 14L4.200 6.600M15.500 14l-4.300 7.500'; BUBBLE='M2.500 21.500l1.400-5a9.300 9.300 0 1 1 3.600 3.600z'
STEAM=c(12,12,9.5)+c(15.2,9.2,3.3)+c(8.7,15.8,2.2)+'M2.800 12.600l3.800 2.300M10.300 14.200l2.500-2.600'
BRAND={'whatsapp':BUBBLE+'M8.800 7.200h1.600l1.200 2.900-1.300 1.200a6.500 6.500 0 0 0 2.900 2.900l1.200-1.300 2.900 1.200v1.600a1.300 1.300 0 0 1-1.300 1.300C11.300 17 7.500 13.200 7.500 8.500a1.300 1.300 0 0 1 1.300-1.300z','blender':c(14.7,14,6.4)+c(14.7,14,2.4)+'M10.500 3.500l9 6.300M5.500 7.600h9.200M2.500 17.500l7.300-7.700','steam':STEAM+c(15.2,9.2,1.2),
'spotify':RING+'M6.800 9.300c3.700-1 7.500-.6 10.700 1.200M7.300 12.600c3.100-.8 6.200-.4 8.900 1.100M7.900 15.700c2.400-.6 4.700-.3 6.900.9','telegram':RING+'M6.300 11.700L17.300 7.300l-1.800 9.700-3.700-2.700-2 2-.4-3.600zM9.400 12.700l7.900-5.400','vscode':VS,'code-insiders':VS,'google-chrome':CHROME,'chromium':CHROME,
'discord':'M8.700 5.500c-1.900.3-3.400.9-4.600 1.700C2.700 9.900 2.200 13.300 2.500 17c1.600 1.200 3.200 2 5 2.500l1.200-2.200M15.300 5.500c1.900.3 3.400.9 4.600 1.700 1.400 2.700 1.900 6.100 1.600 9.800-1.600 1.200-3.200 2-5 2.500l-1.200-2.200M8.700 5.500c2.200-.4 4.400-.4 6.600 0M6.800 16.500c3.400 1.500 7 1.500 10.400 0'+c(8.7,12,1.8)+c(15.3,12,1.8),
'org.kde.dolphin':'M2.500 11c1.200-.4 2-1.200 2.700-2.200C6.900 5.700 10 4.200 13.500 4.300l4.200-1.800c-.4 1.200-.4 2.300 0 3.400 2.700 2.600 3.600 6.200 2.500 10.200l1.300 5.400c-1.300-1.200-2.700-1.600-4.200-1.500-1.200 0-2.300.6-3.100 1.500.2-2.100 1.200-3.800 2.900-4.900.7-3.100-.4-5.300-3.200-6.300-2.500 1-5 1.700-7.500 1.600-1.700-.1-3-.3-3.900-.9zM10.300 12c0 1.600.9 2.900 2.500 3.600'+dot(8.8,8.300),
'github-desktop':RING+'M9.300 21v-2.900c-2.200.4-2.900-.9-3.500-2.100M14.700 21v-3.500c0-.9-.2-1.400-.6-1.800 2.300-.4 4-1.600 4-4.700 0-1.200-.4-2.200-1.100-3 .2-.9.1-1.800-.2-2.600-1 0-1.900.5-2.700 1.100a9 9 0 0 0-4.200 0C9.100 5.900 8.200 5.400 7.200 5.400 6.900 6.200 6.800 7.100 7 8c-.7.800-1.100 1.800-1.100 3 0 3.100 1.700 4.300 4 4.700-.4.400-.6.900-.6 1.500v1',
'firefox':'M4.800 6.200c-3.200 4.300-2.900 9.300.6 12.600a9.500 9.500 0 0 0 15.600-4.300c1.100-4.300-.7-7.700-3.400-9.300C15.800 4.600 14.200 4 14 2.500c-2.300 1.700-3 3.500-2.800 5.700 2.700.2 4.900 2 4.900 5a4.300 4.300 0 0 1-8.600.4c-.1-1.900.9-2.900 2.600-3.300L8.600 8.400c.3-.9.3-1.600.2-2.400-1.200.2-2 .7-2.600 1.500-.6-.2-1.100-.6-1.400-1.300z',
'gimp':'M3 9c2 1.400 4.200 1.200 6.200.2 4-2 8.300-1.200 12.300-6.700.4 8-1.200 15.300-9 16.300-5 .5-8.300-2.200-9-5.300M11.500 14.500c2 .8 4 .4 5.500-1M14.500 18.300l6 3.200'+c(8.3,12,1.8)+c(14,10.300,1.8),
'vlc':'M10.500 2.500h3l4.200 14H6.300zM9 7.500h6M7.600 12h8.800M6.300 16.500H4.500l-2 5h19l-2-5h-1.800'}
SIMPLE={'whatsapp':(20,BUBBLE+'M8 9.700l2.200-2.200M14.300 16l2.200-2.200M9.100 8.600c.2 3.500 2.800 6.100 6.300 6.300'),'steam':(32,STEAM)}
OWN|=DEVICE|SETTING|BRAND
GENERAL={'accessories-dictionary':box(4.5,2.5,15,19,2)+'M4.500 17.500h15M9 13.500l3-7 3 7M10 11.500h4','knotes':'M2.500 4.500a2 2 0 0 1 2-2h15a2 2 0 0 1 2 2v10.500l-6.500 6.500h-10.500a2 2 0 0 1-2-2zM21.500 15h-6.500v6.500M6.500 7.500h11M6.500 11.500h7','applications-games':PADS,'applications-graphics':BRUSH,'applications-multimedia':MORE['system-run'],'baloo':LENS,'system-help':MORE['dialog-question'],'hwinfo':MORE['cpu'],
'kget':'M12 2.500v13M6.500 10l5.500 5.500 5.500-5.500M3.500 20.500h17','kpat':box(9.5,5.5,12,16,2)+'M9.500 18l-3.500 1L2.500 5l9-2.500.8 3','qt6ct':SLIDE,'krunner':LENS+'M8 7.500l2.500 2.500L8 12.500','system-lock-screen':box(3.5,10.5,17,11,2)+'M7.500 10.500v-3a4.500 4.500 0 0 1 9 0v3'+dot(12,16),'system-software-update':RING+'M12 17.500v-10M7.500 11.500l4.500-4.500 4.500 4.500',
'system-users':c(9,7,4.500)+'M2.500 20.500a6.500 6.500 0 0 1 13 0zM16 2.900a4.500 4.500 0 0 1 0 8.200M18 14.500a6.500 6.500 0 0 1 3.500 6','user-info':PERSON}
OWN|=GENERAL
# files at 16 and 22 pixels: a sheet with one simple sign, by the kind of file; what is not here has lines of text
FILE=('M3.500 1.500h6l3 3v10h-9zM9.500 1.500v3h3','M4.500 2.500h8l5 5v12h-13zM12.500 2.500v5h5')
SHEET={'':'M5.500 7.500h5M5.500 9.500h5M5.500 11.500h3','code':'M6.500 7.500l-1.500 2 1.500 2M9.500 7.500l1.500 2-1.500 2','picture':'M4 12.500l2.500-3.500 2 2.500 1-1 2.500 2.500'+dot(9.5,7.5),'sound':'M6.500 11.500v-4h3.500v3.500'+dot(6,11.6)+dot(9.5,11.1),'film':'M6.500 7v5l4-2.500z',
'zip':'M7.500 5.500v1M8.500 7.500v1M7.500 9.500v1M8.500 11.500v1','run':'M5.500 7.500l2 2-2 2M9 11.500h1.500','table':'M5.500 7.500h5v5h-5zM5.500 10h5M8 7.500v5','font':'M5.500 12l2.500-5 2.500 5M6.500 10.500h3','disc':c(8,9.5,2.5)+dot(8,9.5),'lock':'M5.500 9h5v3.500h-5zM6.500 9V8a1.500 1.500 0 0 1 3 0v1','plain':'','bin':'M5.500 8h5M6.500 8v4.500h3V8','mail':'M5 7.500h6v4.500H5zM5 7.700l3 2.300 3-2.300'}
KIND={'zip':'application-zip application-x-pkg text-x-install application-x-gba-rom','lock':'encrypted application-vnd.apple.pkpass','picture':'image image-svg application-vnd.iccprofile viewbib','sound':'audio-aac audio-x-wavpack audio-opus podcast application-x-cue','film':'uri-mms text-vtt','run':'exec text-x-script text-x-sh application-x-root application-x-kde-desktop',
'table':'text-csv text-x-sql x-office-presentation application-xmind text-calendar','font':'font-otf libreoffice-formula text-x-po','disc':'virtualbox-hdd model-3mf application-x-blender text-dockerfile','plain':'none empty','bin':'application-x-trash','mail':'message text-vcard',
'code':'text-javascript application-json text-x-php text-x-typescript text-x-dart text-x-awk application-x-gdscript application-x-ipynb+json text-x-java text-x-tex text-x-perl text-x-python text-x-r text-x-ruby text-csharp text-css text-htmlh text-x-adasrc text-x-asm text-x-c++ text-x-c++hdr text-x-chdr text-x-go text-x-haskell text-x-kotlin text-x-lua text-x-nim text-x-objchdr text-x-pascal text-x-qml text-x-rust text-x-sass text-x-scala text-x-swift text-x-tcl text-x-vala text-yaml text-rdf application-rss+xml'}
KIND={n:k for k,v in KIND.items() for n in v.split()}
def leaf(n):
    s=SHEET[KIND.get(n,'')]; return FILE[0]+s,FILE[1]+(shifted(s,.3,.3,1.35) if s else '')
THICK={16:1.3,22:1.5}
def small(names):
    """kind/size/name and the drawing, for the names of these kinds; a device nobody drew here is made like the marks of programs"""
    r=[]
    for kind,own in SMALL.items():
        for n in names[kind]:
            for i,z in enumerate(THICK):
                live=14 if z==16 else 18; d=(own.get(n) or own.get('') or [hinted(DEVICE[n],z,live)]*2)[i]; r.append((f'{kind}/{z}/{n}',stroked(d,THICK[z])))
    for n in names['mimes']:
        for z,d in zip(THICK,leaf(n)): r.append((f'mimes/{z}/{n}',stroked(d,THICK[z])))
    return r
# the signs of the systems from true lines, circles and turns; what is even in the original is even here to the last digit
def moved(d,f): return ''.join(q[0]+' '.join(f'{v:.3f}' for p in zip(q[1::2],q[2::2]) for v in f(*p)) for q in curves(d))
def turned(d,k,x=12,y=12): return ''.join(moved(d,lambda a,b,s=math.sin(i*2*math.pi/k),c=math.cos(i*2*math.pi/k):(x+(a-x)*c-(b-y)*s,y+(a-x)*s+(b-y)*c)) for i in range(k))
def both(d): return d+moved(d,lambda x,y:(24-x,y))
def corners(*v,k=19/24,inset=0):
    """a shape with straight sides out of a 24 wide original, drawn a little inside its own edge"""
    p=[(12+(x-12)*k,12+(y-12)*k) for x,y in v]; n=len(p); side=1 if sum(p[i-1][0]*p[i][1]-p[i][0]*p[i-1][1] for i in range(n))>0 else -1; q=[]
    for i in range(n):
        (ax,ay),(bx,by),(cx,cy)=p[i-1],p[i],p[(i+1)%n]; ux,uy,vx,vy=bx-ax,by-ay,cx-bx,cy-by; l,m=math.hypot(ux,uy),math.hypot(vx,vy); ux,uy,vx,vy=ux/l,uy/l,vx/m,vy/m
        t=inset*side*math.tan(math.atan2(ux*vy-uy*vx,ux*vx+uy*vy)/2); q.append((bx-uy*inset*side-ux*t,by+ux*inset*side-uy*t))
    return 'M'+'L'.join(f'{x:.3f} {y:.3f}' for x,y in q)+'z'
def about(d,k,x,y): return moved(d,lambda a,b:(x+(a-x)*k,y+(b-y)*k))
def wing(d,k,x,y): return about(moved(d,lambda a,b:(.6+a*.095,.22+b*.095)),k,x,y)
def round_arc(x,y,r,a,b): a,b=math.radians(a),math.radians(b); return f'M{x+r*math.cos(a):.4f} {y+r*math.sin(a):.4f}A{r} {r} 0 {int(b-a>math.pi)} 1 {x+r*math.cos(b):.4f} {y+r*math.sin(b):.4f}'
SYSTEMS={'almalinux':moved(turned('M12 10.200C11 6.200 12.300 4.100 14.100 4.100C15.800 4.100 16.100 5.700 15.500 7.300'+c(17.8,4.2,.35),5),lambda x,y:(12+(x-12)*.96,11+(y-12)*.96)),
'alpinelinux':'M'+'L'.join(f'{12+9.5*math.cos(i*math.pi/3):.3f} {12+9.5*math.sin(i*math.pi/3):.3f}' for i in range(6))+'zM5.700 14.700l4.700-5.200 4.700 5.200M13.300 10.900l1.300-1.400 4.200 5.200',
'archlinux':both('M12 2.500C10.500 6.800 7.800 12 2.500 21.500 5.200 19.900 7.400 19 9.500 18.500 9 15 10.300 13 12 13'),
'artixlinux':corners((6.626,11.018),(.295,24),(19.083,16.238),inset=.5)+corners((12,0),(7.873,8.462),(19.231,14.825),inset=.5)+corners((20.472,17.37),(14.546,20.772),(23.706,24),inset=.35),
'avela':wing('M129.340 28.910L215.740 175.350A9.230 9.230 0 0 1 207.300 189.260A111.510 111.510 0 0 1 112.740 29.610A9.420 9.420 0 0 1 129.340 28.910z',.95,17,10.5)+wing('M87.160 68.640A124.270 124.270 0 0 0 101.240 138.870A79.680 79.680 0 0 1 31.310 188.230A8.180 8.180 0 0 1 23.870 175.910z',.92,5.2,14)+wing('M112.700 145.500A39.170 39.170 0 0 0 151.870 184.660A39.170 39.170 0 0 0 112.700 223.830A39.170 39.170 0 0 0 73.530 184.660A39.170 39.170 0 0 0 112.700 145.500z',.86,11.3,18.6),
'debian':'M10.800 21.500C6.800 19.500 4.500 15.500 4.500 11.300 4.500 6.300 8 2.500 12.600 2.500 16.600 2.500 19.500 5.400 19.500 9.200 19.500 12.700 17.200 15.200 14.300 15.200 11.800 15.200 10 13.400 10 11.200 10 9 11.500 7.600 13.300 7.600 14.300 7.600 15 7.900 15.600 8.500',
'deepin':RING+'M7.300 3.750C7 9.500 8.500 14 11.700 14 14 14 15.300 11.700 15.500 8.700M3 15C9 18.500 17.500 17 15.500 8.700M9.500 21.100C16.500 20.500 20.500 14.500 15.500 8.700M14.700 2.900C11.300 5.300 10 8 10.600 10.700 11.800 8.700 14.500 6.800 19 5.600',
'elementary':RING+'M4.030 17.200C9 16.300 15 11.800 15 7.900 15 5.900 13.700 4.900 12.200 4.900 9.100 4.900 6.600 8.300 6.600 12 6.600 15 8.600 17.200 11.700 17.200 15.700 17.200 19 13.400 21 9',
'endeavouros':'M13.500 4C17.300 7.800 21.500 13 21.500 16.300c0 2-1.500 2.900-3.700 3.200-4 .5-9 .5-14.200.4l1.400-2.400-2.500-.5zM13.300 8.200L7.900 16.200c2.600.3 5 .4 7.300.3 2.400-.1 3-1.100 2.500-2.900C17.100 11.500 15.200 9.800 13.300 8.200z',
'fedora':'M12 2.500a9.500 9.500 0 0 1 0 19H5a2.500 2.500 0 0 1-2.500-2.500V12a9.500 9.500 0 0 1 9.500-9.500zM17 8.700a2.400 2.400 0 0 0-4.800 0v6.300a2.900 2.900 0 1 1-2.900-2.900h6.300',
'garudalinux':'M21.500 11.700V10.300L16.600 5.400H9.700L2.500 12.600 8.100 18.200H14.600L18.200 14.600H8.600M21.500 10.300H11.600L14.400 7.500',
'gentoo':'M10.300 2.500C14 2.500 21 8 21 11.300 21 14 11.500 21.500 6.700 21.500 4.300 21.500 3 19.800 3 17.600 3 14.800 6 13.800 8.600 11.500 6 10.300 3.300 9.800 3.300 7.700 3.300 5.300 7 2.500 10.300 2.500z'+c(12.3,8,2),
'kalilinux':'M3.800 3.500C7.500 3.200 11 4.200 13.200 6.500 9.700 5.700 5.900 5.900 2.500 7.300M13.200 6.500C9.900 7 7 8.500 4.700 11M13.200 6.500C13.300 7.600 13.600 8.200 14.200 8.700 16.700 8.400 18.600 9.400 19.900 10.700L21.500 12.400 19.600 12.600M14.200 8.700C11.200 9 10.800 11.600 11.900 13.100 13.200 14.900 15 14.500 16.800 14.700 19.800 15.100 21.300 16.900 21.500 19.200M16.800 14.700C18.900 16 19.700 18 19.600 20.500',
'kdeneon':RING+c(12,12,6)+c(12,12,2.5),'linuxmint':RING+'M7.200 6.800v7.200a2.500 2.500 0 0 0 2.500 2.500h4.700a2.500 2.500 0 0 0 2.500-2.500v-3.900a1.600 1.600 0 0 0-3.200 0v3.300M13.700 10.100a1.600 1.600 0 0 0-3.200 0v3.300',
'manjaro':'M2.500 2.500h12.050v5.100H7.600v13.900H2.500zM9.450 9.450h5.100v12.050h-5.100zM16.400 2.500h5.100v19h-5.100z','mxlinux':box(2.5,3.5,19,17,1.3)+both('M12 11.100L8.200 6.700M12 11.100L6.400 17.300H12'),
'nixos':about(turned('M3.100 6.600H12.900M6.500 2.500L8.900 6.600',6),.88,12,12),'opensuse':'M4.100 6.080A9.500 9.500 0 1 1 4.400 18.300C8 17.500 14 18.600 17.900 15.800M4.100 6.080C9 6.200 15 6.300 16.800 8.900 17.900 10.500 18.400 12 18.500 13 15.300 15.500 11 14.700 7.200 12.200'+c(13.1,10.5,2.2),
'popos':RING+'M11.400 15.400L7.100 7.900C7.500 6.300 9.100 5.400 10.500 5.600 12.600 5.900 13.700 8.200 13.200 9.800 12.800 11.200 11.600 11.900 9.700 12.300M16.900 8.200L15.300 13.200'+dot(14.7,15.5)+'M8.200 18.300h7.600',
'redhat':'M6.600 9.800L8.100 5.900C8.600 4.700 9.500 4.800 10.200 5.200 11 5.700 11.400 4.700 12.100 4.800 13.500 5 15.800 5.900 16.700 6.500 17.200 6.900 17.400 7.500 17.500 8L18.400 12.200C18.100 13.600 16 13.900 13.800 13.600 10.500 13.100 6.800 11.500 6.600 9.800zM6.600 9.800C4.500 9.900 2.500 10.600 2.500 12.300 2.500 15.500 10 19.200 15.900 19.200 19.500 19.200 21.500 17.600 21.500 15.600 21.500 14.200 20.200 12.900 18.400 12.200',
'rockylinux':'M5.230 18.670A9.500 9.500 0 1 1 20.970 15.130L14.870 9.030zM19.240 18.160L14.870 13.790 8.020 20.630A9.500 9.500 0 0 0 19.240 18.160z','solus':RING+'M10.600 5.200C9.800 8.500 7.800 12 5.800 15h4.800zM13.300 8.300C15.800 10.300 17.300 12.700 17.700 15H13.300C14 12.800 14 10.500 13.300 8.300zM3.900 16.900C9 18.100 15 18.100 20.100 16.900',
'ubuntu':''.join(c(13.25+8*math.cos(math.radians(a)),12+8*math.sin(math.radians(a)),2.5)+round_arc(13.25,12,8,a+35,a+85) for a in (60,180,300)),
'zorin':corners((4,18.944),(5.995,22.4),(18.005,22.4),(20,18.944))+corners((4,5.056),(5.995,1.6),(18.005,1.6),(20,5.056))+corners((24,12),(21.987,15.488),(9.216,15.488),(21.987,8.512))+corners((0,12),(2.013,8.512),(14.784,8.512),(2.013,15.488))}
OWN|={'@'+k:v for k,v in SYSTEMS.items()}; SQUARE='@manjaro','@mxlinux'      # square ones: on whole pixels, and a little smaller than the round ones
# folders, files, devices and tools at large sizes: the same signs, set on a folder or a sheet of the 70 board
STAR='M'+'L'.join(f'{12+q*math.sin(i*math.pi/5):.2f} {12.7-q*math.cos(i*math.pi/5):.2f}' for i,q in enumerate([10,4.4]*5))+'z'; PUZZLE='M4.500 7.500h4.700a2.700 2.700 0 1 1 4.600 0h4.700v4.700a2.700 2.700 0 1 1 0 4.600v4.700h-14v-4.700a2.700 2.700 0 1 0 0-4.600z'
NOTE='M8.500 17.500V5.500l11-2.500v12.500'+c(5.5,17.5,3)+c(16.5,15.5,3); CODE='M7.500 6.500L2.500 12l5 5.500M16.500 6.500l5 5.500-5 5.500M13.500 4.500l-3 15'; HOUSE='M2.500 11.500L12 3l9.500 8.500M5.500 9v12h13V9M9.500 21v-6.500h5V21'
PAGE='M4.500 2.500h10l5 5v14h-15zM8.500 11.500h7M8.500 16.500h7'; DATA='M3.500 5.500c0-1.700 3.800-3 8.500-3s8.500 1.300 8.500 3-3.800 3-8.500 3-8.500-1.300-8.500-3v13c0 1.700 3.800 3 8.500 3s8.500-1.300 8.500-3v-13M3.500 12c0 1.700 3.800 3 8.500 3s8.500-1.300 8.500-3'
MAIL=box(2.5,4.5,19,15,2)+'M3.500 6.500l8.500 6.500 8.500-6.500'; SAY='M4.500 3.500h15a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-8l-5 4.500v-4.500h-2a2 2 0 0 1-2-2v-9a2 2 0 0 1 2-2z'; GRID=box(2.5,3.5,19,17,2)+'M2.500 9.200h19M2.500 14.800h19M8.800 3.500v17M15.200 3.500v17'; BIN='M3.500 5.500h17M9 5.500v-3h6v3M5.500 5.500l1 16h11l1-16M10 10v7M14 10v7'
FILM=box(2.5,3.5,19,17,2)+'M10 8.500v7l5.500-3.500z'; SUMS=box(4.5,2.5,15,19,2)+'M8.500 6.500h7v2h-7z'+''.join(dot(x,y) for x in (8.5,12,15.5) for y in (12.5,17)); BRANCH=c(6.5,5,2.5)+c(6.5,19,2.5)+c(17.5,7.5,2.5)+'M6.500 7.500v9M17.500 10c0 4-5 4-9.500 6.800'; LETTER='M4.500 20.500L12 3.500l7.500 17M7.300 14.500h9.400'
SOUND='M2.500 10.500v3M7.300 6.500v11M12 2.500v19M16.700 6.500v11M21.500 10.500v3'; TREE=box(8.5,2.5,7,6,1.2)+box(2.5,15.5,7,6,1.2)+box(14.5,15.5,7,6,1.2)+'M12 8.500v3.500M6 15.500V12h12v3.500'; PIN='M12 21.500c-4.500-5-7-8.500-7-12a7 7 0 0 1 14 0c0 3.500-2.500 7-7 12z'+c(12,9.5,2.5); PARCEL=CUBE+'M7.700 4.900l8.600 4.800'
ZIP='M12 2.500v2M10 6.500h4M12 8.500v2M10 12.500h4M9.500 15.500h5v4a2 2 0 0 1-5 0z'; SHAPES=c(8.5,8.5,6)+box(10.5,10.5,11,11,1.5); BOARD_='M2.500 3.500h19M4.500 3.500v12h15v-12M12 15.500v2M12 17.500l-4 4M12 17.500l4 4M8.500 11.500v-2M12 11.500v-4M15.500 11.500v-3'; ROOT='M2.500 13.500h3l4 7L14 4.500h7.500'; LOCK=GENERAL['system-lock-screen']; DOWN=GENERAL['kget']; PEOPLE=GENERAL['system-users']; CARD=box(2.5,5.5,19,13,2)+'M2.500 10.500h19M6.500 14.500h4'
ON_FOLDER={'folder':'','desktop':SCREEN,'folder-deb':CUBE,'folder-android':'M4.500 15.500a7.500 7.500 0 0 1 15 0zM7.500 6l1.700 2.700M16.500 6l-1.700 2.700'+dot(9,12.5)+dot(15,12.5),'folder-apps':SETTING['preferences-desktop-virtual'],'folder-tar':ZIP,'folder-audio':NOTE,'folder-book':'M12 6.500c-2.500-2-6-2.500-9.500-2v14c3.500-.5 7 0 9.500 2 2.500-2 6-2.500 9.500-2v-14c-3.500-.5-7 0-9.500 2zM12 6.500v14','folder-bookmark':'M6.500 2.500h11v19L12 16.500l-5.500 5z',
'folder-books':box(2.5,3.5,5,17,1)+box(7.5,3.5,5,17,1)+'M14.500 5.500l4-1 3.500 15-4 1z','folder-calculate':SUMS,'folder-calendar':SETTING['office-calendar'],'folder-camera':CAMERA,'folder-chart':'M2.500 20.500h19M6.500 20.500v-7M12 20.500v-16M17.500 20.500v-11','folder-cloud':cloud(-1,-.5,1.08),'folder-code':CODE,'folder-comic':SAY,'folder-crash':MORE['dialog-warning'],'folder-database':DATA,'folder-unlocked':box(3.5,10.5,17,11,2)+'M7.500 10.500v-3a4.500 4.500 0 0 1 8.700-1.500'+dot(12,16),'folder-paint':BRUSH,'folder-docker':CUBE,'folder-document':PAGE,'folder-download':DOWN,'folder-locked':LOCK,'folder-extension':PUZZLE,'folder-font':LETTER,
'folder-game':PADS,'folder-git':BRANCH,'folder-love':'M12 20.500C5.500 15.500 2.500 12.500 2.500 8.700a4.800 4.800 0 0 1 9.500-1.200 4.800 4.800 0 0 1 9.500 1.200c0 3.800-3 6.800-9.500 11.800z','user-home':HOUSE,'folder-html':RING+'M2.500 12h19M12 2.500c-5.500 5.500-5.500 13.500 0 19 5.500-5.500 5.500-13.500 0-19z','folder-image-people':PEOPLE,'folder-image':PICTURE,'folder-java':'M4.500 9.500h12v6a5 5 0 0 1-5 5h-2a5 5 0 0 1-5-5zM16.500 11h2a2.500 2.500 0 0 1 0 5h-2M8.500 3v3M12.500 3v3','folder-log':'M4.500 5.500h15M4.500 12h15M4.500 18.500h9','folder-mail':MAIL,'folder-movies':FILM,'folder-music':NOTE,'folder-remote':TREE,'folder-notes':GENERAL['knotes'],
'folder-podcast':MIC,'folder-print':DEVICE['printer'],'folder-sign':'M3.500 16.500L16 4l4 4L7.500 20.500l-5 1zM13.500 6.500l4 4','folder-public':SETTING['preferences-system-network-share'],'folder-recent':CLOCK,'folder-root':DISK,'folder-search':LENS,'folder-script':PROMPT,'folder-starred':STAR,'folder-steam':STEAM,'folder-system':GEAR,'folder-table':GRID,'folder-temp':'M5.500 2.500h13M5.500 21.500h13M7.500 2.500c0 5 1.500 7 4.500 9.500 3-2.500 4.500-4.500 4.500-9.500M7.500 21.500c0-5 1.500-7 4.500-9.500 3 2.500 4.500 4.500 4.500 9.500','folder-template':TABS,'folder-trash':BIN,'folder-user':PERSON,'folder-users':PEOPLE,'folder-video':DEVICE['camera-video'],'folder-windows':box(2.5,2.5,19,19,1)+'M12 2.500v19M2.500 12h19'}
ON_SHEET={'empty':'','application-zip':ZIP,'application-rss+xml':'M4.500 11.500a8 8 0 0 1 8 8M4.500 4.500a15 15 0 0 1 15 15'+c(6,18,1.5),'encrypted':KEYS,'image':PICTURE,'viewbib':ON_FOLDER['folder-books'],'application-gpx+xml':PIN,'image-svg':'M4.500 18.500C6 8.500 18 15.500 19.500 5.500'+box(2.5,17,4,4,.5)+box(17.5,3,4,4,.5),'text-rdf':SETTING['preferences-system-network-share'],'message':MAIL,'odf':SHAPES,'none':'M7.500 8a4.500 4.500 0 1 1 6.800 3.900c-1.500.9-2.300 1.800-2.300 3.600'+dot(12,20),'audio-aac':SOUND,'text-x-copying':c(12,8.5,6)+'M8.500 13.500l-2 8 5.500-3 5.500 3-2-8','text-x-sql':DATA,'application-vnd.apple.pkpass':CARD,'application-x-cue':DISC,
'application-vnd.iccprofile':SETTING['preferences-desktop-color'],'font-otf':LETTER,'text-x-script':PROMPT,'text-csv':GRID,'x-office-presentation':BOARD_,'application-x-gba-rom':PADS,'libreoffice-formula':ROOT,'uri-mms':FILM,'application-xmind':TREE,'audio-x-wavpack':SOUND,'text-x-install':DOWN,'application-x-blender':BRAND['blender'],'exec':GEAR,'model-3mf':CUBE,'text-x-po':SETTING['preferences-desktop-locale'],'application-x-kde-desktop':TABS,'application-x-pkg':PARCEL,'virtualbox-hdd':SETTING['preferences-smart-status'],'application-x-root':TREE,'text-vtt':SAY+'M6.500 8.500h11M6.500 12h7','application-x-trash':BIN,'audio-opus':NOTE,'podcast':MIC,'text-calendar':SETTING['office-calendar'],'text-dockerfile':CUBE,'text-vcard':PERSON,
'text-x-apport':MORE['dialog-warning'],'text-x-authors':PEOPLE,'text-x-changelog':CLOCK,'text-x-preview':LENS,'text-plain':'M3.500 5.500h17M3.500 12h17M3.500 18.500h11','viewpdf':'M3.500 5.500h17M3.500 12h17M3.500 18.500h11','viewps':PICTURE,'text-rtf':'M3.500 5.500h17M3.500 12h17M3.500 18.500h11'}
FOLDER='M7.600 21.500v-4.500a4 4 0 0 1 4-4h11.600a4 4 0 0 1 2.900 1.200l3.300 3.400a4 4 0 0 0 2.900 1.200h22.100a4 4 0 0 1 4 4v30.700a4 4 0 0 1-4 4h-42.800a4 4 0 0 1-4-4zM7.600 27.500h50.800'
SHEETS='M16 10a3.500 3.500 0 0 1 3.500-3.500h22l13 13v39.500a3.500 3.500 0 0 1-3.500 3.500h-31.500a3.500 3.500 0 0 1-3.500-3.500zM41.500 6.500v9.500a3.500 3.500 0 0 0 3.500 3.500h9.500'
def large(kind,n,label,w=PLAIN*70):
    """a large icon as lines, or nothing when it is not one of these"""
    def on(d,x,y,k): return f'<g transform="translate({x} {y}) scale({k}) translate(-12 -12)">{stroked(d,w/k)}</g>' if d else ''
    if kind=='places' and n in ON_FOLDER: return stroked(FOLDER,w)+on(ON_FOLDER[n],33,42.5,1.05)
    if kind=='places' and n=='folder-open': return stroked('M7.600 53v-36a4 4 0 0 1 4-4h11.600a4 4 0 0 1 2.900 1.200l3.300 3.400a4 4 0 0 0 2.900 1.200h17.100a4 4 0 0 1 4 4v4.700M7.600 54.500l7.300-24a4 4 0 0 1 3.800-3h42a2.500 2.500 0 0 1 2.400 3.200l-7.200 24a4 4 0 0 1-3.800 2.800h-41.500a3 3 0 0 1-3-3',w)
    if kind=='places' and n in ('user-trash','user-trash-full'): return on(BIN if n=='user-trash' else 'M3.500 7.500h17M5.500 7.500l1 14h11l1-14M10 11.500v6M14 11.500v6M6.500 7.500l1.500-4 4 1.500 3-2.500 2.500 5',35,35,2.75)
    if kind=='places' and n=='network-workgroup': return on(ON_FOLDER['folder-html'],35,35,2.75)
    if kind=='mimes' and (label or n in ON_SHEET): return stroked(SHEETS,w)+(on(ON_SHEET.get(n,CODE),35.3,34,.95) if label else on(ON_SHEET[n],35.3,41,1.2))
    if kind in ('devices','apps') and n in OWN: return on(OWN[n],35,35,2.75)
def placed(m,n,M):
    """moved and stretched by less than a pixel, so that its outer edges lie on whole pixels when it is n wide"""
    ys,xs=np.flatnonzero(m.any(1)),np.flatnonzero(m.any(0))
    if not len(ys): return m
    n-=2 if n>28 else 0; edge=round(M/(n+2)) if n>26 else 0; q=(M-2*edge)/n; (t,b),(l,r)=(ys[0],ys[-1]+1),(xs[0],xs[-1]+1); part=m[t:b,l:r]; h,w=part.shape; e=round(.09*max(h,w)); full=min(h,w)>.88*max(h,w) and all(c.any() for c in (part[:e,:e],part[:e,-e:],part[-e:,:e],part[-e:,-e:]))      # a square looks larger than a circle just as wide
    im=Image.fromarray(m[t:b,l:r])
    def fit(a,z):
        size=max(1,round((z-a)/max(b-t,r-l)*n*(.9 if full else 1))); size+=(size-n)%2 if size<n else 0; size=min(size,n); return edge+round((n-size)/2*q),edge+round((n+size)/2*q)
    high,wide=fit(t,b),fit(l,r); (t,b),(l,r)=high,wide; o=np.zeros_like(m); o[t:b,l:r]=np.asarray(im.resize((r-l,b-t),Image.NEAREST)); return o
def make(job):
    file,name,shape,ink,sizes=job; name='@'*(file=='marks')+name; m=shape>.5; r=[]
    for n,share in sizes:
        z=min(M,max(256,round(16/share))) if n and file!='marks' else M      # small ones need no big board
        s=shape if z==M else np.asarray(Image.fromarray(shape).resize((z,z),Image.BOX)); b=placed(s>.5,n,z) if n else m; l=drawn(b,share*z,NARROW.get(name,.6),0<n<=LETTERS.get(name,0)) if not n or name not in OWN and name not in JET else owned(jet(JET[name],n>=28) if name in JET else SIMPLE[name][1] if n<=SIMPLE.get(name,(0,))[0] else OWN[name],share,z,n,.93 if name in JET or name in SQUARE else 1,name[1:] in SYSTEMS and name not in SQUARE)>.5
        big=None if n else large(file,name,ink is not None)
        if big: l=board(big,M,'0 0 70 70')>.5
        if ink is not None: l|=ink>.5
        r.append((file if not n else 'marks' if file else str(n),f'{name[1:]}-{n}' if n and file else name,path(l,z,1 if 0<n<=32 else 2)))
    return r
if __name__=='__main__':
    import cards
    from concurrent.futures import ProcessPoolExecutor
    
    # one outline and one line for the fold; paper.webp keeps the pieces of card
    BACK,FRONT=cards.folder().split('<rect')[0],''.join('<rect'+x for x in cards.folder().split('<rect')[1:]); whole=cards.P('M9 10h14.500a4.500 4.500 0 0 1 3.100 1.300l3.700 3.700H55a5 5 0 0 1 5 5V50a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V15a5 5 0 0 1 5-5z')+cards.L('M4 22h56',1.6,cards.B)
    for k,s in cards.PL.items():
        if s.startswith(BACK+FRONT): cards.PL[k]=whole+s[len(BACK+FRONT):]
    old=cards.page(); sheet_=cards.P('M17 3h22.500L54 17.500V56a5 5 0 0 1-5 5H17a5 5 0 0 1-5-5V8a5 5 0 0 1 5-5z')+cards.L('M38.500 3v10.500a5 5 0 0 0 5 5H54',1.6,cards.B)
    for k,s in cards.MI.items():
        if s.startswith(old): cards.MI[k]=sheet_+s[len(old):]
    ONLY=os.environ.get('SIZES','').split()      # for a quick look: only these sizes
    want=sys.argv[1:]; jobs=[]; TEXT=re.compile(r'<text[^>]*fill="#000"[^>]*>.*?</text>')
    for kind,v in cards.KINDS.items():
        for n,s in v.items():
            if want and n not in want: continue
            t=TEXT.findall(s) if kind=='mimes' else []; jobs.append((kind,n,board(TEXT.sub('',s) if t else s),board(f'<g transform="translate(33 51) scale(.86) translate(-33 -51)">{"".join(t).replace("#000","#fff")}</g>') if t else None,[(0,PLAIN)]))
    s=cards.P('M17 3h22.500L54 17.500V56a5 5 0 0 1-5 5H17a5 5 0 0 1-5-5V8a5 5 0 0 1 5-5z')+cards.L('M38.500 3v10.500a5 5 0 0 0 5 5H54',1.6,cards.B)+cards.L('M21 27h24M21 36h24M21 45h15',1.6,cards.B)
    if not want or 'text-plain' in want: jobs.append(('mimes','text-plain',board(s),None,[(0,PLAIN)]))
    order=open(HERE+'/packs/glass/glass.txt').read().split(); sheet=np.asarray(Image.open(HERE+'/packs/line/shapes.webp').convert('L')); c=sheet.shape[1]//16
    for i,n in enumerate(order):
        if n=='plate' or want and n not in want: continue
        if n in cards.SIGNS: s=board(f'<g transform="translate(-.4 -.4) scale(2.7)">{cards.SIGNS[n]}</g>')
        else: s=np.asarray(Image.fromarray(sheet[i//16*c:i//16*c+c,i%16*c:i%16*c+c]).resize((M,M),Image.BICUBIC)).astype(np.float32)/255; s=nd.gaussian_filter(s,3.2)
        jobs.append(('',n,s,None,[(z,w/z) for z,w in WIDTH.items() if not ONLY or str(z) in ONLY]))
    sized=[(z,w/z) for z,w in WIDTH.items() if not ONLY or str(z) in ONLY]
    for n in [*MORE,*DEVICE]:      # at every size
        if not want or n.split()[0] in want: jobs.append(('',n.split()[0],np.zeros((M,M),np.float32),None,sized))
    for n,s in cards.AP.items():      # the general programs at every size, too
        if not want or n in want: jobs.append(('',n,board(s),None,sized))
    if not want: open(OUT+'/more.txt','w').write(''.join(k+'\n' for k in MORE if k.split()[0] not in DEVICE))
    for f_ in sorted(os.listdir(MARKS)):      # the start sign, as large as the bar, the dock and the settings show it
        n=f_[:-4]
        if f_.endswith('.svg') and '-' not in n and (not want or n in want): jobs.append(('marks',n,mark(MARKS+'/'+f_),None,[(z,w/z) for z,w in SIGN.items()]))
    if not want:
        import packs
        open(OUT+'/small.txt','w').write(''.join(f'{k}\t{d}\n' for k,d in small(packs.names())))
    got={}
    with ProcessPoolExecutor(6) as e:
        for r in e.map(make,jobs,chunksize=4):
            for file,name,d in r: got.setdefault(file,{})[name]=d
    for file,v in got.items():
        p=f'{MARKS}/line.txt' if file=='marks' else f'{OUT}/{file}.txt'; old=dict(l.rstrip('\n').split('\t') for l in open(p)) if want and os.path.exists(p) else {}
        open(p,'w').write(''.join(f'{k}\t{d}\n' for k,d in {**old,**v}.items()))
    print(len(jobs),'drawings')
