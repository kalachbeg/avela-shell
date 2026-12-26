<p align="center">
  <b>English</b> | <a href="README.tr.md">Türkçe</a> | <a href="README.da.md">Dansk</a>
</p>

<p align="center">
  <img src="assets/banner.png" alt="Avela Shell. Linux, made simple and beautiful." width="100%">
</p>

<p align="center">
  <b>A finished desktop from one command, in the colour you like.</b>
</p>

<p align="center">
  <img alt="KDE Plasma 6.8+" src="https://img.shields.io/badge/KDE%20Plasma-6.8%2B-5a3fd8?style=flat-square&amp;labelColor=1b1a26">
  <img alt="Arch-based Linux" src="https://img.shields.io/badge/Linux-Arch--based-2f6be6?style=flat-square&amp;labelColor=1b1a26">
  <img alt="English | Türkçe | Dansk" src="https://img.shields.io/badge/language-English%20%7C%20Türkçe%20%7C%20Dansk-139a80?style=flat-square&amp;labelColor=1b1a26">
  <a href="LICENSE"><img alt="GPL-3.0" src="https://img.shields.io/badge/License-GPL--3.0-e8651f?style=flat-square&amp;labelColor=1b1a26"></a>
  <a href="https://buymeacoffee.com/kalach"><img alt="Buy me a coffee" src="https://img.shields.io/badge/Buy%20me%20a%20coffee-%E2%98%95-e8395f?style=flat-square&amp;labelColor=1b1a26"></a>
</p>

<p align="center">
  <a href="#look"><kbd>&nbsp;Look&nbsp;</kbd></a>&nbsp;
  <a href="#install"><kbd>&nbsp;Install&nbsp;</kbd></a>&nbsp;
  <a href="#tour"><kbd>&nbsp;Tour&nbsp;</kbd></a>&nbsp;
  <a href="#commands"><kbd>&nbsp;Commands&nbsp;</kbd></a>&nbsp;
  <a href="#safety"><kbd>&nbsp;Safety&nbsp;</kbd></a>&nbsp;
  <a href="#session"><kbd>&nbsp;Avela&nbsp;session&nbsp;</kbd></a>&nbsp;
  <a href="#questions"><kbd>&nbsp;Questions&nbsp;</kbd></a>
</p>

<p align="center">
  <img src="docs/images/tour.webp" alt="The panel of the bar opens, then the launchpad, then the settings" width="100%">
  <br><sub>The pictures show the next version of Avela, a desktop of its own that is still <b>experimental</b>.<br>The install command below gives you Avela on KDE Plasma, which looks similar but is not the same. <a href="#session">More about the next version</a></sub>
</p>

<a id="look"></a>

## Have a look

<table>
<tr>
<td width="50%" valign="top">
<img src="docs/images/session-system.png" alt="The menu of the bar with graphs, temperatures and programs" width="100%"><br>
<b>The menu behind the logo</b><br>
Click the logo in the bar to see how the computer is doing, with graphs, temperatures and programs.
</td>
<td width="50%" valign="top">
<img src="docs/images/session-calendar.png" alt="Calendar with weather, notes and notifications" width="100%"><br>
<b>Calendar</b><br>
Click the clock for the weather, your plans, notes and notifications.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/session-launchpad.png" alt="Launchpad of the Avela session" width="100%"><br>
<b>Launchpad</b><br>
Press Super for every program and one search field.
</td>
<td width="50%" valign="top">
<img src="docs/images/session-settings.png" alt="Settings, the page for colours and icons" width="100%"><br>
<b>Settings</b><br>
Colours, icons, devices and the rest of the computer in one window, with a search field.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/icon-packs.png" alt="The same ten icons in all six packs: colourful, bright, dark, glass, paper and fine line" width="100%"><br>
<b>Six icon packs</b><br>
Colourful, bright, dark, glass, paper and fine line, with nearly 300 programs and games drawn for them.
</td>
<td width="50%" valign="top">
<img src="docs/images/pointers.webp" alt="The twelve mouse pointers: arrow, hand and the one that waits" width="100%"><br>
<b>Twelve mouse pointers</b><br>
From plain black and white to a bee, a ladybird and a rocket. They move while you wait, and the fun ones a little beside the arrow too.
</td>
</tr>
</table>

## What Avela is

Setting up a good-looking Linux desktop usually means a week of themes, icon packs and
config files that do not match. Avela Shell does it in one go: bar, dock, start menu, control
panel, settings, icons, wallpaper, terminal and the programs you need to get going, all drawn
in one calm style.

It is not a new system. It sits on top of KDE Plasma, so everything you know from KDE
still works, and one command takes it off again. If you are new to Linux, this is for you.

<a id="install"></a>

## Install

You need **KDE Plasma 6.8 or newer** on Wayland. On Arch-based systems such as CachyOS, EndeavourOS, Manjaro and Arch itself, open Konsole and paste:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

The installer then

1. lists the packages you are missing and asks before it installs them,
2. saves your current panels, wallpaper and look,
3. asks before it puts the Avela bar, dock and wallpaper in their place.

If you like to read a script before you run it:

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

> [!NOTE]
> Avela is young and has so far been used on Arch-based systems only. Elsewhere it cannot fetch packages, but it tells you what is missing. If you try it on Fedora, openSUSE or Debian, please write how it went.

<details>
<summary><b>What gets installed</b></summary>
<br>

| | |
| :-- | :-- |
| **Needed** | Plasma parts, Python, ImageMagick, librsvg, layer-shell-qt |
| **Programs** | Dolphin, Konsole, Kate, Ark, Gwenview, Okular, Spectacle, Discover, btop, fastfetch, JetBrains Mono |
| **From the AUR, with paru or yay** | Darkly for the application style, Better Blur DX for the blur |

| Option | Effect |
| :-- | :-- |
| `--yes` | no questions |
| `--no-packages` | install no packages |
| `--no-layout` | keep your own panels and wallpaper |
| `--no-apply` | only copy the files |
| `--logos` | also tone the logos of your installed programs; they stay on your computer |

</details>

<a id="tour"></a>

## A tour

- **Start menu:** Pinned programs, search and the power buttons. Type and press Enter.
- **Control panel:** Network, Bluetooth, sound, brightness, music, colours and power in one place.
- **Settings:** The things people change most, on ten simple pages. The rest opens in System Settings.
- **Launchpad:** Every program, full screen, one click from the dock.

**Make it yours.** Icons come in three styles: hand-drawn, glossy and matte. The start button has four signs to pick from, and there are ten wallpapers, from a quiet night forest to neon rain.

Also in the box: icons for folders, file types, devices and the tray, a top bar that can hide until you reach the screen edge, and slow snow or rain behind your windows if you want some weather.

<a id="commands"></a>

## Commands

Everything is in the settings window. If you prefer the terminal:

| Command | Effect |
| :-- | :-- |
| <code>avela settings</code> | open the settings |
| <code>avela bar full&#124;hidden</code> | top bar: always there, or hidden until needed |
| <code>avela dock always&#124;away&#124;hidden</code> | dock: always there, making way for windows, or hidden until needed |
| <code>avela weather off&#124;snow&#124;rain</code> | weather behind your windows |
| <code>avela color style drawn&#124;gloss&#124;matte</code> | how the icons are drawn |
| <code>avela color mark pear&#124;fold&#124;block&#124;leaf</code> | the sign on the start button |
| <code>avela color auto</code> | take the colour from the wallpaper |
| <code>avela color custom '#8fbad6'</code> | use your own colour |

If the shell does not find `avela`, use `~/.local/bin/avela`.

<a id="safety"></a>

## What it changes, and how to undo it

- **It asks first.** Packages and panels change only after you say yes, unless you use `--yes`.
- **It stays in your home folder.** Only the package manager asks for your password.
- **It keeps to itself.** No account, no tracking. After the installation, Avela does not go online.
- **It can be undone.** The uninstaller brings back your old panels, wallpaper and look. Installed packages stay until you remove them.

To **update**, run the install command again. To **remove** Avela:

```sh
~/.local/share/avela-source/uninstall.sh     # or ./uninstall.sh in your own clone
```

<a id="session"></a>

## Next: a desktop of its own

Avela is also growing into a shell that does not need Plasma, with its own bar, dock, launchpad, settings, notifications and lock screen, written with Quickshell. KDE's KWin manages the windows.

> [!WARNING]
> This part is **experimental**. The install command above does not set it up, and it has had little use on real screens so far. Keep Plasma as your daily desktop.

The pictures are [at the top of this page](#look).

It is being built on the branch [`standalone`](https://github.com/kalachbeg/avela-shell/tree/standalone) and comes here once it is ready for everyone. How to try it stands in the README there.

<a id="questions"></a>

## Questions

<details>
<summary><b>Is this a Linux distribution?</b></summary>
<br>
No. It is a layer for the KDE Plasma you already have.
</details>

<details>
<summary><b>Can I still use normal KDE themes and widgets?</b></summary>
<br>
Yes. It is still Plasma: add widgets, move panels or switch themes as usual.
</details>

<details>
<summary><b>Can I use my own wallpaper?</b></summary>
<br>
Of course, and an update will not replace it. With automatic colour, Avela adapts to it.
</details>

<details>
<summary><b>The blur disappeared after a Plasma update.</b></summary>
<br>
Better Blur DX has to be rebuilt for each new Plasma version. Reinstall it with <code>paru -S --rebuild kwin-effects-better-blur-dx</code>, then log out and in.
</details>

<details>
<summary><b>Which languages does it speak?</b></summary>
<br>
English, Danish and Turkish. A new language is one more column in <code>shell/I18n.js</code>.
</details>

## Where Avela is going

Avela is on its way to being a desktop of its own, one you know by its own name. Two things matter most:

- **Linux made simple.** Everything can be done with a button in the settings, in plain words. Where a command does the same, it stands beside it, for those who want to learn.
- **An easy move from Windows or another system.** Installing should be a few clear questions, and on the first day you should find your way without looking anything up.

Today it stands on KDE Plasma. KWin, KDE's window manager, stays: it is mature, good with games and screens, and there is no reason to build it again. What people see and touch around it becomes Avela's own, piece by piece. The first part of it can already be tried, see [Next: a desktop of its own](#session).

**Come and build it with us.** [This is where help is needed most](#contributing).

<a id="contributing"></a>

## Contributing

Ideas, bug reports, translations and code are welcome, and you do not have to be a programmer. The maintainer reviews every change before it becomes part of Avela.

Avela is still young, so one person can make a real difference. This helps most:

- **You are new to Linux:** tell us where you got stuck. Nobody sees that better than you.
- **You have a laptop, several screens or an AMD or Intel graphics card:** try it and tell us what happened.
- **You speak another language:** a translation is one column of words.
- **You draw or design:** icons, wallpapers and ideas for making something simpler.
- **You write QML, Python or shell:** pick an open issue, or bring your own idea.

**Where to go**

- [Report a problem](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Suggest something](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Guides in small steps, in the wiki](https://github.com/kalachbeg/avela-shell/wiki)
- [Ask, or show your desktop](https://github.com/kalachbeg/avela-shell/discussions)
- [Contribution guide](CONTRIBUTING.md)

Avela is free and stays free. If it makes your day a little nicer, you can [buy me a coffee](https://buymeacoffee.com/kalach) ☕

## Credits

Want only a part of it? The icons and the mouse pointers have a home of their own, and work without Avela:

- [Avela Icons](https://github.com/kalachbeg/avela-icons): six packs of icons
- [Avela Pointers](https://github.com/kalachbeg/avela-pointers): twelve sets of mouse pointers

Avela stands on the work of others. Thank you to everyone behind these projects:

| Project | Used for |
| :-- | :-- |
| [KDE Plasma and Breeze](https://kde.org/plasma-desktop/) | the desktop itself, and icons that fill the gaps |
| [Darkly](https://github.com/Bali10050/Darkly) | application style and window frames |
| [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx) | blur behind windows |
| [btop](https://github.com/aristocratos/btop) | system monitor |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | system information in the terminal |
| [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) | terminal font |
| [Conflux](https://github.com/MoshiurRahmanAdib/Conflux-Icon-Theme) | extra icons, if you have them installed |

More detail and licences are in [CREDITS.md](CREDITS.md).

## License

[GPL-3.0-or-later](LICENSE). Use it, change it, share it, and keep it open.

## Star history

<a href="https://github.com/kalachbeg/avela-shell/stargazers"><img src="docs/images/stars.svg" alt="How the stars of Avela Shell grew" width="100%"></a>

<p align="center">
  <sub>Made with 🥑 for calm desktops. If you like it, a ⭐ helps others find it.</sub>
</p>
