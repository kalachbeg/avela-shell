# What a distribution does not have: Darkly, Better Blur DX and Quickshell. Built as you, from one fixed release of the project itself, and handed
# to the package manager as avela-NAME, so that it goes away like any other package. Needs lib/common.sh and lib/distro.sh.
#   extras NAMES      asks, and gets those that are missing or were made for an older Plasma or Qt; says so when one cannot be had
recipe() {      # sets: from, at (the exact state of the release), v, like (the package of others it stands for), copr (who has it for Fedora), about, opts, deps
  case $1 in
    darkly) from=https://github.com/Bali10050/Darkly at=e5b0363d75bc2af4589cbc50e0a5b41cab526c50 v=0.6.3 like=darkly copr=deltacopy/darkly about="Darkly, the style of programs and window frames"; opts=(-DBUILD_QT5=OFF -DBUILD_QT6=ON) ;;
    better-blur) from=https://github.com/xarblu/kwin-effects-better-blur-dx at=811bce88af12b15be01d1b388dc5174451450362 v=2.6.0 like=kwin-effects-better-blur-dx copr=infinality/kwin-effects-better-blur-dx about="Better Blur DX, the glass behind windows"; opts=() ;;
    quickshell) from=https://github.com/quickshell-mirror/quickshell at=4f508be500dea6e5732cc3d50382a0048b17e7b1 v=0.3.2 like=quickshell copr=errornointernet/quickshell about="Quickshell, what Avela's own desktop is written with"
      opts=(-DDISTRIBUTOR=Avela -DCRASH_HANDLER=OFF -DX11=OFF -DHYPRLAND=OFF -DSCREENCOPY=OFF -DI3=OFF -DSERVICE_PAM=OFF -DSERVICE_POLKIT=OFF) ;;
  esac
  case $tool$1 in
    apt-getdarkly) deps=(libkf6config-dev libkf6configwidgets-dev libkf6coreaddons-dev libkf6guiaddons-dev libkf6i18n-dev libkf6iconthemes-dev libkf6windowsystem-dev libkf6colorscheme-dev libkf6kcmutils-dev libkf6style-dev libkirigami-dev libkdecorations3-dev kwin-dev libdrm-dev libepoxy-dev qt6-declarative-dev) ;;
    apt-getbetter-blur) deps=(kwin-dev libdrm-dev libkdecorations3-dev libkf6configwidgets-dev libkf6colorscheme-dev libkf6kcmutils-dev libkf6widgetsaddons-dev libkf6windowsystem-dev libkf6i18n-dev libepoxy-dev libx11-dev libxcb1-dev libxcb-composite0-dev libxcb-randr0-dev libxcb-res0-dev libxcb-shm0-dev libxcb-sync-dev qt6-declarative-dev) ;;
    apt-getquickshell) deps=(qt6-base-private-dev qt6-declarative-private-dev qt6-shadertools-dev spirv-tools libcli11-dev libjemalloc-dev libwayland-dev wayland-protocols libdrm-dev libgbm-dev libegl-dev libvulkan-dev libpipewire-0.3-dev) ;;
    *darkly) deps=("cmake(KF6"{Config,ConfigWidgets,CoreAddons,GuiAddons,I18n,IconThemes,WindowSystem,ColorScheme,KCMUtils,FrameworkIntegration,KirigamiPlatform}")" "cmake(KDecoration3)" "cmake(KWin)" "cmake(Qt6"{Quick,QuickWidgets,Svg}")" "pkgconfig(epoxy)" "pkgconfig(libdrm)") ;;
    *better-blur) deps=("cmake(KF6"{Config,ConfigWidgets,CoreAddons,I18n,ColorScheme,KCMUtils,WidgetsAddons,WindowSystem}")" "cmake(KDecoration3)" "cmake(KWin)" "cmake(Qt6"{Quick,OpenGL,Network}")" "pkgconfig(epoxy)" "pkgconfig(libdrm)" "pkgconfig(x11)" "pkgconfig(xcb"{,-composite,-randr,-res,-shm,-sync}")") ;;
    *quickshell) deps=("cmake(Qt6"{Quick,CorePrivate,QuickPrivate,WaylandClientPrivate,ShaderTools}")" "cmake(CLI11)" "cmake(VulkanHeaders)" spirv-tools "pkgconfig("{jemalloc,wayland-client,wayland-protocols,libdrm,gbm,egl,libpipewire-0.3}")") ;;
  esac
  case $tool in
    apt-get) deps+=(build-essential git cmake ninja-build extra-cmake-modules pkg-config gettext) ;;
    dnf) deps+=(gcc-c++ git cmake ninja-build extra-cmake-modules rpm-build gettext) ;;
    zypper) deps+=(gcc-c++ git cmake ninja kf6-extra-cmake-modules rpm-build gettext-tools) ;;
  esac
}
# the release, and what it was built against: KWin takes effects only from its own version, Quickshell uses the inner parts of Qt
made_for() { local q; if [ "$1" = quickshell ]; then q=$(QT_QPA_PLATFORM=offscreen "$(command -v qml6 || command -v qml-qt6)" --version 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+'); [ -n "$q" ] || q=$(dpkg-query -W -f '${Version}\n' 'libqt6core6*' 2>/dev/null | grep -oE '^[0-9.]+' | head -1); echo "$v+qt$q"; else echo "$v+plasma$(plasma_version)"; fi; }
installed_as() { case $tool in apt-get) dpkg-query -W -f '${Version}' "$1" 2>/dev/null ;; *) rpm -q --qf '%{VERSION}' "$1" 2>/dev/null | grep -v ' ' ;; esac; }
good() {
  local own; recipe "$1"; own=$(installed_as "avela-$1" || true); [ -z "$own" ] || { [ "$own" = "$(made_for "$1")" ]; return; }
  case $1 in
    darkly) [ -e "$(qt_plugins)/styles/darkly6.so" ] ;;
    better-blur) [ -e "$(qt_plugins)/kwin/effects/plugins/better_blur_dx.so" ] ;;
    quickshell) own=$(quickshell --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1); [ -n "$own" ] && ! older "$own" 0.3 ;;
  esac
}
at_once() { awk -v c="$(nproc)" -v one="$([ "${1:-}" = quickshell ] && echo 750000 || echo 1500000)" '/^MemAvailable/ { n = int(($2 - 300000) / one); print n < 1 ? 1 : n < c ? n : c }' /proc/meminfo; }      # what one compiler takes: measured 0.3 to 0.9 GB for Quickshell, up to 1.5 GB for the others. A full memory stops the whole computer
# built before, on the same system: only taken for exactly this Qt and this kind of computer, and only if it is the very file that is named here
known() { local f; [ $tool = apt-get ] || return 1; recipe "$1"; f=avela-$1_$(made_for "$1")_$(dpkg --print-architecture).deb; sed -n "s/^\([0-9a-f]\{64\}\)  $f\$/\1  $f/p" lib/ready/sums 2>/dev/null | grep .; }
ready() {
  local sum f d ok=1; sum=$(known "$1") || return 1; f=${sum#*  }
  d=$(mktemp -d) && [ -n "$d" ] || return 1; chmod 755 "$d"      # apt reads it as somebody else, who may not look into a home folder
  say "Installing $about"
  if cp "lib/ready/$f" "$d/" && (cd "$d" && echo "$sum" | sha256sum -c --quiet >/dev/null 2>&1) && apt_ install -y "$d/$f" < /dev/tty; then ok=0; fi
  rm -rf -- "${d:?}"; [ $ok = 0 ] || note "The ready-made one does not fit, so it is built here."; return $ok
}
build() {
  local d full arch files; recipe "$1"; if ready "$1"; then return 0; fi; fetch "${deps[@]}" || return 1
  mkdir -p "$HOME/.cache"; d=$(mktemp -d "$HOME/.cache/avela-build.XXXXXX") && [ -n "$d" ] || return 1
  if make_package "$1" "$d"; then rm -rf -- "${d:?}"; else note "What went wrong is in $d/log"; return 1; fi
}
make_package() {
  local name=$1 d=$2 full pkg=avela-$1; full=$(made_for "$1")
  say "Building $about"
  { git init -q "$d/src" && git -C "$d/src" fetch -q --depth 1 "$from" "$at" && git -C "$d/src" -c advice.detachedHead=false checkout -q "$at" &&
    cmake -S "$d/src" -B "$d/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_INSTALL_LIBEXECDIR=libexec -DBUILD_TESTING=OFF "${opts[@]}" &&
    nice cmake --build "$d/build" -j "$(at_once "$name")" && DESTDIR=$d/root cmake --install "$d/build" --strip; } > "$d/log" 2>&1 < /dev/null || return 1
  if [ $tool = apt-get ]; then
    { mkdir -p "$d/debian" "$d/root/DEBIAN" && : > "$d/debian/control" && find "$d/root" -type f -exec sh -c 'head -c4 "$1" | grep -q ELF' _ {} \; -print > "$d/files" &&
      needs=$(cd "$d" && xargs -d '\n' dpkg-shlibdeps -O --ignore-missing-info < files | sed 's/^shlibs:Depends=//') &&
      printf '%s\n' "Package: $pkg" "Version: $full" "Architecture: $(dpkg --print-architecture)" "Maintainer: Avela <avela@localhost>" "Depends: $needs" "Provides: $like" "Conflicts: $like" "Replaces: $like" "Description: $about" " Built on this computer from $from" > "$d/root/DEBIAN/control" &&
      dpkg-deb --root-owner-group --build "$d/root" "$d/$pkg.deb"; } >> "$d/log" 2>&1 || return 1
    apt_ install -y "$d/$pkg.deb" < /dev/tty
  else
    { (cd "$d/root" && find . ! -type d -printf '"/%P"\n') > "$d/files" &&
      printf '%s\n' "Name: $pkg" "Version: $full" "Release: 1" "Summary: $about" "License: See $from" "Provides: $like" "Conflicts: $like" "%global debug_package %{nil}" "%description" "Built on this computer from $from" "%install" "cp -a '$d/root/.' %{buildroot}/" "%files -f $d/files" > "$d/spec" &&
      rpmbuild -bb --define "_topdir $d/rpm" --define "_rpmdir $d" --define "_rpmfilename $pkg.rpm" "$d/spec"; } >> "$d/log" 2>&1 || return 1
    if [ $tool = dnf ]; then sudo dnf install -y "$d/$pkg.rpm" < /dev/tty; else sudo zypper --non-interactive --no-gpg-checks install --allow-unsigned-rpm "$d/$pkg.rpm" < /dev/tty; fi
  fi
}
# those that would have to be built; Quickshell comes from Debian and Ubuntu themselves where it is new enough
to_build() {
  local n v; for n in "$@"; do
    if good "$n"; then continue; fi
    if [ "$tool-$n" = apt-get-quickshell ]; then v=$(LC_ALL=C apt-cache policy quickshell 2>/dev/null | sed -nE 's/^ *Candidate: ([0-9][0-9.]*).*/\1/p'); if [ -n "$v" ] && ! older "$v" 0.3; then continue; fi
      if [ -z "$v" ] && ! compgen -G '/var/lib/apt/lists/*_Packages*' >/dev/null && (. /etc/os-release; [ "$ID" = ubuntu ] && ! older "$VERSION_ID" 26.10); then continue; fi; fi      # just installed, it does not know yet what there is
    echo "$n"
  done
}
extras() {
  local n left todo=(); for n in "$@"; do good "$n" || todo+=("$n"); done
  [ ${#todo[@]} -gt 0 ] || return 0
  say "Your system does not have these in a version that fits:"; for n in "${todo[@]}"; do recipe "$n"; note "$about ($v, $from)"; done
  # ready-made ones for Fedora, kept up to date there. With --yes nobody could say no, so no repository is added
  if [ $tool = dnf ] && { [ "${ready_made:-}" = 1 ] || [ $yes = 0 ]; }; then
    note "Users of Fedora keep ready-made packages of them in these COPR repositories, which get their updates with your system:"
    for n in "${todo[@]}"; do recipe "$n"; note "  $copr"; done
    if [ "${ready_made:-}" = 1 ] || ask "Add these repositories and install from there? With \"n\" Avela builds them here instead."; then
      save_system "${new:-install}"; for n in "${todo[@]}"; do recipe "$n"; sudo dnf copr enable -y "$copr" < /dev/tty && sudo dnf install -y "$like" < /dev/tty || true; done
      left=(); for n in "${todo[@]}"; do good "$n" || left+=("$n"); done; todo=("${left[@]}"); [ ${#todo[@]} -gt 0 ] || return 0
      say "Not from there:"; for n in "${todo[@]}"; do recipe "$n"; note "$about"; done
    fi
  fi
  note "Avela can build them here, from exactly these releases. That takes about 5 to 15 minutes, and the tools for it stay installed."
  if ask "Build them?"; then for n in "${todo[@]}"; do build "$n" || note "${about%%,*} could not be built. The rest goes on without it."; done
  else note "Skipped."; fi
}
