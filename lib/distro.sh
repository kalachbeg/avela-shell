# The packages Avela needs outside Arch, by their names there. lib/packages.sh ends with this file.
#   lacking NAMES     those that are not installed
#   fetch NAMES       installs them; what this system does not have is named and left out. With $yes = 1 without a question, and then nothing is removed for them
#   held NAMES        those of them that something else needs, so that they cannot go
tool=; for a in apt-get dnf zypper; do if [ -z "$tool" ] && ! command -v pacman >/dev/null && command -v $a >/dev/null; then tool=$a; fi; done
case $tool in
  apt-get)
    on_plasma=(python3 python3-gi pkexec imagemagick webp librsvg2-bin qml-qt6 qdbus-qt6 libkf6config-bin qml6-module-org-kde-layershell qml6-module-org-kde-kirigami qml6-module-org-kde-bluezqt qml6-module-org-kde-ksysguard
      qml6-module-org-kde-plasma-plasma5support qml6-module-qtquick-dialogs qml6-module-qtquick-effects qml6-module-qtquick-shapes qml6-module-qtmultimedia qt6-image-formats-plugins qt6-svg-plugins
      plasma-workspace plasma-desktop plasma-pa plasma-nm bluedevil powerdevil systemsettings kscreen ffmpeg)
    apps=(dolphin konsole kate ark gwenview okular kde-spectacle plasma-discover btop fastfetch fonts-jetbrains-mono)
    on_its_own=(quickshell kwin-wayland plasma-workspace plasma-desktop plasma-integration systemsettings kscreen powerdevil polkit-kde-agent-1 libpam-kwallet5 xdg-desktop-portal-kde xdg-desktop-portal-gtk
      python3 python3-gi pkexec imagemagick webp librsvg2-bin x11-apps qml-qt6 qdbus-qt6 libkf6config-bin qml6-module-org-kde-layershell qml6-module-org-kde-kirigami qml6-module-org-kde-pipewire qml6-module-org-kde-taskmanager
      qml6-module-qt-labs-folderlistmodel qml6-module-qtquick-dialogs qml6-module-qtquick-effects qml6-module-qtquick-shapes qml6-module-qtmultimedia qt6-image-formats-plugins qt6-svg-plugins qt6-wayland
      libnotify-bin kde-cli-tools libglib2.0-bin wl-clipboard xdg-utils procps pipewire pipewire-pulse wireplumber fonts-noto-core)
    nice=(network-manager plasma-nm bluez bluedevil upower power-profiles-daemon brightnessctl ddcutil bubblewrap kde-spectacle dolphin konsole kate ark gwenview) ;;
  dnf)
    on_plasma=(python3 python3-gobject ImageMagick libwebp-tools librsvg2-tools qt6-qtdeclarative-devel qt6-qttools kf6-kconfig kf6-kdbusaddons layer-shell-qt kf6-kirigami kf6-bluez-qt libksysguard plasma5support qt6-qtmultimedia
      qt6-qtimageformats qt6-qtsvg plasma-workspace plasma-desktop plasma-pa plasma-nm bluedevil powerdevil plasma-systemsettings kscreen)
    apps=(dolphin konsole kate ark gwenview okular spectacle plasma-discover btop fastfetch jetbrains-mono-fonts)
    on_its_own=(kwin plasma-workspace plasma-desktop plasma-integration plasma-systemsettings kscreen powerdevil polkit-kde pam-kwallet xdg-desktop-portal-kde xdg-desktop-portal-gtk kscreenlocker
      python3 python3-gobject ImageMagick libwebp-tools librsvg2-tools xcursorgen qt6-qtdeclarative-devel qt6-qttools kf6-kconfig kf6-kdbusaddons layer-shell-qt kf6-kirigami kpipewire qt6-qtmultimedia qt6-qtimageformats qt6-qtsvg qt6-qtwayland
      libnotify kde-cli-tools glib2 wl-clipboard xdg-utils procps-ng pipewire pipewire-pulseaudio wireplumber google-noto-sans-fonts)
    nice=(NetworkManager plasma-nm bluez bluedevil upower brightnessctl ddcutil bubblewrap spectacle dolphin konsole kate ark gwenview) ;;
  zypper)
    on_plasma=(python3 python3-gobject ImageMagick libwebp-tools rsvg-convert qt6-declarative-tools qt6-declarative-imports qt6-tools-qdbus kf6-kconfig kf6-kdbusaddons-tools pkexec layer-shell-qt6-imports kf6-kirigami-imports kf6-bluez-qt-imports libksysguard6-imports
      plasma5support6 qt6-multimedia-imports qt6-imageformats libQt6Svg6 plasma6-workspace plasma6-desktop plasma6-pa plasma6-nm bluedevil6 powerdevil6 systemsettings6 kscreen6)
    apps=(dolphin konsole kate ark gwenview okular spectacle discover6 btop fastfetch jetbrains-mono-fonts)
    on_its_own=(kwin6 plasma6-workspace plasma6-desktop plasma6-integration-plugin systemsettings6 kscreen6 powerdevil6 polkit-kde-agent-6 pam_kwallet6 xdg-desktop-portal-kde6 xdg-desktop-portal-gtk kscreenlocker6-imports
      python3 python3-gobject ImageMagick libwebp-tools rsvg-convert xcursorgen qt6-declarative-tools qt6-declarative-imports qt6-tools-qdbus kf6-kconfig kf6-kdbusaddons-tools pkexec layer-shell-qt6-imports kf6-kirigami-imports kpipewire6-imports qt6-multimedia-imports
      qt6-imageformats libQt6Svg6 qt6-wayland libnotify-tools kde-cli-tools6 glib2-tools wl-clipboard xdg-utils procps pipewire pipewire-pulseaudio wireplumber google-noto-sans-fonts)
    nice=(NetworkManager plasma6-nm bluez bluedevil6 upower brightnessctl ddcutil bubblewrap spectacle dolphin konsole kate ark gwenview) ;;
esac
# what lib/build.sh makes, and the same from others; Avela's login screen is only tried on Arch
if [ -n "$tool" ]; then aur=(avela-darkly avela-better-blur avela-quickshell darkly kwin-effects-better-blur-dx quickshell); greeter=(); fi

# a fresh Ubuntu renews itself in the background, and until that is through nobody else gets in: wait for it, up to a quarter of an hour
apt_() { sudo DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a apt-get -o DPkg::Lock::Timeout=900 -o Acquire::Retries=3 "$@"; }
renew() { local i; for ((i = 0; i < 90; i++)); do if sudo apt-get -o Acquire::Retries=3 update; then return 0; fi; sudo sh -c 'command -v fuser >/dev/null && fuser -s /var/lib/apt/lists/lock /var/lib/dpkg/lock-frontend /var/lib/dpkg/lock' || return 1; sleep 10; done; return 1; }

# a part of KDE that moved into another package, as in Ubuntu 26.10: what counts is that it is there
module() { [[ $1 = qml6-module-org-kde-* ]] && compgen -G "/usr/lib/*/qt6/qml/org/kde/${1#qml6-module-org-kde-}/qmldir" >/dev/null; }
lacking() {
  local p; for p in "$@"; do case $tool in
    apt-get) [ "$(dpkg-query -W -f '${db:Status-Status}' "$p" 2>/dev/null)" = installed ] || { [ "$p" = quickshell ] && command -v quickshell >/dev/null; } || module "$p" || echo "$p" ;;      # Avela's own package of it does as well
    *) rpm -q --whatprovides "$p" >/dev/null 2>&1 || echo "$p" ;;
  esac; done
}
offered() {
  local p; case $tool in
    apt-get) for p in "$@"; do [ -z "$(apt-cache show "$p" 2>/dev/null | sed -n '/^Version:/p')" ] || echo "$p"; done ;;      # read to the end: grep -q leaves early, and with pipefail a package in several versions then seems to be missing
    dnf) for p in "$@"; do [ -z "$(dnf -q repoquery --whatprovides "$p" 2>/dev/null)" ] || echo "$p"; done ;;
    zypper) for p in "$@"; do ! zypper -q search --match-exact --provides "$p" >/dev/null 2>&1 || echo "$p"; done ;;
  esac
}
fetch() {
  local there p none=() quiet=(); [ $yes = 0 ] || quiet=(-y)
  [ -n "${AVELA_SNAPSHOT:-}" ] || save_system "${new:-install}"
  if [ $tool = apt-get ]; then renew || true; [ $yes = 0 ] || quiet+=(--no-remove); fi
  [ $tool != zypper ] || sudo zypper --non-interactive refresh > /dev/null || true      # only root may renew its lists, and without them nothing seems to be there
  mapfile -t there < <(offered "$@"); for p in "$@"; do [[ " ${there[*]} " = *" $p "* ]] || none+=("$p"); done
  [ ${#none[@]} = 0 ] || note "Your system does not have these, so they are left out: ${none[*]}"
  [ ${#there[@]} -gt 0 ] || return 1
  if [ $tool = apt-get ]; then apt_ install "${quiet[@]}" "${there[@]}" < /dev/tty && return 0; else sudo $tool install "${quiet[@]}" "${there[@]}" < /dev/tty && return 0; fi
  [ $? = 100 ] && [ $tool = apt-get ] || return 1
  note "They do not go together at the moment, as happens in Debian testing and sid. One by one:"
  for p in "${there[@]}"; do apt_ install -y --no-remove "$p" < /dev/tty > /dev/null 2>&1 || none+=("$p"); done
  [ ${#none[@]} = 0 ] || { note "These could not be installed: ${none[*]}"; return 1; }
}
held() {
  local said p c all=" $* "; case $tool in
    apt-get) LC_ALL=C dpkg --no-act --remove -- "$@" 2>&1 | sed -nE 's/^dpkg: dependency problems prevent removal of ([^: ]+).*/\1/p' ;;
    *) said=$(LC_ALL=C rpm -e --test -- "$@" 2>&1) || while IFS= read -r c; do
        for p in $(rpm -q --qf '%{NAME}\n' --whatprovides "$c" 2>/dev/null); do [[ $all != *" $p "* ]] || echo "$p"; done
      done < <(sed -nE 's/^[[:space:]]*(.*) is needed by .*/\1/p' <<< "$said" | sed -E 's/ (<|>|=)+ .*//') ;;
  esac | sort -u
}
