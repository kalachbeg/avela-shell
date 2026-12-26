#!/bin/bash
# Avela Shell: sets up the whole desktop with one command. Run it again to update.
#   ./install.sh                everything: packages, theme, icons, panels, wallpaper
#   ./install.sh --yes          the same without questions
#   ./install.sh --no-packages  do not install packages
#   ./install.sh --no-layout    keep your own panels and wallpaper
#   ./install.sh --no-apply     only copy the files
#   ./install.sh --login        only Avela's login screen for the whole computer; asks first, and can be undone
#   ./install.sh --login-picture   KDE's login screen stays and gets your wallpaper, blurred; can be undone
#   ./install.sh --session      Avela as a desktop of its own on the login screen, next to Plasma; asks first, and can be undone
#   ./install.sh --updates      only the part that installs updates from Avela's settings; can be undone
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
. lib/common.sh

case " $* " in *" --login "*|*" --login-picture "*) exec lib/login.sh on "$@" ;; esac
case " $* " in *" --session "*) exec lib/session.sh on "$@" ;; esac
case " $* " in *" --updates "*) exec lib/updates.sh on "$@" ;; esac
yes=0 packages=1 layout=1 apply=1
for a in "$@"; do case $a in
  --yes) yes=1 ;; --no-packages) packages=0 ;; --no-layout) layout=0 ;; --no-apply) apply=0; layout=0; packages=0 ;; --logos) ;;      # the icons of installed programs get their plates anyway now
  *) sed -n '2,11p' "$0" | cut -c3-; [ "$a" = --help ]; exit ;;
esac; done
[ "$(id -u)" != 0 ] || { echo "Run this as your normal user, not as root." >&2; exit 1; }
ask() { [ $yes = 1 ] && return 0; local r; read -r -p "$1 [Y/n] " r < /dev/tty || return 1; [[ -z $r || $r = [YyEeJj]* ]]; }

new_enough || exit 1

# ---- packages
# what Avela needs, then the programs that make a new system ready to use
need=(python python-gobject imagemagick libwebp librsvg qt6-declarative qt6-tools kconfig kpackage layer-shell-qt plasma-workspace plasma-pa plasma-nm bluedevil powerdevil libksysguard libkscreen systemsettings plasma-desktop plasma5support kscreen qt6-multimedia qt6-imageformats ffmpeg)
apps=(dolphin konsole kate ark gwenview okular spectacle discover btop fastfetch ttf-jetbrains-mono)
aur=(darkly-bin kwin-effects-better-blur-dx)       # application style and window blur
. lib/distro.sh      # outside Arch these packages have other names
has_aur() { case $1 in darkly-bin) pacman -Qq darkly >/dev/null 2>&1 || pacman -Qq darkly-bin >/dev/null 2>&1 ;; *) pacman -Qq "$1" >/dev/null 2>&1 ;; esac; }
if [ $packages = 1 ] && command -v pacman >/dev/null; then
  mapfile -t missing < <(pacman -T "${need[@]}" "${apps[@]}" || true)
  extra=(); for p in "${aur[@]}"; do has_aur "$p" || extra+=("$p"); done
  helper=$(command -v paru || command -v yay || true)
  quiet=(); [ $yes = 0 ] || quiet=(--noconfirm)
  if [ ${#missing[@]} -gt 0 ]; then
    say "These packages are missing:"; note "${missing[*]}"; note "Installing them also updates your system, as Arch requires."
    if ask "Install them?"; then sudo pacman -Syu --needed "${quiet[@]}" "${missing[@]}" < /dev/tty || note "Packages were not installed. Continuing with what is there."; fi
  fi
  if [ ${#extra[@]} -gt 0 ] && [ -n "$helper" ]; then
    say "Style and blur come from the AUR, which is maintained by users:"; note "${extra[*]}"
    if ask "Install them with ${helper##*/}?"; then "$helper" -S --needed "${quiet[@]}" "${extra[@]}" < /dev/tty || note "Skipped. Avela also works without them."; fi
  elif [ ${#extra[@]} -gt 0 ]; then note "No AUR helper (paru or yay) found: using the blur and style that come with Plasma."; fi
elif [ $packages = 1 ] && [ -n "$tool" ]; then
  mapfile -t missing < <(lacking "${on_plasma[@]}" "${apps[@]}")
  if [ ${#missing[@]} -gt 0 ]; then
    say "These packages are missing:"; note "${missing[*]}"
    if ask "Install them?"; then fetch "${missing[@]}" || note "Packages were not installed. Continuing with what is there."; fi
  fi
  . lib/build.sh; extras darkly better-blur
elif [ $packages = 1 ]; then
  note "Avela does not know the package manager of this system. Checking what you have instead."
fi

lack=(); command -v qml6 qml-qt6 >/dev/null || lack+=(qml6)
for c in python3 magick qdbus6 kreadconfig6 kwriteconfig6 plasma-apply-colorscheme; do command -v "$c" >/dev/null || lack+=("$c"); done
[ ${#lack[@]} = 0 ] || { echo "Missing programs: ${lack[*]}" >&2; exit 1; }
case $HOME in *[[:space:]]*) echo "Avela does not support a home folder with spaces in its path." >&2; exit 1 ;; esac
[ "${XDG_DATA_HOME:-$data}" = "$data" ] && [ "${XDG_CONFIG_HOME:-$HOME/.config}" = "$HOME/.config" ] || { echo "Avela needs the default folders ~/.local/share and ~/.config" >&2; exit 1; }
plasma=1      # Plasma's shell is there; only the panels need it
if [ $apply = 1 ] && ! script 'print(1)' >/dev/null 2>&1; then
  systemctl --user is-active -q avela-shell.service || { echo "Plasma is not running. Log in to a Plasma session, or use --no-apply." >&2; exit 1; }
  plasma=0 layout=0
fi

# ---- files
say "Copying Avela"
mkdir -p "$app" "$state" "$HOME/.local/bin" "$HOME/.config/systemd/user" "$data"/{applications,konsole,color-schemes,wallpapers} "$data/icons/hicolor/scalable/apps"
rm -rf "${app:?}/bin" "${app:?}/shell" "${app:?}/color" "${app:?}/terminal"      # no leftovers from older versions; icons keeps your toned logos
for d in bin shell color icons terminal; do mkdir -p "$app/$d"; cp -r "$d/." "$app/$d/"; done
ln -sfn "$app/bin/avela" "$HOME/.local/bin/avela"
for w in widgets/*/; do
  n=$(basename "$w"); t=$data/plasma/plasmoids/$n
  rm -rf "${data:?}/plasma/plasmoids/${n:?}"; mkdir -p "$t"; cp -r "$w." "$t/"; cp shell/I18n.js "$t/contents/ui/"
done
cp shell/ControlPanel.qml shell/ColorPicker.qml "$data/plasma/plasmoids/avela.controlpanel/contents/ui/"    # the widget shows the shared panel
theme=$data/plasma/desktoptheme/avela
mkdir -p "$theme"; cp theme/metadata.json theme/plasmarc "$theme/"; python3 theme/build.py "$theme"
cp color/templates/hicolor/*.svg "$data/icons/hicolor/scalable/apps/"       # your own versions go in ~/.config/avela/hicolor
cp assets/wallpapers/*.jpg "$data/wallpapers/" 2>/dev/null || true
cp systemd/* "$HOME/.config/systemd/user/"
# the colour engine writes these two later, so an update must not reset them
[ -e "$data/color-schemes/AvelaMat.colors" ] || cp color/templates/AvelaMat.colors "$data/color-schemes/"
[ -e "$data/konsole/AvelaMat.colorscheme" ] || cp color/templates/konsole.colorscheme "$data/konsole/AvelaMat.colorscheme"
[ -e "$data/konsole/Avela.profile" ] || sed "s#AVELA_TERMINAL#$data/konsole/avela-terminal#" color/templates/Avela.profile > "$data/konsole/Avela.profile"
cp color/templates/avela-terminal "$data/konsole/"
# a profile from before the terminal greeting: without this line a new tab in an old window keeps the old colours
grep -q '^Command=.' "$data/konsole/Avela.profile" || sed -i "s#^\[General\]\$#&\nCommand=$data/konsole/avela-terminal#" "$data/konsole/Avela.profile"
entry() { printf '[Desktop Entry]\nType=Application\nName=Settings\nName[da]=Indstillinger\nName[tr]=Ayarlar\nExec=%s settings\nIcon=avela-settings\nCategories=Settings;\n%s\n' "$app/bin/avela" "$1"; }
entry "StartupWMClass=local.avela.qml" > "$data/applications/avela-settings.desktop"
entry "NoDisplay=true" > "$data/applications/local.avela.qml.desktop"       # gives the window its icon

say "Building the icons"
AVELA_NO_APPLY=1 python3 "$app/icons/build.py"
"$app/color/avela-pointer" paint 2>/dev/null || note "The mouse pointers could not be drawn: rsvg-convert is missing."
cp -L "$data/icons/Avela/Brand/scalable/avela-settings.svg" "$data/icons/hicolor/scalable/apps/"      # also there with another icon theme
kbuildsycoca6 >/dev/null 2>&1 || true
[ $apply = 1 ] || { say "Files are in place. Nothing was switched on."; exit 0; }

# ---- look
say "Switching the desktop to Avela"
appletsrc=$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc
if [ ! -e "$state/installed" ]; then      # an update keeps what you changed since
scheme=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)
case $scheme in AvelaMat*) ;; *)
  accent=$(kreadconfig6 --file kdeglobals --group General --key AccentColor); [ -z "$accent" ] || set_key kdeglobals General AccentColor "$accent"      # the colour engine removes it
  set_key kdeglobals General ColorScheme "$scheme"; plasma-apply-colorscheme AvelaMat >/dev/null || true ;; esac
[ "$(kreadconfig6 --file kdeglobals --group Icons --key Theme)" = Avela ] || { set_key kdeglobals Icons Theme Avela; set_icons Avela; }
[ "$(kreadconfig6 --file plasmarc --group Theme --key name)" = avela ] || { set_key plasmarc Theme name avela; plasma-apply-desktoptheme avela >/dev/null || true; }
cursor=$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme)
case $cursor in Avela-cursors*) ;; *)      # one of Avela's own, chosen before, stays
  if [ -e "$data/icons/Avela-cursors/index.theme" ]; then set_key kcminputrc Mouse cursorTheme "$cursor"; "$app/color/avela-pointer" set Avela-cursors; fi ;;
esac
[ -n "$(kreadconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile)" ] || set_key konsolerc "Desktop Entry" DefaultProfile Avela.profile

plugins=$(qt_plugins)
if [ -e "$plugins/styles/darkly6.so" ]; then
  set_key kdeglobals KDE widgetStyle Darkly
  if [ -e "$plugins/org.kde.kdecoration3/org.kde.darkly.so" ]; then set_key kwinrc org.kde.kdecoration2 library org.kde.darkly; set_key kwinrc org.kde.kdecoration2 theme Darkly; fi
fi
if [ -e "$plugins/kwin/effects/plugins/better_blur_dx.so" ]; then
  if [ "$(kreadconfig6 --file kwinrc --group Plugins --key better_blur_dxEnabled)" != true ]; then
    set_key kwinrc Plugins blurEnabled false; set_key kwinrc Plugins better_blur_dxEnabled true
    for kv in BlurStrength=12 NoiseStrength=6 Saturation=120 CornerRadius=12 BlurDecorations=true BlurMatching=true; do set_key kwinrc Effect-better-blur-dx "${kv%%=*}" "${kv#*=}"; done
    set_key kwinrc Effect-better-blur-dx WindowClasses $'org.kde.konsole\nkonsole'
  fi
else set_key kwinrc Plugins blurEnabled true; fi
qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
fi

if command -v btop >/dev/null && [ ! -e "$HOME/.config/btop/btop.conf" ]; then
  mkdir -p "$HOME/.config/btop/themes"; printf 'color_theme = "%s"\ntheme_background = False\n' "$HOME/.config/btop/themes/avela.theme" > "$HOME/.config/btop/btop.conf"
fi

# ---- panels and wallpaper
if [ $layout = 1 ] && ! grep -q '^plugin=avela\.launcher$' "$appletsrc" 2>/dev/null; then
  if ask "Replace your panels and wallpaper with those of Avela? The old ones are backed up."; then
    if [ -e "$appletsrc" ]; then
      if [ -e "$state/panels-before" ] && grep -q '^plugin=avela\.' "$appletsrc"; then cp "$appletsrc" "$HOME/.config/avela-panels.bak"
      else cp "$appletsrc" "$state/panels-before"; fi
    fi
    script "$(cat lib/layout.js)" >/dev/null || note "The panels could not be created. Add the Avela widgets by right-clicking a panel."
    if [ -e "$data/wallpapers/avela-glass-dark.jpg" ]; then plasma-apply-wallpaperimage "$data/wallpapers/avela-glass-dark.jpg" >/dev/null || true; fi
  fi
fi

[ -e "$HOME/.config/avela-color.json" ] || echo '{"style": "normal"}' > "$HOME/.config/avela-color.json"
"$app/color/avela-color" --force || note "The colours could not be applied. Try: avela color palette"
systemctl --user daemon-reload
systemctl --user enable --now avela-color.path 2>/dev/null || note "The colour service did not start. Log out and in, then run the installer again."
touch "$state/installed"
if [ $plasma = 0 ]; then      # Avela draws this desktop itself, from the folder noted here
  from=$(cat "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/avela/dir" 2>/dev/null || true)
  if [ "$(readlink -f "$from")" != "$PWD" ]; then note "The bar and the dock you see come from ${from:-another folder}. They stay as they are; $PWD/install.sh --session renews them."
  elif ask "Show the new version now? Bar and dock are gone for a moment, your windows stay open."; then session/shell.sh on || exit 1
  else note "The new version comes with the next login."; fi
fi
say "Avela is ready."
note "Settings: open the start menu and type Settings, or run: avela settings"
note "Remove:   $(pwd)/uninstall.sh"
note "Log out and in once, so that every program picks up the new style."
