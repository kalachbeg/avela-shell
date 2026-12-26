# Contributing to Avela Shell

Thank you for helping. Small things count: a clear bug report, a better word in a translation, a screenshot from another distribution.

**What we are building**

A desktop of its own that makes Linux simple, above all for someone who came from Windows yesterday. When two solutions are possible, take the one that person understands without help. KWin stays as the window manager; the rest of what people see becomes Avela's own over time.

**How a change gets in**

1. For anything bigger than a small fix, open an issue first, so nobody works in vain.
2. Fork the repository, make a branch and keep it to one topic.
3. Open a pull request. Say what changes for the user, how you tested it, and add a picture if it is visible.
4. The maintainer reviews it. Nothing is merged without the maintainer's approval.

**Try your version**

```sh
./install.sh --no-packages
systemctl --user restart plasma-plasmashell
journalctl --user -u plasma-plasmashell -f      # messages from the widgets
```

**Good to know**

- Calm first: no neon, no fast movement, one clear choice per row.
- User-facing text goes through `T.tr("English text")`, with translations in `shell/I18n.js`. A new language is a new column.
- Icons are drawn in code in `icons/`. No logos of other projects in this repository.
- Removing files in scripts: write `"${name:?}/…"`, so an empty variable can never hit the wrong folder.
- Your contribution is published under GPL-3.0-or-later.

| Folder | Contents |
| --- | --- |
| `bin` | the `avela` command |
| `shell` | control panel, settings, weather, translations |
| `widgets` | Plasma widgets |
| `color` | the colour engine and its templates |
| `icons` | icon drawings and the theme builder |
| `theme` | Plasma panel and popup backgrounds |
| `lib` | panel layout and shared script functions |
| `systemd` | user services |

Please be kind and patient, above all with beginners. Insults and harassment are removed.
