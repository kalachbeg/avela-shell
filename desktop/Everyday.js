.pragma library
// What people type when they look for a page of the settings, in the words they know from elsewhere: English, Danish and Turkish side by side,
// because many mix them. The search of the start menu and that of the settings both ask here.
const words = {
    look: "theme, logo, distro, start sign, dark mode, light mode, style, personalize, personalise, customize, color, transparent, glass, blur, tema, mørk, lys tilstand, tilpas, gennemsigtig, karanlık, koyu, açık mod, kişiselleştir, renk, saydam, cam, bulanık, personalization, personalisation, animation, windows theme, kişisel, animasyon, tilpasning",
    wallpaper: "background, desktop picture, photo, baggrund, skrivebordsbaggrund, tapet, arka plan, duvar kağıdı, masaüstü resmi",
    desktop: "taskbar, task bar, panel, start menu, notification, blue light, night mode, proceslinje, værktøjslinje, startmenu, besked, meddelelse, natlys, görev çubuğu, başlat menüsü, bildirim, mavi ışık, gece ışığı, gece modu, widgets, system tray, action center, bildirim merkezi, araçlar, meddelelsescenter",
    programs: "default app, open with, browser, standardprogram, standardapp, åbn med, varsayılan, birlikte aç, tarayıcı, default apps, file association, standardapps, varsayılan uygulamalar, dosya türü",
    software: "uninstall, remove program, delete program, apps, applications, installed, install, afinstaller, fjern program, slet program, installer, kaldır, uygulama, program sil, programı kaldır, yüklü, yükle, add or remove programs, apps and features, microsoft store, app store, store, download, get programs, tilføj eller fjern, butik, hent, program ekle, uygulama yükle, mağaza, indir, program kur",
    account: "account, password, login, user, language, region, time format, date, profile, adgangskode, kodeord, bruger, konto, sprog, dato, profil, şifre, parola, hesap, kullanıcı, dil, bölge, tarih, saat, profil, time zone, timezone, clock, sign in, family, other users, guest, tidszone, ur, andre brugere, familie, saat dilimi, diğer kullanıcılar, aile, misafir, oturum",
    screen: "monitor, ekran ışığı, ışık, resolution, scale, scaling, zoom, refresh rate, hertz, skærm, opløsning, skalering, monitör, ekran, çözünürlük, ölçek, yenileme hızı, second screen, projector, orientation, rotate, main display, ekstra skærm, projektor, roter, ikinci ekran, projeksiyon, döndür, ana ekran",
    sound: "volume, audio, speaker, headphones, headset, mic, output, lydstyrke, højttaler, hovedtelefon, mikrofon, ses, hoparlör, kulaklık, mikrofon",
    input: "touchpad, cursor, keyboard layout, two languages, switch language, alt shift, scroll, shortcut, hotkey, keys, markør, tastatur, to sprog, skift sprog, rulle, genvej, genvejstast, imleç, klavye, iki dil, dil değiştir, dokunmatik, kaydırma, kısayol, tuş, accessibility, ease of access, sticky keys, screen reader, narrator, pointer precision, mouse speed, tilgængelighed, hjælp til handicap, skærmlæser, erişilebilirlik, ekran okuyucu, engelli, fare hızı",
    printers: "print, scanner, udskriv, yazıcı, yazdır, çıktı",
    network: "wifi, wlan, internet, ethernet, lan, vpn, router, netværk, trådløst, kablosuz, internet, ağ, modem, internet settings, airplane mode, hotspot, flytilstand, uçak modu, modem ayarı",
    bluetooth: "pair, wireless headphones, wireless mouse, parring, trådløs mus, eşleştir, kablosuz kulaklık, kablosuz fare",
    phone: "android, iphone, mobile, mobil, telefon, cep telefonu",
    power: "battery, charge, charging, sleep, hibernate, startup, autostart, screen off, power saving, batteri, oplad, opstart, dvale, slumre, strøm, pil, şarj, başlangıç, otomatik başlat, uyku, güç, enerji",
    doctor: "problem, error, fix, repair, troubleshoot, not working, clock is wrong, fejl, reparer, virker ikke, hjælp, sorun, hata, onar, çalışmıyor, yardım, saat yanlış, feedback, bug, report, support, github, storage sense, clean up, disk cleanup, tilbagemelding, support, ryd op, geri bildirim, hata bildir, destek, temizle, disk temizleme",
    about: "storage, disk space, free space, memory, ram, version, computer name, specs, task manager, lager, lagerplads, ledig plads, hukommelse, version, depolama, boş alan, bellek, sürüm, bilgisayar adı, old desktop, undo, uninstall avela, reset, gammelt skrivebord, fortryd, afinstaller avela, nulstil, eski masaüstü, geri al, avelayı kaldır, sıfırla, device manager, control panel, about this pc, device specifications, running programs, enhedshåndtering, kontrolpanel, om denne pc, jobliste, aygıt yöneticisi, denetim masası, bu bilgisayar, görev yöneticisi, çalışan programlar",
    updates: "update, upgrade, restore, snapshot, opdater, opdatering, gendan, güncelle, güncelleme, geri yükle, eski haline, windows update, new version, ny version, yeni sürüm",
    backup: "back up, copy, sikkerhedskopi, sikkerhedskopiering, kopi, yedek, yedekle, kopya",
    ready: "driver, codec, nvidia, graphics card, emoji, driver, grafikkort, sürücü, ekran kartı, kodek",
    command: "terminal, console, shell, prompt, cmd, powershell, command prompt, bash, konsol, kommandoprompt, komut, komut istemi, uçbirim"
}
// the same letters for everybody: without accents, the Turkish dotless i, hyphens and spaces
function plain(t) { return t.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/ı/g, "i").replace(/ø/g, "o").replace(/æ/g, "ae") }
function tight(t) { return plain(t).replace(/[\s\-–.]/g, "") }
const lists = Object.keys(words).map(p => [p, words[p].split(", ").map(tight)])
// the pages meant by it, from two letters on; words may be cut short or have an ending
function pages(q) { const t = tight(q); return t.length < 2 ? [] : lists.filter(l => l[1].some(w => w.startsWith(t) || w.length > 4 && t.startsWith(w) || t.length > 4 && w.includes(t))).map(l => l[0]) }
