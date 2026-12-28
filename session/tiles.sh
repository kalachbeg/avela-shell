#!/bin/bash
# The windows arrange themselves: gives session/tiles.js to KWin, which runs it, or takes it away again.
#   tiles.sh halves|main [GAP]     how they lie, and the room between them in pixels, 0 to 40
#   tiles.sh still halves|main [GAP]   the same, unless KWin has it already: for a KWin that was started anew
#   tiles.sh off                   windows stay where they are and are free again
set -u
here=$(dirname "$(readlink -f "$0")"); name=avela-tiles run=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
kwin() { busctl --user --auto-start=no --timeout=5 call org.kde.KWin "$@" 2>/dev/null; }
exec 9>"$run/$name.lock"; flock 9
if [ "${1:-}" = still ]; then shift; [ "$(kwin /Scripting org.kde.kwin.Scripting isScriptLoaded s $name)" != "b true" ] || exit 0; fi
stop() { kwin /Scripting org.kde.kwin.Scripting unloadScript s $name >/dev/null; }
case ${1:-} in
  off) stop; rm -f "$run/$name.js" ;;
  halves|main)
    gap=${2:-10}; [[ $gap =~ ^[0-9]{1,2}$ ]] || exit 1
    stop
    # KWin reads its settings only now and then, so what was chosen goes into a copy
    sed "s/^const kind = \"halves\", gap = 10;/const kind = \"$1\", gap = $((10#$gap > 40 ? 40 : 10#$gap));/" "$here/tiles.js" > "$run/$name.js" || exit 1
    n=$(kwin /Scripting org.kde.kwin.Scripting loadScript ss "$run/$name.js" $name); n=${n#i }
    [[ $n =~ ^[0-9]+$ ]] && kwin "/Scripting/Script$n" org.kde.kwin.Script run >/dev/null || { echo "KWin did not take it." >&2; exit 1; } ;;
  *) sed -n '2,5p' "$0" | cut -c3-; exit 1 ;;
esac
