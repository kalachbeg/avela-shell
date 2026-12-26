#!/bin/bash
# Builds the shaders of the moving wallpapers and of the glass (qsb comes with qt6-shadertools). Needed only after a change of the source.
# One without a .vert of its own goes with that of Qt, which knows the older versions.
cd "$(dirname "$(readlink -f "$0")")" && for f in *.vert *.frag; do v="100 es,120,150"; [ -e "${f%.*}.vert" ] && v="300 es,150"; "$(command -v qsb || echo /usr/lib/qt6/bin/qsb)" --glsl "$v" --hlsl 50 --msl 12 -O -o "$f.qsb" "$f" || exit 1; done
