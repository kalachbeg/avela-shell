#!/bin/bash
# Which shell draws the desktop: Avela or Plasma's own. The window manager and the open windows are not touched.
#   on [--keep] [--try SECONDS]   Avela now, in the running Plasma session; --keep: also after the next login, --try: goes back by itself
#   off                           Plasma's panels again (also from a text console)
#   status
# The other words are for systemd: mine, clear, wait, back, sweep. All files lie in the runtime folder and are gone after the next start.
set -u
run=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}; export XDG_RUNTIME_DIR=$run
self=$(readlink -f "$0"); dir=$(dirname "$(dirname "$self")")
mark=$run/avela/shell conf=${XDG_CONFIG_HOME:-$HOME/.config}; keep=$conf/avela/keep-shell
ctl() { systemctl --user "$@"; }
say() { printf '%s\n' "$@"; }
die() { printf '%s\n' "$*" >&2; exit 1; }

# the login is known by its first process and the moment that one started: every login has another, and none is left after a crash
born() { local s; s=$(cat "/proc/$1/stat" 2>/dev/null) || return 1; s=${s##*) }; set -- $s; [ $# -ge 20 ] && printf '%s' "${20}"; }
login() { pgrep -o -u "$(id -u)" -x startplasma-way; }
write_mark() { mkdir -p "$run/avela"; printf '%s %s %s\n' "$1" "$(born "$1")" "$2" > "$mark.new" && mv "$mark.new" "$mark"; [ "$2" != avela ] || printf '%s\n' "$dir" > "$run/avela/dir"; }
who() {      # avela, plasma, or nothing when this login has not decided
  local p s w; read -r p s w 2>/dev/null < "$mark" || return 0
  [[ $p =~ ^[0-9]+$ && -n $s ]] && [ "$(born "$p")" = "$s" ] && printf '%s' "$w"
}
mine() { case $(who) in avela) return 0 ;; plasma) return 1 ;; *) [ -e "$keep" ] ;; esac; }

# DIR: writes the units there. They ask at every start whose turn it is, and without Avela's files the answer is always Plasma.
units() {
  case $dir in *[\"\'\\\$\`%]*|*$'\n'*) die "Avela cannot start from a folder with such a name: $dir" ;; esac
  local d=$1 qs blur=1 v; qs=$(command -v quickshell) || die "quickshell is missing."
  # layers can ask for blur since KWin 6.7, see Material.qml
  v=$(QT_QPA_PLATFORM=offscreen timeout 5 kwin_wayland --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1); case $v in [0-5].*|6.[0-6]) blur=0 ;; esac
  mkdir -p "$d/plasma-core.target.wants" "$d/plasma-plasmashell.service.d" "$d/avela-weather.service.d" "$d/avela-color.service.d" "$d/plasma-kwin_wayland.service.d" || return 1
  # MALLOC_CONF: Quickshell keeps its memory with jemalloc. Small pages, few pools, and what is no longer used goes back after two seconds: a third less
  cat > "$d/avela-shell.service" <<U
# written by Avela
[Unit]
Description=Avela shell
After=plasma-ksmserver.service plasma-kwin_wayland.service
PartOf=graphical-session.target
StartLimitIntervalSec=60
StartLimitBurst=3
OnFailure=avela-shell-back.service
[Service]
Type=exec
Environment="AVELA_DIR=$dir" "AVELA_LIVE=${AVELA_LIVE:-}" AVELA_SHELL=1 QS_DISABLE_CRASH_HANDLER=1 MALLOC_CONF=thp:never,narenas:2,background_thread:true,dirty_decay_ms:2000,muzzy_decay_ms:0 AVELA_WAIT=${AVELA_WAIT:-20} AVELA_UNITS=1 AVELA_BLUR=$blur
ExecCondition="$self" mine
ExecStartPre="$self" clear
ExecStart=$qs -p "$dir/desktop/shell.qml"
ExecStartPost="$self" wait
ExecStopPost=-"$self" sweep
Restart=always
# direct: only the last failure counts as one and calls Plasma's panels
RestartMode=direct
RestartSec=100ms
TimeoutStartSec=60
TimeoutStopSec=5
# programs started from the dock live on when the shell stops; sweep ends its helpers
KillMode=process
# out of memory: only the program that took it is closed
OOMPolicy=continue
Slice=session.slice
U
  cat > "$d/avela-shell-back.service" <<U
# written by Avela
[Unit]
Description=Plasma's panels, because the Avela shell does not run
[Service]
Type=oneshot
ExecStart="$self" back
U
  local ask="ExecCondition=/bin/sh -c '[ ! -x \"\$\$0\" ] || ! \"\$\$0\" mine' \"$self\""
  printf '# written by Avela\n[Service]\n%s\n' "$ask" | tee "$d/plasma-plasmashell.service.d/avela.conf" "$d/avela-color.service.d/avela.conf" > "$d/avela-weather.service.d/avela.conf"      # our shell draws the weather itself and keeps the colours in step
  printf '[Unit]\n# asked without a program: at the login this one is stopped again so soon that the question above counts as failed\nConditionPathExists=!%s\n' "${keep//%/%%}" >> "$d/avela-weather.service.d/avela.conf"
  # KDE's lock screen with Avela's face; the name of the package is written anew at every start of the window manager, or not
  cat > "$d/plasma-kwin_wayland.service.d/avela.conf" <<U
# written by Avela
[Service]
ExecStartPre=-/bin/sh -c 'rm -f "%t/avela/kwin.env"; [ -x "\$\$0" ] && "\$\$0" mine && [ -d "%h/.local/share/plasma/shells/avela.lock/" ] && echo PLASMA_DEFAULT_SHELL=avela.lock > "%t/avela/kwin.env"' "$self"
EnvironmentFile=-%t/avela/kwin.env
U
  ln -sfn ../avela-shell.service "$d/plasma-core.target.wants/avela-shell.service"
}
no_units() {
  local d=$1; grep -qs '^# written by Avela' "$d/avela-shell.service" || return 0
  rm -f "$d/avela-shell.service" "$d/avela-shell-back.service" "$d/plasma-core.target.wants/avela-shell.service" "$d/plasma-plasmashell.service.d/avela.conf" "$d/avela-weather.service.d/avela.conf" "$d/avela-color.service.d/avela.conf" "$d/plasma-kwin_wayland.service.d/avela.conf"
  rmdir "$d/plasma-core.target.wants" "$d/plasma-plasmashell.service.d" "$d/avela-weather.service.d" "$d/avela-color.service.d" "$d/plasma-kwin_wayland.service.d" 2>/dev/null; return 0
}
stop_timer() { ctl stop avela-shell-try.timer 2>/dev/null; return 0; }

checks() {
  local f id
  ctl show-environment >/dev/null 2>&1 || die "The service manager of your login does not answer. Log in to Plasma first."
  id=$(login); [ -n "$id" ] && ctl is-active -q plasma-kwin_wayland.service || die "Plasma is not running here, so there is nothing to switch."
  for f in quickshell pgrep python3 magick; do command -v $f >/dev/null || die "$f is missing."; done
  for f in desktop/shell.qml desktop/Ui.qml desktop/TopBar.qml desktop/Dock.qml desktop/I18n.js desktop/settings.qml session/prepare color/avela-color icons/build.py; do [ -r "$dir/$f" ] || die "$dir/$f is missing."; done
  f=$(find "$dir/desktop" -xtype l | head -1); [ -z "$f" ] || die "$f points to nothing."
  sees || die "Avela's shell would not work here, so nothing was switched."
}
# a first run of Quickshell without anything to see: does it start here, and does KWin tell it about the windows?
sees() {
  local out w=${WAYLAND_DISPLAY:-}; [ -n "$w" ] || w=$(ctl show-environment | sed -n 's/^WAYLAND_DISPLAY=//p')
  out=$(WAYLAND_DISPLAY=$w QT_QPA_PLATFORM=wayland WAYLAND_DEBUG=1 timeout 10 quickshell -p "$dir/session/probe.qml" 2>&1) || { printf '%s\n' "$out" | grep -E 'ERROR|error' | grep -v '\[ *[0-9.]*\]' | head -3 >&2; return 1; }
  for w in zwlr_layer_shell_v1 org_kde_plasma_window_management; do [[ $out = *'"'$w'"'* ]] || { say "KWin does not offer $w." >&2; return 1; }; done
}

on() {
  local want=0 try='' id
  while [ $# -gt 0 ]; do case $1 in --keep) want=1 ;; --try) shift; try=${1:-60}; [[ $try =~ ^[0-9]+$ ]] || die "--try needs a number of seconds." ;; *) die "avela shell on [--keep] [--try SECONDS]" ;; esac; shift || break; done
  checks; id=$(login)
  AVELA_KEEP_LOOK=1 "$dir/session/prepare" || say "Not everything could be prepared, it goes on anyway."
  AVELA_WAIT=${AVELA_WAIT:-8} units "$run/systemd/user" || die "The units could not be written."
  if [ $want = 1 ]; then units "$conf/systemd/user" && mkdir -p "${keep%/*}" && : > "$keep"; fi
  stop_timer; ctl daemon-reload || die "The service manager could not read the new units."
  ctl reset-failed avela-shell.service avela-shell-back.service 2>/dev/null
  write_mark "$id" avela
  if [ -n "$try" ]; then systemd-run --user --quiet --collect --unit=avela-shell-try --on-active="$try" "$self" off || { off; die "The timer did not start, so nothing was switched."; }; fi
  ctl restart avela-shell.service 2>/dev/null
  if ctl is-active -q avela-shell.service && mine; then
    say "Avela is on.${try:+ Plasma comes back in $try seconds; to stay, run: avela shell on}" "Back to Plasma: avela shell off"; return 0
  fi
  back; die "Avela did not come up, Plasma's panels are back. Messages: journalctl --user -u avela-shell -b"
}

# plasmashell first gets its turn, then its names, then it starts
to_plasma() {
  local id; id=$(login); if [ -n "$id" ]; then write_mark "$id" plasma; else rm -f "$mark"; fi
  rm -f "$keep"; ctl stop avela-shell.service 2>/dev/null
  ctl reset-failed avela-shell.service plasma-plasmashell.service 2>/dev/null
  ctl start plasma-plasmashell.service; local r=$?
  if ctl is-enabled -q avela-weather.service 2>/dev/null; then ctl start --no-block avela-weather.service; fi
  if ctl is-active -q avela-color.path; then ctl start --no-block avela-color.service; fi      # the wallpaper is Plasma's again
  return $r
}
back() {
  if [ -z "$(login)" ]; then return 0; fi      # logged out meanwhile
  if ! mine && ctl is-active -q plasma-plasmashell.service; then return 0; fi
  to_plasma; command -v notify-send >/dev/null && timeout 5 notify-send -a Avela -i dialog-warning "Avela" "The Avela shell did not run, so Plasma's panels are back." 2>/dev/null; return 0
}
off() {
  stop_timer
  to_plasma || die "Plasma's panels did not start. Try: systemctl --user restart plasma-plasmashell"
  "$dir/session/motion.sh" off; "$dir/session/glass.sh" off; "$dir/session/tiles.sh" off      # after a crash of the whole computer nobody has done it
  no_units "$run/systemd/user"; no_units "$conf/systemd/user"; ctl daemon-reload
  say "Plasma's panels are back."
}

clear_way() {
  ctl stop avela-weather.service 2>/dev/null
  # its names (notifications, volume display, clipboard) are free when this returns
  if ctl is-active -q plasma-plasmashell.service; then ctl stop plasma-plasmashell.service; fi
  if pgrep -u "$(id -u)" -x plasmashell >/dev/null && [ -n "$(owner org.kde.plasmashell)" ]; then timeout 5 kquitapp6 plasmashell 2>/dev/null; fi      # one started by hand
  return 0
}
owner() { timeout 2 busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus GetConnectionUnixProcessID s "$1" 2>/dev/null | cut -d' ' -f2; }
# until the bar has been drawn. A shell that ends is started again by systemd; one that hangs is given up at once.
wait_bar() {
  "$dir/session/motion.sh" on </dev/null >/dev/null 2>&1 &      # how windows move; goes away again in sweep
  local i pid=${MAINPID:-0}
  for ((i = 0; i < ${AVELA_WAIT:-20} * 5; i++)); do
    [ "$pid" = 0 ] || kill -0 "$pid" 2>/dev/null || exit 1
    if [ "$(timeout 2 quickshell ipc -p "$dir/desktop/shell.qml" call ui shown 2>/dev/null)" = true ]; then
      timeout 2 busctl --user --auto-start=no call org.kde.KSplash /KSplash org.kde.KSplash setStage s desktop >/dev/null 2>&1      # Plasma's shell says this too, else the start picture stays
      i=$(owner org.freedesktop.Notifications); [ "$i" = "$pid" ] || say "Notifications are answered by another program (process ${i:-none})."
      return 0
    fi
    sleep .2
  done
  say "The bar did not appear."; ctl start --no-block avela-shell-back.service; exit 1
}
# the shell's helpers share its session id, programs it started have their own
sweep() {      # the main process is gone by now and systemd no longer tells its number, so "wait" has noted it
  "$dir/session/motion.sh" off </dev/null >/dev/null 2>&1; "$dir/session/glass.sh" off </dev/null >/dev/null 2>&1; "$dir/session/tiles.sh" off </dev/null >/dev/null 2>&1
  local s p; while IFS= read -r s; do case $s in */*|.*|"") ;; *) [ "$(readlink "$run/systemd/user/$s")" != /dev/null ] || rm -f "$run/systemd/user/$s" ;; esac; done < <(cat "$conf/avela/rest" 2>/dev/null)
  s=$(cat "$run/avela/pid" 2>/dev/null); [[ $s =~ ^[0-9]+$ ]] && [ "$s" -gt 1 ] || return 0
  : > "$run/avela/pid"
  for p in $(pgrep -s "$s"); do ! grep -qs '/avela-shell\.service$' "/proc/$p/cgroup" || kill "$p" 2>/dev/null; done; return 0
}

case ${1:-} in
  on) shift; on "$@" ;;
  off) off ;;
  status) if ctl is-active -q avela-shell.service; then say "on$([ ! -e "$keep" ] || echo ", also after the next login")"; elif mine; then say "starting or stopped"; else say off; fi ;;
  mine) mine; exit $(($? ? 1 : 0)) ;;
  clear) if [ -z "$(who)" ]; then id=$(login); [ -z "$id" ] || write_mark "$id" avela; fi; clear_way ;; wait) mkdir -p "$run/avela"; echo "${MAINPID:-}" > "$run/avela/pid"; wait_bar ;; back) back ;; sweep) sweep ;;
  units) units "$run/systemd/user" ;; login) write_mark "$2" avela ;;
  *) sed -n '2,5p' "$0" | cut -c3-; exit 1 ;;
esac
