<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.png">
    <img src="assets/banner-dark.png" alt="Avela Shell, et roligt skrivebordslag til KDE Plasma" width="860">
  </picture>
</p>

<p align="center"><a href="README.md">English</a> · <a href="README.tr.md">Türkçe</a> · <b>Dansk</b></p>

Én kommando gør et almindeligt KDE Plasma 6 til et færdigt skrivebord: toplinje, dock, startmenu, kontrolpanel, indstillinger, ikoner, baggrund, terminal og de programmer, du skal bruge for at komme i gang. Bagefter skifter ét klik farven på det hele.

Avela Shell er lavet til dig, der er ny på Linux og vil have et roligt og flot system uden at samle temaer og rette i filer i en uge. Du bliver på KDE, og én kommando fjerner det igen.

![Det samme skrivebord i fire farver](docs/images/colours.gif)

## Installation

Du skal være logget ind i **KDE Plasma 6.8 eller nyere** på Wayland. På Arch-baserede systemer (Arch, CachyOS, EndeavourOS, Manjaro og andre) indsætter du dette i Konsole:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

Vil du læse koden først? Det er en god vane:

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

Installationen viser, hvad der mangler, og spørger, før den installerer pakker eller udskifter dine paneler og din baggrund. De gamle bliver gemt.

> [!NOTE]
> Avela er nyt og er indtil nu kun brugt på Arch-baserede systemer. På andre distributioner kan det ikke hente pakker selv, men fortæller dig, hvad der mangler. Skriv gerne, hvordan det går.

<details>
<summary><b>Hvad bliver installeret?</b></summary>

| | |
| --- | --- |
| Nødvendigt | Dele af Plasma, Python, ImageMagick, librsvg, layer-shell-qt |
| Programmer | Dolphin, Konsole, Kate, Ark, Gwenview, Okular, Spectacle, Discover, btop, fastfetch, JetBrains Mono |
| Fra AUR, hvis du har paru eller yay | Darkly (programstil), Better Blur DX (sløring bag vinduer) |

`./install.sh --no-packages` installerer ingen af dem, `--no-layout` beholder dine paneler og din baggrund, og `--help` viser resten.

</details>

## Det får du

| | |
| --- | --- |
| ![Startmenu](docs/images/start-menu.png) | ![Kontrolpanel](docs/images/control-panel.png) |
| **Startmenu** med fastgjorte programmer, søgning og tænd/sluk-knapper | **Kontrolpanel** til netværk, lyd, lysstyrke, medier, farver og strøm |
| ![Indstillinger](docs/images/settings.png) | ![Launchpad](docs/images/launchpad.png) |
| **Indstillinger** på ti enkle sider; resten åbner i Systemindstillinger | **Launchpad** med alle programmer i fuld skærm |

- **Én farve til det hele.** Følg baggrunden, vælg fra paletten, eller bland din egen. Vinduer, paneler, mapper, filikoner, Konsole og btop skifter sammen. Standardtemaet er avocado.
- **Ikoner** til mapper, filtyper, enheder og statusområdet i én mat stil.
- **Toplinje,** der altid er synlig, eller skjult, indtil du rører skærmkanten.
- **Vejr,** hvis du har lyst: stille sne eller regn bag vinduerne.
- **Sprog:** dansk, engelsk og tyrkisk.

## Kommandoer

```sh
avela settings                  # indstillinger
avela bar full|hidden           # toplinje: synlig | skjult
avela weather off|snow|rain     # vejr: fra | sne | regn
avela color auto                # følg baggrunden
avela color custom '#8fbad6'    # din egen farve
```

Hvis terminalen ikke finder `avela`, så brug `~/.local/bin/avela`.

## Opdatering og fjernelse

Kør installationskommandoen igen for at opdatere. Sådan fjerner du Avela og får dine gamle paneler, din baggrund og dit udseende tilbage:

```sh
~/.local/share/avela-source/uninstall.sh     # eller ./uninstall.sh i din egen kopi
```

Installerede pakker bliver liggende; dem fjerner du med din pakkehåndtering.

## Vær med

Idéer, fejlmeldinger, oversættelser og kode er velkomne. Du behøver ikke være programmør. Formularerne er på engelsk, men du må gerne skrive på dansk.

- [Meld et problem](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Foreslå noget](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Spørg, eller vis dit skrivebord](https://github.com/kalachbeg/avela-shell/discussions)
- [Sådan bidrager du](CONTRIBUTING.md)

Alle ændringer bliver gennemgået og godkendt af projektets ejer, før de bliver en del af Avela.

## Bygget på

Avela bygger på andres arbejde. Tak til [KDE Plasma](https://kde.org/plasma-desktop/), [Darkly](https://github.com/Bali10050/Darkly), [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx), [btop](https://github.com/aristocratos/btop), [fastfetch](https://github.com/fastfetch-cli/fastfetch), [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) og [Conflux](https://github.com/MoshiurRahmanAdib/Conflux-Icon-Theme)-ikonerne. Detaljer og licenser står i [CREDITS.md](CREDITS.md).

## Licens

[GPL-3.0-or-later](LICENSE)
