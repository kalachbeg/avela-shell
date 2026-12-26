#!/bin/bash
# Builds the shaders of the moving wallpapers, the snow and the rain (qsb comes with qt6-shadertools). Needed only after a change of the source.
cd "$(dirname "$(readlink -f "$0")")" && for f in *.vert *.frag ../fall/*.vert ../fall/*.frag; do "$(command -v qsb || echo /usr/lib/qt6/bin/qsb)" --glsl "300 es,150" --hlsl 50 --msl 12 -O -o "$f.qsb" "$f" || exit 1; done
