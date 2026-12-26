#!/bin/bash
# The part of install.sh --session and uninstall.sh --session that runs as you. Needs no running desktop.
#   --yes  --no-packages  --replace-session (an "Avela" entry on the login screen that this installer did not make)
set -euo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")"
. lib/common.sh
what=$1; shift; yes=0 packages=1 replace=
for a in "$@"; do case $a in --session) ;; --yes) yes=1 ;; --no-packages) packages=0 ;; --replace-session) replace=$a ;; *) echo "--session goes together with --yes, --no-packages and --replace-session only." >&2; exit 1 ;; esac; done
ask() { [ $yes = 1 ] && return 0; local r; read -r -p "$1 [Y/n] " r < /dev/tty || return 1; [[ -z $r || $r = [YyEeJj]* ]]; }
R=${AVELA_ROOT:-}; if [ -n "$R" ]; then root=(env "AVELA_ROOT=$R"); elif [ "$(id -u)" = 0 ]; then root=(env); else root=(sudo); fi      # AVELA_ROOT: a folder instead of the computer, for tests
[ -n "$R" ] || [ "$(id -u)" != 0 ] || { echo "Run this as your normal user, not as root." >&2; exit 1; }
to=/usr/share/avela conf=$HOME/.config

if [ "$what" = off ]; then
  stays=
  if "${root[@]}" true; then by_root "lib session" session/system.sh remove
  else      # nobody who may do that
    session/system.sh idle || exit 1
    stays=$(session/system.sh left)
    if [ -n "$stays" ]; then
      say "These belong to the whole computer. Only an administrator can remove them, so they stay for now:"; while IFS= read -r l; do note "$l"; done <<< "$stays"
      ask "Remove only your own part of Avela now?" || { echo "Nothing was changed." >&2; exit 1; }
    fi
  fi
  if systemctl --user is-active -q avela-shell.service 2>/dev/null; then session/shell.sh off; fi
  session/motion.sh off || true; session/glass.sh off || true
  # a shell that was kept for every login
  for f in avela-shell.service avela-shell-back.service plasma-core.target.wants/avela-shell.service plasma-plasmashell.service.d/avela.conf avela-weather.service.d/avela.conf avela-color.service.d/avela.conf plasma-kwin_wayland.service.d/avela.conf; do rm -f "$conf/systemd/user/$f"; done
  for d in plasma-core.target.wants plasma-plasmashell.service.d avela-weather.service.d avela-color.service.d plasma-kwin_wayland.service.d; do rmdir "$conf/systemd/user/$d" 2>/dev/null || true; done
  rm -f "$conf/avela/keep-shell"
  if [ "$(readlink "$HOME/.local/bin/avela" || true)" = $to/bin/avela ]; then rm -f "$HOME/.local/bin/avela"; fi
  if [ -L "$data/plasma/shells/avela.lock" ] && [ ! -e "$conf/systemd/user/plasma-kwin_wayland.service.d/avela-lock.conf" ]; then rm -f "$data/plasma/shells/avela.lock"; fi      # its face for the lock screen
  if [ ! -e "$state/installed" ]; then drop_look; fi      # else they belong to Avela on Plasma too
  systemctl --user daemon-reload 2>/dev/null || true; kbuildsycoca6 >/dev/null 2>&1 || true
  if [ -z "$stays" ]; then say "The Avela session is removed. Plasma was not changed."
  else say "Your own part of Avela is removed. Plasma was not changed."; note "One step takes the rest away: $PWD/uninstall.sh --session once more, by somebody whose password sudo accepts."; fi
  note "Installed packages stay, and so do your own notes, folders and settings of Avela in ~/.config (avela-*)."
  exit 0
fi

case $HOME in *[[:space:]]*) echo "Avela does not support a home folder with spaces in its path." >&2; exit 1 ;; esac
[ "${XDG_DATA_HOME:-$data}" = "$data" ] && [ "${XDG_CONFIG_HOME:-$conf}" = "$conf" ] || { echo "Avela needs the default folders ~/.local/share and ~/.config" >&2; exit 1; }
new_enough || exit 1
need=(quickshell plasma-workspace kwin layer-shell-qt plasma-desktop plasma-integration systemsettings kscreen powerdevil polkit-kde-agent kwallet kwallet-pam xdg-desktop-portal-kde xdg-desktop-portal-gtk
  python python-gobject imagemagick libwebp librsvg xorg-xcursorgen qt6-declarative qt6-svg qt6-wayland qt6-tools kconfig libnotify kde-cli-tools glib2 wl-clipboard xdg-utils procps-ng pipewire pipewire-pulse wireplumber noto-fonts)
nice=(networkmanager plasma-nm bluez bluedevil upower power-profiles-daemon brightnessctl ddcutil bubblewrap spectacle dolphin konsole kate ark gwenview)
. lib/distro.sh      # outside Arch these packages have other names
if [ $packages = 1 ] && command -v pacman >/dev/null; then
  mapfile -t missing < <(pacman -T "${need[@]}" || true); mapfile -t extra < <(pacman -T "${nice[@]}" || true); get=()
  if [ ${#missing[@]} -gt 0 ]; then
    say "Avela needs these packages:"; note "${missing[*]}"; note "Installing them also updates your system, as Arch requires."
    ask "Install them?" || { echo "Nothing was changed." >&2; exit 1; }; get=("${missing[@]}")
  fi
  if [ ${#extra[@]} -gt 0 ]; then say "These are useful with it, but not needed:"; note "${extra[*]}"; if ask "Install them too?"; then get+=("${extra[@]}"); fi; fi
  quiet=(); [ $yes = 0 ] || quiet=(--noconfirm)
  if [ ${#get[@]} -gt 0 ] && ! sudo pacman -Syu --needed "${quiet[@]}" "${get[@]}" < /dev/tty; then
    [ ${#missing[@]} = 0 ] || { echo "The packages were not installed. Nothing else was changed." >&2; exit 1; }
    note "Going on without the useful ones."
  fi
elif [ $packages = 1 ] && [ -n "$tool" ]; then
  mapfile -t missing < <(lacking "${on_its_own[@]}"); mapfile -t extra < <(lacking "${nice[@]}"); get=()
  if [ ${#missing[@]} -gt 0 ]; then
    say "Avela needs these packages:"; note "${missing[*]}"
    ask "Install them?" || { echo "Nothing was changed." >&2; exit 1; }; get=("${missing[@]}")
  fi
  if [ ${#extra[@]} -gt 0 ]; then say "These are useful with it, but not needed:"; note "${extra[*]}"; if ask "Install them too?"; then get+=("${extra[@]}"); fi; fi
  [ ${#get[@]} = 0 ] || fetch "${get[@]}" || note "The packages were not installed. Checking what you have instead."
  . lib/build.sh; extras quickshell
elif [ $packages = 1 ]; then note "Avela does not know the package manager of this system. Checking what you have instead."; fi
lack=(); for c in python3 magick rsvg-convert quickshell kwin_wayland startplasma-wayland plasmashell kwriteconfig6 kreadconfig6 pgrep systemctl; do command -v "$c" >/dev/null || lack+=("$c"); done
[ ${#lack[@]} = 0 ] || { echo "Missing programs: ${lack[*]}" >&2; exit 1; }
v=$(quickshell --version | grep -oE '[0-9]+\.[0-9]+' | head -1); [ "$(printf '%s\n' 0.3 "$v" | sort -V | head -1)" = 0.3 ] || { echo "Avela needs Quickshell 0.3 or newer, this is $v." >&2; exit 1; }

say "Copying Avela to $to"
by_root "$everything" session/system.sh session $replace
say "Drawing the icons"
"$R$to/session/prepare" || note "Not everything could be drawn, see $state/prepare.log. Avela tries again at the login."
mkdir -p "$HOME/.local/bin"; [ -e "$HOME/.local/bin/avela" ] || ln -sfn $to/bin/avela "$HOME/.local/bin/avela"
say "Avela is ready."
if [ -n "$R" ] || [ -e /etc/systemd/system/display-manager.service ]; then note "Log out and choose \"Avela\" on the login screen. Plasma stays there as it was."
else note "No login screen is installed. From a text console Avela starts with: $to/session/avela-session"; fi
note "Try it first in a window:       $to/session/avela-session"
note "Or in the Plasma you are in:    $to/bin/avela shell on     and back: $to/bin/avela shell off"
note "A running Avela session keeps its version until the next login."
note "Remove: $PWD/uninstall.sh --session"
