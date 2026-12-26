# Contributing to Avela Shell

Thank you for helping. Small things count: a clear bug report, a better word in a translation, a screenshot from another distribution.

**What we are building**

A desktop of its own that makes Linux simple, above all for someone who came from Windows yesterday. When two solutions are possible, take the one that person understands without help. KWin stays as the window manager; the rest of what people see becomes Avela's own over time.

**How a change gets in**

1. For anything bigger than a small fix, open an issue first, so nobody works in vain.
2. Fork the repository, make a branch and keep it to one topic. Start from `standalone`, where new work happens. `main` is what people install, and it gets that work once it has been tried.
3. Open a pull request against `standalone`. Say what changes for the user, how you tested it, and add a picture if it is visible.
4. The maintainer reviews it. Nothing is merged without the maintainer's approval.

**Try your version**

Avela has two parts: a layer on top of Plasma (`shell`, `widgets`, `theme`) and a desktop of its own (`desktop`, `session`), written with Quickshell. Colours, icons and translations belong to both, and so does KWin: it manages the windows, Avela never does. What a window rule, a KWin setting or a KDE service can already do is not built again here.

The layer on Plasma:

```sh
./install.sh --no-packages
systemctl --user restart plasma-plasmashell
journalctl --user -u plasma-plasmashell -f      # messages from the widgets
```

Avela's own desktop runs from your clone, without installing Avela. You need `quickshell` 0.3 or newer, KWin and `bubblewrap`:

```sh
session/avela-session 1600x900                  # in a window; changed settings are forgotten when you close it
```

To see it on your real desktop, from a running Plasma session:

```sh
bin/avela shell on --try 60                     # goes back to Plasma's panels after 60 seconds
bin/avela shell off                             # goes back at once
journalctl --user -u avela-shell -f             # messages from the shell
```

It is young. Save your work before the second way, and say in the pull request which of them you used.

Before you send it, let the check run. It takes a few seconds, and GitHub does the same with every pull request:

```sh
python3 .github/check.py
```

**Good to know**

- Calm first: no neon, no fast movement, one clear choice per row. New things look like their neighbours.
- Think of someone who came from Windows last week. A setting has a button and plain words; where only a command helps, show it ready to copy and say what it does.
- Light: nothing measures, asks or draws while nobody looks at it. A panel that is closed costs nothing.
- Nothing goes online unless the user asked for it.
- What needs root is a small program of its own with a `setup` that also takes it away, like `session/root` and `session/remove`. It checks what it is given, does one thing and asks through polkit.
- User-facing text goes through `T.tr("English text")`, with translations in `shell/I18n.js`. A new language is a new column.
- Icons are drawn in code in `icons/`. No logos of other projects in this repository.
- Removing files in scripts: write `"${name:?}/…"`, so an empty variable can never hit the wrong folder.
- Your contribution is published under GPL-3.0-or-later.

| Folder | Contents |
| --- | --- |
| `bin` | the `avela` command |
| `shell` | control panel, settings and weather for Plasma; translations for both parts |
| `widgets` | Plasma widgets |
| `color` | the colour engine and its templates |
| `icons` | icon drawings and the theme builder |
| `theme` | Plasma panel and popup backgrounds |
| `desktop` | Avela's own desktop, in Quickshell: bar, dock, panels, settings |
| `session` | starts that desktop; small helpers behind its pages, the parts that need root, login screen |
| `lockscreen` | Avela's face for KDE's lock screen |
| `lib` | panel layout, shared script functions, installer parts for the desktop of its own, login screen and updates |
| `systemd` | user services |
| `assets`, `docs` | logo and wallpapers; pictures for the README |

Please be kind and patient, above all with beginners. [How we treat each other](CODE_OF_CONDUCT.md) says the rest.
