#!/bin/bash
# The guide: install.sh without options in a terminal, and uninstall.sh --all. It looks at the computer, asks a few things, shows what will happen, and only then calls the scripts that do the work.
# What was chosen and what is done stands in ~/.local/state/avela/guide: broken off halfway, it goes on from there.
set -uo pipefail
cd "$(dirname "$(dirname "$(readlink -f "$0")")")" || exit 1
. lib/common.sh; . lib/words.sh; . lib/packages.sh
what=$1; shift; yes=0; for a in "$@"; do case $a in --all) ;; --yes) yes=1 ;; *) echo "--all goes together with --yes only." >&2; exit 1 ;; esac; done
R=${AVELA_ROOT:-}; if [ -n "$R" ]; then root=(env "AVELA_ROOT=$R"); else root=(sudo); fi      # AVELA_ROOT: a folder instead of the computer, for tests
[ -n "$R" ] || [ "$(id -u)" != 0 ] || stop "$(w "Please run this as yourself, not as root. It asks for the administrator's password when it needs it." "Kør dette som dig selv, ikke som root. Den beder om administratorens adgangskode, når den er nødvendig." "Bunu root olarak değil, kendi kullanıcınla çalıştır. Gerektiğinde yönetici parolasını sorar.")"
entry=$R/usr/share/wayland-sessions/avela.desktop kept=$state/guide awake='' turning=''
trap 'end' EXIT; trap 'halt' INT TERM
end() { [ -z "$turning" ] || kill "$turning" 2>/dev/null; [ -z "$awake" ] || kill "$awake" 2>/dev/null; }
halt() {
  [ -z "$turning" ] || kill "$turning" 2>/dev/null; turning=
  printf '\n\n'
  if [ -n "$log" ]; then tell "$(w "Stopped. Nothing is half there: run the same command again and it goes on from here." "Afbrudt. Intet er halvt færdigt: kør samme kommando igen, så fortsætter den herfra." "Durduruldu. Hiçbir şey yarım kalmadı: aynı komutu yeniden çalıştır, buradan devam eder.")"
  else tell "$(w "Stopped. Nothing was changed." "Afbrudt. Intet er ændret." "Durduruldu. Hiçbir şey değişmedi.")"; fi
  echo; exit 130
}
log=''      # set as soon as something is changed

# step ID WHAT IT SAYS COMMAND...   the command writes to the log; its last lines are shown when it fails
number=0 steps=0
step() {
  local id=$1 says=$2 r at; shift 2; number=$((number+1)); at="  $dim$number/$steps$plain  "
  if [[ $ready = *" $id "* ]]; then printf '%s%s %s%s%s\n' "$at" "$says" "$green" "$good" "$plain"; return 0; fi
  if [ "$id" = packages ]; then printf '%s%s\n\n' "$at" "$says"; "$@"; r=$?; echo      # fetching shows by itself how far it is
  else
    if [ -n "$live" ]; then ( while :; do for a in . .. ... ''; do printf '\r%s%s %-3s' "$at" "$says" "$a"; sleep .5; done; done ) & turning=$!; else printf '%s%s\n' "$at" "$says"; fi
    printf '\n== %s\n' "$id" >> "$log"; "$@" >> "$log" 2>&1; r=$?
    if [ -n "$turning" ]; then kill "$turning" 2>/dev/null; wait "$turning" 2>/dev/null; turning=; printf '\r\033[K'; fi
  fi
  if [ $r = 0 ]; then printf '%s%s %s%s%s\n' "$at" "$says" "$green" "$good" "$plain"; ready+="$id "; [ "$what" = off ] || keep; return 0; fi
  [ $r != 130 ] || halt
  printf '%s%s %s%s%s\n' "$at" "$says" "$red" "$bad" "$plain"
  [ "$id" = packages ] || { echo; tail -n 8 "$log" | sed 's/\x1b\[[0-9;]*m//g; /^== /d; /^ *$/d' | cut -c1-200 | while IFS= read -r a; do tell "$a" "       " "$dim"; done; echo; }
  return $r
}
# the administrator's password, once; it stays good until the end
admin() {
  [ -z "$R" ] || return 0
  if ! sudo -n true 2>/dev/null; then
    echo; tell "$(w "Now the password of the administrator. You do not see it while you type." "Nu administratorens adgangskode. Du ser den ikke, mens du skriver." "Şimdi yönetici parolası. Yazarken görünmez.")"
    sudo -v < /dev/tty || return 1
  fi
  ( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null || exit; sleep 50; done ) & awake=$!
}
ours() { grep -qsE '^(Exec=/usr/share/avela/|X-Avela=installed)' "$entry"; }
no_admin() { stop "$(w "Without the administrator's password this cannot go on. Nothing was changed." "Uden administratorens adgangskode kan det ikke fortsætte. Intet er ændret." "Yönetici parolası olmadan devam edilemez. Hiçbir şey değişmedi.")"; }

# ================ everything away again
if [ "$what" = off ]; then
  ready=' ' list=() gone=()
  has() { list+=("$1"); gone+=("$2"); }
  if [ -e "$R/var/lib/avela-login/before" ]; then has login "$(w "Avela's login screen; the one from before comes back" "Avelas loginskærm; den tidligere kommer tilbage" "Avela'nın giriş ekranı; önceki geri gelir")"; fi
  if [ -e "$R/etc/plasmalogin.conf.d/avela.conf" ]; then has picture "$(w "your wallpaper on KDE's login screen" "dit baggrundsbillede på KDE's loginskærm" "KDE giriş ekranındaki duvar kâğıdın")"; fi
  if [ -e "$state/installed" ]; then has plasma "$(w "Avela on Plasma; your old panels, wallpaper and colours come back" "Avela på Plasma; dine gamle paneler, baggrund og farver kommer tilbage" "Plasma üstündeki Avela; eski panellerin, duvar kâğıdın ve renklerin geri gelir")"; fi
  if [ -n "$(session/system.sh left)" ] || [ -d "$app" ] && [ ! -e "$state/installed" ]; then has session "$(w "Avela as a desktop of its own, and its parts that work as administrator" "Avela som sit eget skrivebord, og de dele, der arbejder som administrator" "Kendi başına Avela masaüstü ve yönetici olarak çalışan parçaları")"; fi
  if [ ${#list[@]} = 0 ]; then rm -f "$kept"; stop "$(w "Avela is not installed for you. There is nothing to remove." "Avela er ikke installeret hos dig. Der er intet at fjerne." "Avela sende kurulu değil. Kaldırılacak bir şey yok.")"; fi
  title "$(w "Remove Avela" "Fjern Avela" "Avela'yı kaldır")"; echo
  tell "$(w "This goes away:" "Dette forsvinder:" "Bunlar gider:")"; for a in "${gone[@]}"; do tell "$a" "  $dot "; done
  echo; tell "$(w "Your files and programs stay." "Dine filer og programmer bliver." "Dosyaların ve programların kalır.")"; echo
  session/system.sh idle 2>/dev/null || stop "$(w "Avela is running just now. Log out, choose Plasma on the login screen, and run this again." "Avela kører lige nu. Log ud, vælg Plasma på loginskærmen, og kør dette igen." "Avela şu anda çalışıyor. Çıkış yap, giriş ekranında Plasma'yı seç ve bunu yeniden çalıştır.")"
  if [[ " ${list[*]} " = *" plasma "* ]] && ! script 'print(1)' >/dev/null 2>&1; then stop "$(w "Your old look can only come back while Plasma is running. Log in to Plasma and run this again." "Dit gamle udseende kan kun komme tilbage, mens Plasma kører. Log ind i Plasma, og kør dette igen." "Eski görünümün ancak Plasma çalışırken geri gelebilir. Plasma'ya giriş yap ve bunu yeniden çalıştır.")"; fi
  own=() trash=0; mine() { own=(); for a in "$HOME"/.config/avela "$HOME"/.config/avela-*; do [ ! -e "$a" ] || [ "$a" = "$HOME/.config/avela-color.json" ] || own+=("$a"); done; }
  if [ $yes = 0 ]; then
    sure "$(w "Remove it?" "Fjern det?" "Kaldırılsın mı?")" || { echo; tell "$(w "Nothing was changed." "Intet er ændret." "Hiçbir şey değişmedi.")"; echo; exit 0; }
    ! command -v gio >/dev/null || mine
    if [ ${#own[@]} -gt 0 ]; then echo; sure "$(w "Your own settings and notes of Avela stay, in case you come back. Put them in the trash instead?" "Dine egne indstillinger og noter i Avela bliver, hvis du kommer tilbage. Skal de i papirkurven i stedet?" "Avela'daki kendi ayarların ve notların, geri dönersen diye kalır. Bunun yerine çöpe atılsın mı?")" no && trash=1; fi
  fi
  [ "${list[*]}" = plasma ] || admin || no_admin
  log=$(mktemp "${XDG_RUNTIME_DIR:-/tmp}/avela-remove.XXXXXX") || exit 1; echo; steps=${#list[@]} bad_ones=0
  for a in "${list[@]}"; do case $a in
    login) step login "$(w "Login screen" "Loginskærm" "Giriş ekranı")" ./uninstall.sh --login --yes ;;
    picture) step picture "$(w "Picture on the login screen" "Billede på loginskærmen" "Giriş ekranındaki resim")" ./uninstall.sh --login-picture --yes ;;
    plasma) step plasma "$(w "Avela on Plasma" "Avela på Plasma" "Plasma üstündeki Avela")" ./uninstall.sh ;;
    session) step session "$(w "Avela's own desktop" "Avelas eget skrivebord" "Avela'nın kendi masaüstü")" ./uninstall.sh --session --yes ;;
  esac || bad_ones=1; done
  if [ $trash = 1 ]; then mine; [ ${#own[@]} = 0 ] || gio trash -- "${own[@]}" 2>> "$log" || bad_ones=1; fi      # only now: the last panels were just put there
  if [ $bad_ones = 1 ]; then stop "$(w "Not everything could be removed. Run the same command again; what happened stands in" "Ikke alt kunne fjernes. Kør samme kommando igen; hvad der skete, står i" "Her şey kaldırılamadı. Aynı komutu yeniden çalıştır; olanlar şurada:") $log"; fi
  rm -f "$log"; title "$(w "Avela is removed." "Avela er fjernet." "Avela kaldırıldı.")"
  tell "$(w "Log out and in once, so that every program has its old look again." "Log ud og ind en gang, så alle programmer får deres gamle udseende igen." "Bütün programlar eski görünümünü alsın diye bir kez çıkış yapıp yeniden gir.")"
  tell "$(w "Installed programs stay. The downloaded folder can go too:" "Installerede programmer bliver. Den hentede mappe kan også slettes:" "Kurulan programlar kalır. İndirilen klasörü de silebilirsin:") $PWD" "  " "$dim"
  echo; exit 0
fi

# ================ the guide
where= extras=0 aur=0 login=keep charge=0 parts=0 replace=0 ready=' '
keep() { mkdir -p "$state"; { for k in where extras aur login charge parts replace; do echo "$k=${!k}"; done; for k in $ready; do echo "ready=$k"; done; } > "$kept.new" && mv "$kept.new" "$kept"; }
recall() {      # only words it knows; the file is read, never run
  local k v; while IFS='=' read -r k v; do case $k=$v in
    where=session|where=plasma|where=none|login=keep|login=picture|login=avela|extras=[01]|aur=[01]|charge=[01]|parts=[01]|replace=[01]) printf -v "$k" %s "$v" ;;
    ready=packages|ready=aur|ready=session|ready=plasma|ready=login|ready=charge|ready=parts) ready+="$v " ;;
  esac; done < "$kept"; [ -n "$where" ]
}
arch=; ! command -v pacman >/dev/null || arch=1
missing() { [ -n "$arch" ] && pacman -T "$@" || true; }
running=; if script 'print(1)' >/dev/null 2>&1; then running=1; fi
least() { [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1)" = "$1" ]; }      # least 6.8 6.10: is the second at least the first?
fine() { tell "$1" "  $green$good$plain "; }
version() { command -v "$1" >/dev/null && "$1" --version 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1; }

clear_line=; echo; tell "Avela" "  " "$bold"
tell "$(w "This sets up Avela on your computer, step by step. Nothing is changed until you have seen the whole list and said yes, and all of it can be undone. Ctrl+C stops at any time." "Her sættes Avela op på din computer, trin for trin. Intet ændres, før du har set hele listen og sagt ja, og alt kan fortrydes. Ctrl+C stopper når som helst." "Bu, Avela'yı bilgisayarına adım adım kurar. Listenin tamamını görüp evet diyene kadar hiçbir şey değişmez ve hepsi geri alınabilir. Ctrl+C istediğin an durdurur.")"

again=
if [ -s "$kept" ] && recall; then
  title "$(w "Last time this was not finished" "Sidst blev det ikke færdigt" "Geçen sefer bitmemişti")"
  if sure "$(w "Go on from there, with the same choices?" "Fortsæt derfra med de samme valg?" "Aynı seçimlerle kaldığı yerden devam edilsin mi?")"; then again=1; else rm -f "$kept"; where= extras=0 aur=0 login=keep charge=0 parts=0 replace=0 ready=' '; fi
fi

title "$(w "Your computer" "Din computer" "Bilgisayarın")"
system=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-Linux}")
if [ -n "$arch" ]; then fine "$system: $(w "programs that are missing can be fetched for you" "programmer, der mangler, kan hentes for dig" "eksik programlar senin için indirilebilir")"
else tell "$system: $(w "this is not based on Arch Linux, so nothing can be fetched for you. Avela uses what is there." "er ikke baseret på Arch Linux, så intet kan hentes for dig. Avela bruger det, der er." "Arch Linux tabanlı değil, bu yüzden senin için bir şey indirilemez. Avela var olanı kullanır.")" "  $dot "; fi
v=$(version kwin_wayland || true)
if [ -n "$v" ] && least 6.8 "$v"; then fine "KDE Plasma $v"
elif [ -n "$arch" ]; then tell "$(w "KDE's window manager 6.8 or newer is fetched, Avela stands on it" "KDE's vindueshåndtering 6.8 eller nyere hentes, Avela bygger på den" "KDE'nin pencere yöneticisi 6.8 veya yenisi indirilir, Avela onun üstünde durur")" "  $dot "
else stop "$(w "Avela needs KDE Plasma 6.8 or newer. Install it with the programs of your system first, then run this again." "Avela kræver KDE Plasma 6.8 eller nyere. Installer det først med systemets egne programmer, og kør dette igen." "Avela için KDE Plasma 6.8 veya yenisi gerekir. Önce sisteminin programlarıyla kur, sonra bunu yeniden çalıştır.")"; fi
mapfile -t lack < <(missing "${on_its_own[@]}")
room=$(df --output=avail -m "$HOME" 2>/dev/null | tail -1 | tr -d ' '); want=600; [ ${#lack[@]} = 0 ] || want=4000
if [ "${room:-99999}" -lt $want ]; then stop "$(w "There is too little room on the disk:" "Der er for lidt plads på disken:" "Diskte yer az:") $room MB. $(w "Make some free and run this again; it needs about" "Frigør noget, og kør dette igen; der skal bruges cirka" "Yer aç ve bunu yeniden çalıştır; yaklaşık şu kadar gerekir:") $want MB."; fi
fine "$(w "Enough room on the disk" "Plads nok på disken" "Diskte yeterince yer var")"
if [ ${#lack[@]} -gt 0 ]; then getent hosts archlinux.org >/dev/null || stop "$(w "There is no internet just now, and some programs have to be fetched. Connect first, then run this again." "Der er intet internet lige nu, og nogle programmer skal hentes. Opret forbindelse først, og kør dette igen." "Şu anda internet yok ve bazı programların indirilmesi gerekiyor. Önce bağlan, sonra bunu yeniden çalıştır.")"; fine "$(w "Internet" "Internet" "İnternet")"; fi
others=$(for f in "$R"/usr/share/{wayland-sessions,xsessions}/*.desktop; do [ ! -e "$f" ] || [ "$f" = "$entry" ] || sed -n 's/^Name=//p' "$f" | head -1; done | sort -u | head -6 | paste -sd, | sed 's/,/, /g')
[ -z "$others" ] || fine "$(w "Stays as it is:" "Bliver, som det er:" "Olduğu gibi kalır:") $others"
if ours || [ -e "$state/installed" ]; then fine "$(w "Avela is here already: this renews it, and what you set up in it stays" "Avela er her allerede: dette fornyer det, og det, du har indstillet, bliver" "Avela zaten var: bu onu yeniler, içinde ayarladıkların kalır")"; fi

if [ -z "$again" ]; then
  ask() { title "$1"; [ -z "${2-}" ] || tell "$2" "     " "$dim"; }
  ask "$(w "Where should Avela live?" "Hvor skal Avela bo?" "Avela nerede dursun?")"
  d=1; if [ -e "$state/installed" ] && ! ours && [ -n "$running" ]; then d=2; fi
  a=("$(w "A desktop of its own (recommended)|You choose it when you log in. What you have now stays beside it, untouched." "Sit eget skrivebord (anbefales)|Du vælger det, når du logger ind. Det, du har nu, bliver ved siden af, urørt." "Kendi başına bir masaüstü (önerilen)|Giriş yaparken onu seçersin. Şu anki masaüstün yanında, dokunulmadan kalır.")")
  [ -z "$running" ] || a+=("$(w "On the Plasma you have now|Plasma gets Avela's bar, dock, icons and colours. Your panels and wallpaper are saved first." "På det Plasma, du har nu|Plasma får Avelas bjælke, dock, ikoner og farver. Dine paneler og din baggrund gemmes først." "Şu anki Plasma'nın üstünde|Plasma, Avela'nın çubuğunu, dock'unu, simgelerini ve renklerini alır. Panellerin ve duvar kâğıdın önce kaydedilir.")")
  pick $d "${a[@]}"; case $choice in 1) where=session ;; 2) where=plasma ;; *) where=none ;; esac
  if [ $where = session ] && [ -e "$entry" ] && ! ours; then
    ask "$(w "Replace the other \"Avela\"?" "Erstat den anden \"Avela\"?" "Diğer \"Avela\" değiştirilsin mi?")" "$(w "The login screen already offers an \"Avela\" that this did not put there. It is kept, and comes back when you remove Avela." "Loginskærmen tilbyder allerede en \"Avela\", som ikke kommer herfra. Den gemmes og kommer tilbage, når du fjerner Avela." "Giriş ekranında buradan gelmeyen bir \"Avela\" zaten var. Saklanır ve Avela'yı kaldırınca geri gelir.")"
    sure "$(w "Replace it?" "Erstat den?" "Değiştirilsin mi?")" && replace=1
  fi
  if [ $where = plasma ]; then mapfile -t more < <(missing "${apps[@]}"); elif [ $where = session ]; then mapfile -t more < <(missing "${nice[@]}"); else more=(); fi
  if [ ${#more[@]} -gt 0 ]; then
    ask "$(w "The usual programs too?" "Også de almindelige programmer?" "Bilinen programlar da gelsin mi?")" "$(w "Files, terminal, pictures, screenshots, Bluetooth and the like. These are missing:" "Filer, terminal, billeder, skærmbilleder, Bluetooth og lignende. Disse mangler:" "Dosyalar, terminal, resimler, ekran görüntüsü, Bluetooth gibi. Eksik olanlar:") ${more[*]}"
    sure "$(w "Fetch them?" "Hent dem?" "İndirilsin mi?")" && extras=1
  fi
  if [ $where = plasma ] && [ -n "$arch" ] && [ -n "$(command -v paru || command -v yay)" ]; then
    mapfile -t more < <(for p in "${aur[@]}"; do has_aur "$p" || echo "$p"; done)
    if [ ${#more[@]} -gt 0 ]; then
      ask "$(w "Softer glass for windows?" "Blødere glas til vinduer?" "Pencereler için daha yumuşak cam?")" "$(w "Two parts from the AUR, where users share programs that nobody checks. Avela works without them too:" "To dele fra AUR, hvor brugere deler programmer, som ingen kontrollerer. Avela virker også uden dem:" "Kullanıcıların kimsenin denetlemediği programları paylaştığı AUR'dan iki parça. Avela onlarsız da çalışır:") ${more[*]}"
      sure "$(w "Fetch and build them?" "Hent og byg dem?" "İndirilip derlensin mi?")" no && aur=1
    fi
  fi
  if [ ! -e "$R/var/lib/avela-login/before" ]; then
    ways=(keep) a=("$(w "Leave it as it is" "Lad den være, som den er" "Olduğu gibi kalsın")")
    if [ "$(basename "$(readlink "$R/etc/systemd/system/display-manager.service" || true)")" = plasmalogin.service ]; then ways+=(picture); a+=("$(w "Keep it, with your wallpaper behind it|Softly blurred, and it follows when you change the wallpaper." "Behold den med dit baggrundsbillede bagved|Blødt sløret, og det følger med, når du skifter baggrund." "Kalsın ama arkasında duvar kâğıdın olsun|Yumuşak bulanık; duvar kâğıdını değiştirince o da değişir.")"); fi
    if [ $where = session ] || ours; then ways+=(avela); a+=("$(w "Avela's own|It is tried first. If it ever fails, the old one comes back by itself." "Avelas egen|Den prøves først. Hvis den svigter, kommer den gamle tilbage af sig selv." "Avela'nın kendi ekranı|Önce denenir. Bir gün açılmazsa eskisi kendiliğinden geri gelir.")"); fi
    if [ ${#ways[@]} -gt 1 ]; then
      ask "$(w "The login screen" "Loginskærmen" "Giriş ekranı")" "$(w "Where you type your password after switching on. This is for everybody on this computer." "Hvor du skriver din adgangskode, når du har tændt. Det gælder alle på denne computer." "Bilgisayarı açınca parolanı yazdığın yer. Bu bilgisayardaki herkes için geçerlidir.")"
      pick 1 "${a[@]}"; [ "$choice" = 0 ] || login=${ways[choice-1]}
    fi
  fi
  if [ $where = session ] || ours; then
    has=$(python3 -I session/admin.py parts 2>/dev/null || true)
    if [[ $has = *'"receivers": ["'* && $has = *'"charge": "no"'* ]]; then
      ask "$(w "Show how full your wireless devices are?" "Vis, hvor meget strøm dine trådløse enheder har?" "Kablosuz cihazlarının şarjı gösterilsin mi?")" "$(w "A receiver was found that Linux cannot ask by itself. A small service, run as administrator, asks it." "Der er fundet en modtager, som Linux ikke selv kan spørge. En lille tjeneste, der kører som administrator, spørger den." "Linux'un kendi başına soramadığı bir alıcı bulundu. Yönetici olarak çalışan küçük bir hizmet ona sorar.")"
      sure "$(w "Install it?" "Installer den?" "Kurulsun mu?")" && charge=1
    fi
    if [ -n "$arch" ] && [[ $has != *'"updates": "yes"'* || $has != *'"remove": "yes"'* ]]; then
      ask "$(w "Updates with a click?" "Opdateringer med et klik?" "Tek tıkla güncelleme?")" "$(w "Then Avela's settings can update the computer and remove programs. Your password is asked every time." "Så kan Avelas indstillinger opdatere computeren og fjerne programmer. Du bliver spurgt om adgangskoden hver gang." "Böylece Avela'nın ayarları bilgisayarı güncelleyip program kaldırabilir. Her seferinde parolan sorulur.")"
      sure "$(w "Install it?" "Installer den?" "Kurulsun mu?")" && parts=1
    fi
  fi
fi

# ---- what that means
get=(); case $where in session) get=("${on_its_own[@]}"); [ $extras = 0 ] || get+=("${nice[@]}") ;; plasma) get=("${on_plasma[@]}"); [ $extras = 0 ] || get+=("${apps[@]}") ;; esac
[ $login != avela ] || get+=("${greeter[@]}")
if [ ${#get[@]} -gt 0 ]; then mapfile -t get < <(missing "${get[@]}" | sort -u); fi
todo=(); [ ${#get[@]} = 0 ] || todo+=(packages); [ $aur = 0 ] || todo+=(aur); [ $where = none ] || todo+=($where); [ $login = keep ] || todo+=(login); [ $charge = 0 ] || todo+=(charge); [ $parts = 0 ] || todo+=(parts)
[ ${#todo[@]} -gt 0 ] || { echo; tell "$(w "Then there is nothing to do. Nothing was changed." "Så er der intet at gøre. Intet er ændret." "O zaman yapılacak bir şey yok. Hiçbir şey değişmedi.")"; echo; exit 0; }
title "$(w "This is what will happen" "Det her vil ske" "Şunlar olacak")"
line() { tell "$1" "  $dot "; }
if [ "${todo[*]}" != plasma ]; then
  echo; tell "$(w "As administrator, your password is asked once:" "Som administrator, din adgangskode bliver spurgt én gang:" "Yönetici olarak, parolan bir kez sorulur:")"
  [ ${#get[@]} = 0 ] || line "$(w "the system is updated and these programs are fetched:" "systemet opdateres, og disse programmer hentes:" "sistem güncellenir ve şu programlar indirilir:") ${get[*]}"
  [ $aur = 0 ] || line "$(w "two parts are built from the AUR:" "to dele bygges fra AUR:" "AUR'dan iki parça derlenir:") ${aur[*]}"
  [ $where != session ] || line "$(w "Avela is put in /usr/share/avela and \"Avela\" is added to the list on the login screen" "Avela lægges i /usr/share/avela, og \"Avela\" kommer på listen på loginskærmen" "Avela /usr/share/avela içine konur ve giriş ekranındaki listeye \"Avela\" eklenir")"
  case $login in picture) line "$(w "the login screen shows your wallpaper" "loginskærmen viser din baggrund" "giriş ekranı duvar kâğıdını gösterir")" ;; avela) line "$(w "Avela's login screen shows for a moment, and opens from the next start" "Avelas loginskærm vises et øjeblik og åbner fra næste start" "Avela'nın giriş ekranı bir an görünür ve bir sonraki açılıştan itibaren gelir")" ;; esac
  [ $charge = 0 ] || line "$(w "the small service for wireless devices" "den lille tjeneste til trådløse enheder" "kablosuz cihazlar için küçük hizmet")"
  [ $parts = 0 ] || line "$(w "the parts that update the computer and remove programs" "de dele, der opdaterer computeren og fjerner programmer" "bilgisayarı güncelleyen ve program kaldıran parçalar")"
fi
echo; tell "$(w "Only for you:" "Kun for dig:" "Yalnızca senin için:")"
case $where in
  session) line "$(w "Avela's icons, colours and wallpapers are put in your home folder" "Avelas ikoner, farver og baggrunde lægges i din hjemmemappe" "Avela'nın simgeleri, renkleri ve duvar kâğıtları ev klasörüne konur")" ;;
  plasma) line "$(w "Plasma gets Avela's bar, dock, icons, colours and wallpaper; the old ones are saved" "Plasma får Avelas bjælke, dock, ikoner, farver og baggrund; de gamle gemmes" "Plasma, Avela'nın çubuğunu, dock'unu, simgelerini, renklerini ve duvar kâğıdını alır; eskiler kaydedilir")" ;;
  none) line "$(w "nothing" "intet" "hiçbir şey")" ;;
esac
echo; tell "$(w "Not touched:" "Røres ikke:" "Dokunulmaz:")"
line "$(w "your documents, pictures and other files" "dine dokumenter, billeder og andre filer" "belgelerin, resimlerin ve diğer dosyaların")"
[ $where = plasma ] || [ -z "$others" ] || line "$others"
[ $login != keep ] || line "$(w "the login screen you have, apart from that list" "din nuværende loginskærm, bortset fra listen" "o liste dışında şu anki giriş ekranın")"
undo="$PWD/uninstall.sh --all"
echo; tell "$(w "One command undoes it:" "Én kommando fortryder det hele:" "Tek komutla geri alınır:") $undo"; echo
sure "$(w "Begin?" "Begynd?" "Başlansın mı?")" || { echo; tell "$(w "Nothing was changed." "Intet er ændret." "Hiçbir şey değişmedi.")"; echo; exit 0; }

# ---- and does it
[ "${todo[*]}" = plasma ] || admin || no_admin
mkdir -p "$state"; log=$state/install.log; [ -n "$again" ] || : > "$log"; keep; echo; steps=${#todo[@]} later=()
fetch() { "${root[@]}" pacman -Syu --needed --noconfirm "${get[@]}" < /dev/tty; }
build() { local h; h=$(command -v paru || command -v yay) && "$h" -S --needed --noconfirm "${aur[@]}" < /dev/tty; }
both() { session/part.sh add updates && session/part.sh add remove || { session/part.sh drop updates; session/part.sh drop remove; return 1; }; }
broke() { stop "$(w "This step did not work, so the rest was left out. Nothing is half there. When the reason is gone, run the same command again: it goes on from here." "Dette trin virkede ikke, så resten blev sprunget over. Intet er halvt færdigt. Når årsagen er væk, så kør samme kommando igen: den fortsætter herfra." "Bu adım olmadı, bu yüzden gerisi yapılmadı. Hiçbir şey yarım kalmadı. Neden ortadan kalkınca aynı komutu yeniden çalıştır: buradan devam eder.")" "$(w "Everything it said:" "Alt, hvad den sagde:" "Söylediği her şey:") $log"; }
for a in "${todo[@]}"; do case $a in
  packages) step packages "$(w "Fetching programs" "Henter programmer" "Programlar indiriliyor")" fetch || broke ;;
  aur) step aur "$(w "Building glass for windows, this takes some minutes" "Bygger glas til vinduer, det tager nogle minutter" "Pencere camı derleniyor, birkaç dakika sürer")" build || later+=("$(w "The glass for windows could not be built. Avela uses that of Plasma." "Glasset til vinduer kunne ikke bygges. Avela bruger det fra Plasma." "Pencere camı derlenemedi. Avela, Plasma'nınkini kullanır.")") ;;
  session) o=(); [ $replace = 0 ] || o=(--replace-session); step session "$(w "Putting Avela on the computer" "Lægger Avela på computeren" "Avela bilgisayara konuyor")" ./install.sh --session --yes --no-packages "${o[@]}" || broke ;;
  plasma) step plasma "$(w "Putting Avela on your Plasma" "Lægger Avela på dit Plasma" "Avela, Plasma'nın üstüne konuyor")" ./install.sh --yes --no-packages || broke ;;
  login) o=--login; [ $login != picture ] || o=--login-picture; step login "$(w "The login screen" "Loginskærmen" "Giriş ekranı")" ./install.sh $o --yes --no-packages || later+=("$(w "The login screen stays as it was. Try again later:" "Loginskærmen er, som den var. Prøv igen senere:" "Giriş ekranı eskisi gibi kaldı. Sonra yeniden dene:") $PWD/install.sh $o") ;;
  charge) step charge "$(w "Wireless devices" "Trådløse enheder" "Kablosuz cihazlar")" session/part.sh add charge || later+=("$(w "The service for wireless devices could not be installed. The settings offer it too." "Tjenesten til trådløse enheder kunne ikke installeres. Den findes også i indstillingerne." "Kablosuz cihaz hizmeti kurulamadı. Ayarlarda da var.")") ;;
  parts) step parts "$(w "Updates with a click" "Opdateringer med et klik" "Tek tıkla güncelleme")" both || later+=("$(w "The parts for updates could not be installed. The settings offer them too." "Delene til opdateringer kunne ikke installeres. De findes også i indstillingerne." "Güncelleme parçaları kurulamadı. Ayarlarda da var.")") ;;
esac; done
rm -f "$kept"

title "$(w "Avela is ready." "Avela er klar." "Avela hazır.")"
for a in "${later[@]}"; do tell "$a" "  $dot "; done
title "$(w "What comes next" "Hvad sker der nu" "Şimdi ne var")"
case $where in
  session)
    tell "$(w "Log out, from the start menu you have now." "Log ud fra din nuværende startmenu." "Şu anki başlat menünden çıkış yap.")" "  1. "
    tell "$(w "On the login screen, choose \"Avela\" in the list of desktops. It is often in a corner and shows the name of the one you have now." "Vælg \"Avela\" på listen over skriveborde på loginskærmen. Den er ofte i et hjørne og viser navnet på det, du har nu." "Giriş ekranında masaüstleri listesinden \"Avela\"yı seç. Liste çoğu zaman bir köşededir ve şu ankinin adını gösterir.")" "  2. "
    tell "$(w "Log in. A small assistant asks how you would like it: keyboard, wallpaper, colours, programs." "Log ind. En lille guide spørger, hvordan du vil have det: tastatur, baggrund, farver, programmer." "Giriş yap. Küçük bir yardımcı nasıl istediğini sorar: klavye, duvar kâğıdı, renkler, programlar.")" "  3. " ;;
  plasma) tell "$(w "Bar and dock are there already. Log out and in once, so that every program has the new look." "Bjælke og dock er der allerede. Log ud og ind en gang, så alle programmer får det nye udseende." "Çubuk ve dock şimdiden yerinde. Bütün programlar yeni görünümü alsın diye bir kez çıkış yapıp yeniden gir.")"
    tell "$(w "To change something: open the start menu and type Settings." "Vil du ændre noget: åbn startmenuen, og skriv Indstillinger." "Bir şeyi değiştirmek için: başlat menüsünü aç ve Ayarlar yaz.")" ;;
  none) tell "$(w "What you chose is in place." "Det, du valgte, er på plads." "Seçtiklerin yerinde.")" ;;
esac
echo; tell "$(w "Everything back as it was:" "Alt tilbage, som det var:" "Her şeyi eski hâline getirmek için:") $undo" "  " "$dim"
tell "$(w "All that was said meanwhile:" "Alt, hvad der blev sagt undervejs:" "Bu sırada söylenen her şey:") $log" "  " "$dim"; echo
