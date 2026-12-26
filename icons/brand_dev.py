"""Tools for people who write programs, games and pictures in three dimensions."""
from brand import *
W='ffffff'
app('vscode code visual-studio-code com.visualstudio.code com.microsoft.VSCode code-oss Code code-url-handler visual-studio-code-bin','33a5ee 0c6ec2',
    S('M70 74L21 37','d3e9fa',12),S('M70 26L21 63',W,12),F(rr(63.5,15,17.5,70,5.5),W))
def jet(names,t,a,b,c):
    """the family of one maker: three colours run into each other, a black card with two letters and a line"""
    app(names,a+' '+b,F(rr(21,21,58,58,6),'17181c'),letters(t,29.5,29.5,min(17.5,238/width(t,7)),W,h=0),S('M29.5 68.500H52',W,4.4,h=0,cap='butt'),
        face=[F(rr(-10,-10,120,120),'\\'+a+' '+b),F(disc(8,104,74),'o'+c+' '+c+'@.9 '+c+'@0')],small=[F(rr(19,19,62,62,7),'17181c'),S('M30 66H56',W,8.5,h=0,cap='butt')])
jet('rider jetbrains-rider rider-eap com.jetbrains.Rider jetbrains-rider-eap','RD','e2145f','2a7bf4','fdb60d')
V=lambda a,r=32: at(50,50,r,a)
def unity(names,plate,c):
    h=lambda a: 'M%s %sL%s %sL%s %s'%tuple(f(q) for pt in ((V(a)[0]+(V(a+60)[0]-V(a)[0])*.7,V(a)[1]+(V(a+60)[1]-V(a)[1])*.7),V(a),(V(a)[0]+(V(a-60)[0]-V(a)[0])*.7,V(a)[1]+(V(a-60)[1]-V(a)[1])*.7)) for q in pt)
    app(names,plate,S(''.join(f'M50 50L{f(V(a)[0])} {f(V(a)[1])}' for a in (0,120,240))+h(0)+h(120)+h(240),c,10.5,cap='butt',join='miter'),small=[S(''.join(f'M50 50L{f(V(a)[0])} {f(V(a)[1])}' for a in (0,120,240))+h(0)+h(120)+h(240),c,13,cap='butt',join='miter')])
unity('unity unity-editor unity-editor-icon Unity com.unity.UnityEditor','34383e 1b1d20',W)
app('blender org.blender.Blender blender-4 blender-bin Blender','3d4147 25272b',
    S('M31 23L60 37M10.500 50H56M27 75L57 64','ff9a2e f0760f',11.5),F(poly([(31,23),(60,37),(56,50),(34,50)]),'ff9a2e f0760f',h=0),F(disc(63,54,24.5),'ff9a2e ee6e0e'),F(disc(63,54,15),W),F(disc(63,54,8.5),'3a82c8 2562a5'))
for names,t,a,b,c in (('idea intellij-idea-ultimate-edition jetbrains-idea com.jetbrains.IntelliJ-IDEA-Ultimate intellij-idea idea-ultimate jetbrains-idea-ce intellij-idea-community-edition com.jetbrains.IntelliJ-IDEA-Community idea-community intellij-idea-ce','IJ','fe2857','2a7bf4','fc801d'),
 ('pycharm pycharm-professional jetbrains-pycharm com.jetbrains.PyCharm-Professional pycharm-community jetbrains-pycharm-ce com.jetbrains.PyCharm-Community pycharm-community-edition','PC','21d789','07c3f2','fcf84a'),
 ('webstorm jetbrains-webstorm com.jetbrains.WebStorm','WS','07c3f2','2a7bf4','fcf84a'),('phpstorm jetbrains-phpstorm com.jetbrains.PhpStorm','PS','b345f1','765af8','ff318c'),
 ('clion jetbrains-clion com.jetbrains.CLion clion-eap','CL','21d789','1a9af0','ed358c'),('goland jetbrains-goland com.jetbrains.GoLand','GO','2a7bf4','b74af7','3bea62'),
 ('datagrip jetbrains-datagrip com.jetbrains.DataGrip','DG','22d88f','9775f8','ff59e6'),('rubymine jetbrains-rubymine com.jetbrains.RubyMine','RM','fe2857','9039d0','fc801d'),
 ('rustrover jetbrains-rustrover com.jetbrains.RustRover','RR','21d789','0d9f6e','fb7b2a'),('dataspell jetbrains-dataspell com.jetbrains.DataSpell','DS','2a7bf4','21d789','fcf84a'),
 ('fleet jetbrains-fleet','FL','7b61ff','2a7bf4','3bea62'),('jetbrains-toolbox toolbox jetbrains-toolbox-app','TB','ff318c','7b61ff','fc801d'),('aqua jetbrains-aqua','AQ','6b57ff','07c3f2','3bea62')): jet(names,t,a,b,c)
app('android-studio com.google.AndroidStudio android-studio-beta android-studio-canary jetbrains-studio studio','4be08d 22b060',S('M50 27L33 74M50 27L67 74M39.500 60H60.500',W,7.5),F(disc(50,27,7.5),W),F(disc(50,27,3),'22b060',h=0,fine=1))
unity('unityhub unity-hub com.unity.UnityHub UnityHub','f7f6f4 e1ded9','23282e')
app('unreal-engine UnrealEditor unreal ue4editor ue5editor com.epicgames.UnrealEngine UE4Editor unrealengine','303036 0f0f12',F(ring(50,50,33.5,4),W),
    F('M36 30l9 3v28c0 5 2.500 7.500 6.500 7.500s6-2.500 6-7.500V37l-4-3h13l-3 3v25c0 9-5 14-12.500 14S39 71 39 62V37z',W))
app('godot org.godotengine.Godot godot-engine godot4 godot-mono org.godotengine.GodotSharp Godot_Engine godot3','f4f6f8 dde3e9',
    F(rr(19,31,62,47,15)+rr(25,22,13,16,3)+rr(43.500,19,13,16,3)+rr(62,22,13,16,3),'5a9bd0 3d7fb5'),F(disc(35.500,52.500,9.5),W,h=0),F(disc(64.500,52.500,9.5),W,h=0),F(disc(36.500,53.500,5),'3a3d42',h=0),F(disc(63.500,53.500,5),'3a3d42',h=0),
    F(rr(47.500,48,5,13,2.5),W,h=0,fine=1),F(rr(34,67,32,7,2),W,h=0))
app('vscodium codium com.vscodium.codium vscodium-bin VSCodium codium-insiders','\\3fa0f0 16b8a6',S('M70 74L21 37','d3f1ee',12),S('M70 26L21 63',W,12),F(rr(63.500,15,17.500,70,5.5),W))
app('code-insiders visual-studio-code-insiders com.visualstudio.code.insiders vscode-insiders','2fcfb0 0f9d80',S('M70 74L21 37','d3f5ee',12),S('M70 26L21 63',W,12),F(rr(63.500,15,17.500,70,5.5),W))
def sublime(names,a,b): app(names,'54565a 38393c',F(poly([(27,64),(73,50),(73,66),(27,80)],2),b),F(poly([(27,36),(73,50),(73,66),(27,52)],2),a+' '+b),F(poly([(27,36),(73,22),(73,38),(27,52)],2),a))
sublime('sublime-text sublime_text com.sublimetext.three subl sublime-text-4 Sublime_text sublime-text-dev','ffa62e','ee7f0a'); sublime('sublime-merge sublime_merge com.sublimemerge.App smerge','35d0c0','119e96')
app('nvim neovim io.neovim.nvim nvim-qt neovide dev.neovide.neovide goneovim','f3f6f2 dde4dc',F(poly([(23,29),(35,20),(35,80),(23,71)],1),'2f86c8 1c64a5'),F(poly([(65,20),(77,29),(77,71),(65,80)],1),'6cc24a 4a9a2f'),F(poly([(35,20),(46,20),(77,66),(77,80),(65,80),(35,36)],1),'9ad86a 5fb040'))
app('vim gvim org.vim.Vim vim-gtk3 Gvim','f1eee8 dbd6cd',F(ngon(50,50,38,4,90,3),'b9bcb5 8f928b'),F(ngon(50,50,32,4,90,2),'22a34c 14803a'),letters('V',38.5,35.5,29,W))
app('emacs org.gnu.emacs emacsclient emacs-gtk emacs-nox Emacs','8a63c4 5b3b96',S('M65 30C52 24 37 28 37 37C37 46 61 44 61 53C61 62 35 58 33 70C41 78 58 77 68 71',W,7.5))
app('zed dev.zed.Zed zed-editor zeditor dev.zed.Zed-Preview Zed','1b6bff 0a47c9',letters('Z',33,27,46,W))
app('qtcreator org.qt-project.qtcreator qt-creator io.qt.QtCreator QtProject-qtcreator','49d65c 2aa83d',letters('QC',19,33.5,33,W,gap=.7))
app('github-desktop io.github.shiftey.Desktop github-desktop-bin GitHub-Desktop github','8f57dc 6a30b8',
    F('M30 26l9 7c7-3 15-3 22 0l9-7 2 13c4 6 4 14 0 20-4 6-11 9-17 10v9a4 4 0 0 1-4 4h-2a4 4 0 0 1-4-4v-9c-6-1-13-4-17-10-4-6-4-14 0-20z',W),F(disc(41,50,3.8,5),'6a30b8',h=0,fine=1),F(disc(59,50,3.8,5),'6a30b8',h=0,fine=1))
app('gitkraken com.axosoft.GitKraken gitkraken-bin GitKraken','1aa697 0e7a70',
    F('M50 18c15 0 26 11 26 26v22c0 4-3 6-5.500 6s-4.500-2-4.500-5v8c0 3-2.500 5-5 5s-5-2-5-5v-5h-12v5c0 3-2.500 5-5 5s-5-2-5-5v-8c0 3-2 5-4.500 5S24 70 24 66V44c0-15 11-26 26-26z',W),F(disc(40,45,5),'0e7a70',h=0),F(disc(60,45,5),'0e7a70',h=0))
app('docker docker-desktop com.docker.docker Docker-Desktop rancher-desktop','3aa3f2 1a7fd6',
    F('M12 51h61c2-6 6.500-9 11.500-8-1 3.500 0 6 2.500 7.500-2.500 3.500-6.500 5-10.500 4.500C73 67.500 62 76 46 76 27 76 14 67 12 51z',W),
    *[F(rr(x,y,8.5,7.5,1),W,fine=fi) for x,y,fi in ((23,41,0),(33,41,0),(43,41,0),(53,41,0),(33,32,0),(43,32,0),(43,23,1))])
app('postman com.getpostman.Postman postman-bin Postman','ff7a45 f0531c',S(arc(50,50,35,205,262)+arc(50,50,35,25,82),W,5,o=.55,h=0,fine=1),S('M46 54L70 30',W,14),F(poly([(32,56),(44,68),(23,77)],1.5),W))
app('insomnia rest.insomnia.Insomnia insomnia-bin Insomnia','6b3df2 4313b8',F(ring(50,50,31.5,5),W),F(disc(50,50,21)+hole(44,44,10),W))
app('arduino arduino-ide cc.arduino.IDE2 cc.arduino.arduinoide arduino-ide-bin Arduino','1fa9ad 0b7f84',
    S('M50 50C44 40 37 36 30 36a14 14 0 0 0 0 28c7 0 14-4 20-14s13-14 20-14a14 14 0 0 1 0 28c-7 0-14-4-20-14',W,7),S('M24 50h12M64 50h12M70 44v12',W,4,fine=1))
app('wireshark org.wireshark.Wireshark wireshark-gtk wireshark-qt Wireshark','2b86e6 1458b5',F('M21 76C39 73 52 53 55 21C63 40 76 62 80 76z',W),S('M18 80H82',W,5,h=0,fine=1))
app('jupyter jupyterlab jupyter-notebook org.jupyter.JupyterLab jupyterlab-desktop jupyter-lab','f7f5f2 e5e1db',
    F('M20 44A31 22 0 0 1 80 44A40 15 0 0 0 20 44z','f58a3c e86a17'),F('M20 58A31 22 0 0 0 80 58A40 15 0 0 1 20 58z','f58a3c e86a17'),F(disc(27,25,4.5),'767677',fine=1),F(disc(74,22,3.5),'989798',fine=1),F(disc(30,80,5.5),'616262',fine=1))
app('rstudio rstudio-desktop org.rstudio.RStudio rstudio-bin RStudio','8dbce6 5a93cc',letters('R',34,27,46,W))
app('filezilla org.filezillaproject.Filezilla FileZilla filezilla-client','d81e1e a30c0c',letters('FZ',20,31,38,W,gap=.8))
T,L,R=cube(50,50,31)
app('cursor cursor-bin com.cursor.Cursor cursor-ai Cursor co.anysphere.cursor','1c1c20 0b0b0d',F(T,'f1f1f1 c9c9cc'),F(L,'8b8b90 5c5c61'),F(R,'c2c2c6 97979c'))
app('alacritty Alacritty org.alacritty.Alacritty','33373d 1d2024',S('M50 20L28 80M50 20L72 80','f8811c',9.5,cap='butt',join='miter'),F('M50 52c4 8 6 14 6 18a6 6 0 0 1-12 0c0-4 2-10 6-18z','ffc233 ff9a1f'))
app('kitty kitty-terminal Kitty','3a3430 211d1a',F('M24 26l13 12h26l13-12v32c0 11-11 20-26 20S24 69 24 58z','d9a86c b7813f'),S('M36 49l8 6-8 6',W,4.5,h=0),F(rr(51,57,13,4.5,1.5),W,h=0))
app('ghostty com.mitchellh.ghostty Ghostty','3551d6 1c2f96',F('M50 18c15 0 25 11 25 25v36l-8.500-6-8 6-8.500-6-8.500 6-8-6-8.500 6V43c0-14 10-25 25-25z',W),S('M38 43l8 6-8 6','1c2f96',4.5,h=0),F(rr(51,51.500,12,4.500,1.5),'1c2f96',h=0))
