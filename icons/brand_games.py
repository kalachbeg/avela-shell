"""Games and where they come from."""
from brand import *
W='ffffff'
app('steam com.valvesoftware.Steam steam-native steam-runtime steam_icon_steam valve-steam Steam steamwebhelper','1b2c47 1a5286',
    S('M-12 42.500L34 64',W,17),S('M34 64L51.500 48.800',W,13,cap='butt'),F(disc(34,64,11.5),W),F(ring(34,64,5.8,2.6),'1c4776',h=0,fine=1),F(ring(65,37,18.5,6.5),W),F(disc(65,37,8.5),W),bleed=1)
PAD=smooth([(30,31),(50,33),(70,31),(82,39),(87,58),(84,70),(75,72),(64,61),(50,60),(36,61),(25,72),(16,70),(13,58),(18,39)])
app('lutris net.lutris.Lutris Lutris lutris-wrapper','ffa23a f06e12',F(PAD,W),F(rr(26,43.500,17,6,2)+rr(31.500,38,6,17,2),'f07a1a',h=0),F(disc(66,43,4.2)+disc(74,51,4.2),'f07a1a',h=0))
app('heroic com.heroicgameslauncher.hgl heroic-games-launcher heroic-games-launcher-bin Heroic','\\38d4e8 5a5cf0 a23df0',letters('H',31.500,27,46,W))
app('bottles com.usebottles.bottles Bottles bottles-cli','4a9cf5 1f6fd6',F('M44 30C44 38 33 40 33 50V78a5 5 0 0 0 5 5H62a5 5 0 0 0 5-5V50C67 40 56 38 56 30z',W),F(rr(42,15,16,12,3),W),F('M33 58H67V78a5 5 0 0 1-5 5H38a5 5 0 0 1-5-5z','a9d2ff',h=0))
app('pupgui2 net.davidotek.pupgui2 protonup-qt ProtonUp-Qt protonup','2b2d42 15161f',F(poly([(50,17),(77,46),(60.500,46),(60.500,65),(39.500,65),(39.500,46),(23,46)],3),'c08aff 7a3df2'),F(rr(29,72,42,9,3.5),'c08aff 7a3df2'))
HEX=[at(50,50,35,90-i*60) for i in range(6)]
app('prismlauncher org.prismlauncher.PrismLauncher PrismLauncher polymc org.polymc.PolyMC multimc','f5f3f0 e0dcd6',
    *[F(poly([HEX[i],HEX[(i+1)%6],(50,50)]),c) for i,c in enumerate(('f25f5c','f7a03c','f5d547','5cc05a','3f9be6','8a63d2'))],F(ngon(50,50,12.5,6),W,h=0))
TOP,LEFT,RIGHT=cube(50,52,34)
app('minecraft minecraft-launcher com.mojang.Minecraft Minecraft net.minecraft.launcher minecraft-launcher-bin','37393e 1b1c1f',F(TOP,'8fd65a 6ab83a'),F(LEFT,'8f6040'),F(RIGHT,'6c4429'),
    F('M20.560 35L50 52V61L20.560 44z','5fa838',h=0,fine=1),F('M50 52L79.440 35V44L50 61z','4c8c2c',h=0,fine=1))
app('retroarch org.libretro.RetroArch RetroArch com.libretro.RetroArch','2c2c31 131315',S('M37 36L31 24M63 36L69 24',W,6.5),S('M31 62L23 76M69 62L77 76',W,8.5),F(poly([(27,35),(73,35),(83,56),(83,63),(17,63),(17,56)],4),W),F(rr(33,45,11,8,2)+rr(56,45,11,8,2),'1c1c20',h=0))
app('wine org.winehq.Wine winecfg wine-stable wine-staging winetricks wine-wow64 q4wine','8f1d2c 5c0f1a',S('M50 54V77',W,5.5),F(rr(33,75,34,7,3.5),W),F('M29 19H71C71 43 63 55 50 55C37 55 29 43 29 19z',W),F('M30.500 32H69.500C68 46 60 51.500 50 51.500C40 51.500 32 46 30.500 32z','c8203c',h=0))
app('itch io.itch.itch itch-setup kitch','ff6464 ee3d4b',F('M24 27H76L85 42a8.500 8.500 0 0 1-14 3.500a8.500 8.500 0 0 1-14 0a8.500 8.500 0 0 1-14 0a8.500 8.500 0 0 1-14 0A8.500 8.500 0 0 1 15 42z',W),F('M26 54H74V75a5 5 0 0 1-5 5H31a5 5 0 0 1-5-5z',W),F(rr(41,60,18,20,4),'ee3d4b',h=0))
app('gog com.gog.Galaxy gog-galaxy minigalaxy io.github.sharkwouter.Minigalaxy gogdl','8a3fd6 5a1fa3',S(rr(15,27,70,46,11),W,4.5),letters('GOG',26,41,18,W))
app('dolphin-emu org.DolphinEmu.dolphin-emu dolphin-emulator Dolphin-emu','5ac8f5 1f8fe0',
    F(smooth([(13,58),(26,42),(46,31),(57,31),(67,18),(67,35),(79,46),(84,60),(93,54),(90,71),(79,75),(76,63),(63,50),(45,47),(30,54),(18,62)],k=.8),W),F(disc(31,47,2.6),'1f8fe0',h=0,fine=1))
app('osu sh.ppy.osu osu-lazer osu! osu-stable','ff7ab8 e6408a',F(ring(50,50,31,6),W),letters('OSU',31,42.500,15,W))
app('moonlight com.moonlight_stream.Moonlight moonlight-qt Moonlight','566273 2b323c',F('M61 20A31 31 0 1 0 80 62A25 25 0 1 1 61 20z',W),F(star(70,31,7,3,4),W,fine=1))
app('sunshine dev.lizardbyte.app.Sunshine Sunshine','ffcf40 f59a1b',S(''.join('M{} {}L{} {}'.format(*map(f,at(50,50,23,a)+at(50,50,32,a))) for a in range(0,360,45)),W,6),F(disc(50,50,15),W))
app('pcsx2 net.pcsx2.PCSX2 pcsx2-qt PCSX2','3a7ff0 1244a8',letters('PCSX',25.300,34,15,W),F(rr(25,58,50,7,3),'7fd6ff'))
