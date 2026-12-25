<p align="center">
  <b>English</b> | <a href="README.tr.md">Türkçe</a> | <a href="README.da.md">Dansk</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.png">
    <img src="assets/banner-dark.png" alt="Avela Shell, a calm desktop layer for KDE Plasma" width="100%">
  </picture>
</p>

<p align="center">
  <b>🥑 A finished KDE Plasma desktop from one command, in the colour you like.</b>
</p>

<p align="center">
  <img alt="KDE Plasma 6.8+" src="https://img.shields.io/badge/KDE%20Plasma-6.8%2B-777b22?style=for-the-badge&amp;labelColor=1c1b15">
  <img alt="Arch-based Linux" src="https://img.shields.io/badge/Linux-Arch--based-777b22?style=for-the-badge&amp;labelColor=1c1b15">
  <img alt="English | Türkçe | Dansk" src="https://img.shields.io/badge/language-English%20%7C%20Türkçe%20%7C%20Dansk-777b22?style=for-the-badge&amp;labelColor=1c1b15">
  <a href="LICENSE"><img alt="GPL-3.0" src="https://img.shields.io/badge/License-GPL--3.0-777b22?style=for-the-badge&amp;labelColor=1c1b15"></a>
</p>

<p align="center">
  <img src="docs/images/desktop.png" alt="The Avela desktop: a slim bar at the top, a dock at the bottom and a file window in between" width="100%">
  <br><sub>The name, files and devices in these pictures are made up.</sub>
</p>

<p align="center">
  <a href="#install"><kbd>&nbsp;Install&nbsp;</kbd></a>&nbsp;
  <a href="#tour"><kbd>&nbsp;Tour&nbsp;</kbd></a>&nbsp;
  <a href="#colours"><kbd>&nbsp;Colours&nbsp;</kbd></a>&nbsp;
  <a href="#commands"><kbd>&nbsp;Commands&nbsp;</kbd></a>&nbsp;
  <a href="#safety"><kbd>&nbsp;Safety&nbsp;</kbd></a>&nbsp;
  <a href="#session"><kbd>&nbsp;Avela&nbsp;session&nbsp;</kbd></a>&nbsp;
  <a href="#questions"><kbd>&nbsp;Questions&nbsp;</kbd></a>
</p>

<br>

Setting up a good-looking Linux desktop usually means a week of themes, icon packs and
config files that do not match. Avela Shell does it in one go: bar, dock, start menu, control
panel, settings, icons, wallpaper, terminal and the programs you need to get going, all drawn
in one calm style.

It is not a new system. It sits on top of KDE Plasma, so everything you know from KDE
still works, and one command takes it off again. If you are new to Linux, this is for you.

---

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

<a id="colours"></a>

## One colour for everything

<p align="center">
  <img src="docs/images/colours.gif" alt="The same desktop changing between four colours" width="100%">
</p>

Pick a colour in the control panel and windows, panels, folders, file icons, Konsole and btop
change together. Take one from the palette, mix your own, or let Avela follow your wallpaper.
The default is, of course, avocado 🥑

<p align="center">
  <img src="docs/palette.svg" alt="The palette: Avocado, Meadow, Butter, Coffee, Terracotta, Rose, Lavender, Sky, Sea and Stone" width="640">
</p>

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
- **It stays in your home folder.** Only the package manager asks for your password. The optional [session and login screen](#session) also copy files to the system.
- **It keeps to itself.** No account, no tracking. After the installation, Avela does not go online, except for the weather in the session's calendar once you pick a town.
- **It can be undone.** The uninstaller brings back your old panels, wallpaper and look. Installed packages stay until you remove them.

To **update**, run the install command again. To **remove** Avela:

```sh
~/.local/share/avela-source/uninstall.sh     # or ./uninstall.sh in your own clone
```

<a id="session"></a>

## A desktop of its own

Avela can also be a desktop that you choose on the login screen. KDE's own parts still handle windows, shortcuts, screens and sound, with the settings you already have. The bar, dock, launchpad, settings, notifications and the face of the lock screen are Avela's instead of Plasma's. Plasma stays on the login screen as it was.

> [!WARNING]
> This part is **experimental**. It has passed automatic tests on a virtual screen, and the shell has been switched on inside a running Plasma session on one real computer. It has not yet been tried as a login on a real computer, and several screens, laptops and standby are untested. Keep Plasma as your daily desktop. If Avela's shell fails three times in a row, Plasma's panels should come back by themselves.

<table>
<tr>
<td width="33%" valign="top">
<img src="docs/images/session-calendar.png" alt="Calendar with weather, notes and notifications" width="100%"><br>
<b>Calendar</b><br>
Click the clock for the weather, your plans, notes and notifications.
</td>
<td width="33%" valign="top">
<img src="docs/images/session-launchpad.png" alt="Launchpad of the Avela session" width="100%"><br>
<b>Launchpad</b><br>
Press Super for every program and one search field.
</td>
<td width="33%" valign="top">
<img src="docs/images/session-welcome.png" alt="Welcome window" width="100%"><br>
<b>Welcome</b><br>
The first start asks for your colour, icons and wallpaper.
</td>
</tr>
</table>

Also in the session:

- **Dock previews:** live pictures of a program's windows above its icon. The programs you pinned in Plasma come along.
- **Your phone:** battery, notifications and files through KDE Connect, in the control panel.
- **Backups:** copies of your personal folder on another disk, with older versions to bring back. This is new, so keep a second copy of important files for now.
- **Moving wallpapers:** water, mist, rain and light in Avela's own pictures, or a video of yours. They rest behind windows that fill the screen, in games and on battery.
- **Share your look:** colours, icons and wallpaper in one file. You see a look from someone else before you put it on, and you can go back.

> [!NOTE]
> The commands with `--session` and `--login` download Avela from the `main` branch. They work once this part has arrived there.

Install it on an Arch-based system. It asks before it installs packages:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash -s -- --session
```

Then log out and choose **Avela**. Or look at it first:

```sh
/usr/share/avela/session/avela-session    # in a window; changed settings are forgotten when you close it
/usr/share/avela/bin/avela shell on       # in the Plasma session you are in; your windows stay open
/usr/share/avela/bin/avela shell off      # Plasma's panels again
```

Run the install command again to update. A running session keeps its version until you log in again. To remove only this part, run `~/.local/share/avela-source/uninstall.sh --session`.

Not there yet, compared with Plasma's own panels: Plasma widgets, several panels, and activities. The calendar fetches weather from Open-Meteo, but only after you pick a town.

<details>
<summary><b>Login screen and lock screen</b></summary>
<br>

**Login screen.** This replaces the login screen of the whole computer, and only if you ask for it:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash -s -- --login
```

This command, too, works once the login screen is on `main`. It asks first and shows the new screen for a moment before it switches anything. You can still choose Plasma and other desktops there. The old login screen stays installed. It should come back by itself when Avela's fails three times within five minutes, and you can bring it back with `~/.local/share/avela-source/uninstall.sh --login`.

If you cannot log in at all: press Ctrl+Alt+F3, log in there, run `sudo /var/lib/avela-login/back.sh off` and restart.

> [!WARNING]
> The login screen has only run in a test environment: never at the real start of a computer, and not with several monitors, a fingerprint reader or a smart card.

**Lock screen.** The Avela session uses KDE's own lock with Avela's face on it. In Plasma it is off. `/usr/share/avela/session/lock-screen on` turns it on from the next login, `off` turns it off again.

</details>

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

## Contributing

Ideas, bug reports, translations and code are welcome, and you do not have to be a programmer. The maintainer reviews every change before it becomes part of Avela.

- [Report a problem](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Suggest something](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Ask, or show your desktop](https://github.com/kalachbeg/avela-shell/discussions)
- [Contribution guide](CONTRIBUTING.md)

## Credits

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

<p align="center">
  <sub>Made with 🥑 for calm desktops. If you like it, a ⭐ helps others find it.</sub>
</p>
