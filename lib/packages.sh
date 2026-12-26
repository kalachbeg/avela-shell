# The packages of each part, by their names in Arch Linux. install.sh, lib/session.sh, lib/login.sh and the guide share this list.
# Avela on the Plasma you have: what it needs, then the programs that make a new system ready to use, then style and window blur from the AUR
on_plasma=(python python-gobject imagemagick libwebp librsvg qt6-declarative qt6-tools kconfig kpackage layer-shell-qt plasma-workspace plasma-pa plasma-nm bluedevil powerdevil libksysguard libkscreen systemsettings plasma-desktop plasma5support kscreen qt6-multimedia qt6-imageformats ffmpeg)
apps=(dolphin konsole kate ark gwenview okular spectacle discover btop fastfetch ttf-jetbrains-mono)
aur=(darkly-bin kwin-effects-better-blur-dx)
has_aur() { case $1 in darkly-bin) pacman -Qq darkly >/dev/null 2>&1 || pacman -Qq darkly-bin >/dev/null 2>&1 ;; *) pacman -Qq "$1" >/dev/null 2>&1 ;; esac; }
# Avela as a desktop of its own: what it needs, and what is useful with it
on_its_own=(quickshell plasma-workspace kwin layer-shell-qt plasma-desktop plasma-integration systemsettings kscreen powerdevil polkit-kde-agent kwallet kwallet-pam xdg-desktop-portal-kde xdg-desktop-portal-gtk
  python python-gobject imagemagick libwebp librsvg xorg-xcursorgen qt6-declarative qt6-svg qt6-wayland qt6-tools kconfig libnotify kde-cli-tools glib2 wl-clipboard xdg-utils procps-ng pipewire pipewire-pulse wireplumber noto-fonts)
nice=(networkmanager plasma-nm bluez bluedevil upower power-profiles-daemon brightnessctl ddcutil bubblewrap spectacle dolphin konsole kate ark gwenview)
# its login screen
greeter=(greetd kwin quickshell kirigami plasma-workspace qt6-svg python imagemagick librsvg noto-fonts)
. "$(dirname "${BASH_SOURCE[0]}")/distro.sh"      # outside Arch these packages have other names
