<p align="center">
  <img src="assets/banner.png" alt="Avela. Evindeymiş gibi hisset. Üstünde kedi, tilki, ördek ve penguen duran dock." width="100%">
</p>

<div align="center">

![Her gün kullanılan bir masaüstünde Avela: widget'lar, çubuktaki menü, takvim ve bütün masaüstüne rengini veren duvar kâğıtları](docs/images/tour.gif)

<sub>Avela'yı yapanın her gün kullandığı masaüstünde çekildi. Görseller <a href="#session">Avela'nın kendi masaüstünden</a>; o hâlâ <b>deneme aşamasında</b>. Plasma'nın üstündeki Avela benzer görünür ama aynısı değildir.</sub>

</div>

<p align="center">
  <b>Tek komutla hazır bir masaüstü, hem de istediğin renkte.</b>
</p>

<p align="center">
  <a href="README.md">English</a> | <b>Türkçe</b> | <a href="README.da.md">Dansk</a>
</p>

<p align="center">
  <img alt="KDE Plasma 6.6+" src="https://img.shields.io/badge/KDE%20Plasma-6.6%2B-5a3fd8?style=flat-square&amp;labelColor=1b1a26">
  <img alt="Kubuntu, Arch and more" src="https://img.shields.io/badge/Linux-Kubuntu%20%C2%B7%20Arch-2f6be6?style=flat-square&amp;labelColor=1b1a26">
  <img alt="English | Türkçe | Dansk" src="https://img.shields.io/badge/dil-English%20%7C%20Türkçe%20%7C%20Dansk-139a80?style=flat-square&amp;labelColor=1b1a26">
  <a href="LICENSE"><img alt="GPL-3.0" src="https://img.shields.io/badge/Lisans-GPL--3.0-e8651f?style=flat-square&amp;labelColor=1b1a26"></a>
  <a href="https://buymeacoffee.com/kalach"><img alt="Bana bir kahve ısmarla" src="https://img.shields.io/badge/Buy%20me%20a%20coffee-%E2%98%95-e8395f?style=flat-square&amp;labelColor=1b1a26"></a>
</p>

<p align="center">
  <a href="#look"><kbd>&nbsp;Görseller&nbsp;</kbd></a>&nbsp;
  <a href="#install"><kbd>&nbsp;Kurulum&nbsp;</kbd></a>&nbsp;
  <a href="#tour"><kbd>&nbsp;Tanıtım&nbsp;</kbd></a>&nbsp;
  <a href="#session"><kbd>&nbsp;Avela&nbsp;oturumu&nbsp;</kbd></a>&nbsp;
  <a href="#commands"><kbd>&nbsp;Komutlar&nbsp;</kbd></a>&nbsp;
  <a href="#safety"><kbd>&nbsp;Güvenlik&nbsp;</kbd></a>&nbsp;
  <a href="#questions"><kbd>&nbsp;Sorular&nbsp;</kbd></a>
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
<img src="docs/images/icon-packs.png" alt="Aynı on bir simge altı pakette: renkli, aydınlık, koyu, cam, kâğıt ve ince çizgi" width="100%"><br>
<b>Altı simge paketi</b><br>
Renkli, aydınlık, koyu, cam, kâğıt ve ince çizgi; 300'e yakın program ve oyun bunlar için ayrı çizildi.
</td>
<td width="50%" valign="top">
<img src="docs/images/pointers.webp" alt="Fare imleçlerinden on ikisi: ok, el ve bekleme imleci" width="100%"><br>
<b>On dört fare imleci</b><br>
Sade siyah ve beyazdan arıya, uğur böceğine ve rokete kadar. Beklerken hareket ederler; eğlenceli olanlar okun yanında da biraz kıpırdar.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/widgets.webp" alt="Birçok tasarım ve renkte saat, hava durumu, hafta, not ve sistem widget'ları" width="100%"><br>
<b>Widget'lar</b><br>
Afiş gibi bir saatten saati bilen bir kediye kadar yirmi üç çeşit. Doğrudan masaüstünde yerleştirirsin. Sen eklemeden hiçbiri gelmez.
</td>
<td width="50%" valign="top">
<img src="docs/images/pets.webp" alt="Dock'un üstünde kedi, tilki, penguen ve yavrularıyla bir ördek" width="100%"><br>
<b>Evcil hayvanın</b><br>
Kediler, köpekler, tilki, tavşanlar, ördek, penguen ve kirpi istersen dock'ta ya da üst barda yaşar. Oynar, uyur ve sevilmekten hoşlanırlar.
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

İki şekilde kullanabilirsin, istersen ikisi birden kurulu olabilir:

| | Plasma'nın üstünde | Kendi başına bir masaüstü |
| :-- | :-- | :-- |
| **Ne görürsün?** | Plasma'nın panelleri, Avela görünümüyle | Plasma'nınkiler yerine Avela'nın kendi barı, dock'u, launchpad'i, bildirimleri ve ayarları |
| **Pencereleri kim yönetir?** | her zamanki gibi KWin | her zamanki gibi KWin |
| **Ne durumda?** | panellerini korumak isteyenler için | rehberin önerdiği, henüz genç, yenilikler burada olur |
| | [Kurulum](#install) | [Göz at](#session) |

<a id="install"></a>

## Kurulum

Tek komut yeter, gerisini terminaldeki rehber sorar: Avela [kendi başına bir masaüstü](#session) mü olsun yoksa şu anki Plasma'nın üstünde mi dursun, hangi programlar, hangi giriş ekranı.

Komut her yerde aynı: Kubuntu, Ubuntu, CachyOS, Manjaro, EndeavourOS, Arch. Wayland üzerinde **KDE Plasma 6.6 veya daha yenisi** gerekir; Kubuntu'da bu 26.04'ten beri var. Konsole'u aç, şunu yapıştır ve Enter'a bas:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

Rehber

1. bilgisayarına bakar ve neyin eksik olduğunu söyler,
2. birkaç soru sorar; Enter öneriyi seçer, her adım atlanabilir,
3. olacakların tam listesini gösterir ve ancak sen evet deyince başlar.

Yarıda kesilirse aynı komut kaldığı yerden devam eder. Türkçe, İngilizce ve Danca konuşur.

Sonra oturumu kapat, giriş ekranındaki listeden **Avela**'yı seç ve giriş yap. İlk açılış nasıl istediğini sakin adımlarla sorar: dil, klavye, duvar kâğıdı, cam ya da mat, simgeler, programlar, evcil hayvan. Bundan sonra terminale gerek yok.

<p align="center">
<img src="docs/images/first-start.webp" alt="Yeni kurulmuş Kubuntu 26.10'da ilk açılış: bir resim seç, masaüstü renklerini ondan alsın" width="80%"><br>
<sub>İlk açılış, yeni kurulmuş bir Kubuntu 26.10'da</sub>
</p>

Bir betiği çalıştırmadan önce okumayı seviyorsan:

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

> [!NOTE]
> Avela henüz genç. Arch tabanlı sistemlerde, Kubuntu 26.04 ve 26.10'da denendi. Kurucu Fedora, Debian ve openSUSE'yi de tanır ama onlar daha az denendi. Bir şey ters mi gitti ya da bir fikrin mi var? [Çekinmeden yaz](https://github.com/kalachbeg/avela-shell/issues), her bildirim işe yarar.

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
| `--keep=LİSTE` | kendi `colours`, `icons`, `pointers`, `windows`, `panels`, `wallpaper`, `gtk` ya da `terminal` ayarını korur; `all` ve `none` da olur |
| `--no-layout` | panellerine ve duvar kâğıdına dokunmaz |
| `--no-apply` | yalnızca dosyaları kopyalar |

</details>

<a id="tour"></a>

## Kısa bir tur

Plasma'nın üstünde Avela böyle:

- **Başlat menüsü:** Sabitlenen programlar, arama ve güç düğmeleri. Yaz ve Enter'a bas.
- **Kontrol paneli:** Ağ, Bluetooth, ses, parlaklık, müzik, renkler ve güç tek yerde.
- **Ayarlar:** En çok değiştirilen ayarlar on sade sayfada. Gerisi Sistem Ayarları'nda açılır.
- **Launchpad:** Bütün programlar tam ekranda, dock'tan tek tık uzakta.

**Kendine göre ayarla.** Simgelerin altı paketi var: renkli, açık, koyu, saydam cam, kağıt ve ince çizgi. 300'e yakın program ve oyunun kendi çizimi var; küçük boyların her biri ayrıca çizildiği için net kalıyor. Başlat düğmesi kullandığın sistemin işaretini gösterir. 26 dağıtımın işareti hazır, yanında Avela'nın kendi işaretleri var, istersen kendi resmini de koyabilirsin. Fare imlecinin on dört çeşidi var: senin renginde yapraklı olanı, siyahı, beyazı ve saydam camı; eğlencesine de arılı, kelebekli, uğur böcekli, patili, avokadolu ve kar taneli olanlar, bir roket ve bir kâğıt uçak. Şafaktaki dağ sırtlarından yıldızların altındaki Avela işaretine kadar on duvar kâğıdı da seni bekliyor.

Dahası da var: klasörler, dosya türleri, aygıtlar ve tepsi için simgeler, istersen ekran kenarına gelene kadar gizlenen bir üst bar ve pencerelerin arkasında yavaşça yağan kar veya yağmur.

<a id="session"></a>

## Kendi başına bir masaüstü

Giriş ekranında **Avela**'yı seçersen ona özel yazılmış bir kabuk açılır: bar, dock, launchpad, kontrol paneli, bildirimler, ayarlar ve kilit ekranının görünümü Avela'nındır. Gerisi bildiğin KDE. Pencereleri KWin, kısayolları, ekranları ve sesi KDE'nin hizmetleri yönetir, hepsi de şu anki ayarlarını kullanır. Plasma giriş ekranında olduğu gibi durur.

> [!WARNING]
> Bu bölüm **deneme aşamasında**. Sanal ekranda otomatik testlerden geçti ve kabuk, tek bir gerçek bilgisayarda açık bir Plasma oturumunun içinde kullanılıyor. Gerçek bir bilgisayarda oturum açarak henüz denenmedi; birden çok ekran, dizüstü bilgisayarlar ve uyku modu da denenmedi. Günlük masaüstün Plasma olarak kalsın. Avela'nın kabuğu üst üste üç kez çökerse Plasma'nın panelleri kendiliğinden geri gelmeli.

Görseller [sayfanın üst kısmında](#look).

**Her gün**

- **Dock önizlemeleri:** bir programın pencereleri, simgesinin üstünde canlı görünür. Plasma'da sabitlediğin programlar da birlikte gelir.
- **Kendi sıran:** dock'ta bir programı basılı tut ve istediğin yere bırak.
- **Kontrol paneli:** ağ, Bluetooth, her programın ses düzeyi, parlaklık, müzik, odaklanma sayacı ve oyun modu.
- **Piller:** fare, klavye ve kulaklık, bilgisayara bildiriyorsa, ne kadar dolu olduğunu barda gösterir.
- **Fare:** tekerleğin hızı ayarlanır, orta tuşa basılı tutunca sayfa kayar. Oyunlar ve Blender gibi programlar tuşu kendileri kullanır.
- **Pano:** Super+V daha önce kopyaladıklarını geri getirir. Oturumu kapatınca unutulur.

**Bilgisayarının bakımı**

- **Sorun ne?** Ses yok, internet yok, bilgisayar yavaş: neyin çalışmadığını seç. Avela bakar ve şimdi ne yapman gerektiğini sade bir dille söyler.
- **Güncellemeler:** neyin beklediği, hepsi için tek düğme ve sistemin anlık görüntü alıyorsa geri dönüş yolu.
- **Programlar:** neler kurulu, birini kaldırınca yanında neler gider, geride ne kalır.
- **Windows programları:** bir .exe açınca Avela, Linux sürümü olup olmadığını ya da onu neyin çalıştırabileceğini söyler.
- **Yedekleme:** kişisel klasörünün başka bir diskte kopyaları; eski sürümleri geri getirebilirsin. Bu bölüm yeni, bu yüzden önemli dosyalarının şimdilik ikinci bir kopyasını da sakla.

**Senin görünümün**

- **Renkler duvar kâğıdından:** resimdeki kadar güçlü ya da senin istediğin kadar. Avela'nın bulduğu ana rengi, üç öneriden birini ya da kendi rengini seç. Terminal, Firefox ve Helium da bu renklere bürünebilir.
- **Hazır düzenler:** bar, dock ve pencereler tek tıkla kurulur, tek tıkla kendi düzenine dönersin.
- **Kendiliğinden dizilen pencereler:** yarı yarıya ya da biri büyük, ötekiler yanında. Sen isteyene kadar kapalıdır.
- **Küçük şeyler:** saat için dokuz yazı biçimi, hesabın için resimler, solda ya da sağda pencere düğmeleri.
- **Yüzeyler:** cam, kumlu cam ya da düz; arkasının ne kadar görüneceğine sen karar verirsin.
- **Hareketli duvar kâğıtları:** Avela'nın kendi resimlerinde sis ve ışık, senin bir videon ya da bilgisayarındaki bir Wallpaper Engine videosu. Ekranı dolduran pencerelerin arkasında, oyunda ve pilde dururlar.
- **Paylaş:** renkler, simgeler ve duvar kâğıdı tek dosyada. Başkasının görünümünü uygulamadan önce görürsün, sonra kendininkine dönebilirsin.

Yalnızca bu bölümü kurmak için. Paket kurmadan önce sorar:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash -s -- --session
```

Sonra oturumu kapatıp **Avela**'yı seç. İstersen önce bir göz at:

```sh
/usr/share/avela/session/avela-session    # bir pencerede; ayar değişiklikleri kapatınca unutulur
/usr/share/avela/bin/avela shell on       # şu anki Plasma oturumunda; pencerelerin açık kalır
/usr/share/avela/bin/avela shell off      # yeniden Plasma'nın panelleri
```

Güncellemek için kurulum komutunu yeniden çalıştır. Açık olan oturum, yeniden giriş yapana kadar kendi sürümünde kalır. Yalnızca bu bölümü kaldırmak için `~/.local/share/avela-source/uninstall.sh --session` çalıştır.

Plasma'nın panellerine göre henüz olmayanlar: Plasma araç takımları, birden çok panel ve etkinlikler. Takvim hava durumunu Open-Meteo'dan alır.

<details>
<summary><b>Bir kez parolanı isteyenler</b></summary>
<br>

Bazı işleri yalnızca bilgisayarın yöneticisi yapabilir. Avela'nın her biri için küçük bir parçası var ve sen kurmadıkça hiçbiri kurulu değildir. İlk ikisi gerektiğinde ayarlar sana komutu gösterir.

| Parça | Ne için? |
| :-- | :-- |
| `sudo /usr/share/avela/session/root/setup` | güncellemeleri ayarlardan kurmak |
| `sudo /usr/share/avela/session/remove/setup` | programları ayarlardan kaldırmak |
| `sudo /usr/share/avela/session/charge/setup` | Linux'un tanımadığı birkaç kablosuz alıcının pilini okumak |
| `sudo /usr/share/avela/session/scroll/setup` | basılı tutulan orta tuşun Windows'taki gibi kendi kendine kaydırması; bir sonraki girişten itibaren. Avela'yı oturum olarak kurunca kendiliğinden gelir |

İlk ikisi her işlemde parolanı sorar. Bir parçayı geri almak için sonuna `--remove` ekle; masaüstünün kendisini kaldırmadan önce yap bunu.

</details>

<details>
<summary><b>Giriş ekranı ve kilit ekranı</b></summary>
<br>

**Giriş ekranı.** Bütün bilgisayarın giriş ekranını değiştirir, ama yalnızca sen istersen:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash -s -- --login
```

Bu komut da giriş ekranı `main` dalına ulaşınca çalışır. Önce sorar ve bir şeyi değiştirmeden önce yeni ekranı kısaca gösterir. Plasma ve diğer masaüstleri orada yine seçilebilir. Eski giriş ekranı kurulu kalır. Avela'nınki beş dakika içinde üç kez açılamazsa eskisi kendiliğinden geri gelmeli; `~/.local/share/avela-source/uninstall.sh --login` ile de geri alabilirsin.

Hiç giriş yapamazsan: Ctrl+Alt+F3'e bas, orada giriş yap, `sudo /var/lib/avela-login/back.sh off` çalıştır ve yeniden başlat.

> [!WARNING]
> Giriş ekranı yalnızca deneme ortamında çalıştı. Gerçek bir açılışta, birden çok ekranla, parmak iziyle veya akıllı kartla henüz denenmedi.

**Kilit ekranı.** Avela oturumu, KDE'nin kendi kilidini Avela görünümüyle kullanır. Plasma'da kapalıdır. `/usr/share/avela/session/lock-screen on` sonraki girişten itibaren açar, `off` yeniden kapatır.

</details>

<a id="commands"></a>

## Komutlar

Hiçbirine mecbur değilsin, hepsi ayarlar penceresinde var. Terminali seviyorsan ya da öğrenmek istiyorsan:

| Komut | Ne yapar? |
| :-- | :-- |
| <code>avela settings</code> | ayarları açar |
| <code>avela bar full&#124;away&#124;hidden</code> | üst bar: hep görünür, bir pencere ekranı doldurunca çekilir ya da gerekene kadar gizli |
| <code>avela dock always&#124;away&#124;hidden</code> | dock: hep görünür, pencerelere yer açar ya da gerekene kadar gizli |
| <code>avela weather off&#124;snow&#124;rain</code> | pencerelerin arkasında hava: kapalı, kar, yağmur |
| <code>avela color style normal&#124;light&#124;dark&#124;clear&#124;paper&#124;line</code> | simge paketi |
| <code>avela color mark system&#124;avela&#124;own</code> | başlat düğmesindeki işaret; `system` dağıtımının işaretidir |
| <code>avela color pointer black</code> | fare imleci: avela, black, white, glass, lily, swirl, bee, butterfly, ladybird, paw, avocado, rocket, snow veya plane |
| <code>avela color auto</code> | rengi duvar kâğıdından alır |
| <code>avela color custom '#8fbad6'</code> | kendi rengini kullanır |

Terminal `avela` komutunu bulamazsa `~/.local/bin/avela` yaz.

<a id="safety"></a>

## Neyi değiştirir, nasıl geri alınır?

- **Önce sorar.** `--yes` kullanmadıkça paketler ve paneller yalnızca sen evet deyince değişir.
- **Ev klasöründe kalır.** Parolanı yalnızca paket yöneticisi ister. [Kendi başına masaüstü](#session) ve giriş ekranı sisteme de dosya kopyalar, ama yalnızca sen kurarsan.
- **Kendi hâlindedir.** Hesap yok, takip yok. Plasma'nın üstünde, kurulumdan sonra internete bağlanmaz. Kendi masaüstünde üç şey için bağlanır, onlar da sen istersen: bir şehir seçtiysen hava durumu, güncellemelere bakmak ve "Sorun ne?" sayfasındaki internet kontrolü.
- **Geri alınır.** Değiştirebileceği her şey önce kopyalanır, tek komut hepsini geri getirir. Kurulan paketler sen kaldırana kadar kalır.

### Zaten kendine göre bir düzenin varsa

Kurulum neyin olduğuna bakar: temalar, renkler, simgeler, fare imleçleri, paneller ve widget'lar, duvar kâğıdı, terminal, GTK ayarları, giriş ekranı ve kendiliğinden başlayan çubuklar. Bulduklarını söyler ve seçimi sana bırakır:

1. **Avela'nın görünümünü al.** Seninki kopyalanır, geri gelebilir.
2. **Bir kısmını koru.** Neyin kalacağını işaretlersin, gerisini Avela yapar.
3. **Yalnızca girişte.** Avela ikinci bir masaüstü olur, seninki olduğu gibi kalır.
4. **Dur.** Hiçbir şey değişmez.

Hiçbir şey kaldırılmaz, elle düzenlediğin hiçbir şey sorulmadan değiştirilmez. `--yes` ile kimseye sorulamaz, bu yüzden kendi panellerin, duvar kâğıdın ve elle düzenlediğin dosyalar kalır. `--keep=icons,terminal` neyin kalacağını söyler; `--keep=none` hiçbirini korumaz.

**Her zaman bir kopya vardır.** Her kurulumdan, güncellemeden ve kaldırmadan önce ayarların, paketlerinin ve hizmetlerinin listesi ve kısa bir notla birlikte `~/Avela-backup` içinde tarihli bir klasöre kopyalanır. Yer yoksa kurulum hiçbir şeyi değiştirmeden durur. En yeni altı kopya ve her zaman ilki kalır.

**Sistemin yapabiliyorsa anlık görüntü de alınır.** Snapper ya da Timeshift ayarlıysa kurulum, paket kurmadan ya da sistemi değiştirmeden önce "Before Avela" adlı bir sistem anlık görüntüsü alır. Yoksa bunu söyler ve kopyayla devam eder.

```sh
~/Avela-backup/2026-12-26_15-04-05/bring-back     # ayarların o kopyadaki hâline döner; Avela olmadan da çalışır
```

### Eski masaüstüne dönmek

Ayarlarda bunun için iki düğme var, **Sistem** sayfasında:

- **Eski masaüstüme dön.** Tema, renkler, simgeler, imleçler, paneller, duvar kâğıdı, terminal ve kilit ekranı eski hâline döner. Avela kurulu kalır. Başlat menüsündeki "Avela" ya da terminalde `avela on`, onu ayarlarınla geri getirir.
- **Eski masaüstüme dön, Avela'yı kaldır.** Aynısı, ardından Avela bilgisayardan kaldırılır. İki kez sorar, sistemde parçaları varsa parolanı bir kez ister. Avela ile gelen programlar, sen işaretlemedikçe kalır.

Oturumun açık kalır, programların kapanmaz. O ana kadarki hâlin önce kopyalanır. Tam ortasında elektrik giderse, sonraki girişte kaldığı yerden sürer.

**Güncellemek** için kurulum komutunu yeniden çalıştır. **Kaldırmak** için:

```sh
~/.local/share/avela-source/uninstall.sh     # ne olduğunu gösterir, sorar ve hepsini kaldırır; ya da kendi indirdiğin klasörde ./uninstall.sh
```

<a id="questions"></a>

## Sorular

<details>
<summary><b>Bu bir Linux dağıtımı mı?</b></summary>
<br>
Hayır. Zaten kullandığın KDE Plasma'nın üstüne ya da yanına ikinci bir masaüstü olarak kurulur.
</details>

<details>
<summary><b>Kendi pencere yöneticisi var mı?</b></summary>
<br>
Hayır. Hem Plasma'nın üstünde hem Avela'nın kendi masaüstünde pencereleri KDE'nin KWin'i yönetir. Başlık çubukları, döşeme, pencere kuralları ve kısayollar senin ayarladığın gibi kalır.
</details>

<details>
<summary><b>Normal KDE temalarını ve widget'larını kullanabilir miyim?</b></summary>
<br>
Plasma'nın üstünde evet: widget ekle, panelleri taşı, temayı değiştir. Avela'nın kendi masaüstünde Plasma widget'larına henüz yer yok.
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

Bugün KDE Plasma'nın üzerinde duruyor. KDE'nin pencere yöneticisi KWin kalıyor: olgun, oyunlarla ve ekranlarla iyi anlaşıyor, baştan yazmak için bir neden yok. Onun çevresinde gördüğün ve dokunduğun her şey ise adım adım Avela'nın kendisinin oluyor. Büyük bir kısmı hazır, bir kısmı hâlâ yolda.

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
- [Avela Pointers](https://github.com/kalachbeg/avela-pointers): on dört fare imleci takımı

Avela başkalarının emeği üzerinde duruyor. Bu projelerin arkasındaki herkese teşekkürler:

| Proje | Ne için? |
| :-- | :-- |
| [KDE Plasma ve Breeze](https://kde.org/plasma-desktop/) | masaüstünün kendisi ve eksikleri tamamlayan simgeler |
| [Quickshell](https://quickshell.org) | Avela'nın kendi masaüstü bununla yazıldı |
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
