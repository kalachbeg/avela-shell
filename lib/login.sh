#!/bin/bash
# The part of install.sh --login and uninstall.sh --login that runs as you. Asks, tries the screen, and only then switches.
set -euo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")"
. lib/common.sh
what=$1; shift; yes=0 packages=1
for a in "$@"; do case $a in --login) ;; --yes) yes=1 ;; --no-packages) packages=0 ;; *) echo "--login goes together with --yes and --no-packages only." >&2; exit 1 ;; esac; done
ask() { [ $yes = 1 ] && return 0; local r; read -r -p "$1 [y/N] " r < /dev/tty || return 1; [[ $r = [YyEeJj]* ]]; }
R=${AVELA_ROOT:-}; if [ -n "$R" ]; then read -r -a root <<< "${AVELA_SUDO:-env}"; elif [ "$(id -u)" = 0 ]; then root=(env); else root=(sudo); fi      # AVELA_ROOT: see session/login.sh
to=/usr/share/avela own=/var/lib/avela-login

if [ "$what" = off ]; then
  [ -e "$R$own/before" ] || { echo "Avela's login screen is not in use."; exit 0; }
  "${root[@]}" "$PWD/session/login.sh" off
  say "The login screen from before is back at the next start."; exit 0
fi

[ -n "$R" ] || [ "$(id -u)" != 0 ] || { echo "Run this as your normal user, not as root." >&2; exit 1; }
if [ $packages = 1 ] && command -v pacman >/dev/null; then
  mapfile -t missing < <(pacman -T greetd kwin quickshell kirigami plasma-workspace qt6-svg python imagemagick librsvg noto-fonts || true)
  if [ ${#missing[@]} -gt 0 ]; then
    say "The login screen needs these packages:"; note "${missing[*]}"; note "Installing them also updates your system, as Arch requires."
    quiet=(); [ $yes = 0 ] || quiet=(--noconfirm)
    if ! ask "Install them?" || ! sudo pacman -Syu --needed "${quiet[@]}" "${missing[@]}" < /dev/tty; then echo "Your login screen stays as it is." >&2; exit 1; fi
  fi
fi
now=$(readlink "$R/etc/systemd/system/display-manager.service" || echo none); now=${now##*/}
say "Avela's login screen"
note "It opens at the next start instead of the one you have now (${now%.service})."
note "The old one stays installed. It comes back by itself when Avela's fails three times, and with: $PWD/uninstall.sh --login"
ask "Use Avela's login screen?" || { note "Nothing was changed."; exit 0; }
say "Copying Avela to $to"
"${root[@]}" "$PWD/session/system.sh" files
say "Trying the login screen. It shows for a moment."
"$R$to/session/avela-login" --try || { echo "It did not come up, so your login screen stays as it is. Try this from a Wayland desktop or a text console." >&2; exit 1; }
"${root[@]}" "$R$to/session/login.sh" on "$(id -un)" "${XDG_CURRENT_DESKTOP:-KDE}"
say "Done. Avela's login screen opens at the next start."
note "If you ever cannot log in: Ctrl+Alt+F3, log in there, then run"
note "  sudo $own/back.sh off      and restart"
