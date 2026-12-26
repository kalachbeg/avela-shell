#!/bin/bash
# Takes Avela off the whole computer, with one password for all of it: its session, its login screen, its parts that work as root and, if you ticked them, programs that came with it.
#   away.sh [PACKAGE...]
# lib/old.sh runs it as root, from a copy that only root can change. It says "ready" and changes nothing before it hears "go".
set -uo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")" || exit 1
R=${AVELA_ROOT:-}; [ -n "$R" ] || { [ "$(id -u)" = 0 ] || exit 1; export PATH=/usr/bin:/usr/sbin; }      # AVELA_ROOT: a folder instead of the computer, for tests
. lib/packages.sh

# exactly what was ticked, and only when nothing else needs it: never with force, and no others along with it
programs() {
  local ours=" ${on_plasma[*]} ${apps[*]} ${aur[*]} darkly ${on_its_own[*]} ${nice[*]} ${greeter[*]} " list=() p said again=1
  if [ -n "$tool" ]; then others "$@"; return; fi
  for p; do if [[ $ours = *" $p "* ]] && pacman -Qq -- "$p" >/dev/null 2>&1; then list+=("$p"); fi; done
  while [ $again = 1 ] && [ ${#list[@]} -gt 0 ]; do
    again=0; said=$(LC_ALL=C pacman -Rp --print-format %n -- "${list[@]}" 2>&1) && break
    while read -r p; do for i in "${!list[@]}"; do if [ "${list[i]}" = "$p" ]; then echo "stays $p"; unset "list[i]"; again=1; fi; done; done < <(sed -nE "s/.*removing ([^ ]+) breaks dependency .*/\1/p" <<< "$said" | sort -u)
    [ $again = 1 ] || { printf '%s\n' "$said" >&2; echo "stays ${list[*]}"; return 0; }
  done
  [ ${#list[@]} = 0 ] || pacman -R --noconfirm --noprogressbar -- "${list[@]}" >&2 || echo "stays ${list[*]}"
}

# the same outside Arch
others() {
  local p list=() stay; for p; do if [[ $ours = *" $p "* ]] && [ -z "$(lacking "$p")" ]; then list+=("$p"); fi; done
  while [ ${#list[@]} -gt 0 ]; do
    stay=$(held "${list[@]}"); [ -n "$stay" ] || break
    for p in $stay; do echo "stays $p"; done
    mapfile -t list < <(printf '%s\n' "${list[@]}" | grep -vxF -- "$stay")
  done
  [ ${#list[@]} -gt 0 ] || return 0
  case $tool in
    apt-get) DEBIAN_FRONTEND=noninteractive dpkg --remove -- "${list[@]}" ;;      # unlike apt it never takes others along
    *) rpm -e -- "${list[@]}" ;;
  esac < /dev/null >&2 || for p in "${list[@]}"; do [ -n "$(lacking "$p")" ] || echo "stays $p"; done
}

echo ready; read -r word && [ "$word" = go ] || exit 3
{ [ ! -e "$R/etc/plasmalogin.conf.d/avela.conf" ] || session/login.sh picture off; } >&2 || exit 1
session/system.sh remove >&2 || exit 1
[ $# = 0 ] || programs "$@"
echo done
