#!/bin/bash
# The parts of Avela that belong to the whole computer. Run it as root.
#   system.sh session         adds "Avela" to the list of sessions on the login screen; changes nothing else
#   system.sh login USER      also makes Avela's login screen the one that opens at the next start
#   system.sh undo-login      goes back to the login screen from before
#   system.sh remove          undo-login, and takes the session away again
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Run this as root." >&2; exit 1; }
src=$(dirname "$(dirname "$(readlink -f "$0")")") to=/usr/share/avela own=/var/lib/avela-login link=/etc/systemd/system/display-manager.service
drop=/etc/systemd/system/greetd.service.d/avela.conf

session() {
  if [ "$src" != $to ]; then
    # a full new copy first, then a quick exchange: a running session never sees half of it
    local new; new=$(mktemp -d /usr/share/.avela.XXXXXX)
    for d in assets bin color desktop icons session shell titlebar; do cp -rP --no-preserve=ownership "$src/$d" "$new/"; done
    # the login screen runs before anyone is logged in, so it needs icons of its own
    HOME="$new/look" AVELA_NO_APPLY=1 python3 "$new/icons/build.py" >/dev/null; find "$new" -name __pycache__ -prune -exec rm -r {} +
    chmod -R u=rwX,go=rX "$new"; [ ! -e $to ] || mv $to "$new.old"; mv "$new" $to
    [ ! -e "$new.old" ] || rm -r -- "$new.old"
  fi
  install -Dm644 /dev/stdin /usr/share/wayland-sessions/avela.desktop <<X
[Desktop Entry]
Name=Avela
Comment=The Avela desktop
Exec=$to/session/avela-session
TryExec=$to/session/avela-session
DesktopNames=Hyprland
Type=Application
X
}

login() {
  local user=$1 before; id "$user" >/dev/null; [ "$(id -u "$user")" -ge 1000 ] || { echo "$user is not a normal user." >&2; exit 1; }
  for c in greetd start-hyprland quickshell; do command -v $c >/dev/null || { echo "$c is missing." >&2; exit 1; }; done
  id greeter >/dev/null
  install -d -m755 $own; install -d -m755 -o "$user" -g "$(id -g "$user")" $own/look; install -d -m700 -o greeter -g greeter $own/home
  # inside greeter's own folder only greeter itself writes: root would follow a link put there
  runuser -u greeter -- sh -c "cd $own/home && mkdir -p .config && ln -sfn $own/look/avela-color.json .config/avela-color.json && ln -sfn $own/look/kdeglobals .config/kdeglobals"
  runuser -u "$user" -- env HOME="$(getent passwd "$user" | cut -d: -f6)" XDG_CURRENT_DESKTOP="${3:-KDE}" $to/color/avela-color login "${2:-}"
  before=$(basename "$(readlink $link || true)")
  if [ -n "$before" ] && [ "$before" != greetd.service ]; then echo "$before" > $own/before; fi
  if [ -z "$before" ]; then touch $own/none; fi
  [ -e $own/config.toml.before ] || cp -p /etc/greetd/config.toml $own/config.toml.before
  [ -e $own/pam.before ] || cp -p /etc/pam.d/greetd $own/pam.before
  printf '# written by Avela; the one from before is %s\n[terminal]\nvt = 1\n\n[default_session]\ncommand = "%s"\nuser = "greeter"\n' $own/config.toml.before $to/session/avela-login > /etc/greetd/config.toml
  # opens the password store of KDE along with the login, as the login screen from before did
  if [ -e /usr/lib/security/pam_kwallet5.so ] && ! grep -q pam_kwallet5 /etc/pam.d/greetd; then
    printf -- '-auth      optional     pam_kwallet5.so\n-session   optional     pam_kwallet5.so auto_start\n' >> /etc/pam.d/greetd
  fi
  # when this login screen cannot start, the one from before opens instead
  if [ -e $own/before ]; then install -Dm644 /dev/stdin $drop <<< "$(printf '[Unit]\nOnFailure=%s\n' "$(cat $own/before)")"; fi
  systemctl daemon-reload; systemctl enable --force greetd.service
  echo "Avela's login screen opens at the next start. To go back: sudo $to/session/system.sh undo-login"
}

undo() {
  [ -e $own/config.toml.before ] || { echo "Avela's login screen is not in use."; return; }
  cp -p $own/config.toml.before /etc/greetd/config.toml; cp -p $own/pam.before /etc/pam.d/greetd; rm -f $drop
  if [ -e $own/before ]; then systemctl enable --force "$(cat $own/before)"
  elif [ -e $own/none ]; then systemctl disable greetd.service; fi      # else greetd was there already and stays
  rm -f $own/before $own/none $own/config.toml.before $own/pam.before; systemctl daemon-reload
  echo "The login screen from before is back at the next start."
}

case ${1:-} in
  session) session ;;
  login) [ -n "${2:-}" ] || { echo "Which user? system.sh login USER" >&2; exit 1; }; session; login "${@:2}" ;;
  undo-login) undo ;;
  remove) undo; if grep -qs "$to/" /etc/greetd/config.toml; then echo "greetd still uses $to, so it stays." >&2; exit 1; fi; rm -f /usr/share/wayland-sessions/avela.desktop; [ ! -d $to ] || rm -r -- $to ;;
  *) sed -n '2,6p' "$0" | cut -c3-; exit 1 ;;
esac
