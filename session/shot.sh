#!/bin/bash
# shot.sh PICTURE AREA FOLDER SAVED OPEN EDIT FAILED   keeps a part of a screen picture (WxH+X+Y, or all of it), copies it and says so
set -u
from=$1 area=$2 name=$3 saved=$4 open=$5 edit=$6 failed=$7
dir=$(xdg-user-dir PICTURES 2>/dev/null); case $dir in "$HOME"/?*) ;; *) dir=$HOME/Pictures ;; esac
dir=$dir/$name; to=$dir/$(date +%Y-%m-%d_%H.%M.%S).png; n=1
while [ -e "$to" ]; do n=$((n+1)); to=$dir/$(date +%Y-%m-%d_%H.%M.%S)_$n.png; done
if mkdir -p "$dir" && if [ -n "$area" ]; then magick "$from" -crop "$area" +repage "$to"; else cp "$from" "$to"; fi; then rm -f "$from"
else rm -f "$from"; exec notify-send -a Avela -i dialog-error "$failed" "$dir"; fi
wl-copy --type image/png < "$to"
actions=(-A "folder=$open"); ! command -v satty >/dev/null || actions+=(-A "edit=$edit")
case $(notify-send -a Avela -i "$to" "${actions[@]}" -A "default=$open" "$saved" "${to##*/}") in
  edit) exec satty --filename "$to" --output-filename "$to" ;;
  folder) dbus-send --session --dest=org.freedesktop.FileManager1 --type=method_call /org/freedesktop/FileManager1 org.freedesktop.FileManager1.ShowItems "array:string:file://$(python3 -c 'import sys,urllib.parse as u;print(u.quote(sys.argv[1]).replace(",","%2C"))' "$to")" string:"" || xdg-open "$dir" ;;
  default) xdg-open "$to" ;;
esac
