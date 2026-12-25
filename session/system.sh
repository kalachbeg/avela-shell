#!/bin/bash
# The parts of Avela that belong to the whole computer. Run it as root.
#   system.sh files           puts Avela in /usr/share/avela
#   system.sh session         also adds "Avela" to the list of sessions on the login screen; changes nothing else
#   system.sh remove          takes both away again; Avela's own login screen too (session/login.sh)
set -euo pipefail
R=${AVELA_ROOT:-}      # a folder to work in instead of the computer, for tests
[ -n "$R" ] || [ "$(id -u)" = 0 ] || { echo "Run this as root." >&2; exit 1; }
src=$(dirname "$(dirname "$(readlink -f "$0")")") to=/usr/share/avela entry=/usr/share/wayland-sessions/avela.desktop

files() {
  [ "$src" != "$(readlink -f "$R$to")" ] || return 0
  # a full new copy first, then a quick exchange: a running session never sees half of it
  local new d; mkdir -p "$R${to%/*}"; new=$(mktemp -d "$R${to%/*}/.avela.XXXXXX")
  for d in assets bin color desktop icons lockscreen session shell titlebar; do [ ! -d "$src/$d" ] || cp -rP --no-preserve=ownership "$src/$d" "$new/"; done
  # the login screen runs before anyone is logged in, so it needs icons of its own
  HOME="$new/look" AVELA_NO_APPLY=1 python3 "$new/icons/build.py" >/dev/null; find "$new" -name __pycache__ -prune -exec rm -r {} +
  chmod -R u=rwX,go=rX "$new"; [ ! -e "$R$to" ] || mv "$R$to" "$new.old"; mv "$new" "$R$to"
  [ ! -e "$new.old" ] || rm -r -- "$new.old"
}
ours() { grep -qs "^Exec=$to/" "$R$entry"; }
session() {
  if [ -e "$R$entry" ] && ! ours; then echo "The session \"Avela\" on the login screen was not made by this installer ($(sed -n 's/^Exec=//p' "$R$entry" | head -1)), so it stays as it is." >&2; return 0; fi
  install -Dm644 /dev/stdin "$R$entry" <<X
[Desktop Entry]
Name=Avela
Comment=The Avela desktop
Exec=$to/session/avela-session
TryExec=$to/session/avela-session
DesktopNames=Hyprland
Type=Application
X
}
remove() {
  if [ -e "$R/var/lib/avela-login/before" ]; then "$src/session/login.sh" off; fi
  if grep -qs "$to/" "$R/etc/greetd/config.toml"; then echo "greetd still uses $to, so it stays." >&2; exit 1; fi
  if ours; then rm -f "$R$entry"; fi
  [ ! -d "$R$to" ] || rm -r -- "$R$to"
}

case ${1:-} in
  files) files ;;
  session) files; session ;;
  remove) remove ;;
  *) sed -n '2,5p' "$0" | cut -c3-; exit 1 ;;
esac
