"""Glossy icon style: the names of the matte set drawn as lit, layered things on a 48 grid. SETS: kind -> name -> drawing.
Folders, plates and signs are drawn in the accent family, so the colour engine turns them to the chosen colour."""
import re,colorsys
from glossm import *
import sys_,apps,pref,colour as c2
SIGN=c2.g2('#'+A0)
WH='ffffff f1ece4'; SILVER='fbfaf8 d9d4cc aaa49b'; STEEL='8b8782 5b5855 3a3836'
def glyph(n,x,y,k,c='ffffff',o=1): return g(SIGN[n].replace('#'+A0,'#'+c),f'translate({f(x-12*k)} {f(y-12*k)}) scale({k})',o)
# ---------- folders
BACK='M3 12.5A3.5 3.5 0 0 1 6.5 9H17c1.3 0 2.300.5 3.100 1.400l1.300 1.500c.6.7 1.500 1.100 2.500 1.100H41.5A3.5 3.5 0 0 1 45 16.500V38a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z'
FRONT='M3 21a3 3 0 0 1 3-3h36a3 3 0 0 1 3 3v17.500a3.500 3.500 0 0 1-3.500 3.500h-35A3.500 3.500 0 0 1 3 38.500z'
def sign(n,x=24,y=30.2,k=.68): return glyph(n,x,y+.7,k,'ffffff',.45)+glyph(n,x,y,k,A0,.8) if n else ''
def folder_body(n=None):
    o=p(BACK,lg(f'{A2} .35:{A1} 1:{A0}'))+glow(BACK,.34,.2,0,.5)+rim(BACK,.55,.8,0,.25)
    o+=r(6,13.5,36,9,1.5,lg('fffdf9 e8dfd0'))+r(6,13.5,36,9,1.5,lg('.35:000@0 1:000@.34'))
    o+=p(FRONT,'000',.2,'translate(0 -.8)')
    o+=p(FRONT,lg(f'{A8} .45:{A5} 1:{A2}'))+glow(FRONT,.46,.22,0,.75)+shade(FRONT,.16,.62)
    o+=r(3,18,42,3.6,1.8,lg('fff@.34 fff@0'))+s('M5.8 18.500H42.2','fff',.8,.7)+s('M6.500 41.550h35',A0,.9,.5)
    return o+sign(n)
def folder(n=None): return ground(24,43.7,19,2.8,.5)+folder_body(n)
def folder_open():
    F='M9.5 22.5a3 3 0 0 1 2.900-2.300H45.400a2.200 2.200 0 0 1 2.100 2.900L43.300 39.500A3.500 3.500 0 0 1 40 42H6.500A3.500 3.500 0 0 1 3 38.500z'
    o=ground(24,43.7,19,2.8,.5)+p(BACK,lg(f'{A1} {A0}'))+rim(BACK,.4,.8,0,.25)+p(BACK,lg('.2:000@0 1:000@.3'))
    o+=r(6,13.5,35,14,1.5,lg('fffdf9 e8dfd0'))+r(7.5,16,32,12,1.5,lg('f6f0e6 d3c9b9'))
    o+=p(F,'000',.26,'translate(-.6 -1)')+p(F,lg(f'{A8} .45:{A5} 1:{A2}'))+glow(F,.46,.3,0,.75)+shade(F,.16,.62)
    return o+s('M12.300 20.700H45.300','fff',.8,.7)+s('M6.500 41.550h33.500',A0,.9,.5)
# ---------- trash
def trash(full=0):
    BODY='M8 13.5C8 16.500 15 18 24 18s16-1.500 16-4.500L37.200 39.500C37 42 31 44 24 44s-13-2-13.200-4.500z'
    o=ground(24,44.3,15,2.6,.5)
    o+=e(24,13.5,16,4.5,lg(f'{A5} {A2}'))+e(24,13.8,14,3.4,lg(f'241c16 {A0}'))
    if full:
        o+=p('M13 15l1.500-7.500 5-3 3.500 3 .5 8z',lg('fffefb d9d0c2'))+p('M14.500 7.500l5-3 1 5.500z','fff',.7)
        o+=p('M21 16l1-9.500 6.500-3 5 4.500-1.500 8z',lg('f6f0e6 c9bfb0'))+p('M22 6.500l6.500-3-1.500 6z','fff',.6)+p('M27 9.500l6.500-1.500-1.500 8h-6z','000',.07)
        o+=p('M17.500 16l2-5 4.500 1.500 1 4z',lg('ffffff e4dccf'))
    o+=p(BODY,lg(f'{A1} .22:{A7} .5:{A4} .8:{A1} 1:{A0}',0,0,1,0))+p(BODY,lg('000@0 .65:000@0 1:000@.3'))
    for x,dx in ((15.5,.9),(24,0),(32.5,-.9)):
        d=f'M{f(x-1.4)} 22.500a1.400 1.400 0 0 1 2.800 0L{f(x+1.400+dx)} 37a1.400 1.400 0 0 1-2.800 0z'
        o+=p(d,'fff',.3,'translate(.7 .5)')+p(d,lg(f'{A0} 2e241b'),.85)
    o+=s('M8.200 14.200C9 17 15.500 18.300 24 18.300s15-1.300 15.800-4.100',lg(f'fff@.8 fff@.25',0,0,1,0),1.1)
    return o+s('M8 13.500C8 11 15 9 24 9s16 2 16 4.500','fff',.8,.4)
def hued(body,base):
    """a drawing in the accent family, moved to a fixed colour"""
    hl=lambda x: colorsys.rgb_to_hls(*[int(x[i:i+2],16)/255 for i in (0,2,4)]); h,l,sa=hl(base); _,l2,s2=hl(A2)
    def one(m):
        _,ll,ss=hl(m[0]); return '%02x%02x%02x'%tuple(round(v*255) for v in colorsys.hls_to_rgb(h,max(.08,min(.92,ll+l-l2)),min(1,ss*sa/s2)))
    return re.sub('|'.join((A0,A1,A2,A3,A4,A5,A6,A7,A8)),one,done(body))
PL={'folder':folder(),'folder-open':folder_open(),'user-trash':trash(),'user-trash-full':trash(1),'stock_folder':folder()}
FM2={'folder-temp':'temp','folder-print':'print','folder-windows':'win','folder-root':'drive','folder-trash':'trash','folder-unlocked folder-decrypted':'open','folder-podcast':'cast','folder-docker':'ship','folder-appimage folder-deb folder-rpm folder-flatpak folder-snap':'box','folder-java':'cup','folder-notes':'note','folder-comic':'say','folder-extension':'ext','folder-calculate':'calc','folder-crash':'!','folder-image-people':'users','folder-mail':'letters',
 'folder-picture':'pic','folder-txt folder-log':'text','folder-encrypted':'lock','folder-owncloud':'cloud','folder-library':'book','folder-language':'font','folder-drawing folder-paint':'pen','folder-presentation':'chart','folder-godot':'game','folder-sign':'key','folder-mac':'desk','folder_html':'link','library-music':'music'}
for k,v in sys_.FM.items(): PL[k]=folder(v)
for k,v in FM2.items():
    for n in k.split(): PL[n]=folder(v)
for k,v in {'red':'c9584f','orange':'d9824a','yellow':'dcae4c','green':'6fa564','cyan':'5aa39b','blue':'6f9cc0','violet':'8673b8','magenta':'b0658f','grey':'8b8177','black':'4a4541','white':'dcd3c6'}.items(): PL['folder-'+k]=hued(folder(),v)
# ---------- programs
def terminal():
    o=tile(INK,.2,.3)
    o+=s('M13 14l9 8-9 8',A8,7,.14)+s('M13 14l9 8-9 8',lg(f'ffffff {A8}'),3.8)+r(25,27.5,11,3.8,1.3,'000',.4,'translate(0 .8)')+r(25,27.5,11,3.8,1.3,lg('fffdf8 cfc7ba'))
    return o
def settings():
    G=gear(24,22.5,14,10.4,8,.5,4.4); o=tile()
    o+=soft(G,.34,1.4,3)+p(G,lg(SILVER))+s(G,lg(SILVER),1)+p(G,rg('fff@.9 fff@0',.5,.1,.6))
    o+=s(ring(24,22.5,7.6),'000',.7,.1)+s(ring(24,22.5,4.9),lg('000@.3 fff@.5'),.9)+c(24,22.5,4.4,lg('000@.34 000@.04'))
    return o
def files():
    o=tile(BONE,.5,.12)+e(24,35.4,13.5,1.8,rg('000@.3 000@0'))
    return o+g(folder_body(),'translate(7.900 5.300) scale(.67)')
def store():
    B='M14.200 16.500h19.600l1.700 16.600a3 3 0 0 1-3 3.400h-17a3 3 0 0 1-3-3.400z'; o=tile()
    o+=s('M19 20v-4.500a5 5 0 0 1 10 0v4.500',lg(f'{A0} 3a2c20'),2.2)+soft(B,.34,1.4,3)+p(B,lg('ffffff f3eee6 d6cec1'))+p(B,lg('.75:000@0 1:000@.12'))
    o+=c(19,20,1.5,A0,.75)+c(29,20,1.5,A0,.75)+s('M19 20v-2.500M29 20v-2.500',lg('fff ddd'),2.2)
    return o+s('M24 23v7.500M20.300 27.200L24 31l3.700-3.800',lg(f'{A3} {A1}'),2.6)
def editor():
    o=tile(BONE,.5,.12)+''.join(r(10,y,28 if y<33 else 15,1.7,.85,'c9c0b2',.9) for y in (12,17.5,23,28.5,34))
    pen=p('M21 7a3 3 0 0 1 6 0v3h-6z',lg('f4a0a8 d5687a',0,0,1,0))+r(21,10,6,2.6,0,lg('f1eeea bdb7ae 8f8a82',0,0,1,0))+r(21,12.600,2,19.400,0,A8)+r(23,12.600,2,19.400,0,A4)+r(25,12.600,2,19.400,0,A1)
    pen+=p('M21 32h6l-3 7z',lg('f3dcb8 d8b98a',0,0,1,0))+p('M22.700 36l1.300 3 1.300-3z','3a3633')
    P='M21 7a3 3 0 0 1 6 0v25l-3 7-3-7z'
    return o+g(soft(P,.3,1.6,3,'translate(1 0)')+pen+p(P,lg('fff@.3 fff@0')),'rotate(42 24 22.5) translate(0 1)')
def viewer():
    hill1=basin('C9 19 13 17.500 17 20.500S26 27 31 23.500 40 18 45 22.500',*TB); hill2=basin('L3 30C10 26 16 27.500 22 31S36 35 45 29.500',*TB)
    face=p(TILE,lg('7fbfee .5:bfe2f6 .8:f6ecd2'))+c(32.5,14,5.2,rg('fff7d6@.9 fff7d6@0'),.9)+c(32.5,14,3.2,lg('fffdf0 ffe9a6'))+p(hill1,lg(f'{A7} {A3}',0,.3,0,1))+p(hill2,lg(f'{A3} {A0}',0,.3,0,1))
    return tile(('7fbfee f6ecd2',A1+' '+A0),.3,.18,face)
def calculator():
    o=tile(INK,.2,.3)+r(9,8.5,30,8.5,2.6,'000',.5,'translate(0 -.6)')+r(9,8.5,30,8.5,2.6,lg(f'{A8} {A5}'))+r(9,8.5,30,4,2.6,lg('fff@.4 fff@.05'))+r(30.500,11,6,3.6,1,A0,.8)+r(25,11,4,3.6,1,A0,.35)
    for j in range(3):
        for i in range(4):
            x=9+i*7.85; y=20.500+j*6.200; a=i==3
            o+=r(x,y+.9,6.450,5,1.6,'000',.55)+r(x,y,6.450,4.800,1.6,lg(f'{A8} {A3}') if a else lg('faf6ef cfc7ba'))+r(x+.5,y+.3,5.450,1.6,.8,'fff',.35)
    return o
def calendar():
    o=tile(BONE,.5,.12)+p(cap(*TB),lg(f'{A6} {A2}'))+r(3.4,12.600,41.2,.9,0,A0,.55)+r(3.4,13.500,41.2,2.2,0,lg('000@.14 000@0'))+r(17,6.800,14,2.6,1.3,'fff',.9)
    D='M17.500 22.500l3.800-3V35M26 19.700h8.200L28.600 35'
    return o+s(D,'fff',3.2,.9)+g(s(D,lg('55504b 2b2927'),3.2),'translate(0 -.7)')
def screenshot():
    B='M12 17.500V14a3.500 3.500 0 0 1 3.500-3.500H19M29 10.500h3.500A3.500 3.500 0 0 1 36 14v3.500M36 27.500V31a3.500 3.500 0 0 1-3.500 3.500H29M19 34.500h-3.500A3.500 3.500 0 0 1 12 31v-3.500'
    o=tile()+g(s(B,'000',2.6,.22),'translate(0 1)')+s(B,lg(WH),2.6)
    o+=c(24,23.400,6.800,'000',.25)+c(24,22.500,6.800,lg('fff ccc5ba'))+c(24,22.500,5.600,lg('3b3836 141312'))+c(24,22.500,4,rg('7db6e6 24507e 0d1b2e',.5,.5,.5,.4,.3))+e(22.500,20.800,1.5,1,'fff',.75,'rotate(-30 22.5 20.8)')
    return o
def monitor():
    L='M6.500 24.500h7l2.800-7.500 4.200 14.500 4.200-21 4 18.500 2.600-4.500h10.200'
    o=tile(INK,.2,.3)+''.join(r(4,y,40,.6,0,'fff',.07) for y in (12.5,18.5,24.5,30.5,36.5))+''.join(r(x,4,.6,37,0,'fff',.07) for x in (12,18,24,30,36))
    return o+s(L,A8,5,.16)+s(L,lg(f'ffffff {A8}'),2.2)+c(41.2,24.500,1.6,'fff')
def archiver():
    o=tile()+r(18,3.200,12,38.600,0,lg(f'{A1} {A0}'),.5)+r(18,3.200,.8,38.600,0,'000',.22)+r(29.200,3.200,.8,38.600,0,'fff',.28)
    for i in range(5): x=20 if i%2 else 23.500; o+=r(x,5.200+i*3.700,4.500,2.800,.9,'000',.35,'translate(0 .7)')+r(x,5.200+i*3.700,4.500,2.800,.9,lg('ffffff c9c3ba'))
    S='M19.500 23.500h9l1.200 7a1.500 1.500 0 0 1-1.500 1.700h-8.400a1.500 1.500 0 0 1-1.500-1.700z'; PULL='M21 29.500h6a1.500 1.500 0 0 1 1.500 1.500v6.500a2.500 2.500 0 0 1-2.500 2.500h-4a2.500 2.500 0 0 1-2.500-2.500V31a1.500 1.500 0 0 1 1.500-1.500zM22.300 34v3.200h3.400V34z'
    return o+soft(S,.4,1.2,2)+p(S,lg(SILVER))+s('M20 24.100h8','fff',.7,.9)+soft(PULL,.4,1.4,3)+p(PULL,lg('ffffff e4dfd7 b9b3aa'))+s('M21.200 30.100h5.600','fff',.7,.9)
def music():
    N='M19 13.200a1.500 1.500 0 0 1 1.100-1.450l13-3.500A1.500 1.500 0 0 1 35 9.700V28a4.800 4 0 1 1-2.800-3.640V15.100l-10.400 2.800V31.500a4.800 4 0 1 1-2.800-3.640z'
    return tile(('ff9db0','e2506f','8f2443'),.4,.22)+soft(N,.36,1.6,3)+p(N,lg('ffffff ffffff ffdfe4'))
BLUE=('8cc0f4','4a86d6','234c8a'); VIOLET=('b9a3f7','7558d0','42328c'); AMBER=('ffd98a','efa83c','9a6212'); RED=('ff9f92','e25443','8a271d'); ORANGE=('ffbd7a','ea7a32','93430f'); TEAL=('8adccf','33a192','1a5f57'); ROSE=('ff9db0','e2506f','8f2443')
def app(mat,gl,k=1,y=22.5,dark=0):
    """a plate with a raised sign: for programs without a drawing of their own"""
    return tile(mat,.4 if mat is not INK else .2,.22)+glyph(gl,24,y+1.5,k,'000000',.1)+glyph(gl,24,y+.8,k,'000000',.2)+glyph(gl,24,y,k,'3a3633' if dark else 'ffffff')
def player():
    T='M18.500 13.800a1.800 1.800 0 0 1 2.700-1.560l14 8.700a1.800 1.800 0 0 1 0 3.120l-14 8.700a1.800 1.800 0 0 1-2.700-1.560z'
    return tile(VIOLET,.4,.22)+soft(T,.36,1.6,3)+p(T,lg('ffffff f0eaff'))
def camera():
    o=tile(INK,.2,.3)+c(24,23.500,13,'000',.35)+c(24,22.500,13,lg('fbfaf8 a8a29a'))+c(24,22.500,11.400,lg('3b3836 111010'))+s(ring(24,22.500,9.300),'fff',.5,.12)
    return o+c(24,22.500,7.800,rg('8cc4f0 2a5c94 0b1626',.5,.5,.5,.4,.28))+c(24,22.500,3,rg('16263c 05080d'))+e(21,19.300,2.6,1.7,'fff',.75,'rotate(-32 21 19.3)')+c(27.500,26,1,'fff',.3)+c(37.500,9.500,1.5,rg(f'fff {A8} {A2}'))
def clock():
    o=tile(BONE,.5,.12)+c(24,23.200,14.500,'000',.16)+c(24,22.500,14.500,lg('ffffff ebe5db'))+s(ring(24,22.500,14.200),lg(f'{A4} {A1}'),1.6)
    o+=''.join(r(23.300,10.300,1.4,3,.7,'55504b',.8,f'rotate({a} 24 22.5)') for a in range(0,360,90))+''.join(c(24,11.300,.6,'55504b',.5).replace('/>',f' transform="rotate({a} 24 22.5)"/>') for a in range(30,360,30) if a%90)
    return o+s('M24 22.500V14.500',lg('55504b 2b2927'),2)+s('M24 22.500l5.500 3.500',lg('55504b 2b2927'),2)+s('M24 24.500l-4.500-9.500',lg(f'{A2} {A1}'),.9)+c(24,22.500,1.7,lg(f'{A5} {A1}'))+c(24,22.500,.6,'fff')
Z={'utilities-terminal':terminal(),'preferences-system':settings(),'org.kde.dolphin':files(),'plasmadiscover':store(),'kate':editor(),'gwenview':viewer(),'accessories-calculator':calculator(),'org.kde.merkuro.calendar':calendar(),'spectacle':screenshot(),'utilities-system-monitor':monitor(),'ark':archiver(),'elisa':music(),
 'org.kde.haruna':player(),'kamoso':camera(),'ktimer':clock(),'help-browser':app(BLUE,'q'),'internet-mail':app(BLUE,'letters'),'knotes':app(AMBER,'note'),'evince':app(RED,'book'),'konversation':app(TEAL,'say'),'ktorrent':app(ACC,'down'),'akregator':app(ORANGE,'rss'),'kleopatra':app(AMBER,'key'),
 'org.kde.kinfocenter':app(INK,'chip'),'kcharselect':app(BONE,'A',1,22.5,1),'org.kde.kmines':app(ACC,'game'),'baloo':app(ACC,'mag'),'org.kde.kweather':app(BLUE,'cloud'),'partitionmanager':app(ACC,'drive'),'kolourpaint':app(ORANGE,'pen'),'org.kde.skanpage':app(TEAL,'print'),'map-globe':app(BLUE,'globe')}
ALSO={'utilities-terminal':['org.gnome.Terminal'],'preferences-system':['org.gnome.Settings','avela-settings'],'org.kde.dolphin':['org.gnome.Nautilus'],'kate':['kwrite','org.gnome.TextEditor'],'gwenview':['org.gnome.Loupe','com.interversehq.qView'],'accessories-calculator':['org.gnome.Calculator'],'org.kde.merkuro.calendar':['office-calendar'],
 'utilities-system-monitor':['ksysguardd'],'ark':['utilities-file-archiver'],'org.kde.haruna':['mpv']}
# ---------- file types
PAGE='M12 3h18l9 9v30a3 3 0 0 1-3 3H12a3 3 0 0 1-3-3V6a3 3 0 0 1 3-3z'
def page(dark=0):
    o=ground(24,45.3,14,1.9,.42)+p(PAGE,'000',.16,'translate(0 .7)')+s(PAGE,'000',.9,.2)
    o+=(p(PAGE,lg('4d4946 2c2a28')) if dark else p(PAGE,PAPER)+p(PAGE,lg('fff@.8 .7:fff@.25 1:fff@0')))+glow(PAGE,.5 if not dark else .16,.2,0,.7)+p(PAGE,lg('.8:000@0 1:000@.08'))
    o+=p('M29.200 3.800L38.600 13.200l1.400 3.300-11-1.500z','000',.13)+p('M30 3l9 9h-6a3 3 0 0 1-3-3z',lg(f'ffffff {FOLD}',0,1,1,0) if not dark else lg('8b8782 5b5855',0,1,1,0))+s('M30.400 3.600V9a2.600 2.600 0 0 0 2.600 2.600h5.400','fff',.6,.55)
    return o+s('M12 3.400h17.600','fff',.7,.9 if not dark else .3)
def rules(y=17,n=5,head=1):
    o=r(13,y,11,2.4,1.2,lg(f'{A4} {A2}')) if head else ''
    return o+''.join(r(13,y+(5 if head else 0)+i*4.600,22-(8 if i==n-1 else 0),2,1,RULE,.8) for i in range(n))
def chip(c1,c2,gl,k=.58,y=29,size=19,c3='ffffff'):
    """a small glossy plate on the page with the sign of the type"""
    x=24-size/2; y0=y-size/2; d=cushion(x,y0,x+size,y0+size,5,.3)
    return soft(d,.3,1.2,2)+p(d,lg(f'{c1} {c2}'))+glow(d,.4)+rim(cushion(x+.4,y0+.4,x+size-.4,y0+size-.4,4.6,.3),.6,.6,0,.5)+glyph(gl,24,y+.6,k,'000000',.2)+glyph(gl,24,y,k,c3)
def m_text(): return page()+rules(16.5,5)
def m_picture():
    o=page()+r(12.500,17.500,23,19.500,2.5,'000',.2,'translate(0 .7)')+r(12.500,17.500,23,19.500,2.5,lg('7fbfee .6:bfe2f6 1:f6ecd2'))+c(29.500,23,3.6,rg('fff7d6@.9 fff7d6@0'))+c(29.500,23,2.1,'fffbe6')
    o+=p('M12.500 31.500c3.500-4 6.500-4 9.500-1.500s6 3 8.500 1 3.500-2.500 5-2v5.500a2.500 2.500 0 0 1-2.500 2.500H15a2.500 2.500 0 0 1-2.500-2.500z',lg(f'{A7} {A2}'))+p('M12.500 35c4-2.500 8-2 11.500 0s8 1.500 11.500-1v.5a2.500 2.500 0 0 1-2.500 2.500H15a2.500 2.500 0 0 1-2.500-2.500z',lg(f'{A2} {A0}'))
    return o+r(12.500,17.500,23,9,2.5,lg('fff@.3 fff@0'))
def m_audio():
    N='M19 13.200a1.500 1.500 0 0 1 1.100-1.450l13-3.500A1.500 1.500 0 0 1 35 9.700V28a4.800 4 0 1 1-2.800-3.640V15.100l-10.400 2.800V31.500a4.800 4 0 1 1-2.800-3.640z'; t='translate(11.200 17.300) scale(.5)'
    o=page()+c(24,29.8,10,'000',.2)+c(24,29,10,lg('ff9db0 e2506f'))+c(24,29,10,rg('fff@.45 fff@0',.4,.1,.7))+s(ring(24,29,9.6),lg('fff@.6 fff@0'),.6)
    return o+p(N,'000',.25,'translate(0 .8) '+t)+p(N,'fff',1,t)
def m_video():
    d=cushion(12.5,19,35.5,38,4.5,.3)
    o=page()+soft(d,.3,1.2,2)+p(d,lg('b49cf5 6f52cc'))+glow(d,.4)+rim(cushion(12.9,19.4,35.1,37.6,4.1,.3),.6,.6,0,.5)
    T='M21 24.200a1 1 0 0 1 1.500-.860l7.200 4.300a1 1 0 0 1 0 1.720l-7.200 4.300A1 1 0 0 1 21 32.800z'
    return o+p(T,'000',.22,'translate(0 .8)')+p(T,lg('fff ece6ff'))
def m_pdf():
    o=page()+rules(15.5,2,0)+p('M6 25.500h3v13.500z','7d231c')+p('M6 25.500h29a1.500 1.500 0 0 1 1.500 1.500v8a1.500 1.500 0 0 1-1.500 1.500H6z','000',.2,'translate(0 .8)')+p('M6 25.500h29a1.500 1.500 0 0 1 1.500 1.500v8a1.500 1.500 0 0 1-1.500 1.500H6z',lg('f47a6b d2453a'))+r(6,25.500,30.500,4,1.2,lg('fff@.35 fff@0'))
    return o+s('M11 34.500v-6h2.300a1.900 1.900 0 0 1 0 3.800H11M18.500 28.500v6h1.500a3 3 0 0 0 0-6zM27 34.500v-6h4M27 31.500h3','fff',1.7)+rules(41,1,0).replace('width="14"','width="12"')
def m_archive():
    o=page()+r(20.500,3.500,7,24,0,lg(f'{A4} {A2}'),.5)
    for i in range(7): o+=r(21.3 if i%2 else 24,5+i*3.100,2.7,2.1,.6,lg('8b8782 5b5855'))
    S='M20.500 26.500h7l1 7.500a2.500 2.500 0 0 1-2.500 2.800h-4a2.500 2.500 0 0 1-2.500-2.800zM22.300 31v3h3.400v-3z'
    return o+soft(S,.3,1.2,2)+p(S,lg(SILVER))+s('M21 27h6','fff',.7,.8)+''.join(r(13,y,5,2,1,RULE,.6)+r(30,y,5,2,1,RULE,.6) for y in (39,))
def m_code():
    o=page()+s('M19.500 20.500L14 26.500l5.500 6M28.500 20.500l5.500 6-5.500 6',lg('58b5aa 2f8177'),2.7)+s('M26 18.500l-4 16',lg(f'{A3} {A1}'),2.5)
    return o+r(13,38,9,2,1,RULE,.7)+r(24,38,6,2,1,RULE,.45)
def m_sheet():
    o=page()+r(12.500,17,23,21.500,2.2,'000',.18,'translate(0 .7)')+r(12.500,17,23,21.500,2.2,'ffffff')+p('M12.500 19.200a2.200 2.200 0 0 1 2.200-2.200h18.600a2.200 2.200 0 0 1 2.200 2.200v3.300h-23z',lg('7fcf86 3f9a4b'))+r(12.500,22.500,7,16,0,'3f9a4b',.16)
    o+=''.join(r(12.500,y,23,.7,0,'2f6e3a',.3) for y in (22.500,27.800,33.100))+''.join(r(x,17,.7,21.500,0,'2f6e3a',.3) for x in (19.500,27.500))
    return o+s('M14.500 19.800h3.500M21.500 19.800h4.500M29.500 19.800h4','fff',1.3,.9)
def m_slides():
    d=cushion(12.5,17,35.500,33.500,3,.2)
    o=page()+s('M24 33v3.500M24 36.500l-5 5M24 36.500l5 5',lg('8b8782 5b5855'),1.5)+soft(d,.3,1.2,2)+p(d,lg('ffb46b e2702c'))+glow(d,.4)+rim(cushion(12.9,17.4,35.100,33.100,2.6,.2),.6,.6,0,.5)
    return o+p('M19.500 20.500a5 5 0 1 0 5 5h-5z','fff',.95)+p('M21 19v5h5a5 5 0 0 0-5-5z','fff',.6)+r(28,21,5,1.8,.9,'fff',.9)+r(28,24.500,5,1.8,.9,'fff',.7)+r(28,28,3.5,1.8,.9,'fff',.7)
def disc(cx,cy,rad):
    o=c(cx,cy+.9,rad,'000',.25)+c(cx,cy,rad,lg('fdfcfa c9c5be'))
    for a,col in ((20,'ff7a9a'),(80,'ffd35c'),(140,'6fe0a4'),(200,'5cc1ff'),(260,'a78bfa'),(320,'ff9d5c')):
        a0,a1=math.radians(a-16),math.radians(a+16); x0,y0,x1,y1=cx+rad*math.sin(a0),cy-rad*math.cos(a0),cx+rad*math.sin(a1),cy-rad*math.cos(a1)
        o+=p(f'M{f(cx)} {f(cy)}L{f(x0)} {f(y0)}A{f(rad)} {f(rad)} 0 0 1 {f(x1)} {f(y1)}z',col,.34)
    o+=c(cx,cy,rad,rg('fff@0 .55:fff@0 .8:fff@.35 1:fff@.1'))+s(ring(cx,cy,rad-.3),'fff',.6,.8)+c(cx,cy,rad*.36,lg('f7f5f1 d6d1c9'))+s(ring(cx,cy,rad*.36),'000',.5,.18)+c(cx,cy,rad*.15,lg('3a3836 6b6763'))
    return o
def m_disc(): return page()+rules(15.500,1,0)+disc(24,31,11)
def m_script(): return page(1)+s('M14.500 21l6.500 6-6.500 6',A8,5.5,.16)+s('M14.500 21l6.500 6-6.500 6',lg(f'ffffff {A8}'),2.9)+r(23.500,31,9.500,2.9,1,lg('fffdf8 cfc7ba'))
FAM=set((A0,A1,A2,A3,A4,A5,A6,A7,A8,'ad8a65','86694d','ba9976','b08b63','c3a788','c0a281',PAPER,FOLD,RULE,RULE2))
def lit(part):
    """the flat sign of a type in two tones, lighter above; accent and paper colours stay as they are, the engine paints them"""
    def one(m):
        h=m[2][1:]
        if h in FAM: return m[0]
        v=[int(h[i:i+2],16) for i in (0,2,4)]; up='%02x%02x%02x'%tuple(min(255,round(x+(255-x)*.22)) for x in v); dn='%02x%02x%02x'%tuple(round(x*.84) for x in v)
        return f'{m[1]}="{lg(up+" "+dn,0,2,0,22,1)}"'
    return re.sub(r'(fill|stroke)="(#[0-9a-f]{6})"',one,part)
def m_from(old):
    """the matte drawing of a type, taken over: its sign and its label on the glossy page"""
    m=re.match(r'(<path [^>]*/>){2}(.*?)(?:<rect x="4" y="29" width="31" height="13" rx="3" fill="#([0-9a-f]{6})"/><text [^>]*>([^<]*)</text>)?$',old,re.S)
    if not m: return None
    o=page('4a4541' in old[:140])+g(re.sub(r'(fill|stroke)="#[0-9a-f]{6}"',r'\1="#000"',m[2]),'translate(0 .7)',.14)+lit(m[2])
    if m[3]:
        v=[int(m[3][i:i+2],16) for i in (0,2,4)]; up='%02x%02x%02x'%tuple(min(255,round(x+(255-x)*.25)) for x in v); dn='%02x%02x%02x'%tuple(round(x*.82) for x in v); d=cushion(5,29,36,42,3.6,.25)
        o+=soft(d,.3,1.2,2)+p(d,lg(up+' '+dn))+glow(d,.35)+rim(cushion(5.4,29.4,35.6,41.6,3.2,.25),.6,.6,0,.5)
        o+=f'<text x="20.500" y="39.200" font-family="Noto Sans" font-weight="700" font-size="9" text-anchor="middle" fill="#000" opacity=".25">{m[4]}</text><text x="20.500" y="38.700" font-family="Noto Sans" font-weight="700" font-size="9" text-anchor="middle" fill="#fff">{m[4]}</text>'
    return o
MI={'text-plain':m_text(),'image-x-generic':m_picture(),'audio-x-generic':m_audio(),'video-x-generic':m_video(),'application-pdf':m_pdf(),'package-x-generic':m_archive(),'text-xml':m_code(),'text-x-script':m_script(),'x-office-spreadsheet':m_sheet(),'x-office-presentation':m_slides(),'application-x-cd-image':m_disc(),'unknown':page()}
# ---------- devices
def computer():
    o=ground(24,44.6,13,2.2,.5)+p('M20 33h8l1.500 7.500h-11z',lg('c9c4bc 8f8a82 d9d4cc',0,0,1,0))+p('M20 33h8l.5 2.500h-9z','000',.3)+r(13.500,40,21,3.200,1.6,lg(SILVER))+r(14.500,40.200,19,.7,.35,'fff',.8)
    o+=r(3,5.500,42,29,3.6,lg('5a5653 2b2927'))+s('M6 6h36','fff',.7,.3)+r(4.800,7.300,38.400,23.400,2,lg(f'{A8} {A5} {A1}',0,0,1,1))
    o+=p('M4.800 24c6-4.500 11-4.500 16-1.500s11 3.500 15.500.5l6.900-3.500v9.200a2 2 0 0 1-2 2H6.800a2 2 0 0 1-2-2z',lg(f'{A2} {A0}'),.75)+r(4.800,7.300,38.400,2.2,1,'000',.28)+r(16.500,26.600,15,2.8,1.4,'fff',.4)
    o+=p('M4.800 9.300a2 2 0 0 1 2-2h30.400L21 30.700H6.800a2 2 0 0 1-2-2z',lg('fff@.26 fff@.02',0,0,1,1))
    return o+c(24,32.600,.7,A8)
def harddisk():
    B=cushion(6,6,42,40,6,.3); o=ground(24,44.6,17,2.4,.5)+p(B,lg('8f8a82 5b5855'),1,'translate(0 2.5)')+p(B,lg('f4f2ee d6d1c9 b4aea5'))+glow(B,.5)+rim(cushion(6.4,6.4,41.6,39.6,5.6,.3),.9,.7,0,.4)
    o+=c(24,21.800,12.400,'000',.2)+c(24,21,12.400,lg('fdfcfb c2bdb5'))+c(24,21,12.400,lg('fff@0 .3:fff@.9 .5:fff@0 .7:000@.12 1:fff@0',0,0,1,1))+s(ring(24,21,12.1),'000',.6,.16)+s(ring(24,21,8),'000',.4,.1)
    o+=c(24,21,4,lg('d9d4cc 8f8a82'))+c(24,21,1.6,lg('5b5855 2b2927'))+s(ring(24,21,4),'fff',.5,.7)
    A='M35.500 33.500a2.800 2.800 0 1 1 2.300 2.200L26.500 24.800l1.600-2z'
    o+=soft(A,.3,1,2)+p(A,lg('a8a39b 6b6763'))+c(37.200,33.200,1.2,'efece7')
    return o+c(10.800,35.800,1.3,rg(f'fff {A8} {A2}'))+c(10.800,35.800,2.4,A8,.25)+''.join(c(x,y,.8,'000',.25) for x,y in ((9.5,9.5),(38.5,9.5),(38.5,36.5)))
def usb():
    B=cushion(13.5,14,34.5,43.500,5.5,.3); o=ground(24,45,10.5,1.9,.5)
    o+=r(17,2.500,14,13,1.6,lg('fbfaf8 cfcac2 8f8a82',0,0,1,0))+r(17,2.500,14,13,1.6,lg('fff@.5 fff@0 000@.2'))+r(19.500,6,3.4,3.4,.5,lg('2b2927 5b5855'))+r(25.100,6,3.4,3.4,.5,lg('2b2927 5b5855'))
    o+=p(B,lg(f'{A8} {A5} {A2}'))+p(B,lg('000@.25 .2:000@0 .8:000@0 1:000@.28',0,0,1,0))+glow(B,.45)+rim(cushion(13.9,14.4,34.1,43.1,5.1,.3),.7,.7,0,.3)+r(13.800,15.200,20.400,1.6,.8,'000',.16)
    o+=r(21.500,19.500,5,1.8,.9,rg(f'fff {A8}'))+r(20.500,19,7,2.8,1.4,A8,.3)+s(ring(24,37.500,2.3),lg('000@.4 fff@.5'),1)+c(24,37.500,1.8,'000',.4)
    return o+r(16,22,1.6,14,.8,'fff',.3)
def globe():
    o=ground(24,44.8,13,2.4,.5)+c(24,23,19.500,rg(f'{A8} .55:{A4} .85:{A1} 1:{A0}',.5,.5,.62,.36,.26))
    L='M24 4v38M24 4c-11 7-11 31 0 38M24 4c11 7 11 31 0 38M7.300 14.500q16.700 4 33.400 0M5 23.600q19 4.500 38 0M7.800 32.700q16.200 4 32.400 0'
    o+=s(L,'000',1.2,.12)+g(s(L,'fff',1.1,.6),'translate(0 -.5)')+c(24,23,19.500,rg('000@0 .78:000@0 1:000@.3'))+e(17,12.500,8.500,5,rg('fff@.75 fff@0'),1,'rotate(-32 17 12.5)')
    return o+s(ring(24,23,19.200),lg('fff@.6 fff@0'),.6)
def wall(x,y,w,h,rx):
    """a lit screen showing the wallpaper"""
    o=r(x,y,w,h,rx,lg(f'{A8} {A5} {A1}',0,0,1,1))
    o+=p(f'M{f(x)} {f(y+h*.66)}c{f(w*.16)} {f(-h*.2)} {f(w*.3)} {f(-h*.2)} {f(w*.44)} {f(-h*.06)}s{f(w*.3)} {f(h*.14)} {f(w*.42)} {f(h*.02)}l{f(w*.14)} {f(-h*.12)}V{f(y+h-rx)}a{f(rx)} {f(rx)} 0 0 1 {f(-rx)} {f(rx)}H{f(x+rx)}a{f(rx)} {f(rx)} 0 0 1 {f(-rx)} {f(-rx)}z',lg(f'{A2} {A0}'),.75)
    return o+p(f'M{f(x)} {f(y+rx)}a{f(rx)} {f(rx)} 0 0 1 {f(rx)} {f(-rx)}H{f(x+w*.82)}L{f(x+w*.4)} {f(y+h)}H{f(x+rx)}a{f(rx)} {f(rx)} 0 0 1 {f(-rx)} {f(-rx)}z',lg('fff@.26 fff@.02',0,0,1,1))
def laptop():
    o=ground(24,43.6,20,2.2,.5)+r(6.500,7,35,26.500,3,lg('5a5653 2b2927'))+s('M9 7.500h30','fff',.7,.3)+wall(8.200,8.700,31.600,22.300,1.6)
    o+=p('M2 35a1.500 1.500 0 0 1 1.500-1.500h41A1.500 1.500 0 0 1 46 35v1.500a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4z',lg(SILVER))+r(2.500,33.800,43,.8,.4,'fff',.9)+r(19.500,33.500,9,2,1,lg('8f8a82 c9c4bc'))
    return o+p('M2 36.500a4 4 0 0 0 4 4h36a4 4 0 0 0 4-4z','000',.14)
def slab(dark=0):
    B=cushion(6,6,42,40,6,.3); return ground(24,44.6,17,2.4,.5)+p(B,lg('8f8a82 5b5855') if not dark else lg('2b2927 111'),1,'translate(0 2.5)')+p(B,lg('f4f2ee d6d1c9 b4aea5') if not dark else lg('5a5653 3a3836 2b2927'))+glow(B,.5 if not dark else .2)+rim(cushion(6.4,6.4,41.6,39.6,5.6,.3),.9 if not dark else .5,.7,0,.4)
def ssd():
    o=slab(1)+r(10.500,11,27,15,2.5,'000',.3,'translate(0 .7)')+r(10.500,11,27,15,2.5,lg(f'{A8} {A3}'))+r(10.500,11,27,6,2.5,lg('fff@.35 fff@0'))+r(13.500,14.500,12,2.4,1.2,'fff',.85)+r(13.500,19.500,7,2,1,'fff',.5)
    return o+''.join(r(11+i*3.800,33,2.4,5.200,.6,lg('ffe6a3 d09a36')) for i in range(7))+c(35.200,30,1.2,rg(f'fff {A8} {A2}'))
def external():
    B=cushion(3,12,45,36,5.5,.3); o=ground(24,41.8,19,2.4,.5)+p(B,lg('8f8a82 5b5855'),1,'translate(0 3)')+p(B,lg('f4f2ee d6d1c9 b4aea5'))+glow(B,.5)+rim(cushion(3.4,12.4,44.6,35.6,5.1,.3),.9,.7,0,.4)
    return o+r(7,29.500,34,1,.5,'000',.16)+r(7,30.500,34,.7,.35,'fff',.7)+c(39.500,24,1.3,rg(f'fff {A8} {A2}'))+c(39.500,24,2.5,A8,.25)+r(8,17.500,13,2.4,1.2,'000',.14)+r(8,22,8,2,1,'000',.1)
def handheld(x,y,w,h,rx):
    o=ground(24,45,w/2,1.9,.5)+r(x,y,w,h,rx,lg('5a5653 2b2927 1b1a19'))+r(x+.4,y+.4,w-.8,h-.8,rx-.4,'none').replace('fill="none"',f'fill="none" stroke="{lg("fff@.45 fff@0",0,0,0,.4)}" stroke-width=".7"')
    return o+wall(x+1.6,y+1.6,w-3.2,h-3.2,rx-1.4)+r(24-2.5,y+2.600,5,1.3,.65,'000',.55)
DV={'computer':computer(),'video-display':computer(),'computer-laptop':laptop(),'drive-harddisk':harddisk(),'drive-harddisk-solidstate':ssd(),'drive-removable-media':external(),'drive-removable-media-usb':usb(),'drive-removable-media-usb-pendrive':usb(),'media-optical':ground(24,45.2,14,1.9,.45)+disc(24,23.500,20),'media-optical-blu-ray':ground(24,45.2,14,1.9,.45)+disc(24,23.500,20),'phone':handheld(13,3,22,41.500,4.6),'tablet':handheld(7,4,34,40,4.2),'network-workgroup':globe()}
# ---------- names: every name that shares a matte drawing with one of ours gets ours
def _al(d,a):
    q=dict(d)
    for k,v in a.items():
        if k in d: q.update({x:d[k] for x in v if not x.endswith('-x') and x not in q})
    return q
OLD={'places':{**_al(sys_.PL,sys_.PLA),**c2.P2},'mimes':{**sys_.M,**c2.M2},'devices':{**c2.D2,**_al(sys_.D,sys_.DA)},'apps':{**c2.Z,**_al(apps.A,apps.ALIAS)},'preferences':{**c2.S2,**_al(pref.X,pref.XA)}}
SETS={d:{} for d in OLD}
def put(n,body,d):
    names=[n]+[x for x in apps.ALIAS.get(n,[]) if not x.endswith('-x')]; hit=0
    for k,q in OLD.items():
        if n in q: names+=[x for x,v in q.items() if v==q[n]]; d=k; hit=1
    for x in names:
        if x not in SETS[d]: SETS[d][x]=body
for k,v in OLD['mimes'].items():           # first the hand-drawn types, then every other one from its matte sign
    if k in MI: put(k,MI[k],'mimes')
for k,v in OLD['mimes'].items():
    if k not in SETS['mimes']:
        b=m_from(v)
        if b: put(k,b,'mimes')
for d,q in (('places',PL),('devices',DV),('apps',Z)):
    for k,v in q.items(): put(k,v,d)
for k,more in ALSO.items():
    for n in more: put(n,Z[k],'apps')
SETS={d:{k:done(v) for k,v in q.items()} for d,q in SETS.items() if q}
