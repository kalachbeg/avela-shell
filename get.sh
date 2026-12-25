#!/bin/bash
# curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
# Downloads Avela to ~/.local/share/avela-source and runs the installer. Run it again to update.
set -euo pipefail
main() {
  local dir=$HOME/.local/share/avela-source
  if ! command -v git >/dev/null; then
    if command -v pacman >/dev/null; then sudo pacman -S --needed git < /dev/tty; else echo "Install git first." >&2; exit 1; fi
  fi
  if [ -d "$dir/.git" ]; then git -C "$dir" pull --ff-only; else git clone --depth 1 https://github.com/kalachbeg/avela-shell.git "$dir"; fi
  "$dir/install.sh" "$@"
}
main "$@"      # inside a function, so a broken download never runs half a script
