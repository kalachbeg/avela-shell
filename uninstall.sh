#!/bin/bash
# Remove Avela and bring back the panels and the look from before it. Installed packages stay.
set -uo pipefail
cd "$(dirname "$(readlink -f "$0")")" || exit 1
. lib/common.sh || exit 1
if [ -x "$app/bin/avela" ]; then "$app/bin/avela" weather off; fi
systemctl --user disable --now avela-color.path avela-weather.service 2>/dev/null

scheme=$(saved_value kdeglobals ColorScheme); icons=$(saved_value kdeglobals Theme); theme=$(saved_value plasmarc name)
plasma-apply-colorscheme "${scheme:-BreezeDark}" >/dev/null; plasma-apply-desktoptheme "${theme:-default}" >/dev/null; set_icons "${icons:-breeze-dark}"
restore_keys
qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1

appletsrc=$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc again=0
if [ -e "$state/panels-before" ] && grep -q '^plugin=avela\.' "$appletsrc" 2>/dev/null; then
  cp "$appletsrc" "$HOME/.config/avela-panels.bak"
  systemctl --user stop plasma-plasmashell; cp "$state/panels-before" "$appletsrc"; again=1
fi
rm -rf "${data:?}/avela" "${data:?}/icons/Avela" "${data:?}/plasma/desktoptheme/avela" "${HOME:?}/.local/state/avela"
for n in launcher launchpad controlpanel trash desktops windowtitle load; do rm -rf "${data:?}/plasma/plasmoids/avela.$n"; done
rm -f "$HOME/.local/bin/avela" "$HOME"/.config/systemd/user/avela-{color.path,color.service,weather.service} "$HOME"/.config/{avelarc,avela-color.json}
rm -f "$data"/applications/{avela-settings,local.avela.qml}.desktop "$data"/color-schemes/AvelaMat{,2}.colors "$data"/konsole/{AvelaMat.colorscheme,Avela.profile} "$data"/wallpapers/avela-{dark,light}.png "$data"/icons/hicolor/scalable/apps/avela-{settings,start,trash,trash-full}.svg
systemctl --user daemon-reload; kbuildsycoca6 >/dev/null 2>&1
if [ $again = 1 ]; then systemctl --user start plasma-plasmashell; echo "Your last Avela panels are in ~/.config/avela-panels.bak"; fi
echo "Avela is removed."
