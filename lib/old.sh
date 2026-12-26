#!/bin/bash
# The way back with one click, from the settings: the desktop from before Avela, and Avela again. uninstall.sh does the same with questions in the terminal.
#   old.sh back                 the old desktop; Avela stays installed and is one click away
#   old.sh on                   Avela again, as it was left
#   old.sh away [PACKAGE...]    the old desktop, and Avela is taken off the computer
#   old.sh start back|away ...  one of these in the background: it goes on when the window that asked is closed
#   old.sh window back|away     the window that asks first
#   old.sh from PROGRAM ...     runs one of our programs from a copy, because its own folder is about to go
# How far it is stands in ~/.cache/avela-old/now. Broken off by a logout or a power cut, it goes on at the next login.
set -uo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")" || exit 1
. lib/common.sh; . lib/words.sh; . lib/packages.sh
work=$HOME/.cache/avela-old; copy=$work/program again=$HOME/.config/autostart/avela-old.desktop entry=$data/applications/avela-on.desktop off=$state/off
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}; R=${AVELA_ROOT:-}
units=(avela-color.path avela-weather.service avela-sound@eq.service avela-sound@mic.service)
what=${1:-} first= folder= why= later= had=; shift || true

# ---- a copy of the program, outside of all that goes away
copied() {
  local d; [ "$PWD" != "$copy" ] || return 0
  mkdir -p "$work" || return 1; [ ! -d "$copy" ] || rm -r -- "$copy" < /dev/null || return 1
  mkdir -p "$copy/assets/wallpapers" && for d in uninstall.sh lib session bin color desktop shell terminal; do [ ! -e "$d" ] || cp -r "$d" "$copy/" || return 1; done
  for d in assets/wallpapers/*.jpg; do [ ! -e "$d" ] || : > "$copy/$d"; done      # only their names are asked for
  d=$PWD; [ "$d" != "$(readlink -f "$R/usr/share/avela")" ] || d=$R/usr/share/avela; echo "$d" > "$work/from"      # where Avela lies for good, also after an update
}
tidy() { cd / || return; if [ -e "$work/job" ]; then set -- "$copy"; else set -- "$work"; fi; [ ! -d "$1" ] || rm -r -- "$1" < /dev/null; }      # what did not come to its end stays noted
end() { now end done; rm -f "$again" "$work/job"; systemctl --user is-active -q avela-old-window.service || tidy; }      # else the window does it when it is closed
busy() { systemctl --user is-active -q avela-old.service; }
background() { systemd-run --user --quiet --collect --unit="$1" "--setenv=PATH=$PATH" ${R:+"--setenv=AVELA_ROOT=$R"} "${@:2}" 2>/dev/null || setsid -f "${@:2}" < /dev/null > /dev/null 2>&1; }

# ---- how far it is, for the window
now() { mkdir -p "$work"; printf '%s\n' "what=$what" "step=$1" "state=$2" "why=${why//$'\n'/ }" "later=$later" "first=$first" > "$work/now.new" && mv "$work/now.new" "$work/now"; }
fail() {      # with Avela still there nothing has been changed; later on the same button goes on where this ended
  why=$1; now "${2:-}" failed; rm -f "$again"; if [ "${2:-}" = panels ]; then rm -f "$work/job" "$off.new"; [ -s "$off" ] || rm -f "$off"; fi; echo "$why" >&2; tell_people "$(w "The old desktop could not be brought back completely" "Det gamle skrivebord kunne ikke hentes helt tilbage" "Eski masaüstü tam olarak geri getirilemedi")" "$why"; exit 1
}
tell_people() { ! systemctl --user is-active -q avela-old-window.service || return 0; [ -z "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] || timeout 5 notify-send -a Avela -i preferences-desktop -- "$1" "${2:-}" 2>/dev/null || true; }
# what is wanted and where the copies are, read again when it was broken off; only words that are known
note_job() { mkdir -p "$work" "${again%/*}"; printf '%s\n' "what=$what" "first=$first" "folder=$folder" "had=$had" "${packages[@]/#/package=}" > "$work/job.new" && mv "$work/job.new" "$work/job"
  printf '[Desktop Entry]\nType=Application\nName=Avela\nExec=%s go-on\nOnlyShowIn=KDE;\n' "$copy/lib/old.sh" > "$again"; }
read_job() {
  local k v; packages=(); while IFS='=' read -r k v; do case $k=$v in
    what=back|what=away) what=$v ;; had=plasma) had=$v ;; package=[A-Za-z0-9@_]*) [[ $v = *[!A-Za-z0-9@._+-]* ]] || packages+=("$v") ;;
    first="$HOME"/Avela-backup/20[0-9]*|folder="$HOME"/Avela-backup/20[0-9]*) [[ $v = */../* ]] || [ ! -d "$v" ] || printf -v "$k" %s "$v" ;;
  esac; done < "$work/job" && [ "$what" != go-on ]
}
resume() { local p=("${packages[@]}"); [ ! -e "$work/job" ] || read_job || true; what=$1 packages=("${p[@]}"); }      # it was begun before and did not come to its end

# somebody else is logged in to Avela
others() {
  local p; for p in /proc/[0-9]*; do
    if [ ! -O "$p" ] && tr '\0' '\n' < "$p/cmdline" 2>/dev/null | grep -qE '^/usr/share/avela(-versions/[^/]+)?/desktop/shell\.qml$'; then return 0; fi
  done; return 1
}
# ---- the steps; each of them looks what there is to do, so all of it can be started again
copy_now() {
  if [ -z "$folder" ]; then
    mkdir -p "$work"; folder=$(python3 -IB lib/before.py save "$1" 2> "$work/said") || { why=$(cat "$work/said"); return 1; }
    first=$(python3 -IB lib/before.py first)
  fi
  export AVELA_SAVED=$folder
}
login() { pgrep -o -u "$(id -u)" -x startplasma-way; }
# windows of ours, such as the settings, whose files go away or whose desktop does
close_ours() {
  local p; for p in $(pgrep -u "$(id -u)" -x 'quickshell|qs|qml6|qml'); do
    if tr '\0' '\n' < "/proc/$p/cmdline" 2>/dev/null | grep -qE "^(/usr/share/avela(-versions/[^/]+)?|$data/avela)/(desktop/(settings|exe)|shell/Settings)\.qml$"; then kill "$p" 2>/dev/null || true; fi
  done
}
plasmas_panels() {
  local f=$data/plasma/shells/avela.lock watch=; [ ! -L "$f" ] || rm -f "$f"      # the lock screen first: without this KDE shows its own
  ! systemctl --user is-active -q avela-color.path || watch=1; systemctl --user stop avela-color.path 2>/dev/null      # Plasma's panels would wake it, and it would paint over what comes back
  if [ "$(session/shell.sh status)" != off ] && ! session/shell.sh off && ! sure_of_panels; then session/shell.sh on; [ -z "$watch" ] || systemctl --user start avela-color.path; return 1; fi
  session/motion.sh off || true; session/glass.sh off || true
  [ ! -e "$state/apply.lock" ] || flock -w 60 "$state/apply.lock" true || true      # colours that are being painted end first
}
# there is always a panel at the end
sure_of_panels() {
  local n i u f=$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc; [ -n "$(login)" ] || return 0
  for i in 1 2 3; do
    systemctl --user is-active -q plasma-plasmashell || { systemctl --user reset-failed plasma-plasmashell 2>/dev/null; systemctl --user start plasma-plasmashell; }
    for ((u = 0; u < 60; u++)); do n=$(script 'print(panels().length)' 2>/dev/null) && [[ $n =~ ^[0-9]+$ ]] && break; n=; ! systemctl --user is-failed -q plasma-plasmashell || break; sleep .5; done
    [ -z "$n" ] || break
    if [ $i = 2 ] && [ -e "$f" ]; then mv "$f" "$f.does-not-start"; later+=" file"; fi      # Plasma does not come up with it and makes a new one; the copy has it too
    systemctl --user stop plasma-plasmashell
  done
  [ -n "$n" ] || { why=$(w "Plasma's panels do not start. This starts them by hand: systemctl --user start plasma-plasmashell" "Plasmas paneler starter ikke. Sådan startes de i hånden: systemctl --user start plasma-plasmashell" "Plasma'nın panelleri başlamıyor. Elle başlatmak için: systemctl --user start plasma-plasmashell"); return 1; }
  [ "$n" = 0 ] || return 0
  # a desktop with a bar of another kind: that one starts now
  while IFS=$'\t' read -r i _ _ u; do if [ "$i" = bar ] && systemctl --user start "$u" 2>/dev/null; then n=1; fi; done < <(python3 -IB lib/before.py look)
  [ "$n" != 0 ] || { script 'loadTemplate("org.kde.plasma.desktop.defaultPanel")' > /dev/null; later+=" panel"; }
}
# nothing was copied before Avela came: what the installer noted, and KDE's own look for the rest
from_notes() {
  local scheme icons theme cursor f=$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc
  scheme=$(saved_value kdeglobals ColorScheme); icons=$(saved_value kdeglobals Theme); theme=$(saved_value plasmarc name); cursor=$(saved_value kcminputrc cursorTheme)
  [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] || export QT_QPA_PLATFORM=offscreen
  if [[ $(kreadconfig6 --file kdeglobals --group General --key ColorScheme) = AvelaMat* ]]; then plasma-apply-colorscheme "${scheme:-BreezeLight}" > /dev/null; fi
  if [ "$(kreadconfig6 --file plasmarc --group Theme --key name)" = avela ]; then plasma-apply-desktoptheme "${theme:-default}" > /dev/null; fi
  if [[ $(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme) = Avela-cursors* ]]; then plasma-apply-cursortheme "${cursor:-breeze_cursors}" > /dev/null; fi
  restore_keys; icons=$(kreadconfig6 --file kdeglobals --group Icons --key Theme); [ "$icons" != Avela ] || icons=; set_icons "${icons:-breeze}"
  forget_colours; forget_names
  if grep -qs '^plugin=avela\.' "$f"; then
    [ -z "$(login)" ] || systemctl --user stop plasma-plasmashell
    if [ -e "$state/panels-before" ]; then cp "$state/panels-before" "$f"; else rm -f "$f"; fi
    [ -z "$(login)" ] || systemctl --user start plasma-plasmashell
  fi
  later+=" notes"; return 0
}
settings_back() { if [ -n "$first" ]; then python3 -IB lib/before.py back "$first" "$@" > "$work/said" 2>&1 || { why=$(cat "$work/said"); return 1; }; else from_notes; fi; }

# ---- the password: once, before anything is changed. What it is for waits until its turn
unpack='set -eu; umask 077; d=$(mktemp -d "${AVELA_RUN:-/run}/avela-setup.XXXXXXXX"); head -c "$2" > "$d/tar"; [ "$(sha256sum < "$d/tar")" = "$1  -" ] || exit 9
shift 2; tar -xf "$d/tar" -C "$d" --no-same-owner; umask 022; r=0; bash "$d/session/away.sh" "$@" || r=$?; rm -r -- "$d"; exit $r'
to= from= helper=
password() {
  local word=; command -v pkexec > /dev/null || { why=$(w "The window for the password is missing on this computer. In a terminal this does the same: uninstall.sh" "Vinduet til adgangskoden mangler på denne computer. I en terminal gør dette det samme: uninstall.sh" "Bu bilgisayarda parola penceresi yok. Terminalde bu aynısını yapar: uninstall.sh"); return 1; }
  tar -c --owner=0 --group=0 lib session > "$work/root.tar" || return 1
  trap '' PIPE; coproc ROOT { exec pkexec /usr/bin/bash -c "$unpack" avela "$(sha256sum < "$work/root.tar" | cut -d' ' -f1)" "$(stat -c %s "$work/root.tar")" "${packages[@]}" 2>> "$work/log"; }
  helper=$ROOT_PID; exec {to}>&"${ROOT[1]}" {from}<&"${ROOT[0]}"
  cat "$work/root.tar" >&"$to" 2>/dev/null; IFS= read -r word <&"$from" || true
  [ "$word" != ready ] || return 0
  exec {to}>&-; wait "$helper"; case $? in
    126|127) why=$(w "The password was not given, so nothing was changed." "Adgangskoden blev ikke givet, så intet er ændret." "Parola verilmedi, hiçbir şey değişmedi.") ;;
    *) why="$(w "The part that needs the password did not start, so nothing was changed." "Delen, der kræver adgangskoden, startede ikke, så intet er ændret." "Parola isteyen bölüm başlamadı, hiçbir şey değişmedi.") $(tail -n 1 "$work/log")" ;;
  esac; return 1
}
parts() {
  local l good=; [ -n "$helper" ] || return 0
  echo go >&"$to"; exec {to}>&-
  while IFS= read -r l <&"$from"; do case $l in stays\ *) later+=" stays:$(tr ' ' , <<< "${l#stays }")" ;; done) good=1 ;; esac; done
  [ -n "$good" ] || { why=$(tail -n 2 "$work/log"); return 1; }
}

# ---- the three
back() {
  local u l=(); now copy working
  if [ -e "$off" ]; then if [ ! -e "$work/job" ]; then end; return 0; fi
  elif [ -z "$folder" ]; then
    copy_now switch || fail "$why" copy
    [ "$(session/shell.sh status)" = off ] || l+=(shell); [ ! -e "$HOME/.config/avela/keep-shell" ] || l+=(keep); [ ! -e "$state/shortcuts.json" ] || l+=(windows); [ "$(session/lock-screen status)" = off ] || l+=(lock)
    for u in "${units[@]}"; do ! systemctl --user is-enabled -q "$u" 2>/dev/null || l+=("$u"); done
    printf '%s\n' "$folder" "${l[@]}" > "$off.new"; note_job
  fi
  export AVELA_SAVED=$folder
  now panels working; close_ours; plasmas_panels || fail "$(w "Plasma's panels did not come. Avela is still there." "Plasmas paneler kom ikke. Avela er der stadig." "Plasma'nın panelleri gelmedi. Avela hâlâ yerinde.")" panels
  systemctl --user disable --now "${units[@]}" 2>/dev/null; session/lock-screen off
  [ ! -e "$state/shortcuts.json" ] || python3 -I session/shortcuts.py linux > /dev/null 2>&1 || later+=" keys"
  python3 -I session/shortcuts.py forget > /dev/null 2>&1 || true
  [ ! -e "$off.new" ] || mv "$off.new" "$off"      # from here on a login no longer starts Avela
  now settings working; settings_back stay || fail "$why" settings
  mkdir -p "${entry%/*}"; printf '[Desktop Entry]\nType=Application\nName=Avela\nComment=Switches Avela on again\nComment[da]=Slår Avela til igen\nComment[tr]=Avela'"'"'yı yeniden açar\nExec="%s/lib/old.sh" on\nIcon=avela-start\nCategories=System;Settings;\n' "$(cat "$work/from")" > "$entry"
  kbuildsycoca6 > /dev/null 2>&1 || true
  now panels2 working; sure_of_panels || fail "$why" panels2
  tell_people "$(w "Your old desktop is back" "Dit gamle skrivebord er tilbage" "Eski masaüstün geri geldi")" "$(w "Avela is in the start menu and switches on again with one click." "Avela ligger i startmenuen og slås til igen med ét klik." "Avela başlat menüsünde, tek tıkla yeniden açılır.")"
  end
}
on() {
  local to l=() u; [ -e "$off" ] || { echo "$(w "Avela is not switched off." "Avela er ikke slået fra." "Avela kapalı değil.")"; return 0; }
  mapfile -t l < "$off"; to=${l[0]}; case $to in "$HOME"/Avela-backup/20[0-9]*) ;; *) to= ;; esac
  # what is here now is what the button goes back to the next time; half of it, after a power cut, is not
  if [ -s "$state/on" ]; then AVELA_SAVED=$(cat "$state/on"); export AVELA_SAVED; else folder=; copy_now switch && echo "$folder" > "$state/on"; fi || { echo "$why" >&2; tell_people "$(w "Avela stays off" "Avela forbliver slået fra" "Avela kapalı kalıyor")" "$why"; return 1; }
  if [ -n "$to" ] && [ -d "$to" ]; then python3 -IB lib/before.py back "$to" > /dev/null || take_look; else take_look; fi      # somebody has deleted the copy: at least colours, icons and pointers
  session/motion.sh off || true; session/glass.sh off || true      # the copy is from a running shell
  rm -f "$off" "$state/on" "$entry"; kbuildsycoca6 > /dev/null 2>&1 || true
  for u in "${l[@]:1}"; do case " ${units[*]} " in *" $u "*) systemctl --user enable --now "$u" 2>/dev/null ;; esac; done
  [[ " ${l[*]} " != *" lock "* ]] || session/lock-screen on
  [[ " ${l[*]} " != *" windows "* ]] || python3 -I session/shortcuts.py windows > /dev/null 2>&1 || true
  if [[ " ${l[*]} " = *" shell "* ]]; then
    u=(); [[ " ${l[*]} " != *" keep "* ]] || u=(--keep)
    session/lock-screen link 2>/dev/null || true
    if [ -n "$(login)" ] && ! session/shell.sh on "${u[@]}"; then sure_of_panels; tell_people "$(w "Avela did not start, Plasma's panels are back" "Avela startede ikke, Plasmas paneler er tilbage" "Avela başlamadı, Plasma'nın panelleri geri geldi")"; return 1; fi
    if [ -n "$(login)" ] && ! tr '\0' '\n' < "/proc/$(login)/environ" 2>/dev/null | grep -q '^AVELA_DIR='; then tell_people "$(w "Avela is on" "Avela er slået til" "Avela açıldı")" "$(w "To have it after the next login too, choose \"Avela\" on the login screen." "Vælg \"Avela\" på loginskærmen, så er den der også efter næste login." "Sonraki girişten sonra da olsun diye giriş ekranında \"Avela\"yı seç.")"; fi
  else sure_of_panels; fi
}
away() {
  local p list=(); now copy working
  # with the old desktop back already, the newest copy from before Avela is the one made now, so it stays as it is
  if [ -z "$folder" ]; then ! others || fail "$(w "Somebody else on this computer is using Avela right now. When they have logged out, try again." "En anden på denne computer bruger Avela lige nu. Prøv igen, når vedkommende har logget ud." "Bu bilgisayarda başka biri şu an Avela'yı kullanıyor. O çıkış yapınca yeniden dene.")" copy; fi
  copy_now remove || fail "$why" copy
  [ ! -e "$state/installed" ] || had=plasma
  for p in "${packages[@]}"; do if [ -n "$tool" ]; then [ -n "$(lacking "$p")" ]; else ! pacman -Qq -- "$p" > /dev/null 2>&1; fi || list+=("$p"); done; packages=("${list[@]}")
  if [ -n "$(session/system.sh left)" ] || [ -e "$R/etc/plasmalogin.conf.d/avela.conf" ] || [ ${#packages[@]} -gt 0 ]; then
    now password working; if ! password; then now password refused; rm -f "$again"; exit 1; fi
  fi
  note_job; mkdir -p "$state"; [ -e "$off" ] || : > "$off"
  now panels working; close_ours; plasmas_panels || fail "$(w "Plasma's panels did not come. Avela is still there." "Plasmas paneler kom ikke. Avela er der stadig." "Plasma'nın panelleri gelmedi. Avela hâlâ yerinde.")" panels
  sure_of_panels || fail "$why" panels
  now settings working; settings_back || fail "$why" settings
  now parts working; parts || fail "$(w "The parts of Avela in the system could not be removed:" "Avelas dele i systemet kunne ikke fjernes:" "Avela'nın sistemdeki parçaları kaldırılamadı:") $why" parts
  packages=(); note_job
  now files working
  if [ -n "$had" ]; then ./uninstall.sh --plasma >> "$work/log" 2>&1 || fail "$(tail -n 2 "$work/log")" files; fi
  ./uninstall.sh --session --yes >> "$work/log" 2>&1 || fail "$(tail -n 2 "$work/log")" files
  [ -z "$first" ] || settings_back || fail "$why" files      # whatever the uninstaller has touched
  python3 -IB lib/before.py forget "$folder" >> "$work/log" 2>&1 || true
  rm -f "$entry" "$off" "$off.new" "$state/on"; rmdir "$state" 2>/dev/null; kbuildsycoca6 > /dev/null 2>&1 || true
  now panels2 working; sure_of_panels || fail "$why" panels2
  tell_people "$(w "Avela is removed" "Avela er fjernet" "Avela kaldırıldı")" "$(w "Your old desktop is back. The copies of your settings are in" "Dit gamle skrivebord er tilbage. Kopierne af dine indstillinger er i" "Eski masaüstün geri geldi. Ayarlarının kopyaları şurada:") $HOME/Avela-backup"
  end
}

packages=()
case $what in
  start) case ${1:-} in back|away) if busy; then exit 0; fi; copied || exit 1; what=$1; now copy working; background avela-old.service "$copy/lib/old.sh" "$@" ;; *) exit 1 ;; esac ;;
  back) copied && cd "$copy" && resume back && back ;;
  away) packages=("$@"); for a in "$@"; do [[ $a = [A-Za-z0-9@_]* && $a != *[!A-Za-z0-9@._+-]* ]] || exit 1; done; copied && cd "$copy" && resume away && away ;;
  on) on; r=$?; tidy; exit $r ;;
  go-on) if ! read_job; then rm -f "$again"; exit 0; fi
    for ((i = 0; i < 60; i++)); do [ -z "$(login)" ] || systemctl --user is-active -q plasma-plasmashell || systemctl --user is-active -q avela-shell || { sleep .5; continue; }; break; done; "$what" ;;
  window) [[ ${1:-} = back || ${1:-} = away ]] || exit 1
    if busy || systemctl --user is-active -q avela-old-window.service; then exit 0; fi
    copied || exit 1; rm -f "$work/now"; python3 -IB lib/old.py > "$work/facts" || exit 1
    command -v quickshell > /dev/null || { background avela-old-window.service python3 -I "$copy/session/terminal.py" run "$copy/lib/old.sh" ask "$1"; exit; }
    background avela-old-window.service env "AVELA_DIR=$copy" "AVELA_OLD=$1" quickshell -n -p "$copy/desktop/old.qml" ;;
  # the same in a terminal, where Quickshell is not there to draw the window
  ask) if [ "${1:-}" = away ]; then ./uninstall.sh; else
      title "$(w "Back to my old desktop" "Tilbage til mit gamle skrivebord" "Eski masaüstüme dön")"; echo
      tell "$(w "Colours, icons, pointers, panels, wallpaper and terminal become as they were before Avela. You stay logged in. Avela stays installed: \"Avela\" in the start menu brings it back, with your settings." "Farver, ikoner, musemarkører, paneler, baggrund og terminal bliver, som de var før Avela. Du forbliver logget ind. Avela bliver på computeren: \"Avela\" i startmenuen henter den tilbage med dine indstillinger." "Renkler, simgeler, imleçler, paneller, duvar kâğıdı ve terminal Avela'dan önceki hâline döner. Oturumun açık kalır. Avela kurulu kalır: başlat menüsündeki \"Avela\" onu ayarlarınla geri getirir.")"; echo
      if sure "$(w "Go back now?" "Gå tilbage nu?" "Şimdi dönülsün mü?")"; then echo; if (what=back; resume back; back) > /dev/null; then tell "$(w "Your old desktop is back" "Dit gamle skrivebord er tilbage" "Eski masaüstün geri geldi")." "  $good " "$green"; else tell "$(sed -n 's/^why=//p' "$work/now" 2>/dev/null)" "  $bad " "$red"; fi; fi
    fi; echo; read -r -p "  $(w "Enter closes this window." "Enter lukker vinduet." "Enter pencereyi kapatır.") " < /dev/tty; background avela-old-tidy.service "$copy/lib/old.sh" tidy now ;;
  from) copied || exit 1; cd "$copy" || exit 1; "./$1" "${@:2}"; r=$?; busy || tidy; exit $r ;;
  tidy) if [ "${1:-}" = now ]; then busy || tidy; exit; else background avela-old-tidy.service "$copy/lib/old.sh" tidy now; fi ;;      # not from the window itself: its helpers end with it
  *) sed -n '2,9p' "$0" | cut -c3-; exit 1 ;;
esac
