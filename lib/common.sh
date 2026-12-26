# Shared by install.sh and uninstall.sh.
: "${HOME:?}"
data=$HOME/.local/share app=$HOME/.local/share/avela state=$HOME/.local/state/avela saved=$HOME/.local/state/avela/before.tsv
command -v qdbus6 >/dev/null || ! command -v qdbus-qt6 >/dev/null || qdbus6() { qdbus-qt6 "$@"; }      # its name in Fedora
say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
note() { printf '  %s\n' "$*"; }
# root starts nothing that lies in your folder: it gets a copy that only root can change, and runs that.   by_root "PARTS TO COPY" PROGRAM ARGUMENTS...
by_root() {
  local d r=0 parts; read -r -a parts <<< "$1"; shift
  d=$("${root[@]}" mktemp -d "${R:-}/usr/share/avela-copy.XXXXXX") && [ -n "$d" ] || return 1
  tar -c "${parts[@]}" | "${root[@]}" tar -x --no-same-owner --no-same-permissions -C "$d" && "${root[@]}" "$d/$1" "${@:2}" || r=$?
  "${root[@]}" rm -r -- "${d:?}"; return $r
}
everything="assets bin color desktop icons lib lockscreen session shell terminal"

# where Qt keeps its plugins; every distribution has its own place
qt_plugins() { local d; for d in /usr/lib/qt6/plugins /usr/lib64/qt6/plugins /usr/lib/*/qt6/plugins; do if [ -d "$d/platforms" ]; then echo "$d"; return; fi; done; echo /usr/lib/qt6/plugins; }
# the version of Plasma that is installed, as 6.8.4; nothing without Plasma
plasma_version() { QT_QPA_PLATFORM=offscreen kwin_wayland --version 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1; }
older() { [ "$1" != "$2" ] && [ "$(printf '%s\n' "$1" "$2" | sort -V | head -1)" = "$1" ]; }      # older 6.7.4 6.8
new_enough() {
  local v; v=$(plasma_version || true); [ -n "$v" ] && older "$v" 6.7 || return 0
  echo "Avela needs KDE Plasma 6.7 or newer. This computer has $v, so nothing was changed. A newer one comes with a newer version of $(. /etc/os-release; echo "${NAME:-your system}")." >&2; return 1
}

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
# Avela's own mouse pointers: the first one, and each of the others that was chosen once
drop_pointers() {
  local n
  for n in Avela-cursors Avela-cursors-{black,white,glass,bee,butterfly,ladybird,paw,avocado,rocket,snow,plane}; do
    if [ -L "$HOME/.icons/$n" ]; then rm -f "$HOME/.icons/$n"; fi
    rm -rf "${data:?}/icons/$n"
  done
  rmdir "$HOME/.icons" 2>/dev/null || true
}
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
  if [ -s "$state/fastfetch.last" ] && ! cmp -s "$state/fastfetch.last" "$HOME/.config/fastfetch/config.jsonc"; then sed -i '/^fastfetch/d' "$state/new-files" 2>/dev/null || true; fi      # yours by now
  forget_colours      # first, or the folders below are not empty yet
  while IFS= read -r f; do case $f in gtk-?.0/noctalia.css|fastfetch/config.jsonc|btop/themes/avela.theme|avela-color.json) rm -f "$HOME/.config/$f"; rmdir -p --ignore-fail-on-non-empty "$HOME/.config/${f%/*}" 2>/dev/null || true ;; esac; done < <(cat "$state/new-files" 2>/dev/null)
  drop_pointers
  rm -rf "${data:?}/avela" "${data:?}/icons/Avela" "${HOME:?}/.local/state/avela"
  rm -f "$data"/color-schemes/AvelaMat{,2}.colors "$data"/konsole/{AvelaMat.colorscheme,Avela.profile,avela-terminal} "$data"/icons/hicolor/scalable/apps/avela-{settings,start,start-dock,trash,trash-full}.svg
  for f in assets/wallpapers/*.jpg; do [ ! -e "$f" ] || rm -f "$data/wallpapers/${f##*/}"; done
  rm -f "$data"/wallpapers/avela-{dark,light}.png "$data"/wallpapers/avela-{night-forest,morning-path,rainy-greenhouse,neon-rain,storm,mountain-road,ruins,club}.jpg      # those of earlier versions
  forget_files
  (cd "$data" && rmdir -p --ignore-fail-on-non-empty flatpak/exports/share/applications 2>/dev/null) || true      # made for programs that never came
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
