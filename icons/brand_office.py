"""Writing, tables, notes, books and mail."""
from brand import *
W='ffffff'
def lo(names,plate,*on): app(names,plate,F(doc(27,16,46,68,15),W),*on)
lo('libreoffice-startcenter libreoffice org.libreoffice.LibreOffice libreoffice-main soffice libreoffice7 libreoffice-still libreoffice-fresh','3cb84a 16892b',F(poly([(58,16),(73,31),(58,31)],1),'22a336',h=0))
lo('libreoffice-writer org.libreoffice.LibreOffice.writer libreoffice-writer-x org.libreoffice.LibreOffice.Writer lowriter','4a92e6 1f62ba',S('M35 39H65M35 49H65M35 59H65M35 69H52','2a72c8',4.2,h=0))
lo('libreoffice-calc org.libreoffice.LibreOffice.calc org.libreoffice.LibreOffice.Calc localc','4cb556 23862f',S('M35 37H65V71H35zM35 48.300H65M35 59.700H65M46 37V71','2c9a3a',3.4,h=0,cap='butt',join='miter'))
lo('libreoffice-impress org.libreoffice.LibreOffice.impress org.libreoffice.LibreOffice.Impress loimpress','ee7242 c4421f',*[F(rr(x,y,7.5,72-y,1),'d9541f',h=0) for x,y in ((35,58),(46.200,48),(57.500,39))])
lo('libreoffice-draw org.libreoffice.LibreOffice.draw org.libreoffice.LibreOffice.Draw lodraw','f4c33b d6950f',F(disc(43.500,48,9),'e0a010',h=0),F(poly([(45,72),(67,72),(56,53)],1),'f0b72a',h=0))
lo('libreoffice-base org.libreoffice.LibreOffice.base org.libreoffice.LibreOffice.Base lobase','a268cc 733aa3',F('M37 44v22a13 5 0 0 0 26 0V44z','8a4dba',h=0),F(disc(50,44,13,5),'b98ad8',h=0),S('M37 55a13 5 0 0 0 26 0',W,2,h=0,fine=1))
lo('libreoffice-math org.libreoffice.LibreOffice.math org.libreoffice.LibreOffice.Math lomath','8f959d 646a72',S('M34 56l4.500-2 5.500 13 7-29h15','596069',3.8,h=0))
L3=lambda y: poly([(50,y-13),(80,y),(50,y+13),(20,y)],3)
app('onlyoffice-desktopeditors org.onlyoffice.desktopeditors onlyoffice ONLYOFFICE onlyoffice-desktopeditors-x DesktopEditors','f8f6f3 e5e1db',F(L3(66),'4cb8f2 2a94dc'),F(L3(51),'9bd84a 79b82a'),F(L3(36),'ff7a45 ee5220'))
app('wps-office-wps wps-office com.wps.Office wps wps-office2019-wpsmain wps-office-prometheus','ee4a40 c9271f',letters('W',21.5,29,42,W))
app('calibre calibre-gui com.calibre_ebook.calibre calibre-ebook-viewer calibre-ebook-edit calibre-viewer','f3ead8 dccdb0',F(rr(24,25,15,56,2.5),'8a5a2e 6a4220'),F(rr(42,19,15,62,2.5),'bd8140 96602a'),F(rr(60,29,16,52,2.5),'6f4526 4f2f18'),
    F(rr(24,34,15,6),'e9d9b8',h=0,fine=1),F(rr(42,29,15,6),'f3e6c8',h=0,fine=1),F(rr(60,39,16,6),'d9c7a2',h=0,fine=1))
app('obsidian md.obsidian.Obsidian obsidian-md Obsidian','2e2740 18131f',F(poly([(44,13),(66,22),(79,49),(62,85),(37,88),(21,60),(30,33)],3),'a47bf5 6a3dcf'),F(poly([(44,13),(66,22),(54,45),(30,33)]),'d1b8ff',o=.55,h=0),F(poly([(54,45),(79,49),(62,85)]),'4a22a8',o=.45,h=0,fine=1))
app('notion notion-app notion-app-enhanced notion-snap-reborn Notion notion-desktop','fbfaf8 e7e4de',S(rr(23.500,23.500,53,53,7),'1c1c1c',5.5),letters('N',36,33.500,33,'1c1c1c'))
app('logseq com.logseq.Logseq Logseq logseq-desktop','0d3b47 05222b',F(disc(41,61,15,12),'8fd0cf 5fb0b0'),F(disc(65,42,10.5,9),'8fd0cf 5fb0b0'),F(disc(37,32,7,6),'8fd0cf 5fb0b0'))
app('joplin net.cozic.joplin_desktop joplin-desktop @joplinapp-desktop Joplin','2a84e6 0f5fc0',letters('J',34,26,48,W))
app('zotero org.zotero.Zotero zotero-bin Zotero','d8404c ac1f2c',letters('Z',32.500,27,46,W))
app('anki net.ankiweb.Anki anki-bin Anki','4aaef6 1f80d8',F(rr(22,24,42,56,6),'dcecfb'),F(rr(36,20,42,56,6),W),F(star(57,48,14,6,5,90,1.5),'3f9cf0 1f78d0',h=0))
app('thunderbird org.mozilla.Thunderbird thunderbird-esr net.thunderbird.Thunderbird betterbird eu.betterbird.Betterbird thunderbird-beta Mail','2f8ff5 0b50c4',
    F('M15 50A35 35 0 0 1 80 31C70 24 56 23 45 29C34 35 28 46 29 58C29 66 33 73 38 78C24 73 15 62 15 50z','/7cc8ff 2f9bff',o=.95),F(rr(31,38,50,36,6),W),S('M34 42l22 17 22-17','2a7fe0',4.5,h=0))
app('proton-mail protonmail-bridge ch.proton.bridge-gui proton-mail-bridge me.proton.Mail protonmail-desktop Proton-Mail electron-mail','7a5cff 5330e0',F(rr(19,29,62,44,8),W),S('M22 34l28 23 28-23','6d4aff',5.5,h=0))
