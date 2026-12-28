#!/bin/bash
# KDE's side of the glass while Avela's shell runs: how KWin blurs, and how much shows through windows and menus.
#   glass.sh on glass|clear|noisy|plain SHARE [STRENGTH]    SHARE: how much shows through, 0 to 40 per cent. plain: everything is solid
#   glass.sh off                                 puts everything back as it was
set -u
here=$(dirname "$(readlink -f "$0")"); . "$here/../lib/common.sh" || exit 1
saved=$state/glass.tsv      # a list of its own, as in motion.sh
plugins=$(qt_plugins) changed=0 kwin=0

kwin() { [[ $(busctl --user --auto-start=no --timeout=3 call org.kde.KWin /Effects org.kde.kwin.Effects "$1" s "$2" 2>/dev/null) = *true* ]]; }
enabled() { [ "$(kreadconfig6 --file kwinrc --group Plugins --key "$1Enabled" --default "$2")" = true ]; }
want() { [ "$(kreadconfig6 --file "$1" --group "$2" --key "$3")" = "$4" ] || { set_key "$@"; changed=1; [ "$1" != kwinrc ] || kwin=1; }; }
# the running programs do what the files say. While game mode rests the blur it only gets its new values, game.py brings it back
follow() {
  local e
  for e in blur better_blur_dx; do
    if ! enabled $e "$([ $e = blur ] && echo true || echo false)"; then ! kwin isEffectLoaded $e || kwin unloadEffect $e; fi
  done
  for e in blur better_blur_dx; do
    enabled $e "$([ $e = blur ] && echo true || echo false)" && [ ! -e "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/avela-game.json" ] || continue
    if kwin isEffectLoaded $e; then [ $kwin = 0 ] || busctl --user --auto-start=no --timeout=3 call org.kde.KWin /Effects org.kde.kwin.Effects reconfigureEffect s $e; else kwin loadEffect $e; fi
  done >/dev/null 2>&1
  [ $changed = 1 ] || return 0
  [ $kwin = 0 ] || busctl --user --auto-start=no --timeout=3 call org.kde.KWin /KWin org.kde.KWin reconfigure      # the title bars; the blur flickers with it, so not for the rest
  for e in Darkly Breeze; do busctl --user emit /${e}Style org.kde.$e.Style reparseConfiguration; done
} >/dev/null 2>&1

case "$#$1" in 1off|[234]on) ;; *) sed -n '2,4p' "$0" | cut -c3-; exit 1 ;; esac
mkdir -p "$state"; exec 9>"$state/glass.lock"; flock 9
if [ "$1" = off ]; then
  [ -e "$saved" ] || exit 0
  restore_keys; rm -f "$saved"; changed=1 kwin=1; follow; exit 0
fi

kind=$2 share=${3:-0}; [[ $share =~ ^[0-9]{1,2}$ ]] || exit 1
share=$((10#$share)); ((share = share > 40 ? 40 : share))
case $kind in      # strength, noise, colour in per cent
  glass) blur=(10 2 100) ;;
  clear) blur=(6 0 110) ;;
  noisy) blur=(10 8 100) ;;
  plain) blur=(10 2 100) share=0 ;;
  *) exit 1 ;;
esac
[[ ! ${4:-} =~ ^([1-9]|1[0-5])$ ]] || blur[0]=$4
# the better blur is used where it is installed and was chosen, else KWin's own; the note knows what it was before we turned both off
effect=blur group=Effect-blur
if [ -e $plugins/kwin/effects/plugins/better_blur_dx.so ] && { [ "$(saved_value kwinrc better_blur_dxEnabled)" = true ] || enabled better_blur_dx false; }; then effect=better_blur_dx group=Effect-better-blur-dx; fi
# also when everything is solid: the terminal may have a ground of its own, and one that is open keeps the ground it began with. Where nobody asks for blur it costs nothing
want kwinrc Plugins ${effect}Enabled true
want kwinrc $group BlurStrength ${blur[0]}; want kwinrc $group NoiseStrength ${blur[1]}; want kwinrc $group Saturation ${blur[2]}
if [ -e $plugins/styles/darkly6.so ]; then
  [ -n "$(kreadconfig6 --file darklyrc --group Common --key FloatingTitlebar)" ] || { want darklyrc Common FloatingTitlebar false; want darklyrc Style FloatingTitlebar false; }      # in one piece with the window
  # tabs: the chosen one in the main colour, no box behind them. Darkly's box has hard corners as soon as a tab is dragged
  if [ -z "$(kreadconfig6 --file darklyrc --group Style --key TabBGColor)$(kreadconfig6 --file darklyrc --group Style --key TabUseHighlightColor)" ]; then
    want darklyrc Style AdjustToDarkThemes true; want darklyrc Style TabBGColor 0,0,0,0; want darklyrc Style TabUseHighlightColor true
  fi
  for k in DolphinView DolphinSidebar ToolBar MenuBar TabBar Menu; do want darklyrc Style ${k}Opacity $((100 - share)); done
fi
if [ -e $plugins/org.kde.kdecoration3/org.kde.darkly.so ] && [ -z "$(kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key library)" ]; then      # unless others were chosen
  want kwinrc org.kde.kdecoration2 library org.kde.darkly; want kwinrc org.kde.kdecoration2 theme Darkly
fi
if [ -e $plugins/styles/breeze6.so ]; then want breezerc Style MenuOpacity $((100 - share)); fi
follow
# terminal and title bars are painted by the colour engine, which reads this note
[ "$kind $share" != "$(cat "$state/glass.look" 2>/dev/null)" ] || exit 0
echo "$kind $share" > "$state/glass.look"; "$here/../color/avela-color" again terminal scheme >/dev/null 2>&1 9>&- || rm -f "$state/glass.look"
