<p align="center">
  <a href="README.md">English</a> | <b>Türkçe</b> | <a href="README.da.md">Dansk</a>
</p>

<p align="center">
  <img src="assets/banner.png" alt="Avela Shell. Basit ve güzel bir Linux." width="100%">
</p>

<p align="center">
  <b>Tek komutla hazır bir masaüstü, hem de istediğin renkte.</b>
</p>

<p align="center">
  <img alt="KDE Plasma 6.8+" src="https://img.shields.io/badge/KDE%20Plasma-6.8%2B-5a3fd8?style=flat-square&amp;labelColor=1b1a26">
  <img alt="Arch-based Linux" src="https://img.shields.io/badge/Linux-Arch--based-2f6be6?style=flat-square&amp;labelColor=1b1a26">
  <img alt="English | Türkçe | Dansk" src="https://img.shields.io/badge/dil-English%20%7C%20Türkçe%20%7C%20Dansk-139a80?style=flat-square&amp;labelColor=1b1a26">
  <a href="LICENSE"><img alt="GPL-3.0" src="https://img.shields.io/badge/Lisans-GPL--3.0-e8651f?style=flat-square&amp;labelColor=1b1a26"></a>
  <a href="https://buymeacoffee.com/kalach"><img alt="Bana bir kahve ısmarla" src="https://img.shields.io/badge/Buy%20me%20a%20coffee-%E2%98%95-e8395f?style=flat-square&amp;labelColor=1b1a26"></a>
</p>

<p align="center">
  <a href="#look"><kbd>&nbsp;Görseller&nbsp;</kbd></a>&nbsp;
  <a href="#install"><kbd>&nbsp;Kurulum&nbsp;</kbd></a>&nbsp;
  <a href="#tour"><kbd>&nbsp;Tanıtım&nbsp;</kbd></a>&nbsp;
  <a href="#commands"><kbd>&nbsp;Komutlar&nbsp;</kbd></a>&nbsp;
  <a href="#safety"><kbd>&nbsp;Güvenlik&nbsp;</kbd></a>&nbsp;
  <a href="#session"><kbd>&nbsp;Avela&nbsp;oturumu&nbsp;</kbd></a>&nbsp;
  <a href="#questions"><kbd>&nbsp;Sorular&nbsp;</kbd></a>
</p>

<p align="center">
  <img src="docs/images/tour.webp" alt="Önce çubuktaki menü, sonra başlat ekranı, sonra ayarlar açılıyor" width="100%">
  <br><sub>Görseller Avela'nın sonraki sürümünden: kendi başına bir masaüstü ve hâlâ <b>deneme aşamasında</b>.<br>Aşağıdaki kurulum komutu KDE Plasma'nın üstündeki Avela'yı kurar; görünüşü benzer ama aynısı değildir. <a href="#session">Sonraki sürüm hakkında</a></sub>
</p>

<a id="look"></a>

## Bir göz at

<table>
<tr>
<td width="50%" valign="top">
<img src="docs/images/session-system.png" alt="Grafikler, sıcaklıklar ve programlarla çubuktaki menü" width="100%"><br>
<b>Logonun altındaki menü</b><br>
Çubuktaki logoya tıkla: bilgisayarın durumu, grafikler, sıcaklıklar ve programlar.
</td>
<td width="50%" valign="top">
<img src="docs/images/session-calendar.png" alt="Hava durumu, notlar ve bildirimlerle takvim" width="100%"><br>
<b>Takvim</b><br>
Saate tıkla: hava durumu, planların, notların ve bildirimler.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/session-launchpad.png" alt="Avela oturumunun launchpad ekranı" width="100%"><br>
<b>Launchpad</b><br>
Super tuşuna bas: bütün programlar ve tek bir arama kutusu.
</td>
<td width="50%" valign="top">
<img src="docs/images/session-settings.png" alt="Ayarlar, renk ve simge sayfası" width="100%"><br>
<b>Ayarlar</b><br>
Renkler, simgeler, aygıtlar ve bilgisayarın geri kalanı tek pencerede, arama kutusuyla.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/icon-packs.png" alt="Aynı on simge altı pakette: renkli, aydınlık, koyu, cam, kâğıt ve ince çizgi" width="100%"><br>
<b>Altı simge paketi</b><br>
Renkli, aydınlık, koyu, cam, kâğıt ve ince çizgi; 300'e yakın program ve oyun bunlar için ayrı çizildi.
</td>
<td width="50%" valign="top">
<img src="docs/images/pointers.webp" alt="On iki fare imleci: ok, el ve bekleme imleci" width="100%"><br>
<b>On iki fare imleci</b><br>
Sade siyah ve beyazdan arıya, uğur böceğine ve rokete kadar. Beklerken hareket ederler; eğlenceli olanlar okun yanında da biraz kıpırdar.
</td>
</tr>
</table>

## Avela nedir?

Linux'ta güzel bir masaüstü kurmak çoğu zaman birbirine uymayan temalar, simge paketleri ve
ayar dosyalarıyla geçen bir hafta demek. Avela Shell bunu tek seferde yapar: üst bar, dock,
başlat menüsü, kontrol paneli, ayarlar, simgeler, duvar kâğıdı, terminal ve işe başlamak için
gereken programlar, hepsi aynı sakin tarzda.

Yeni bir işletim sistemi değil. KDE Plasma'nın üstüne kurulur, KDE'den bildiğin her şey
çalışmaya devam eder ve tek komutla kaldırılır. Linux'a yeni başladıysan tam sana göre.

<a id="install"></a>

## Kurulum

Wayland üzerinde **KDE Plasma 6.8 veya daha yenisi** gerekir. CachyOS, EndeavourOS, Manjaro ve Arch gibi Arch tabanlı sistemlerde Konsole'u aç ve yapıştır:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

Kurulum sırasıyla

1. eksik paketleri listeler ve kurmadan önce sorar,
2. şu anki panellerini, duvar kâğıdını ve görünümünü saklar,
3. Avela'nın barını, dock'unu ve duvar kâğıdını yerleştirmeden önce sorar.

Bir betiği çalıştırmadan önce okumayı seviyorsan:

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

> [!NOTE]
> Avela henüz yeni ve şimdiye kadar yalnızca Arch tabanlı sistemlerde kullanıldı. Diğer dağıtımlarda paketleri kendisi kuramaz ama neyin eksik olduğunu söyler. Fedora, openSUSE veya Debian'da denersen nasıl gittiğini lütfen yaz.

<details>
<summary><b>Neler kuruluyor?</b></summary>
<br>

| | |
| :-- | :-- |
| **Gerekenler** | Plasma parçaları, Python, ImageMagick, librsvg, layer-shell-qt |
| **Programlar** | Dolphin, Konsole, Kate, Ark, Gwenview, Okular, Spectacle, Discover, btop, fastfetch, JetBrains Mono |
| **paru veya yay ile AUR'dan** | Uygulama stili için Darkly, bulanıklık için Better Blur DX |

| Seçenek | Ne yapar? |
| :-- | :-- |
| `--yes` | soru sormaz |
| `--no-packages` | paket kurmaz |
| `--no-layout` | panellerine ve duvar kâğıdına dokunmaz |
| `--no-apply` | yalnızca dosyaları kopyalar |
| `--logos` | kurulu programlarının logolarını da renge uydurur; bunlar bilgisayarında kalır |

</details>

<a id="tour"></a>

## Kısa bir tur

- **Başlat menüsü:** Sabitlenen programlar, arama ve güç düğmeleri. Yaz ve Enter'a bas.
- **Kontrol paneli:** Ağ, Bluetooth, ses, parlaklık, müzik, renkler ve güç tek yerde.
- **Ayarlar:** En çok değiştirilen ayarlar on sade sayfada. Gerisi Sistem Ayarları'nda açılır.
- **Launchpad:** Bütün programlar tam ekranda, dock'tan tek tık uzakta.

**Kendine göre ayarla.** Simgelerin üç tarzı var: elle çizilmiş, parlak ve mat. Başlat düğmesi için dört işaret, duvar kâğıdı olarak da sakin bir gece ormanından neon yağmura kadar on resim seni bekliyor.

Dahası da var: klasörler, dosya türleri, aygıtlar ve tepsi için simgeler, istersen ekran kenarına gelene kadar gizlenen bir üst bar ve pencerelerin arkasında yavaşça yağan kar veya yağmur.

<a id="commands"></a>

## Komutlar

Hepsi ayarlar penceresinde var. Terminali seviyorsan:

| Komut | Ne yapar? |
| :-- | :-- |
| <code>avela settings</code> | ayarları açar |
| <code>avela bar full&#124;hidden</code> | üst bar: hep görünür ya da gerekene kadar gizli |
| <code>avela dock always&#124;away&#124;hidden</code> | dock: hep görünür, pencerelere yer açar ya da gerekene kadar gizli |
| <code>avela weather off&#124;snow&#124;rain</code> | pencerelerin arkasında hava: kapalı, kar, yağmur |
| <code>avela color style drawn&#124;gloss&#124;matte</code> | simgelerin çizim tarzı |
| <code>avela color mark pear&#124;fold&#124;block&#124;leaf</code> | başlat düğmesindeki işaret |
| <code>avela color auto</code> | rengi duvar kâğıdından alır |
| <code>avela color custom '#8fbad6'</code> | kendi rengini kullanır |

Terminal `avela` komutunu bulamazsa `~/.local/bin/avela` yaz.

<a id="safety"></a>

## Neyi değiştirir, nasıl geri alınır?

- **Önce sorar.** `--yes` kullanmadıkça paketler ve paneller yalnızca sen evet deyince değişir.
- **Ev klasöründe kalır.** Parolanı yalnızca paket yöneticisi ister.
- **Kendi hâlindedir.** Hesap yok, takip yok. Kurulumdan sonra Avela internete bağlanmaz.
- **Geri alınır.** Kaldırma betiği eski panellerini, duvar kâğıdını ve görünümünü geri getirir. Kurulan paketler sen kaldırana kadar kalır.

**Güncellemek** için kurulum komutunu yeniden çalıştır. **Kaldırmak** için:

```sh
~/.local/share/avela-source/uninstall.sh     # ya da kendi indirdiğin klasörde ./uninstall.sh
```

<a id="session"></a>

## Sırada: kendi başına bir masaüstü

Avela bir yandan da Plasma'ya ihtiyaç duymayan bir kabuğa dönüşüyor. Kendi barı, dock'u, launchpad'i, ayarları, bildirimleri ve kilit ekranı var; Quickshell ile yazılıyor, pencereleri KDE'nin KWin'i yönetiyor.

> [!WARNING]
> Bu bölüm **deneme aşamasında**. Yukarıdaki kurulum komutu bunu kurmaz ve gerçek ekranlarda henüz çok az kullanıldı. Günlük masaüstün Plasma olarak kalsın.

Görseller [sayfanın üst kısmında](#look).

[`standalone`](https://github.com/kalachbeg/avela-shell/tree/standalone) dalında geliştiriliyor ve herkes için hazır olunca buraya geliyor. Nasıl deneneceği oradaki README'de yazıyor.

<a id="questions"></a>

## Sorular

<details>
<summary><b>Bu bir Linux dağıtımı mı?</b></summary>
<br>
Hayır. Zaten kullandığın KDE Plasma'nın üstüne kurulan bir katman.
</details>

<details>
<summary><b>Normal KDE temalarını ve widget'larını kullanabilir miyim?</b></summary>
<br>
Evet. Bu hâlâ Plasma: widget ekle, panelleri taşı, temayı değiştir.
</details>

<details>
<summary><b>Kendi duvar kâğıdımı kullanabilir miyim?</b></summary>
<br>
Tabii, güncelleme de onu değiştirmez. Otomatik renkte Avela ona uyar.
</details>

<details>
<summary><b>Plasma güncellemesinden sonra bulanıklık kayboldu.</b></summary>
<br>
Better Blur DX her yeni Plasma sürümü için yeniden derlenmeli. <code>paru -S --rebuild kwin-effects-better-blur-dx</code> ile yeniden kur, sonra oturumu kapatıp aç.
</details>

<details>
<summary><b>Hangi dilleri biliyor?</b></summary>
<br>
Türkçe, İngilizce ve Danca. Yeni bir dil, <code>shell/I18n.js</code> içinde bir sütun daha demek.
</details>

## Avela nereye gidiyor?

Avela, kendi adıyla bilinen bağımsız bir masaüstü olma yolunda ilerliyor. En çok önem verdiğimiz iki şey var:

- **Linux'u basitleştirmek.** Her şey ayarlardan, bir düğmeyle ve anlaşılır sözlerle yapılabilsin. Aynı işi yapan bir komut varsa, öğrenmek isteyenler için hemen yanında dursun.
- **Windows'tan ya da başka bir sistemden zahmetsiz geçiş.** Kurulum birkaç açık sorudan ibaret olsun, ilk gün hiçbir şeyi araştırmadan yolunu bulabilesin.

Bugün KDE Plasma'nın üzerinde duruyor. KDE'nin pencere yöneticisi KWin kalıyor: olgun, oyunlarla ve ekranlarla iyi anlaşıyor, baştan yazmak için bir neden yok. Onun çevresinde gördüğün ve dokunduğun her şey ise adım adım Avela'nın kendisinin oluyor. İlk bölümünü şimdiden deneyebilirsin: [Sırada: kendi başına bir masaüstü](#session).

**Gel, birlikte yapalım.** [En çok nerede yardıma ihtiyacımız var?](#contributing)

<a id="contributing"></a>

## Katkıda bulun

Fikirler, hata bildirimleri, çeviriler ve kod katkıları beklenir; programcı olman gerekmez. Formlar İngilizce ama Türkçe yazabilirsin. Her değişiklik eklenmeden önce proje sahibi tarafından incelenir.

Avela daha genç, yani tek bir kişi bile çok şey değiştirebilir. En çok bunlar işe yarar:

- **Linux'ta yeniysen:** nerede takıldığını yaz. Bunu senden iyi kimse göremez.
- **Dizüstün, birden çok ekranın ya da AMD veya Intel ekran kartın varsa:** dene ve ne olduğunu anlat.
- **Başka bir dil biliyorsan:** çeviri, bir sütun kelimeden ibaret.
- **Çiziyor ya da tasarlıyorsan:** simgeler, duvar kâğıtları ve bir şeyi kolaylaştıracak fikirler.
- **QML, Python ya da kabuk betiği yazıyorsan:** açık bir konuyu seç ya da kendi fikrinle gel.

**Nereden başlamalı?**

- [Sorun bildir](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Öneride bulun](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Adım adım anlatımlar wiki'de (İngilizce)](https://github.com/kalachbeg/avela-shell/wiki)
- [Soru sor ya da masaüstünü göster](https://github.com/kalachbeg/avela-shell/discussions)
- [Katkı rehberi (İngilizce)](CONTRIBUTING.md)

Avela ücretsiz ve öyle kalacak. Gününü biraz güzelleştiriyorsa [bana bir kahve ısmarlayabilirsin](https://buymeacoffee.com/kalach) ☕

## Teşekkürler

Yalnız bir parçasını mı istiyorsun? Simgelerin ve fare imleçlerinin kendi sayfası var, Avela olmadan da çalışırlar:

- [Avela Icons](https://github.com/kalachbeg/avela-icons): altı simge paketi
- [Avela Pointers](https://github.com/kalachbeg/avela-pointers): on iki fare imleci takımı

Avela başkalarının emeği üzerinde duruyor. Bu projelerin arkasındaki herkese teşekkürler:

| Proje | Ne için? |
| :-- | :-- |
| [KDE Plasma ve Breeze](https://kde.org/plasma-desktop/) | masaüstünün kendisi ve eksikleri tamamlayan simgeler |
| [Darkly](https://github.com/Bali10050/Darkly) | uygulama stili ve pencere çerçeveleri |
| [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx) | pencerelerin arkasındaki bulanıklık |
| [btop](https://github.com/aristocratos/btop) | sistem izleyici |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | terminalde sistem bilgisi |
| [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) | terminal yazı tipi |
| [Conflux](https://github.com/MoshiurRahmanAdib/Conflux-Icon-Theme) | kuruluysa ek simgeler |

Ayrıntılar ve lisanslar [CREDITS.md](CREDITS.md) dosyasında.

## Lisans

[GPL-3.0-or-later](LICENSE). Kullan, değiştir, paylaş ve açık tut.

## Yıldız geçmişi

<a href="https://github.com/kalachbeg/avela-shell/stargazers"><img src="docs/images/stars.svg" alt="Avela Shell yıldızlarının artışı" width="100%"></a>

<p align="center">
  <sub>Sakin masaüstleri için 🥑 ile yapıldı. Beğendiysen bir ⭐ başkalarının da bulmasını sağlar.</sub>
</p>
