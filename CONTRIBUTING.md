# Contributing to Avela Shell

Thank you for helping. Small things count: a clear bug report, a better word in a translation, a screenshot from another distribution.

**How a change gets in**

1. For anything bigger than a small fix, open an issue first, so nobody works in vain.
2. Fork the repository, make a branch and keep it to one topic. Start from `standalone`, where new work happens. `main` is what people install, and it gets that work once it has been tried.
3. Open a pull request against `standalone`. Say what changes for the user, how you tested it, and add a picture if it is visible.
4. The maintainer reviews it. Nothing is merged without the maintainer's approval.

**Try your version**

Avela has two parts: a layer on top of Plasma (`shell`, `widgets`, `theme`) and a session with a shell of its own (`desktop`, `session`). Colours, icons and translations belong to both.

The layer on Plasma:

```sh
./install.sh --no-packages
systemctl --user restart plasma-plasmashell
journalctl --user -u plasma-plasmashell -f      # messages from the widgets
```

The shell of the session runs from your clone, without installing Avela. You need `quickshell` 0.3 or newer, KWin and `bubblewrap`:

```sh
session/avela-session 1600x900                  # in a window; changed settings are forgotten when you close it
```

To see it on your real desktop, from a running Plasma session:

```sh
bin/avela shell on --try 60                     # goes back to Plasma's panels after 60 seconds
bin/avela shell off                             # goes back at once
journalctl --user -u avela-shell -f             # messages from the shell
```

The session is young. Save your work before the second way, and say in the pull request which of them you used.

**Good to know**

- Calm first: no neon, no fast movement, one clear choice per row.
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
| `desktop` | the shell of the Avela session, in Quickshell |
| `session` | starts the session; small helpers behind its pages, login screen |
| `lockscreen` | Avela's face for KDE's lock screen |
| `lib` | panel layout, shared script functions, installer parts for session and login screen |
| `systemd` | user services |
| `assets`, `docs` | logo, wallpapers and mascot; pictures for the README |

Please be kind and patient, above all with beginners. Insults and harassment are removed.
