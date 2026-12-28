# Shared by install.sh and uninstall.sh.
: "${HOME:?}"
data=$HOME/.local/share app=$HOME/.local/share/avela state=$HOME/.local/state/avela saved=$HOME/.local/state/avela/before.tsv
command -v qdbus6 >/dev/null || ! command -v qdbus-qt6 >/dev/null || qdbus6() { qdbus-qt6 "$@"; }      # its name in Fedora
say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
note() { printf '  %s\n' "$*"; }
# root starts nothing that lies in your folder: it gets a copy that only root can change, and runs that.   by_root "PARTS TO COPY" PROGRAM ARGUMENTS...
by_root() {
  local d r=0 parts broken=; read -r -a parts <<< "$1"; shift
  trap 'broken=1' INT TERM      # the copy goes away first, also when this is broken off
  d=$("${root[@]}" mktemp -d "${R:-}/usr/share/avela-copy.XXXXXX") && [ -n "$d" ] || { trap - INT TERM; return 1; }
  tar -c "${parts[@]}" | "${root[@]}" tar -x --no-same-owner --no-same-permissions -C "$d" && "${root[@]}" "$d/$1" "${@:2}" || r=$?
  "${root[@]}" rm -r -- "${d:?}" < /dev/null; trap - INT TERM; [ -z "$broken" ] || exit 130
  return $r
}
everything="assets bin color desktop icons lib lockscreen session shell terminal uninstall.sh"

# before the first change: a copy of all that may be changed (lib/before.py). Whoever calls this goes no further when it fails.   save_first install|update|remove
save_first() {
  [ -z "${AVELA_SAVED:-}" ] || [ ! -d "$AVELA_SAVED" ] || return 0      # the guide has done it
  command -v python3 >/dev/null || { echo "Python is missing. It is needed to keep a copy of your settings before anything is changed." >&2; return 1; }
  local d; d=$(python3 -IB lib/before.py save "$1") && [ -d "$d" ] || { echo "Nothing was changed." >&2; return 1; }
  export AVELA_SAVED=$d; say "Your settings are copied"; note "$d"
}
coming() { if [ -e "$state/installed" ] || [ -e "$state/prepared" ]; then echo update; else echo install; fi; }
# the program that makes snapshots of the whole system here, if there is one and it is set up
snapshots() {
  [ -z "${R:-}" ] || [ -n "${AVELA_SNAPSHOTS:-}" ] || return 0      # a folder instead of the computer: only when a test asks for it
  if command -v snapper >/dev/null && grep -qsE '^SNAPPER_CONFIGS="?[^" ]' "${R:-}"/etc/conf.d/snapper "${R:-}"/etc/sysconfig/snapper "${R:-}"/etc/default/snapper; then echo snapper
  elif command -v timeshift >/dev/null && grep -qsE '"backup_device_uuid" *: *"[^"]+"' "${R:-}"/etc/timeshift/timeshift.json "${R:-}"/etc/timeshift.json; then echo timeshift; fi
}
snapshot() {      # as root; "Before Avela" is how it is found again
  local c n name="Before Avela"; [ "$1" = install ] || name="Before the update of Avela"
  case $(snapshots) in
    snapper) c=$("${root[@]}" snapper --csvout list-configs | awk -F, '$2 == "/" { print $1; exit }') && [ -n "$c" ] || return 1
      n=$("${root[@]}" snapper -c "$c" create -t single -c number -u important=yes -d "$name" -p) && [ -n "$n" ] || return 1; name="$name, $n" ;;
    timeshift) "${root[@]}" timeshift --create --scripted --comments "$name" || return 1 ;;
    *) return 2 ;;
  esac
  echo "$name"; [ ! -w "${AVELA_SAVED:-}/READ-ME.txt" ] || sed -i "/^    lists /a\\    snapshot $name ($(snapshots))" "$AVELA_SAVED/READ-ME.txt"
}
save_system() {
  [ -z "${AVELA_SNAPSHOT:-}" ] || return 0; export AVELA_SNAPSHOT=1
  local r=0; say "A snapshot of the system"; snapshot "$1" || r=$?
  case $r in 0) ;; 2) note "This computer makes none (snapper or Timeshift). The copy of your settings is there." ;; *) note "It could not be made. The copy of your settings is there, so this goes on." ;; esac
}

# what people want to keep of their own, one word a line in ~/.config/avela/keep; the colour engine reads it too
words="colours icons pointers windows panels wallpaper gtk terminal"
kept() { grep -qsxF -- "$1" "$HOME/.config/avela/keep"; }
keep_only() {      # keep_only "WORDS" | all | none
  local a f=$HOME/.config/avela/keep list=${1//,/ }; case $list in all) list=$words ;; none) list= ;; esac
  for a in $list; do [[ " $words " = *" $a "* ]] || { echo "--keep knows: ${words// /, }, all, none" >&2; return 1; }; done
  if [ -n "$list" ]; then mkdir -p "${f%/*}"; printf '%s\n' $list > "$f"; else rm -f "$f"; rmdir "${f%/*}" 2>/dev/null || true; fi
}
# nobody was asked: what was made by hand stays (or, with "all", everything somebody chose)
keep_found() {
  local list; list=$(python3 -IB lib/before.py look | awk -F'\t' -v a="${1:-}" -v w=" $words " '($2 == 1 || a == "all") && index(w, " " $1 " ") { print $1 }' | sort -u | paste -sd' ')
  [ -n "$list" ] || return 0; keep_only "$list"; say "This is your own work, so it stays:"; note "$list"; note "To choose: run the installer in a terminal, or with --keep=none"
}
# colours, icons, pointers, windows: KDE's settings are turned to ours, except what is kept
take_look() {
  local scheme accent cursor plugins kv; [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] || local -x QT_QPA_PLATFORM=offscreen
  scheme=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)
  if ! kept colours && [[ $scheme != AvelaMat* ]]; then
    accent=$(kreadconfig6 --file kdeglobals --group General --key AccentColor); [ -z "$accent" ] || set_key kdeglobals General AccentColor "$accent"      # the colour engine removes it
    set_key kdeglobals General ColorScheme "$scheme"; plasma-apply-colorscheme AvelaMat >/dev/null || true
  fi
  kept icons || [ "$(kreadconfig6 --file kdeglobals --group Icons --key Theme)" = Avela ] || { set_key kdeglobals Icons Theme Avela; set_icons Avela; }
  cursor=$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme)
  if ! kept pointers && [ -e "$data/icons/Avela-cursors/index.theme" ] && [[ $cursor != Avela-cursors* ]]; then      # one of Avela's own, chosen before, stays
    set_key kcminputrc Mouse cursorTheme "$cursor"
    color/avela-pointer set Avela-cursors
  fi
  kept terminal || [ -n "$(kreadconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile)" ] || set_key konsolerc "Desktop Entry" DefaultProfile Avela.profile
  ! kept windows || return 0
  plugins=$(qt_plugins)
  if [ -e "$plugins/styles/darkly6.so" ]; then
    set_key kdeglobals KDE widgetStyle Darkly
    if [ -e "$plugins/org.kde.kdecoration3/org.kde.darkly.so" ]; then set_key kwinrc org.kde.kdecoration2 library org.kde.darkly; set_key kwinrc org.kde.kdecoration2 theme Darkly; fi
  fi
  if [ -e "$plugins/kwin/effects/plugins/better_blur_dx.so" ]; then
    if [ "$(kreadconfig6 --file kwinrc --group Plugins --key better_blur_dxEnabled)" != true ]; then
      set_key kwinrc Plugins blurEnabled false; set_key kwinrc Plugins better_blur_dxEnabled true
      for kv in BlurStrength=12 NoiseStrength=6 Saturation=120 CornerRadius=12 BlurDecorations=true BlurMatching=true; do set_key kwinrc Effect-better-blur-dx "${kv%%=*}" "${kv#*=}"; done
      set_key kwinrc Effect-better-blur-dx WindowClasses $'org.kde.konsole\nkonsole'
    fi
  else set_key kwinrc Plugins blurEnabled true; fi
  qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
}

# where Qt keeps its plugins; every distribution has its own place
qt_plugins() { local d; for d in /usr/lib/qt6/plugins /usr/lib64/qt6/plugins /usr/lib/*/qt6/plugins; do if [ -d "$d/platforms" ]; then echo "$d"; return; fi; done; echo /usr/lib/qt6/plugins; }
# the version of Plasma that is installed, as 6.8.4; nothing without Plasma
plasma_version() { QT_QPA_PLATFORM=offscreen kwin_wayland --version 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1; }
older() { [ "$1" != "$2" ] && [ "$(printf '%s\n' "$1" "$2" | sort -V | head -1)" = "$1" ]; }      # older 6.7.4 6.8
new_enough() {
  local v; v=$(plasma_version || true); [ -n "$v" ] && older "$v" 6.6 || return 0
  echo "Avela needs KDE Plasma 6.6 or newer. This computer has $v, so nothing was changed. A newer one comes with a newer version of $(. /etc/os-release; echo "${NAME:-your system}")." >&2; return 1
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
  local line f g k v; [ -e "$saved" ] || return 0
  while IFS= read -r line; do
    IFS=$'\x1f' read -r f g k v <<< "${line//$'\t'/$'\x1f'}"
    [ -n "$k" ] || continue
    if [ -n "$v" ]; then kwriteconfig6 --notify --file "$f" --group "$g" --key "$k" -- "$(printf '%b' "$v")"
    else kwriteconfig6 --notify --file "$f" --group "$g" --key "$k" --delete; fi
  done < "$saved"
}
saved_value() { awk -F'\t' -v f="$1" -v k="$2" '$1==f && $3==k {print $4; exit}' "$saved" 2>/dev/null || true; }      # nothing was noted: nothing was changed
# the file manager shows what is in a folder: Avela's own pictures stand inside it (color/folder-picture). $1: where Avela lies
folder_pictures() {
  local f=dolphinrc list new; [ -x "$1/color/folder-picture" ] && ! kept icons && [ "$(kreadconfig6 --file kdeglobals --group Icons --key Theme)" = Avela ] || return 0
  mkdir -p "$data/thumbnailers"; printf '[Thumbnailer Entry]\nExec="%s" %%i %%s %%o\nMimeType=inode/directory;\n' "$1/color/folder-picture" > "$data/thumbnailers/avela-folders.thumbnailer"
  grep -qs '^Plugins=' "$HOME/.config/dolphinrc" || f=kdeglobals
  list=$(kreadconfig6 --file $f --group PreviewSettings --key Plugins)
  if [ -z "$list" ]; then      # nobody has chosen: all of them but text, as KDE does it
    list=$({ for d in /usr/lib/qt6/plugins /usr/lib64/qt6/plugins "$(qmake6 -query QT_INSTALL_PLUGINS 2>/dev/null)"; do ls "$d"/kf6/thumbcreator/*.so 2>/dev/null; done; ls /usr/share/thumbnailers/*.thumbnailer 2>/dev/null; } | sed 's#.*/##; s#\.[^.]*$##' | grep -vx textthumbnail | sort -u | paste -sd,)
  fi
  case ,$list, in *,avela-folders,*|,,) return 0 ;; *,directorythumbnail,*) ;; *) return 0 ;; esac      # who wants no pictures on folders gets none
  new=,$list,; new=${new/,directorythumbnail,/,avela-folders,}; new=${new#,}; set_key $f PreviewSettings Plugins "${new%,}"
}
drop_folder_pictures() {
  local f v; rm -f "$data/thumbnailers/avela-folders.thumbnailer"; rmdir "$data/thumbnailers" 2>/dev/null || true
  for f in dolphinrc kdeglobals; do      # chosen again in the file manager since then
    [ ! -f "$HOME/.config/$f" ] || sed -i --follow-symlinks '/^Plugins=/s/\bavela-folders\b/directorythumbnail/' "$HOME/.config/$f"
  done
}
set_icons() { kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme "$1"; for g in 0 1 2 3 4 5; do dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:$g 2>/dev/null || true; done; }      # what plasma-changeicons does; its place is not the same everywhere
script() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
# Avela's own mouse pointers: the first one, and each of the others that was chosen once
drop_pointers() {
  local n
  for n in Avela-cursors Avela-cursors-{black,white,glass,lily,swirl,bee,butterfly,ladybird,paw,avocado,rocket,snow,plane}; do
    if [ -L "$HOME/.icons/$n" ]; then rm -f "$HOME/.icons/$n"; fi
    rm -rf "${data:?}/icons/$n"
  done
  rmdir "$HOME/.icons" 2>/dev/null || true
}
# the colours of GTK programs and of the text editors
forget_colours() {
  local v g f here; here=$(dirname "${BASH_SOURCE[0]}")/../session
  for v in 3 4; do
    g=$HOME/.config/gtk-$v.0; rm -f "$g/avela.css"
    if [ -f "$g/gtk.css" ]; then sed -i --follow-symlinks '/^@import url("avela.css");$/d' "$g/gtk.css"; [ -s "$g/gtk.css" ] || rm -f "$g/gtk.css"; fi
  done
  for f in kwriterc katerc; do
    if [ "$(kreadconfig6 --file $f --group "KTextEditor Renderer" --key "Color Theme")" = Avela ]; then for g in "Color Theme" "Auto Color Theme Selection"; do kwriteconfig6 --file $f --group "KTextEditor Renderer" --key "$g" --delete; done; fi
  done
  # the browsers; an open one keeps its colours until somebody closes it, its own files come back all the same
  for f in "$HOME"/.config/mozilla/firefox/*/chrome/avela.css "$HOME"/.mozilla/firefox/*/chrome/avela.css; do [ ! -e "$f" ] || "$here/firefox.sh" off "${f%/chrome/avela.css}" || true; done
  [ ! -e "$HOME/.config/net.imput.helium/avela" ] || "$here/helium.sh" off || true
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
  local f scheme kde=$HOME/.config/kdeglobals saved=$saved; [ ! -e "$state/off" ] || saved=/dev/null      # the old look is back already (lib/old.sh)
  if grep -qs $'^kdeglobals\tGeneral\tColorScheme\t$' "$saved" && [ -e "$kde" ]; then      # nobody had chosen colours
    python3 -I - "$kde" <<'P'
import re,sys,os
p=os.path.realpath(sys.argv[1]); t=open(p,encoding='utf-8').read(); n=re.sub(r'(?ms)^\[(Colors:[^\n]*|ColorEffects:[^\n]*|WM)\]\n.*?(?=^\[|\Z)','',t)
n=re.sub(r'(?m)^(ColorSchemeHash|contrast|frameContrast)=.*\n?','',n); n=re.sub(r'(?m)^\[(General|KDE)\]\n\s*(?=^\[|\Z)','',n)      # what a scheme brings along
open(p+'.avela','w',encoding='utf-8').write(n); os.replace(p+'.avela',p)
P
  fi
  scheme=$(saved_value kdeglobals ColorScheme); [ -z "$scheme" ] || QT_QPA_PLATFORM=offscreen plasma-apply-colorscheme "$scheme" >/dev/null 2>&1 || true      # its colours, too, not only its name
  restore_keys
  if [ "$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null)" = "'Avela'" ]; then gsettings reset org.gnome.desktop.interface icon-theme || true; fi
  forget_colours; forget_names      # first, or the folders below are not empty yet
  forget_new
  drop_pointers; drop_folder_pictures
  rm -rf "${data:?}/avela" "${data:?}/icons/Avela"
  if [ -e "$state/shortcuts.json" ]; then find "$state" -mindepth 1 -maxdepth 1 ! -name shortcuts.json -exec rm -rf {} +; else rm -rf "${HOME:?}/.local/state/avela"; fi      # the keys from before could not be given back yet
  rm -f "$data"/color-schemes/AvelaMat{,2}.colors "$data"/konsole/{AvelaMat.colorscheme,Avela.profile,avela-terminal} "$data"/icons/hicolor/scalable/apps/avela-{settings,start,start-dock,trash,trash-full}.svg
  for f in assets/wallpapers/*.jpg; do [ ! -e "$f" ] || rm -f "$data/wallpapers/${f##*/}"; done
  rm -f "$data"/wallpapers/avela-{dark,light}.png "$data"/wallpapers/avela-{night-forest,morning-path,rainy-greenhouse,neon-rain,storm,mountain-road,ruins,club}.jpg      # also when they came with an earlier version
  forget_files
  (cd "$data" && rmdir -p --ignore-fail-on-non-empty flatpak/exports/share/applications 2>/dev/null) || true      # made for programs that never came
}
# KDE and GTK have written the names of our themes and keys into files of their own, and never take them out
forget_names() {
  local f k
  for f in "$HOME/.gtkrc-2.0" "$HOME"/.config/gtk-{3,4}.0/settings.ini "$HOME/.config/xsettingsd/xsettingsd.conf"; do
    [ ! -f "$f" ] || sed -i --follow-symlinks -E '/^(gtk-(icon|cursor)-theme-name|Net\/IconThemeName|Gtk\/CursorThemeName)[ =]+"?Avela(-cursors(-[a-z]+)?)?"?$/d' "$f"
  done
  if [[ $(gsettings get org.gnome.desktop.interface cursor-theme 2>/dev/null) = "'Avela-cursors"* ]]; then gsettings reset org.gnome.desktop.interface cursor-theme || true; fi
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
  rm -f "$data"/applications/avela-{exe,look,on}.desktop "$m/packages/avela-look.xml"
  if [ -n "$(find "$data/applications" -name '*.desktop' -print -quit 2>/dev/null)" ]; then update-desktop-database -q "$data/applications" 2>/dev/null || true
  else rm -f "$data"/applications/{mimeinfo,intent}.cache; fi      # lists of nothing
  [ -d "$m" ] || return 0
  if [ -n "$(ls -A "$m/packages" 2>/dev/null)" ]; then update-mime-database "$m" 2>/dev/null || true; return 0; fi
  # no kinds of files of anybody else: only what update-mime-database made for ours is left
  rm -f "$m/application/x-avela-look.xml"; for n in XMLnamespaces aliases generic-icons globs globs2 icons magic mime.cache subclasses treemagic types version; do rm -f "$m/$n"; done
  rmdir "$m/packages" "$m/application" "$m" 2>/dev/null || true
}
