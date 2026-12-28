#!/bin/bash
# Firefox in Avela's colours, also when they change; a window that is open takes them at its next start.
#   firefox.sh on|glass [PROFILE]   the profile Firefox opens with, or this folder. glass: the blurred desktop shows through its bars and the new tab
#   firefox.sh off [PROFILE]   as it was; rules and settings of your own stay
#   firefox.sh status [PROFILE]
set -u
here=$(dirname "$(dirname "$(readlink -f "$0")")")
profile() {      # what Firefox itself wrote down for this installation, then its older way
  local r p; for r in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
    [ -f "$r/profiles.ini" ] || continue
    p=$(awk -F= '/^\[/{i=$0 ~ /^\[Install/} i && $1=="Default"{print $2; exit}' "$r/profiles.ini")
    [ -n "$p" ] || p=$(awk -F= '/^\[/{p=""} $1=="Path"{p=$2} $1=="Default" && $2=="1" && p!=""{print p; exit}' "$r/profiles.ini")
    case $p in '') ;; /*) echo "$p"; return ;; *) echo "$r/$p"; return ;; esac
  done
}
d=${2:-$(profile)}; [ -n "$d" ] && [ -f "$d/prefs.js" ] || { echo "No profile of Firefox was found. Open Firefox once first." >&2; exit 1; }
# KWin blurs behind the programs in this list, when that effect is there
blur() {
  local l n; l=$(kreadconfig6 --file kwinrc --group Effect-better-blur-dx --key WindowClasses); [ -n "$l" ] || return 0
  n=$(printf '%s\n' "$l" | grep -vxE 'firefox|org\.mozilla\.firefox'); [ "$1" = off ] || n+=$'\nfirefox\norg.mozilla.firefox'
  [ "$n" = "$l" ] || { kwriteconfig6 --file kwinrc --group Effect-better-blur-dx --key WindowClasses "$n"; busctl --user --auto-start=no --timeout=3 call org.kde.KWin /Effects org.kde.kwin.Effects reconfigureEffect s better_blur_dx >/dev/null 2>&1; }
}
settings() { [ ! -f "$d/user.js" ] || sed -i --follow-symlinks '/^\/\/ Avela: begin$/,/^\/\/ Avela: end$/d' "$d/user.js"; }
case ${1:-} in
  on|glass)
    mkdir -p "$d/chrome" && touch "$d/chrome/avela.css" || exit 1      # its being there tells the colour engine to write it
    if [ "$1" = glass ]; then touch "$d/chrome/avela-glass"; else rm -f "$d/chrome/avela-glass"; fi
    "$here/color/avela-color" again gtk; [ -s "$d/chrome/avela-pages.css" ] || { rm -f "$d/chrome/avela.css"; rmdir "$d/chrome" 2>/dev/null; echo "Avela could not write its colours." >&2; exit 1; }
    for f in userChrome.css:avela.css userContent.css:avela-pages.css; do
      w="@import url(\"${f#*:}\");" f=$d/chrome/${f%:*}
      grep -qxF "$w" "$f" 2>/dev/null || { t=$(cat "$f" 2>/dev/null; echo x); printf '%s\n%s' "$w" "${t%x}" > "$f"; }      # imports have to come first
    done
    # dark or light: pages follow the system from now on. Written once, so that what is chosen in Firefox's settings afterwards counts
    was=$(sed -n 's/^\/\/ Avela: pages were //p' "$d/user.js" 2>/dev/null); fresh=$was
    [ -n "$was" ] || was=$(sed -n 's/^user_pref("layout.css.prefers-color-scheme.content-override", \([0-9]\));$/\1/p' "$d/prefs.js")
    [ -n "$fresh" ] || pgrep -x firefox >/dev/null || sed -i 's/^\(user_pref("layout.css.prefers-color-scheme.content-override", \)[0-9]);$/\12);/' "$d/prefs.js"
    settings; { printf '// Avela: begin\n// Avela: pages were %s\nuser_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);\n' "${was:-2}"
      [ "$1" != glass ] || echo 'user_pref("browser.tabs.allow_transparent_browser", true);'
      echo '// Avela: end'; } >> "$d/user.js"
    [ "$1" = glass ] || pgrep -x firefox >/dev/null || sed -i '/"browser.tabs.allow_transparent_browser"/d' "$d/prefs.js"
    blur "$([ "$1" = glass ] && echo on || echo off)" ;;
  off)
    blur off
    was=$(sed -n 's/^\/\/ Avela: pages were //p' "$d/user.js" 2>/dev/null)
    settings; [ -s "$d/user.js" ] || rm -f "$d/user.js"
    for f in userChrome.css userContent.css; do [ ! -f "$d/chrome/$f" ] || sed -i --follow-symlinks '/^@import url("avela\(-pages\)\?\.css");$/d' "$d/chrome/$f"; [ -s "$d/chrome/$f" ] || rm -f "$d/chrome/$f"; done
    rm -f "$d/chrome/avela.css" "$d/chrome/avela-pages.css" "$d/chrome/avela-glass"; rmdir "$d/chrome" 2>/dev/null
    [ ! -f "$d/prefs.js" ] || pgrep -x firefox >/dev/null || sed -i '/"toolkit.legacyUserProfileCustomizations.stylesheets"/d; /"browser.tabs.allow_transparent_browser"/d; s/^\(user_pref("layout.css.prefers-color-scheme.content-override", \)[0-9]);$/\1'"${was:-2}"');/' "$d/prefs.js"; true ;;
  status) if [ -e "$d/chrome/avela.css" ]; then [ -e "$d/chrome/avela-glass" ] && echo glass || echo on; else echo off; fi ;;
  *) sed -n '2,5p' "$0" | cut -c3-; exit 1 ;;
esac
