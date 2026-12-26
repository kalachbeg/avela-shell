#!/bin/bash
# The part of install.sh --login and uninstall.sh --login that runs as you. Asks, tries the screen, and only then switches.
# With --login-picture KDE's own login screen stays and only gets your wallpaper.
set -euo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")"
. lib/common.sh
what=$1; shift; yes=0 packages=1
for a in "$@"; do case $a in --login) ;; --login-picture) what=picture-$what ;; --yes) yes=1 ;; --no-packages) packages=0 ;; *) echo "--login goes together with --yes and --no-packages only." >&2; exit 1 ;; esac; done
ask() { [ $yes = 1 ] && return 0; local r; read -r -p "$1 [y/N] " r < /dev/tty || return 1; [[ $r = [YyEeJj]* ]]; }
R=${AVELA_ROOT:-}; if [ -n "$R" ]; then read -r -a root <<< "${AVELA_SUDO:-env}"; elif [ "$(id -u)" = 0 ]; then root=(env); else root=(sudo); fi      # AVELA_ROOT: see session/login.sh
to=/usr/share/avela own=/var/lib/avela-login

[ "$what" != picture-off ] || { by_root session/login.sh session/login.sh picture off; say "KDE's own picture is back on the login screen."; exit 0; }
if [ "$what" = off ]; then
  [ -e "$R$own/before" ] || { echo "Avela's login screen is not in use."; exit 0; }
  "${root[@]}" "$R$own/back.sh" off
  say "The login screen from before is back at the next start."; exit 0
fi

[ -n "$R" ] || [ "$(id -u)" != 0 ] || { echo "Run this as your normal user, not as root." >&2; exit 1; }
if [ "$what" = picture-on ]; then
  say "Your wallpaper on the login screen"
  note "KDE's login screen stays as it is and gets your wallpaper, blurred. When you change the wallpaper, it follows."
  note "Back: $PWD/uninstall.sh --login-picture"
  ask "Do this?" || { note "Nothing was changed."; exit 0; }
  save_first "$(coming)" || exit 1; save_system "$(coming)"
  by_root session/login.sh session/login.sh picture "$(id -un)"
  AVELA_LOGIN_PICTURE=$R/var/lib/avela-picture color/avela-color login
  [ -s "$R/var/lib/avela-picture/login.jpg" ] || { echo "The picture could not be made, so KDE's own is shown." >&2; exit 1; }
  say "Done. You see it at the next start."; exit 0
fi

if [ $packages = 1 ] && command -v pacman >/dev/null; then
  . lib/packages.sh
  mapfile -t missing < <(pacman -T "${greeter[@]}" || true)
  if [ ${#missing[@]} -gt 0 ]; then
    say "The login screen needs these packages:"; note "${missing[*]}"; note "Installing them also updates your system, as Arch requires."
    quiet=(); [ $yes = 0 ] || quiet=(--noconfirm)
    if ! ask "Install them?" || ! save_first "$(coming)" || ! save_system "$(coming)" || ! sudo pacman -Syu --needed "${quiet[@]}" "${missing[@]}" < /dev/tty; then echo "Your login screen stays as it is." >&2; exit 1; fi
  fi
fi
now=$(readlink "$R/etc/systemd/system/display-manager.service" || echo none); now=${now##*/}
say "Avela's login screen"
note "It opens at the next start instead of the one you have now (${now%.service})."
note "The old one stays installed. It comes back by itself when Avela's fails three times, and with: $PWD/uninstall.sh --login"
ask "Use Avela's login screen?" || { note "Nothing was changed."; exit 0; }
save_first "$(coming)" || exit 1; save_system "$(coming)"
say "Copying Avela to $to"
by_root "$everything" session/system.sh files
say "Trying the login screen. It shows for a moment."
"$R$to/session/avela-login" --try || { echo "It did not come up, so your login screen stays as it is. Try this from a Wayland desktop or a text console." >&2; exit 1; }
"${root[@]}" "$R$to/session/login.sh" on "$(id -un)" "${XDG_CURRENT_DESKTOP:-KDE}"
say "Done. Avela's login screen opens at the next start."
note "If you ever cannot log in: Ctrl+Alt+F3, log in there, then run"
note "  sudo $own/back.sh off      and restart"
