"""The signs of the settings: Avela's own pages (preferences-avela-<page>) and KDE's preferences, in the four packs.
One family: every plate is a light shade of the colour the engine turns, as the folders are, and the sign on it is dark ink.
That stays readable whatever is chosen: the engine may make its shades lighter or darker, the lightest of them never come near the ink."""
from brand import *
from brand_tools import key
from brand_games import PAD
import brand_packs as BP
K='2e2a26'; D='plate'       # the sign, and what shows through it
SHADE=(('d1b08d c4a27c','d3b492'),('c4a27c b99773','d1b08d'),('ba9976 b28d66','cba781'))      # a plate from top to bottom, and its colour seen through the sign; down a list they take turns
SIGNS={}; ALSO={}
def sign(names,t,*mark,k=1.06):
    """names: the first is the file, the others point at it. t: which shade."""
    n=names.split(); plate,hole=SHADE[t]
    SIGNS[n[0]]={'plate':plate,'mark':[dict(l,c=hole) if l['c']==D else l for l in mark],'face':[],'small':None,'k':k,'bleed':0}; ALSO[n[0]]=n[1:]
def drawings(pack):
    """name -> the sign in a pack, as the builder of that style wants it"""
    r={}
    for k,b in SIGNS.items():
        v=BP.drawn(b,False,k) if pack=='drawn' else BP.PACKS[pack](b)
        for n in [k]+ALSO[k]: r[n]=v
    return r
def __getattr__(n):       # the hand-drawn builder asks for a set and its other names
    if n=='DRAWN': return {k:BP.drawn(b,False,k) for k,b in SIGNS.items()}
    if n=='DRAWN_AS': return {k:' '.join(v) for k,v in ALSO.items()}
    raise AttributeError(n)
FX='coverswitch dialog-parent dimscreen eyeonscreen fadedesktop fade fadingpopups flipswitch frozenapp fullscreen glide login logout magiclamp maximize minimize scale slide squash translucency windowaperture'
SRV='boot dhcp dns ftp installation iscsi kerberos ldap mail nis slp web'
# ---------- personal
sign('preferences-desktop-theme preferences-desktop-theme-global preferences-desktop-plasma-theme preferences-desktop-theme-applications preferences-gtk-config preferences-avela-look',0,
    S('M59 41L80 20',K,8.5),F('M53 47C45 43 35 47 33 57C32 65 27 70 20 72C30 81 47 79 55 69C59 63 59 53 53 47z',K))
sign('preferences-desktop-color preferences-desktop-display-color',1,*[F(disc(*at(50,52,14,a),17.5),K,o=o) for a,o in ((90,.95),(210,.66),(330,.4))])
sign('preferences-desktop-wallpaper preferences-avela-wallpaper',1,F(disc(67,32,9),K),F(poly([(12,77),(37,40),(52,60),(61,50),(88,77)],3.5),K))
sign('preferences-desktop-plasma preferences-desktop preferences-avela-desktop',2,F(rr(14,21,72,54,10),K),F(rr(22,29,56,5.500,2.5),D,o=.6,h=0,fine=1),F(rr(32,58,36,9,4.5),D,h=0))
sign('preferences-desktop-virtual preferences-desktop-activities preferences-desktop-navigation',1,F(rr(19,19,28,28,7),K),F(rr(53,19,28,28,7)+rr(19,53,28,28,7)+rr(53,53,28,28,7),K,o=.5,h=0))
sign('preferences-desktop-default-applications preferences-desktop-filetype-association preferences-avela-programs',0,F(star(50,52,34,15,5,90,3),K))
sign('preferences-avela-terminal',0,F(rr(14,20,72,60,11),K),S('M30 40L43 51L30 62M51 63H69',D,6.5))
sign('preferences-avela-software',1,F(rr(19,19,27,27,7)+rr(54,19,27,27,7)+rr(19,54,27,27,7),K),S('M67.500 57V78M57 67.500H78',K,7.5))
sign('preferences-system-users preferences-desktop-user preferences-avela-account',2,F(disc(50,36,14.500),K),F('M21 81a29 25 0 0 1 58 0z',K))
sign('preferences-desktop-user-password preferences-system-user-sudo',2,*key(K))
sign('preferences-desktop-locale',0,S('M27 18V84',K,7),F('M30.500 22C44 15 54 30 76 22V55C54 63 44 48 30.500 55z',K))
# ---------- devices
sign('preferences-desktop-display preferences-desktop-display-randr preferences-desktop-screensaver preferences-avela-screen',0,F(rr(13,19,74,50,9),K),F(rr(43,68,14,9,0),K,o=.8,h=0),F(rr(29,76,42,7.500,3.5),K))
sign('preferences-desktop-sound preferences-desktop-multimedia preferences-desktop-text-to-speech preferences-avela-sound',1,F(poly([(18,40),(32,40),(50,25),(50,75),(32,60),(18,60)],3),K),S('M61 38a16 16 0 0 1 0 24M69 27a31 31 0 0 1 0 46',K,7))
sign('preferences-desktop-mouse preferences-desktop-peripherals preferences-scroll preferences-avela-input',2,F(rr(30,14,40,72,20),K),S('M50 14V46',D,3.5,h=0,cap='butt',fine=1),F(rr(46,24,8,15,4),D,h=0))
sign('preferences-desktop-keyboard preferences-desktop-keyboard-shortcut',1,F(rr(10,28,80,44,10),K),F(''.join(rr(18.500+i*11,y,8,7,2) for y in (36,46.500) for i in range(6))+rr(30,58,40,7,2.5),D,h=0))
sign('preferences-desktop-touchpad preferences-desktop-gestures-touch preferences-desktop-touchscreen preferences-desktop-gestures-screenedges preferences-desktop-tablet',2,F(rr(14,21,72,58,11),K),S('M14 62H86M50 62V79',D,3.5,h=0,cap='butt',fine=1),F(disc(41,42,7),D,h=0))
sign('preferences-devices-printer preferences-devices-scanner preferences-avela-printers',0,F(rr(30,13,40,26,5),K,o=.75),F(rr(13,33,74,34,10),K),F(rr(28,55,44,31,5),K),S('M37 66H63M37 75H54',D,3.5,o=.5,h=0,fine=1),S('M28 55H72',D,2.5,h=0,cap='butt',fine=1),F(disc(75,44,3.5),D,h=0))
sign('preferences-system-disks preferences-smart-status',1,F(rr(14,29,72,42,11),K),S('M26 58H52',D,5,h=0),F(disc(72,58,4.5),D,h=0))
sign('preferences-desktop-gaming',2,F(PAD,K),F(rr(26,43.500,17,6,2)+rr(31.500,38,6,17,2),D,h=0),F(disc(66,43,4.2)+disc(74,51,4.2),D,h=0))
sign('preferences-desktop-thunderbolt',0,F(poly([(57,13),(26,55),(46,55),(41,87),(74,43),(53,43)],2.5),K))
# ---------- connections
sign('preferences-system-network preferences-system-network-ethernet preferences-system-network-dsl preferences-system-network-wakeonlan preferences-avela-network',1,S('M19 42a44 44 0 0 1 62 0M32 56a26 26 0 0 1 36 0',K,8.5),F(disc(50,71,7),K))
sign('preferences-system-network-proxy preferences-system-network-remote preferences-system-network-ntp preferences-system-network-ldap preferences-system-network-nis preferences-system-network-iscsi '+' '.join('preferences-web-browser-'+x for x in 'adblock cache cookies identification shortcuts stylesheets'.split()),2,F(ring(50,50,30,6),K),S('M21 50H79M50 21C35 35 35 65 50 79M50 21C65 35 65 65 50 79',K,4.5))
sign('preferences-system-network-server '+' '.join('preferences-system-network-server-'+x for x in SRV.split()),0,F(rr(16,19,68,27,8),K),F(rr(16,54,68,27,8),K),F(disc(29,32.500,4)+disc(29,67.500,4),D,h=0),S('M43 32.500H71M43 67.500H71',D,4.5,o=.5,h=0,fine=1))
sign('preferences-system-network-share preferences-system-network-share-windows preferences-system-network-sharing preferences-system-network-server-share preferences-system-network-server-share-windows',1,S('M31 50L68 29M31 50L68 71',K,6.5),F(disc(30,50,11.5)+disc(69,29,11.5)+disc(69,71,11.5),K))
sign('preferences-system-network-vpn',2,F(shield(50,50,54,66),K),F(rr(37,47,26,19,4.5),D,h=0),S('M42.500 47v-5a7.500 7.500 0 0 1 15 0v5',D,4.5,h=0))
sign('preferences-system-bluetooth preferences-avela-bluetooth',2,S('M34 35L64 63L50 77V23L64 37L34 65',K,7.5))
sign('preferences-kde-connect preferences-avela-phone',0,F(rr(31,12,38,76,11),K),F(rr(37,21,26,52,3),D,h=0),F(rr(45,78.500,10,3,1.5),D,h=0,fine=1))
sign('preferences-online-accounts',2,F(cloud(50,51,1.08),K),F(disc(52,46,6.500),D,h=0),F('M39 63a13 11 0 0 1 26 0z',D,h=0))
# ---------- the computer
sign('preferences-system-power-management preferences-avela-power',1,F(rr(13,30,64,40,11),K),F(rr(80,42,7,16,3),K),F(poly([(49,35),(34,53),(45,53),(41,66),(57,47),(46,47)],1),D,h=0))
sign('preferences-avela-doctor',2,F(poly([(39,19),(61,19),(61,39),(81,39),(81,61),(61,61),(61,81),(39,81),(39,61),(19,61),(19,39),(39,39)],4.5),K))
sign('preferences-devices-cpu preferences-devices-tree preferences-system-linux preferences-avela-about',0,S('M39 14V27M50 14V27M61 14V27M39 73V86M50 73V86M61 73V86M14 39H27M14 50H27M14 61H27M73 39H86M73 50H86M73 61H86',K,5.5),F(rr(26,26,48,48,9),K),F(rr(39,39,22,22,4),D,h=0))
sign('preferences-releasenotes preferences-avela-updates',1,F(ring(50,50,29.500,6.500),K),S('M50 66V37M38.500 47.500L50 36L61.500 47.500',K,7.5))
sign('preferences-system-backup preferences-avela-backup',2,S(arc(50,50,26,115,400),K,8.5),F(tri(*at(50,50,26,36),12.500,128,1.5),K),S('M50 36V51L60 57',K,6))
sign('preferences-avela-ready',0,S('M25 52L43 70L76 32',K,11.5))
sign('preferences-system-time',0,F(ring(50,50,30,6.500),K),S('M50 32V50L63 57',K,6.5))
sign('preferences-system-performance',1,S(arc(50,60,30,200,-20),K,8),S('M50 60L67 40',K,6.5),F(disc(50,60,7.500),K))
sign('preferences-system-login preferences-system-session-services preferences-system-services preferences-system-startup',2,S('M56 19H70a10 10 0 0 1 10 10V71a10 10 0 0 1-10 10H56',K,8),S('M17 50H56M43 36L57 50L43 64',K,8))
sign('preferences-security preferences-security-apparmor preferences-security-kerberos preferences-desktop-cryptography preferences-web-browser-ssl',0,F(shield(50,50,54,66),K),S('M36 50L46.500 60.500L64 39',D,7,h=0))
sign('preferences-security-firewall',1,F(''.join(rr(18,y,30,14,3.5)+rr(52,y,30,14,3.5) for y in (22,58))+rr(18,40,13,14,3.5)+rr(35,40,30,14,3.5)+rr(69,40,13,14,3.5),K))
sign('preferences-virtualization-vm preferences-virtualization-container preferences-virtualization-vm-install preferences-virtualization-vm-migrate preferences-virtualization-vm-new',2,S(ngon(50,50,31,6,90,2)+'M50 50V81M50 50L23.200 34.500M50 50L76.800 34.500',K,6))
# ---------- how it looks and moves
sign('preferences-desktop-accessibility',0,F(ring(50,50,31,6),K),F(disc(50,33,6),K),S('M34 44.500H66M50 44.500V58M50 58L42 73M50 58L58 73',K,6))
sign('preferences-desktop-effects preferences-desktop-animations preferences-desktop-launch-feedback preferences-system-splash '+' '.join('preferences-system-windows-effect-'+x for x in FX.split()),1,F(star(43,55,31,10.500,4,90,2),K),F(star(73,28,13.500,4.500,4,90,1),K))
sign('preferences-desktop-search preferences-desktop-baloo preferences-desktop-filter',2,F(ring(44,44,17.500,8),K),S('M59.500 59.500L77 77',K,10))
sign('preferences-desktop-cursors',0,F(poly([(28,16),(74,52),(53,55),(63,76),(53,81),(43,60),(28,74)],2.5),K))
sign('preferences-desktop-font preferences-desktop-font-installer',1,letters('A',19,27,48,K),letters('A',59,49,26,K,o=.6))
sign('preferences-desktop-icons',2,F(disc(34,35,14),K),F(rr(54,55,27,27,7),K),F(tri(34,70,15.500,90,3),K),F(star(67,34,15,6.500,5,90,1.5),K))
sign('preferences-desktop-notification-bell preferences-desktop-notification preferences-desktop-feedback',0,F('M50 15a5.500 5.500 0 0 1 5.500 4.500C66 22.500 71 31 71 42V54l7.500 10.500V69H21.500V64.500L29 54V42C29 31 34 22.500 44.500 19.500A5.500 5.500 0 0 1 50 15z',K),F('M40 74.500H60a10 9.500 0 0 1-20 0z',K))
sign('preferences-system-windows preferences-system-windows-actions preferences-system-windows-behavior preferences-system-windows-move preferences-desktop-theme-windowdecorations preferences-system-tabbox preferences-system-windows-switcher-big-icons '
    'preferences-system-windows-switcher-compact preferences-system-windows-switcher-thumbnail-grid preferences-system-windows-script-synchronizeskipswitcher preferences-system-windows-script-test preferences-tabs',1,F(rr(31,17,55,42,8),K,o=.5,h=0),F(rr(14,33,60,48,9),K),F('M14 47V42a9 9 0 0 1 9-9H65a9 9 0 0 1 9 9v5z',D,o=.3,h=0),F(disc(23.500,40,2.5)+disc(31.500,40,2.5),D,h=0,fine=1))
sign('preferences preferences-desktop-menu-edit preferences-document preferences-log preferences-git',2,S('M22 31H78M22 50H78M22 69H78',K,5.5,o=.6,h=0),F(disc(40,31,9.500)+disc(63,50,9.500)+disc(34,69,9.500),K))
sign('preferences-plugin',0,F('M28 36H36.500a10 10 0 1 1 14 0H59a7 7 0 0 1 7 7v8.500a10 10 0 1 1 0 14V74a7 7 0 0 1-7 7H28a7 7 0 0 1-7-7V43a7 7 0 0 1 7-7z',K))
