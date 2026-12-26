<p align="center">
  <a href="README.md">English</a> | <a href="README.tr.md">Türkçe</a> | <b>Dansk</b>
</p>

<p align="center">
  <img src="assets/banner.png" alt="Avela Shell. Linux, gjort enkelt og smukt." width="100%">
</p>

<p align="center">
  <b>Et færdigt skrivebord med én kommando, i den farve du kan lide.</b>
</p>

<p align="center">
  <img alt="KDE Plasma 6.8+" src="https://img.shields.io/badge/KDE%20Plasma-6.8%2B-5a3fd8?style=flat-square&amp;labelColor=1b1a26">
  <img alt="Arch-based Linux" src="https://img.shields.io/badge/Linux-Arch--based-2f6be6?style=flat-square&amp;labelColor=1b1a26">
  <img alt="English | Türkçe | Dansk" src="https://img.shields.io/badge/sprog-English%20%7C%20Türkçe%20%7C%20Dansk-139a80?style=flat-square&amp;labelColor=1b1a26">
  <a href="LICENSE"><img alt="GPL-3.0" src="https://img.shields.io/badge/Licens-GPL--3.0-e8651f?style=flat-square&amp;labelColor=1b1a26"></a>
  <a href="https://buymeacoffee.com/kalach"><img alt="Giv en kop kaffe" src="https://img.shields.io/badge/Buy%20me%20a%20coffee-%E2%98%95-e8395f?style=flat-square&amp;labelColor=1b1a26"></a>
</p>

<p align="center">
  <a href="#look"><kbd>&nbsp;Billeder&nbsp;</kbd></a>&nbsp;
  <a href="#install"><kbd>&nbsp;Installation&nbsp;</kbd></a>&nbsp;
  <a href="#tour"><kbd>&nbsp;Rundtur&nbsp;</kbd></a>&nbsp;
  <a href="#commands"><kbd>&nbsp;Kommandoer&nbsp;</kbd></a>&nbsp;
  <a href="#safety"><kbd>&nbsp;Sikkerhed&nbsp;</kbd></a>&nbsp;
  <a href="#session"><kbd>&nbsp;Avela-session&nbsp;</kbd></a>&nbsp;
  <a href="#questions"><kbd>&nbsp;Spørgsmål&nbsp;</kbd></a>
</p>

<p align="center">
  <img src="docs/images/tour.webp" alt="Først åbner menuen i bjælken, så launchpad, så indstillingerne" width="100%">
  <br><sub>Billederne viser den næste version af Avela, et selvstændigt skrivebord, som stadig er <b>eksperimentelt</b>.<br>Kommandoen nedenfor installerer Avela oven på KDE Plasma. Det ligner, men er ikke det samme. <a href="#session">Mere om den næste version</a></sub>
</p>

<a id="look"></a>

## Tag et kig

<table>
<tr>
<td width="50%" valign="top">
<img src="docs/images/session-system.png" alt="Menuen i bjælken med grafer, temperaturer og programmer" width="100%"><br>
<b>Menuen bag logoet</b><br>
Klik på logoet i bjælken, og se, hvordan computeren har det, med grafer, temperaturer og programmer.
</td>
<td width="50%" valign="top">
<img src="docs/images/session-calendar.png" alt="Kalender med vejr, noter og notifikationer" width="100%"><br>
<b>Kalender</b><br>
Klik på uret, og se vejret, dine planer, noter og notifikationer.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/session-launchpad.png" alt="Launchpad i Avela-sessionen" width="100%"><br>
<b>Launchpad</b><br>
Tryk på Super, og få alle programmer og ét søgefelt.
</td>
<td width="50%" valign="top">
<img src="docs/images/session-settings.png" alt="Indstillinger, siden med farver og ikoner" width="100%"><br>
<b>Indstillinger</b><br>
Farver, ikoner, enheder og resten af computeren i ét vindue, med et søgefelt.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/icon-packs.png" alt="De samme ti ikoner i alle seks pakker: farverig, lys, mørk, glas, papir og fin streg" width="100%"><br>
<b>Seks ikonpakker</b><br>
Farverig, lys, mørk, glas, papir og fin streg, hvor næsten 300 programmer og spil er tegnet til dem.
</td>
<td width="50%" valign="top">
<img src="docs/images/pointers.webp" alt="De tolv musemarkører: pil, hånd og den, der venter" width="100%"><br>
<b>Tolv musemarkører</b><br>
Fra enkel sort og hvid til en bi, en mariehøne og en raket. De bevæger sig, mens du venter, og de sjove også lidt ved siden af pilen.
</td>
</tr>
</table>

## Hvad Avela er

Et flot Linux-skrivebord plejer at koste en uge med temaer, ikonpakker og
konfigurationsfiler, der ikke passer sammen. Avela Shell klarer det på én gang: toplinje, dock,
startmenu, kontrolpanel, indstillinger, ikoner, baggrund, terminal og de programmer, du skal
bruge for at komme i gang, alt sammen i én rolig stil.

Det er ikke et nyt styresystem. Det ligger oven på KDE Plasma, så alt det, du kender fra KDE,
virker stadig, og én kommando fjerner det igen. Er du ny på Linux, er det lavet til dig.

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

- **Startmenu:** Fastgjorte programmer, søgning og tænd/sluk-knapper. Skriv, og tryk Enter.
- **Kontrolpanel:** Netværk, Bluetooth, lyd, lysstyrke, musik, farver og strøm samlet ét sted.
- **Indstillinger:** Det, man oftest ændrer, på ti enkle sider. Resten åbner i Systemindstillinger.
- **Launchpad:** Alle programmer i fuld skærm, ét klik fra docken.

**Gør det til dit eget.** Ikonerne findes i tre stilarter: håndtegnet, blank og mat. Startknappen har fire tegn at vælge imellem, og der er ti baggrunde, fra en stille natteskov til neonregn.

Der er også ikoner til mapper, filtyper, enheder og statusområdet, en toplinje, der kan gemme sig, til du rører skærmkanten, og stille sne eller regn bag vinduerne, hvis du vil have lidt vejr.

<a id="commands"></a>

## Kommandoer

Det hele findes i indstillingerne. Foretrækker du terminalen:

| Kommando | Virkning |
| :-- | :-- |
| <code>avela settings</code> | åbner indstillingerne |
| <code>avela bar full&#124;hidden</code> | toplinje: altid synlig eller skjult, til du skal bruge den |
| <code>avela dock always&#124;away&#124;hidden</code> | dock: altid synlig, gør plads til vinduer eller skjult, til du skal bruge den |
| <code>avela weather off&#124;snow&#124;rain</code> | vejr bag vinduerne: fra, sne, regn |
| <code>avela color style drawn&#124;gloss&#124;matte</code> | hvordan ikonerne er tegnet |
| <code>avela color mark pear&#124;fold&#124;block&#124;leaf</code> | tegnet på startknappen |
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

<a id="session"></a>

## På vej: et selvstændigt skrivebord

Avela er også ved at blive en skal, der ikke behøver Plasma, med egen toplinje, dock, launchpad, indstillinger, notifikationer og låseskærm, skrevet med Quickshell. KDE's KWin styrer vinduerne.

> [!WARNING]
> Denne del er **på forsøgsstadiet**. Installationskommandoen ovenfor sætter den ikke op, og den er kun brugt lidt på rigtige skærme. Behold Plasma som dit daglige skrivebord.

Billederne er [øverst på siden](#look).

Den bliver bygget på grenen [`standalone`](https://github.com/kalachbeg/avela-shell/tree/standalone) og kommer hertil, når den er klar til alle. I README'en dér står, hvordan du prøver den.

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

## Hvor Avela er på vej hen

Avela er på vej til at blive et selvstændigt skrivebord, som man kender på dets eget navn. To ting betyder mest:

- **Linux gjort enkelt.** Alt kan klares med en knap i indstillingerne, forklaret i almindelige ord. Findes der en kommando, der gør det samme, står den ved siden af til dem, der vil lære den.
- **Et let skift fra Windows eller et andet system.** Installationen skal være nogle få klare spørgsmål, og den første dag skal du kunne finde rundt uden at slå noget op.

I dag står det på KDE Plasma. KWin, KDE's vindueshåndtering, bliver: den er moden, god til spil og skærme, og der er ingen grund til at bygge den igen. Det, man ser og rører ved omkring den, bliver Avelas eget, stykke for stykke. Den første del kan allerede prøves, se [På vej: et selvstændigt skrivebord](#session).

**Kom og byg det sammen med os.** [Her er der mest brug for hjælp](#contributing).

<a id="contributing"></a>

## Vær med

Idéer, fejlmeldinger, oversættelser og kode er velkomne, og du behøver ikke være programmør. Formularerne er på engelsk, men du må gerne skrive på dansk. Projektets ejer gennemgår alle ændringer, før de bliver en del af Avela.

Avela er stadig ungt, så én person kan gøre en stor forskel. Det her hjælper mest:

- **Du er ny på Linux:** fortæl os, hvor du gik i stå. Det ser ingen bedre end dig.
- **Du har en bærbar, flere skærme eller et grafikkort fra AMD eller Intel:** prøv det, og fortæl, hvad der skete.
- **Du taler et andet sprog:** en oversættelse er en kolonne med ord.
- **Du tegner eller designer:** ikoner, baggrunde og idéer til at gøre noget enklere.
- **Du skriver QML, Python eller shell:** vælg en åben sag, eller kom med din egen idé.

**Her kan du begynde**

- [Meld et problem](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Foreslå noget](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Vejledninger i små trin, i wikien (på engelsk)](https://github.com/kalachbeg/avela-shell/wiki)
- [Spørg, eller vis dit skrivebord](https://github.com/kalachbeg/avela-shell/discussions)
- [Guide til bidrag (på engelsk)](CONTRIBUTING.md)

Avela er gratis og bliver ved med at være det. Gør den din dag lidt bedre, kan du [give en kop kaffe](https://buymeacoffee.com/kalach) ☕

## Tak til

Vil du kun have en del af det? Ikonerne og musemarkørerne har deres eget sted og virker uden Avela:

- [Avela Icons](https://github.com/kalachbeg/avela-icons): seks ikonpakker
- [Avela Pointers](https://github.com/kalachbeg/avela-pointers): tolv sæt musemarkører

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

## Stjernernes historie

<a href="https://github.com/kalachbeg/avela-shell/stargazers"><img src="docs/images/stars.svg" alt="Sådan er Avela Shells stjerner vokset" width="100%"></a>

<p align="center">
  <sub>Lavet med 🥑 til rolige skriveborde. Kan du lide det, hjælper en ⭐ andre med at finde det.</sub>
</p>
