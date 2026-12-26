#!/bin/bash
# How windows move while Avela's shell runs: open, close and full size by our own effect (session/kwin), minimise by KWin's magic lamp.
#   motion.sh on     notes what kwinrc says and changes it, for the running KWin too
#   motion.sh off    puts everything back as it was
set -u
here=$(dirname "$(readlink -f "$0")"); . "$here/../lib/common.sh" || exit 1
saved=$state/motion.tsv      # a list of its own: "avela shell off" takes back only this
link=$data/kwin/effects/avela_motion
off=(scale maximize fullscreen squash fade glide) on=(magiclamp avela_motion)      # KWin's own that would move the same windows; what we want

enabled() { [ "$(kreadconfig6 --file kwinrc --group Plugins --key "$1Enabled" --default "$2")" = true ]; }
by_default() { case $1 in scale|maximize|fullscreen|squash) echo true ;; *) echo false ;; esac; }
# no KWin, no harm: it reads the file at its next start
kwin() { [[ $(busctl --user --auto-start=no --timeout=3 call org.kde.KWin /Effects org.kde.kwin.Effects "$1" s "$2" 2>/dev/null) = *true* ]]; }
turn() { if kwin isEffectLoaded "$1"; then [ "$2" = true ] || kwin unloadEffect "$1"; else [ "$2" = false ] || kwin loadEffect "$1"; fi; }
# the running KWin does what the file says: first those that go, two must not move the same window
follow() {
  local e go
  if enabled avela_motion false && ! kwin isEffectLoaded avela_motion && ! kwin loadEffect avela_motion; then late=1; else late=0; fi
  for go in false true; do for e in "${off[@]}" "${on[@]}"; do
    [ $late = 0 ] || [ $e != avela_motion ] || continue
    if enabled "$e" "$(by_default "$e")"; then [ $go = false ] || turn "$e" true; else [ $go = true ] || turn "$e" false; fi
  done; done
  kwin reconfigureEffect magiclamp; return 0
}

[ $# = 1 ] && [[ $1 = on || $1 = off ]] || { sed -n '2,4p' "$0" | cut -c3-; exit 1; }
mkdir -p "$state"; exec 9>"$state/motion.lock"; flock 9
if [ "$1" = off ]; then
  [ -e "$saved" ] || exit 0
  restore_keys; rm -f "$saved"
  if [ -L "$link" ]; then rm -f "$link"; rmdir "${link%/*}" "$data/kwin" 2>/dev/null; fi
  follow; exit 0
fi
mkdir -p "${link%/*}"; ln -sfn "$here/kwin" "$link"
for e in "${off[@]}"; do ! enabled "$e" "$(by_default "$e")" || set_key kwinrc Plugins "${e}Enabled" false; done
for e in "${on[@]}"; do enabled "$e" false || set_key kwinrc Plugins "${e}Enabled" true; done
case $(kreadconfig6 --file kwinrc --group Effect-magiclamp --key AnimationDuration) in ''|420) set_key kwinrc Effect-magiclamp AnimationDuration 230 ;; esac      # 420 was ours before, and too slow
! kwin isEffectLoaded avela_motion || kwin unloadEffect avela_motion      # it may be an older one
follow
# KWin reads its list of effects only once in its first 20 seconds: right after a login ours comes a little later
for ((i = 0; i < 10 && late; i++)); do
  kwin isEffectLoaded magiclamp || break
  flock -u 9; sleep 2.5; flock 9; [ -e "$saved" ] || break; follow
done
