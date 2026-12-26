#!/usr/bin/env python3
"""Read (no arguments) or change (key value) the settings shown in the settings app."""
import json, os, platform, re, shutil, subprocess, sys
QDBUS=shutil.which('qdbus6') or 'qdbus-qt6'      # its name in Fedora
def out(*c):
    try: return subprocess.run(c,capture_output=True,text=True,timeout=6).stdout.strip()
    except (OSError,subprocess.TimeoutExpired): return ''
# key: file, groups, name, default, allowed pattern
K={'anim':('kdeglobals',['KDE'],'AnimationDurationFactor','1',r'0|[0-3](\.\d+)?'),
   'single':('kdeglobals',['KDE'],'SingleClick','false','true|false'),
   'popup':('plasmanotifyrc',['Notifications'],'PopupPosition','CloseToWidget','CloseToWidget|TopLeft|TopCenter|TopRight|BottomLeft|BottomCenter|BottomRight'),
   'night':('kwinrc',['NightColor'],'Active','false','true|false'),
   'nighttemp':('kwinrc',['NightColor'],'NightTemperature','4500',r'[1-6]\d{3}'),
   'nightmode':('kwinrc',['NightColor'],'Mode','DarkLight','Constant|DarkLight'),
   'screenoff':('powerdevilrc',['AC','Display'],'TurnOffDisplayIdleTimeoutSec','600',r'-1|\d{2,5}'),
   'suspend':('powerdevilrc',['AC','SuspendAndShutdown'],'AutoSuspendAction','1','0|1'),
   'suspendsec':('powerdevilrc',['AC','SuspendAndShutdown'],'AutoSuspendIdleTimeoutSec','900',r'\d{2,5}'),
   'autolock':('kscreenlockerrc',['Daemon'],'Autolock','true','true|false'),
   'locktime':('kscreenlockerrc',['Daemon'],'Timeout','5',r'\d{1,3}')}
def grp(g): return [x for a in g for x in ('--group',a)]
LANG=(os.environ.get('LC_ALL') or os.environ.get('LC_MESSAGES') or os.environ.get('LANG') or 'en')[:2]
KW='org.kde.KWin'; ID='org.kde.KWin.InputDevice'
def pointers():
    l=out(QDBUS,KW,'/org/kde/KWin/InputDevice','org.freedesktop.DBus.Properties.Get','org.kde.KWin.InputDeviceManager','devicesSysNames').split()
    return [d for d in l if re.fullmatch(r'event\d+',d) and out(QDBUS,KW,f'/org/kde/KWin/InputDevice/{d}',ID+'.pointer')=='true']
def dev(d,k,*v): return out(QDBUS,KW,f'/org/kde/KWin/InputDevice/{d}',f'{ID}.{k}',*v)
if len(sys.argv)==3:
    k,v=sys.argv[1:]
    if k in K:
        f,g,n,_,rx=K[k]
        if not re.fullmatch(rx,v): sys.exit('invalid value')
        subprocess.run(['kwriteconfig6','--notify','--file',f,*grp(g),'--key',n,'--',v])
        if g[0]=='AC': subprocess.run(['kwriteconfig6','--notify','--file',f,*grp(['Battery',*g[1:]]),'--key',n,'--',v])
        if f=='powerdevilrc': out(QDBUS,'org.kde.Solid.PowerManagement','/org/kde/Solid/PowerManagement','org.kde.Solid.PowerManagement.reparseConfiguration'); out(QDBUS,'org.kde.Solid.PowerManagement','/org/kde/Solid/PowerManagement','org.kde.Solid.PowerManagement.refreshStatus')
        if f=='kscreenlockerrc': out(QDBUS,'org.freedesktop.ScreenSaver','/ScreenSaver','org.kde.screensaver.configure')
        if k in('anim','single'): out('dbus-send','--session','--type=signal','/KGlobalSettings','org.kde.KGlobalSettings.notifyChange','int32:3','int32:0')
    elif k=='mousespeed' and re.fullmatch(r'-?[01](\.\d+)?',v) and -1<=float(v)<=1: [dev(d,'pointerAcceleration',v) for d in pointers()]
    elif k in('mousenatural','mouseflat') and v in('true','false'):
        for d in pointers():
            if k=='mousenatural': dev(d,'naturalScroll',v)
            else: dev(d,'pointerAccelerationProfileFlat' if v=='true' else 'pointerAccelerationProfileAdaptive','true')
    else: sys.exit('unknown key')
    sys.exit()
r={k:out('kreadconfig6','--file',f,*grp(g),'--key',n,'--default',d) for k,(f,g,n,d,_) in K.items()}
p=pointers(); r['mousespeed']=float(dev(p[0],'pointerAcceleration') or 0) if p else 0; r['mousenatural']=dev(p[0],'naturalScroll')=='true' if p else False; r['mouseflat']=dev(p[0],'pointerAccelerationProfileFlat')=='true' if p else False
try: r['screens']=[{'name':o['name'],'mode':next((m['name'] for m in o['modes'] if m['id']==o['currentModeId']),''),'scale':o['scale']} for o in json.loads(out('kscreen-doctor','-j'))['outputs'] if o['enabled']]
except (ValueError,KeyError): r['screens']=[]
rd=lambda p: open(p).read() if os.path.exists(p) else ''
cpu=re.search(r'model name\s*: (.*)',rd('/proc/cpuinfo')); mem=re.search(r'MemTotal:\s+(\d+)',rd('/proc/meminfo')); st=os.statvfs('/')
up=int(float(rd('/proc/uptime').split()[0])); kb=out('kreadconfig6','--file','kxkbrc','--group','Layout','--key','LayoutList')
r['info']=[['Computer',platform.node()],['Processor',re.sub(r'\((R|TM)\)','',cpu[1]) if cpu else ''],['Graphics',out('nvidia-smi','--query-gpu=name','--format=csv,noheader')],['Memory',f"{int(mem[1])/1048576:.0f} GB" if mem else ''],['Disk',f"{(st.f_blocks-st.f_bfree)*st.f_frsize/1e9:.0f} / {st.f_blocks*st.f_frsize/1e9:.0f} GB"],['Kernel',platform.release()],['Plasma',out('plasmashell','--version').split()[-1:] and out('plasmashell','--version').split()[-1]],['Uptime',f'{up//3600} h {up%3600//60} min']]
r['layouts']=kb
def title(k,d):
    e=dict(re.findall(r'^(Name|Name\[\w+\]|Icon)=(.*)$',rd(f'/usr/share/applications/{k}.desktop'),re.M))
    n=e.get(f'Name[{LANG}]') or e.get('Name') or d
    return [n, '' if 'No desc' in d or d==n else d, e.get('Icon','preferences-system')]
m=[]
for ln in out('kcmshell6','--list').split('\n'):
    x=re.match(r'(kcm_\w+)\s+- (.*)',ln)
    if x and 'mobile' not in x[1] and x[1]!='kcm_qtquicksettings': m.append([x[1],*title(x[1],x[2])])
r['modules']=sorted(m,key=lambda x:x[1].lower())
print(json.dumps(r))
