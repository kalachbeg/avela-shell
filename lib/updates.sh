#!/bin/bash
# The part of install.sh --updates and uninstall.sh --updates that runs as you: the small part of Avela that installs updates as root.
set -euo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")"
. lib/common.sh
what=$1; shift; yes=0
for a in "$@"; do case $a in --updates) ;; --yes) yes=1 ;; *) echo "--updates goes together with --yes only." >&2; exit 1 ;; esac; done
R=${AVELA_ROOT:-}; if [ -n "$R" ] || [ "$(id -u)" = 0 ]; then root=(env); else root=(sudo); fi      # AVELA_ROOT: see session/root/setup
if [ "$what" = off ]; then
  [ -e "$R/usr/local/lib/avela/packages" ] || { echo "Avela's part for updates is not installed."; exit 0; }
  by_root session/root session/root/setup --remove; say "Removed. Update your system the way you did before."; exit 0
fi
command -v pacman >/dev/null || { echo "This works on systems based on Arch Linux only." >&2; exit 1; }
say "Installing updates from Avela's settings"
note "Two files for the whole computer, owned by the administrator: /usr/local/lib/avela/packages"
note "and /usr/share/polkit-1/actions/local.avela.packages.policy. Your password is asked every time they are used."
note "Undo: $PWD/uninstall.sh --updates"
if [ $yes = 0 ]; then read -r -p "Install them? [y/N] " r < /dev/tty || r=; [[ $r = [YyEeJj]* ]] || { note "Nothing was changed."; exit 0; }; fi
save_first "$(coming)" || exit 1; save_system "$(coming)"
by_root session/root session/root/setup
command -v checkupdates >/dev/null || note "To look for updates you also need the package pacman-contrib: sudo pacman -S pacman-contrib"
say "Done. You find it in Avela's settings under Updates."
