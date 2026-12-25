# Shared by install.sh and uninstall.sh.
: "${HOME:?}"
data=$HOME/.local/share app=$HOME/.local/share/avela state=$HOME/.local/state/avela saved=$HOME/.local/state/avela/before.tsv
say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
note() { printf '  %s\n' "$*"; }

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
set_icons() { if [ -x /usr/lib/plasma-changeicons ]; then /usr/lib/plasma-changeicons "$1" || true; else kwriteconfig6 --notify --file kdeglobals --group Icons --key Theme "$1"; fi; }
script() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
