#!/bin/bash
# The parts of Avela that belong to the whole computer. Run it as root.
#   system.sh files           puts Avela in /usr/share/avela-versions and lets /usr/share/avela point to it
#   system.sh session [--replace-session]   also adds "Avela" to the list of sessions on the login screen; changes nothing else
#   system.sh remove          takes both away again; Avela's own login screen too (session/login.sh), and the parts that work as root
#   system.sh left            says what of all this is on the computer; needs no root, like
#   system.sh idle            fails while Avela is running
set -euo pipefail
R=${AVELA_ROOT:-}      # a folder to work in instead of the computer, for tests
case ${1:-} in left|idle) ;; *) [ -n "$R" ] || [ "$(id -u)" = 0 ] || { echo "Run this as root." >&2; exit 1; } ;; esac
src=$(dirname "$(dirname "$(readlink -f "$0")")") to=/usr/share/avela entry=/usr/share/wayland-sessions/avela.desktop kept=/var/lib/avela sees=/usr/share/applications/avela-windows.desktop
. "$src/lib/common.sh"

files() {
  [ "$src" != "$(readlink -f "$R$to")" ] || return 0
  # every version gets a folder of its own and the link moves at once: a running session keeps the one it started from
  local all=$R$to-versions new d; new=$all/$(date +%Y%m%d-%H%M%S)-$$; mkdir -p "$new"
  for d in $(. "$src/lib/common.sh" && echo "$everything"); do cp -rP --no-preserve=ownership "$src/$d" "$new/"; done
  # root, and the login screen, must not be led out of this folder to files that somebody else can write
  find "$new" -type l -print0 | while IFS= read -r -d '' d; do case $(readlink -m "$d") in "$(readlink -m "$new")"/*) ;; *) echo "This copy of Avela has a link that leads out of it: $d" >&2; exit 1 ;; esac; done || { rm -r -- "$new"; exit 1; }
  # the login screen runs before anyone is logged in, so it needs icons of its own
  HOME="$new/look" AVELA_NO_APPLY=1 python3 -Es "$new/icons/build.py" >/dev/null; find "$new" -name __pycache__ -prune -exec rm -r {} +
  chmod -R u=rwX,go=rX "$new"
  if [ -d "$R$to" ] && [ ! -L "$R$to" ]; then mv "$R$to" "$all/before"; fi      # from the time before the versions
  ln -s "avela-versions/${new##*/}" "$R$to.new.$$"; mv -T "$R$to.new.$$" "$R$to"
  for d in "$all"/*; do [ "$d" = "$new" ] || in_use "$d" "$d" || rm -r -- "$d"; done
}
# does a program run from this folder?
in_use() { cat /proc/[0-9]*/environ 2>/dev/null | tr '\0' '\n' | grep -qE "^AVELA_DIR=($1|$2)$"; }
# does it draw a desktop? The programs that were opened in it go on without it
draws() {
  local p; for p in /proc/[0-9]*; do
    case $(cat "$p/comm" 2>/dev/null) in sddm-helper|plasmalogin-hel*) continue ;; esac      # the login remembers what it started, also when that is Plasma again by now
    if tr '\0' '\n' 2>/dev/null < "$p/cmdline" | grep -qE "^($1|$2)/(desktop/[A-Za-z]+\.qml|session/avela-session)$"; then return 0; fi
  done 2>/dev/null; return 1
}
ours() { grep -qsE "^(Exec=$to/|X-Avela=installed)" "$R$entry"; }
session() {
  if [ -e "$R$entry" ] && ! ours && [ "${1:-}" = --replace-session ]; then mkdir -p "$R$kept"; mv "$R$entry" "$R$kept/avela.desktop"; fi
  if [ -e "$R$entry" ] && ! ours; then echo "The session \"Avela\" on the login screen was not made by this installer ($(sed -n 's/^Exec=//p' "$R$entry" | head -1)), so it stays as it is. To replace it: --replace-session" >&2; return 0; fi
  install -Dm644 /dev/stdin "$R$entry" <<X
[Desktop Entry]
Name=Avela
Comment=The Avela desktop
Exec=$to/session/avela-session
TryExec=$to/session/avela-session
DesktopNames=KDE
Type=Application
X-Avela=installed
X
}
# KWin before 6.8 tells only the programs it knows from such a file which windows are open
windows() {
  local v qs; v=$(plasma_version || true); qs=$(PATH=$PATH:/usr/local/bin command -v quickshell || true)
  if [ -z "$v" ] || [ -z "$qs" ] || ! older "$v" 6.8; then rm -f "$R$sees"; return 0; fi
  install -Dm644 /dev/stdin "$R$sees" <<X
[Desktop Entry]
Type=Application
Name=Avela
NoDisplay=true
Exec=$(readlink -f "$qs")
X-KDE-Wayland-Interfaces=org_kde_plasma_window_management,org_kde_kwin_keystate,zkde_screencast_unstable_v1,org_kde_plasma_activation_feedback
X
}
# the parts that work as root, each with a setup of its own: folder, one of its files, what it is for
parts() {
  local d f what
  while IFS='|' read -r d f what; do if [ -e "$R$f" ]; then echo "$d|$what"; fi; done <<X
root|/usr/local/lib/avela/packages|installs updates from the settings
remove|/usr/local/lib/avela/remove-work|removes programs
charge|/usr/local/lib/avela/avela-charge|reads the battery of wireless devices
X
}
left() {
  local d what
  if [ -e "$R$to" ] || [ -e "$R$to-versions" ]; then echo "Avela itself, in $to"; fi
  if ours; then echo "\"Avela\" in the list on the login screen"; fi
  if [ -e "$R/var/lib/avela-login/before" ]; then echo "Avela's own login screen"; fi
  parts | while IFS='|' read -r d what; do echo "The part that $what"; done
}
idle() {
  local d; for d in "$R$to-versions"/*; do
    if [ -d "$d" ] && draws "$d" "$to"; then echo "Avela is running. Log out of it first (or: avela shell off), then remove it." >&2; return 1; fi
  done
}
remove() {
  if [ -e "$R/var/lib/avela-login/before" ] && [ -x "$src/session/login.sh" ]; then "$src/session/login.sh" off; fi
  if grep -qs "$to/" "$R/etc/greetd/config.toml"; then echo "greetd still uses $to, so it stays." >&2; exit 1; fi
  idle || exit 1
  local d; for d in $(parts | cut -d'|' -f1); do AVELA_ROOT=$R DESTDIR=$R "$src/session/$d/setup" --remove; done
  if ours; then rm -f "$R$entry"; fi
  rm -f "$R$sees"
  if [ -e "$R$kept/avela.desktop" ]; then [ -e "$R$entry" ] || mv "$R$kept/avela.desktop" "$R$entry"; rmdir "$R$kept" 2>/dev/null || true; fi      # the one from before
  if [ -L "$R$to" ]; then rm -f "$R$to"; elif [ -d "$R$to" ]; then rm -r -- "$R$to"; fi
  [ ! -d "$R$to-versions" ] || rm -r -- "$R$to-versions"
}

case ${1:-} in
  files) files ;;
  session) files; windows; session "${2:-}" ;;
  remove) remove ;;
  left) left ;;
  idle) idle ;;
  *) sed -n '2,7p' "$0" | cut -c3-; exit 1 ;;
esac
