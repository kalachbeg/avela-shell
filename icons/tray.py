"""Signs of programs in the tray, in the line of the bar: own drawings of their marks, plain enough for 16 px, under the names the programs ask for.
Only tray names: the name a launcher asks for belongs to the coloured icon of the program, and this theme would hide the real one.
A program that only sends a picture can be given its sign by the bar: every one is also there as avela-tray-NAME, with -unread and -off where that is told."""
from panel import *
T={}
def t(name,p,also=''):
    T[name]=p; two(f'avela-tray-{name} {also}',p,0)
ring=lambda q=0: 'M8 2.500a5.500 5.500 0 1 0 .01 0z' if q else 'M11 3a8 8 0 1 0 .01 0z'
t('steam',(l('M14 3a4 4 0 1 0 .01 0z')+C(14,7,1.5,K)+l('M10.600 9.600L7.500 13',1,2.4)+s('M6 13a3 3 0 1 0 .01 0z'),m('M10.500 1.500a3 3 0 1 0 .01 0z')+C(10.5,4.5,1.1,K)+m('M8 7L6 9.500',1,1.8)+z('M4.500 9.500a2 2 0 1 0 .01 0z')),'steam_tray_mono')
t('discord',(s('M7.500 5.500C9.700 4.800 12.300 4.800 14.500 5.500c2.300 2.700 3.700 6 4 9.700-1.500 1.300-3.200 2.200-5 2.600l-1-2c-1 .2-2 .2-3 0l-1 2c-1.800-.4-3.500-1.300-5-2.600.3-3.700 1.700-7 4-9.700z')+R(7.6,10,2.6,3.2,1.3,K)+R(11.8,10,2.6,3.2,1.3,K),
  z('M5.500 3.500C7.100 3 8.900 3 10.500 3.500c1.800 2 2.800 4.500 3 7.300-1.100 1-2.400 1.700-3.800 2L9 11.300c-.7.1-1.300.1-2 0l-.7 1.500c-1.400-.3-2.700-1-3.800-2 .2-2.800 1.200-5.300 3-7.300z')+R(5,6,2,3,1,K)+R(9,6,2,3,1,K)),'discord-tray discord-tray-connected discord-tray-speaking')
t('spotify',(s(ring())+l('M6.500 8.500c3.200-1 6.500-.7 9.300.8',1,1.6)+l('M7 11.500c2.700-.8 5.300-.5 7.700.7',1,1.5)+l('M7.800 14.300c2-.5 3.900-.3 5.600.6',1,1.4),z(ring(1))+m('M4.800 6.300q3.200-1.300 6.400 0',1,1.3)+m('M5.200 8.700q2.800-1.100 5.600 0',1,1.2)+m('M5.800 10.900q2.200-.8 4.400 0',1,1.1)),'com.spotify.Client-symbolic spotify-indicator spotify-tray')
t('telegram',(s('M19 3.500L2.500 10l5 2 1.500 5.500 3-3.500 4 3z')+l('M7.500 12L19 3.500'),z('M14 2.500l-12 5 3.500 1.500 1 4 2.200-2.500 3 2.300z')+m('M5.500 9L14 2.500')),'telegram-panel org.telegram.desktop-symbolic telegram-desktop-symbolic')
dash=lambda d,w,a: f'<path d="{d}" fill="none" stroke="{K}" stroke-width="{w}" stroke-dasharray="{a}"/>'      # the caps stay flat, round ones would close the gaps
t('signal',(f(ring())+dash(ring(),1.8,'3.300 1.727')+l('M4.800 16.200L3.500 19.500l3.500-1'),f(ring(1))+dash(ring(1),1.4,'2.820 1.500')+m('M3.600 11.600L2.500 14l2.500-.7')),'signal-tray signal-desktop-tray org.signal.Signal-symbolic')
t('slack',(l('M3.500 8H8M14 3.500V8M14 14h4.500M8 14v4.500',1,3)+C(8,3.5,1.5,K)+C(18.5,8,1.5,K)+C(14,18.500,1.5,K)+C(3.5,14,1.5,K),m('M2.500 6H6M10 2.500V6M10 10h3.500M6 10v3.500',1,2)+C(6,2.5,1,K)+C(13.5,6,1,K)+C(10,13.5,1,K)+C(2.5,10,1,K)),'slack-indicator')
OBS=s(ring()),z(ring(1))
t('obs',j(OBS,(C(11,8,2.3,K)+C(13.6,12.5,2.3,K)+C(8.4,12.5,2.3,K),C(8,5.9,1.5,K)+C(9.82,9.05,1.5,K)+C(6.18,9.05,1.5,K))),'obs-tray com.obsproject.Studio-symbolic')
two('avela-tray-obs-active obs-tray-active',j(OBS,(C(11,11,4.5,K),C(8,8,3,K))),0); two('avela-tray-obs-paused obs-tray-paused',j(OBS,(R(7.5,7,2.5,8,1,K)+R(12,7,2.5,8,1,K),R(5.5,5.5,2,5,.8,K)+R(8.5,5.5,2,5,.8,K))),0)
t('keepassxc',(s('M7 7a4 4 0 1 0 .01 0z')+l('M11 11h8M16 11v3M19 11v3'),z('M5.500 5.500a3 3 0 1 0 .01 0z')+m('M8.500 8.500h6M11.500 8.500V11M14.500 8.500v2')),'keepassxc-dark keepassxc-unlocked keepassxc-panel keepassxc-monochrome-dark keepassxc-monochrome-light keepassxc-monochrome-colorful org.keepassxc.KeePassXC-unlocked org.keepassxc.KeePassXC-monochrome-dark org.keepassxc.KeePassXC-monochrome-light')
two('avela-tray-keepassxc-locked keepassxc-locked keepassxc-monochrome-dark-locked keepassxc-monochrome-light-locked keepassxc-monochrome-colorful-locked org.keepassxc.KeePassXC-locked org.keepassxc.KeePassXC-monochrome-dark-locked org.keepassxc.KeePassXC-monochrome-light-locked',lock(T['keepassxc']),0)
t('nextcloud',(l('M11 7a4 4 0 1 0 .01 0zM4 9a2 2 0 1 0 .01 0zM18 9a2 2 0 1 0 .01 0z'),m('M8 5.500a2.500 2.500 0 1 0 .01 0zM3 6.500a1.500 1.500 0 1 0 .01 0zM13 6.500a1.500 1.500 0 1 0 .01 0z')))
dia=lambda w,h,*c: P(''.join(f'M{g(x-w,y)}l{g(w,-h)} {g(w,h)} {g(-w,h)}z' for x,y in c),K)
t('dropbox',(dia(4,2.5,(6.5,5),(15.5,5),(6.5,10.5),(15.5,10.5),(11,16.5)),dia(2.9,1.8,(4.75,3.5),(11.25,3.5),(4.75,7.5),(11.25,7.5),(8,12))),'dropboxstatus-logo dropboxstatus-idle dropboxstatus-busy dropboxstatus-busy2 dropboxstatus-blank')
two('avela-tray-dropbox-off dropboxstatus-x',off(T['dropbox']),0)
t('qbittorrent',(l('M6 7a3 3 0 1 0 .01 0zM9 7v10M16 9a3 3 0 1 0 .01 0zM13 5v10'),m('M4.500 5.500a2 2 0 1 0 .01 0zM6.500 5.500v7M11.500 6.500a2 2 0 1 0 .01 0zM9.500 3.500v7')),'qbittorrent-tray qbittorrent-tray-dark qbittorrent-tray-light qbittorrent-panel')
t('thunderbird',(s(bx(6,8,13,10,2))+l('M6.500 9.500l6 4.500 6-4.500M3 15v-4a8 8 0 0 1 12-6.900'),z(bx(4.5,5.5,10,8,1.5))+m('M5 7l4.500 3.300L14 7M2.500 11V8a5.500 5.500 0 0 1 8.200-4.800')),'thunderbird-panel')
t('vlc',(s('M10 3h2l3.300 10.500h1.200l2.500 5.500H3l2.500-5.500h1.200z')+l('M9.500 7.500h3M8.500 11h5',1,1.5),z('M7.500 2.500h1l2.300 7H12l1.500 4h-11l1.500-4h1.200z')+R(7,5,2,1,0,K)+R(6,7,4,1,0,K)),'vlc-panel')
t('element',(l('M9 3a6 6 0 0 1 6 6M19 9a6 6 0 0 1-6 6M13 19a6 6 0 0 1-6-6M3 13a6 6 0 0 1 6-6',1,2),m('M6.500 2.500a4 4 0 0 1 4 4M13.500 6.500a4 4 0 0 1-4 4M9.500 13.500a4 4 0 0 1-4-4M2.500 9.500a4 4 0 0 1 4-4',1,1.6)),'element-desktop-tray io.element.Element-symbolic')
# Teams keeps the tile and one person behind it: more than that turns to mist in the bar
t('teams',(C(15,4.700,2.900,K,.6)+P('M14 9.200h5a1.500 1.500 0 0 1 1.500 1.500v4a4.500 4.500 0 0 1-6.500 4z',K,.6)+cut(P(bx(1,7,12,12,2.800),K),'M4.500 10.800h5M7 10.800V15.500',2),
  C(11.100,3.300,2.200,K,.6)+P('M10.300 6.700h3.700a1.200 1.200 0 0 1 1.200 1.200v2.800a3.300 3.300 0 0 1-4.900 2.900z',K,.6)+cut(P(bx(.5,5,9,9,2.200),K),'M3 7.700h4M5 7.700v3.800',1.600)),'teams-for-linux-tray teams-tray-available teams-tray-activity teams-tray-noactivity')
t('zoom',(s(bx(2,3,18,16,4.5))+R(6,8,7,6,1.5,K)+P('M14 10.500l3-2v5l-3-2z',K),z(bx(1.5,2.5,13,11,3))+R(4,6,5,4,1,K)+P('M10 7.500l2-1.500v4l-2-1.500z',K)),'zoom-tray')
t('easyeffects',(l('M5 3v16M11 3v16M17 3v16')+C(5,13,2.6,K)+C(11,7,2.6,K)+C(17,12,2.6,K),m('M3.500 2.500v11M8.500 2.500v11M13.500 2.500v11')+R(2,8,3,3,1.5,K)+R(7,4,3,3,1.5,K)+R(12,7,3,3,1.5,K)),'com.github.wwmm.easyeffects-symbolic easyeffects-symbolic pulseeffects-symbolic')
t('bitwarden',(s('M11 2.500l7 2.500v5.500c0 4.500-3 7.500-7 9-4-1.500-7-4.500-7-9V5z')+P('M11 4.600v12.800c-3-1.300-5-3.700-5-6.900V6.400z',K),z('M8 1.500l5.500 2v4.300c0 3.400-2.300 5.600-5.500 6.700-3.200-1.100-5.500-3.300-5.500-6.700V3.500z')+P('M8 3.300v9.400c-2.200-1-3.700-2.600-3.700-4.900V4.650z',K)),'bitwarden-tray')
t('syncthing',(s(ring())+l('M11 11l5.500-5M11 11l-6 2M11 11l3 6.500',1,1.5)+C(11,11,1.7,K)+C(16.5,6,1.7,K)+C(5,13,1.7,K)+C(14,17.5,1.7,K),z(ring(1))+m('M8 8l3.800-3.500M8 8L3.800 9.400M8 8l2 4.500',1,1.1)+C(8,8,1.2,K)+C(11.8,4.5,1.2,K)+C(3.8,9.4,1.2,K)+C(10,12.5,1.2,K)),'syncthing-symbolic')
t('whatsapp',(s('M11 3a8 8 0 1 1-4.200 14.800L3 19l1.200-3.800A8 8 0 0 1 11 3z')+l('M8.200 8.500c0 3 2.300 5.300 5.300 5.300',1,1.6)+l('M8.200 7.200v1.600M13.200 13.800h1.600',1,2.6),z('M8 2.500a5.500 5.500 0 1 1-2.900 10.200l-2.600.8.8-2.600A5.500 5.500 0 0 1 8 2.500z')+m('M6 6.200c0 2.300 1.500 3.800 3.800 3.800',1,1.2)+m('M6 5.500v.9M9.600 10h.9',1,2)),'whatsapp-tray com.github.eneshecan.WhatsAppForLinux-tray')
t('tailscale',(''.join(C(x,y,1.7,K,a) for y,r in((5,(F,F,F)),(11,(1,1,1)),(17,(F,1,F))) for x,a in zip((5,11,17),r)),''.join(R(x,y,2,2,1,K,a) for y,r in((3,(F,F,F)),(7,(1,1,1)),(11,(F,1,F))) for x,a in zip((3,7,11),r))),'tailscale-symbolic')
CUP=s('M4 9h11v5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5z')+l('M15 10h1.500a2.500 2.500 0 0 1 0 5H15'),z('M2.500 6.500h8V10A3.500 3.500 0 0 1 7 13.500H6A3.500 3.500 0 0 1 2.500 10z')+m('M10.500 7.500h1.300a1.750 1.750 0 0 1 0 3.500h-1.300')
t('caffeine',j(CUP,(l('M7 3v3M11 3v3',1,1.5),m('M4.500 2v2.500M8.500 2v2.500',1,1.1))),'caffeine-cup-full'); two('avela-tray-caffeine-off caffeine-cup-empty',CUP,0)
t('transmission',(l('M11 3v11M6.500 9.500L11 14l4.500-4.500M4 18h14'),m('M8.500 2.500v8M5 7l3.500 3.500L12 7M3 13.500h11')),'transmission-tray-icon transmission-panel deluge-panel')
t('flameshot',(s('M11.500 2.500c.3 3.200 4.500 5 4.500 10a5 5 0 0 1-10 0c0-2 .8-3.600 2-4.700.3 1.500.8 2.200 1.900 2.700-.2-3 .2-5.400 1.600-8z'),z('M8.300 1.500c.2 2.400 3.200 3.700 3.200 7.300a3.500 3.500 0 0 1-7 0c0-1.500.6-2.600 1.400-3.400.2 1.100.6 1.600 1.300 2-.1-2.200.1-4 1.100-5.900z')),'flameshot-tray')
# what waits and what is silenced, where the program tells
for k in('discord','telegram','signal','slack','element','teams','whatsapp','thunderbird'): two(f'avela-tray-{k}-unread',news(T[k]),0); two(f'avela-tray-{k}-off',off(T[k]),0)
for a,b in(('discord-tray-unread','discord-unread'),('telegram-attention-panel org.telegram.desktop-attention-symbolic','telegram-unread'),('slack-indicator-unread slack-indicator-highlight','slack-unread'),('thunderbird-attention-panel','thunderbird-unread'),
  ('com.github.eneshecan.WhatsAppForLinux-tray-attention','whatsapp-unread'),('teams-tray-busy teams-tray-dnd','teams-unread'),('discord-tray-muted discord-tray-deafened','discord-off'),('telegram-mute-panel org.telegram.desktop-mute-symbolic','telegram-off'),('teams-tray-offline teams-tray-away teams-tray-error','teams-off')):
    for x in a.split(): N[x]=N['avela-tray-'+b]
# programs that show what the bar has a sign for already
for a,b in(('blueman-tray blueman-active blueman-tray-active','network-bluetooth'),('blueman-disabled blueman-tray-disabled','bluetooth-disabled'),('gammastep-status-on','redshift-status-on'),('gammastep-status-off','redshift-status-off'),
  ('fcitx-kbd ibus-keyboard','input-keyboard-symbolic'),('copyq-normal copyq-busy','klipper'),('protonvpn-tray','network-vpn'),('solaar-symbolic solaar-init-symbolic solaar-attention-symbolic','avela-charge-mouse')):
    for x in a.split(): N[x]=N[b]
