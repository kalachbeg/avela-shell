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
    F('M73 25A36 36 0 1 1 17.500 37.500C16 31 18 26 21 21.500C21.500 26.500 23.500 29.500 26.500 31C25.500 22 29 14 35 8.500C34.500 16.500 37.500 23 43 27.500A24 24 0 1 0 75.500 46C71 40.500 60 38 46.500 36C53 31.500 58.500 28.500 62 24.500C61.500 21.500 61.500 18 62.500 14.500C66.500 17 70.500 20.500 73 25z','/f2385f ff7d1c ffd43e'))
app('discord com.discordapp.Discord discord-canary com.discordapp.DiscordCanary discord-ptb vesktop dev.vencord.Vesktop webcord armcord legcord','6672f4 4f5be2',
    F(smooth([(50,31.5),(59,29.5),(65,25.5),(73.5,29),(80,39.5),(84.5,53),(85,66),(76,75),(69.5,72),(66,66.5),(50,69.5),(34,66.5),(30.5,72),(24,75),(15,66),(15.5,53),(20,39.5),(26.5,29),(35,25.5),(41,29.5)])+hole(39.3,52.5,6.3,7.3)+hole(60.7,52.5,6.3,7.3),W))
PHONE=smooth([(38.5,37),(42.5,33.4),(46.4,36.4),(47.4,41.6),(45.2,44.4),(48.4,50.2),(54.2,54.2),(57.2,52.3),(62.2,53.8),(65,58),(61.6,61.8),(54,62),(46,57.4),(40.4,50.4),(37.6,43.2)])
app('whatsapp com.rtosta.zapzap zapzap com.whatsapp.WhatsApp whatsapp-desktop whatsapp-for-linux whatsapp-nativefier io.github.mimbrero.WhatsAppDesktop com.github.eneshecan.WhatsAppForLinux whatsie','5fda6f 22b24c',
    F(disc(50,48,30)+'M26.5 66L20 82l17-5.5z',W),F(disc(50,48,24.5),'3fcb5c 27b54c',h=0),F(PHONE,W))
BODY=lambda x,y,w,h: f'M{f(x+3)} {f(y)}h{f(w-6)}a3 3 0 0 1 3 3v{f(h-3-w/2)}a{f(w/2)} {f(w/2)} 0 0 1 {f(-w)} 0v{f(-(h-3-w/2))}a3 3 0 0 1 3-3z'
app('teams com.github.IsmaelMartinez.teams_for_linux teams-for-linux com.microsoft.Teams teams_for_linux microsoft-teams teams-insiders','f5f4fc e0def4',
    F(disc(83,34,7.5),'5a62d0',fine=1),F(BODY(69,45,25,27),'5a62d0',fine=1),F(disc(60,27,10.5),'7b83eb'),F(BODY(40,42,40,42),'7b83eb'),
    F(rr(11,31,45,45,5),'\\5b63d1 3f46ab'),F('M22.500 43h22v6h-8v20h-6v-20h-8z',W,h=0))
