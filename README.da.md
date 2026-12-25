<p align="center">
  <a href="README.md">English</a> | <a href="README.tr.md">Türkçe</a> | <b>Dansk</b>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.png">
    <img src="assets/banner-dark.png" alt="Avela Shell, et roligt skrivebordslag til KDE Plasma" width="100%">
  </picture>
</p>

<p align="center">
  <b>🥑 Et færdigt KDE Plasma-skrivebord med én kommando, i den farve du kan lide.</b>
</p>

<p align="center">
  <img alt="KDE Plasma 6.8+" src="https://img.shields.io/badge/KDE%20Plasma-6.8%2B-777b22?style=for-the-badge&amp;labelColor=1c1b15">
  <img alt="Wayland, Arch-based" src="https://img.shields.io/badge/Wayland-Arch--based-777b22?style=for-the-badge&amp;labelColor=1c1b15">
  <img alt="English | Türkçe | Dansk" src="https://img.shields.io/badge/sprog-English%20%7C%20Türkçe%20%7C%20Dansk-777b22?style=for-the-badge&amp;labelColor=1c1b15">
  <a href="LICENSE"><img alt="GPL-3.0" src="https://img.shields.io/badge/Licens-GPL--3.0-777b22?style=for-the-badge&amp;labelColor=1c1b15"></a>
  <a href="https://github.com/kalachbeg/avela-shell/stargazers"><img alt="GitHub-stjerner" src="https://img.shields.io/github/stars/kalachbeg/avela-shell?style=for-the-badge&amp;labelColor=1c1b15&amp;color=777b22"></a>
</p>

<p align="center">
  <img src="docs/images/desktop.png" alt="Avela-skrivebordet: en smal linje øverst, en dock nederst og et filvindue imellem" width="100%">
  <br><sub>Navnet, filerne og enhederne på billederne er opdigtede.</sub>
</p>

<p align="center">
  <a href="#install"><kbd>&nbsp;Installation&nbsp;</kbd></a>&nbsp;
  <a href="#tour"><kbd>&nbsp;Rundtur&nbsp;</kbd></a>&nbsp;
  <a href="#colours"><kbd>&nbsp;Farver&nbsp;</kbd></a>&nbsp;
  <a href="#commands"><kbd>&nbsp;Kommandoer&nbsp;</kbd></a>&nbsp;
  <a href="#safety"><kbd>&nbsp;Sikkerhed&nbsp;</kbd></a>&nbsp;
  <a href="#questions"><kbd>&nbsp;Spørgsmål&nbsp;</kbd></a>
</p>

<br>

Et flot Linux-skrivebord plejer at koste en uge med temaer, ikonpakker og
konfigurationsfiler, der ikke passer sammen. Avela Shell klarer det på én gang: toplinje, dock,
startmenu, kontrolpanel, indstillinger, ikoner, baggrund, terminal og de programmer, du skal
bruge for at komme i gang, alt sammen i én rolig stil.

Det er ikke et nyt styresystem. Det ligger oven på KDE Plasma, så alt det, du kender fra KDE,
virker stadig, og én kommando fjerner det igen. Er du ny på Linux, er det lavet til dig.

---

<a id="install"></a>

## Installation

Du skal bruge **KDE Plasma 6.8 eller nyere** på Wayland. På Arch-baserede systemer som CachyOS, EndeavourOS, Manjaro og Arch selv åbner du Konsole og indsætter:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

Installationen

1. viser de pakker, du mangler, og spørger, før den installerer dem,
2. gemmer dine nuværende paneler, din baggrund og dit udseende,
3. spørger, før den sætter Avelas toplinje, dock og baggrund ind i stedet.

Vil du læse et script, før du kører det?

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

> [!NOTE]
> Avela er nyt og er indtil nu kun brugt på Arch-baserede systemer. Andre steder kan det ikke hente pakker, men det fortæller, hvad der mangler. Prøver du det på Fedora, openSUSE eller Debian, så skriv gerne, hvordan det gik.

<details>
<summary><b>Hvad bliver installeret?</b></summary>
<br>

| | |
| :-- | :-- |
| **Nødvendigt** | Dele af Plasma, Python, ImageMagick, librsvg, layer-shell-qt |
| **Programmer** | Dolphin, Konsole, Kate, Ark, Gwenview, Okular, Spectacle, Discover, btop, fastfetch, JetBrains Mono |
| **Fra AUR med paru eller yay** | Darkly til programmernes stil, Better Blur DX til sløringen |

| Valg | Virkning |
| :-- | :-- |
| `--yes` | ingen spørgsmål |
| `--no-packages` | installerer ingen pakker |
| `--no-layout` | beholder dine paneler og din baggrund |
| `--no-apply` | kopierer kun filerne |
| `--logos` | toner også logoerne på dine installerede programmer; de bliver på din computer |

</details>

<a id="tour"></a>

## En rundtur

<table>
<tr>
<td width="50%" valign="top">
<img src="docs/images/start-menu.png" alt="Startmenu" width="100%"><br>
<b>Startmenu</b><br>
Fastgjorte programmer, søgning og tænd/sluk-knapper. Skriv, og tryk Enter.
</td>
<td width="50%" valign="top">
<img src="docs/images/control-panel.png" alt="Kontrolpanel" width="100%"><br>
<b>Kontrolpanel</b><br>
Netværk, Bluetooth, lyd, lysstyrke, musik, farver og strøm samlet ét sted.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/settings.png" alt="Indstillinger" width="100%"><br>
<b>Indstillinger</b><br>
Det, man oftest ændrer, på ti enkle sider. Resten åbner i Systemindstillinger.
</td>
<td width="50%" valign="top">
<img src="docs/images/launchpad.png" alt="Launchpad" width="100%"><br>
<b>Launchpad</b><br>
Alle programmer i fuld skærm, ét klik fra docken.
</td>
</tr>
</table>

Der er også ikoner til mapper, filtyper, enheder og statusområdet, en toplinje, der kan gemme sig, til du rører skærmkanten, og stille sne eller regn bag vinduerne, hvis du vil have lidt vejr.

<a id="colours"></a>

## Én farve til det hele

<p align="center">
  <img src="docs/images/colours.gif" alt="Det samme skrivebord skifter mellem fire farver" width="100%">
</p>

Vælg en farve i kontrolpanelet, så skifter vinduer, paneler, mapper, filikoner, Konsole og btop
sammen. Tag en fra paletten, bland din egen, eller lad Avela følge din baggrund.
Standardfarven er selvfølgelig avocado 🥑

<p align="center">
  <img src="docs/palette.svg" alt="Paletten: Avocado, Eng, Smør, Kaffe, Terrakotta, Rose, Lavendel, Himmel, Hav og Sten" width="640">
</p>

<a id="commands"></a>

## Kommandoer

Det hele findes i indstillingerne. Foretrækker du terminalen:

| | |
| :-- | :-- |
| <code>avela settings</code> | åbner indstillingerne |
| <code>avela bar full&#124;hidden</code> | toplinje: altid synlig eller skjult, til du skal bruge den |
| <code>avela weather off&#124;snow&#124;rain</code> | vejr bag vinduerne: fra, sne, regn |
| <code>avela color auto</code> | tager farven fra baggrunden |
| <code>avela color custom '#8fbad6'</code> | bruger din egen farve |

Hvis terminalen ikke finder `avela`, så brug `~/.local/bin/avela`.

<a id="safety"></a>

## Hvad det ændrer, og hvordan du fortryder

- **Det spørger først.** Pakker og paneler ændres kun, når du siger ja, medmindre du bruger `--yes`.
- **Det bliver i din hjemmemappe.** Kun pakkehåndteringen beder om din adgangskode.
- **Det passer sig selv.** Ingen konto og ingen sporing. Efter installationen går Avela ikke på nettet.
- **Det kan fortrydes.** Afinstallationen giver dig dine gamle paneler, din baggrund og dit udseende tilbage. Installerede pakker bliver, til du selv fjerner dem.

Kør installationskommandoen igen for at **opdatere**. Sådan **fjerner** du Avela:

```sh
~/.local/share/avela-source/uninstall.sh     # eller ./uninstall.sh i din egen kopi
```

<a id="questions"></a>

## Spørgsmål

<details>
<summary><b>Er det en Linux-distribution?</b></summary>
<br>
Nej. Det er et lag til det KDE Plasma, du allerede har.
</details>

<details>
<summary><b>Kan jeg stadig bruge almindelige KDE-temaer og widgets?</b></summary>
<br>
Ja. Det er stadig Plasma: tilføj widgets, flyt paneler, eller skift tema, som du plejer.
</details>

<details>
<summary><b>Kan jeg bruge min egen baggrund?</b></summary>
<br>
Selvfølgelig, og en opdatering skifter den ikke ud. Med automatisk farve retter Avela sig efter den.
</details>

<details>
<summary><b>Sløringen forsvandt efter en Plasma-opdatering.</b></summary>
<br>
Better Blur DX skal bygges igen til hver ny Plasma-version. Geninstaller med <code>paru -S --rebuild kwin-effects-better-blur-dx</code>, og log ud og ind.
</details>

<details>
<summary><b>Hvilke sprog kan det?</b></summary>
<br>
Dansk, engelsk og tyrkisk. Et nyt sprog er en kolonne mere i <code>shell/I18n.js</code>.
</details>

## Vær med

Idéer, fejlmeldinger, oversættelser og kode er velkomne, og du behøver ikke være programmør. Formularerne er på engelsk, men du må gerne skrive på dansk. Projektets ejer gennemgår alle ændringer, før de bliver en del af Avela.

- [Meld et problem](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Foreslå noget](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Spørg, eller vis dit skrivebord](https://github.com/kalachbeg/avela-shell/discussions)
- [Guide til bidrag (på engelsk)](CONTRIBUTING.md)

## Tak til

Avela bygger på andres arbejde. Tak til alle bag disse projekter:

| Projekt | Bruges til |
| :-- | :-- |
| [KDE Plasma og Breeze](https://kde.org/plasma-desktop/) | selve skrivebordet og ikoner, der udfylder hullerne |
| [Darkly](https://github.com/Bali10050/Darkly) | programmernes stil og vinduesrammer |
| [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx) | sløring bag vinduer |
| [btop](https://github.com/aristocratos/btop) | systemovervågning |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | systemoplysninger i terminalen |
| [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) | skrifttype i terminalen |
| [Conflux](https://github.com/MoshiurRahmanAdib/Conflux-Icon-Theme) | ekstra ikoner, hvis du har dem installeret |

Flere detaljer og licenser står i [CREDITS.md](CREDITS.md).

## Licens

[GPL-3.0-or-later](LICENSE). Brug det, ret i det, del det, og hold det åbent.

<p align="center">
  <sub>Lavet med 🥑 til rolige skriveborde. Kan du lide det, hjælper en ⭐ andre med at finde det.</sub>
</p>
