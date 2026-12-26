#!/bin/bash
# curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
#   ... | bash -s -- --session     Avela as a desktop of its own on the login screen (options go to install.sh)
# Downloads Avela to ~/.local/share/avela-source and runs the installer. Run it again to update.
set -euo pipefail
main() {
  local dir=$HOME/.local/share/avela-source
  if ! command -v git >/dev/null; then
    if command -v pacman >/dev/null; then sudo pacman -S --needed git < /dev/tty; elif command -v apt-get >/dev/null; then sudo apt-get install git < /dev/tty; elif command -v dnf >/dev/null; then sudo dnf install git < /dev/tty; elif command -v zypper >/dev/null; then sudo zypper install git < /dev/tty
    else echo "Install git first." >&2; exit 1; fi
  fi
  if [ -d "$dir/.git" ]; then git -C "$dir" pull --ff-only || { echo "The update failed. Move $dir to another place and run this again." >&2; exit 1; }; else git clone --depth 1 https://github.com/kalachbeg/avela-shell.git "$dir" || { echo "The download failed. If $dir exists, move it to another place and run this again." >&2; exit 1; }; fi
  "$dir/install.sh" "$@"
}
main "$@"      # inside a function, so a broken download never runs half a script
