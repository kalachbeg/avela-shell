#!/bin/bash
# The Helium browser makes its tones from Avela's colour, also when that changes. It takes them while it is closed.
#   helium.sh on|off|status      off: the colours it had before
set -u
here=$(dirname "$(dirname "$(readlink -f "$0")")"); d=${XDG_CONFIG_HOME:-$HOME/.config}/net.imput.helium; f=$d/Default/Preferences
[ -f "$f" ] || { echo "Open Helium once first." >&2; exit 1; }
closed() { [ ! -L "$d/SingletonLock" ] || { echo "Close Helium first." >&2; exit 1; }; }
case ${1:-} in
  on)
    [ ! -e "$d/avela" ] || exit 0
    closed; python3 -I - "$f" > "$d/avela.new" <<'P' && mv "$d/avela.new" "$d/avela" || { rm -f "$d/avela.new"; exit 1; }
import json,sys
s=json.load(open(sys.argv[1],encoding='utf-8')); print(json.dumps({'browser':s.get('browser',{}).get('theme'),'extensions':s.get('extensions',{}).get('theme')}))
P
    "$here/color/avela-color" again gtk ;;
  off)
    [ -e "$d/avela" ] || exit 0
    closed; python3 -I - "$f" "$d/avela" <<'P' && rm -f "$d/avela" ;;
import json,os,sys
f,kept=sys.argv[1:]; s=json.load(open(f,encoding='utf-8'))
try: old=json.load(open(kept,encoding='utf-8'))
except ValueError: old={}
for part in ('browser','extensions'):
    if old.get(part) is None: s.get(part,{}).pop('theme',None)
    else: s.setdefault(part,{})['theme']=old[part]
    if s.get(part)=={}: del s[part]
t=f+'.avela-new'
with os.fdopen(os.open(t,os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o600),'w',encoding='utf-8') as o: json.dump(s,o,ensure_ascii=False,separators=(',',':'))
os.replace(t,f)
P
  status) if [ -e "$d/avela" ]; then echo on; else echo off; fi ;;
  *) sed -n '2,3p' "$0" | cut -c3-; exit 1 ;;
esac
