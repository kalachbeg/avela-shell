"""Signs of the bar, the control panel and the tray. Two grids, each placed by hand: 22 px with the line (1.8) on whole numbers,
16 px with the line (1.4) on halves, so that both are sharp on a plain screen. 18 and 20 px come from these two without scaling."""
from lib import *
from fit16 import fit
import math
K='currentColor'; F=.38
N={}; S={}                    # the drawing for 22 px by name; for 16 px by the large drawing, where fitting it is not good enough
def n(names,b,s=None,sym=1):
    if s: S[b]=s
    for x in names.split():
        N[x]=b
        if sym: N[x+'-symbolic']=b
g=lambda *v: ' '.join(f'{q:.2f}'.rstrip('0').rstrip('.') for q in v)
l=lambda d,a=1,w=1.8: L(d,K,w,a); m=lambda d,a=1,w=1.4: L(d,K,w,a)
f=lambda d,a=.2: P(d,K,a)
s=lambda d,a=1: f(d,.2*a)+l(d,a); z=lambda d,a=1: f(d,.2*a)+m(d,a)      # closed shape: line and soft fill, large and small
def bx(x,y,w,h,r):
    """a box with round corners, as a path"""
    e=lambda c,v: c+g(v) if v else ''
    return f'M{g(x+r,y)}{e("h",w-2*r)}a{r} {r} 0 0 1 {r} {r}{e("v",h-2*r)}a{r} {r} 0 0 1-{r} {r}{e("h",2*r-w)}a{r} {r} 0 0 1-{r}-{r}{e("v",2*r-h)}a{r} {r} 0 0 1 {r}-{r}z'
def poly(p,r):
    """a closed shape through the points p, its corners rounded by r"""
    o=''
    for i,(x,y) in enumerate(p):
        def to(q): d=math.hypot(q[0]-x,q[1]-y); k=min(r,d/2)/d; return x+(q[0]-x)*k,y+(q[1]-y)*k
        o+=('L' if o else 'M')+g(*to(p[i-1]))+'Q'+g(x,y,*to(p[(i+1)%len(p)]))
    return o+'z'
def cut(b,d,w,a=1):
    """b with the line d taken out of it, w wide, and faded to a: Qt knows masks, clip paths it leaves out"""
    return f'<mask id="c" maskUnits="userSpaceOnUse" x="-1" y="-1" width="24" height="24"><rect x="-1" y="-1" width="24" height="24" fill="#fff"/><path d="{d}" fill="#000" stroke="#000" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"/></mask><g mask="url(#c)"{o(a)}>{b}</g>'
# ---------- things with a battery of their own
def pen(x,y,n,h,t):
    """a pen from its tip up to the right: n long, h half as wide, the nib t long"""
    u=math.sqrt(.5); a=(x+t*u-h*u,y-t*u-h*u); b=(x+t*u+h*u,y-t*u+h*u); c=(x+n*u-h*u,y-n*u-h*u); e=(x+n*u+h*u,y-n*u+h*u)
    return f'M{g(x,y)}L{g(*a)}L{g(*c)}A{h} {h} 0 0 1 {g(*e)}L{g(*b)}z',f'M{g(*a)}L{g(*b)}'
PN,PM=pen(3.5,18.5,20,1.9,4.5),pen(2.5,13.5,14.5,1.5,3.4)
n('avela-charge-mouse',s(bx(6,2,10,18,5))+l('M11 6v3.5'),z(bx(4.5,1.5,8,13,4))+m('M8.5 4.5v2.5'))
n('avela-charge-keyboard',s(bx(2,5,18,12,2.5))+l('M8 14h6'+''.join(f'M{x} {y}h.01' for y in(8,11) for x in(5,8,11,14,17))),z(bx(1.5,4.5,13,8,2))+''.join(R(x,y,1,1,0,K) for y in(6,8) for x in(3,6,9,12))+R(5,10,6,1,0,K))
HS=l('M3 15v-5a8 8 0 0 1 16 0v5')+s(bx(3,10,4,6,1.5))+s(bx(15,10,4,6,1.5)); HM=m('M2.5 10.5V7a5.5 5.5 0 0 1 11 0v3.5')+z(bx(2.5,7.5,3,4,1))+z(bx(10.5,7.5,3,4,1))
n('avela-charge-headphones',HS,HM); n('avela-charge-headset',HS+l('M19 15v1.5a2.5 2.5 0 0 1-2.5 2.5H13')+R(10.5,17.8,3,2.4,1.2,K),HM+m('M13.5 10.5v1a2 2 0 0 1-2 2H9.5')+C(8.5,13.5,1.5,K))
n('avela-charge-gamepad',s('M7 6h8a5 5 0 0 1 5 5v3.5a2.5 2.5 0 0 1-4.6 1.4L14 14H8l-1.4 1.9A2.5 2.5 0 0 1 2 14.5V11a5 5 0 0 1 5-5z')+l('M7 9v4M5 11h4')+C(14,12,1.1,K)+C(17,10,1.1,K),
  z('M5 4.5h6a3.5 3.5 0 0 1 3.5 3.5v2.7a1.8 1.8 0 0 1-3.3 1L10 10.5H6l-1.2 1.2A1.8 1.8 0 0 1 1.5 10.7V8A3.5 3.5 0 0 1 5 4.5z')+m('M5.5 6v3M4 7.5h3')+C(10,9,1,K)+C(12,7,1,K))
n('avela-charge-pen',s(PN[0])+l(PN[1]),z(PM[0])+m(PM[1]))
n('avela-charge-touchpad',s(bx(3,4,16,14,2.5))+l('M3 14h16M11 14v4'),z(bx(2.5,3.5,12,10,2))+m('M2.5 10.5h12M8.5 10.5v3'))
n('avela-charge-speaker',s(bx(5,2,12,18,2.5))+s('M11 10a3 3 0 1 0 .01 0z')+C(11,6,1.2,K),z(bx(3.5,1.5,9,13,2))+z('M8 7.5a2.5 2.5 0 1 0 .01 0z')+C(8,5,1,K))
n('avela-charge-bolt',P(poly([(13,2),(5.5,12.5),(10,12.5),(8.5,20),(16.5,9.5),(11.5,9.5)],1),K),P(poly([(9.5,1),(4,9),(7.5,9),(6,15),(12,7),(8.5,7)],.8),K))
# while charging the bolt stands at the end of the battery with air around it; the level moves in whole pixels
BO,BS=poly([(17.5,2),(12.5,11),(16,11),(14.5,20),(20.5,9.5),(17,9.5)],.9),poly([(12.5,1),(8.5,8.5),(11.5,8.5),(10.5,15),(15,7),(12,7)],.7)
def bat(p,ch=0,small=0):
    if small: w=round(8*p/100); b=z(bx(1.5,4.5,11,7,2))+(R(3,6,w,4,.5,K) if w else ''); e=R(14,6,1.2,4,.6,K)
    else: w=round(11*p/100); b=s(bx(2,6,15,10,3))+(R(4,8,w,6,min(1,w/2),K) if w else ''); e=R(19,9,1.4,4,.7,K)
    return cut(b,BS if small else BO,2 if small else 2.6)+P(BS if small else BO,K) if ch else b+e
for p in range(0,101,10):
    n(f'avela-charge-level-{p}',bat(p),bat(p,0,1)); n(f'avela-charge-level-{p}-charging',bat(p,1),bat(p,1,1))
    for t in('','-profile-balanced','-profile-performance','-profile-powersave'): n(f'battery-{p:03}{t}',bat(p)); n(f'battery-{p:03}-charging{t}',bat(p,1))
for nm,p in(('full',100),('good',70),('low',20),('caution',10),('empty',0)): n('battery-'+nm,bat(p)); n(f'battery-{nm}-charging',bat(p,1))
n('battery-full-charged',bat(100,1)); N['battery-symbolic']=bat(100)
# ---------- the rest: every sign is a pair, large and small
def j(*p): return ''.join(x[0] for x in p),''.join(x[1] for x in p)
def two(names,p,sym=1): n(names,p[0],p[1],sym)
SL,SM='M4 4l14 14','M2.5 2.5l11 11'
def off(p):
    """switched off: fainter, and a line through it with air on both sides"""
    return cut(p[0],SL,4.6,.5)+l(SL),cut(p[1],SM,3.4,.5)+m(SM)
def gone(b):
    """the same for one large drawing; its small one is fitted first"""
    o=cut(b,SL,4.6,.5)+l(SL); S[o]=cut(S.get(b) or fit(b),SM,3.4,.5)+m(SM); return o
def mark(p,a,b,wa,wb):
    """a small sign in a corner of p, the pair (a, b) drawn into the room that the lines wa and wb clear for it"""
    return cut(p[0],*wa)+a,cut(p[1],*wb)+b
news=lambda p: mark(p,C(17,5,3,K),C(12.5,3.5,2.5,K),('M17 5h.01',8.6),('M12.5 3.5h.01',7))      # something waits: a dot
# sound
SPK=s('M3 8h3.5l4.5-4v14l-4.5-4H3z'),z('M2.5 5.5H5l3.5-3v11L5 10.5H2.5z')
w1=lambda a=1: (l('M13.83 7.79a5 5 0 0 1 0 6.42',a),m('M10.68 5.75a3.5 3.5 0 0 1 0 4.5',a)); w2=lambda a=1: (l('M16.89 5.21a9 9 0 0 1 0 11.58',a),m('M12.98 3.82a6.5 6.5 0 0 1 0 8.36',a))
two('audio-volume-muted audio-off player-volume-muted',j(SPK,(l('M14.5 8.5l5 5M19.5 8.5l-5 5'),m('M11 6l4 4M15 6l-4 4')))); two('audio-volume-low',j(SPK,w1(F),w2(F))); two('audio-volume-medium audio-ready',j(SPK,w1(),w2(F)))
two('audio-volume-high audio-on audio-volume-high-warning audio-volume-high-danger player-volume',j(SPK,w1(),w2()))
MIC=s(bx(8,2,6,11,3))+l('M5 10a6 6 0 0 0 12 0M11 16v4'),z(bx(5.5,1.5,6,8,3))+m('M3.5 7.5a5 5 0 0 0 10 0M8.5 12.5v2')
two('microphone-sensitivity-muted audio-input-microphone-muted microphone-disabled mic-off',off(MIC)); two('microphone-sensitivity-low microphone-sensitivity-medium microphone-sensitivity-high audio-input-microphone-low audio-input-microphone-medium audio-input-microphone-high mic-on mic-ready',MIC); N['audio-input-microphone-symbolic']=MIC[0]
# network
def wf(k):
    a=lambda i:1 if i<k else F
    return C(11,17,1.8,K,a(0))+l('M6.99 12.54a6 6 0 0 1 8.02 0',a(1))+l('M2.97 8.08a12 12 0 0 1 16.06 0',a(2)),C(8,13,1.3,K,a(0))+m('M4.99 9.66a4.5 4.5 0 0 1 6.02 0',a(1))+m('M2.31 6.68a8.5 8.5 0 0 1 11.38 0',a(2))
PAD=R(14,15,6,5,1.2,K)+l('M15.5 15v-1.5a1.5 1.5 0 0 1 3 0V15',1,1.3),R(10,11,5,4,1,K)+m('M11.5 11v-1a1 1 0 0 1 2 0v1',1,1)
lock=lambda p: mark(p,*PAD,('M14 13h6v7h-6z',2.2),('M10 9.5h5v5.5h-5z',1.6))
WARN=R(17,11,2,5,1,K)+C(18,18.5,1.2,K),R(12,8,2,4,1,K)+R(12,13,2,2,1,K)
warn=lambda p: mark(p,*WARN,('M18 12v6.5',5),('M13 9v5',4.4))
for q,k in((0,0),(20,1),(25,1),(40,2),(50,2),(60,2),(75,3),(80,3),(100,3)):
    q='00' if q==0 else str(q); two(f'network-wireless-connected-{q} network-wireless-{q}',wf(k)); two(f'network-wireless-connected-{q}-locked network-wireless-{q}-locked',lock(wf(k))); two(f'network-wireless-{q}-limited network-wireless-connected-{q}-limited',warn(wf(k)))
two('network-wireless-signal-excellent network-wireless-signal-good network-wireless-on network-wireless-connected',wf(3)); N['network-wireless-symbolic']=N['network-wireless-hotspot-symbolic']=wf(3)[0]; two('network-wireless-signal-ok',wf(2)); two('network-wireless-signal-weak',wf(1)); two('network-wireless-signal-none network-wireless-available network-wireless-acquiring network-wireless-encrypted',wf(0))
two('network-wireless-disconnected network-wireless-off network-wireless-disabled network-wireless-offline',off(wf(3)))
def lan(a=1): return s(bx(7,2,8,5,1.5))+s(bx(2,15,6,5,1.5),a)+s(bx(14,15,6,5,1.5),a)+l('M11 7v4')+l('M5 15v-4h12v4',a),z(bx(5.5,1.5,6,4,1.2))+z(bx(2.5,10.5,4,4,1.2),a)+z(bx(10.5,10.5,4,4,1.2),a)+m('M8.5 5.5v3')+m('M4.5 10.5v-2h8v2',a)
two('network-wired network-wired-activated network-connect',lan()); two('network-wired-available network-wired-acquiring network-available',lan(F)); two('network-wired-activated-limited network-limited',(s(bx(7,2,8,5,1.5))+s(bx(2,15,6,5,1.5))+l('M11 7v4H5v4')+WARN[0],z(bx(5.5,1.5,6,4,1.2))+z(bx(2.5,10.5,4,4,1.2))+m('M8.5 5.5v3h-4v2')+WARN[1]))
two('network-wired-unavailable network-wired-disconnected network-disconnect network-unavailable network-offline network-disconnected network-error',off(lan()))
BT=l('M6.5 6.5l9 9-4.5 4.5V2l4.5 4.5-9 9'),m('M5.5 5l6 6-3 3V2l3 3-6 6')
two('network-bluetooth bluetooth-active preferences-system-bluetooth-activated network-bluetooth-activated bluetooth-paired',BT); N['bluetooth-symbolic']=N['preferences-system-bluetooth-symbolic']=BT[0]; two('bluetooth-disabled bluetooth-inactive network-bluetooth-inactive preferences-system-bluetooth-inactive bluetooth-disconnected',off(BT))
LOCK=s(bx(4,9,14,11,2.5))+l('M7 9V7a4 4 0 0 1 8 0v2M11 13.5v2'),z(bx(2.5,7.5,11,7,2))+m('M5.5 7.5V5a2.5 2.5 0 0 1 5 0v2.5')+R(7,10,2,2,1,K)
two('network-vpn network-vpn-acquiring plasmavault',LOCK); N['plasmavault_error']=N['system-lock-screen-symbolic']=N['object-locked-symbolic']=LOCK[0]
two('network-flightmode-on airplane-mode',(P('M11 2c.9 0 1.5.9 1.5 2.2v4.3L20 13v2l-7.5-2v4l2.5 2v1.5l-4-1.2-4 1.2V19l2.5-2v-4L2 15v-2l7.5-4.5V4.2C9.5 2.9 10.1 2 11 2z',K),P('M8 1c.7 0 1 .7 1 1.6v3.2l5.5 3.5v1.5L9 9.3v3l1.8 1.5V15L8 14.1 5.2 15v-1.2L7 12.3v-3l-5.5 1.5V9.3L7 5.8V2.6C7 1.7 7.3 1 8 1z',K)))
# light and quiet
SUN=s('M11 7a4 4 0 1 0 .01 0z'),z('M8 5.5a2.5 2.5 0 1 0 .01 0z')
ray=lambda a=1: (l('M11 2v1.5M11 18.5V20M2 11h1.5M18.5 11H20M4.64 4.64l1.06 1.06M16.3 16.3l1.06 1.06M4.64 17.36l1.06-1.06M16.3 5.7l1.06-1.06',a),''.join(C(x,y,1,K,a) for x,y in((8,2),(8,14),(2,8),(14,8),(4,4),(12,4),(4,12),(12,12))))
two('video-display-brightness brightness-high display-brightness high-brightness redshift-status-day',j(SUN,ray())); two('brightness-low low-brightness',j(SUN,ray(F)))
MOON=s('M11 3a8 8 0 1 0 8 8 6 6 0 0 1-8-8z'),z('M8 2.5a5.5 5.5 0 1 0 5.5 5.5 4.2 4.2 0 0 1-5.5-5.5z')
STAR=P('M16.5 2q.35 3.15 3.5 3.5-3.15.35-3.5 3.5-.35-3.15-3.5-3.5 3.15-.35 3.5-3.5z',K),P('M12.5 1q.25 2.25 2.5 2.5-2.25.25-2.5 2.5-.25-2.25-2.5-2.5 2.25-.25 2.5-2.5z',K)
two('redshift-status-on',j(MOON,STAR)); two('redshift-status-off',off(j(MOON,STAR))); N['system-suspend-symbolic']=N['system-suspend-hibernate-symbolic']=N['system-hibernate-symbolic']=MOON[0]; S[MOON[0]]=MOON[1]
BEL=s('M11 3a5 5 0 0 1 5 5v4l2 4H4l2-4V8a5 5 0 0 1 5-5z')+l('M9.5 19h3'),z('M8 1.5A3.5 3.5 0 0 1 11.5 5v3.5l1.5 3H3l1.5-3V5A3.5 3.5 0 0 1 8 1.5z')+m('M7 13.5h2')
two('notification notifications notification-inactive notification-empty',BEL); N['preferences-desktop-notification-bell-symbolic']=N['preferences-desktop-notification-symbolic']=BEL[0]
two('notification-active',news(BEL)); two('notification-disabled notifications-disabled',off(BEL))
# power
for k,p in(('shutdown',(l('M11 2v8M6.07 5.7a8 8 0 1 0 9.86 0'),m('M8.5 1.5v6M5.06 3.59a6 6 0 1 0 6.88 0'))),('reboot',(l('M19 11a8 8 0 1 1-2.34-5.66M17 2v4h-4'),m('M13.5 8a5.5 5.5 0 1 1-1.61-3.89M12.5 1.5v3h-3'))),
  ('log-out',(l('M9 3H5a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h4M9 11h10M15 7l4 4-4 4'),m('M6.5 2.5H4A1.5 1.5 0 0 0 2.5 4v9A1.5 1.5 0 0 0 4 14.5h2.5M6.5 8.5h7.5M11 5.5l3 3-3 3')))): N[f'system-{k}-symbolic']=p[0]; S[p[0]]=p[1]
GAUGE=lambda a,b: (l('M4.07 16a8 8 0 1 1 13.86 0M11 12'+a)+C(11,12,1.6,K),m('M3.3 12.5a6 6 0 1 1 10.4 0M8.5 9.5'+b)+C(8.5,9.5,1.2,K))
two('battery-profile-performance speedometer',GAUGE('l4-3.5','l3-3')); two('battery-profile-balanced battery-ups',GAUGE('V7','V6'))
two('battery-profile-powersave',(s('M5 17C4 9 9 4 18 4c1 9-4 14-12 13z')+l('M5 19c1.5-5 4.5-8.5 9-11'),z('M3.5 12.5C3 7 6.5 3 13 3c.5 6.5-3 10.5-9 9.5z')+m('M3 14.5c1-3.5 3.5-6.5 7-8.5')))
two('battery-missing',off((bat(0),bat(0,0,1))))
# the rest of the bar and the control panel
SLI=l('M3 7h8M17 7h2M3 15h2M11 15h8')+s('M14 4a3 3 0 1 0 .01 0z')+s('M8 12a3 3 0 1 0 .01 0z'),m('M2 5.5h6.5M12.5 5.5H14M2 10.5h1.5M7.5 10.5H14')+z('M10.5 3.5a2 2 0 1 0 .01 0z')+z('M5.5 8.5a2 2 0 1 0 .01 0z')
N['configure-symbolic']=N['preferences-system-symbolic']=SLI[0]; S[SLI[0]]=SLI[1]
RING=s('M11 3a8 8 0 1 0 .01 0z'),z('M8.5 2.5a6 6 0 1 0 .01 0z')
two('update-low update-medium update-high',j(RING,(l('M11 15V7.5M7.5 10.5L11 7l3.5 3.5'),m('M8.5 11.5V6M6 8l2.5-2.5L11 8')))); two('update-none',j(RING,(l('M7.5 11.5l2.5 2.5 4.5-5'),m('M6 8.5l2 2 3.5-4'))))
SYNC=l('M4 11a7 7 0 0 1 13.06-3.5M18 3v5h-5M18 11a7 7 0 0 1-13.06 3.5M4 19v-5h5'),m('M2.5 8a5.5 5.5 0 0 1 10.26-2.75M13.5 2v3.5H10M13.5 8a5.5 5.5 0 0 1-10.26 2.75M2.5 14v-3.5H6'); S[SYNC[0]]=SYNC[1]; SYNC=SYNC[0]
two('plasma-browser-integration',j(RING,(l('M3 11h16M11 3c-5 4.5-5 11.5 0 16M11 3c5 4.5 5 11.5 0 16'),m('M2.5 8.5h12M8.5 2.5c-3.5 3.3-3.5 8.7 0 12M8.5 2.5c3.5 3.3 3.5 8.7 0 12'))))
CLP=s(bx(4,4,14,16,2.5))+R(8,2,6,4,1.5,K)+l('M8 11h6M8 15h4'),z(bx(2.5,2.5,11,12,2))+R(5,1,6,3,1,K)+m('M5.5 8.5h5M5.5 11.5h3'); two('klipper clipboard diodon',CLP); CLP=CLP[0]
KBD=N['avela-charge-keyboard']; two('input-keyboard-virtual-on input-keyboard-virtual-show',(KBD,S[KBD])); N['input-keyboard-symbolic']=KBD; two('input-keyboard-virtual-off input-keyboard-virtual-hide',off((KBD,S[KBD])))
two('kdeconnect-tray kdeconnectindicator kdeconnectindicatordark',(s(bx(6,2,10,18,2.5))+l('M10 17h2'),z(bx(4.5,1.5,7,13,2))+m('M7 12.5h2')))
MON=s(bx(2,3,18,13,2.5))+l('M7 19h8'),z(bx(1.5,2.5,13,9,2))+m('M5.5 14.5h5'); S[MON[0]]=MON[1]; MON=MON[0]
two('media-playback-start media-playback-playing',(P(poly([(7,4),(18,11),(7,18)],1.5),K),P(poly([(5,3),(13,8),(5,13)],1.2),K))); two('media-playback-pause media-playback-paused',(R(5,4,4,14,1.5,K)+R(13,4,4,14,1.5,K),R(4,3,3,10,1,K)+R(9,3,3,10,1,K))); two('media-playback-stop media-playback-stopped',(R(5,5,12,12,2.5,K),R(4,4,8,8,2,K)))
two('media-skip-forward',(P(poly([(4,5),(13,11),(4,17)],1.5),K)+R(15,5,3,12,1.5,K),P(poly([(3,4),(10,8),(3,12)],1.2),K)+R(11,4,2,8,1,K))); two('media-skip-backward',(P(poly([(18,5),(9,11),(18,17)],1.5),K)+R(4,5,3,12,1.5,K),P(poly([(13,4),(6,8),(13,12)],1.2),K)+R(3,4,2,8,1,K))); two('media-record',(C(11,11,6.5,K),C(8,8,5,K)))
two('media-eject',(P(poly([(11,3),(19,12),(3,12)],1.5),K)+R(3,15,16,3,1.5,K),P(poly([(8,2),(14,9),(2,9)],1.2),K)+R(2,11,12,2,1,K))); two('device-notifier',(s(bx(5,8,12,12,3))+l('M8 8V3h6v5')+R(9.5,5,1,1.5,0,K)+R(11.5,5,1,1.5,0,K),z(bx(3.5,6.5,9,8,2))+m('M5.5 6.5v-4h5v4')))
CAM=s(bx(2,6,12,10,2.5))+s('M14 10l5-3v8l-5-3z'),z(bx(1.5,4.5,8,7,2))+z('M9.5 7l4-2.5v7l-4-2.5z'); two('camera-on camera-ready',CAM); two('camera-off',off(CAM))
PRN=f(bx(2,7,18,9,2))+l('M6 7V3h10v4M6 16H4a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2')+s(bx(6,12,10,8,1.5)),f(bx(1.5,5.5,13,6,1.5))+m('M4.5 5.5v-3h7v3M4.5 11.5H3A1.5 1.5 0 0 1 1.5 10V7A1.5 1.5 0 0 1 3 5.5h10A1.5 1.5 0 0 1 14.5 7v3a1.5 1.5 0 0 1-1.5 1.5h-1.5')+z(bx(4.5,8.5,7,6,1))
N['printer-symbolic']=PRN[0]; S[PRN[0]]=PRN[1]
BIN=l('M4 6h14M8 6V5a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v1M9 10v5M13 10v5')+s('M5 6l1 11.2A2 2 0 0 0 8 19h6a2 2 0 0 0 2-1.8L17 6z'),m('M2.5 4.5h11M5.5 4.5v-1a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v1M6.5 7.5v4M9.5 7.5v4')+z('M3.5 4.5l.8 8.6a1.5 1.5 0 0 0 1.5 1.4h4.4a1.5 1.5 0 0 0 1.5-1.4l.8-8.6z')
N['user-trash-symbolic']=BIN[0]; S[BIN[0]]=BIN[1]
