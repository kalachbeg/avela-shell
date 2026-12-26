from lib import *
from apps import *
import apps
A=apps.A
# ---------- small glyphs, 24 box, colour c
def G(c,c2=None):
    c2=c2 or c; g={}
    g['doc']=P('M5 2h9l5 5v13a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2z',c)
    g['down']=L('M12 3v12M6.500 10.500L12 16l5.500-5.500M5 21h14',c,3)
    g['music']=C(7,18,3.500,c)+C(17,16,3.500,c)+L('M9.300 18V6l10-2.500V16',c,2.500)
    g['pic']=C(17,7,2.500,c)+P('M2 20l7-10 5 6 3-3 5 7z',c)
    g['video']=R(2,6,13,12,2.500,c)+P('M16.500 11l5.500-4v10l-5.500-4z',c)
    g['desk']=R(2,4,20,13,2,c)+R(7,19,10,2.500,1.2,c)
    g['home']=P('M12 2l11 9h-3v9a2 2 0 0 1-2 2h-3.500v-7h-5v7H6a2 2 0 0 1-2-2v-9H1z',c)
    g['share']=L('M7 12l10-6M7 12l10 6',c,2.500)+C(6,12,3.500,c)+C(18,5.500,3.500,c)+C(18,18.500,3.500,c)
    g['tmpl']=R(3,3,18,5,1.5,c)+R(3,10,8,11,1.500,c)+R(13,10,8,11,1.500,c)
    g['code']=L('M8 6l-6 6 6 6M16 6l6 6-6 6',c,3)
    g['git']=L('M7 6v12M7 14c8 0 10-2 10-6',c,2.500)+C(7,5,3,c)+C(7,19,3,c)+C(17,7,3,c)
    g['game']=P('M7 6h10c4 0 6 5 6 10 0 4-4 4-6 0H7c-2 4-6 4-6 0C1 11 3 6 7 6zM6 9v2H4v2h2v2h2v-2h2v-2H8V9zM15 12a1.500 1.500 0 1 0 3 0 1.500 1.500 0 1 0-3 0z',c)
    g['net']=R(8,2,8,6,1.500,c)+R(1,16,8,6,1.500,c)+R(15,16,8,6,1.500,c)+L('M12 8v4M5 16v-4h14v4',c,2)
    g['star']=P('M12 1.500l3.200 6.800 7.300 1-5.300 5.200 1.300 7.400L12 18.300l-6.500 3.600 1.300-7.400L1.500 9.300l7.300-1z',c)
    g['clock']=L('M12 6v6.500l4 2.500',c,2.800)+L('M12 2.500a9.500 9.500 0 1 0 .01 0z',c,2.500)
    g['lock']=L('M7 11V8a5 5 0 0 1 10 0v3',c,2.500)+R(4,10.500,16,11,2.500,c)
    g['cloud']=P('M7 19a5 5 0 0 1-.5-10A7 7 0 0 1 20 11a4 4 0 0 1-1 8z',c)
    g['zip']=''.join(R(10+3*(i%2),2+i*3,3,3,0,c) for i in range(5))+R(8,16,8,7,2,c)
    g['text']=''.join(R(3,3+i*5,18-(7 if i==3 else 0),2.600,1.2,c) for i in range(4))
    g['table']=''.join(R(2+i*7,3+j*6.500,6,5.500,1,c) for i in range(3) for j in range(3))
    g['chart']=R(3,13,4.500,8,1,c)+R(10,8,4.500,13,1,c)+R(17,3,4.500,18,1,c)
    g['cube']=P('M12 1.500l9 5-9 5-9-5z',c)+P('M2.500 8.500l8.500 4.700V22l-8.500-4.700z',c,.8)+P('M21.500 8.500L13 13.200V22l8.500-4.700z',c,.6)
    g['font']=L('M4 21L12 3l8 18M7 15h10',c,3)
    g['gear']=''.join(T(R(10,1,4,6,1.2,c),f'rotate({i*45} 12 12)') for i in range(8))+P('M12 4.500a7.500 7.500 0 1 0 .01 0zM12 9a3 3 0 1 1-.01 0z',c)
    g['term']=L('M4 6l6 6-6 6M12 19h8',c,3)
    g['book']=P('M2 4c4-1.500 7-1 9.300.6v16C9 19 6 18.500 2 20zM22 4c-4-1.500-7-1-9.300.6v16C15 19 18 18.500 22 20z',c)
    g['link']=L('M10 14a4.500 4.500 0 0 0 6.500.3l3-3a4.500 4.500 0 0 0-6.500-6.500l-1 1M14 10a4.500 4.500 0 0 0-6.500-.3l-3 3A4.500 4.500 0 0 0 11 19.200l1-1',c,2.600)
    g['key']=P('M8 7a5.500 5.500 0 1 0 5 8h2l2 2 2-2 1.500 1.500L23 14l-2.500-2.500H13A5.500 5.500 0 0 0 8 7zM7 11a2 2 0 1 1-.01 0z',c)
    g['down2']=g['down']; g['q']=L('M7.500 8.500a4.500 4.500 0 1 1 6.500 4c-1.500.8-2 1.500-2 3',c,3)+C(12,20,1.900,c)
    g['disc']=P('M12 2a10 10 0 1 0 .01 0zM12 8.500a3.500 3.500 0 1 1-.01 0z',c)
    g['user']=C(12,7,5,c)+P('M2.500 22a9.500 9 0 0 1 19 0z',c)
    g['mail']=R(1.5,4,21,16,2.500,c)
    g['cal']=P('M4 4h16a2 2 0 0 1 2 2v13a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM5 10v8h14v-8z',c)+R(6,1.5,3,5,1.2,c)+R(15,1.500,3,5,1.200,c)
    g['pen']=P('M3 21l1.500-6L16 3.500a2.500 2.500 0 0 1 3.500 0l1 1a2.500 2.500 0 0 1 0 3.500L9 19.500z',c)
    g['A']=g['font']; g['db']=''.join(R(3,y,18,5.500,2,c) for y in(2,9,16))
    g['andr']=P('M3 18a9 9 0 0 1 18 0zM8 13a1.200 1.200 0 1 0 .01 0zM16 13a1.200 1.200 0 1 0 .01 0z',c)+L('M6 5l2.500 4M18 5l-2.500 4',c,2)
    g['mag']=L('M10 3a7 7 0 1 0 .01 0zM15.500 15.500L21 21',c,3.200)
    g['steam']=L('M6 17L16 8',c,3.500)+P('M17 3a5 5 0 1 0 .01 0zM17 5.700a2.300 2.300 0 1 1-.01 0z',c)+C(6,17,4,c)
    return g
# ---------- places
def fol(gl=None,**k): return folder(**k)+(T(G(BD)[gl],'translate(15.500 23.500) scale(.7)') if gl else '')
PL={}
FM={'folder':None,'folder-documents':'doc','folder-download':'down','folder-music':'music','folder-pictures':'pic','folder-videos':'video','user-desktop':'desk','user-home':'home','folder-publicshare':'share','folder-templates':'tmpl','folder-development':'code','folder-git':'git','folder-games':'game','folder-network':'net','folder-favorites':'star','folder-recent':'clock','folder-locked':'lock','folder-cloud':'cloud','folder-archive':'zip','folder-text':'text','folder-table':'table','folder-chart':'chart','folder-unity':'cube','folder-font':'font','folder-system':'gear','folder-script':'term','folder-book':'book','folder-html':'link','folder-private':'key','folder-user':'user','folder-mail':'mail','folder-calendar':'cal','folder-design':'pen','folder-database':'db','folder-android':'andr','folder-saved-search':'mag','folder-steam':'steam'}
for k,v in FM.items(): PL[k]=fol(v)
PL['folder-open']=P('M4 12a3 3 0 0 1 3-3h11l5 5h15a3 3 0 0 1 3 3v6H4z','#86694d')+R(8,16,29,12,2,CR)+P('M10 21h34a2 2 0 0 1 2 2.600L41.500 39a3 3 0 0 1-3 2H7a3 3 0 0 1-3-3z',BR)+P('M10 21h34a2 2 0 0 1 2 2.600l-.4 1.400H8.500z',BL)
TR=lambda f:T((P('M7 11V4l6-2 3 9z','#efe6da')+P('M12 11l3-9 8 3-1 6z','#d9cbb8') if f else '')+P('M5 12h20l-1.600 15a2.400 2.400 0 0 1-2.400 2H9a2.400 2.400 0 0 1-2.400-2z','~a88560')+R(3,9,24,4,2,BL)+''.join(R(x,16,2,9,1,BD) for x in(10,14,18)),'scale(1.6)')
PL['user-trash']=TR(0); PL['user-trash-full']=TR(1); PL['network-workgroup']=screen('#6f9cc0'); PL['start-here']='<g transform="scale(.2)">'+P('M129.34 28.91L215.74 175.35A9.23 9.23 0 0 1 207.30 189.26A111.51 111.51 0 0 1 112.74 29.61A9.42 9.42 0 0 1 129.34 28.91zM87.16 68.64A124.27 124.27 0 0 0 101.24 138.87A79.68 79.68 0 0 1 31.31 188.23A8.18 8.18 0 0 1 23.87 175.91zM112.70 145.50A39.17 39.17 0 0 0 151.87 184.66A39.17 39.17 0 0 0 112.70 223.83A39.17 39.17 0 0 0 73.53 184.66A39.17 39.17 0 0 0 112.70 145.50z','#a5b945')+'</g>'
PLA={'folder':['inode-directory','folder-brown','folder-blue','folder-grey','folder-black','folder-cyan','folder-green','folder-magenta','folder-orange','folder-red','folder-violet','folder-white','folder-yellow','folder-activities','folder-important','default-folder'],'folder-download':['folder-downloads'],'folder-pictures':['folder-image','folder-images','folder-photo'],'folder-videos':['folder-video'],'folder-music':['folder-sound'],'folder-documents':['folder-document'],'user-desktop':['folder-desktop','desktop'],'user-home':['folder-home','go-home-place'],'folder-development':['folder-projects','folder-build'],'folder-git':['folder-github','folder-gitlab'],'folder-games':['folder-game'],'folder-network':['folder-remote','network-server','folder-remote-symbolic-x'],'folder-favorites':['folder-bookmark','folder-bookmarks'],'folder-cloud':['folder-dropbox','folder-gdrive','folder-onedrive','folder-nextcloud'],'folder-archive':['folder-tar','folder-zip'],'folder-saved-search':['folder-search'],'folder-public-x':[],'folder-publicshare':['folder-public'],'folder-unity':['folder-3dmodel','folder-blender'],'folder-open':['folder-drag-accept','folder-documents-open']}
# ---------- mimes
def pg(gl,col,dark=0):
    return page('~4a4541','#8b8177')+T(G(col)[gl],'translate(12.500 18) scale(.92)') if dark else page()+T(G(col)[gl],'translate(12.500 18) scale(.92)')
def tag(t,col): return page()+T(G(col)[t[0]],'translate(14.500 11) scale(.72)')+R(4,29,31,13,3,col)+f'<text x="19.500" y="39" font-family="Noto Sans" font-weight="700" font-size="9.500" text-anchor="middle" fill="{CR}">{t[1]}</text>'
M={}; mm=lambda names,b: M.update({n:b for n in names.split()})
mm('text-plain text-x-generic text-x-log text-x-readme text-richtext application-x-zerosize empty',pg('text','#a3968a'))
mm('unknown application-octet-stream none',pg('q','#a3968a'))
mm('application-pdf',tag(('doc','PDF'),'#c9584f'))
mm('application-epub+zip x-office-book',pg('book','#b98a5a'))
mm('image-x-generic image-png image-jpeg image-gif image-webp image-bmp image-tiff image-avif image-heif image-jxl',pg('pic','#6f9a6b'))
mm('image-svg+xml image-svg+xml-compressed image-x-eps x-office-drawing application-illustrator application-x-krita image-x-xcf image-vnd.adobe.photoshop',pg('pen','#d9824a'))
mm('audio-x-generic audio-mpeg audio-mp4 audio-flac audio-ogg audio-x-wav audio-x-vorbis+ogg audio-x-flac audio-vnd.wave audio-midi audio-x-mpegurl audio-aac',pg('music','#b0658f'))
mm('video-x-generic video-mp4 video-x-matroska video-webm video-mpeg video-quicktime video-x-msvideo video-x-wmv video-ogg',pg('video','#7a6bb0'))
z=P('M8 8a3 3 0 0 1 3-3h26a3 3 0 0 1 3 3v32a3 3 0 0 1-3 3H11a3 3 0 0 1-3-3z','~b98a5a')+R(8,12,32,4,0,'#d8b07e')+R(20.500,5,7,16,0,CR)+''.join(R(20.500+3.500*(i%2),5+i*4,3.500,4,0,'#8b8177') for i in range(4))+R(19,21,10,12,2.500,'#8b8177')+R(22,27,4,3.500,1,CR)
mm('package-x-generic application-zip application-x-7z-compressed application-x-rar application-vnd.rar application-x-tar application-gzip application-x-compressed-tar application-x-xz-compressed-tar application-x-bzip-compressed-tar application-x-bzip2-compressed-tar application-zstd application-x-zstd-compressed-tar application-x-xz application-x-bzip application-x-bzip2 application-x-gzip application-x-archive application-x-alpm-package application-x-lzma application-x-java-archive application-java-archive',z)
mm('application-x-deb application-x-rpm application-x-flatpak application-vnd.flatpak application-vnd.flatpak.ref application-vnd.appimage application-x-iso9660-appimage',z)
mm('text-x-script text-x-script-x application-x-shellscript text-x-shellscript application-x-executable application-x-executable-script application-x-pie-executable application-x-sharedlib application-vnd.microsoft.portable-executable application-x-ms-dos-executable application-x-msdownload application-x-desktop',pg('term','#c4a27c',1))
mm('text-x-csharp',tag(('code','C#'),'#7a6bb0')); mm('text-x-csrc text-x-chdr',tag(('code','C'),'#5f86b8')); mm('text-x-c++src text-x-c++hdr',tag(('code','C++'),'#4f7ea8'))
mm('text-x-python text-x-python3 application-x-python-bytecode',tag(('code','PY'),'#5f86b8')); mm('text-javascript application-javascript application-x-javascript',tag(('code','JS'),'#c79a35')); mm('application-typescript text-vnd.trolltech.linguist',tag(('code','TS'),'#4f7ea8'))
mm('text-rust',tag(('gear','RS'),'#b0603a')); mm('text-x-go',tag(('code','GO'),'#4f9c94')); mm('text-x-java',tag(('code','JAVA'),'#c0703d')); mm('text-x-lua',tag(('code','LUA'),'#5f73b8')); mm('text-x-qml',tag(('code','QML'),'#6fa564'))
mm('text-html application-xhtml+xml',tag(('code','HTML'),'#d0683f')); mm('text-css',tag(('code','CSS'),'#5f86b8')); mm('application-json',tag(('code','JSON'),'#a3814a')); mm('text-xml application-xml application-yaml application-x-yaml application-toml text-x-cmake text-x-makefile text-x-patch text-x-hlsl',pg('code','#8f7a60')); mm('text-markdown text-x-markdown',tag(('text','MD'),'#7d7268'))
mm('x-office-document application-msword application-vnd.oasis.opendocument.text application-vnd.openxmlformats-officedocument.wordprocessingml.document',tag(('text','DOC'),'#5f86b8'))
mm('x-office-spreadsheet application-vnd.ms-excel application-vnd.oasis.opendocument.spreadsheet application-vnd.openxmlformats-officedocument.spreadsheetml.sheet text-csv',tag(('table','XLS'),'#5f9a63'))
mm('x-office-presentation application-vnd.ms-powerpoint application-vnd.oasis.opendocument.presentation application-vnd.openxmlformats-officedocument.presentationml.presentation',tag(('chart','PPT'),'#d0683f'))
mm('font-x-generic application-x-font-ttf application-x-font-otf font-ttf font-otf font-woff font-woff2 application-vnd.ms-opentype',pg('font','#6f655b'))
mm('application-x-cd-image application-x-iso9660-image application-vnd.efi.iso application-x-raw-disk-image',pg('disc','#6f9cc0'))
mm('application-x-blender',pg('cube','#c98a4e')); mm('model-obj model-stl model-gltf+json model-gltf-binary application-x-fbx',pg('cube','#8b8177'))
mm('application-vnd.sqlite3 application-x-sqlite3 application-sql',pg('db','#6f9cc0')); mm('application-pgp-keys application-pgp-encrypted application-x-x509-ca-cert application-pkcs8',pg('key','#c79a35')); mm('message-rfc822 text-calendar',pg('cal','#c9584f')); mm('application-x-bittorrent',pg('down','#6fa564'))
# ---------- devices
D={}
D['computer']=screen('~6f9cc0'); D['computer-laptop']=R(7,8,34,25,3.5,'~55504b')+R(10,11,28,19,1.500,'#6f9cc0')+P('M2 35h44l-2 4a3 3 0 0 1-2.500 1.500h-35A3 3 0 0 1 4 39z','#b8ab9a')
D['video-display']=screen('~7fa6bd'); D['drive-harddisk']=disk('~7d766f','#8fc49a'); D['drive-harddisk-root']=disk('~a88560','#8fc49a'); D['drive-harddisk-solidstate']=R(4,13,40,22,3,'~55504b')+R(9,18,9,12,1.500,'#8b8177')+R(20,18,9,12,1.500,'#8b8177')+R(31,18,6,6,1.500,'#c4a27c')+R(41,18,3,12,0,'#e2b878')
D['drive-removable-media']=R(5,10,38,28,4,'~7a8f9e')+R(5,10,38,6,3,'#b7c4cd')+R(10,29,16,3,1.500,CR)+C(36,30.500,2.200,'#8fc49a')
D['drive-removable-media-usb']=R(15,3,18,13,2,'#c9c0b4')+R(19,7,3,4,.5,DK)+R(26,7,3,4,.5,DK)+R(11,14,26,31,5,'~5f93b5')+R(11,14,26,5,2.500,'#8fb8d0')+R(21,33,6,6,3,CR)
D['drive-optical']=R(4,28,40,14,3,'~55504b')+C(24,21,17,'~cfd6da')+C(24,21,6,'#8fa6b5')+C(24,21,2.500,DK)+R(4,30,40,12,3,'~55504b')+R(9,35,20,2.500,1.2,'#8b8177')+C(37,36,1.800,'#8fc49a')
D['media-optical']=C(24,24,20,'~cfd6da')+P('M24 24L41 14a20 20 0 0 1 3 10z','#c9a5c0')+P('M24 24L7 34a20 20 0 0 1-3-10z','#a5c9bd')+C(24,24,7,'#8fa6b5')+C(24,24,3,DK)
D['media-flash']=P('M12 4h20l8 9v28a3 3 0 0 1-3 3H12a3 3 0 0 1-3-3V7a3 3 0 0 1 3-3z','~55504b')+''.join(R(13+i*5.500,8,3.500,8,1,'#e2b878') for i in range(4))+R(14,23,20,15,2,'#c4a27c')
D['phone']=R(12,3,24,42,5,'~4a4541')+R(15,8,18,30,1.500,'~8fc0a0')+R(20,40,8,2,1,CR); D['tablet']=R(7,4,34,40,4.500,'~4a4541')+R(11,9,26,29,1.500,'~8fb4cc')+C(24,41,1.500,CR)
D['input-mouse']=R(12,5,24,38,12,'~d8cdbf')+P('M12 19V17A12 12 0 0 1 23.500 5v14zM24.500 5A12 12 0 0 1 36 17v2H24.500z','#b8ab9a')+R(22,10,4,9,2,'#c4703f')
KB=lambda k:R(3,12,42,25,4,'~55504b')+''.join(R(7+i*5.900,16.500+j*6,4.500,4.500,1,k if (i,j)==(5,1) else CR) for i in range(6) for j in range(2))+R(13,28.500,22,4.500,1.200,CR)
D['input-keyboard']=KB('#e2a05a'); D['input-gaming']=P('M14 12h20c8 0 12 9 12 19 0 8-7 8-11 1H13c-4 7-11 7-11-1C2 21 6 12 14 12z','~6a645e')+R(9,20,10,3.400,1,CR)+R(12.300,16.700,3.400,10,1,CR)+C(35,18,2,'#6fa564')+C(35,25,2,'#6f9cc0')+C(31.500,21.500,2,'#c9584f')+C(38.500,21.500,2,'#e2b04e')
D['input-tablet']=R(3,10,38,30,4,'~55504b')+R(8,15,28,20,2,'#8fb4cc')+pencil('#e2b878'); D['input-touchpad']=R(5,8,38,32,4,'~8b8177')+R(9,12,30,17,2,CR)+R(9,31,14.500,5,1.500,'#b8ab9a')+R(24.500,31,14.500,5,1.500,'#b8ab9a')
SP='M6 18h7L25 7v34L13 30H6a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2z'
D['audio-card']=P(SP,'~a88560')+L('M31 17a10 10 0 0 1 0 14M36 11a18 18 0 0 1 0 26',BL,3.500); D['audio-speakers']=R(10,3,28,42,4,'~6a4f3a')+C(24,14,5.500,CR)+C(24,14,2.500,DK)+C(24,31,9.500,CR)+C(24,31,4.500,DK)
D['audio-headphones']=L('M8 28v-4a16 16 0 0 1 32 0v4','#8b8177',4.500)+R(4,26,11,17,4,'~55504b')+R(33,26,11,17,4,'~55504b')+R(12,26,4,17,2,BL)+R(32,26,4,17,2,BL); D['audio-headset']=D['audio-headphones']+L('M38 42c-2 4-6 4-11 4',BL,2.500)
D['audio-input-microphone']=L('M11 22a13 13 0 0 0 26 0M24 35v8M16 43h16','#8b8177',3.500)+R(16,3,16,28,8,'~a88560')+L('M20 13h8M20 19h8',BD,2.400)
D['camera-photo']=cam('~55504b','#7fa6bd'); D['camera-web']=C(24,20,16,'~55504b')+C(24,20,9,CR)+C(24,20,6,'#7fa6bd')+P('M14 38h20l4 6H10z','#8b8177'); D['camera-video']=A['qv4l2'].replace('6fa564','55504b').replace('cfe3c8','b8ab9a'); D['printer']=R(12,4,24,14,2,CR)+R(4,15,40,20,4,'~55504b')+R(11,27,26,17,2,CR)+R(15,32,18,2.500,1.200,'#a3968a')+R(15,37,12,2.500,1.200,'#a3968a')+C(38,21,2,'#8fc49a')
D['scanner']=P('M6 20L38 6l2 4L10 24z','#8b8177')+R(4,24,40,16,3.500,'~55504b')+R(9,28,30,3,1.500,'#8fc49a')
D['network-wired']=R(5,6,38,36,5,'~55504b')+P('M12 14h24v18h-5v4H17v-4h-5z',CR)+''.join(R(15+i*5,14,3,7,0,'#c79a35') for i in range(4)); D['network-wireless']=L('M5 19a27 27 0 0 1 38 0','#8b8177',4.500)+L('M12 27a17 17 0 0 1 24 0',BL,4.500)+C(24,37,5,BR)
D['modem']=L('M12 28V9M36 28V9','#8b8177',3.500)+R(3,26,42,15,4,'~55504b')+C(11,33.500,2,'#8fc49a')+C(18,33.500,2,'#8fc49a')+C(25,33.500,2,'#e2b878'); D['battery']=R(3,13,38,22,5,'~55504b')+R(42,19,4,10,1.500,'#8b8177')+R(7,17,22,14,2,'#8fc49a')
D['bluetooth']=R(9,3,30,42,14,'~5f86b8')+L('M16 17l16 14-8 7V10l8 7-16 14',CR,3.200); D['cpu']=chip('~55504b','#c4a27c'); D['media-memory']=R(3,14,42,20,2.500,'~6fa564')+''.join(R(7+i*9,18,6,9,1,DK) for i in range(4))+R(6,31,36,3,0,'#e2b878'); D['video-card']=R(6,10,40,26,3,'~55504b')+R(2,8,4,34,1,'#b8ab9a')+C(18,23,8.500,CR)+C(18,23,3,DK)+C(36,23,8.500 if 0 else 7,CR)+C(36,23,2.500,DK)+R(12,36,20,4,0,'#e2b878'); D['uninterruptible-power-supply']=D['battery']
DA={'phone':['smartphone','phone-apple-iphone','multimedia-player','multimedia-player-apple-ipod-touch'],'computer':['computer-symbolic-x'],'computer-laptop':['laptop'],'video-display':['monitor','video-television'],'drive-removable-media':['drive-partition','drive-multidisk','drive-harddisk-usb','drive-harddisk-external'],'media-flash':['media-flash-sd-mmc','media-flash-memory-stick'],'media-optical':['media-optical-audio','media-optical-dvd','media-optical-data','media-optical-video','media-optical-recordable','cdrom'],'printer':['printer-network','printer-laser'],'audio-headset':['audio-headset-x'],'network-wireless':['network-wireless-hotspot-x','network-card'],'media-memory':['memory','device_mem'],'cpu':['processor','device_cpu'],'bluetooth':['preferences-system-bluetooth','bluetooth-x','network-bluetooth-x'],'video-card':['device_gpu','gpu'],'input-tablet':['tablet-x'],'network-wired':['network-card-x'],'drive-harddisk-solidstate':['drive-harddisk-nvme'],'input-gaming':['input-gamepad']}
