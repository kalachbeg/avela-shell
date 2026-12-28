# The greeting of a new terminal: the figure and a few facts beside it. Read by ~/.local/state/avela/terminal/chosen, where greeting.py has put
# what was chosen; it did everything that takes time beforehand, here nothing waits. $pid is the shell that comes next or is starting.
nl='
'
# only in a window of its own that a person looks at
fits() {
  [ -t 0 ] && [ -t 1 ] || return 1
  case ${TERM:-dumb} in dumb|unknown|linux) return 1 ;; esac
  case ${TERM_PROGRAM:-} in vscode|zed) return 1 ;; esac
  [ -z "${SSH_CONNECTION:-}${SSH_TTY:-}${TERMINAL_EMULATOR:-}${INSIDE_EMACS:-}${NVIM:-}${VIM_TERMINAL:-}${ZED_TERM:-}" ] || return 1
  [ ! -e /run/.containerenv ] && [ ! -e /.dockerenv ] || return 1
  read -r s < "/proc/$pid/stat" || return 1
  set -f; set -- ${s##*) }; set +f; [ "$4" = "$pid" ] || return 1      # the first program in it, not a shell inside a shell
  read -r s < "/proc/$2/comm" || return 1
  case $s in dolphin|kate|kwrite|kdevelop|krusader|digikam|kile) return 1 ;; esac      # a small terminal inside a program
}
kb() { while read -r k n _; do case $k in MemTotal:) all=$n ;; MemAvailable:) free=$n; break ;; esac; done < /proc/meminfo; }
gb() { v=$((($1 * 10 + 524288) / 1048576)); [ $v -ge 100 ] && v=$(((v + 5) / 10)) || v="${v%?}$point${v#"${v%?}"}"; case $v in "$point"*) v=0$v ;; esac; }
fact() {
  v=
  case $1 in
    hello) case $hour in 0[5-9]|1[01]) v=$hello1 ;; 1[2-7]) v=$hello2 ;; *) v=$hello3 ;; esac ;;
    system) v=${m_system:-$system} ;;
    kernel) read -r v < /proc/sys/kernel/osrelease; [ "$v" != "${m_release:-}" ] || v=${m_kernel:-$v} ;;
    desktop|windows|shell|terminal|icons|packages|screen|processor|graphics) eval "v=\${m_$1:-}" ;;
    dots) v='●  ●  ●  ●  ●  ●  ●  ●' ;;
    uptime) read -r s _ < /proc/uptime; s=$((${s%.*} / 60)); [ $s -lt 1440 ] || v="$((s / 1440)) $days "; [ $s -lt 60 ] || v="$v$((s / 60 % 24)) $hours "; [ $s -ge 1440 ] || v="$v$((s % 60)) $minutes"; v=${v% } ;;
    memory) kb; gb $((all - free)); s=$v; gb "$all"; v="$s / $v GB" ;;
    disk) s=$(df -Pk "$HOME" 2>/dev/null); s=${s##*$nl}; set -f; set -- $s; set +f; gb "${2:-0}"; k=$v; gb "${4:-0}"; v="$v / $k GB $left" ;;
    battery) for s in /sys/class/power_supply/BAT*/capacity; do [ ! -r "$s" ] || { read -r v < "$s"; v="$v%"; break; }; done ;;
    updates) v=$updates ;;
    time) v=$now ;;
  esac
  [ -n "$v" ]
}
show() {
  fits || return
  s=$(stty size 2>/dev/null) || return; rows=${s% *} cols=${s#* }; [ "$rows" -gt 0 ] && [ "$cols" -gt 0 ] || return
  pic=full; case ${COLORTERM:-} in truecolor|24bit) ;; *) pic=256 ;; esac
  case ${LC_ALL:-${LC_CTYPE:-${LANG:-}}} in *[Uu][Tt][Ff]*) ;; *) pic=letters ;; esac
  [ -z "${NO_COLOR:-}" ] || pic=plain
  . "$t/$pic" || return
  [ "$rows" -ge $((h + 5)) ] && [ "$cols" -ge $((w + 4)) ] || return
  n=$h; set -- $facts; [ $# -le $n ] || n=$#
  # twice forked, so that it is nobody's job; without room below for the first commands it stays still
  [ "$move" = off ] || [ $((n + 10)) -gt "$rows" ] || (python3 -I -S "$dir/move.py" "$t/$pic" "$pid" "$cols" $((n + 6)) < /dev/null 2> /dev/null &)
  # the updates are read again only when there is something new
  c=${XDG_CACHE_HOME:-$HOME/.cache}/avela
  if [ "$c/updates.json" -nt "$t/news" ]; then python3 -I -S "$dir/news.py"; fi 2>/dev/null
  updates=; [ ! -r "$t/news" ] || . "$t/news"; [ ! -r "$t/machine" ] || . "$t/machine"; [ ! /var/lib/pacman/local -nt "$c/updates.json" ] || updates=      # something was installed since they were counted
  s=$(date "+%H|%j|%d%H|$date"); hour=${s%%|*} s=${s#*|}; nth=${s%%|*} s=${s#*|}; key=${s%%|*} now=${s#*|}; nth=${nth#0}; nth=${nth#0}
  case $hour in 23|0[0-5]) part=night ;; *) part=day ;; esac; eval "picture=\$$part"
  room=$((cols - w - 6)) lines= n=0
  for f in $facts; do
    fact "$f" || continue
    eval "l=\$l_$f"; [ $((${#l} + ${#v})) -le $room ] || continue      # what does not fit stays away
    case $f in hello) l="$c2$v$c0" ;; dots) l=$dots ;; *) l="$c1$l$c0$v" ;; esac; lines="$lines$l$nl" n=$((n + 1))
  done
  top=$(((h - n) / 2)) i=0 out=$nl; [ $top -ge 0 ] || top=0
  IFS=$nl; set -f
  for r in $picture; do
    [ $i -lt $top ] || [ -z "$lines" ] || { r="$r   ${lines%%$nl*}"; lines=${lines#*$nl}; }
    out="$out  $r$nl" i=$((i + 1))
  done
  while [ -n "$lines" ]; do out="$out  $blank   ${lines%%$nl*}$nl" lines=${lines#*$nl} i=$((i + 1)); done
  unset IFS; set +f
  if [ "${tips:-0}" -gt 0 ]; then
    n=$((nth % tips)); while IFS='|' read -r s l; do [ $n -gt 0 ] || break; n=$((n - 1)); done < "$t/tips"
    [ $((${#s} + ${#l} + ${#tip} + 5)) -gt "$cols" ] || out="$out$nl  $tip $c1$s$c0  $l$nl" i=$((i + 2))
  fi
  printf '%s\n' "$out"
  # what the computer is made of, looked up once an hour and after something was installed; the next terminal shows it
  [ "${m_made:-}" = "$key" ] && [ ! /var/lib/pacman/local -nt "$t/machine" ] || (python3 -I "$dir/greeting.py" machine > /dev/null 2>&1 < /dev/null &)
}
[ "$greeting" != pet ] || show
# another language, a changed drawing of your own, a new version of Avela: made anew for the next time
[ "$made" = "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" ] && [ ! "$own" -nt "$t/chosen" ] && [ ! "$dir/greeting.py" -nt "$t/chosen" ] && [ ! /etc/os-release -nt "$t/chosen" ] || (python3 -I "$dir/greeting.py" prepare > /dev/null 2>&1 < /dev/null &)
