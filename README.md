<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="assets/banner-light.png">
    <img src="assets/banner-dark.png" alt="Avela Shell, a calm desktop layer for KDE Plasma" width="860">
  </picture>
</p>

<p align="center"><b>English</b> · <a href="README.tr.md">Türkçe</a> · <a href="README.da.md">Dansk</a></p>

One command turns a plain KDE Plasma 6 into a finished desktop: bar, dock, start menu, control panel, settings, icons, wallpaper, terminal and the programs you need to get going. One click then changes the colour of all of it.

Avela Shell is made for people who are new to Linux and want a calm, good-looking system without collecting themes and editing files for a week. You stay on KDE, and one command removes it again.

![The same desktop in four colours](docs/images/colours.gif)

## Install

You need a running **KDE Plasma 6.8 or newer** session on Wayland. On Arch-based systems (Arch, CachyOS, EndeavourOS, Manjaro and others) paste this into Konsole:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

Prefer to read first? That is a good habit:

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

It shows what is missing and asks before it installs packages or replaces your panels and wallpaper. The old ones are saved.

> [!NOTE]
> Avela is young and has so far been used on Arch-based systems only. On other distributions the installer cannot fetch packages; it checks what you have and tells you what is missing. Reports are welcome.

<details>
<summary><b>What gets installed</b></summary>

| | |
| --- | --- |
| Needed | Plasma parts, Python, ImageMagick, librsvg, layer-shell-qt |
| Programs | Dolphin, Konsole, Kate, Ark, Gwenview, Okular, Spectacle, Discover, btop, fastfetch, JetBrains Mono |
| From the AUR, if you have paru or yay | Darkly (application style), Better Blur DX (window blur) |

`./install.sh --no-packages` installs none of these, `--no-layout` keeps your panels and wallpaper, and `--help` lists the rest.

</details>

## What you get

| | |
| --- | --- |
| ![Start menu](docs/images/start-menu.png) | ![Control panel](docs/images/control-panel.png) |
| **Start menu** with pinned programs, search and power buttons | **Control panel** for network, sound, brightness, media, colours and power |
| ![Settings](docs/images/settings.png) | ![Launchpad](docs/images/launchpad.png) |
| **Settings** on ten simple pages; the rest opens in System Settings | **Launchpad** with every program, full screen |

- **One colour for everything.** Follow the wallpaper, pick from the palette or mix your own. Windows, panels, folders, file icons, Konsole and btop change together. The default is avocado.
- **Icons** for folders, file types, devices and the tray in one matte style.
- **Top bar** that is always visible, or hidden until you reach the screen edge.
- **Weather**, if you like: slow snow or rain behind your windows.
- **Languages:** English, Danish and Turkish.

## Commands

```sh
avela settings
avela bar full|hidden
avela weather off|snow|rain
avela color auto                # follow the wallpaper
avela color custom '#8fbad6'
```

If the shell does not find `avela`, use `~/.local/bin/avela`.

## Update and remove

Run the install command again to update. To remove Avela and get your old panels, wallpaper and look back:

```sh
~/.local/share/avela-source/uninstall.sh     # or ./uninstall.sh in your clone
```

Installed packages stay; remove those with your package manager.

## Take part

Ideas, bug reports, translations and code are welcome. You do not need to be a programmer.

- [Report a problem](https://github.com/kalachbeg/avela-shell/issues/new?template=bug.yml)
- [Suggest something](https://github.com/kalachbeg/avela-shell/issues/new?template=idea.yml)
- [Ask or show your desktop](https://github.com/kalachbeg/avela-shell/discussions)
- [How to contribute](CONTRIBUTING.md)

Every change is reviewed and approved by the maintainer before it becomes part of Avela.

## Built on

Avela stands on the work of others. Thank you to [KDE Plasma](https://kde.org/plasma-desktop/), [Darkly](https://github.com/Bali10050/Darkly), [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx), [btop](https://github.com/aristocratos/btop), [fastfetch](https://github.com/fastfetch-cli/fastfetch), [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) and the [Conflux](https://github.com/MoshiurRahmanAdib/Conflux-Icon-Theme) icons. Details and licences are in [CREDITS.md](CREDITS.md).

## Licence

[GPL-3.0-or-later](LICENSE)
