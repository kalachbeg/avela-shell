"""The signs of the settings: Avela's own pages (avela-set-<page>) and KDE's preferences."""
from brand import *
from brand_tools import key
from brand_games import PAD
W='ffffff'
BLUE='3d95f0 1d66d0'; SKY='52b4f2 2585dc'; TEAL='22b3a6 128a80'; GREEN='4cc264 269a40'; MINT='3cc6a4 189c7c'; YELLOW='f7c843 e29a12'; ORANGE='f89a3e ea6c1a'; RED='f25a50 d02e2c'; PINK='f0608c d23a68'
PURPLE='9a6fe0 7046c0'; INDIGO='6b78f0 4650d2'; GREY='8590a0 596474'; SLATE='4d5a6a 2f3945'; INK='3a3f47 1f2327'; BONE='f3efe8 ddd6ca'
FX='coverswitch dialog-parent dimscreen eyeonscreen fadedesktop fade fadingpopups flipswitch frozenapp fullscreen glide login logout magiclamp maximize minimize scale slide squash translucency windowaperture'
SRV='boot dhcp dns ftp installation iscsi kerberos ldap mail nis slp web'
# ---------- personal
app('preferences-desktop-theme preferences-desktop-theme-global preferences-desktop-plasma-theme preferences-desktop-theme-applications preferences-gtk-config avela-set-look','\\8470f2 dc5aa8',
    S('M59 41L80 20',W,8.5),F('M53 47C45 43 35 47 33 57C32 65 27 70 20 72C30 81 47 79 55 69C59 63 59 53 53 47z',W))
app('preferences-desktop-color preferences-desktop-display-color',BONE,*[F(disc(*at(50,52,14,a),17.5),c,o=.93) for a,c in ((90,'f4635c e23a3a'),(210,'5cc05a 2f9a45'),(330,'4a9cf0 1f66c4'))])
app('preferences-desktop-wallpaper avela-set-wallpaper',SKY,F(disc(67,32,9),W),F(poly([(12,77),(37,40),(52,60),(61,50),(88,77)],3.5),W))
app('preferences-desktop-plasma preferences-desktop avela-set-desktop',TEAL,F(rr(14,21,72,54,10),W),F(rr(22,29,56,5.500,2.5),'128a80',o=.6,h=0,fine=1),F(rr(32,58,36,9,4.5),'128a80',h=0))
app('preferences-desktop-virtual preferences-desktop-activities preferences-desktop-navigation','7a8cf5 4c5cd8',F(rr(19,19,28,28,7),W),F(rr(53,19,28,28,7)+rr(19,53,28,28,7)+rr(53,53,28,28,7),W,o=.5,h=0))
app('preferences-desktop-default-applications preferences-desktop-filetype-association avela-set-programs',YELLOW,F(star(50,52,34,15,5,90,3),W))
app('avela-set-software',PURPLE,F(rr(19,19,27,27,7)+rr(54,19,27,27,7)+rr(19,54,27,27,7),W),S('M67.500 57V78M57 67.500H78',W,7.5))
app('preferences-system-users preferences-desktop-user avela-set-account','7389ab 465a78',F(disc(50,36,14.500),W),F('M21 81a29 25 0 0 1 58 0z',W))
app('preferences-desktop-user-password preferences-system-user-sudo',SLATE,*key('f7c843 e29a12'))
app('preferences-desktop-locale',PURPLE,S('M27 18V84',W,7),F('M30.500 22C44 15 54 30 76 22V55C54 63 44 48 30.500 55z',W))
# ---------- devices
app('preferences-desktop-display preferences-desktop-display-randr preferences-desktop-screensaver avela-set-screen',INDIGO,F(rr(13,19,74,50,9),W),F(rr(43,68,14,9,0),'dfe3fb',h=0),F(rr(29,76,42,7.500,3.5),W))
app('preferences-desktop-sound preferences-desktop-multimedia preferences-desktop-text-to-speech avela-set-sound',PINK,F(poly([(18,40),(32,40),(50,25),(50,75),(32,60),(18,60)],3),W),S('M61 38a16 16 0 0 1 0 24M69 27a31 31 0 0 1 0 46',W,7))
app('preferences-desktop-mouse preferences-desktop-peripherals preferences-scroll avela-set-input',GREY,F(rr(30,14,40,72,20),W),S('M50 14V46','596474',3.5,h=0,cap='butt',fine=1),F(rr(46,24,8,15,4),'596474',h=0))
app('preferences-desktop-keyboard preferences-desktop-keyboard-shortcut',SLATE,F(rr(10,28,80,44,10),W),F(''.join(rr(18.500+i*11,y,8,7,2) for y in (36,46.500) for i in range(6))+rr(30,58,40,7,2.5),'2f3945',h=0))
app('preferences-desktop-touchpad preferences-desktop-gestures-touch preferences-desktop-touchscreen preferences-desktop-gestures-screenedges preferences-desktop-tablet',PURPLE,F(rr(14,21,72,58,11),W),S('M14 62H86M50 62V79','7046c0',3.5,h=0,cap='butt',fine=1),F(disc(41,42,7),'7046c0',h=0))
app('preferences-devices-printer preferences-devices-scanner avela-set-printers',SLATE,F(rr(30,13,40,26,5),'dfe5ec'),F(rr(13,33,74,34,10),W),F(rr(28,55,44,31,5),W),S('M37 66H63M37 75H54','8a96a3',3.5,h=0,fine=1),S('M28 55H72','2f3945',2.5,h=0,cap='butt',fine=1),F(disc(75,44,3.5),'4cc264',h=0))
app('preferences-system-disks preferences-smart-status',GREY,F(rr(14,29,72,42,11),W),S('M26 58H52','596474',5,h=0),F(disc(72,58,4.5),'4cc264',h=0))
app('preferences-desktop-gaming','8a5fe0 6238c0',F(PAD,W),F(rr(26,43.500,17,6,2)+rr(31.500,38,6,17,2),'6238c0',h=0),F(disc(66,43,4.2)+disc(74,51,4.2),'6238c0',h=0))
app('preferences-desktop-thunderbolt',YELLOW,F(poly([(57,13),(26,55),(46,55),(41,87),(74,43),(53,43)],2.5),W))
# ---------- connections
app('preferences-system-network preferences-system-network-ethernet preferences-system-network-dsl preferences-system-network-wakeonlan avela-set-network',BLUE,S('M19 42a44 44 0 0 1 62 0M32 56a26 26 0 0 1 36 0',W,8.5),F(disc(50,71,7),W))
app('preferences-system-network-proxy preferences-system-network-remote preferences-system-network-ntp preferences-system-network-ldap preferences-system-network-nis preferences-system-network-iscsi '+' '.join('preferences-web-browser-'+x for x in 'adblock cache cookies identification shortcuts stylesheets'.split()),
    SKY,F(ring(50,50,30,6),W),S('M21 50H79M50 21C35 35 35 65 50 79M50 21C65 35 65 65 50 79',W,4.5))
app('preferences-system-network-server '+' '.join('preferences-system-network-server-'+x for x in SRV.split()),SLATE,F(rr(16,19,68,27,8),W),F(rr(16,54,68,27,8),W),F(disc(29,32.500,4)+disc(29,67.500,4),'4cc264',h=0),S('M43 32.500H71M43 67.500H71','8a96a3',4.5,h=0,fine=1))
app('preferences-system-network-share preferences-system-network-share-windows preferences-system-network-sharing preferences-system-network-server-share preferences-system-network-server-share-windows',TEAL,S('M31 50L68 29M31 50L68 71',W,6.5),F(disc(30,50,11.5)+disc(69,29,11.5)+disc(69,71,11.5),W))
app('preferences-system-network-vpn',GREEN,F(shield(50,50,54,66),W),F(rr(37,47,26,19,4.5),'269a40',h=0),S('M42.500 47v-5a7.500 7.500 0 0 1 15 0v5','269a40',4.5,h=0))
app('preferences-system-bluetooth avela-set-bluetooth','4a7ff5 2452d8',S('M34 35L64 63L50 77V23L64 37L34 65',W,7.5))
app('preferences-kde-connect avela-set-phone',ORANGE,F(rr(31,12,38,76,11),W),F(rr(37,21,26,52,3),'f08a2e',h=0),F(rr(45,78.500,10,3,1.5),'f08a2e',h=0,fine=1))
app('preferences-online-accounts',SKY,F(cloud(50,51,1.08),W),F(disc(52,46,6.500),'2585dc',h=0),F('M39 63a13 11 0 0 1 26 0z','2585dc',h=0))
# ---------- the computer
app('preferences-system-power-management avela-set-power',GREEN,F(rr(13,30,64,40,11),W),F(rr(80,42,7,16,3),W),F(poly([(49,35),(34,53),(45,53),(41,66),(57,47),(46,47)],1),'269a40',h=0))
app('avela-set-doctor',RED,F(poly([(39,19),(61,19),(61,39),(81,39),(81,61),(61,61),(61,81),(39,81),(39,61),(19,61),(19,39),(39,39)],4.5),W))
app('preferences-devices-cpu preferences-devices-tree preferences-system-linux avela-set-about',INK,S('M39 14V27M50 14V27M61 14V27M39 73V86M50 73V86M61 73V86M14 39H27M14 50H27M14 61H27M73 39H86M73 50H86M73 61H86',W,5.5),F(rr(26,26,48,48,9),W),F(rr(39,39,22,22,4),'2b2f36',h=0))
app('preferences-releasenotes avela-set-updates','22b4d0 0a86a8',F(ring(50,50,29.500,6.500),W),S('M50 66V37M38.500 47.500L50 36L61.500 47.500',W,7.5))
app('preferences-system-backup avela-set-backup','8a72f0 5a44d0',S(arc(50,50,26,115,400),W,8.5),F(tri(*at(50,50,26,36),12.500,128,1.5),W),S('M50 36V51L60 57',W,6))
app('avela-set-ready',MINT,S('M25 52L43 70L76 32',W,11.5))
app('preferences-system-time',ORANGE,F(ring(50,50,30,6.500),W),S('M50 32V50L63 57',W,6.5))
app('preferences-system-performance',TEAL,S(arc(50,60,30,200,-20),W,8),S('M50 60L67 40',W,6.5),F(disc(50,60,7.500),W))
app('preferences-system-login preferences-system-session-services preferences-system-services preferences-system-startup',INDIGO,S('M56 19H70a10 10 0 0 1 10 10V71a10 10 0 0 1-10 10H56',W,8),S('M17 50H56M43 36L57 50L43 64',W,8))
app('preferences-security preferences-security-apparmor preferences-security-kerberos preferences-desktop-cryptography preferences-web-browser-ssl',GREEN,F(shield(50,50,54,66),W),S('M36 50L46.500 60.500L64 39','269a40',7,h=0))
app('preferences-security-firewall','f4703a d8481a',F(''.join(rr(18,y,30,14,3.5)+rr(52,y,30,14,3.5) for y in (22,58))+rr(18,40,13,14,3.5)+rr(35,40,30,14,3.5)+rr(69,40,13,14,3.5),W))
app('preferences-virtualization-vm preferences-virtualization-container preferences-virtualization-vm-install preferences-virtualization-vm-migrate preferences-virtualization-vm-new',INDIGO,S(ngon(50,50,31,6,90,2)+'M50 50V81M50 50L23.200 34.500M50 50L76.800 34.500',W,6))
# ---------- how it looks and moves
app('preferences-desktop-accessibility',BLUE,F(ring(50,50,31,6),W),F(disc(50,33,6),W),S('M34 44.500H66M50 44.500V58M50 58L42 73M50 58L58 73',W,6))
app('preferences-desktop-effects preferences-desktop-animations preferences-desktop-launch-feedback preferences-system-splash '+' '.join('preferences-system-windows-effect-'+x for x in FX.split()),'\\f0609a f79a3a',F(star(43,55,31,10.500,4,90,2),W),F(star(73,28,13.500,4.500,4,90,1),W))
app('preferences-desktop-search preferences-desktop-baloo preferences-desktop-filter',ORANGE,F(ring(44,44,17.500,8),W),S('M59.500 59.500L77 77',W,10))
app('preferences-desktop-cursors',INK,F(poly([(28,16),(74,52),(53,55),(63,76),(53,81),(43,60),(28,74)],2.5),W))
app('preferences-desktop-font preferences-desktop-font-installer',SLATE,letters('A',19,27,48,W),letters('A',59,49,26,'aeb9c6'))
app('preferences-desktop-icons','\\f4635c f7a53c',F(disc(34,35,14),W),F(rr(54,55,27,27,7),W),F(tri(34,70,15.500,90,3),W),F(star(67,34,15,6.500,5,90,1.5),W))
app('preferences-desktop-notification-bell preferences-desktop-notification preferences-desktop-feedback',RED,F('M50 15a5.500 5.500 0 0 1 5.500 4.500C66 22.500 71 31 71 42V54l7.500 10.500V69H21.500V64.500L29 54V42C29 31 34 22.500 44.500 19.500A5.500 5.500 0 0 1 50 15z',W),F('M40 74.500H60a10 9.500 0 0 1-20 0z',W))
app('preferences-system-windows preferences-system-windows-actions preferences-system-windows-behavior preferences-system-windows-move preferences-desktop-theme-windowdecorations preferences-system-tabbox preferences-system-windows-switcher-big-icons '
    'preferences-system-windows-switcher-compact preferences-system-windows-switcher-thumbnail-grid preferences-system-windows-script-synchronizeskipswitcher preferences-system-windows-script-test preferences-tabs',
    SKY,F(rr(31,17,55,42,8),W,o=.5,h=0),F(rr(14,33,60,48,9),W),F('M14 47V42a9 9 0 0 1 9-9H65a9 9 0 0 1 9 9v5z','2585dc',o=.3,h=0),F(disc(23.500,40,2.5)+disc(31.500,40,2.5),'2585dc',h=0,fine=1))
app('preferences preferences-desktop-menu-edit preferences-document preferences-log preferences-git',GREY,S('M22 31H78M22 50H78M22 69H78','d5dbe3',5.5),F(disc(40,31,9.500)+disc(63,50,9.500)+disc(34,69,9.500),W))
app('preferences-plugin',GREEN,F('M28 36H36.500a10 10 0 1 1 14 0H59a7 7 0 0 1 7 7v8.500a10 10 0 1 1 0 14V74a7 7 0 0 1-7 7H28a7 7 0 0 1-7-7V43a7 7 0 0 1 7-7z',W))
