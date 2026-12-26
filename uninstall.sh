#!/bin/bash
# Remove Avela and bring back the panels and the look from before it. Installed packages stay.
#   ./uninstall.sh           in a terminal: shows what there is of Avela, asks, and takes all of it away; also as --all, with --yes without questions
#   ./uninstall.sh --login   only bring back the login screen from before; works from a text console too
#   ./uninstall.sh --login-picture   only take your wallpaper off KDE's login screen
#   ./uninstall.sh --session   only Avela as a desktop of its own; works from a text console too
#   ./uninstall.sh --plasma   only Avela on your Plasma
#   ./uninstall.sh --updates   only the part that installs updates
set -uo pipefail
cd "$(dirname "$(readlink -f "$0")")" || exit 1
case $PWD in */.local/share/avela/*|*/usr/share/avela-versions/*) exec lib/old.sh from uninstall.sh "$@" ;; esac      # this folder goes away, too
case " $* " in *" --all "*) exec lib/guide.sh off "$@" ;; esac
[ $# -gt 0 ] || [ ! -t 1 ] || ! { : < /dev/tty; } 2>/dev/null || exec lib/guide.sh off
case " $* " in *" --login "*|*" --login-picture "*) exec lib/login.sh off "$@" ;; *" --session "*) exec lib/session.sh off "$@" ;; *" --updates "*) exec lib/updates.sh off "$@" ;; esac
. lib/common.sh || exit 1
script 'print(1)' >/dev/null 2>&1 || { echo "Log in to Plasma first, so that your old look can be restored." >&2; exit 1; }
save_first remove || note "It goes on without a copy: removing Avela needs no room."
if [ -x "$app/bin/avela" ]; then "$app/bin/avela" weather off; fi
systemctl --user disable --now avela-color.path avela-weather.service avela-sound@eq.service avela-sound@mic.service 2>/dev/null

[ ! -e "$state/motion.tsv" ] || session/motion.sh off
[ ! -e "$state/shortcuts.json" ] || python3 -I session/shortcuts.py linux > /dev/null || true
[ ! -e "$state/glass.tsv" ] || session/glass.sh off
if [ ! -e "$state/off" ]; then      # else the old look is back already (lib/old.sh)
  scheme=$(saved_value kdeglobals ColorScheme); icons=$(saved_value kdeglobals Theme); theme=$(saved_value plasmarc name)
  plasma-apply-colorscheme "${scheme:-BreezeLight}" >/dev/null; plasma-apply-desktoptheme "${theme:-default}" >/dev/null; set_icons "${icons:-breeze}"
  [ "$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme)" = Avela-cursors ] && { cursor=$(saved_value kcminputrc cursorTheme); plasma-apply-cursortheme "${cursor:-breeze_cursors}" >/dev/null; }
  restore_keys
  accent=$(saved_value kdeglobals AccentColor); [[ $accent =~ ^[0-9]+,[0-9]+,[0-9]+$ ]] && plasma-apply-colorscheme --accent-color "$(printf '#%02x%02x%02x' ${accent//,/ })" >/dev/null
  gsettings set org.gnome.desktop.interface icon-theme "${icons:-breeze}" 2>/dev/null
  for f in "$HOME"/.config/gtk-{3,4}.0/settings.ini; do [ -e "$f" ] && sed -i --follow-symlinks "s/^gtk-icon-theme-name=Avela$/gtk-icon-theme-name=${icons:-breeze}/" "$f"; done
fi
qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1

appletsrc=$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc again=0
if [ -e "$state/panels-before" ] && grep -q '^plugin=avela\.' "$appletsrc" 2>/dev/null; then
  cp "$appletsrc" "$HOME/.config/avela-panels.bak"
  systemctl --user stop plasma-plasmashell; kquitapp6 plasmashell 2>/dev/null; sleep 1      # it would write its own version over the file
  cp "$state/panels-before" "$HOME/.config/panels-before-avela.bak"; cp "$state/panels-before" "$appletsrc"; again=1
fi
forget_new
rm -rf "${data:?}/avela" "${data:?}/icons/Avela" "${data:?}/icons/Avela-cursors" "${data:?}/plasma/desktoptheme/avela" "${HOME:?}/.local/state/avela"
if [ -L "$HOME/.icons/Avela-cursors" ]; then rm -f "$HOME/.icons/Avela-cursors"; rmdir "$HOME/.icons" 2>/dev/null; fi
for n in launcher launchpad controlpanel trash desktops windowtitle load; do rm -rf "${data:?}/plasma/plasmoids/avela.$n"; done
rm -f "$HOME/.local/bin/avela" "$HOME"/.config/systemd/user/avela-{color.path,color.service,weather.service,sound@.service} "$HOME"/.config/{avelarc,avela-color.json,btop/themes/avela.theme}
rm -f "$data"/applications/{avela-settings,local.avela.qml}.desktop "$data"/color-schemes/AvelaMat{,2}.colors "$data"/konsole/{AvelaMat.colorscheme,Avela.profile,avela-terminal} "$data"/wallpapers/avela-{glass-dark,glass-light,ridges,dunes,waves}.jpg "$data"/wallpapers/avela-{dark,light}.png "$data"/wallpapers/avela-{night-forest,morning-path,rainy-greenhouse,neon-rain,storm,mountain-road,ruins,club}.jpg "$data"/icons/hicolor/scalable/apps/avela-{settings,start,start-dock,trash,trash-full}.svg
forget_files; forget_colours; forget_names
[ -e "$HOME/.config/avela/rest" ] || rm -f "$HOME/.config/avela/keep"
systemctl --user daemon-reload; kbuildsycoca6 >/dev/null 2>&1
if [ $again = 1 ]; then systemctl --user start plasma-plasmashell; echo "Your last Avela panels are in ~/.config/avela-panels.bak"; fi
echo "Avela is removed."
