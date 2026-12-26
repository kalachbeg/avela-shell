"""What comes with a desktop: terminal, settings, files, system tools."""
from brand import *
W='ffffff'
app('konsole org.kde.konsole Konsole','343a41 1c1f23',S('M25 33L43 49.500L25 66','59c4f6',9.5),F(rr(50,59.500,25,9,3),'f1f3f4'),k=1.1)
app('systemsettings org.kde.systemsettings systemsettings5 kcontrol','eef1f4 ccd3da',F(gear(50,50,34,25.5,8,.5,11),'64717e 46515c'),F(ring(50,50,11.5,5),'3daee9',h=0))
SLATE='4d5a6a 2f3945'; INK='3a3f47 1f2327'; BONE='f3efe8 ddd6ca'; KDE='3daee9 1d86c4'
# ---------- downloads and sharing
app('qbittorrent org.qbittorrent.qBittorrent qBittorrent qbittorrent-nox','5aa7f0 2a6fd0',S(disc(36,52,10.5)+'M46.500 42V78',W,6.5),S(disc(65,52,10.5)+'M54.500 22V62',W,6.5))
app('transmission com.transmissionbt.Transmission transmission-gtk transmission-qt transmission-remote-gtk fragments de.haeckerfelix.Fragments','e8463c bd241f',S('M32 30V72M50 28V72M68 28V72M32 50H68',W,6.5),F(disc(32,27,9),W))
app('ktorrent org.kde.ktorrent kget org.kde.kget','4fb86a 2a9248',S('M50 20V58M35 45l15 15 15-15',W,8.5),F(rr(22,70,56,9,4.5),W))
app('deluge org.deluge_torrent.deluge deluge-gtk Deluge','f3f6fa dbe3ec',F(drop(50,56,24),'5aa7f0 1f5fc4'),S(arc(50,56,14,200,270),W,4.5,h=0,fine=1))
app('localsend org.localsend.localsend_app localsend_app LocalSend','14a39a 0b7a73',S(arc(50,50,27,68,-248),W,7.5),F(disc(50,50,11),W))
app('syncthing syncthing-gtk com.github.zocker_160.SyncThingy syncthingtray io.github.martchus.syncthingtray syncthing-ui syncthing-start','3fa9f0 0a78d0',F(ring(50,50,28,6),W),S('M50 52L33 30M50 52L74 44M50 52L42 75',W,5),F(disc(50,52,7.5)+disc(33,30,6.5)+disc(74,44,6.5)+disc(42,75,6.5),W))
app('kdeconnect org.kde.kdeconnect.app org.kde.kdeconnect kdeconnect-app org.kde.kdeconnect.daemon org.kde.kdeconnect-settings kdeconnect-indicator org.gnome.Shell.Extensions.GSConnect',INK,F(rr(31,13,38,74,9),W),F(rr(36.500,22,27,50,2.5),'2b3340',h=0),
    S('M43.500 52a8 8 0 0 1 13 0M39 46a14 14 0 0 1 22 0','f67400',4,h=0,fine=1),F(disc(50,58,3.5),'f67400',h=0))
# ---------- keys and passwords
def key(c,x=0,y=0): return [F(ring(35+x,65+y,10.5,7.5),c),S(f'M{43.5+x} {56.5+y}L{72+x} {28+y}M{59.5+x} {40.5+y}l7.500 7.500M{69+x} {31+y}l6 6',c,7.5,cap='butt')]
app('keepassxc org.keepassxc.KeePassXC keepassxc-proxy KeePassXC keepass keepass2 org.keepass.KeePass','6cb04f 3f8a2a',*key(W))
app('bitwarden com.bitwarden.desktop bitwarden-desktop Bitwarden','3a86f8 175ddc',F(shield(50,50,52,62),W),F('M50 26.500L31 33V50C31 61.500 40 69.500 50 74z','2a6fe6',h=0))
app('1password com.onepassword.OnePassword 1Password 1password-beta','f7f8fa dfe4ea',F(disc(50,50,33),'2a94ff 0a66e0'),F(ring(50,50,23,4.5),W,h=0),F(rr(45,36,10,28,3.5),W,h=0))
app('proton-pass me.proton.Pass ProtonPass proton-pass-bin','241e44 100c22',F(ngon(41,50,25,4,90,7),'b79aff 6d4aff'),F(ngon(64,50,17,4,90,5),'ffc3a0 f08fa4'))
app('seahorse org.gnome.seahorse.Application kleopatra org.kde.kleopatra kgpg org.kde.kgpg gnome-keyring',BONE,*key('efb93f c98a14'))
app('kwalletmanager org.kde.kwalletmanager5 kwalletmanager5 org.kde.kwalletmanager kwallet',BONE,F(rr(18,29,64,46,9),'9a6a44 71482a'),F('M18 44V38a9 9 0 0 1 9-9h46a9 9 0 0 1 9 9v6z','b98558',h=0),F(rr(57,45,29,15,7.5),'c79463 a87545'),F(disc(66,52.500,3.5),'5f3c22',h=0))
# ---------- clouds and networks
app('nextcloud com.nextcloud.desktopclient.nextcloud nextcloud-client Nextcloud nextcloud-desktop owncloud com.owncloud.desktopclient.owncloud','2a94e6 0a62c4',F(ring(50,50,13,7),W),F(ring(23.500,50,6,5),W),F(ring(76.500,50,6,5),W))
DIA=lambda x,y: poly([(x-14,y),(x,y-9),(x+14,y),(x,y+9)],1)
app('dropbox com.dropbox.Client dropbox-client Dropbox nautilus-dropbox maestral com.github.samschott.maestral','3d8bff 0052e0',F(DIA(36,31)+DIA(64,31)+DIA(36,50)+DIA(64,50)+DIA(50,69.500),W))
app('megasync nz.mega.MEGAsync mega megasync-bin MEGAsync','f04a44 d21f26',letters('M',31.500,30,40,W))
app('onedrive onedrivegui abraunegg-onedrive onedriver com.github.jstaf.onedriver OneDriveGUI','f6f8fb e2e8f0',F(cloud(60,45,.8),'1f7fe0 0a50a8'),F(cloud(46,56,1),'4fb0f8 1f86e6'))
app('google-drive com.google.Drive google-drive-ocamlfuse grive insync','f8f6f3 e5e1db',F(poly([(38,18),(50,39),(26,81),(14,60)]),'2ea86a'),F(poly([(38,18),(62,18),(88,63),(64,63)]),'fcc934'),F(poly([(38,63),(88,63),(76,84),(26,84)]),'3f86f5'))
app('protonvpn-app com.protonvpn.www protonvpn proton-vpn-gtk-app protonvpn-gui ProtonVPN','221c40 0e0a1f',F(poly([(21,24),(79,45),(34,82)],7),'>8f6bff 3fd6b6'))
app('nordvpn com.nordvpn.NordVPN nordvpn-gui NordVPN','4f8dff 2a5fe0',F(poly([(15,75),(39,30),(51,50),(60,37),(85,75),(69,75),(59,57),(50,72),(40,53),(30,75)],1.5),W))
app('tailscale com.tailscale.tailscale trayscale dev.deedles.Trayscale tailscale-systray ktailctl org.fkoehler.KTailctl','2c2c30 131315',F(''.join(disc(x,y,6.8) for x,y in ((28,28),(50,28),(72,28),(28,72),(72,72))),W,o=.28,h=0),F(''.join(disc(x,y,6.8) for x,y in ((28,50),(50,50),(72,50),(50,72))),W))
app('anydesk com.anydesk.Anydesk AnyDesk','f4504a d92a2a',F(tri(70,50,19,0,2),W,o=.72),F(ngon(42,50,26,4,0,2.5),W))
app('teamviewer com.teamviewer.TeamViewer TeamViewer teamviewer15','2a98ff 0a64e0',F(rr(18,18,64,64,15),W),S('M36 50H64','0a6fe6',6.5,h=0,cap='butt'),F(tri(33,50,11,180,1.5)+tri(67,50,11,0,1.5),'0a6fe6',h=0))
app('rustdesk com.rustdesk.RustDesk RustDesk','3a9cf8 0a62d0',S(arc(50,50,24,155,-5)+arc(50,50,24,-25,-185),W,11.5))
app('remmina org.remmina.Remmina Remmina krdc org.kde.krdc vinagre org.gnome.Connections gnome-connections','4a9cf0 1f66c4',S('M19 30L39 50L19 70M81 30L61 50L81 70',W,9.5))
# ---------- machines inside the machine
app('virtualbox org.virtualbox.VirtualBox virtualbox-qt VirtualBox Oracle-VM-VirtualBox','eaf0f6 cdd8e3',*[F(d,c) for d,c in zip(cube(50,51,35),('7ab6f5 5a98e6','2f74d6','1c4fa6'))],letters('VM',33,57,13,W,h=0,fine=1))
app('virt-manager org.virt_manager.virt-manager virt-viewer remote-viewer qemu org.qemu.QEMU quickemu quickgui',SLATE,F(rr(15,22,70,48,7),'eef2f6'),F(rr(21,28,58,36,3),'4a9cf0 1f66c4',h=0),F(rr(44,42,30,17,2.5),W,h=0),F(rr(43,70,14,7,0),'c9d2db'),F(rr(31,76,38,6.5,3),'eef2f6'))
app('gnome-boxes org.gnome.Boxes Boxes','6a8fe6 3a5fc4',S(ngon(50,50,31,6,90,2)+'M50 50V81M50 50L23.200 34.500M50 50L76.800 34.500',W,5.5))
app('vmware-workstation com.vmware.Workstation vmware vmware-player vmplayer vmware-workstation-pro','eef1f4 d5dbe2',F(rr(18,32,42,42,9),'f7a13a e07a10'),F(rr(40,22,42,42,9),'5a9ee6 2a6fc8',o=.93),F(rr(49,31,24,24,4),W,o=.9,h=0))
# ---------- disks
def rays(names,plate,c,hub):
    """what fills a disk, as rings of slices"""
    app(names,plate,*[F(sector(50,50,35,a-2,b+2,24),q) for a,b,q in ((90,32,c[3]),(32,-20,c[0]),(-20,-78,c[4]),(-130,-200,c[2]),(-200,-270,c[5]))],
        *[F(sector(50,50,21.500,a-2.500,b+2.500,10),q) for a,b,q in ((90,-20,c[0]),(-20,-130,c[1]),(-130,-270,c[2]))],F(disc(50,50,7),hub))
rays('filelight org.kde.filelight Filelight',INK,('f25f5c','f7b538','5cc05a','ff8a3c','3daee9','8a63d2'),'eef1f4')
rays('baobab org.gnome.baobab disk-usage-analyzer qdirstat ncdu',BONE,('3f86f5','2ea8a0','f7903c','7ab6f5','f2c94c','5a6fd6'),'4d5a6a')
app('partitionmanager org.kde.partitionmanager kde-partitionmanager','eef1f4 d0d7de',*[F(sector(50,50,33,a-2,b+2,10),c) for a,b,c in ((90,-40,'3daee9 1d86c4'),(-40,-150,'f7a13a e07a10'),(-150,-270,'5cc05a 2f9a45'))],F(disc(50,50,5.5),'64717e'))
app('gparted org.gnome.GParted gparted-pkexec GParted',SLATE,F(rr(14,27,72,46,9),'eef2f6 c9d1d9'),F(rr(21,35,24,17,3.5),'f7903c',h=0),F(rr(47,35,15,17,3.5),'5cc05a',h=0),F(rr(64,35,15,17,3.5),'3f86f5',h=0),S('M23 62H50','8a96a3',4,h=0,fine=1),F(disc(73,62,3.5),'5cc05a',h=0,fine=1))
app('gnome-disks org.gnome.DiskUtility gnome-disk-utility org.gnome.DiskUtility.desktop kdiskfree org.kde.kdf','5d6670 3a424a',F(rr(22,15,56,70,8),'e4e8ec c5ccd3'),F(disc(50,41,19.500),W,h=0),F(ring(50,41,12,1.5),'b5bec7',h=0,fine=1),F(disc(50,41,5),'7a8691',h=0),
    S('M65 71L54 48','5d6670',4.5,h=0),F(disc(65,71,5.5),'5d6670',h=0))
app('balena-etcher com.balena.Etcher balenaEtcher balena-etcher-electron etcher','2a3140 151a24',*[F(d,c) for d,c in zip(cube(50,50,34),('c5f55a a3e635','6cc82a','3f9e1f'))])
app('k3b org.kde.k3b brasero org.gnome.Brasero xfburn',INK,F(disc(50,47,32)+hole(50,47,8),'f1f4f7 c3ccd6'),F(sector(50,47,32,75,35,8)+sector(50,47,32,-105,-145,8),W,o=.7,h=0,fine=1),F(drop(66,70,13),'ffb02e f0431f'),F(drop(66,73,6.5),'ffe680',h=0,fine=1))
app('isoimagewriter org.kde.isoimagewriter usbimager popsicle com.system76.Popsicle mintstick gnome-multi-writer org.gnome.MultiWriter impression io.gitlab.adhami3310.Impression ventoy','3aa7e6 1d78c4',
    F(rr(40,15,20,22,3),'d5e3ee'),F(rr(44,20,4.500,6,1)+rr(51.500,20,4.500,6,1),'1d78c4',h=0,fine=1),F(rr(34,33,32,52,7),W),S('M50 44V68M41 60l9 9 9-9','1d78c4',5.5,h=0))
app('timeshift timeshift-gtk timeshift-launcher Timeshift-gtk',INK,S(arc(50,50,27,115,400),'f4564a d92a2a',8.5),F(tri(*at(50,50,27,36),12,128,1.5),'f4564a d92a2a'),S('M50 35V51L60 57',W,5.5))
app('deja-dup org.gnome.DejaDup pika-backup org.gnome.World.PikaBackup vorta com.borgbase.Vorta backintime-qt kup',BONE,F(rr(28,74,11,9,2)+rr(61,74,11,9,2),'48515b'),F(rr(19,18,62,60,9),'7a8591 525c67'),F(rr(26,25,48,46,5),'97a2ad',h=0),
    F(ring(50,48,10,4.5),W,h=0),S('M50 38V30M60 48h8M50 58v8M40 48h-8',W,4,h=0,fine=1))
# ---------- looking after the system
app('flameshot org.flameshot.Flameshot Flameshot ksnip org.ksnip.ksnip','f4ecfb dccdf0',F('M52 14C56 28 76 38 76 58a26 26 0 0 1-52 0C24 46 31 40 36 32C38 40 42 44 46 44C44 34 46 22 52 14z','c06af0 7a2fc8'),F(ring(50,60,9,5.5),W,h=0))
app('btop htop bpytop bashtop gotop glances nvtop',INK,*[F(rr(19+i*13.200,78-h,9,h,3),c) for i,(h,c) in enumerate(((26,'5ad1e6'),(44,'5a9ee6'),(34,'8a7be6'),(56,'c46ad6'),(40,'f0609a')))],S('M17 22H83','5b6470',3,h=0,fine=1))
app('nvidia-settings nvidia nvidia-smi com.leinardi.gwe gwe nvidia-x-server-settings','26282c 121315',F(rr(46,24,38,52,5),'8fd400 6ea800'),S('M16 50C26 35 40 29.500 58 30M16 50C26 65 40 70.500 58 70','8fd400 76b900',6.5),F(ring(48,50,9,6.5),W,h=0))
app('pamac-manager org.manjaro.pamac.manager pamac pamac-updater pamac-installer pamac-tray octopi octopi-notifier bauh synaptic','3fc867 1f9e45',F(poly([(21,38),(50,25),(79,38),(79,69),(50,83),(21,69)],3),W),S('M21 38L50 52L79 38M50 52V83','2fb057',4,h=0),S('M35.500 31.500L64.500 45','2fb057',4,h=0,fine=1))
app('plasmadiscover org.kde.discover plasma-discover org.gnome.Software gnome-software io.github.kolunmi.Bazaar',KDE,S('M38 40V32a12 12 0 0 1 24 0v8',W,5.5),F('M25 37H75l-3 40a6 6 0 0 1-6 5.500H34a6 6 0 0 1-6-5.500z',W),S('M50 46V66M41 58l9 9 9-9','1d86c4',5.5,h=0))
# ---------- what comes with KDE and GNOME
PAGE=doc(27,15,46,70,14)
app('kate org.kde.kate kwrite org.kde.kwrite org.gnome.TextEditor gnome-text-editor gedit org.gnome.gedit mousepad org.xfce.mousepad featherpad xed pluma','4aa3f0 1b6fd0',F(PAGE,W),S('M35 37H58M35 48H52M35 59H46','8fc2ee',4.2,h=0,fine=1),
    F(poly([(77,29,3),(86,38,3),(56,70,1),(43,74,2),(46,61,1)]),'ffb347 f07f1a'),F(poly([(46,61),(56,70),(43,74)]),'4d4037',h=0,fine=1))
app('okular org.kde.okular Okular',SLATE,F(PAGE,W),S('M35 30H58M35 39H52','c5cdd6',4,h=0,fine=1),F(ring(40,58,7.5,4.5)+ring(60,58,7.5,4.5),'e0483e',h=0),S('M47.500 57a2.500 2.500 0 0 1 5 0','e0483e',3.5,h=0))
app('evince org.gnome.Evince org.gnome.Papers papers atril xreader zathura org.pwmt.zathura qpdfview com.github.jeromerobert.pdfarranger','f0554a c22a26',F(PAGE,W),letters('PDF',34.400,45,13.5,'d93a32',h=0))
app('gwenview org.kde.gwenview org.gnome.Loupe loupe eog org.gnome.eog org.gnome.Shotwell shotwell nomacs org.nomacs.ImageLounge qimgv com.interversehq.qView',BONE,F(rr(15,22,70,56,8),W),F(rr(20,27,60,46,4),'9fd4ff 5aa9ee',h=0),F(disc(65,39,6.5),'ffe07a',h=0),
    F('M20 63L37 46L52 60L61 52L80 68V69a4 4 0 0 1-4 4H24a4 4 0 0 1-4-4z','4fae5c',h=0))
app('spectacle org.kde.spectacle gnome-screenshot org.gnome.Screenshot','3a8ee6 1c5fc0',S('M22 38V30a8 8 0 0 1 8-8h8M62 22h8a8 8 0 0 1 8 8v8M78 62v8a8 8 0 0 1-8 8h-8M38 78h-8a8 8 0 0 1-8-8v-8',W,6),F(disc(50,50,14),W),F(disc(50,50,7),'1c5fc0',h=0,fine=1))
app('elisa org.kde.elisa org.gnome.Music gnome-music juk org.kde.juk amarok org.kde.amarok audacious lollypop org.gnome.Lollypop io.bassi.Amberol amberol','\\3daee9 8a63d2 f25fa9',F(disc(44,66,11,9),W),S('M55 66V25c9 2 15 9 15 19',W,6.5))
app('ark org.kde.ark file-roller org.gnome.FileRoller peazip io.github.peazip.PeaZip xarchiver engrampa',SLATE,F(rr(21,34,58,48,7),'d9a05a b9772f'),F(rr(16,20,68,19,6),'eab877 d09248'),F(rr(46,20,8,34,0),'fbf3e4',h=0),F(rr(44,50,12,13,3),'fbf3e4',h=0),F(rr(47.500,54,5,5,1),'b9772f',h=0,fine=1))
app('kcalc org.kde.kcalc org.gnome.Calculator gnome-calculator qalculate-gtk io.github.Qalculate qalculate-qt io.github.Qalculate.qalculate-qt galculator speedcrunch','f79a3a e8721a',F(rr(25,14,50,72,9),W),F(rr(32,21,36,16,3.5),'3a4654',h=0),
    F(''.join(disc(x,y,4.2) for x in (37,50) for y in (48,60,72))+disc(63,48,4.2),'b5bec7',h=0),F(rr(58.800,55.800,8.400,20.400,4.2),'f0762a',h=0))
app('kcharselect org.kde.kcharselect org.gnome.Characters gnome-characters gucharmap org.gnome.font-viewer gnome-font-viewer',BONE,letters('A',27.500,31,50,'3a4654'),S('M52 24l11-9','f0762a',6.5))
app('skanlite org.kde.skanlite skanpage org.kde.skanpage simple-scan org.gnome.SimpleScan xsane naps2 com.naps2.Naps2','22ada2 14786f',F(poly([(17,57),(26,22),(83,36),(83,57)],3),'c9f0ec',o=.95),F(rr(14,56,72,22,6),W),F(rr(21,62.500,42,6,3),'4fd6c8',h=0),F(disc(73,65.500,3.5),'14786f',h=0,fine=1))
app('haruna org.kde.haruna dragonplayer org.kde.dragonplayer org.gnome.Totem totem org.gnome.Showtime showtime celluloid io.github.celluloid_player.Celluloid smplayer','\\7a6cf0 d24f9a',F(rr(17,25,66,50,10),W),F(tri(52,50,13,0,2.5),'a04fd0',h=0))
app('yakuake org.kde.yakuake guake tilda','343a41 1c1f23',S('M25 24L39 37L25 50','59c4f6',8.5),F(rr(46,45,22,7.5,3),'f1f3f4'),F(rr(14,64,72,6.5,3),'59c4f6'),F(tri(50,78,7,-90,1.5),'59c4f6'))
app('akregator org.kde.akregator liferea net.sourceforge.liferea rssguard io.github.martinrotter.rssguard io.gitlab.news_flash.NewsFlash newsflash','f79a3a ee6f1a',F(disc(30,70,8),W),S('M30 47a23 23 0 0 1 23 23M30 26a44 44 0 0 1 44 44',W,9.5))
def mail(names,plate,c): app(names,plate,F(rr(17,27,66,46,8),W),S('M21 33l29 24 29-24',c,5.5,h=0))
mail('kmail org.kde.kmail2 kmail2 kontact org.kde.kontact org.gnome.Evolution evolution claws-mail mailspring com.getmailspring.Mailspring','3a9ee6 1c6fc4','1c6fc4')
mail('geary org.gnome.Geary tutanota-desktop com.tutanota.Tutanota','f6c744 e09a14','d68a0a')
app('kolourpaint org.kde.kolourpaint pinta com.github.PintaProject.Pinta mypaint org.mypaint.MyPaint drawing com.github.maoschanz.drawing tuxpaint',SLATE,F(disc(50,50,33,29)+hole(37,62,6.5),'e6b77a c48a45'),F(disc(38,36,6),'f0483e',h=0),F(disc(55,31,6),'f7c531',h=0),F(disc(69,42,6),'4fb85a',h=0),F(disc(70,59,6),'3f86f5',h=0))
app('kinfocenter org.kde.kinfocenter hardinfo hardinfo2 cpu-x io.github.thetumultuousunicornofdarkness.cpu-x hwinfo','5a8fe6 2f5fc4',F(disc(50,50,32),W),F(disc(50,34.500,5.2),'2f5fc4',h=0),F(rr(45,44,10,25,3.5),'2f5fc4',h=0))
app('org.kde.plasma-systemmonitor plasma-systemmonitor ksysguard org.kde.ksysguard gnome-system-monitor org.gnome.SystemMonitor io.missioncenter.MissionCenter missioncenter net.nokyan.Resources resources stacer','2b3340 161b22',
    S('M14 30H86M14 70H86','3d4958',2.5,h=0,fine=1),S('M13 54H29L37 33L49 71L59 43L65 54H87','4fe08f 2fb86a',6.5))
app('kamoso org.kde.kamoso cheese org.gnome.Cheese org.gnome.Snapshot snapshot webcamoid guvcview','f26a78 d83a52',F(rr(37,20,26,14,5),W),F(rr(17,28,66,48,11),W),F(disc(50,52,15.500),'3a4654',h=0),F(disc(50,52,9),'6ab8f5 2a7fd6',h=0),F(disc(71,38,3),'f0c44a',h=0,fine=1))
app('konversation org.kde.konversation hexchat io.github.Hexchat quassel quasselclient polari org.gnome.Polari halloy org.squidowl.halloy weechat irssi','22ada2 14786f',S('M41 23L35 77M66 23L60 77M23 40H79M21 60H77',W,7.5))
app('gnome-tweaks org.gnome.tweaks com.mattjakeman.ExtensionManager extension-manager org.gnome.Extensions gnome-extensions-app ca.desrt.dconf-editor dconf-editor','8f6fd6 6a45b8',S('M22 31H78M22 50H78M22 69H78','d6c8f5',5.5),F(disc(40,31,9)+disc(63,50,9)+disc(34,69,9),W))
app('rhythmbox org.gnome.Rhythmbox3 org.gnome.Rhythmbox pavucontrol org.pulseaudio.pavucontrol pavucontrol-qt com.github.wwmm.easyeffects easyeffects','f6d32d e5a50a',F(rr(26,14,48,72,9),'3f444c 22252a'),F(disc(50,32,6.5),'b5bec7',h=0),F(disc(50,60,15),'d5dbe2',h=0),F(disc(50,60,7),'3a3f47',h=0))
app('gnome-maps org.gnome.Maps marble org.kde.marble','dff0d6 b9dcaa',S('M-5 62L40 40L62 70L105 48','ffffff',9,h=0),S('M30 -5L48 105','ffffff',7,h=0,fine=1),F('M50 82C37 63 29 53 29 41a21 21 0 0 1 42 0c0 12-8 22-21 41z','f4564a d22a2a'),F(disc(50,41,8),W,h=0),bleed=1)
app('gnome-weather org.gnome.Weather kweather org.kde.kweather','5ab0f0 2a80d8',F(disc(64,37,15),'ffd75a f5a81f'),F(cloud(46,59,.95),W))
app('gnome-clocks org.gnome.clocks kclock org.kde.kclock ktimer org.kde.ktimer kalarm org.kde.kalarm',INK,F(disc(50,50,32),W),S('M50 30V50L63 58','3a4654',5.5,h=0),F(disc(50,50,4),'f0483e',h=0))
app('gnome-calendar org.gnome.Calendar korganizer org.kde.korganizer org.kde.merkuro.calendar merkuro-calendar org.kde.merkuro',SLATE,F(rr(19,19,62,64,10),W),F('M19 40V29a10 10 0 0 1 10-10h42a10 10 0 0 1 10 10v11z','f4564a d22a2a',h=0),
    F(''.join(rr(x,y,8,7,2) for x in (29,46,63) for y in (48,62) if (x,y)!=(46,62)),'c5cdd6',h=0,fine=1),F(rr(46,62,8,7,2),'f0483e',h=0))
