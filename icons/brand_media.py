"""Music, film, pictures."""
from brand import *
W='ffffff'
app('spotify com.spotify.Client spotify-client spotify-launcher Spotify','22cc64 16a54d',
    S('M20.500 38C40 31 63 33 80.500 43','141714',10.5),S('M24.500 54C41 48.500 60 50 75.500 58.500','141714',8.5),S('M28.500 68.500C42 64.500 57.500 65.500 70 72.500','141714',6.8))
app('gimp org.gimp.GIMP gimp-2.10 gimp-3 Gimp gimp-3.0','f1ebe1 d9d1c3',
    F(smooth([(15,60),(22,50),(33,42),(36,30),(40,21),(47,31),(56,29),(64,18),(69,31),(80,30),(87,36),(84,44),(89,52),(82,63),(70,72),(52,76),(32,73),(20,68)],k=.85),'736a61 4f4841'),
    F(disc(45.500,44,7,8.5),W,h=0),F(disc(60,43,7.5,9),W,h=0),F(disc(47,46,3),'1e1a17',h=0,fine=1),F(disc(60.500,46,3.2),'1e1a17',h=0,fine=1),F(disc(19.500,60,7,6),'1e1a17',h=0),
    S('M47 63L21 82','d9a04a',5.5),S('M27 77.500L21 82','b9bcc0',5.5,h=0,cap='butt',fine=1),F('M22.500 78.500l-12 12 14-6.500z','ee6a2a d3401f'),k=1.06)
app('vlc org.videolan.VLC vlc-media-player Vlc videolan','f6f3ef e2ddd6',F('M43 18h14l19 54H24z','ff9226 f06c08'),F('M38.800 34h22.400l3.200 9H35.600zM32.400 52h35.200l3.200 9H29.200z',W,h=0),F(rr(17,69,66,14,5),'f58a1f dd6208'))
app('mpv io.mpv.Mpv mpv-player Mpv gl-mpv','8253b2 4e2b75',F(ring(50,50,28,5),'efe3fa',o=.55,h=0),F(disc(50,50,19.5),W),F(tri(51.500,50,10.5,0,2),'5b3088',h=0))
BLADE=[(50,24),(62.500,27.500),(70,38.500),(67.500,51),(58,47.500),(55.500,39),(48.500,35.500),(45,29)]
app('com.obsproject.Studio obs obs-studio OBS Obs','34343a 161618',F(ring(50,50,33,4.5),'ececee'),*[F(smooth(rot(BLADE,a)),'ececee') for a in (0,120,240)])
app('audacity org.audacityteam.Audacity audacity-bin Audacity tenacity org.tenacityaudio.Tenacity','2f62e6 0c2fa3',S('M24 58a26 26 0 0 1 52 0',W,6.5),F(rr(17,55,14,24,5.5),W),F(rr(69,55,14,24,5.5),W),S('M40 61v9M46.700 53v25M53.300 59v13M60 55v21','ffa126',4.2,h=0))
app('kdenlive org.kde.kdenlive Kdenlive','506378 2f3e50',F(rr(20,29,60,42,6),W),F(tri(52,50,11.5,0,2.5),'3f8fe0 1f6fc4',h=0),*[F(rr(x,y,5,5,1),'506378',h=0,fine=1) for x in (26,37,58,69) for y in (33,62)])
app('resolve davinci-resolve com.blackmagicdesign.resolve DaVinci-Resolve davinci-resolve-studio','2a2c32 131417',*[F(disc(*at(50,52,14.5,a),14.5),c,o=.94) for a,c in ((90,'ff5f5f e23a3a'),(210,'ffd24a e6ae1f'),(330,'5ac8fa 2a9fe0'))])
app('youtube-music com.github.th_ch.youtube_music youtube-music-desktop-app ytmdesktop app.ytmdesktop.ytmdesktop youtube-music-bin YouTube-Music','ff3b3b d40c0c',F(ring(50,50,26,4.5),W),F(tri(53,50,12.5,0,2.5),W))
app('youtube com.google.youtube freetube io.freetubeapp.FreeTube FreeTube youtube-desktop','faf8f6 e6e2dd',F(rr(15,28,70,44,15),'ff2e2e d80a0a'),F(tri(52.500,50,13,0,2.5),W,h=0))
app('kodi tv.kodi.Kodi xbmc Kodi kodi-wayland kodi-x11','2bb1ea 0f78b4',F(ngon(31,50,15.5,4,90,3),W),F(poly([(51,31),(65,17),(83,35),(69,49)],3),W),F(poly([(51,69),(69,51),(83,65),(65,83)],3),W))
app('plex tv.plex.PlexDesktop plex-desktop plexmediaplayer plex-media-player Plex plex-htpc tv.plex.PlexHTPC','2e3035 141518',F(poly([(35,21),(52,21),(71,50),(52,79),(35,79),(54,50)],2.5),'f2b619 e08e00'))
app('jellyfin com.github.iwalton3.jellyfin-media-player jellyfinmediaplayer org.jellyfin.JellyfinServer jellyfin-media-player Jellyfin','1c1e30 0c0d17',F(tri(50,56,37,90,10)+tri(50,56,19,90,5,-1),'\\b36ad0 2aa6e6'),F(tri(50,56,9.500,90,3),'5f8fe0 2aa6e6'))
app('tidal-hifi com.mastermindzh.tidal-hifi tidal tidal-desktop Tidal','202024 0a0a0c',*[F(ngon(x,y,10.5,4,90,1),W) for x,y in ((29,40),(50,40),(71,40),(50,61))])
app('cider sh.cider.Cider cider-desktop apple-music Cider sh.cider.genten','fc6a80 f5223f',F('M40 30a3 3 0 0 1 2.300-2.900l26-7A3 3 0 0 1 72 23v37a9.500 8 0 1 1-6-7.400V33l-20 5.400V67a9.500 8 0 1 1-6-7.400z',W))
app('netflix com.netflix.Netflix netflix-desktop Netflix','1f1f1f 0a0a0a',F('M30 20h13v60H30z','b1060f',h=0),F('M57 20h13v60H57z','b1060f',h=0),F('M30 20h13l27 60H57z','e50914 d00812'))
app('twitch tv.twitch.Twitch twitch-desktop streamlink-twitch-gui Twitch','a070ff 7a3df2',F(poly([(25,21),(79,21),(79,57),(65,71),(53,71),(43,81),(43,71),(25,71)],2.5),W),S('M50.500 35v14.500M63.500 35v14.500','8a4dff',5.5,h=0,cap='butt'))
app('krita org.kde.krita krita_gif Krita','f8f6fb e5e1ef',S(arc(50,52,27,215,95),'f25fa9',9),S(arc(50,52,27,95,-25),'8a63d2',9),S(arc(50,52,27,-25,-145),'3daee9',9),S('M36 72L71 27','4a4d55',6.5),F('M36 72l-9 13 14-8z','f25fa9',h=0),F(disc(71,27,5.5),'3a3d44',fine=1))
app('inkscape org.inkscape.Inkscape inkscape-bin Inkscape','f7f5f2 e3dfd9',F('M50 15L85 50c4 4 2 8-4 8H67c-4 0-3 4 0 6s3 7-4 7H37c-7 0-7-5-4-7s4-6 0-6H19c-6 0-8-4-4-8z','26262b 0f0f12'),F('M50 22l15 15-8-3.500-7 6.500-7-6.500-8 3.500z',W,h=0),F(disc(73,80,6,3.5),'1a1a1e',fine=1))
app('darktable org.darktable.Darktable Darktable','323236 161618',*[F(sector(50,50,34,a,a+60,17),c) for a,c in ((90,'e8443a'),(30,'f29b2e'),(-30,'f2d43a'),(-90,'5cc05a'),(-150,'3f9be6'),(-210,'8a5cd0'))])
app('figma figma-linux io.github.Figma_Linux.figma_linux Figma figma-linux-bin','2c2c2e 141416',F('M50 17H41a11 11 0 0 0 0 22h9z','f24e1e'),F('M50 17h9a11 11 0 0 1 0 22h-9z','ff7262'),F('M50 39H41a11 11 0 0 0 0 22h9z','a259ff'),F(disc(61,50,11),'1abcfe'),F('M41 61h9v11a11 11 0 1 1-9-11z','0acf83'))
app('drawio com.jgraph.drawio.desktop draw.io drawio-desktop Drawio','f79a26 e07305',S('M50 37v11M30 62L50 48L70 62',W,4.5,h=0),F(rr(37,20,26,17,3.5),W),F(rr(17,61,26,17,3.5),W),F(rr(57,61,26,17,3.5),W))
app('freecad org.freecad.FreeCAD freecad-daily FreeCAD org.freecadweb.FreeCAD','f6f4f1 e1ddd7',F(gear(66,65,19,13.5,8,.5,6),'4a7fe0 2a52b0'),F('M25 20h43v14.500H42v10.500h19V59H42v22H25z','e23a3a b01616'))
