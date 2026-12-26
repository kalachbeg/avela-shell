# Shared by install.sh and uninstall.sh.
: "${HOME:?}"
data=$HOME/.local/share app=$HOME/.local/share/avela state=$HOME/.local/state/avela saved=$HOME/.local/state/avela/before.tsv
say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
note() { printf '  %s\n' "$*"; }
# root starts nothing that lies in your folder: it gets a copy that only root can change, and runs that.   by_root "PARTS TO COPY" PROGRAM ARGUMENTS...
by_root() {
  local d r=0 parts broken=; read -r -a parts <<< "$1"; shift
  trap 'broken=1' INT TERM      # the copy goes away first, also when this is broken off
  d=$("${root[@]}" mktemp -d "${R:-}/usr/share/avela-copy.XXXXXX") && [ -n "$d" ] || { trap - INT TERM; return 1; }
  tar -c "${parts[@]}" | "${root[@]}" tar -x --no-same-owner --no-same-permissions -C "$d" && "${root[@]}" "$d/$1" "${@:2}" || r=$?
  "${root[@]}" rm -r -- "${d:?}"; trap - INT TERM; [ -z "$broken" ] || exit 130
  return $r
}
everything="assets bin color desktop icons lib lockscreen session shell terminal"

# set_key FILE GROUP KEY VALUE : change a KDE setting and remember, once, what it was
set_key() {
  mkdir -p "$state"; touch "$saved"
  if ! grep -qF "$1"$'\t'"$2"$'\t'"$3"$'\t' "$saved"; then
    local v; v=$(kreadconfig6 --file "$1" --group "$2" --key "$3"); v=${v//\\/\\\\}; v=${v//$'\n'/\\n}; v=${v//$'\t'/\\t}      # one line per setting
    printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$v" >> "$saved"
  fi
  kwriteconfig6 --notify --file "$1" --group "$2" --key "$3" -- "$4"
}
restore_keys() {
  [ -e "$saved" ] || return 0
  while IFS= read -r line; do
    IFS=$'\x1f' read -r f g k v <<< "${line//$'\t'/$'\x1f'}"
    [ -n "$k" ] || continue
    if [ -n "$v" ]; then kwriteconfig6 --notify --file "$f" --group "$g" --key "$k" -- "$(printf '%b' "$v")"
    else kwriteconfig6 --notify --file "$f" --group "$g" --key "$k" --delete; fi
  done < "$saved"
}
saved_value() { awk -F'\t' -v f="$1" -v k="$2" '$1==f && $3==k {print $4; exit}' "$saved" 2>/dev/null; }
set_icons() { kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme "$1"; for g in 0 1 2 3 4 5; do dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:$g 2>/dev/null || true; done; }      # what plasma-changeicons does; its place is not the same everywhere
script() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
# the colours of GTK programs and of the text editors
forget_colours() {
  local v g f
  for v in 3 4; do
    g=$HOME/.config/gtk-$v.0; rm -f "$g/avela.css"
    if [ -f "$g/gtk.css" ]; then sed -i --follow-symlinks '/^@import url("avela.css");$/d' "$g/gtk.css"; [ -s "$g/gtk.css" ] || rm -f "$g/gtk.css"; fi
  done
  for f in kwriterc katerc; do
    if [ "$(kreadconfig6 --file $f --group "KTextEditor Renderer" --key "Color Theme")" = Avela ]; then for g in "Color Theme" "Auto Color Theme Selection"; do kwriteconfig6 --file $f --group "KTextEditor Renderer" --key "$g" --delete; done; fi
  done
  rm -f "$data/org.kde.syntax-highlighting/themes/avela.theme"; rmdir -p --ignore-fail-on-non-empty "$data/org.kde.syntax-highlighting/themes" 2>/dev/null || true
}
# what the colour engine writes for the first time is noted, so that it can be taken away again
note_new() {
  local f; [ ! -e "$state/new-files" ] || return 0; mkdir -p "$state"
  for f in gtk-3.0/noctalia.css gtk-4.0/noctalia.css fastfetch/config.jsonc btop/themes/avela.theme avela-color.json; do [ -e "$HOME/.config/$f" ] || echo "$f"; done > "$state/new-files"
}
forget_new() {
  local f btop=$HOME/.config/btop/btop.conf
  if [ -s "$state/fastfetch.last" ] && ! cmp -s "$state/fastfetch.last" "$HOME/.config/fastfetch/config.jsonc"; then sed -i '/^fastfetch/d' "$state/new-files" 2>/dev/null || true; fi      # yours by now
  while IFS= read -r f; do case $f in gtk-?.0/noctalia.css|fastfetch/config.jsonc|btop/themes/avela.theme|avela-color.json) rm -f "$HOME/.config/$f"; rmdir -p --ignore-fail-on-non-empty "$HOME/.config/${f%/*}" 2>/dev/null || true ;; esac; done < <(cat "$state/new-files" 2>/dev/null)
  if grep -qs '^color_theme = .*themes/avela\.theme"' "$btop"; then
    if [ "$(wc -l < "$btop")" -le 2 ]; then rm -f "$btop"; rmdir "${btop%/*}/themes" "${btop%/*}" 2>/dev/null || true      # just as the installer wrote it
    else sed -i --follow-symlinks 's/^color_theme = .*/color_theme = "Default"/' "$btop"; fi
  fi
}
# takes away what session/prepare and the colour engine gave this user, when Avela on Plasma is not installed
drop_look() {
  local f kde=$HOME/.config/kdeglobals
  if grep -qs $'^kdeglobals\tGeneral\tColorScheme\t$' "$saved" && [ -e "$kde" ]; then      # nobody had chosen colours
    python3 -I - "$kde" <<'P'
import re,sys,os
p=os.path.realpath(sys.argv[1]); t=open(p,encoding='utf-8').read(); n=re.sub(r'(?ms)^\[(Colors:[^\n]*|WM)\]\n.*?(?=^\[|\Z)','',t)
open(p+'.avela','w',encoding='utf-8').write(n); os.replace(p+'.avela',p)
P
  fi
  restore_keys
  if [ "$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null)" = "'Avela'" ]; then gsettings reset org.gnome.desktop.interface icon-theme || true; fi
  forget_colours; forget_names      # first, or the folders below are not empty yet
  forget_new
  if [ -L "$HOME/.icons/Avela-cursors" ]; then rm -f "$HOME/.icons/Avela-cursors"; rmdir "$HOME/.icons" 2>/dev/null || true; fi
  rm -rf "${data:?}/avela" "${data:?}/icons/Avela" "${data:?}/icons/Avela-cursors"
  if [ -e "$state/shortcuts.json" ]; then find "$state" -mindepth 1 -maxdepth 1 ! -name shortcuts.json -exec rm -rf {} +; else rm -rf "${HOME:?}/.local/state/avela"; fi      # the keys from before could not be given back yet
  rm -f "$data"/color-schemes/AvelaMat{,2}.colors "$data"/konsole/{AvelaMat.colorscheme,Avela.profile,avela-terminal} "$data"/icons/hicolor/scalable/apps/avela-{settings,start,start-dock,trash,trash-full}.svg
  for f in assets/wallpapers/*.jpg; do [ ! -e "$f" ] || rm -f "$data/wallpapers/${f##*/}"; done
  rm -f "$data"/wallpapers/avela-{dark,light}.png "$data"/wallpapers/avela-{night-forest,morning-path,rainy-greenhouse,neon-rain,storm,mountain-road,ruins,club}.jpg      # those of earlier versions
  forget_files
  (cd "$data" && rmdir -p --ignore-fail-on-non-empty flatpak/exports/share/applications 2>/dev/null) || true      # made for programs that never came
}
# KDE and GTK have written the names of our themes and keys into files of their own, and never take them out
forget_names() {
  local f k
  for f in "$HOME/.gtkrc-2.0" "$HOME"/.config/gtk-{3,4}.0/settings.ini "$HOME/.config/xsettingsd/xsettingsd.conf"; do
    [ ! -f "$f" ] || sed -i --follow-symlinks -E '/^(gtk-(icon|cursor)-theme-name|Net\/IconThemeName|Gtk\/CursorThemeName)[ =]+"?Avela(-cursors)?"?$/d' "$f"
  done
  if [ "$(gsettings get org.gnome.desktop.interface cursor-theme 2>/dev/null)" = "'Avela-cursors'" ]; then gsettings reset org.gnome.desktop.interface cursor-theme || true; fi
  f=$HOME/.config/kdedefaults/kdeglobals; [ ! -f "$f" ] || sed -i --follow-symlinks -E '/^(ColorScheme=AvelaMat2?|Theme=Avela)$/d' "$f"
  if [ -f "$HOME/.config/kscreenlockerrc" ]; then for k in Picture Sign Name Surface Clear Grain; do kwriteconfig6 --file kscreenlockerrc --group Greeter --group LnF --group General --key "avela$k" --delete; done; fi
  if ! python3 -I session/shortcuts.py forget >/dev/null 2>&1; then      # nobody looks after the keys just now
    for f in "$HOME/.config/kglobalshortcutsrc" "$HOME/.local/state/kglobalshortcutsstaterc"; do [ ! -f "$f" ] || sed -i --follow-symlinks '/^\[avela\]$/,/^\[/{/^\[avela\]$/d;/^\[/!d}' "$f"; done
  fi
}
# the entries that open our own kinds of files, and what the two lists of them are made into
forget_files() {
  local m=$data/mime n c=${XDG_CACHE_HOME:-$HOME/.cache}/avela/live
  rm -f "$c"/*.{mp4,no} "$c/lock"; rmdir "$c" "${c%/live}" 2>/dev/null || true      # the lighter copies of videos
  rm -f "$data"/applications/avela-{exe,look}.desktop "$m/packages/avela-look.xml"
  if [ -n "$(find "$data/applications" -name '*.desktop' -print -quit 2>/dev/null)" ]; then update-desktop-database -q "$data/applications" 2>/dev/null || true
  else rm -f "$data"/applications/{mimeinfo,intent}.cache; fi      # lists of nothing
  [ -d "$m" ] || return 0
  if [ -n "$(ls -A "$m/packages" 2>/dev/null)" ]; then update-mime-database "$m" 2>/dev/null || true; return 0; fi
  # no kinds of files of anybody else: only what update-mime-database made for ours is left
  rm -f "$m/application/x-avela-look.xml"; for n in XMLnamespaces aliases generic-icons globs globs2 icons magic mime.cache subclasses treemagic types version; do rm -f "$m/$n"; done
  rmdir "$m/packages" "$m/application" "$m" 2>/dev/null || true
}
