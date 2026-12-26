#!/bin/bash
# Builds the shaders of the moving wallpapers, the snow, the rain and the glass (qsb comes with qt6-shadertools). Needed only after a change of the source.
# rim.frag has no .vert of its own: it goes with that of Qt, which knows the older versions.
cd "$(dirname "$(readlink -f "$0")")" && for f in *.vert *.frag ../fall/*.vert ../fall/*.frag; do v="300 es,150"; [ "$f" != rim.frag ] || v="100 es,120,150"; "$(command -v qsb || echo /usr/lib/qt6/bin/qsb)" --glsl "$v" --hlsl 50 --msl 12 -O -o "$f.qsb" "$f" || exit 1; done
