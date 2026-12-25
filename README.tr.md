<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.png">
    <img src="assets/banner-dark.png" alt="Avela Shell, KDE Plasma için sakin bir masaüstü katmanı" width="860">
  </picture>
</p>

<p align="center"><a href="README.md">English</a> · <b>Türkçe</b> · <a href="README.da.md">Dansk</a></p>

Tek komut, sade bir KDE Plasma 6'yı bitmiş bir masaüstüne çevirir: üst bar, dock, başlat menüsü, kontrol paneli, ayarlar, simgeler, duvar kâğıdı, terminal ve işe başlamak için gereken programlar. Sonra tek tıkla hepsinin rengini değiştirirsin.

Avela Shell, Linux'a yeni başlayanlar için yapıldı. Günlerce tema toplamadan, dosya düzenlemeden sakin ve güzel bir sistemin olur. KDE'de kalırsın ve istersen yine tek komutla kaldırırsın.

![Aynı masaüstü dört farklı renkte](docs/images/colours.gif)

## Kurulum

Wayland üzerinde çalışan **KDE Plasma 6.8 veya daha yeni** bir oturum gerekir. Arch tabanlı sistemlerde (Arch, CachyOS, EndeavourOS, Manjaro ve benzerleri) şunu Konsole'a yapıştır:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

Önce ne yaptığını okumak istersen (iyi bir alışkanlıktır):

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

Kurulum neyin eksik olduğunu gösterir. Paket kurmadan ve panellerini ve duvar kâğıdını değiştirmeden önce sorar. Eskileri saklanır.

> [!NOTE]
> Avela henüz çok yeni ve şimdiye kadar yalnızca Arch tabanlı sistemlerde kullanıldı. Diğer dağıtımlarda paketleri kendisi kuramaz; neyin eksik olduğunu söyler. Denersen sonucu yaz, çok işimize yarar.

<details>
<summary><b>Neler kuruluyor?</b></summary>

| | |
| --- | --- |
| Gerekenler | Plasma parçaları, Python, ImageMagick, librsvg, layer-shell-qt |
| Programlar | Dolphin, Konsole, Kate, Ark, Gwenview, Okular, Spectacle, Discover, btop, fastfetch, JetBrains Mono |
| paru veya yay varsa AUR'dan | Darkly (uygulama stili), Better Blur DX (pencere bulanıklığı) |

`./install.sh --no-packages` bunların hiçbirini kurmaz, `--no-layout` panellerine ve duvar kâğıdına dokunmaz, `--help` diğer seçenekleri gösterir.

</details>

## Neler var?

| | |
| --- | --- |
| ![Başlat menüsü](docs/images/start-menu.png) | ![Kontrol paneli](docs/images/control-panel.png) |
| **Başlat menüsü:** sabitlenen programlar, arama ve güç düğmeleri | **Kontrol paneli:** ağ, ses, parlaklık, müzik, renkler ve güç |
| ![Ayarlar](docs/images/settings.png) | ![Launchpad](docs/images/launchpad.png) |
| **Ayarlar:** on sade sayfa, gerisi Sistem Ayarları'nda açılır | **Launchpad:** bütün programlar tam ekranda |

- **Her şey tek renkte.** Duvar kâğıdını izlet, paletten seç ya da kendi rengini yap. Pencereler, paneller, klasörler, dosya simgeleri, Konsole ve btop birlikte değişir. Varsayılan tema avokado.
- **Simgeler:** klasörler, dosya türleri, aygıtlar ve tepsi için tek bir mat stil.
- **Üst bar:** hep görünür ya da ekran kenarına gelene kadar gizli.
- **Hava:** istersen pencerelerin arkasında yavaşça yağan kar veya yağmur.
- **Diller:** Türkçe, İngilizce ve Danca.

## Komutlar

```sh
avela settings                  # ayarlar
avela bar full|hidden           # üst bar: görünür | gizli
avela weather off|snow|rain     # hava: kapalı | kar | yağmur
avela color auto                # duvar kâğıdını izle
avela color custom '#8fbad6'    # kendi rengin
```

Terminal `avela` komutunu bulamazsa `~/.local/bin/avela` yaz.

## Güncelleme ve kaldırma

Güncellemek için kurulum komutunu yeniden çalıştır. Avela'yı kaldırıp eski panellerine, duvar kâğıdına ve görünümüne dönmek için:

```sh
~/.local/share/avela-source/uninstall.sh     # ya da indirdiğin klasörde ./uninstall.sh
```

Kurulan paketler kalır, onları paket yöneticinle kaldırabilirsin.

## Katıl

Fikirler, hata bildirimleri, çeviriler ve kod katkıları beklenir. Programcı olman gerekmez. Formlar İngilizce ama Türkçe yazabilirsin.

- [Sorun bildir](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Öneride bulun](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Soru sor ya da masaüstünü göster](https://github.com/kalachbeg/avela-shell/discussions)
- [Nasıl katkı yapılır?](CONTRIBUTING.md)

Her değişiklik, Avela'ya eklenmeden önce proje sahibi tarafından incelenir ve onaylanır.

## Kullandığımız kaynaklar

Avela başkalarının emeği üzerinde duruyor. [KDE Plasma](https://kde.org/plasma-desktop/), [Darkly](https://github.com/Bali10050/Darkly), [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx), [btop](https://github.com/aristocratos/btop), [fastfetch](https://github.com/fastfetch-cli/fastfetch), [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) ve [Conflux](https://github.com/MoshiurRahmanAdib/Conflux-Icon-Theme) simgelerine teşekkürler. Ayrıntılar ve lisanslar [CREDITS.md](CREDITS.md) dosyasında.

## Lisans

[GPL-3.0-or-later](LICENSE)
