#!/bin/bash
# Avela's login screen for the whole computer. Run it as root; ./install.sh --login does it for you, after trying the screen.
#   login.sh on USER     Avela's login screen opens at the next start, in the look of USER
#   login.sh off         the login screen from before opens again at the next start
#   login.sh back        the same at once
#   login.sh failed      run by the computer when Avela's login screen ends without a login: the third time in five minutes is "back"
#   login.sh picture USER   KDE's own login screen (plasmalogin) stays and only gets the wallpaper of USER, blurred
#   login.sh picture off    takes that back
# AVELA_ROOT=folder works in that folder instead of on the computer, for tests.
set -uo pipefail
[ -n "${AVELA_ROOT:-}" ] || export PATH=/usr/local/sbin:/usr/local/bin:/usr/bin
R=${AVELA_ROOT:-} to=/usr/share/avela own=/var/lib/avela-login alias=/etc/systemd/system/display-manager.service
drop=/etc/systemd/system/greetd.service.d/avela.conf back=/etc/systemd/system/avela-login-back.service conf=/etc/greetd/config.toml pam=/etc/pam.d/greetd
pics=/var/lib/avela-picture plasma=/etc/plasmalogin.conf.d/avela.conf
[ -n "$R" ] || [ "$(id -u)" = 0 ] || { echo "Run this as root." >&2; exit 1; }
die() { echo "$*" >&2; exit 1; }
units() { if [ -n "$R" ]; then case $1 in enable|disable) systemctl --root="$R" "$@" ;; *) echo "$*" >> "$R/systemctl.log" ;; esac; else systemctl "$@"; fi; }
as() { local u=$1; shift; if [ -n "$R" ]; then "$@"; else runuser -u "$u" -- "$@"; fi; }
there() { [ -e "$R/usr/lib/systemd/system/$1" ] || [ -f "$R/etc/systemd/system/$1" ]; }
put() { cat > "$R$1.new" && [ -s "$R$1.new" ] && chmod 644 "$R$1.new" && mv "$R$1.new" "$R$1"; }      # whole or not at all, also on a full disk
folder() { if [ -n "$R" ]; then install -d -m"$1" "$R$4"; echo "$2:$3 $4" >> "$R/owners.log"; else install -d -m"$1" -o "$2" -g "$3" "$4"; fi; }
current() { local l; l=$(readlink "$R$alias") && echo "${l##*/}"; }
normal() { id "$1" >/dev/null 2>&1 && [ "$(id -u "$1")" -ge 1000 ] || die "$1 is not a normal user."; }

on() {
  local user=$1 before e t ok=''
  # everything is looked at first; nothing has been changed when one of these stops
  normal "$user"
  for c in greetd kwin_wayland quickshell dbus-run-session; do command -v $c >/dev/null || die "$c is missing."; done
  id greeter >/dev/null 2>&1 || die "The user \"greeter\" is missing; it comes with greetd."
  there greetd.service && [ -f "$R$conf" ] && [ -f "$R$pam" ] || die "greetd is not installed completely."
  for e in session/avela-login desktop/login.qml desktop/LockFace.qml assets/wallpapers/avela-night-forest.jpg; do as greeter test -r "$R$to/$e" || die "The login screen cannot read $to/$e."; done
  for e in "$R"/usr/share/wayland-sessions/*.desktop; do t=$(sed -n 's/^TryExec=//p' "$e" 2>/dev/null | head -1); if [ -f "$e" ] && { [ -z "$t" ] || command -v "$t" >/dev/null || [ -x "$R$t" ]; }; then ok=1; fi; done
  [ -n "$ok" ] || die "There is no session to log in to."

  set -e
  trap 'if [ $? != 0 ]; then set +e; echo "That did not work, so everything goes back to how it was." >&2; off; fi' EXIT
  folder 755 root root $own
  # what was there before is written down before anything is replaced; a second run keeps the first note
  before=$(current || true)
  if [ -z "$before" ]; then [ -e "$R$own/before" ] || echo none > "$R$own/before"
  elif [ "$before" != greetd.service ] || [ ! -e "$R$own/before" ]; then echo "$before" > "$R$own/before"; fi
  [ -s "$R$own/before" ] || die "The disk is full."
  folder 750 "$user" greeter $own/look; folder 700 greeter greeter $own/home
  [ -e "$R$own/config.toml.before" ] || cp -p "$R$conf" "$R$own/config.toml.before"
  [ -e "$R$own/pam.before" ] || cp -p "$R$pam" "$R$own/pam.before"
  [ "$(readlink -f "$0")" = "$R$own/back.sh" ] || install -m755 "$(readlink -f "$0")" "$R$own/back.sh"      # going back must work even when the rest of Avela is gone
  as "$user" env HOME="$(getent passwd "$user" | cut -d: -f6)" AVELA_LOGIN="$R$own/look" XDG_CURRENT_DESKTOP="${2:-KDE}" "$R$to/color/avela-color" login

  # after three failures within five minutes the way back runs by itself; an ordinary log out is no failure
  mkdir -p "$R${drop%/*}"
  put "$back" <<X
[Unit]
Description=Brings back the login screen from before Avela's
OnFailure=getty@tty1.service
[Service]
Type=oneshot
ExecStart=$own/back.sh failed
X
  put "$drop" <<X
# written by Avela
[Unit]
StartLimitIntervalSec=300
StartLimitBurst=3
OnFailure=${back##*/}
[Service]
# the graphics card may come later than this, as in plasmalogin.service
ExecStartPre=-udevadm settle --timeout=10
X
  put "$conf" <<X
# written by Avela; the one from before is $own/config.toml.before
[terminal]
vt = 1

[default_session]
command = "$to/session/avela-login"
user = "greeter"
X
  # opens the password store of KDE along with the login, as the login screen from before did
  if [ -e "$R/usr/lib/security/pam_kwallet5.so" ] && ! grep -q pam_kwallet5 "$R$pam"; then
    { cat "$R$pam"; printf -- '-auth      optional     pam_kwallet5.so\n-session   optional     pam_kwallet5.so auto_start\n'; } | put "$pam"
  fi
  units daemon-reload; units enable --force greetd.service      # the very last step: until here the old login screen stays
}

# no step may keep the next one from happening: whatever is broken, there must be a login screen afterwards
off() {
  local before d; [ -e "$R$own/before" ] || [ -e "$R$drop" ] || { echo "Avela's login screen is not in use."; return 0; }
  before=$(cat "$R$own/before" 2>/dev/null) || before=lost
  [ ! -s "$R$own/config.toml.before" ] || cp -p "$R$own/config.toml.before" "$R$conf"
  [ ! -s "$R$own/pam.before" ] || cp -p "$R$own/pam.before" "$R$pam"
  rm -f "$R$drop" "$R$back"; rmdir "$R${drop%/*}" 2>/dev/null
  if [ "$before" != none ] && ! there "$before"; then      # removed in the meantime: any other one, else greetd with its own text login
    for d in plasmalogin sddm gdm lightdm ly cosmic-greeter lxdm greetd; do if there $d.service; then before=$d.service; break; fi; done
  fi
  units daemon-reload
  if [ "${1:-}" = now ]; then units stop greetd.service; fi      # it must not come up again in between
  if [ "$before" = none ]; then units disable greetd.service; else units enable --force "$before"; fi || { echo "The login screen from before could not be switched on: $before" >&2; return 1; }
  if [ "${1:-}" = now ]; then
    units reset-failed greetd.service; if [ "$before" = none ]; then units start --no-block getty@tty1.service; else units start --no-block "$before"; fi
    echo "Avela's login screen failed several times; the one from before is back: $before. The reason: journalctl -b -t avela-login"
  fi
  [ ! -d "$R$own" ] || rm -r -- "$R$own"
}

# systemd calls this for every failure (or, set up otherwise, only for the last one: then its own limit is reached)
failed() {
  local now t n=0 keep=''; now=$(date +%s)
  for t in $(cat "$R$own/failures" 2>/dev/null) $now; do if [ $((now - t)) -lt 300 ]; then keep="$keep $t"; n=$((n + 1)); fi; done
  echo $keep > "$R$own/failures"
  [ ! -e "$R$own/home/.black" ] || n=$((n + 1))      # it stayed black for half a minute: twice is enough
  if [ $n -ge 3 ] || [ ! -s "$R$own/failures" ] || [ "$(units show -p Result --value greetd.service)" = start-limit-hit ]; then off now
  else echo "Avela's login screen ended without a login ($n of 3)."; fi
}

# Step by step this is all: a folder where USER puts the picture and plasmalogin reads it, and one file that names it.
# plasmalogin opens it as its own user, long after it gave up being root; a missing or broken picture gives KDE's own.
picture() {
  if [ "$1" = off ]; then rm -f "$R$plasma"; rmdir "$R${plasma%/*}" 2>/dev/null; [ ! -d "$R$pics" ] || rm -r -- "$R$pics"; return 0; fi
  normal "$1"; there plasmalogin.service && id plasmalogin >/dev/null 2>&1 || die "The login screen of KDE (plasma-login-manager) is not installed."
  folder 750 "$1" plasmalogin $pics && mkdir -p "$R${plasma%/*}" || exit 1
  put "$plasma" <<X || die "The disk is full."
# written by Avela; without this file KDE's own picture is back
[Greeter]
WallpaperPluginId=org.kde.image

[Greeter][Wallpaper][org.kde.image][General]
Image=file://$pics/login.jpg
X
}

case ${1:-} in
  on) [ -n "${2:-}" ] || die "Which user? login.sh on USER"; on "${@:2}" ;;
  off) off ;;
  back) off now ;;
  failed) failed ;;
  picture) [ -n "${2:-}" ] || die "Whose? login.sh picture USER"; picture "$2" ;;
  *) sed -n '2,9p' "$0" | cut -c3-; exit 1 ;;
esac
