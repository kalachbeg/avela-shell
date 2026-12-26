"""Browsers, mail and talk."""
from brand import *
W='ffffff'
def blade(a,R=120,r=21,x=50,y=50):
    """one wing of a wheel of three: from the ring in the middle out to the rim"""
    q=math.degrees(math.acos(r/R)); a0,a1=at(x,y,r,a),at(x,y,R,a-q); b=at(x,y,r,a+120)
    return f'M{f(a0[0])} {f(a0[1])}L{f(a1[0])} {f(a1[1])}'+arc(x,y,R,a-q,a-q+120,False)+f'L{f(b[0])} {f(b[1])}'+arc(x,y,r,a+120,a,False)+'z'
def wheel(red,green,yellow,blue,names,lip):
    app(names,lip,F(disc(50,50,21.5),W),F(disc(50,50,16),blue),face=[F(blade(90),red),F(blade(210),green),F(blade(330),yellow)])
wheel('e94b3c','2fa457','f7bd2f','5a96f5 3f7de8','google-chrome chrome google-chrome-stable com.google.Chrome google-chrome-beta google-chrome-unstable Google-chrome','e94b3c 2c9450')
app('firefox org.mozilla.firefox firefox-esr firefox-developer-edition Navigator org.mozilla.Firefox firefox-beta firefox-nightly','4a2a9a 22134f',
    F(disc(50,53,27.5),'\\b98aff 7350ee 3b62e6'),
    F('M66.500 17.500C69.500 20 72 23 73.500 26.500A36 36 0 1 1 36.500 18.600C40 24.500 39.500 31.500 35.500 38C33 42.500 31 47.500 31 54A22.500 22.500 0 0 0 76 54C76 48.500 73.500 44 69.500 41.500C62 43.500 53.500 43.500 45.500 40.500C51.500 36.500 56.500 32 59.500 27C61 24 63.500 20.500 66.500 17.500z','/f2385f ff7d1c ffd43e'))
app('discord com.discordapp.Discord discord-canary com.discordapp.DiscordCanary discord-ptb vesktop dev.vencord.Vesktop webcord armcord legcord','6672f4 4f5be2',
    F(smooth([(50,31.5),(59,29.5),(65,25.5),(73.5,29),(80,39.5),(84.5,53),(85,66),(76,75),(69.5,72),(66,66.5),(50,69.5),(34,66.5),(30.5,72),(24,75),(15,66),(15.5,53),(20,39.5),(26.5,29),(35,25.5),(41,29.5)])+hole(39.3,52.5,6.3,7.3)+hole(60.7,52.5,6.3,7.3),W))
PHONE=smooth([(38.5,37),(42.5,33.4),(46.4,36.4),(47.4,41.6),(45.2,44.4),(48.4,50.2),(54.2,54.2),(57.2,52.3),(62.2,53.8),(65,58),(61.6,61.8),(54,62),(46,57.4),(40.4,50.4),(37.6,43.2)])
app('whatsapp com.rtosta.zapzap zapzap com.whatsapp.WhatsApp whatsapp-desktop whatsapp-for-linux whatsapp-nativefier io.github.mimbrero.WhatsAppDesktop com.github.eneshecan.WhatsAppForLinux whatsie','5fda6f 22b24c',
    F(disc(50,48,30)+'M26.5 66L20 82l17-5.5z',W),F(disc(50,48,24.5),'3fcb5c 27b54c',h=0),F(PHONE,W))
BODY=lambda x,y,w,h: f'M{f(x+3)} {f(y)}h{f(w-6)}a3 3 0 0 1 3 3v{f(h-3-w/2)}a{f(w/2)} {f(w/2)} 0 0 1 {f(-w)} 0v{f(-(h-3-w/2))}a3 3 0 0 1 3-3z'
app('teams com.github.IsmaelMartinez.teams_for_linux teams-for-linux com.microsoft.Teams teams_for_linux microsoft-teams teams-insiders','f5f4fc e0def4',
    F(disc(83,34,7.5),'5a62d0',fine=1),F(BODY(69,45,25,27),'5a62d0',fine=1),F(disc(60,27,10.5),'7b83eb'),F(BODY(40,42,40,42),'7b83eb'),
    F(rr(11,31,45,45,5),'\\5b63d1 3f46ab'),F('M22.500 43h22v6h-8v20h-6v-20h-8z',W,h=0))
wheel('5d9bf7','2c6bd8','8dbbfb','4a86ee 3270dd','chromium chromium-browser org.chromium.Chromium chromium-freeworld ungoogled-chromium com.github.Eloston.UngoogledChromium Chromium-browser thorium-browser','4f8ff0 2a62c8')
app('brave brave-browser brave-desktop com.brave.Browser brave-browser-beta brave-browser-nightly Brave-browser brave-bin','fbf9f7 e9e4de',
    F(poly([(37,13),(63,13),(69,19.500),(77,18),(84.500,30),(81,40),(84,50),(75,73),(50,89),(25,73),(16,50),(19,40),(15.500,30),(23,18),(31,19.500)],3),'ff6a2b f23a12'),
    F('M50 29L61.500 27L70 36.500L64 46L67.500 55.500L57.500 62L50 75L42.500 62L32.500 55.500L36 46L30 36.500L38.500 27z',W,h=0),F('M50 50l6.500 6.500L50 62l-6.500-5.500z','f4521e',h=0),F('M38 38l7 2.500-1.500 4.500-5.500-2zM62 38l-7 2.500 1.500 4.500 5.500-2z','f4521e',h=0,fine=1))
app('microsoft-edge com.microsoft.Edge microsoft-edge-stable microsoft-edge-beta microsoft-edge-dev msedge Microsoft-edge edge','f6f8fa e1e7ec',
    F(disc(50,50,34),'/0c4c94 1b84d8 35c4e8'),
    F('M16.500 47A34 34 0 0 1 84 47C84 57 76.500 63 67 63C72 56 71 46 62 40C52 33.500 38 35.500 28.500 45C22 51.500 20 59.500 21.500 66C18 60 16 53.500 16.500 47z','>3bd08f 2fc2df'),
    F('M48 52C48 62 55 70 66 71C60 77 50 79 41 75C32 71 27 62 28 53C29 46 35 40 43 40C47 40 50 42 51 45C49 47 48 49 48 52z','0a3f80 0d57a3',o=.9,h=0))
app('vivaldi vivaldi-stable com.vivaldi.Vivaldi vivaldi-snapshot Vivaldi-stable','f04a45 c51f2a',F(disc(32.500,33,8.5),W),S('M38.500 44C42 54 46 62 50.500 68.500C57 58 63.500 44 69 29',W,12.5))
app('opera opera-stable com.opera.Opera opera-beta opera-developer opera-gx Opera','f8f5f3 e6e1dc',F(disc(50,50,33)+hole(50,50,14.5,24.5),'ff4450 c9102a'))
app('zen zen-browser app.zen_browser.zen zen-alpha zen-beta zen-twilight io.github.zen_browser.zen zen-browser-bin','24242a 141418',F(ring(50,50,29,7.5),'f3eee7'),F(disc(50,50,14),'ff8a66 ef5d3c'))
app('librewolf io.gitlab.librewolf-community librewolf-bin LibreWolf','2fb4ff 0a7fe4',
    F('M24 24L40 36C46 33 54 33 60 36L76 24L74 48C76 60 68 72 58 78L50 84L42 78C32 72 24 60 26 48z',W),F('M40 50l8 4-6 4zM60 50l-8 4 6 4z','0a7fe4',h=0),F('M46 68h8l-4 5z','0a7fe4',h=0,fine=1))
app('torbrowser tor-browser org.torproject.torbrowser-launcher torbrowser-launcher tor-browser-en Tor-browser start-tor-browser','8a56ac 5e3580',
    F(ring(50,50,31,5),W),F(sector(50,50,24,90,270),W),F(sector(50,50,13,90,270),'6c3f8e',h=0),F(sector(50,50,6.5,90,270),W,h=0),S(arc(50,50,18.5,90,-90),W,3.6,fine=1),S(arc(50,50,9.5,90,-90),W,3.6,fine=1))
app('org.gnome.Epiphany epiphany gnome-web epiphany-browser org.gnome.Epiphany.Devel','5aa0e6 2166c0',
    S(disc(50,50,30)+'M20 50H80M50 20C36 30 36 70 50 80M50 20C64 30 64 70 50 80',W,5))
app('waterfox waterfox-current net.waterfox.waterfox waterfox-g waterfox-bin','1f6fe0 0c2f8a',F(disc(50,50,31),'/23d8f0 2a86f2 3a4fe0'),
    F('M19 50C28 40 40 40 50 50S72 60 81 50A31 31 0 0 1 19 50z',W,o=.92))
app('telegram org.telegram.desktop telegram-desktop telegramdesktop TelegramDesktop io.github.kotatogram kotatogram-desktop com.github._64gram.desktop 64gram','40b3ea 1d93cf',F('M17 48L81 23L69 79L50 63L40 75L37.500 58z',W),F('M37.500 58L73 31L50 63L40 75z','c4d9ea',h=0))
app('signal signal-desktop org.signal.Signal Signal signal-desktop-beta','4a84f5 2c5fd6',F(bubble(50,47,26,228,1.36,17),W),S(arc(50,47,33,100,-225),W,3.6,fine=1))
app('element im.riot.Riot element-desktop io.element.Element Element riot element-desktop-nightly schildichat-desktop','12c794 0a9e75',S('M40 21.500a17 17 0 0 1 17 17M78.500 40a17 17 0 0 1-17 17M60 78.500a17 17 0 0 1-17-17M21.500 60a17 17 0 0 1 17-17',W,8))
PILL=lambda x,y,w,h: rr(x,y,w,h,5.2)
app('slack com.slack.Slack slack-desktop Slack','faf8f6 e7e3de',F(PILL(18,34,29,10.4)+disc(41.800,23.200,5.2),'36c5f0'),F(PILL(55.600,18,10.4,29)+disc(76.800,41.800,5.2),'2eb67d'),F(PILL(53,55.600,29,10.4)+disc(58.200,76.800,5.2),'ecb22e'),F(PILL(34,53,10.4,29)+disc(23.200,58.200,5.2),'e01e5a'))
app('zoom us.zoom.Zoom Zoom zoom-client','3d96ff 1a6fe6',F(rr(19,33,43,34,9),W),F('M66 46l15-10v28l-15-10z',W))
app('skype com.skype.Client skypeforlinux skype-desktop Skype','22b8f5 0a8fd4',letters('S',33.500,26,48,W))
app('viber com.viber.Viber viber-desktop ViberPC','8370f5 5a45d6',F(bubble(50,46,28,242,1.34,18),W),F(PHONE,'6a55e0',h=0))
app('caprine com.sindresorhus.Caprine messenger com.facebook.Messenger messenger-desktop Caprine','f8f7fc e4e1f1',F(bubble(50,47,30,232,1.3,17),'/0a7cff a033ff ff5c87'),F('M29 57l14-17 9 8.500 16-10.500-14 17-9-8.500z',W,h=0))
