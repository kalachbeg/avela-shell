"""Build the Avela icon theme."""
import json,os,re,shutil,subprocess,sys
os.chdir(os.path.dirname(os.path.abspath(__file__)))
import apps,sys_,pref,panel,tray,actions,brand_set,colour as c2
from fit16 import fit
from lib import svg
from packs import FILES,ROOM,SIZES
OWN=os.path.expanduser('~/.local/share/avela/icons')      # this user's part: the masters for the colour engine, the other styles, the marks of programs
T=os.path.expanduser('~/.local/share/icons/Avela'); N=T+'.new'; shutil.rmtree(N,ignore_errors=True)
def al(d,a):
    r=dict(d)
    for k,v in a.items():
        if k not in d: continue
        for x in v:
            if not x.endswith('-x') and x not in r: r[x]=d[k]
    return r
sets={'places':{**al(sys_.PL,sys_.PLA),**c2.P2},'mimes':{**sys_.M,**c2.M2},'devices':{**c2.D2,**al(sys_.D,sys_.DA)},'apps':{**c2.Z,**al(apps.A,apps.ALIAS)},'preferences':{**c2.S2,**al(pref.X,pref.XA)},'emblems':c2.E,'weather':c2.V}
SIGNS=brand_set.drawings('matte'); sets['preferences'].update(SIGNS)      # the signs of the settings, one family in the chosen colour
for d in ('devices','apps'):       # a few of these names were drawn among the devices and programs, and those folders are searched first
    for k in SIGNS: sets[d].pop(k,None)
for k in sets['places']:       # small folder signs for every special folder
    if k.startswith('folder') and k+'-symbolic' not in panel.N: actions.A.setdefault(k+'-symbolic',actions.FOL)
BOX={'emblems':22}         # drawn on this grid, the others on 48
seen=set(); tot=0
subprocess.run([sys.executable,'packs.py',OWN,*os.environ.get('AVELA_PACKS','').split()],check=True)      # the packs of icons, ready beside the theme; only some of them at the very first login (session/prepare)
first={}
def put(d,k,t):            # the same drawing under another name is only a link
    global tot
    seen.add(k); tot+=1; p=f'{N}/{d}/{k}.svg'; o=first.setdefault((d,t),k)
    if o==k: open(p,'w').write(t)
    else: os.symlink(o+'.svg',p)
for d in sets:
    os.makedirs(f'{N}/{d}/scalable')
    for k,v in sets[d].items():
        if k not in seen: put(f'{d}/scalable',k,svg(v,BOX.get(d,48)))
TINT=lambda v:re.sub(r'(<[^>]*fill="none"[^>]*stroke="currentColor") class="ColorScheme-Text',r'\1 class="ColorScheme-Text stroke foreground-stroke transparent-fill',v.replace('="currentColor"','="currentColor" class="ColorScheme-Text"'))      # the last three tell GTK that these are lines, or it fills them
def line(v,n,at=0): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{at} {at} {n} {n}" width="{n}" height="{n}"><style id="current-color-scheme" type="text/css">.ColorScheme-Text {{ color: #f0eae2; }}</style><g class="ColorScheme-Text" color="#f0eae2">{TINT(v)}</g></svg>'
for d,s in(('status',panel.N),('actions',actions.A)):
    for n in(16,18,20,22): os.makedirs(f'{N}/{d}/{n}')
    small={v:panel.S.get(v) or fit(v) for v in set(s.values())}
    for k,v in s.items():
        if k in seen: continue
        # 18 is the small drawing with air around it, 20 the large one without its margin: both stay on whole pixels
        put(f'{d}/16',k,line(small[v],16)); put(f'{d}/18',k,line(small[v],18,-1)); put(f'{d}/20',k,line(v,20,1)); put(f'{d}/22',k,line(v,22)); tot-=3
STYLE=[('places','Places'),('mimes','MimeTypes'),('devices','Devices'),('apps','Applications'),('preferences','Categories')]      # the colour engine fills these with the chosen style; Qt sorts the folders by name, so it has to be a capital
for d,_ in STYLE: os.makedirs(f'{N}/Style/{d}/scalable')
try: now=json.load(open(os.path.expanduser('~/.config/avela-color.json'))).get('style')
except (OSError,ValueError): now=None
now=now if os.path.isdir(f'{OWN}/brands/{now}') else 'clear' if now=='glass' else 'normal'
os.symlink(f'{OWN}/brands/{now}',N+'/Brand'); os.symlink(f'{OWN}/plates/{now}',N+'/Plate'); os.symlink(f'{OWN}/small/{now}',N+'/Small')      # the colour engine turns these to the chosen style
SMALL=[(f'Small/{k}/{s}',c) for k,c in (('places','Places'),('devices','Devices')) for v in ROOM.values() for s in v]+[(f'Small/mimes/{s}','MimeTypes') for s in FILES]+[('Small/emblems/scalable','Emblems')]      # first of all: folders and drives that were drawn for small sizes
dirs=SMALL+[(f'Brand/{s}','Applications') for s in (*map(str,SIZES),'scalable')]+[(f'Style/{d}/scalable',c) for d,c in STYLE]+[(f'Plate/{s}','Applications') for s in (*map(str,SIZES),'scalable')]+[('apps/scalable','Applications'),('places/scalable','Places'),('mimes/scalable','MimeTypes'),('devices/scalable','Devices'),('preferences/scalable','Categories'),('emblems/scalable','Emblems'),('weather/scalable','Status')]+[(f'{d}/{n}',c) for n in(16,18,20,22) for d,c in(('status','Status'),('actions','Actions'))]
more='Conflux,' if any(os.path.isdir(d+'/icons/Conflux') for d in (os.path.expanduser('~/.local/share'),'/usr/share')) else ''      # for what we have no picture of, when it is here
o='[Icon Theme]\nName=Avela\nComment=The icons of the Avela desktop\nInherits='+more+'breeze-dark,hicolor\nExample=folder\nFollowsColorScheme=true\nDirectories='+','.join(d for d,_ in dirs)+'\n'
for d,c in dirs:
    if d.startswith('Small'):
        o+=f'\n[{d}]\nContext={c}\n'+('Size=8\nMinSize=8\nMaxSize=256\nType=Scalable\n' if d.endswith('scalable') else f'Size={d[-2:]}\nMinSize={8 if d[-2:]=="16" else 19}\nMaxSize={18 if d[-2:]=="16" else 26}\nType=Scalable\n' if 'mimes' in d else f'Size={d[-2:]}\nType=Fixed\n'); continue
    if d[-3:] in('/16','/18','/20'): o+=f'\n[{d}]\nContext={c}\nSize={d[-2:]}\nType=Fixed\n'; continue
    if d.startswith(('Brand','Plate')):
        s=d[6:]; low,high=(SIZES[-1]+1,1024) if s=='scalable' else (([7]+list(SIZES))[SIZES.index(int(s))]+1,s); o+=f'\n[{d}]\nContext={c}\nSize={64 if s=="scalable" else s}\nMinSize={low}\nMaxSize={high}\nType=Scalable\n'; continue
    o+=f'\n[{d}]\nContext={c}\nSize={22 if d.endswith("/22") else 64 if d.startswith('Style') else 48}\nMinSize=8\nMaxSize=1024\nType=Scalable\n'
if os.path.isdir(T+'/Style'): shutil.copytree(T+'/Style',N+'/Style',symlinks=True,dirs_exist_ok=True)      # until the colour engine paints them anew: a program that looks in between would remember that they are missing
for d,_ in STYLE:       # what an earlier version drew and the packs do not have would stay in its old look for ever
    keep=set(os.listdir(f'{OWN}/styles/normal/masters/{d}/scalable'))
    for f in os.listdir(f'{N}/Style/{d}/scalable'):
        if f not in keep: os.remove(f'{N}/Style/{d}/scalable/{f}')
open(N+'/index.theme','w').write(o); O=T+'.old'; shutil.rmtree(O,ignore_errors=True); os.path.exists(T) and shutil.move(T,O); os.rename(N,T); shutil.rmtree(O,ignore_errors=True); print(tot,'icons')
if os.environ.get('AVELA_SIGNS_ONLY'): sys.exit()      # for the login screen: it shows no programs
K=OWN+'/masters'; shutil.rmtree(K,ignore_errors=True); fam='a88560 b28d66 866a4d c4a27c 86694d 5f4a37'.split(); full=re.compile(r'/(places|mimes|devices|apps|preferences)/')      # every colour in these can follow
for r,ds,fs in os.walk(T):
    if r==T and 'Style' in ds: ds.remove('Style')
    for f in fs:
        p=os.path.join(r,f)
        if os.path.islink(p): continue
        if f.endswith('.svg') and (full.search(p[len(T):]) or any(x in open(p).read() for x in fam)):
            q=os.path.join(K,os.path.relpath(p,T)); os.makedirs(os.path.dirname(q),exist_ok=True); shutil.copy(p,q)
subprocess.run([sys.executable,'plates.py'])      # programs nobody drew for get a plate round their own icon
subprocess.run([sys.executable,'packed.py',OWN,os.path.basename(os.readlink(T+'/Brand'))])      # the packs not in use lie in one file each
if not os.environ.get('AVELA_NO_APPLY'): subprocess.run(['../color/avela-color','--force'])
