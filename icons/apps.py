from lib import *
import os
import math
CR='#efe6da'; DK='#35302c'; BR='~a88560'; BL='#c4a27c'; BD='#5f4a37'
def rays(n,r0,r1,w,c1,c2): return ''.join(T(R(24-w/2,24-r1,w,r1-r0,w/2,c1 if i%2 else c2),f'rotate({i*360/n} 24 24)') for i in range(n))
def gear(c,hub,teeth=8): return ''.join(T(R(19.5,3,9,12,2.5,c),f'rotate({i*360/teeth} 24 24)') for i in range(teeth))+C(24,24,16,c)+C(24,24,7,hub)
def page(c='~e6dccd',f='#c9baa5'): return P('M11 4h18l10 10v27a3 3 0 0 1-3 3H11a3 3 0 0 1-3-3V7a3 3 0 0 1 3-3z',c)+P('M29 4l10 10h-7a3 3 0 0 1-3-3z',f)
def lines(c,y=20,n=4,x=14,w=19): return ''.join(R(x,y+i*5.5,w-(6 if i==n-1 else 0),2.5,1.2,c) for i in range(n))
def pencil(c,t='#efe6da'): return T(R(-3.5,-14,7,21,1,c)+R(-3.5,-17,7,5,2,'#d98f84')+P('M-3.5 7h7L0 15z',t)+P('M-1.4 11.8h2.8L0 15z',DK),'translate(33 27) rotate(40)')
def picture(sky,h1,h2,sun='#f0d9a0'): return R(4,8,40,32,4,CR)+R(7,11,34,26,2,sky)+C(33,18,3.5,sun)+P('M7 32l10-12 9 11 4-4 11 9v-1a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2z',h1)+P('M22 37l8-10 11 9a2 2 0 0 1-2 1z',h2)
def cube(a,b,c): return P('M24 4l17 9.5-17 9.5L7 13.500z',a)+P('M6 16l16.500 9.300V44L6 34.500z',b)+P('M42 16l-16.500 9.300V44L42 34.500z',c)
def chip(c,core,leg='#b8ab9a'): return ''.join(R(12+i*7,4,3,40,1.5,leg)+R(4,12+i*7,40,3,1.5,leg) for i in range(4))+R(9,9,30,30,4,c)+R(16,16,16,16,2.5,core)
def folder(c='~a88560',tab='#86694d',front='#c4a27c'): return P('M4 12a3 3 0 0 1 3-3h11l5 5h18a3 3 0 0 1 3 3v6H4z',tab)+L('M7 9.900h10.600l4.800 5H41',front,1.6,.55)+R(8,15,32,12,2,CR)+P('M4 21a2.500 2.500 0 0 1 2.500-2.500h35A2.500 2.500 0 0 1 44 21v17a3 3 0 0 1-3 3H7a3 3 0 0 1-3-3z',c)+R(4,18.5,40,4,2,front)
def screen(c,b='~55504b'): return R(3,6,42,29,4,b)+R(6,9,36,23,2,c)+R(20,35,8,5,0,'#8b8177')+R(13,39,22,4,2,'#b8ab9a')
def cam(c,lens): return P('M16 12l3-5h10l3 5z','#8b8177')+R(3,11,42,29,5,c)+R(3,11,42,6,3,'#b8ab9a')+C(24,27,9,CR)+C(24,27,6.500,lens)+C(26,25,2,'#ffffff',.6)
def disk(c,led): return R(7,5,34,38,5,c)+C(24,20,11,CR)+C(24,20,3.500,'#8b8177')+R(12,36,15,3,1.5,'#00000055'.replace('00000055','4a4038'))+C(34,37.500,2,led)
def calc(b,k): return R(9,4,30,40,5,b)+R(13,8,22,9,2,CR)+''.join(R(13+i*8,21+j*7,6,5,1.500,k if i==2 else CR) for i in range(3) for j in range(3))
A={}
A['btop']=P('M8 5h22a9 9 0 0 1 6 15.500A10 10 0 0 1 31 43H8z','~c9483f')+R(17,12,12,7,2.5,CR)+R(17,26,13,9,2.5,CR)+R(8,5,5,38,2,'#e3776c')
A['plasmadiscover']=L('M16 17v-5a8 8 0 0 1 16 0v5','#efe6da',3.5)+P('M7 14h34l-2 26a4 4 0 0 1-4 4H13a4 4 0 0 1-4-4z',BR)+R(5,13,38,6,3,BL)+L('M17 27a7 7 0 0 0 14 0',BD,3)
A['avela-settings']=gear('~6b9136','#e6e08c')+C(24,24,5,'#8f5b32')
A['preferences-system']=gear('~9b9189','#c4a27c')+C(24,24,3,DK)
A['utilities-terminal']=R(4,7,40,34,5,'~4a4541')+R(4,7,40,8,4,'#8b8177')+C(10,11,1.500,CR)+C(15,11,1.500,CR)+L('M12 22l6 5.500-6 5.500',BL,3.2)+R(22,31,12,3.200,1.500,CR)
A['org.kde.dolphin']=folder()+P('M14 35c1-7 7-10 13-9 1-2 3-3 5-3-1 2-1 3 0 5 3 2 4 5 4 7-3-2-5-3-8-2-1 2-3 3-5 3 1-1 1-2 1-3-4 0-7 0-10 2z',CR)
A['gwenview']=picture('~8fb4cc','#7a9a76','#5b7a5a')
A['com.interversehq.qView']=picture('~d3a37c','#a9714f','#7d4f3a')+C(33,31,8,'#efe6da')+C(33,31,5.500,'#7fa6bd')+L('M39 37l5 5',DK,4)
A['kate']=page('~6f9cc0','#a9c8dc')+lines('#dfeaf1',20,4)+pencil('#e2b878')
A['kwrite']=page()+lines('#a3968a',20,4)+pencil('#7fa6bd')
A['org.gnome.TextEditor']=page()+lines('#6f9cc0',18,5)
A['micro']=page('~4a4541','#8b8177')+L('M14 35V24M14 27c0-5 8-5 8 0v8M22 27c0-5 8-5 8 0v8','#8cb2b0',3)
A['okular']=P('M4 9c7-3 14-2 20 2v31c-6-4-13-5-20-2z','~e6dccd')+P('M44 9c-7-3-14-2-20 2v31c6-4 13-5 20-2z','#cdbfab')+L('M9 17c4-1 7-1 10 .5M9 23c4-1 7-1 10 .5M9 29c4-1 7-1 10 .5','#a3968a',2.200)+P('M31 7h7v18l-3.500-3.500L31 25z','#c9584f')
A['ark']=R(6,16,36,27,4,'~b98a5a')+R(3,8,42,11,3,'#d8b07e')+R(21,8,6,20,0,CR)+''.join(R(21+3*(i%2),9+i*3,3,3,0,'#8b8177') for i in range(5))+R(20,24,8,9,2,'#8b8177')+R(22.500,28,3,3,1,CR)
A['spectacle']=cam('~55504b','#7fa6bd')
A['accessories-calculator']=calc('~55504b','#e2a05a'); A['org.gnome.Calculator']=calc('~7a8f9e','#e2a05a')
A['kdeconnect']=R(5,10,28,22,3,'~5f93b5')+R(8,13,22,16,1.500,'#cfe0ea')+R(3,33,30,4,2,'#40607a')+R(28,16,16,27,3.500,'~4a4541')+R(30.500,20,11,17,1,'#8fc0a0')+C(36,40,1.300,CR)
A['utilities-system-monitor']=screen('#2f3a35')+L('M9 22h6l3-7 5 13 4-9 2 3h9','#8fc49a',2.800)
A['hwinfo']=chip('~55504b','#c4a27c'); A['hwloc']=chip('~6f9cc0','#cfe0ea')
A['mpv']=C(24,24,20,'~7a5a96')+C(24,24,13,CR)+C(24,24,9.500,'#5b3f78')+P('M21 18.500l9 5.500-9 5.500z',CR)
A['org.pulseaudio.pavucontrol']=R(4,6,40,36,5,'~55504b')+''.join(R(x,11,3,26,1.500,'#8b8177')+R(x,y,3,37-y,1.500,c)+R(x-3,y-2.500,9,6,2.500,CR) for x,y,c in((12.500,24,'#8fc49a'),(22.500,16,'#e2b878'),(32.500,28,'#8fc49a')))
HX='M15 6h18l10 18-10 18H15L5 24z'
A['btrfs-assistant']=''.join(R(6,y,36,11,3.500,c)+C(35,y+5.500,1.800,'#8fc49a')+R(11,y+4.300,12,2.500,1.200,CR) for y,c in((5,'~6f9cc0'),(18.500,'~5c88ab'),(32,'~4c7496')))
QT='~6fa564'
A['assistant']=page(QT,'#b5d3ac')+L('M18 23a6 6 0 1 1 8 5.500c-1.500.7-2 1.500-2 3.500',CR,3.500)+C(24,37.500,2.200,CR)
A['designer']=R(5,5,30,38,4,QT)+R(9,10,22,5,1.500,CR)+R(9,18,10,8,1.500,'#cfe3c8')+R(21,18,10,8,1.500,'#cfe3c8')+pencil('#e2b878')
A['linguist']=P('M7 5h22a4 4 0 0 1 4 4v13a4 4 0 0 1-4 4H16l-7 7v-7H7a4 4 0 0 1-4-4V9a4 4 0 0 1 4-4z',QT)+L('M13 21l5-11 5 11M15 17.500h6',CR,2.800)+P('M22 21h19a4 4 0 0 1 4 4v10a4 4 0 0 1-4 4h-2v6l-6-6H22a4 4 0 0 1-4-4V25a4 4 0 0 1 4-4z','#cfe3c8')+R(24,27,15,2.500,1.200,'#46703d')+R(24,32,10,2.500,1.200,'#46703d')
A['qdbusviewer']=L('M12 14h24M12 14v20M12 34h24','#8b8177',3.500)+R(4,6,16,15,4,QT)+R(29,7,15,13,4,'#cfe3c8')+R(4,28,16,14,4,'#cfe3c8')+R(29,28,15,13,4,QT)
A['qv4l2']=R(3,13,29,24,5,QT)+P('M34 21l11-6v20l-11-6z','#cfe3c8')+C(13,25,5,CR)+C(13,25,2.500,'#46703d'); A['qvidcap']=R(3,13,29,24,5,'~55504b')+P('M34 21l11-6v20l-11-6z','#b8ab9a')+C(17.500,25,5.500,'#c9584f')
A['org.gnome.Meld']=R(4,6,17,36,3,'~6fa564')+R(27,6,17,36,3,'~6f9cc0')+''.join(R(7,y,11,2.500,1.200,CR)+R(30,y,11,2.500,1.200,CR) for y in(12,18,31,36))+P('M12 22h15v-4l9 7-9 7v-4H12z',CR)
A['tools-report-bug']=L('M8 14l8 6M40 14l-8 6M4 27h10M44 27H34M8 41l8-6M40 41l-8-6',DK if 0 else '#8b8177',3)+C(24,12,7,'#4a4541')+R(12,14,24,30,12,'~c9584f')+R(22.700,17,2.600,25,1,'#7d2f2a')+C(18,25,2.200,'#7d2f2a')+C(30,25,2.200,'#7d2f2a')+C(18,34,2.200,'#7d2f2a')+C(30,34,2.200,'#7d2f2a')
A['kmenuedit']=R(4,5,32,38,4,BR)+R(4,5,32,8,4,BL)+lines(CR,18,4,9,20)+pencil('#7fa6bd')
A['preferences-desktop-emoticons']=C(24,24,20,'~e2b04e')+R(15,16,4.500,8,2.200,'#5f4a2a')+R(28.500,16,4.500,8,2.200,'#5f4a2a')+P('M13 28h22a11 11 0 0 1-22 0z','#5f4a2a')+P('M18 36a8 8 0 0 1 12 0 11 11 0 0 1-12 0z','#d9776c')
A['preferences-desktop-theme']=P('M24 5C12 5 4 13 4 24s8 19 18 19c4 0 5-3 4-6s1-5 5-5h5c5 0 8-4 8-9C44 12 35 5 24 5z','~b98a5a')+C(14,22,3.500,'#c9584f')+C(20,13,3.500,'#e2b04e')+C(30,13,3.500,'#6fa564')+C(37,21,3.500,'#6f9cc0')
ALIAS={'com.discordapp.Discord':['discord'],'com.spotify.Client':['spotify','spotify-client'],'org.videolan.VLC':['vlc'],'org.kde.dolphin':['system-file-manager','file-manager'],'utilities-terminal':['konsole','org.kde.konsole','terminal'],'preferences-system':['systemsettings','org.kde.systemsettings','applications-system'],'vscode':['com.microsoft.VSCode','com.visualstudio.code','visual-studio-code','code'],'unityhub':['unity','unity-editor','unity-editor-icon'],'plasmadiscover':['org.kde.discover','system-software-install'],'spectacle':['org.kde.spectacle','applets-screenshooter'],'gwenview':['org.kde.gwenview'],'kate':['org.kde.kate'],'kwrite':['org.kde.kwrite','accessories-text-editor'],'okular':['org.kde.okular'],'ark':['org.kde.ark'],'accessories-calculator':['kcalc','org.kde.kcalc'],'utilities-system-monitor':['org.kde.plasma-systemmonitor','ksysguard'],'hwinfo':['org.kde.kinfocenter'],'rider':['jetbrains-rider'],'gvim':['vim'],'org.pulseaudio.pavucontrol':['multimedia-volume-control'],'kdeconnect':['org.kde.kdeconnect'],'preferences-desktop-theme':['preferences-desktop-theme-global','qt6ct'],'preferences-desktop-emoticons':['face-smile'],'steam':['com.valvesoftware.Steam']}
# Well-known programs whose own logo is used when logos.sh finds it on this computer. Nothing is drawn for them here.
# Others go in ~/.config/avela/logos, one per line: icon-name alias alias
LOGOS=['firefox','google-chrome','chromium','brave-desktop','vivaldi','steam','com.discordapp.Discord','com.spotify.Client','org.videolan.VLC','org.telegram.desktop','signal-desktop','com.obsproject.Studio','audacity','blender','org.inkscape.Inkscape','qbittorrent','virtualbox','libreoffice-startcenter','libreoffice-writer','libreoffice-calc','libreoffice-impress','vscode','rider','unityhub','github-desktop','gvim','CMakeSetup','nvidia-settings','nvtop']
_own=os.path.expanduser('~/.config/avela/logos')
if os.path.exists(_own):       # your own additions, one per line: icon-name alias alias
    for l in open(_own):
        if l.split(): LOGOS.append(l.split()[0]); ALIAS[l.split()[0]]=l.split()[1:]
