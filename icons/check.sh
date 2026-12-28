#!/bin/bash
# check.sh files... : icons that Qt draws differently from librsvg (a cut or an effect Qt leaves out). Silent when all is well.
set -euo pipefail
t=$(mktemp -d); trap 'rm -r "$t"' EXIT; i=0
cat > "$t/one.qml" <<'Q'
import QtQuick
import QtQuick.Window
Window {
    id: w; visible: true; width: 64 * n; height: 64
    readonly property var a: Qt.application.arguments.slice(Qt.application.arguments.indexOf("--") + 1)
    readonly property int n: a.length - 1
    Rectangle { id: r; width: 64 * w.n; height: 64; color: "#1f1f1a"; Row { Repeater { model: w.a.slice(1); Image { width: 64; height: 64; sourceSize: Qt.size(64, 64); source: "file://" + modelData } } } }
    Timer { interval: 500; running: true; onTriggered: r.grabToImage(p => { p.saveToFile(w.a[0]); Qt.quit() }) }
}
Q
grep -l "<clipPath" "$@" && { echo "clip paths: Qt leaves them out"; exit 1; }
files=(); for f in "$@"; do files+=("$(realpath "$f")"); done
for ((i = 0; i < ${#files[@]}; i += 40)); do
  part=("${files[@]:i:40}")
  QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software timeout 30 qml6 "$t/one.qml" -- "$t/qt.png" "${part[@]}" >/dev/null 2>&1
  for ((k = 0; k < ${#part[@]}; k++)); do
    rsvg-convert -w 64 -h 64 -b '#1f1f1a' "${part[k]}" -o "$t/r.png"
    e=$(LC_ALL=C.UTF-8 magick "$t/qt.png" -crop "64x64+$((k * 64))+0" +repage "$t/r.png" -metric RMSE -compare -format '%[distortion]' info:)
    awk -v e="$e" -v f="${part[k]}" 'BEGIN { if (e > .05) { printf "%.3f %s\n", e, f; exit 1 } }' || bad=1
  done
done
exit "${bad:-0}"
