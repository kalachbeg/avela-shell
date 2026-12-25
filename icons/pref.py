from sys_ import *
W=lambda c='~55504b',t='#8b8177',x=4,y=7,w=40,h=34:R(x,y,w,h,4,c)+R(x,y,w,8,3.5,t)+C(x+5,y+4,1.400,CR)+C(x+10,y+4,1.400,CR)
sm=lambda s,x=24,y=24,k=.5:T(s,f'translate({x} {y}) scale({k})')
X={}
X['preferences-desktop']=R(4,6,40,36,5,'~a88560')+''.join(R(10,y,28,3,1.500,BD)+C(x,y+1.500,4,CR) for x,y in((17,13),(31,22.500),(21,32)))
X['preferences-desktop-accessibility']=C(24,7.500,4.500,BL)+P('M7 15.500l12 2.500h10l12-2.500 1 4-12 3.500v6l4 14-4 1.500L24 32l-6 12.500-4-1.500 4-14v-6L6 19.500z','~5f86b8')
X['preferences-desktop-activities']=R(4,4,18,18,5,BR)+R(26,4,18,18,5,'~6f9cc0')+R(4,26,18,18,5,'~6fa564')+R(26,26,18,18,5,'~d9824a')
X['preferences-desktop-animations']=C(12,33,8,BL,.35)+C(20,24,9,BL,.6)+C(32,17,12,BR)
X['preferences-desktop-baloo']=page()+lines('#a3968a',14,4)+C(31,31,9.500,CR)+C(31,31,7,'#7fa6bd')+L('M38 38l6 6',DK,4)
X['preferences-desktop-color']=T(R(-7,-34,14,36,4,'~c9584f'),'translate(24 40) rotate(-32)')+T(R(-7,-34,14,36,4,'~e2b04e'),'translate(24 40)')+T(R(-7,-34,14,36,4,'~6f9cc0'),'translate(24 40) rotate(32)')+C(24,37,3,CR)
X['preferences-desktop-cursors']=P('M10 4l28 22-13 1.500 7 13-6 3.500-7-13.500-9 9z','~6a645e')+P('M14 12.500L30 25l-9 1-7 7z',CR)
X['preferences-desktop-default-applications']=R(4,4,18,18,4,BR)+R(26,4,18,18,4,'#6f9cc0')+R(4,26,18,18,4,'#6fa564')+T(G('#e2b04e')['star'],'translate(24.500 24.500) scale(.86)')
X['preferences-desktop-display-randr']=screen('~7fa6bd')+L('M13 21h22M17 16.500L12.500 21l4.500 4.500M31 16.500l4.500 4.500-4.500 4.500',CR,2.800)
X['preferences-desktop-effects']=P('M20 6l4 11 11 4-11 4-4 11-4-11-11-4 11-4z','~e2b04e')+P('M37 26l2.300 6.200 6 2.300-6 2.300L37 43l-2.300-6.200-6-2.300 6-2.300z',BL)+C(37,11,3,CR)
X['preferences-desktop-feedback']=P('M8 6h32a4 4 0 0 1 4 4v20a4 4 0 0 1-4 4H22l-11 9v-9H8a4 4 0 0 1-4-4V10a4 4 0 0 1 4-4z','~a88560')+R(11,14,26,3.500,1.500,CR)+R(11,22,18,3.500,1.500,CR)
X['preferences-desktop-filetype-association']=sm(page('~a9c2d3','#7fa6bd'),14,0,.85)+sm(page(),-2,8,.82)+T(G('#a88560')['link'],'translate(6 23) scale(.75)')
X['preferences-desktop-font']=R(5,5,38,38,5,'~e6dccd')+T(G('#5f4a37')['font'],'translate(9 9) scale(1.250)'); X['preferences-desktop-font-installer']=R(5,5,30,34,4,'~e6dccd')+T(G('#5f4a37')['font'],'translate(9 9) scale(.92)')+C(35,34,10,'~6fa564')+L('M35 29v9M31 34.500l4 4 4-4',CR,2.800)
X['preferences-desktop-gaming']=D['input-gaming']
X['preferences-desktop-icons']=R(4,4,18,18,4,'#c9584f')+C(35,13,9.500,'~e2b04e')+P('M13 25l10 18H3z','~6fa564')+T(R(-7.500,-7.500,15,15,3,'~6f9cc0'),'translate(35 34) rotate(45)')
X['preferences-desktop-keyboard']=KB('#e2a05a'); X['preferences-desktop-keyboard-shortcut']=T(KB('#e2a05a'),'translate(0 -6)')+T(G('#e2b04e')['star'],'translate(25 25) scale(.88)')
X['preferences-desktop-locale']=C(24,24,20,'~6f9cc0')+P('M12 9c5 0 9 2 8 6s-6 3-7 7 3 6 2 9-4 3-6 1C3 24 5 14 12 9zM29 6c8 2 14 8 15 16-4 2-9 1-11-3s1-5-2-7-3-3-2-6zM28 29c5-2 10 0 12 3-3 5-7 8-11 10-3-3-4-10-1-13z','#8fb98a')
X['preferences-desktop-mouse']=D['input-mouse']; BE=P('M24 4a4 4 0 0 1 4 3c7 2 10 7 10 14v8l4 6v2H6v-2l4-6v-8C10 14 13 9 20 7a4 4 0 0 1 4-3z','~d9a94e')+R(5,33,38,5,2.500,'#f0cb84')+P('M18 40h12a6 5 0 0 1-12 0z','#8a6a2c')
X['preferences-desktop-notification-bell']=BE; X['preferences-desktop-plasma-theme']=screen('~4a4541')+R(9,12,30,3,1.5,BL)+R(15,26,18,4,2,BL)
X['preferences-desktop-sound']=D['audio-card']; X['preferences-desktop-tablet']=D['input-tablet']; X['preferences-desktop-touchpad']=D['input-touchpad']
X['preferences-desktop-theme-applications']=W()+R(9,20,13,4,2,CR)+R(9,28,13,4,2,'#8b8177')+R(27,20,12,12,3,BL); X['preferences-desktop-theme-windowdecorations']=W('~e6dccd','#a88560')+R(9,20,30,3,1.500,'#a3968a')+R(9,27,20,3,1.500,'#a3968a')+C(39,11,1.800,'#c9584f')
X['preferences-desktop-thunderbolt']=P('M28 3L9 27h12l-3 18 21-26H26z','~e2b04e'); HN=P('M20 24V8a4 4 0 0 1 8 0v12l10 3a4 4 0 0 1 3 4.500L39 38a8 8 0 0 1-8 6h-5a8 8 0 0 1-6.500-3.500L10 28a3.500 3.500 0 0 1 5.500-4l4.500 5z','~d8b08a')
X['preferences-desktop-touchscreen']=R(4,4,40,30,4,'~55504b')+R(8,8,32,22,2,'#7fa6bd')+sm(HN,13,14,.75)
X['preferences-desktop-user-password']=C(16,18,12,'~d9a94e')+C(14,16,4,'#6a4f20')+T(R(0,-3.500,27,7,2,'#d9a94e')+R(17,2,4,7,1,'#d9a94e')+R(23,2,4,6,1,'#d9a94e'),'translate(23 25) rotate(40)')
X['preferences-desktop-virtual']=''.join(R(x,y,18,16,3,c) for x,y,c in((4,7,BR),(26,7,'#8b8177'),(4,26,'#8b8177'),(26,26,'#8b8177')))+R(7,10,12,2.500,1.200,CR)
X['preferences-desktop-wallpaper']=picture('~8fb4cc','#8a6a4c','#5f4a37'); X['preferences-devices-printer']=D['printer']
X['preferences-online-accounts']=P('M14 39a11 11 0 0 1-1-22A15 15 0 0 1 41 21a9 9 0 0 1-2 18z','~8fb4cc')+C(26,23.500,4.500,CR)+P('M17.500 36a8.500 7.500 0 0 1 17 0z',CR)
SH=P('M24 3l17 6v13c0 11-7 19-17 23C14 41 7 33 7 22V9z','~5f86b8')+P('M24 3l17 6v13c0 11-7 19-17 23z','#46678f'); X['preferences-security']=SH+L('M16 24l6 6 11-12',CR,4)
X['preferences-security-firewall']=''.join(R(4+i*14-(7 if j%2 else 0)+(0),8+j*8.500,12.500,7,1.500,'#c0603f' if (i+j)%2 else '#d9824a') for j in range(4) for i in range(4 if j%2 else 3) if 0<=4+i*14-(7 if j%2 else 0)<34) 
X['preferences-smart-status']=disk('~7d766f','#8fc49a')+C(35,33,10,'~6fa564')+L('M30.500 33l3.500 3.500 6-6.500',CR,2.800)
X['preferences-system-login']=R(18,4,26,40,4,'~a88560')+R(22,8,18,32,2,BD)+L('M4 24h22M19 16.500l8 7.500-8 7.500',CR,4)
X['preferences-system-network']=C(24,24,20,'~5f93b5')+L('M4.500 24h39M24 4.500c-13 11-13 28 0 39M24 4.500c13 11 13 28 0 39',CR,2.400); X['preferences-system-network-proxy']=X['preferences-system-network']+R(24,26,20,18,4,'~d9824a')+L('M29 35h10M35 31l4 4-4 4',CR,2.500)
X['preferences-system-network-remote']=screen('~5f93b5')+T(P('M10 4l28 22-13 1.500 7 13-6 3.500-7-13.500-9 9z',CR),'translate(17 12) scale(.42)')
X['preferences-system-power-management']=D['battery']+P('M22 14l-9 11h6l-2 9 10-12h-6z',CR); X['preferences-system-session-services']=gear('~6f9cc0','#cfe0ea')+P('M20 18l10 6-10 6z',DK)
X['preferences-system-splash']=screen('~4a4541')+T(P('M4 3h35a3 3 0 0 1 3 3v11a3 3 0 0 1-3 3H20v38a3 3 0 0 1-3 3H4a3 3 0 0 1-3-3V6a3 3 0 0 1 3-3z',BL)+R(24,25,18,36,3,BL)+R(46,3,17,58,3,BL),'translate(17 13.500) scale(.22)')
X['preferences-system-tabbox']=R(14,5,30,24,3,'#8b8177')+R(9,11,30,24,3,'#b8ab9a')+W(BR,BL,4,17,32,25)
X['preferences-system-time']=C(24,24,20,'~8b8177')+C(24,24,15.500,CR)+L('M24 13v11l8 5',DK,3.200)+C(24,24,2.200,'#c9584f'); X['preferences-system-users']=C(33,15,7,'#7fa6bd')+P('M21 41a12 13 0 0 1 24 0z','#7fa6bd')+C(18,17,8.500,BL)+P('M3 44a15 15.500 0 0 1 30 0z',BR)
X['preferences-system-windows']=W(); X['preferences-system-windows-actions']=W()+T(P('M10 4l28 22-13 1.500 7 13-6 3.500-7-13.500-9 9z',CR),'translate(17 16) scale(.62)')
X['preferences-web-browser-shortcuts']=X['preferences-system-network']+C(34,34,10,CR)+T(G('#5f4a37')['mag'],'translate(26.500 26.500) scale(.62)')
X['redshift-status-on']=P('M30 5a20 20 0 1 0 13 27A17 17 0 0 1 30 5z','~e2b04e')+C(36,14,2,CR)+C(42,22,1.500,CR)
X['system-log-out']=R(4,4,24,40,4,'~a88560')+L('M20 24h23M35.500 16l8 8-8 8',CR,4); X['system-shutdown']=C(24,24,20,'~c9584f')+L('M24 12v12M16.500 17a10.500 10.500 0 1 0 15 0',CR,3.600); X['system-reboot']=C(24,24,20,'~5f93b5')+L('M32 17a10.500 10.500 0 1 0 2.500 9M33 11v7h-7',CR,3.600); X['system-suspend']=C(24,24,20,'~7a6bb0')+P('M27 12a12 12 0 1 0 9 17 11 11 0 0 1-9-17z',CR); X['system-lock-screen']=L('M14 22v-6a10 10 0 0 1 20 0v6','#8b8177',4.500)+R(8,20,32,24,5,'~a88560')+C(24,30,3.500,BD)+R(22.500,31,3,7,1.500,BD)
X['system-run']=gear('~9b9189','#c4a27c'); X['krunner']=C(20,20,16,'~a88560')+C(20,20,11,CR)+L('M32 32l11 11',BD,6); X['plasma-search']=X['krunner']
X['system-software-update']=C(24,24,20,'~6fa564')+L('M24 34V15M15.500 23l8.500-8.500 8.500 8.500',CR,4.200); X['tools-check-spelling']=T(G('#8b8177')['font'],'translate(4 4) scale(1.150)')+L('M20 35l7 7 16-17','#6fa564',5)
X['input-keyboard-virtual']=KB('#6fa564'); X['ktip']=P('M24 3a15 15 0 0 1 8 27.500V35H16v-4.500A15 15 0 0 1 24 3z','~e2b04e')+R(16,36,16,3.500,1.700,'#8b8177')+R(18,41,12,3.500,1.700,'#8b8177'); X['lighttable']=X['preferences-desktop-activities']; X['network-wireless-hotspot']=D['network-wireless']; X['kup']=D['drive-removable-media']; X['xorg']=L('M9 7l30 34M39 7L9 41','#d9824a',7)
X['dialog-information']=C(24,24,20,'~6f9cc0')+C(24,14.500,3,CR)+R(21.300,20.500,5.400,15,2.500,CR); X['dialog-warning']=P('M21 6a3.500 3.500 0 0 1 6 0l18 32a3.500 3.500 0 0 1-3 5H6a3.500 3.500 0 0 1-3-5z','~e2b04e')+R(21.500,16,5,14,2.500,DK)+C(24,36,2.800,DK); X['dialog-error']=C(24,24,20,'~c9584f')+L('M16.500 16.500l15 15M31.500 16.500l-15 15',CR,4.500); X['dialog-question']=C(24,24,20,'~a88560')+L('M17.500 18.500a6.500 6.500 0 1 1 9 6c-2 1-2.500 2-2.500 4',CR,4)+C(24,35.500,2.600,CR); X['dialog-password']=X['preferences-desktop-user-password']; X['security-high']=X['preferences-security']
XA={'preferences-desktop-theme-global':[],'system-software-update':['update-high-x'],'preferences-desktop-notification-bell':['preferences-desktop-notification','notifications-x'],'preferences-system-network':['applications-internet','preferences-system-network-x','internet-web-browser'],'system-suspend':['system-suspend-hibernate','system-hibernate'],'preferences-desktop-user-password':['kwalletmanager','password-manager'],'preferences-system-users':['system-users'],'preferences-system-time':['preferences-system-time-x','clock'],'preferences-desktop-font':['kfontview'],'preferences-system-windows':['kwin'],'system-lock-screen':['object-locked-x'],'preferences-desktop-gaming':['applications-games'],'preferences-desktop-wallpaper':['applications-graphics'],'preferences-desktop-sound':['applications-multimedia-x']}
# categories
X['applications-development']=page('~4a4541','#8b8177')+T(G('#c4a27c')['code'],'translate(12 17) scale(1)'); X['applications-multimedia']=A['mpv']; X['applications-office']=M['x-office-document']; X['applications-utilities']=A['ark']; X['applications-other']=X['preferences-desktop-activities']; X['applications-all']=X['preferences-desktop-activities']
