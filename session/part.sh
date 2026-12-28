#!/bin/bash
# Puts one of the parts that work as root in place, or takes it away again, from the terminal. The settings have a button for the same.
#   part.sh add|drop updates|remove|charge|scroll
# Root starts nothing that lies in your folder: it gets a copy that only root can change, and runs the setup in there. sudo asks for your password.
set -euo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")"
. lib/common.sh
case ${2:-} in updates) d=session/root ;; remove|charge|scroll) d=session/$2 ;; *) d= ;; esac
case ${1:-} in add) how=() ;; drop) how=(--remove) ;; *) d= ;; esac
[ -n "$d" ] && [ $# = 2 ] || { sed -n 3p "$0" | cut -c5-; exit 2; }
R=${AVELA_ROOT:-}; if [ -n "$R" ]; then root=(env "DESTDIR=$R"); elif [ "$(id -u)" = 0 ]; then root=(env); else root=(sudo); fi      # AVELA_ROOT: a folder instead of the computer, for tests
by_root "$d" "$d/setup" "${how[@]}"
