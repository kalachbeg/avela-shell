#!/bin/bash
# Tone the logos of the programs on this computer to the matte look. They stay local: logos belong to their owners.
cd "$(dirname "$0")" || exit 1; O=~/.local/share/avela/icons/logos; mkdir -p $O; C=~/.local/share/icons/Conflux
one() { a=$1; O=$2; C=~/.local/share/icons/Conflux; f=
 for d in $C/apps/scalable $C/png/apps-256 $C/png/apps-128 $C/png/preferences-256 $C/png/preferences-128 $C/preferences/scalable /var/lib/flatpak/exports/share/icons/hicolor/{scalable,512x512,256x256,128x128}/apps /usr/share/icons/hicolor/{scalable,512x512,256x256,128x128,64x64,48x48}/apps ~/.local/share/icons/hicolor/{256x256,128x128,96x96,64x64,48x48,32x32}/apps /usr/share/pixmaps /usr/share/icons/breeze/apps/{64,48}; do
  for e in png svg; do [ -e "$d/$a.$e" ] && { f=$d/$a.$e; break 2; }; done; done
 # Conflux png renders win over its raw svg (some svg need filters)
 [ -e $C/png/apps-256/$a.png ] && f=$C/png/apps-256/$a.png
 [ -z "$f" ] && { echo "missing $a"; exit; }
 t=$O/.$a.png; case $f in *.svg) rsvg-convert -w 256 -h 256 -a "$f" -o $t;; *) magick "$f" -resize 256x256 $t;; esac
 magick $t -background none -gravity center -extent 256x256 \( +clone -alpha extract -write mpr:m +delete \) \
  -alpha off -modulate 101,96 +level 3%,97% \( -size 256x256 xc:'#a88560' \) -define compose:args=3 -compose blend -composite \
  \( -size 256x256 -define gradient:angle=90 gradient:'#ffffff'-'#e4e4e4' \) -compose multiply -composite mpr:m -alpha off -compose copyopacity -composite PNG32:$O/$a.png; rm -f $t; echo "$a <- $f"; }
export -f one; python3 -c "import apps;print('\n'.join(dict.fromkeys(apps.LOGOS+list(apps.A))))" | xargs -P 8 -n 1 bash -c 'one "$1" "$0"' $O
