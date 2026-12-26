"""Glass icon style: the names of the matte set as thin panes that let the background through, bright at the upper edge.
Folders, panes and signs are drawn in the accent family, so the colour engine turns them to the chosen colour.
What tells a file type, and the devices, are the glossy drawings: on a pane instead of on paper."""
from glossm import *
import gloss as GL,apps
import brand_packs as BP
from brand import F,S,disc,ring,rr,gear,poly
def pane(d,top,bot,q=.72):
    o=p(d,lg(f'{top}@{f(q+.06)} {bot}@{f(q+.12)}'))+p(d,rg('fff@.16 fff@0',.5,1.05,.55))+p(d,lg('fff@.26 .4:fff@0'))
    return o+s(d,'000',.5,.3)+s(d,lg(BP.RIM,0,0,1,1),.9)
# ---------- folders
def sign(n,x=24,y=30.2,k=.68): return GL.glyph(n,x,y+.6,k,A0,.3)+GL.glyph(n,x,y,k,'ffffff',.88) if n else ''
def back(d=GL.BACK): return p(d,lg(f'{A3}@.96 {A1}@.96'))+s(d,lg('fff@.7 .5:fff@0',0,0,1,1),.8)
def folder_body(n=None): return back()+r(6.5,13.5,35,9,1.5,'fff',.85)+pane(GL.FRONT,A8,A4,.66)+sign(n)
def folder(n=None): return p(GL.FRONT,'000',.1,'translate(0 1.2)')+folder_body(n)
def folder_open():
    FR='M9.5 22.5a3 3 0 0 1 2.900-2.300H45.400a2.200 2.200 0 0 1 2.100 2.900L43.300 39.500A3.500 3.500 0 0 1 40 42H6.500A3.500 3.500 0 0 1 3 38.500z'
    return p(FR,'000',.1,'translate(0 1.2)')+back()+r(6.5,13.5,34,14,1.5,'fff',.85)+pane(FR,A8,A4,.66)
def trash(full=0):
    BODY='M8 13.5C8 16.500 15 18 24 18s16-1.500 16-4.500L37.200 39.500C37 42 31 44 24 44s-13-2-13.200-4.500z'
    o=p(BODY,'000',.1,'translate(0 1.2)')+e(24,13.5,16,4.5,lg(f'{A3}@.96 {A1}@.96'))
    if full: o+=p('M13 15l1.500-7.500 5-3 3.500 3 .5 8z','fff',.92)+p('M21 16l1-9.500 6.500-3 5 4.500-1.500 8z',lg('fff f1ece4'),.92)+p('M17.500 16l2-5 4.500 1.500 1 4z','fff')
    o+=pane(BODY,A8,A3,.6)+''.join(p(f'M{f(x-1.3)} 22.500a1.300 1.300 0 0 1 2.600 0L{f(x+1.300+dx)} 37a1.300 1.300 0 0 1-2.600 0z','fff',.7) for x,dx in ((15.5,.9),(24,0),(32.5,-.9)))
    return o+s('M8 13.500C8 11 15 9 24 9s16 2 16 4.500','fff',.8,.7)
PL={'folder':folder(),'folder-open':folder_open(),'user-trash':trash(),'user-trash-full':trash(1),'stock_folder':folder()}
for k,v in GL.sys_.FM.items(): PL[k]=folder(v)
for k,v in GL.FM2.items():
    for n in k.split(): PL[n]=folder(v)
for k,v in {'red':'c9584f','orange':'d9824a','yellow':'dcae4c','green':'6fa564','cyan':'5aa39b','blue':'6f9cc0','violet':'8673b8','magenta':'b0658f','grey':'8b8177','black':'4a4541','white':'dcd3c6'}.items(): PL['folder-'+k]=GL.hued(folder(),v)
# ---------- file types
def page(dark=0):
    c='4d4946@.94 2c2a28@.9' if dark else f'{PAPER}@.95 {PAPER}@.84'
    o=p(GL.PAGE,'000',.1,'translate(0 1.1)')+p(GL.PAGE,lg(c))+p(GL.PAGE,lg('fff@.5 .45:fff@0'),.3 if dark else 1)
    o+=p('M30 3l9 9h-6a3 3 0 0 1-3-3z','8b8782' if dark else FOLD,.9)+s('M30.400 3.600V9a2.600 2.600 0 0 0 2.600 2.600h5.400','fff',.6,.6)
    return o+s(GL.PAGE,'000',.5,.3)+s(GL.PAGE,lg(BP.RIM,0,0,1,1),.9)
def turned(v): return v.replace(GL.page(),page()).replace(GL.page(1),page(1))       # the glossy drawing of a type on the pane
# ---------- programs that come with the desktop: marks as in brand.py, in the accent family
W='ffffff'; INK='504c49 2b2927'; BONE='fdfaf5 e7e0d5'; ACC=A7+' '+A3; SILVER='fbfaf8 d9d4cc'; DK='55504b'
def prog(plate,*mark,face=()): return BP.glass({'plate':plate,'mark':list(mark),'face':list(face),'small':None,'k':1,'bleed':0})
def plain(mat,gl,k=1.1,dark=0): return prog(mat)+GL.glyph(gl,24,24.8,k,'000000',.16)+GL.glyph(gl,24,24,k,'3a3633' if dark else 'ffffff')
Z={'utilities-terminal':prog(INK,S('M26 32L44 49L26 66',A8,9.5),F(rr(50,59,24,8.5,3),'f4efe6')),
 'preferences-system':prog(ACC,F(gear(50,50,35,26,8,.5,11.5),SILVER)),
 'org.kde.dolphin':prog(BONE,F('M20 35a5 5 0 0 1 5-5h13l6 7h31a5 5 0 0 1 5 5v8H20z',A2),F(rr(20,42,60,31,6),A7+' '+A4)),
 'plasmadiscover':prog(ACC,S('M39 40v-8a11 11 0 0 1 22 0v8',W,5,h=0),F('M26 38h48l-3 36a6 6 0 0 1-6 5H35a6 6 0 0 1-6-5z',W),S('M50 47v17M42.500 57.500l7.500 7.500 7.500-7.500',A2,5.5,h=0)),
 'kate':prog(BONE,S('M24 30H76M24 43H76M24 56H56M24 69H48','c9c0b2',4.5,h=0),F(poly([(72,21,3),(82,31,3),(51,64,1),(37,69,2),(41,55,1)]),A6+' '+A3)),
 'gwenview':prog('8cc4ee d4ecf8',F(disc(67,33,9),'fff3c4'),face=[F('M-5 70C15 50 30 50 48 64S80 72 105 52V105H-5z',A6),F('M-5 84C20 70 40 74 60 82S90 84 105 74V105H-5z',A2)]),
 'accessories-calculator':prog(INK,F(rr(21,20,58,18,5),A8+' '+A5),*[F(rr(21+i*15.5,45+j*12.5,11.5,8.5,2.5),A6 if i==3 else 'f4efe6') for j in range(3) for i in range(4)]),
 'org.kde.merkuro.calendar':prog(BONE,*[F(disc(30+i*13.5,50+j*13,3.6),A3 if (i,j)==(2,1) else DK,h=0) for j in range(3) for i in range(4)],face=[F(rr(-5,-5,110,36),A5+' '+A3)]),
 'spectacle':prog(ACC,S('M26 40V32a6 6 0 0 1 6-6h8M60 26h8a6 6 0 0 1 6 6v8M74 60v8a6 6 0 0 1-6 6h-8M40 74h-8a6 6 0 0 1-6-6v-8',W,5.5),F(disc(50,50,13.5),W),F(disc(50,50,9),'o7db6e6 24507e',h=0)),
 'utilities-system-monitor':prog(INK,S('M14 54H30L37 36L46 68L55 26L63 60L69 50H86',A8,5)),
 'ark':prog(ACC,*[F(rr(44 if i%2 else 50,10+i*7,6.5,4.6,1.2),W,h=0) for i in range(7)],F(rr(40,58,20,24,5)+disc(50,71,3.5,turn=0),SILVER),face=[F(rr(41,-5,18,110),A1,.5)]),
 'elisa':prog('ff9db0 e2506f',F('M40 30a3 3 0 0 1 2.300-2.900l26-7A3 3 0 0 1 72 23v37a9.500 8 0 1 1-6-7.400V33l-20 5.400V67a9.500 8 0 1 1-6-7.400z',W)),
 'org.kde.haruna':prog('b9a3f7 7558d0',F(poly([(39,27),(75,50),(39,73)],5),W)),
 'kamoso':prog(INK,F(disc(50,50,28),'fbfaf8 b9b3aa'),F(disc(50,50,23),'3b3836 141312',h=0),F(disc(50,50,15),'o8cc4f0 2a5c94 0b1626',h=0),F(disc(43,43,4,3),W,.7,h=0)),
 'ktimer':prog(BONE,F(ring(50,50,31,5),A4+' '+A1),S('M50 50V31M50 50L63 58',DK,5,h=0),F(disc(50,50,4),A3,h=0))}
for k,(mat,gl,*dark) in {'help-browser':(GL.BLUE,'q'),'internet-mail':(GL.BLUE,'letters'),'knotes':(GL.AMBER,'note'),'evince':(GL.RED,'book'),'konversation':(GL.TEAL,'say'),'ktorrent':(ACC,'down'),'akregator':(GL.ORANGE,'rss'),'kleopatra':(GL.AMBER,'key'),
 'org.kde.kinfocenter':(INK,'chip'),'kcharselect':(BONE,'A',1),'org.kde.kmines':(ACC,'game'),'baloo':(ACC,'mag'),'org.kde.kweather':(GL.BLUE,'cloud'),'partitionmanager':(ACC,'drive'),'kolourpaint':(GL.ORANGE,'pen'),'org.kde.skanpage':(GL.TEAL,'print'),'map-globe':(GL.BLUE,'globe')}.items():
    Z[k]=plain(mat if isinstance(mat,str) else mat[0]+' '+mat[1],gl,1.1,*dark)
# ---------- names, as the glossy set spreads them
SETS={d:{} for d in GL.OLD}
def put(n,body,d):
    names=[n]+[x for x in apps.ALIAS.get(n,[]) if not x.endswith('-x')]
    for k,q in GL.OLD.items():
        if n in q: names+=[x for x,v in q.items() if v==q[n]]; d=k
    for x in names: SETS[d].setdefault(x,body)
for k,v in GL.OLD['mimes'].items():
    if k in GL.MI: put(k,turned(GL.MI[k]),'mimes')
for k,v in GL.OLD['mimes'].items():
    if k not in SETS['mimes']:
        b=GL.m_from(v)
        if b: put(k,turned(b),'mimes')
for d,q in (('places',PL),('devices',GL.DV),('apps',Z)):
    for k,v in q.items(): put(k,v,d)
for k,more in GL.ALSO.items():
    for n in more: put(n,Z[k],'apps')
SETS={d:{k:BP.fin(v) if not v.startswith('<defs>') else v for k,v in q.items()} for d,q in SETS.items() if q}
