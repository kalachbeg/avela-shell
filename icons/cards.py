"""Folders, files, devices and general programs for the packs paper and line, as plain shapes: white is card, black is cut away.
usage: cards.py <folder of packs> [name...]      writes <folder>/paper/<kind>/<name>.webp, and hardware, dialogs and weather for paper and glass, whose shapes are in lines.py; needs numpy, scipy, Pillow and rsvg-convert
packs.py only takes the finished pictures, so nobody who installs Avela needs these."""
import io,math,os,subprocess,sys
W,B='#fff','#000'
f=lambda v:f'{v:.2f}'.rstrip('0').rstrip('.')
def P(d,c=W): return f'<path d="{d}" fill="{c}" fill-rule="evenodd"/>'
def C(x,y,r,c=W): return f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(r)}" fill="{c}"/>'
def O(x,y,r,w,c=W): return f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(r)}" fill="none" stroke="{c}" stroke-width="{f(w)}"/>'
def R(x,y,w,h,r=0,c=W): return f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" rx="{f(r)}" fill="{c}"/>'
def L(d,w=2.4,c=W,cap='round'): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{f(w)}" stroke-linecap="{cap}" stroke-linejoin="round"/>'
def T(s,t): return f'<g transform="{t}">{s}</g>'
def cog(x,y,r,c,teeth=8,hole=.36,back=B,axle=0):
    """a gear out of true circles; the corners of its teeth are rounded"""
    o=''.join(f'<rect x="{f(-r*.2)}" y="{f(-r)}" width="{f(r*.4)}" height="{f(r*.6)}" rx="{f(r*.08)}" fill="{c}" transform="translate({f(x)} {f(y)}) rotate({f(i*360/teeth)})"/>' for i in range(teeth))
    return o+C(x,y,r*.74,c)+C(x,y,r*hole,back)+(C(x,y,r*axle,c) if axle else '')
def globe(c,o): return C(12,12,10.5,c)+L('M2 12h20M12 2v20M12 2c-6.5 6-6.5 14 0 20M12 2c6.500 6 6.500 14 0 20',1.5,o)
def users(c,o): return C(16.5,8,3.6,c)+P('M9 20.500a7.500 7.500 0 0 1 15 0z',c)+C(8,8.5,5.6,o)+P('M-1 22.500a9 9 0 0 1 18 0z',o)+C(8,8.5,4.2,c)+P('M0 21a8 8 0 0 1 16 0z',c)
def star(x,y,r,c,k=.45): return '<path d="M'+'L'.join(f'{f(x+(r if i%2==0 else r*k)*math.sin(i*math.pi/5))} {f(y-(r if i%2==0 else r*k)*math.cos(i*math.pi/5))}' for i in range(10))+f'z" fill="{c}" stroke="{c}" stroke-width="1.4" stroke-linejoin="round"/>'
def boxes(c,o):
    b=lambda x,y:P(f'M{x} {y-5}l5 2.500-5 2.500-5-2.500z',c)+P(f'M{x-5} {y-1.3}l4.300 2.100v5.300l-4.300-2.100z',c)+P(f'M{x+5} {y-1.3}l-4.300 2.100v5.300l4.300-2.100z',c)
    return b(12,6)+b(6.2,16)+b(17.8,16)
def cube(c,o): return P('M12 1l9.500 4.800L12 10.600 2.500 5.800z',c)+P('M2 7.700l9.100 4.600v10.700L2 18.300z',c)+P('M22 7.700l-9.100 4.600v10.700l9.100-4.700z',c)
def wave(c,o): return ''.join(R(1.2+i*3.2,12-h/2,2,h,1,c) for i,h in enumerate((5,11,17,8,20,13,6)))
def cal(c,o): return R(2,4,20,18,3,c)+R(6,1.5,2.8,5,1.3,c)+R(15.2,1.5,2.8,5,1.3,c)+R(2,8.6,20,1.6,0,o)+''.join(R(5.4+i*5,12.4+j*4.4,3.2,2.8,.7,o) for i in range(3) for j in range(2))
def pic(c,o): return R(1.5,3.5,21,17,3,c)+C(16.8,8.4,1.9,o)+P('M4.500 17.500l5.200-7 4 4.800 2-2 3.800 4.200z',o)
def clock(c,o): return C(12,12,10.5,c)+L('M12 6v6.300l4.200 2.600',2.3,o)
def lock(c,o,up=0): return L('M7 11V7.500a5 5 0 0 1 10 0'+('' if up else 'V11'),2.6,c)+R(3.5,10.5,17,12,2.8,c)+C(12,15.6,1.8,o)+R(11.1,16,1.8,3.4,.9,o)
def drive(c,o): return P('M6 4h12a2 2 0 0 1 1.900 1.400L22.500 13h-21l2.600-7.600A2 2 0 0 1 6 4z',c)+R(1.5,14.4,21,6.6,2,c)+C(18.5,17.7,1.3,o)+R(4.5,17,7,1.4,.7,o)
def trash(c,o): return R(8.5,1,7,3,1.2,c)+R(2.5,3.2,19,3,1.4,c)+P('M4.300 7.600h15.400l-1.200 13.200a2.400 2.400 0 0 1-2.400 2.200H7.900a2.400 2.400 0 0 1-2.400-2.200z',c)+''.join(R(x,10.5,1.7,9,.8,o) for x in(7.7,11.15,14.6))
def window(c,o): return R(1.5,3,21,18,3,c)+R(1.5,8,21,1.6,0,o)+C(5,5.6,1,o)+C(8.2,5.6,1,o)
def term(c,o): return R(1.5,3,21,18,3,c)+L('M6 8l4 4-4 4M12.500 16.500h5',2.1,o)
def camera(c,o): return P('M8.500 3.500h7l1.700 2.700H20a2.500 2.500 0 0 1 2.500 2.500v9.800A2.500 2.500 0 0 1 20 21H4a2.500 2.500 0 0 1-2.500-2.500V8.700A2.500 2.500 0 0 1 4 6.200h2.800z',c)+C(12,13.2,5,o)+C(12,13.2,2.9,c)
def pad(c,o): return P('M7 5.500h10c3.800 0 6.300 5.500 6.300 10.300 0 4.200-3.800 4.400-6-.3H6.700c-2.200 4.700-6 4.500-6 .3C.7 11 3.200 5.500 7 5.500z',c)+L('M7.300 8v5M4.800 10.500h5',1.8,o)+C(15,12.2,1.3,o)+C(17.8,9,1.3,o)
def gauge(c,o): return P('M1.500 17a10.500 10.500 0 0 1 21 0v1a2 2 0 0 1-2 2h-17a2 2 0 0 1-2-2z',c)+L('M12 16l4.500-6',2.2,o)+C(12,16,2.2,o)
def shapes(c,o): return P('M16 2l6.500 11h-13z',c)+C(7.500,9,7.2,o)+C(7.500,9,5.8,c)+R(8,11.4,13.4,11.6,2,o)+R(9.4,12.8,10.6,9.2,1.6,c)
def disc(c,o): return C(12,12,10.8,c)+C(12,12,3.8,o)+C(12,12,1.7,c)+L('M5.200 10a7.200 7.200 0 0 1 4-4.600M18.800 14a7.200 7.200 0 0 1-4 4.600',1.3,o)
def package(c,o): return P('M12 1l10 4.700v12.600L12 23 2 18.300V5.700z',c)+L('M2.500 6.200L12 10.700l9.500-4.500M12 10.700V23M7 3.500l9.800 4.700v4',1.5,o)
def hdd(c,o): return R(3,1.5,18,21,3,c)+C(12,9.700,6,o)+C(12,9.7,4.500,c)+C(12,9.7,1.4,o)+L('M16.500 18.500l-3.300-5.300',1.7,o)+R(5.8,18,5,1.6,.8,o)
def puzzle(c,o): return P('M9.300 5.300a2.900 2.900 0 1 1 5.400 0H18a2 2 0 0 1 2 2v3.200a2.900 2.900 0 1 1 0 5.600v4.400a2 2 0 0 1-2 2h-4.100a2.900 2.900 0 1 0-5.400 0H4a2 2 0 0 1-2-2v-4.300a2.900 2.900 0 1 0 0-5.400V7.300a2 2 0 0 1 2-2z',c)
def badge(c,o): return P('M7 13l-2 10 7-3.500 7 3.500-2-10z',c)+C(12,9,9.2,o)+''.join(C(12+6.6*math.sin(i*math.pi/6),9-6.6*math.cos(i*math.pi/6),1.9,c) for i in range(12))+C(12,9,6.6,c)+L('M14.200 7.200a3 3 0 1 0 0 3.600',1.7,o)
def node(c,o): return L('M12 12L4 5M12 12l8-6M12 12l8.500 7M12 12L5 19.500',1.8,c)+C(12,12,4,c)+''.join(C(x,y,2.7,c) for x,y in((3.8,4.8),(20,5.6),(20.2,19),(5,19.6)))
def books(c,o): return R(2,3,5,19,1.2,c)+R(8.2,1.5,5,20.5,1.2,c)+T(R(0,0,5,19.5,1.2,c),'translate(13.900 3.800) rotate(-13)')+R(3.3,6.500,2.4,1.5,.5,o)+R(9.5,5.200,2.4,1.5,.5,o)+R(9.5,17,2.4,1.5,.5,o)
def zipper(c,o): return ''.join(R(9+3.1*(i%2),i*2.5,2.9,2.1,.3,c) for i in range(6))+R(8.3,15,7.4,8.500,2.4,c)+R(10.8,18.200,2.4,3,1.1,o)
def tree(c,o): return R(8.2,1.5,7.6,6.4,1.6,c)+R(1,16,7.6,6.4,1.6,c)+R(15.4,16,7.6,6.4,1.6,c)+L('M12 8v4M4.800 16v-4h14.400v4',1.8,c)
GL={
'desk':lambda c,o:R(1.5,3,21,14.5,2.4,c)+R(4,5.4,16,9.600,.8,o)+R(10.5,17,3,3.4,0,c)+R(6.500,19.800,11,2.4,1.2,c),
'android':lambda c,o:P('M4 9.200h16v8.300A1.500 1.500 0 0 1 18.500 19h-13A1.500 1.500 0 0 1 4 17.500z',c)+P('M4 8a8 6.800 0 0 1 16 0z',c)+C(8.8,5.200,.95,o)+C(15.2,5.200,.95,o)+L('M7.200 2.600L6 .9M16.800 2.600L18 .9',1.2,c)+R(.6,9.4,2.5,7,1.25,c)+R(20.900,9.4,2.5,7,1.25,c)+R(7.3,17,3,6.500,1.5,c)+R(13.7,17,3,6.500,1.5,c),
'grid':lambda c,o:''.join(R(1.8+i*7.3,1.8+j*7.3,5.8,5.8,1.5,c) for i in range(3) for j in range(3)),
'zip':zipper,'music':lambda c,o:C(6.4,18.4,3.8,c)+C(17.4,16,3.8,c)+L('M9 18V5.500l11-2.600V16',2.2,c)+P('M9 4.700l11-2.600v4.800L9 9.500z',c),
'book':lambda c,o:P('M1.500 4C5 2.600 8.600 3 11.200 4.700v16C8.600 19 5 18.600 1.500 20z',c)+P('M22.500 4c-3.500-1.400-7.100-1-9.700.7v16c2.600-1.700 6.200-2.100 9.700-.7z',c),
'star':lambda c,o:star(12,12.8,11,c),'books':books,
'calc':lambda c,o:R(4,1.5,16,21,3,c)+R(6.8,4.5,10.4,4.4,1,o)+''.join(R(6.8+i*3.9,11.400+j*3.5,2.6,2.3,.6,o) for i in range(3) for j in range(3)),
'cal':cal,'camera':camera,'chart':lambda c,o:R(2,13,5.4,9,1.4,c)+R(9.3,8,5.4,14,1.4,c)+R(16.6,2.5,5.4,19.5,1.4,c),
'cloud':lambda c,o:C(7,14.500,5,c)+C(13,10.8,6.3,c)+C(18.6,15.2,4.3,c)+R(7,13,11.600,6.5,3,c),
'code':lambda c,o:L('M7.500 6l-6 6 6 6M16.500 6l6 6-6 6M13.700 4l-3.400 16',2.4,c),
'speech':lambda c,o:P('M12 2.500c6 0 10.500 3.700 10.500 8.500S18 19.500 12 19.500c-1.100 0-2.200-.1-3.200-.4L3 22l1.400-4.900C2.600 15.500 1.500 13.400 1.500 11 1.500 6.200 6 2.500 12 2.500z',c),
'warn':lambda c,o:P('M10 2.700a2.300 2.300 0 0 1 4 0l8.700 15.600a2.300 2.300 0 0 1-2 3.400H3.300a2.300 2.300 0 0 1-2-3.400z',c)+R(10.8,8,2.4,7,1.2,o)+C(12,18,1.5,o),
'db':lambda c,o:P('M2.500 5.200C2.500 3 6.800 1.500 12 1.500S21.500 3 21.500 5.200v13.600c0 2.200-4.300 3.700-9.500 3.700s-9.500-1.500-9.500-3.700z',c)+L('M2.500 6.800c1.500 1.900 5.200 2.900 9.500 2.900s8-1 9.500-2.900M2.500 13c1.500 1.900 5.200 2.900 9.500 2.900s8-1 9.500-2.900',1.5,o,'butt'),
'cube':cube,'boxes':boxes,'doc':lambda c,o:P('M6 1.500h8.500V8H21v12a2.500 2.500 0 0 1-2.500 2.500H6A2.500 2.500 0 0 1 3.500 20V4A2.500 2.500 0 0 1 6 1.500z',c)+P('M16 1.800L20.700 6.500H16z',c)+L('M7.500 12.500h9M7.500 17h9',1.7,o),
'down':lambda c,o:L('M12 2.500v12M6.500 9.500L12 15l5.500-5.500M4 21h16',2.8,c),'puzzle':puzzle,
'font':lambda c,o:P('M9.700 2h4.600L22 22h-4.500l-1.700-4.800H8.200L6.500 22H2zM9.500 13.500h5L12 6.300z',c),'pad':pad,
'git':lambda c,o:L('M6.500 6v12M6.500 15.500c8 0 11-2 11-7',2.2,c)+C(6.5,4.5,3.2,c)+C(6.5,19.5,3.2,c)+C(17.5,7,3.2,c),
'globe':globe,'users':users,'pic':pic,'cup':lambda c,o:P('M3 9h14v7a5 5 0 0 1-5 5H8a5 5 0 0 1-5-5z',c)+L('M17.500 11h1.200a2.700 2.700 0 0 1 0 5.400h-1.500',1.9,c)+L('M7 6.500c-1.500-1.700 1.300-2.500 0-4.500M12.500 6.500c-1.500-1.700 1.300-2.500 0-4.500',1.6,c),
'lock':lock,'unlock':lambda c,o:lock(c,o,1),'lines':lambda c,o:R(2,3,20,3,1.5,c)+R(2,8.3,20,3,1.5,c)+R(2,13.6,20,3,1.5,c)+R(2,18.900,12,3,1.5,c),
'heart':lambda c,o:P('M12 21.500C5 16.500 1.500 12.700 1.500 8.300A5.700 5.700 0 0 1 12 5.200 5.700 5.700 0 0 1 22.500 8.300c0 4.400-3.500 8.200-10.500 13.200z',c),
'mail':lambda c,o:R(1.5,4,21,16,3,c)+L('M3.500 7l8.500 6.500L20.500 7',1.9,o),
'clap':lambda c,o:R(1.5,9.500,21,12.500,2.4,c)+T(R(0,0,21,4.800,1.4,c)+''.join(P(f'M{x} 0h2.600l-2.600 4.800h-2.600z',o) for x in(5.500,11,16.500)),'translate(1.300 4.800) rotate(-9)')+P('M10 12.300l5.500 3.400L10 19.100z',o),
'note':lambda c,o:P('M4.500 2h15A2.500 2.500 0 0 1 22 4.500V14h-5.500a2.500 2.500 0 0 0-2.500 2.500V22H4.500A2.500 2.500 0 0 1 2 19.500v-15A2.500 2.500 0 0 1 4.500 2z',c)+P('M15.600 21.400v-4.600a1.200 1.200 0 0 1 1.200-1.200h4.600z',c),
'palette':lambda c,o:P('M12 2C6 2 1.300 6.300 1.300 12S6 22 11.500 22c2 0 2.900-1.300 2.500-2.900-.5-2 .6-3.300 2.600-3.300h2.200c2.300 0 3.900-1.700 3.900-4.300C22.700 6 18 2 12 2z',c)+C(6.4,12.6,1.7,o)+C(8.7,7.500,1.7,o)+C(14,6.4,1.7,o)+C(18.300,9.7,1.7,o),
'podcast':lambda c,o:O(12,10.500,9,2.1,c)+O(12,10.500,5,2.1,c)+P('M5 24l4-7h6l4 7z',o)+R(8,14.500,8,9,3.500,o)+C(12,10.500,2.4,c)+P('M9.700 15.500a2.300 2.300 0 0 1 4.600 0l-.8 6a1.500 1.500 0 0 1-3 0z',c),
'print':lambda c,o:R(6,1.5,12,6,1.2,c)+R(1.5,6.500,21,11.500,2.6,c)+R(5,12.400,14,1.4,.5,o)+R(6.4,13.4,11.200,9.1,1.2,c)+R(5,13,1.4,5,0,o)+R(17.600,13,1.4,5,0,o)+C(18.700,9.700,1.1,o)+R(8.7,16,6.600,1.3,.6,o)+R(8.7,19,6.600,1.3,.6,o),
'share':lambda c,o:L('M6 12l12-6.500M6 12l12 6.500',2.1,c)+C(5.500,12,3.6,c)+C(18.300,5,3.6,c)+C(18.300,19,3.6,c),'clock':clock,'tree':tree,'drive':drive,
'term':lambda c,o:L('M3.500 5.500L10 12l-6.500 6.500M12.500 19h8',3,c),'mag':lambda c,o:O(10,10,7,2.9,c)+L('M15.300 15.300l6 6',3.6,c),
'sign':lambda c,o:P('M12.500 14.500L20 4.200a2 2 0 0 1 2.800-.4 2 2 0 0 1 .4 2.800l-7.500 10.300-4 1.800z',c)+L('M1.500 20c2-5 5-7.500 5.500-5.500S3.500 20.500 5 21s2.500-2.500 4-2.500 1 2.500 3 2.500h9',1.7,c),
'steam':lambda c,o:C(12,12,11,c)+L('M1.500 13.500l6.500 2.700L15 9.500',3.2,o)+C(15.500,9,4.4,o)+C(15.500,9,2.6,c)+C(15.500,9,1.4,o)+C(8.200,16.300,2.9,o)+C(8.200,16.300,1.5,c),
'gear':lambda c,o:cog(12,12,11,c,back=o),'table':lambda c,o:R(1.5,3,21,18,2.6,c)+L('M1.500 9h21M1.500 15h21M8.500 3v18M15.500 3v18',1.5,o,'butt'),
'draft':lambda c,o:P('M6 1.500h8.500V8H21v12a2.500 2.500 0 0 1-2.500 2.500H6A2.500 2.500 0 0 1 3.500 20V4A2.500 2.500 0 0 1 6 1.500z',c)+P('M16 1.800L20.700 6.500H16z',c)+R(6.500,11,5,5,.8,o)+L('M14 12h3.500M14 15h3.500M7.200 19h10.300',1.5,o),
'glass':lambda c,o:R(3.500,1.500,17,3,1.4,c)+R(3.500,19.500,17,3,1.4,c)+P('M5.500 5.700h13c0 3.500-1.500 4.700-4.500 6.300 3 1.600 4.500 2.800 4.500 6.300h-13c0-3.500 1.500-4.700 4.500-6.300-3-1.600-4.500-2.800-4.500-6.300z',c)+P('M8.500 17c.8-1.500 2-2.200 3.500-2.800 1.500.6 2.700 1.300 3.500 2.800z',o),
'trash':trash,'user':lambda c,o:C(12,7,5.2,c)+P('M2 22.500a10 9 0 0 1 20 0z',c),'film':lambda c,o:R(1,5,14.500,14,3,c)+P('M17 10.500l4.600-3.200a1 1 0 0 1 1.500.8v7.800a1 1 0 0 1-1.500.8L17 13.500z',c),'window':window,
'home':lambda c,o:P('M10.700 1.800a2 2 0 0 1 2.600 0L23 10.200l-1.400 1.900-1.600-1.300V20a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-9.200l-1.600 1.300L1 10.200z',c)+R(9.6,14,4.8,8.100,.8,o),
'route':lambda c,o:P('M6.500 7a5.200 5.200 0 0 1 5.200 5.200c0 3.300-3.200 5.900-5.200 9.300-2-3.400-5.200-6-5.200-9.300A5.200 5.200 0 0 1 6.500 7z',c)+C(6.500,12.200,1.9,o)+P('M18.500 1.500a3.900 3.900 0 0 1 3.900 3.900c0 2.400-2.300 4.200-3.900 6.600-1.600-2.400-3.900-4.200-3.900-6.600a3.900 3.900 0 0 1 3.900-3.900z',c)+C(18.500,5.400,1.3,o)+''.join(C(x,y,1,c) for x,y in((10,21.500),(13.300,21.500),(16.500,21),(18.500,18.700),(18.500,15.500))),
'rss':lambda c,o:C(5,19,3,c)+L('M3 10.500A10.500 10.500 0 0 1 13.500 21M3 3.500A17.500 17.500 0 0 1 20.500 21',3,c),
'ticket':lambda c,o:T(P('M3 5h18a1.500 1.500 0 0 1 1.500 1.500v3a2.500 2.500 0 0 0 0 5v3A1.500 1.500 0 0 1 21 19H3a1.500 1.500 0 0 1-1.500-1.500v-3a2.500 2.500 0 0 0 0-5v-3A1.500 1.500 0 0 1 3 5z',c)+''.join(R(8,y,1.6,2.6,.4,o) for y in(6.500,10.700,14.900)),'rotate(-35 12 12)'),
'rings':lambda c,o:''.join(C(x,y,6.6,c) for x,y in((12,7.600),(7.400,15.600),(16.600,15.600)))+''.join(O(x,y,6.6,1.4,o) for x,y in((12,7.600),(7.400,15.600),(16.600,15.600))),
'disc':disc,'site':lambda c,o:R(1.5,2.5,21,19,3,c)+R(1.5,7.200,21,1.5,0,o)+C(5,4.900,1,o)+R(4.500,11,5,7.500,1,o)+R(12,11,7.500,1.7,.8,o)+R(12,14.200,7.500,1.7,.8,o),
'node':node,'package':package,'wave':wave,'key':lambda c,o:T(C(6.500,12,5.700,c)+R(10,10.600,13,2.800,1,c)+R(16,12,2.600,5,.8,c)+R(20.400,12,2.600,4,.8,c)+C(5.600,12,1.900,o),'rotate(-45 12 12)'),
'pen':lambda c,o:T(P('M9 8.500h6l2 7L12 24l-5-8.500z',c)+R(8.700,1,6.600,6,1.300,c)+L('M12 23v-7',1.3,o)+C(12,14.700,1.6,o),'rotate(40 12 12)'),
'sigma':lambda c,o:L('M1.500 13.500l2-1 3 7L10 3h12.500',2,c)+L('M21 8h-8l4 5.500-4 5.500h8.300',2,c),
'what':lambda c,o:L('M7.300 7.600a4.800 4.800 0 1 1 7 4.300c-1.600.9-2.300 1.700-2.300 3.300',3.1,c)+C(12,20.300,2.1,c),'shapes':shapes,
'card':lambda c,o:R(1.5,4,21,16,2.8,c)+R(1.5,7.500,21,3,0,o)+R(4.500,14.300,5,1.800,.9,o)+R(11.500,14.300,3.500,1.800,.9,o),'badge':badge,
'speak':lambda c,o:P('M5 2h14a3.500 3.500 0 0 1 3.500 3.500v9A3.500 3.500 0 0 1 19 18h-7.500L6.500 22.500V18H5a3.500 3.500 0 0 1-3.500-3.500v-9A3.500 3.500 0 0 1 5 2z',c)+P('M10.800 5h2.400l4 10h-2.400l-.8-2.200h-4L9.200 15H6.800zM10.700 10.900h2.600L12 7.400z',o),
'console':term,'play':lambda c,o:R(1,4,22,16,4,c)+P('M9.700 8l6.500 4-6.500 4z',o),
'shelf':lambda c,o:R(2,1.5,20,21,2,c)+R(4.300,3.800,15.400,7,.5,o)+R(4.300,13,15.400,7,.5,o)+''.join(R(x,y,w,h,.4,c) for x,y,w,h in((5.500,5,2.200,5.800),(8.400,6,2.200,4.800),(11.300,5,2.200,5.800),(15.500,6.300,2.200,4.500),(6.500,14.500,2.200,5.500),(10.500,15,2.200,5),(13.400,14.300,2.200,5.700),(16.300,15,2.200,5))),
'hdd':hdd,'board':lambda c,o:R(1,2,22,2.600,1.3,c)+R(2.500,5,19,12,1.200,c)+C(8.300,11,3.2,o)+P('M8.300 11V7.800A3.200 3.200 0 0 1 11.500 11z',c)+R(13.500,8,5.500,1.500,.7,o)+R(13.500,11,5.500,1.500,.7,o)+R(13.500,14,3.500,1.400,.7,o)+L('M12 17v5.500M9 17.500L6 22.500M15 17.500l3 5',1.8,c),
}
at=lambda n,x,y,k,c=B,o=W: T(GL[n](c,o),f'translate({f(x-12*k)} {f(y-12*k)}) scale({f(k)})')
BACK='M9 10h14.500a4.500 4.500 0 0 1 3.100 1.300l3.200 3.200h25.200a5 5 0 0 1 5 5V30H4V15a5 5 0 0 1 5-5z'
def folder(g=None): return P(BACK)+R(2.4,20.4,59.2,40,6.4,B)+R(4,22,56,33,5)+(at(g,32,38.700,.98) if g else '')
PL={'folder':folder(),'folder-open':P('M9 10h13.500a4.500 4.500 0 0 1 3.100 1.300l3.200 3.200H48a5 5 0 0 1 5 5V50H4V15a5 5 0 0 1 5-5z')+P('M16.500 21H64v36H2V52l9-27.500A5 5 0 0 1 16.500 21z',B)+P('M17.500 23.500h42a3 3 0 0 1 2.900 3.900l-7.300 23.900a5 5 0 0 1-4.800 3.700H7.500a3 3 0 0 1-2.900-3.900l8.200-24.200a5 5 0 0 1 4.700-3.400z')}
for k,g in {'desktop':'desk','folder-deb':'cube','folder-android':'android','folder-apps':'grid','folder-tar':'zip','folder-audio':'music','folder-book':'book','folder-bookmark':'star','folder-books':'books','folder-calculate':'calc','folder-calendar':'cal','folder-camera':'camera','folder-chart':'chart','folder-cloud':'cloud','folder-code':'code','folder-comic':'speech','folder-crash':'warn','folder-database':'db','folder-unlocked':'unlock','folder-paint':'palette','folder-docker':'boxes','folder-document':'doc','folder-download':'down','folder-locked':'lock','folder-extension':'puzzle','folder-font':'font','folder-game':'pad','folder-git':'git','folder-love':'heart','user-home':'home','folder-html':'globe','folder-image-people':'users','folder-image':'pic','folder-java':'cup','folder-log':'lines','folder-mail':'mail','folder-movies':'clap','folder-music':'music','folder-remote':'tree','folder-notes':'note','folder-podcast':'podcast','folder-print':'print','folder-sign':'sign','folder-public':'share','folder-recent':'clock','folder-root':'drive','folder-search':'mag','folder-script':'term','folder-starred':'star','folder-steam':'steam','folder-system':'gear','folder-table':'table','folder-temp':'glass','folder-template':'draft','folder-trash':'trash','folder-user':'user','folder-users':'users','folder-video':'film','folder-windows':'window'}.items(): PL[k]=folder(g)
big=lambda s,k=2.5: T(s,f'translate({f(32-12*k)} {f(32-12*k)}) scale({f(k)})')
BIN=lambda: P('M11 21h42l-3.600 34.500a5 5 0 0 1-5 4.500H19.600a5 5 0 0 1-5-4.500z')+R(7,14.500,50,7.500,3.700)+R(9,21.400,46,1.800,0,B)+''.join(L(f'M{x} 29l{d} 23',3,B) for x,d in((21.500,1.8),(32,0),(42.500,-1.8)))
PL['user-trash']=BIN(); PL['user-trash-full']=T(P('M14 18l3.500-11L27 4l4.500 7L37 3l10 4.500L50.500 18z')+L('M27 4l4.500 7-3 7M37 3l-5.500 8',1.8,B),'translate(0 -1)')+R(5.500,13,53,10,4.500,B)+BIN(); PL['network-workgroup']=big(globe(W,B),2.6)
PAGE='M17 3h21v11.500a5 5 0 0 0 5 5h11V56a5 5 0 0 1-5 5H17a5 5 0 0 1-5-5V8a5 5 0 0 1 5-5z'
def page(g=None,t=None,k=1.22):
    s=P(PAGE)+P('M41.300 3.800L53.200 16.300H43.800a2.500 2.500 0 0 1-2.500-2.500z')
    if not t: return s+(at(g,33,39.500,k) if g else '')
    n=len(t); size=15 if n<4 else 13 if n==4 else 11.500; w=min(35,n*size*.68)
    return s+at(g,33,31.500,.92)+f'<text x="33" y="54.500" font-family="Noto Sans" font-weight="900" font-size="{size}" text-anchor="middle" textLength="{f(w)}" lengthAdjust="spacingAndGlyphs" fill="{B}">{t}</text>'
MI={'empty':page()}
for k,g in {'application-zip':'zip','application-rss+xml':'rss','encrypted':'key','image':'pic','viewbib':'shelf','application-gpx+xml':'route','image-svg':'pen','text-rdf':'node','message':'mail','odf':'shapes','none':'what','audio-aac':'wave','text-x-copying':'badge','text-x-sql':'db','application-vnd.apple.pkpass':'ticket','application-x-cue':'disc','application-vnd.iccprofile':'rings','font-otf':'font','text-x-script':'console','text-csv':'table','x-office-presentation':'board','application-x-gba-rom':'pad','libreoffice-formula':'sigma','uri-mms':'play','application-xmind':'node','audio-x-wavpack':'wave','text-x-install':'down','application-x-blender':'cube','exec':'gear','model-3mf':'cube','text-x-po':'speak','application-x-kde-desktop':'site','application-x-pkg':'package','virtualbox-hdd':'hdd','application-x-root':'tree','text-vtt':'speak','application-x-trash':'trash','audio-opus':'music','podcast':'podcast','text-calendar':'cal','text-dockerfile':'boxes','text-vcard':'card','text-x-apport':'warn','text-x-authors':'users','text-x-changelog':'clock','text-x-preview':'mag'}.items(): MI[k]=page(g)
MI['text-vcard']=page('user'); MI['application-vnd.apple.pkpass']=page('card')
for k,t in {'text-javascript':'JS','application-json':'JSON','text-x-php':'PHP','text-x-typescript':'TS','text-x-dart':'DART','text-x-awk':'AWK','text-x-sh':'SH','application-x-gdscript':'GD','application-x-ipynb+json':'NB','text-x-java':'JAVA','text-x-tex':'TEX','text-x-perl':'PL','text-x-python':'PY','text-x-r':'R','text-x-ruby':'RB','text-csharp':'C#','text-css':'CSS','text-htmlh':'HTML','text-markdown':'MD','text-x-adasrc':'ADA','text-x-asm':'ASM','text-x-c++':'C++','text-x-c++hdr':'HPP','text-x-chdr':'H','text-x-go':'GO','text-x-haskell':'HS','text-x-kotlin':'KT','text-x-lua':'LUA','text-x-nim':'NIM','text-x-objchdr':'OBJC','text-x-pascal':'PAS','text-x-qml':'QML','text-x-rust':'RS','text-x-sass':'SASS','text-x-scala':'SCALA','text-x-swift':'SWIFT','text-x-tcl':'TCL','text-x-vala':'VALA','text-yaml':'YAML'}.items(): MI[k]=page('code',t)
for k,t in {'viewpdf':'PDF','viewps':'PS','text-rtf':'RTF'}.items(): MI[k]=page('lines',t)
cups=lambda: L('M10 36v-5a22 22 0 0 1 44 0v5',5)+R(4,33,14.500,23,6)+R(45.500,33,14.500,23,6)+R(14.200,35,1.8,19,0,B)+R(48,35,1.8,19,0,B)
mic=lambda: R(20.500,3,23,35,11.5)+''.join(R(26,y,12,2.400,1.2,B) for y in(12,18.500,25))+L('M12.500 27v2.500a19.500 19.500 0 0 0 39 0V27',4.500)+L('M32 49.500V58M20 59h24',4.500)
box=lambda: R(3,20,58,25,5)+R(8.500,36,22,3,1.5,B)+C(50.500,37.500,2.600,B)+R(3,29.500,58,1.800,0,B)
discs=lambda y=27,r=24: C(32,y,r)+C(32,y,7.500,B)+C(32,y,3.200)+L(f'M{f(32-r*.68)} {f(y-r*.2)}a{f(r*.7)} {f(r*.7)} 0 0 1 {f(r*.42)} -{f(r*.45)}',2.200,B)
def plate_disk(m2=0): return R(8,3,48,58,6)+C(32,27,19,B)+C(32,27,16)+C(32,27,4.500,B)+L('M46 50l-10-17',4.500,B)+(R(14,49,15,7,1.5,B) if m2 else R(14,51,15,3,1.5,B))+''.join(C(x,y,1.600,B) for x in(13,51) for y in(8,56))
DE={'audio-card':P('M6 23h10L30 10.500a2 2 0 0 1 3.400 1.500v40a2 2 0 0 1-3.400 1.500L16 41H6a3 3 0 0 1-3-3V26a3 3 0 0 1 3-3z')+L('M41 23a13 13 0 0 1 0 18M49 15.500a24 24 0 0 1 0 33',4.600),
'audio-headphones':cups(),'audio-headset':cups()+L('M53 56c0 4-4 5-12 5',3.200)+R(31,58,11,5,2.500),'audio-input-microphone':mic(),
'microphone':C(32,17,14.5)+L('M19 13.500h26M18.500 20h27M32 3v28',1.700,B)+R(16,29.300,32,2.200,0,B)+P('M20.500 31.500h23l-4 27a3.500 3.500 0 0 1-3.500 3h-8a3.500 3.500 0 0 1-3.500-3z')+R(29.500,38,5,8,2.5,B),
'audio-speakers':R(12,2,40,60,6)+C(32,17,8.5,B)+C(32,17,5.4)+C(32,17,2,B)+C(32,41.500,15,B)+C(32,41.500,11.7)+C(32,41.500,4.500,B),
'battery':R(2,17,54,30,7)+R(57.500,26,4.500,12,2)+R(6,21,46,22,3.500,B)+''.join(R(x,24,8.700,16,1.800) for x in(9,19.700,30.400)),
'camera-photo':T(camera(W,B),'translate(1.500 1) scale(2.550)'),'camera-video':P('M8 24h32a5 5 0 0 1 5 5v18a5 5 0 0 1-5 5H8a5 5 0 0 1-5-5V29a5 5 0 0 1 5-5z')+C(13,15,8)+C(31,15,8)+C(13,15,2.700,B)+C(31,15,2.700,B)+P('M47.500 34l11-6.500a1.800 1.800 0 0 1 2.700 1.600v18a1.800 1.800 0 0 1-2.700 1.600l-11-6.500z')+R(9,31,12,3.200,1.600,B),
'camera-web':C(32,25,22)+C(32,25,14,B)+C(32,25,10.5)+C(32,25,4,B)+C(47.300,11.500,1.700,B)+P('M25 48.500h14l1.500 6H50a3 3 0 0 1 0 6.500H14a3 3 0 0 1 0-6.500h9.500z'),
'cdrom':discs(32,29),'laptop':R(9,11,46,33,4.500)+R(13.500,15.500,37,24,1.500,B)+P('M2 46.500h60v1.500a6 6 0 0 1-6 6H8a6 6 0 0 1-6-6z')+R(26,46.500,12,2.300,1.100,B),
'tv':R(2,8,60,39,5)+R(6.500,12.500,51,30,1.500,B)+R(27,46.500,10,7,0)+R(18,52.500,28,5,2.500),
'drive-multidisk':R(3,9,58,14,4)+R(3,25,58,14,4)+R(3,41,58,14,4)+''.join(R(9,y,22,3,1.5,B)+C(52,y+1.500,2.200,B) for y in(14.500,30.500,46.500)),
'drive-harddisk-nvme':R(2,20,60,24,3)+C(2,32,4,B)+R(9,25,17,14,1.8,B)+R(29,25,12,14,1.8,B)+R(44,25,7.500,14,1.8,B)+''.join(R(55.500,y,4,2.200,.4,B) for y in(23.500,27.500,31.500,35.500,39)),
'drive-harddisk-root':plate_disk(1)+C(49,49,13.5,B)+cog(49,49,11.500,W),'drive':box(),'drive-optical':discs(24,21)+R(2,38.500,60,24,0,B)+R(4,40.500,56,17,4)+R(9,47.500,20,3,1.5,B)+C(51,49,2.500,B),
'drive-removable-media-usb':R(20,2,24,17,2.5)+R(25.500,7,4.500,6,.8,B)+R(34,7,4.500,6,.8,B)+R(14,21,36,41,6)+C(32,49,4.500,B)+R(22,28,20,3,1.5,B),
'input-gaming':T(pad(W,B),'translate(1.200 0) scale(2.560)'),'input-keyboard':R(2,14,60,37,6)+''.join(R(7.700+i*8.400,20+j*8.200,6,5.600,1.300,B) for i in range(6) for j in range(2))+R(7.700,36.600,6,5.600,1.300,B)+R(16.100,36.600,31.200,5.600,1.300,B)+R(49.700,36.600,6,5.600,1.300,B)+T('','scale(1)'),
'input-mouse':R(14,2,36,60,18)+L('M32 2v23M14 26.500h36',2.400,B)+R(28,10.500,8,13,4,B)+R(30,12.500,4,9,2),
'input-tablet':R(2,10,56,44,5)+R(8,16,44,32,2,B)+T(R(-5,-40,10,46,3,B)+R(-3.200,-38,6.400,36,2)+P('M-3.200 -.5h6.400L0 7z'),'translate(32 41) rotate(42)'),
'media-flash':P('M14 2h27a4 4 0 0 1 2.800 1.200l8 8A4 4 0 0 1 53 14v44a4 4 0 0 1-4 4H14a4 4 0 0 1-4-4V6a4 4 0 0 1 4-4z')+''.join(R(15.500+i*7,7,4.300,11,1,B) for i in range(4))+R(16.500,30,30,23,2.5,B)+R(21.500,35.500,20,2.600,1.300)+R(21.500,41.500,13,2.600,1.300),
'modem':L('M15 36V10M49 36V10',4)+R(3,34,58,20,5.500)+''.join(C(x,44,2.500,B) for x in(13,21.500,30))+R(41,42.500,13,3,1.5,B),
'network-wired':R(3,5,58,54,7)+P('M14 16h36v24h-6.500v7h-23v-7H14z',B)+''.join(R(18.500+i*6.100,16,3,9,.6) for i in range(5)),
'network-wireless':L('M6 25.500a37 37 0 0 1 52 0M15.500 35.500a23.500 23.500 0 0 1 33 0',6)+C(32,48.500,6.5),
'phone':R(15,2,34,60,7)+R(19,9,26,43,1.500,B)+R(27.500,4.600,9,2,1,B)+R(26,55.500,12,2.400,1.2,B),
'printer':T(GL['print'](W,B),'translate(1.200 1.200) scale(2.560)'),'tablet':R(9,2,46,60,6)+R(13.500,7.500,37,46,1.500,B)+R(26,56.500,12,2.400,1.2,B)}
AP={'accessories-dictionary':big(P('M6 1h13.500A1.500 1.500 0 0 1 21 2.500v19a1.500 1.500 0 0 1-1.500 1.500H6a3 3 0 0 1-3-3V4a3 3 0 0 1 3-3z')+L('M5 19.300h16',1.300,B)+P('M11.100 4.500h2.200l3.700 9.500h-2.300l-.7-2h-3.600l-.7 2H7.400zM11 10.200h2.400l-1.200-3.500z',B)),
'knotes':big(GL['note'](W,B)+L('M6 7.500h12M6 11.700h7',1.700,B)),'applications-games':big(pad(W,B)),'applications-graphics':big(R(1,3,17,15,2.4)+P('M3.500 15.500l4-6 3 4 1.500-1.500 3.500 3.500z',B)+C(12.700,7.300,1.500,B)+P('M22.500 6.500L13 17.500l3.500 3L24 8z',B)+P('M21 8.300a1.600 1.600 0 0 1 2.400 2.100l-5.900 7.500-2.400-2zM14.200 17l2.300 2c-.2 2.600-2.200 4-5.700 3.400 1.700-1.400 1-3.800 3.400-5.400z')),
'applications-multimedia':big(C(12,12,11)+P('M9.300 7.200a.8.8 0 0 1 1.200-.7l7.500 4.700a.9.9 0 0 1 0 1.500l-7.500 4.700a.8.800 0 0 1-1.200-.7z',B)),'baloo':big(GL['mag'](W,B)),
'system-help':big(C(12,12,11)+T(GL['what'](B,W),'translate(3.600 3.300) scale(.7)')),'hwinfo':big(R(4,4,16,16,2.6)+R(8,8,8,8,1.2,B)+R(9.700,9.700,4.600,4.600,.6)+''.join(R(x,.7,1.700,2.600,.8)+R(x,20.700,1.700,2.600,.8)+R(.7,x,2.600,1.700,.8)+R(20.700,x,2.600,1.700,.8) for x in(6.500,11.150,15.800))),
'kget':big(GL['down'](W,B)),'kpat':big(T(R(0,0,12,17,1.8),'translate(1 5) rotate(-14)')+R(9.500,3.800,14,19.700,2.600,B)+R(10.800,5,11.700,17,1.8)+P('M16.700 9.500c1.500 2.200 4 3.200 4 5.200a1.900 1.900 0 0 1-3.300 1.200l.7 2.300h-2.800l.7-2.300a1.900 1.900 0 0 1-3.300-1.200c0-2 2.500-3 4-5.200z',B)),
'qt6ct':big(''.join(L(f'M2 {y}h20',2.4)+C(x,y,3.800,B)+C(x,y,2.900) for x,y in((15.500,5),(8,12),(16.500,19)))),'krunner':big(O(10,10,7.800,2.600)+L('M16 16l5.500 5.500',3.600)+L('M7 7.500l2.700 2.500L7 12.500M11 13h2.500',1.600)),
'system-lock-screen':big(lock(W,B)),'system-software-update':big(C(12,12,11)+L('M12 17.500V7M7.500 11.200L12 6.700l4.500 4.500',2.500,B)),'system-users':big(users(W,B)),'user-info':big(GL['user'](W,B))}
# ---------- settings and programs whose sign is made of plain shapes; the others are drawn after the program's own mark
def text(t,size=11,y=16,c=W,w=0): return f'<text x="12" y="{f(y)}" font-family="Noto Sans" font-weight="800" font-size="{f(size)}" text-anchor="middle" fill="{c}"'+(f' textLength="{f(w)}" lengthAdjust="spacingAndGlyphs"' if w else '')+f'>{t}</text>'
def letters(t): return text(t,13.5,12.5,w=21 if len(t)>1 else 0)+R(1.5,18.5,10.5,2.4)      # the family of the JetBrains programs
def arc(r,a,b,w,c=W,x=12,y=12):
    q=lambda v:f'{f(x+r*math.sin(math.radians(v)))} {f(y-r*math.cos(math.radians(v)))}'
    return L(f'M{q(a)}A{r} {r} 0 {int(b-a>180)} 1 {q(b)}',w,c,'butt')
def chip(): return T(AP['hwinfo'],'scale(.4) translate(-2 -2)')
def back_in_time(): return arc(9.3,-50,250,2.7)+P('M1.200 3.500l1.300 7.700 6.800-3.600z')+L('M12 6.800v5.600l3.800 2.500',2.4)
def sliders(up=0):
    s=''.join(L(f'M2 {y}h20',2.3)+C(x,y,3.900,B)+C(x,y,2.900) for x,y in((15.500,4.500),(8,12),(16.500,19.500))); return T(s,'rotate(-90 12 12)') if up else s
def shield(o=''): return P('M12 1l9 3.300v7c0 5.700-3.600 9.700-9 11.700-5.400-2-9-6-9-11.700v-7z')+o
def windows(): return R(6,2,17,14,2.6)+R(.3,6.300,18.700,17,3.2,B)+R(1.5,7.500,16.300,14.500,2.6)+R(1.5,11.400,16.300,1.5,0,B)+''.join(C(x,9.500,.85,B) for x in(4.300,6.800,9.300))
def leaf(g): return P('M6 1h9.500L21 6.500V21a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V3a2 2 0 0 1 2-2z')+T(GL[g](B,W),'translate(6.200 8.300) scale(.52)') if g else P('M6 1h9.500L21 6.500V21a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V3a2 2 0 0 1 2-2z')
def sheet(): return P('M6 1h9.500L21 6.500V21a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V3a2 2 0 0 1 2-2z')
def bars3(): return ''.join(R(1.5,y,21,6.2,1.8)+R(4.500,y+2.300,6.500,1.600,.8,B)+C(18.900,y+3.100,1.150,B) for y in(1.200,8.900,16.600))
def speaker(): return P('M3 8.500h3.800L12 4a.9.9 0 0 1 1.500.7v14.600a.9.900 0 0 1-1.500.7L6.800 15.500H3A1.500 1.500 0 0 1 1.500 14v-4A1.500 1.500 0 0 1 3 8.500z')+L('M16.300 8.500a5 5 0 0 1 0 7M19.300 5.500a9.300 9.300 0 0 1 0 13',2)
def wifi(): return L('M1.800 9.500a14.500 14.500 0 0 1 20.400 0M5.700 13.600a9 9 0 0 1 12.600 0',2.7)+C(12,18.300,2.6)
def bolt(c=W): return f'<path d="M13.500 2L4.500 13.500h6L9 22l10.500-12.500h-6.500z" fill="{c}" stroke="{c}" stroke-width="1.200" stroke-linejoin="round"/>'
def brush(): return P('M22.300 1.700a1.700 1.700 0 0 1 0 2.400L13.500 14l-3.500-3.500 9.900-8.800a1.700 1.700 0 0 1 2.400 0z')+P('M8.800 11.700l3.500 3.500c.3 4.200-3.300 7.300-10.800 6.500 2.200-1.500 1.800-3.200 2.500-5.900.6-2.300 2.500-3.900 4.800-4.100z')
def user_(): return GL['user'](W,B)
def pulse(): return L('M1.500 13h4.500l2.500-5 4 11 3.500-14 2.500 8h4',2.2)
def tile4(): return R(1.5,1.5,9.5,9.5,2.6)+R(1.5,13,9.5,9.500,2.6)+R(13,1.5,9.500,9.500,2.6)
def bubble(o=''): return P('M12 1.500C18.200 1.500 23 6 23 11.800S18.200 22 12 22c-1.200 0-2.300-.2-3.400-.5L4.500 23.500v-4C2.300 17.600 1 14.900 1 11.800 1 6 5.800 1.500 12 1.500z')+o
def usb(): return R(7.500,1,9,6.500,1.2)+R(9.500,3.200,1.700,2,.3,B)+R(12.800,3.200,1.700,2,.3,B)+R(5.500,8.500,13,14.500,2.6)+L('M12 11.500v7M9 15.800l3 3 3-3',1.9,B)
def sun(r=5): return C(12,12,r)+''.join(T(R(10.800,.5,2.400,4.200,1.200),f'rotate({i*45} 12 12)') for i in range(8))
def pie(): return arc(6.8,4,116,8.400,W,12.900,11.400)+arc(6.8,124,236,8.400,W,12,12.600)+arc(6.8,244,356,8.400,W,11.100,11.400)
def circles(): return C(12,12,3)+arc(6.200,10,150,3)+arc(6.200,170,350,3)+arc(10.300,-30,70,2.800)+arc(10.300,95,200,2.800)
def aperture(): return C(12,12,11)+C(12,12,4.700,B)+''.join(T(L('M12 7.300L20.700 9.300',1.300,B,'butt'),f'rotate({i*60} 12 12)') for i in range(6))
def drop_gear(): return cog(12,12,11,W,8,.0)+P('M12 6.500c2.500 3 4 4.700 4 6.900a4 4 0 0 1-8 0c0-2.200 1.500-3.900 4-6.900z',B)
def with_lines(): return R(3,2.500,18,20.500,2.600)+R(7.500,.8,9,4.500,1.6,B)+R(8.500,.8,7,3.600,1.3)+L('M7 10.500h10M7 14.500h10M7 18.500h6',1.7,B)
def desk(o=''): return GL['desk'](W,B)+o
SIGNS={'office-calendar':R(2,3.500,20,19,3)+R(6,1,2.8,5,1.3)+R(15.200,1,2.8,5,1.3)+R(2,8.200,20,1.4,0,B)+text('17',10.500,19.600,B),
'preferences-avela-about':chip,'hwloc':chip,'preferences-avela-backup':back_in_time(),'timeshift':back_in_time(),'deja-dup':back_in_time(),
'preferences-avela-bluetooth':L('M5.500 7l13 10L12 22.300V1.700L18.500 7l-13 10',2.600),'preferences-avela-doctor':R(8,1.5,8,21,2.200)+R(1.5,8,21,8,2.200),'preferences-avela-look':brush(),'preferences-desktop':brush(),
'preferences-avela-network':wifi(),'preferences-avela-phone':R(5,1,14,22,3.200)+R(7,4.500,10,13,.8,B)+R(10,19.200,4,1.500,.7,B),
'preferences-avela-power':R(1,5.500,19.500,13,3.400)+R(21.300,9.500,1.900,5,.9)+T(bolt(B),'translate(5.300 6.500) scale(.46)'),'preferences-avela-printers':GL['print'](W,B),'skanlite':drive(W,B),
'preferences-avela-programs':star(12,12.8,11,W),'preferences-avela-ready':L('M3 13l6 6L21 5.500',4.200),'preferences-avela-screen':desk(),'preferences-avela-software':tile4()+R(16.500,13.500,2.500,8.500,1.200)+R(13.500,16.500,8.500,2.500,1.200),'preferences-avela-remove':tile4()+R(13.500,16.500,8.500,2.500,1.200),
'preferences-avela-sound':speaker(),'preferences-avela-wallpaper':P('M1.500 20.500L8.800 8.700a1 1 0 0 1 1.700 0l3.800 6 1.700-2.400a1 1 0 0 1 1.600 0l5.300 8.200z')+C(18,5.500,2.700),
'preferences-desktop-accessibility':O(12,12,10,2)+C(12,6.900,1.900)+L('M6.500 10.500h11M12 10.500v4M12 14l-2.700 5M12 14l2.700 5',2.100),'preferences-desktop-baloo':GL['mag'](W,B),'preferences-desktop-color':GL['rings'](W,B),'resolve':GL['rings'](W,B),
'preferences-desktop-cursors':P('M4.500 1.500l15.500 12-7 .9 4 7.600-3.600 1.900-4-7.700-4.900 4.800z'),'preferences-desktop-feedback':P('M12 1.200a1.800 1.800 0 0 1 1.800 1.600A7 7 0 0 1 19 9.500v5l2.300 3.300a1 1 0 0 1-.8 1.600h-17a1 1 0 0 1-.8-1.600L5 14.500v-5a7 7 0 0 1 5.200-6.700A1.800 1.800 0 0 1 12 1.200z')+P('M8.800 21h6.400a3.300 2.800 0 0 1-6.400 0z'),
'preferences-desktop-font':T(GL['font'](W,B),'translate(-.500 1) scale(.85)')+T(GL['font'](W,B),'translate(14.500 10) scale(.44)'),'preferences-desktop-gaming':pad(W,B),'preferences-desktop-icons':C(6.200,6.200,4.900)+star(17.800,6.500,5.400,W)+P('M6.200 13.500l5.300 9H.9z')+R(13,13.500,9.500,9.500,2),
'preferences-desktop-keyboard':R(.5,5,23,14.500,3)+''.join(R(3+i*3.100,7.800+j*3.200,2.100,2,.5,B) for i in range(6) for j in range(2))+R(6.100,14.400,11.800,2,.6,B)+R(3,14.400,2.100,2,.5,B)+R(18.900,14.400,2.100,2,.5,B),
'preferences-desktop-locale':R(2.500,1,2.600,22,1.300)+P('M6.300 3.200c4-1.700 6 1.700 9.500 1.200 2.400-.3 3.900-1.200 5.700-1.700v11.500c-1.800.5-3.300 1.400-5.700 1.700-3.500.5-5.500-2.900-9.500-1.200z'),
'preferences-desktop-tablet':R(1,3.500,20,16.500,2.800)+R(3.800,6.300,14.400,11,.8,B)+T(R(-3,-15,6,18.500,1.200,B)+R(-1.500,-14,3,13.500,.8)+P('M-1.500 0h3L0 3.300z'),'translate(12 15.500) rotate(42)'),'preferences-desktop-thunderbolt':bolt(),'preferences-desktop-user':user_,
'preferences-desktop-virtual':R(1.5,1.5,9.500,9.500,2.600)+R(13,13,9.500,9.500,2.600)+R(13,1.500,9.500,9.500,2.600)+R(15,3.500,5.500,5.500,1,B)+R(1.500,13,9.500,9.500,2.600)+R(3.500,15,5.500,5.500,1,B),
'preferences-online-accounts':GL['cloud'](W,B)+C(12.500,11.200,2,B)+P('M8.600 17.800a3.900 3.700 0 0 1 7.800 0z',B),'preferences-plugin':puzzle(W,B),'preferences-releasenotes':C(12,12,11)+L('M12 17.500V7M7.500 11.200L12 6.700l4.500 4.500',2.500,B),
'preferences-scroll':R(5,1,14,22,7)+L('M12 1v3M5 11.500h14',1.400,B)+R(10.300,4,3.400,5.500,1.700,B)+R(11.300,5.200,1.400,3,.7),'preferences-security-firewall':''.join(R(x,y,w,4.300,.9) for x,y,w in((1.200,2,6.300),(8.900,2,6.300),(16.600,2,6.200),(1.200,7.500,2.500),(5.100,7.500,6.300),(12.800,7.500,6.300),(20.500,7.500,2.300),(1.200,13,6.300),(8.900,13,6.300),(16.600,13,6.200),(1.200,18.500,2.500),(5.100,18.500,6.300),(12.800,18.500,6.300),(20.500,18.500,2.300))),
'preferences-security':shield(L('M7.500 12l3.200 3.200 5.800-6.400',2.400,B)),'preferences-smart-status':P('M5.500 1.500h13a2 2 0 0 1 2 1.700L22.500 15h-21L3.500 3.200a2 2 0 0 1 2-1.700z')+'<ellipse cx="12" cy="8.300" rx="6.300" ry="4.600" fill="#000"/>'+L('M12 9.500l2.800-2.700',1.700)+R(1.500,16.300,21,6,1.800)+C(19,19.300,1.200,B)+R(4.500,18.600,8,1.400,.7,B),
'preferences-system-login':R(9.500,1,13,22,2.400)+C(13,12.500,1.200,B)+L('M0 12h9',5.200,B)+L('M1.500 12h9.500M7.500 8.300L11.300 12l-3.800 3.700',2.200),'preferences-system-network-server':R(1.5,3,21,8.300,2.200)+R(1.5,12.700,21,8.300,2.200)+''.join(C(x,y,1.100,B) for x in(5,8.500) for y in(7.150,16.850))+R(13,6.400,6.500,1.500,.7,B)+R(13,16.100,6.500,1.500,.7,B),
'preferences-system-network-share':GL['share'](W,B),'preferences-system-network-vpn':shield(L('M9 10.500V8.800a3 3 0 0 1 6 0v1.700',1.700,B)+R(7.300,10.300,9.400,7,1.500,B)+C(12,13.200,1.200)+R(11.400,13.300,1.200,2.500,.5)),
'preferences-system-performance':gauge(W,B)+''.join(T(R(11.300,7.800,1.400,2.200,.6,B),f'rotate({a} 12 17)') for a in(-75,-38,0,75)),'preferences-system-splash':P('M9.500 4c.9 5.800 2.700 7.700 8.500 8.500-5.800.900-7.600 2.700-8.500 8.500C8.600 15.200 6.800 13.400 1 12.500 6.800 11.700 8.600 9.800 9.500 4z')+P('M18.500 1c.5 3 1.500 4 4.500 4.500-3 .5-4 1.500-4.500 4.500-.5-3-1.500-4-4.500-4.500 3-.5 4-1.500 4.500-4.500z'),
'preferences-system-time':clock(W,B),'gnome-clocks':clock(W,B),'preferences-system-user-sudo':GL['key'](W,B),'kleopatra':GL['key'](W,B),'seahorse':GL['key'](W,B),'preferences-tabs':windows(),'preferences-web-browser-cache':windows(),'preferences-virtualization-vm':cube(W,B),'preferences':sliders(),'gnome-tweaks':sliders(),
'aqua':letters('AQ'),'dataspell':letters('DS'),'fleet':letters('FL'),'jetbrains-toolbox':letters('TB'),'rustrover':letters('RR'),
'CMakeSetup':P('M12.700 1.500l1.600 13.500-7.300-4.500z')+P('M14 2l9 19.500-8-5.500z')+P('M6 12l12.500 8L1 22.500z'),'ark':package(W,B),'pamac-manager':package(W,B),'cachyos-pi':P('M2 9.500l10 3.800 10-3.800v9.500L12 23 2 19z')+L('M12 13.500V23',1.300,B)+L('M12 1v7.500M8.300 5.500L12 9.200l3.700-3.700',2.300),
'balena-etcher':cube(W,B),'virtualbox':cube(W,B),'vkcube':cube(W,B),'minecraft':cube(W,B),'gnome-boxes':cube(W,B),'baobab':circles(),'filelight':circles(),'partitionmanager':pie(),
'bottles':R(8.700,.8,6.600,3.400,1)+P('M9.500 5h5v3c0 1.500 4 2 4 5.500V20a3 3 0 0 1-3 3h-7a3 3 0 0 1-3-3v-6.500C5.500 10 9.500 9.500 9.500 8z')+R(5,14.500,10,5,1,B),'btop':''.join(R(1.800+i*5.300,22.500-h,3.900,h,1.200) for i,h in enumerate((9,15,11,20))),
'btrfs-assistant':bars3(),'calibre':books(W,B),'caprine':bubble(P('M5.500 14.500l5-5.300 2.700 2.600 5-2.600-5 5.300-2.700-2.600z',B)),'chromium':O(12,12,8,6)+C(12,12,3.800)+''.join(T(L('M12 6.500h10',1.300,B,'butt'),f'rotate({a} 12 12)') for a in(0,120,240)),
'cider':GL['music'](W,B),'elisa':GL['music'](W,B),'darktable':aperture(),'drawio':R(8,1.500,8,7,1.600)+R(1,15.500,8,7,1.600)+R(15,15.500,8,7,1.600)+L('M10.500 8L6 16M13.500 8l4.500 8',2.200),
'geary':GL['mail'](W,B),'kmail':GL['mail'](W,B),'gnome-calendar':cal(W,B),'gnome-disks':hdd(W,B),'gparted':drive(W,B),'gnome-maps':P('M12 1a7.800 7.800 0 0 1 7.800 7.800c0 5-4.800 8.700-7.800 14.200-3-5.500-7.800-9.200-7.800-14.200A7.800 7.800 0 0 1 12 1z')+C(12,8.800,2.900,B),
'gnome-weather':C(16.500,7.500,5.500)+T(GL['cloud'](B,B),'translate(-1.300 2.800) scale(1.050)')+T(GL['cloud'](W,B),'translate(-.500 4.500) scale(.94)'),'gog':R(1,5,22,14,3.500)+R(2.900,6.900,18.200,10.200,2,B)+text('GOG',7.500,14.750,w=15),
'gwenview':pic(W,B),'haruna':GL['play'](W,B),'isoimagewriter':usb(),'k3b':disc(W,B),'kamoso':camera(W,B),'LimineSnapperSync':camera(W,B)+C(19.500,19,5.800,B)+arc(3.700,40,330,1.700,W,19.500,19)+P('M18.500 13.500l3.300 1.500-3 2.300z'),
'kcalc':GL['calc'](W,B),'kdenlive':R(1,4.500,22,15,2.600)+''.join(R(x,y,2.200,2.200,.5,B) for x in(3.300,8,13.800,18.500) for y in(6.500,15.300))+P('M10 9.300l5 2.700-5 2.700z',B),'kinfocenter':C(12,12,11)+C(12,6.800,1.700,B)+R(10.500,10,3,8.300,1.300,B),
'klipper':with_lines(),'kmenuedit':with_lines(),'kolourpaint':GL['palette'](W,B),'konversation':L('M9 2.500L6.500 21.500M17.500 2.500L15 21.500M3.500 8.500h18M2.500 15.500h18',2.700),
'krfb':desk(T(GL['share'](W,B),'translate(8 6.100) scale(.33)')),'virt-manager':desk(R(11,8,7,5,.8)),'kwalletmanager':R(1.5,5,19.500,16,3)+P('M4 3.700L17 1.200a1.700 1.700 0 0 1 2 1.700V4z')+R(13.500,10,9.500,6,2.600,B)+R(15,11.300,8.300,3.400,1.600)+C(17.200,13,.8,B),
'libreoffice-base':leaf('db'),'libreoffice-calc':leaf('table'),'libreoffice-draw':leaf('shapes'),'libreoffice-impress':leaf('chart'),'libreoffice-math':leaf('sigma'),'libreoffice-writer':leaf('lines'),'libreoffice-startcenter':sheet(),'okular':leaf('book'),
'linguist':GL['speak'](W,B),'micro':text('\u03bc',24,17),'mpv':P('M5 2.700a1.500 1.500 0 0 1 2.300-1.300l14.500 9.300a1.500 1.500 0 0 1 0 2.600L7.300 22.600A1.500 1.500 0 0 1 5 21.300z'),'onedrive':GL['cloud'](W,B),
'org.cachyos.scx-manager':drop_gear(),'org.gnome.Epiphany':globe(W,B),'org.kde.plasma-systemmonitor':pulse(),'org.pulseaudio.pavucontrol':sliders(1),'org.quickshell':cog(12,12,11,W,8,.45),'systemsettings':cog(12,12,11.5,W,8,.44,B,.27),
'osu':O(12,12,10.200,1.900)+text('osu!',8.200,14.500,w=14.500),'plex':P('M6 1.500h6l6.500 10.500L12 22.500H6L12.500 12z'),'pupgui2':P('M12 1l8.500 9H16v6.500H8V10H3.500z')+R(5,18.700,14,3.800,1.500),
'qdbusviewer':GL['mag'](W,B)+T(GL['node'](W,B),'translate(5.700 5.700) scale(.36)'),'qtcreator':text('Qt',17,17.500),'qv4l2':GL['film'](W,B),'qvidcap':GL['film'](W,B),'zoom':GL['film'](W,B),'rhythmbox':lambda:T(DE['audio-speakers'],'scale(.375)'),
'sunshine':sun(),'teams':C(17.500,6.500,3)+P('M15 11h7.500v5.500a4.500 4.500 0 0 1-7.500 3.300z')+C(11,4.800,3.700)+R(4,10,14,12.500,4)+R(0,6.500,14.500,14.500,2.600,B)+R(1,7.500,12.500,12.500,2)+L('M4.300 11h5.900M7.250 11v6',1.900,B),
'wine':P('M6.500 1.500h11c.8 6 .3 11.500-4.100 12.800V20H17a1.300 1.300 0 0 1 0 2.600H7A1.300 1.300 0 0 1 7 20h3.600v-5.700C6.200 13 5.700 7.500 6.500 1.500z')+P('M8.300 3.300h7.400l.1 3.500c-2.500 1.200-5-.9-7.600.3z',B),'yakuake':L('M3 3.500L9.500 10 3 16.500M12.500 14.500h8',2.800)+R(1.500,19.500,21,2.500,1.2),
'youtube-music':C(12,12,11)+O(12,12,7.300,1.200,B)+P('M9.800 8.300l6 3.700-6 3.700z',B),'avela-settings':cog(12,12,11.5,W,8,.44,B,.27)}
SIGNS={k:v() if callable(v) else v for k,v in SIGNS.items()}
KINDS={'places':PL,'mimes':MI,'devices':DE,'apps':AP}
if __name__=='__main__':
    import numpy as np
    from PIL import Image
    from scipy import ndimage as nd
    from concurrent.futures import ProcessPoolExecutor
    import lines; lines.MORE={k.split()[0]:v for k,v in lines.MORE.items()}; KINDS['more']={n:lines.solid(n) for n in lines.MORE}
    M=768
    def shape(s):
        x=subprocess.run(['rsvg-convert','-w',str(M),'-h',str(M)],input=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-3 -3 70 70"><rect x="-3" y="-3" width="70" height="70" fill="{B}"/>{s}</svg>'.encode(),capture_output=True,check=True).stdout
        return np.asarray(Image.open(io.BytesIO(x)).convert('L')).astype(np.float32)/255
    def paper(s,e=27):
        """white card on a grey sheet, which shows at the edge and through what is cut away"""
        top=np.clip(nd.gaussian_filter(s,1),0,1); far=nd.distance_transform_edt(top<=.5); low=nd.gaussian_filter(nd.binary_fill_holes(far<=e).astype(np.float32),1.3); y=np.mgrid[0:M,0:M][0]/M
        dark=np.clip(np.roll(nd.gaussian_filter(top,4.4),6,0),0,1); g=(.60-.10*y)*(1-.42*dark); rim=np.clip(top-np.roll(top,7,0),0,1); g=g*(1-top)+np.clip(.955-.13*y+.06*rim,0,1)*top
        fall=np.roll(nd.gaussian_filter(low,5),4,0)*.34; al=low+fall*(1-low); return g*low/np.maximum(al,1e-4)*(al>1e-4),al
    def glass(s):
        b=nd.gaussian_filter(s,.8); y=np.mgrid[0:M,0:M][0]/M; return np.ones_like(s),b*(1-.38*y)
    def write(job):
        out,kind,name,s=job; a=shape(s)
        for p,(g,al) in (('paper',paper(a)),*([('clear',glass(a))] if kind=='more' else [])):
            k=M//192; small=lambda v:v.reshape(192,k,192,k).mean((1,3)); w=small(al); g=np.where(w>1e-4,small(g*al)/np.maximum(w,1e-4),0); d=f'{out}/{p}/{kind}'; os.makedirs(d,exist_ok=True)
            Image.fromarray((np.clip(np.dstack([g,g,g,w]),0,1)*255).round().astype(np.uint8),'RGBA').save(f'{d}/{name}.webp',quality=90,alpha_quality=95,method=6)
    if len(sys.argv)<2: sys.exit(__doc__)
    jobs=[(sys.argv[1],k,n,s) for k,v in KINDS.items() for n,s in v.items() if not sys.argv[2:] or n in sys.argv[2:]]
    from multiprocessing import get_context
    with ProcessPoolExecutor(6,get_context('fork')) as e: print(len(list(e.map(write,jobs,chunksize=4))),'drawings for paper')
