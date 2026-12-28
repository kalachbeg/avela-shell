<p align="center">
  <img src="assets/banner.png" alt="Avela. Make yourself at home. The dock with a cat, a fox, a duck and a penguin on it." width="100%">
</p>

<div align="center">

![Avela on a desktop in daily use: widgets, the menu of the bar, the calendar, and wallpapers that give the whole desktop their colours](docs/images/tour.gif)

<sub>Taken on the desktop its maker uses every day. The pictures show <a href="#session">Avela's own desktop</a>, which is still <b>experimental</b>. Avela on your Plasma looks similar but is not the same.</sub>

</div>

<p align="center">
  <b>A finished desktop from one command, in the colour you like.</b>
</p>

<p align="center">
  <b>English</b> | <a href="README.tr.md">Türkçe</a> | <a href="README.da.md">Dansk</a>
</p>

<p align="center">
  <img alt="KDE Plasma 6.6+" src="https://img.shields.io/badge/KDE%20Plasma-6.6%2B-5a3fd8?style=flat-square&amp;labelColor=1b1a26">
  <img alt="Kubuntu, Arch and more" src="https://img.shields.io/badge/Linux-Kubuntu%20%C2%B7%20Arch-2f6be6?style=flat-square&amp;labelColor=1b1a26">
  <img alt="English | Türkçe | Dansk" src="https://img.shields.io/badge/language-English%20%7C%20Türkçe%20%7C%20Dansk-139a80?style=flat-square&amp;labelColor=1b1a26">
  <a href="LICENSE"><img alt="GPL-3.0" src="https://img.shields.io/badge/License-GPL--3.0-e8651f?style=flat-square&amp;labelColor=1b1a26"></a>
  <a href="https://buymeacoffee.com/kalach"><img alt="Buy me a coffee" src="https://img.shields.io/badge/Buy%20me%20a%20coffee-%E2%98%95-e8395f?style=flat-square&amp;labelColor=1b1a26"></a>
</p>

<p align="center">
  <a href="#look"><kbd>&nbsp;Look&nbsp;</kbd></a>&nbsp;
  <a href="#install"><kbd>&nbsp;Install&nbsp;</kbd></a>&nbsp;
  <a href="#tour"><kbd>&nbsp;Tour&nbsp;</kbd></a>&nbsp;
  <a href="#session"><kbd>&nbsp;Avela&nbsp;session&nbsp;</kbd></a>&nbsp;
  <a href="#commands"><kbd>&nbsp;Commands&nbsp;</kbd></a>&nbsp;
  <a href="#safety"><kbd>&nbsp;Safety&nbsp;</kbd></a>&nbsp;
  <a href="#questions"><kbd>&nbsp;Questions&nbsp;</kbd></a>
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
<img src="docs/images/icon-packs.png" alt="The same eleven icons in all six packs: colourful, bright, dark, glass, paper and fine line" width="100%"><br>
<b>Six icon packs</b><br>
Colourful, bright, dark, glass, paper and fine line, with nearly 300 programs and games drawn for them.
</td>
<td width="50%" valign="top">
<img src="docs/images/pointers.webp" alt="Twelve of the mouse pointers: arrow, hand and the one that waits" width="100%"><br>
<b>Fourteen mouse pointers</b><br>
From plain black and white to a bee, a ladybird and a rocket. They move while you wait, and the fun ones a little beside the arrow too.
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img src="docs/images/widgets.webp" alt="Clocks, weather, week, notes and system widgets in many designs and colours" width="100%"><br>
<b>Widgets</b><br>
Twenty-three kinds, from a poster clock to a cat that knows the time. Arrange them right on the desktop. None is there until you add it.
</td>
<td width="50%" valign="top">
<img src="docs/images/pets.webp" alt="A cat, a fox, a penguin and a duck with ducklings on the dock" width="100%"><br>
<b>Your pet</b><br>
Cats, dogs, a fox, rabbits, a duck, a penguin and a hedgehog live on the dock or in the bar, if you want them. They play, sleep and like to be stroked.
</td>
</tr>
</table>

## What Avela is

Setting up a good-looking Linux desktop usually means a week of themes, icon packs and
config files that do not match. Avela Shell does it in one go: bar, dock, start menu, control
panel, settings, icons, wallpaper, terminal and the programs you need to get going, all drawn
in one calm style.

It is not a new system. It builds on KDE Plasma, so everything you know from KDE still
works, and one command takes it off again. If you are new to Linux, this is for you.

There are two ways to use it, and you can have both:

| | On your Plasma | A desktop of its own |
| :-- | :-- | :-- |
| **What you see** | Plasma's panels, dressed as Avela | Avela's own bar, dock, launchpad, notifications and settings instead of Plasma's |
| **Who looks after the windows** | KWin, as always | KWin, as always |
| **How far it is** | for those who want to keep their panels | what the guide suggests, still young, and where the new things happen |
| | [Install](#install) | [Have a look](#session) |

<a id="install"></a>

## Install

One command, and a guide in the terminal asks you the rest: Avela as a [desktop of its own](#session) or on the Plasma you have, which programs, which login screen.

The command is the same everywhere: Kubuntu, Ubuntu, CachyOS, Manjaro, EndeavourOS, Arch. You need **KDE Plasma 6.6 or newer** on Wayland, which Kubuntu has from 26.04 on. Open Konsole, paste this and press Enter:

```sh
curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
```

The guide

1. looks at your computer and says what is missing,
2. asks a few questions; Enter takes the suggestion, every step can be left out,
3. shows the whole list of what will happen, and begins only when you say yes.

Broken off halfway, the same command goes on from there. It speaks English, Danish and Turkish.

Then log out, choose **Avela** in the list on the login screen and log in. The first start asks how you would like it, one calm step after the other: language, keyboard, wallpaper, glass or matte, icons, programs, a pet. No terminal needed any more.

<p align="center">
<img src="docs/images/first-start.webp" alt="The first start on a fresh Kubuntu 26.10: choose a picture, and the desktop takes its colours" width="80%"><br>
<sub>The first start, on a freshly installed Kubuntu 26.10</sub>
</p>

If you like to read a script before you run it:

```sh
git clone https://github.com/kalachbeg/avela-shell.git
cd avela-shell
./install.sh
```

> [!NOTE]
> Avela is young. It is tried on Arch-based systems and on Kubuntu 26.04 and 26.10. The installer knows Fedora, Debian and openSUSE too, but they are tried less. Something is not right? [Tell us](https://github.com/kalachbeg/avela-shell/issues), every report helps.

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
| `--keep=LIST` | keep your own `colours`, `icons`, `pointers`, `windows`, `panels`, `wallpaper`, `gtk` or `terminal`; also `all` or `none` |
| `--no-layout` | keep your own panels and wallpaper |
| `--no-apply` | only copy the files |

</details>

<a id="tour"></a>

## A tour

This is Avela on your Plasma:

- **Start menu:** Pinned programs, search and the power buttons. Type and press Enter.
- **Control panel:** Network, Bluetooth, sound, brightness, music, colours and power in one place.
- **Settings:** The things people change most, on ten simple pages. The rest opens in System Settings.
- **Launchpad:** Every program, full screen, one click from the dock.

**Make it yours.** Icons come in six packs: in colour, light, dark, clear glass, paper and a fine outline. Nearly 300 programs and games have a drawing of their own, and each small size is drawn for itself, so it stays sharp. The start button shows the sign of the system you run, and 26 distributions are in the box, next to Avela's own signs and any picture of yours. The mouse pointer comes in fourteen kinds: one with a leaf in your colour, black, white and clear glass, and for fun a bee, a butterfly, a ladybird, a paw, an avocado, a snowflake, a rocket and a paper plane. There are also ten wallpapers, from ridges at dawn to the sign of Avela under the stars.

Also in the box: icons for folders, file types, devices and the tray, a top bar that can hide until you reach the screen edge, and slow snow or rain behind your windows if you want some weather.

<a id="session"></a>

## A desktop of its own

Choose **Avela** on the login screen and you get a shell written for it: the bar, dock, launchpad, control panel, notifications, settings and the face of the lock screen are Avela's. The rest is the KDE you know. KWin manages the windows, KDE's services look after shortcuts, screens and sound, and all of them keep the settings you already have. Plasma stays on the login screen as it was.

> [!WARNING]
> This part is **experimental**. It has passed automatic tests on a virtual screen, and one real computer uses the shell, switched on inside a running Plasma session. It has not yet been tried as a login on a real computer, and several screens, laptops and standby are untested. Keep Plasma as your daily desktop. If Avela's shell fails three times in a row, Plasma's panels should come back by themselves.

The pictures are [at the top of this page](#look).

**Every day**

- **Dock previews:** live pictures of a program's windows above its icon. The programs you pinned in Plasma come along.
- **Your own order:** hold a program in the dock and put it where you want it.
- **Control panel:** network, Bluetooth, the volume of each program, brightness, music, a focus timer and game mode.
- **Batteries:** mouse, keyboard and headset show in the bar how full they are, if they tell your computer.
- **Mouse:** the speed of the wheel can be set, and the held middle button scrolls. Games and programs such as Blender keep the button for themselves.
- **Clipboard:** Super+V brings back what you copied before. It is forgotten when you log out.

**Looking after the computer**

- **What is wrong?** No sound, no internet, a slow computer: pick what does not work. Avela has a look and tells you in plain words what to do next.
- **Updates:** what is waiting, one button for it, and the way back if your system makes snapshots.
- **Programs:** what is installed, what goes along when you remove it, and what it leaves behind.
- **Programs for Windows:** open an .exe and Avela tells you if there is a version for Linux, or what can run it.
- **Backups:** copies of your personal folder on another disk, with older versions to bring back. This is new, so keep a second copy of important files for now.

**Your look**

- **Colours from your wallpaper:** as strong as the picture has them, or as strong as you like. Take the main colour it finds, one of three suggestions, or your own. The terminal, Firefox and Helium can wear them too.
- **Ready arrangements:** bar, dock and windows set up with one click, and one click back to your own.
- **Windows that arrange themselves:** in halves, or one large and the others beside it. Off until you want it.
- **Small things:** nine letterings for the clock, pictures for your account, and window buttons on the left or the right.
- **Surfaces:** glass, noisy glass or plain, and you decide how much shows through.
- **Moving wallpapers:** mist and light in Avela's own pictures, a video of yours, or one from Wallpaper Engine that lies on your computer. They rest behind windows that fill the screen, in games and on battery.
- **Share it:** colours, icons and wallpaper in one file. You see a look from someone else before you put it on, and you can go back.

To install only this part. It asks before it installs packages:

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

Not there yet, compared with Plasma's own panels: Plasma widgets, several panels, and activities. The calendar gets its weather from Open-Meteo.

<details>
<summary><b>What needs your password once</b></summary>
<br>

Some things only the administrator of a computer may do. Avela has a small part for each, and none of them is installed until you do it. The settings show you the command when you need one of the first two.

| Part | What it is for |
| :-- | :-- |
| `sudo /usr/share/avela/session/root/setup` | install updates from the settings |
| `sudo /usr/share/avela/session/remove/setup` | remove programs from the settings |
| `sudo /usr/share/avela/session/charge/setup` | read the battery of a few wireless receivers that Linux does not know |
| `sudo /usr/share/avela/session/scroll/setup` | let the held middle mouse button scroll on by itself, as on Windows; from the next login. Comes along when you install Avela as a session |

The first two ask for your password every time they do something. Add `--remove` to take a part away again, and do that before you remove the desktop itself.

</details>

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

<a id="commands"></a>

## Commands

You never need them, everything is in the settings window. If you prefer the terminal, or want to get to know it:

| Command | Effect |
| :-- | :-- |
| <code>avela settings</code> | open the settings |
| <code>avela wallpaper dunes</code> | one of Avela's pictures; without a name it says which one is there |
| <code>avela doctor</code> | looks for what is wrong and says what to do |
| <code>avela facts</code> | what helps others when you report a fault, without your name |
| <code>avela help</code> | all commands |
| <code>avela bar full&#124;away&#124;hidden</code> | top bar: always there, away while a window fills the screen, or hidden until needed |
| <code>avela dock always&#124;away&#124;hidden</code> | dock: always there, making way for windows, or hidden until needed |
| <code>avela weather off&#124;snow&#124;rain</code> | weather behind your windows |
| <code>avela color style normal&#124;light&#124;dark&#124;clear&#124;paper&#124;line</code> | which pack of icons |
| <code>avela color mark system&#124;avela&#124;own</code> | the sign on the start button; `system` is the one of your distribution |
| <code>avela color pointer black</code> | the mouse pointer: avela, black, white, glass, lily, swirl, bee, butterfly, ladybird, paw, avocado, rocket, snow or plane |
| <code>avela color auto</code> | take the colour from the wallpaper |
| <code>avela color custom '#8fbad6'</code> | use your own colour |

If the terminal does not find `avela`, use `~/.local/bin/avela`.

<a id="safety"></a>

## What it changes, and how to undo it

- **It asks first.** Packages and panels change only after you say yes, unless you use `--yes`.
- **It stays in your home folder.** Only the package manager asks for your password. The [desktop of its own](#session) and its login screen also copy files to the system, and only if you install them.
- **It keeps to itself.** No account, no tracking. On your Plasma it does not go online after the installation. Its own desktop does so for three things, and only when you want them: the weather once you pick a town, looking for updates, and the internet check on the page "What is wrong?".
- **It can be undone.** Everything it may change is copied first, and one command brings it back. Installed packages stay until you remove them.

### If you already have a look of your own

The installer looks at what you have: themes, colours, icons, pointers, panels and widgets, wallpaper, terminal, GTK settings, the login screen, and bars that start by themselves. It tells you what it found and lets you choose:

1. **Take Avela's look.** Yours is copied and can come back.
2. **Keep some of it.** You tick what stays, and Avela does the rest.
3. **Only at login.** Avela becomes a second desktop, and yours is left as it is.
4. **Stop.** Nothing is changed.

Nothing is uninstalled, and nothing you edited by hand is replaced without asking. With `--yes` nobody can be asked, so your own panels, wallpaper and edited files stay. `--keep=icons,terminal` names what to keep; `--keep=none` keeps nothing.

**There is always a copy.** Before every installation, update and removal your settings go to `~/Avela-backup`, in a folder with the date, with a list of your packages and services and a short note. When there is no room for it, the installer stops before it changes anything. The newest six stay, and always the first one.

**A snapshot too, if your system can.** With Snapper or Timeshift set up, the installer makes a snapshot of the system called "Before Avela" before it installs packages or changes the system. Without them it says so and goes on with the copy.

```sh
~/Avela-backup/2026-12-26_15-04-05/bring-back     # puts your settings back as they were in that copy; works without Avela
```

### Back to your old desktop

The settings have two buttons for it, on the page **System**:

- **Back to my old desktop.** Theme, colours, icons, pointers, panels, wallpaper, terminal and lock screen become as they were. Avela stays installed. "Avela" in the start menu, or `avela on` in a terminal, brings it back with your settings.
- **Back to my old desktop, without Avela.** The same, and then Avela is taken off the computer. It asks twice, and for your password once if it has parts in the system. Programs that came with Avela stay, unless you tick them.

You stay logged in and your programs stay open. What you had until then is copied first. If the power goes in the middle, it goes on at the next login.

To **update**, run the install command again. To **remove** Avela:

```sh
~/.local/share/avela-source/uninstall.sh     # shows what there is, asks, and takes all of it away; or ./uninstall.sh in your own clone
```

<a id="questions"></a>

## Questions

<details>
<summary><b>Is this a Linux distribution?</b></summary>
<br>
No. It goes on the KDE Plasma you already have, or beside it as a second desktop.
</details>

<details>
<summary><b>Does it have a window manager of its own?</b></summary>
<br>
No. KDE's KWin manages the windows, on your Plasma and in Avela's own desktop. Title bars, tiling, window rules and shortcuts stay the way you set them.
</details>

<details>
<summary><b>Can I still use normal KDE themes and widgets?</b></summary>
<br>
On your Plasma, yes: add widgets, move panels or switch themes as usual. Avela's own desktop has no place for Plasma widgets yet.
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

Today it stands on KDE Plasma. KWin, KDE's window manager, stays: it is mature, good with games and screens, and there is no reason to build it again. What people see and touch around it becomes Avela's own, piece by piece. Much of that is there already, some of it is still on its way.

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
- [Avela Pointers](https://github.com/kalachbeg/avela-pointers): fourteen sets of mouse pointers

Avela stands on the work of others. Thank you to everyone behind these projects:

| Project | Used for |
| :-- | :-- |
| [KDE Plasma and Breeze](https://kde.org/plasma-desktop/) | the desktop itself, and icons that fill the gaps |
| [Quickshell](https://quickshell.org) | what Avela's own desktop is written with |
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
