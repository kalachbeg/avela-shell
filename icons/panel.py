from lib import *
K='currentColor'; F=.38
N={}; S={}                    # the drawing for 22 px by name; for 16 px by the large drawing, where fitting it is not good enough
def n(names,b,s=None,sym=1):
    if s: S[b]=s
    for x in names.split():
        N[x]=b
        if sym: N[x+'-symbolic']=b
X_=lambda:L('M3.500 3.500l15 15',K,2)
SPK=P('M3.500 8.500H7l4.500-4v13L7 13.500H3.500z',K,.25)+L('M3.500 8.500H7l4.500-4v13L7 13.500H3.500z',K,1.800)
w1=lambda a:L('M14.500 8.500a4 4 0 0 1 0 5',K,1.800,a); w2=lambda a:L('M17 5.500a8 8 0 0 1 0 11',K,1.800,a)
n('audio-volume-muted audio-off',SPK+L('M15 8.500l5 5M20 8.500l-5 5',K,2)); n('audio-volume-low',SPK+w1(F)+w2(F)); n('audio-volume-medium audio-ready',SPK+w1(1)+w2(F)); n('audio-volume-high audio-on audio-volume-high-warning audio-volume-high-danger',SPK+w1(1)+w2(1))
MIC=lambda a=1:R(8,2.500,6,10.500,3,K,.25*a)+L('M11 2.500a3 3 0 0 1 3 3V10a3 3 0 0 1-6 0V5.500a3 3 0 0 1 3-3zM5 10.500a6 6 0 0 0 12 0M11 16.500v3',K,1.800,a)
n('microphone-sensitivity-muted audio-input-microphone-muted microphone-disabled mic-off',MIC(.5)+X_()); n('microphone-sensitivity-low microphone-sensitivity-medium microphone-sensitivity-high audio-input-microphone-low audio-input-microphone-medium audio-input-microphone-high mic-on mic-ready',MIC()); N['audio-input-microphone-symbolic']=MIC()
BT=lambda a=1:L('M6 6.500l10 9-5 4v-17l5 4-10 9',K,1.800,a)
n('network-bluetooth bluetooth-active preferences-system-bluetooth-activated network-bluetooth-activated bluetooth-paired',BT()); N['bluetooth-symbolic']=N['preferences-system-bluetooth-symbolic']=BT(); n('bluetooth-disabled bluetooth-inactive network-bluetooth-inactive preferences-system-bluetooth-inactive bluetooth-disconnected',BT(.5)+X_())
SUN=lambda r,a:C(11,11,r,K,.3)+L(f'M11 {11-r+.6}a{r-.6} {r-.6} 0 1 0 .01 0z',K,1.800)+''.join(T(R(10.100,1,1.800,3,.9,K,a),f'rotate({i*45} 11 11)') for i in range(8))
n('video-display-brightness brightness-high display-brightness high-brightness',SUN(4.500,1)); n('brightness-low low-brightness',SUN(3.500,F)); n('redshift-status-day',SUN(4.500,1)); n('redshift-status-off',P('M13 2.500a9 9 0 1 0 6.500 12A8 8 0 0 1 13 2.500z',K,.5)); N['redshift-status-on-symbolic']=P('M13 2.500a9 9 0 1 0 6.500 12A8 8 0 0 1 13 2.500z',K)
MON=lambda a=1,b=1:R(2.5,3.5,17,11.5,2,K,.2)+L('M4.500 3.500h13a2 2 0 0 1 2 2V13a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2V5.500a2 2 0 0 1 2-2z',K,1.800,a)+L('M7.500 18.800h7',K,1.800,b)
n('network-wired network-wired-activated network-connect',MON()); n('network-wired-available network-wired-acquiring network-available',MON(.5)); n('network-wired-unavailable network-wired-disconnected network-disconnect network-unavailable network-offline network-disconnected network-error',MON(.45,.45)+X_()); n('network-wired-activated-limited network-limited',MON(.6)+C(18,17,3,K))
def wf(k,l=0,x=0):
    a=lambda i:1 if i<k else F
    return L('M2.500 9a12 12 0 0 1 17 0',K,1.900,a(3))+L('M6 12.800a7 7 0 0 1 10 0',K,1.900,a(2))+C(11,17,1.900,K,a(1) if k else F)+(R(15,14.500,6,5,1,K) if l else '')+(X_() if x else '')
for p,k in((0,0),(20,1),(25,1),(40,2),(50,2),(60,2),(75,3),(80,3),(100,3)):
    q='00' if p==0 else str(p); n(f'network-wireless-connected-{q} network-wireless-{q}',wf(k)); n(f'network-wireless-connected-{q}-locked network-wireless-{q}-locked',wf(k,1)); n(f'network-wireless-{q}-limited network-wireless-connected-{q}-limited',wf(k))
n('network-wireless-signal-excellent network-wireless-signal-good network-wireless-on network-wireless-connected',wf(3)); n('network-wireless-signal-ok',wf(2)); n('network-wireless-signal-weak',wf(1)); n('network-wireless-signal-none network-wireless-available network-wireless-acquiring network-wireless-encrypted',wf(0)); n('network-wireless-disconnected network-wireless-off network-wireless-disabled network-wireless-offline',wf(0,0,1)); N['network-wireless-symbolic']=wf(3); N['network-wireless-hotspot-symbolic']=wf(3)
n('network-vpn network-vpn-acquiring',L('M7 10V7.500a4 4 0 0 1 8 0V10',K,2.200)+R(4,9.500,14,10,2.500,K)); n('network-flightmode-on airplane-mode',P('M11 1.500c1 0 1.700 1 1.700 2.500v4.500L20 13v2l-7.300-2v4l2.300 2v1.500L11 19.300 7 20.500V19l2.300-2v-4L2 15v-2l7.300-4.500V4c0-1.500.7-2.500 1.700-2.500z',K))
CLP=R(4,4.500,14,15,2.500,K,.2)+L('M7.500 4.500H6.500A2.500 2.500 0 0 0 4 7v10a2.500 2.500 0 0 0 2.500 2.500h9A2.500 2.500 0 0 0 18 17V7a2.500 2.500 0 0 0-2.500-2.500h-1M8 10.500h6M8 14.500h4',K,1.800)+R(7.500,2,7,4.500,1.500,K); n('klipper clipboard diodon',CLP)
BEL=P('M11 3.500a5 5 0 0 1 5 5V12l2 3.500H4L6 12V8.500a5 5 0 0 1 5-5z',K,.22)+L('M11 3.500a5 5 0 0 1 5 5V12l2 3.500H4L6 12V8.500a5 5 0 0 1 5-5z',K,1.800); CLA=L('M9.500 18.800h3',K,1.800)
n('notification notifications notification-inactive notification-empty',BEL+CLA); n('notification-active',BEL+CLA+C(17,5,3,K)); n('notification-disabled notifications-disabled',T(BEL+CLA,'translate(0 0)').replace('<g ','<g opacity=".5" ')+X_()); N['preferences-desktop-notification-bell-symbolic']=N['preferences-desktop-notification-symbolic']=BEL+CLA
EJ=P('M11 3l8 9H3z',K)+R(3,15,16,3,1.500,K,.6); n('device-notifier',R(7,2,8,5,1,K,.5)+R(5,7,12,13,3,K)); n('media-eject',EJ)
def bat(p,ch=0):
    s=L('M4.500 6h11.500a2.500 2.500 0 0 1 2.500 2.500v5A2.500 2.500 0 0 1 16 16H4.500A2.500 2.500 0 0 1 2 13.500v-5A2.500 2.500 0 0 1 4.500 6z',K,1.700)+R(19.800,9,1.700,4,.8,K)
    if p>4: s+=R(4.200,8.200,max(2,12.100*p/100),5.600,1,K)
    return s+(P('M11.500 2L5.500 12h4l-1 8 6.500-10.500h-4z',K).replace('/>',' stroke="#262019" stroke-width="1.200"/>') if ch else '')
for p in range(0,101,10):
    for s in('','-profile-balanced','-profile-performance','-profile-powersave'): n(f'battery-{p:03}{s}',bat(p)); n(f'battery-{p:03}-charging{s}',bat(p,1))
for nm,p in(('full',100),('good',70),('low',25),('caution',10),('empty',0)): n('battery-'+nm,bat(p)); n(f'battery-{nm}-charging',bat(p,1))
n('battery-full-charged',bat(100,1)); n('battery-missing',bat(0)+X_()); N['battery-symbolic']=bat(100)
n('battery-profile-performance speedometer',P('M12.500 1.500L4 12.500h6l-1.500 8L18 9.500h-6.500z',K)); n('battery-profile-powersave',P('M4 18C2 8 9 3 19 3c1 10-4 16-12 15l-2 2z',K)); n('battery-profile-balanced battery-ups',L('M4 16a8 8 0 1 1 14 0M11 13l3.500-5',K,2.400)+C(11,13,2,K))
n('kdeconnect-tray kdeconnectindicator kdeconnectindicatordark',R(5.500,2,11,18,2.500,K,.2)+L('M8 2h6a2.500 2.500 0 0 1 2.500 2.500v13A2.500 2.500 0 0 1 14 20H8a2.500 2.500 0 0 1-2.500-2.500v-13A2.500 2.500 0 0 1 8 2zM10 16.800h2',K,1.800))
n('media-playback-start media-playback-playing',P('M6 4a1.500 1.500 0 0 1 2.300-1.300l10 7a1.500 1.500 0 0 1 0 2.600l-10 7A1.500 1.500 0 0 1 6 18z',K)); n('media-playback-pause media-playback-paused',R(5,3,4.500,16,1.500,K)+R(12.500,3,4.500,16,1.500,K)); n('media-playback-stop media-playback-stopped',R(4,4,14,14,2.500,K)); n('media-skip-forward',P('M4 4.500l10 6.500-10 6.500z',K)+R(15,4,3,14,1.500,K)); n('media-skip-backward',P('M18 4.500L8 11l10 6.500z',K)+R(4,4,3,14,1.500,K)); n('media-record',C(11,11,7,K))
KBD=R(2,5,18,12,2.500,K,.2)+L('M4.500 5h13A2.500 2.500 0 0 1 20 7.500v7a2.500 2.500 0 0 1-2.500 2.500h-13A2.500 2.500 0 0 1 2 14.500v-7A2.500 2.500 0 0 1 4.500 5zM6 9h.01M9.300 9h.01M12.700 9h.01M16 9h.01M8 13h6',K,1.800); n('input-keyboard-virtual-on input-keyboard-virtual-show',KBD); n('input-keyboard-virtual-off input-keyboard-virtual-hide',KBD+X_()); N['input-keyboard-symbolic']=KBD
UP=C(11,11,8.500,K,.2)+L('M11 2.500a8.500 8.500 0 1 0 .01 0z',K,1.800)+L('M11 16V7M7 10.500L11 6.500l4 4',K,2.200); n('update-low update-medium update-high',UP); n('update-none',C(11,11,8.500,K,.2)+L('M11 2.500a8.500 8.500 0 1 0 .01 0z',K,1.800)+L('M7 11.500l3 3 5.500-6',K,2.200))
n('camera-on camera-ready',R(1.500,6,13,11,2.500,K)+P('M15.500 10l5-3.500v10l-5-3.500z',K,.6)); n('camera-off',R(1.500,6,13,11,2.500,K,.5)+X_()); N['printer-symbolic']=R(6,2,10,6,1,K,.5)+R(2,7,18,9,2,K)+R(6,13,10,7,1,K,.5)
n('plasma-browser-integration',C(11,11,8.500,K,.2)+L('M11 2.500a8.500 8.500 0 1 0 .01 0z',K,1.800)+L('M2.500 11h17M11 2.500c-6 5-6 12 0 17M11 2.500c6 5 6 12 0 17',K,1.800)); n('steam_tray_mono',L('M6.500 15L14 8.500',K,2.400)+P('M15 2.500a5 5 0 1 0 .01 0zM15 5a2.500 2.500 0 1 1-.01 0z',K)+C(6,15.500,4,K),sym=0)
n('plasmavault',L('M7 10V7.500a4 4 0 0 1 8 0V10',K,2.200)+R(4,9.500,14,10,2.500,K)); n('player-volume',SPK+w1(1)+w2(1)); N['plasmavault_error']=N['plasmavault']
N['user-trash-symbolic']=R(3,4,16,3,1.500,K)+P('M5 8.500h12l-1 10a2 2 0 0 1-2 1.800H8a2 2 0 0 1-2-1.800z',K,.6)

W_=1.900
N['system-shutdown-symbolic']=L('M11 2.500v8M6.300 5.500a7.500 7.500 0 1 0 9.400 0',K,W_)
N['system-reboot-symbolic']=L('M17.500 6.500a8 8 0 1 0 1.500 5M18.200 2.500v4.500h-4.500',K,W_)
N['system-log-out-symbolic']=L('M9 3H5.500A2 2 0 0 0 3.500 5v12a2 2 0 0 0 2 2H9M9 11h10M15 7l4 4-4 4',K,W_)
N['system-suspend-symbolic']=N['system-suspend-hibernate-symbolic']=N['system-hibernate-symbolic']=N['redshift-status-on-symbolic']=P('M12.500 3a8 8 0 1 0 6.500 11.500A7.500 7.500 0 0 1 12.500 3z',K,.25)+L('M12.500 3a8 8 0 1 0 6.500 11.500A7.500 7.500 0 0 1 12.500 3z',K,1.800)
N['system-lock-screen-symbolic']=N['object-locked-symbolic']=R(4,9.500,14,10,2.500,K,.25)+L('M6.500 9.500h9A2.500 2.500 0 0 1 18 12v5a2.500 2.500 0 0 1-2.500 2.500h-9A2.500 2.500 0 0 1 4 17v-5a2.500 2.500 0 0 1 2.500-2.500zM7 9.500V7a4 4 0 0 1 8 0v2.500',K,1.800)
N['configure-symbolic']=N['preferences-system-symbolic']=L('M3 7h8M16.500 7H19M3 15h2.500M11 15h8',K,1.800)+L('M13.700 4.700a2.300 2.300 0 1 0 .01 0zM8.200 12.700a2.300 2.300 0 1 0 .01 0z',K,1.800)
