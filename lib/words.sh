# What the guide says, in the language of the computer.   w "English" "Danish" "Turkish"
tongue=1; case ${LC_ALL:-${LC_MESSAGES:-${LANG:-}}} in ""|C|C.*|POSIX) ;; *) case ${LC_ALL:-${LANGUAGE:-${LC_MESSAGES:-$LANG}}} in da*) tongue=2 ;; tr*) tongue=3 ;; esac ;; esac
good=✓; if [ ${#good} != 1 ] && [[ ${LC_ALL:-${LC_CTYPE:-${LANG:-}}} = *[Uu][Tt][Ff]* ]]; then LANG=${LC_ALL:-$LANG}; unset LC_ALL; LC_CTYPE=C.UTF-8; fi      # a language that is not set up on this computer: letters are counted all the same
w() { printf '%s' "${!tongue}"; }
yes_no() { case $tongue in 2) echo J/n j/N ;; 3) echo E/h e/H ;; *) echo Y/n y/N ;; esac; }

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != dumb ]; then bold=$'\033[1m' dim=$'\033[2m' green=$'\033[32m' red=$'\033[31m' plain=$'\033[0m' live=1; else bold='' dim='' green='' red='' plain='' live=; fi
if [ ${#good} = 1 ]; then bad=✗ dot=•; else good=+ bad=x dot=-; fi
wide=$(tput cols 2>/dev/null || echo 80); [ "$wide" -le 78 ] || wide=78
# tell TEXT [FIRST LINE STARTS WITH] [COLOUR]: whole words, never cut at the edge
tell() {
  local first="${2-  }" line='' word more bare c -; set -f; bare=$first; for c in "$bold" "$green" "$plain"; do [ -z "$c" ] || bare=${bare//"$c"/}; done; more=$(printf '%*s' ${#bare} '')      # colours take no room
  for word in $1; do if [ -n "$line" ] && [ $((${#bare} + ${#line} + 1 + ${#word})) -gt "$wide" ]; then printf '%s%s%s%s\n' "$first" "${3-}" "$line" "$plain"; first=$more line=$word; else line+=${line:+ }$word; fi; done
  printf '%s%s%s%s\n' "$first" "${3-}" "$line" "$plain"
}
title() { printf '\n  %s%s%s\n' "$bold" "$1" "$plain"; }
stop() { echo; tell "$1" "  "; [ -z "${2-}" ] || tell "$2" "  "; echo; exit 1; }
hear() { local r; read -r r < /dev/tty || { echo; exit 130; }; printf -v "$1" %s "${r,,}"; }
# sure QUESTION [no]: Enter takes the capital one
sure() {
  [ -z "${easy-}" ] || { [ "${2-}" != no ]; return; }      # the guide was asked to do as recommended
  local a k; read -r a k <<< "$(yes_no)"; [ "${2-}" != no ] || a=$k
  while :; do
    tell "$1 [$a]" "  "; printf '  > '; hear k
    case $k in "") [ "${2-}" != no ]; return ;; y*|j*|e*) return 0 ;; n*|h*|s*) return 1 ;; esac
    tell "$(w "Please type one of the two letters, or only press Enter." "Skriv et af de to bogstaver, eller tryk bare på Enter." "İki harften birini yaz ya da yalnızca Enter'a bas.")" "  " "$dim"
  done
}
# several ANSWER...: the numbers to keep go to $chosen, Enter takes all of them, 0 none
several() {
  local n=0 a ok; for a in "$@"; do n=$((n+1)); tell "$a" "  $n) "; done
  tell "$(w "Type the numbers with spaces between them. Enter keeps all of these, 0 none." "Skriv numrene med mellemrum. Enter beholder dem alle, 0 ingen." "Numaraları aralarına boşluk koyarak yaz. Enter hepsini, 0 hiçbirini tutar.")" "  " "$dim"
  while :; do
    printf '  > '; hear chosen; chosen=${chosen//,/ } ok=1
    case $chosen in "") chosen=$(seq -s ' ' $n); return ;; 0) chosen=; return ;; esac
    for a in $chosen; do [[ $a = [1-9] || $a = [1-9][0-9] ]] && [ "$a" -le $n ] || ok=; done
    [ -z "$ok" ] || return 0
    tell "$(w "Please type numbers from 1 to %d, such as 1 3, or only press Enter." "Skriv tal fra 1 til %d, for eksempel 1 3, eller tryk bare på Enter." "1 ile %d arasında sayılar yaz, örneğin 1 3, ya da yalnızca Enter'a bas." | sed "s/%d/$n/")" "  " "$dim"
  done
}
# pick DEFAULT ANSWER...: the number goes to $choice, 0 is "skip"
pick() {
  local d=$1 n=0 a; shift
  [ -z "${easy-}" ] || { choice=$d; return 0; }
  for a in "$@"; do n=$((n+1)); tell "${a%%|*}" "  $n) " "$bold"; [[ $a != *"|"* ]] || tell "${a#*|}" "     " "$dim"; done
  tell "$(w "Enter takes %d, s leaves this step out." "Enter vælger %d, s springer trinnet over." "Enter %d seçer, s bu adımı atlar." | sed "s/%d/$d/")" "  " "$dim"
  while :; do
    printf '  > '; hear choice
    case $choice in "") choice=$d; return ;; s*) choice=0; return ;; [1-9]) [ "$choice" -gt $n ] || return 0 ;; esac
    tell "$(w "Please type a number from 1 to %d, or only press Enter." "Skriv et tal fra 1 til %d, eller tryk bare på Enter." "1 ile %d arasında bir sayı yaz ya da yalnızca Enter'a bas." | sed "s/%d/$n/")" "  " "$dim"
  done
}
