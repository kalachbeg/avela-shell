#!/bin/bash
# curl -fsSL https://raw.githubusercontent.com/kalachbeg/avela-shell/main/get.sh | bash
#   ... | bash -s -- --session     Avela as a desktop of its own on the login screen (options go to install.sh)
# Downloads Avela to ~/.local/share/avela-source and runs the installer, which asks before it changes anything. Run it again to update.
set -euo pipefail
main() {
  local dir=${HOME:?}/.local/share/avela-source from=https://github.com/kalachbeg/avela-shell.git l=${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}
  w() { case $l in da*) echo "$2" ;; tr*) echo "$3" ;; *) echo "$1" ;; esac; }
  stop() { echo "$*" >&2; exit 1; }
  if ! command -v git >/dev/null; then
    local get=; for a in "pacman -S --needed" "apt-get install" "dnf install" "zypper install"; do if [ -z "$get" ] && command -v "${a%% *}" >/dev/null; then get=$a; fi; done
    [ -n "$get" ] || stop "$(w "Avela is downloaded with git. Install git with the programs of your system, then run this again." "Avela hentes med git. Installer git med systemets egne programmer, og kør dette igen." "Avela git ile indirilir. Sisteminin programlarıyla git'i kur, sonra bunu yeniden çalıştır.")"
    w "Avela is downloaded with git, which is missing here. It is installed now, for that the administrator's password is needed." "Avela hentes med git, som mangler her. Det installeres nu, og dertil skal administratorens adgangskode bruges." "Avela git ile indirilir, burada ise yok. Şimdi kuruluyor, bunun için yönetici parolası gerekir."
    if [ "$get" = "apt-get install" ]; then sudo apt-get update < /dev/tty || true; get="apt-get -o DPkg::Lock::Timeout=900 install -y"; fi      # just installed, the system does not know yet what there is, and may be renewing itself
    sudo $get git < /dev/tty
  fi
  if [ -d "$dir/.git" ]; then
    w "Fetching the newest Avela ..." "Henter den nyeste Avela ..." "En yeni Avela indiriliyor ..."
    git -C "$dir" pull -q --ff-only || stop "$(w "The update could not be fetched. Is there internet? If you changed something in this folder, move it to another place and run this again:" "Opdateringen kunne ikke hentes. Er der internet? Hvis du har ændret noget i denne mappe, så flyt den og kør dette igen:" "Güncelleme indirilemedi. İnternet var mı? Bu klasörde bir şey değiştirdiysen başka yere taşı ve bunu yeniden çalıştır:") $dir"
  else
    [ ! -e "$dir" ] || stop "$(w "This folder is in the way, move it to another place and run this again:" "Denne mappe er i vejen, flyt den og kør dette igen:" "Bu klasör yolda duruyor, başka yere taşı ve bunu yeniden çalıştır:") $dir"
    w "Downloading Avela ..." "Henter Avela ..." "Avela indiriliyor ..."
    rm -rf -- "$dir.new"; mkdir -p "${dir%/*}"      # half a download never gets the real name
    git clone -q --depth 1 "$from" "$dir.new" || stop "$(w "Avela could not be downloaded. Is there internet? Nothing was changed, just try again." "Avela kunne ikke hentes. Er der internet? Intet er ændret, prøv bare igen." "Avela indirilemedi. İnternet var mı? Hiçbir şey değişmedi, yeniden dene.")"
    mv -- "$dir.new" "$dir"
  fi
  "$dir/install.sh" "$@"
}
main "$@"      # inside a function, so a broken download never runs half a script
