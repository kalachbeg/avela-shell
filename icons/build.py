"""Build the Avela icon theme."""
import json,os,re,shutil,subprocess,sys
os.chdir(os.path.dirname(os.path.abspath(__file__)))
import apps,sys_,pref,panel,tray,actions,brand_set,colour as c2
from fit16 import fit
from lib import svg
OWN=os.path.expanduser('~/.local/share/avela/icons')      # this user's part: toned logos, and the masters for the colour engine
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
SZ=(16,22,24,32,48,64,96,128,256); jobs=[]
for s in SZ: os.makedirs(f'{N}/logo/{s}')
for f in sorted(os.listdir(OWN+'/logos')) if os.path.isdir(OWN+'/logos') else []:
    k=f[:-4]; names=[k]+[x for x in apps.ALIAS.get(k,[]) if not x.endswith('-x')]; seen.update(names); tot+=len(names)
    jobs.append(subprocess.Popen(['magick',f'{OWN}/logos/{f}']+sum([['(','+clone','-filter','Lanczos','-resize',f'{s}x{s}','-write',f'{N}/logo/{s}/{f}','+delete',')'] for s in SZ],[])+['null:']))
    if len(jobs)>=8: [j.wait() for j in jobs]; jobs=[]
    links=[(s,x,f) for s in SZ for x in names[1:]]
    for s,x,_ in links: os.symlink(f,f'{N}/logo/{s}/{x}.png')
[j.wait() for j in jobs]
for n,b in (('drawn','drawn_build.py'),('gloss','gloss_build.py'),('glass','gloss_build.py')):       # the other styles, each with its own masters
    if os.path.exists(b): subprocess.run([sys.executable,b,f'{OWN}/styles/{n}',n],check=True)
subprocess.run([sys.executable,'brand_build.py',OWN+'/brands'],check=True)      # the marks of programs, ready in every style
# a logo with the name of something a style draws goes aside: a finished size would be found before the style
drawn={f[:-4] for n in ('drawn','gloss','glass') for r,_,fs in os.walk(f'{OWN}/styles/{n}/masters') for f in fs}-{'steam','vlc'}
os.makedirs(N+'/toned/64')
for s in SZ:
    d=f'{N}/logo/{s}'; ours=[f for f in os.listdir(d) if f[:-4] in drawn]
    for f in os.listdir(d):
        p=f'{d}/{f}'
        if os.path.islink(p) and os.readlink(p)[:-4] in drawn: t=os.path.realpath(p); os.remove(p); shutil.copy(t,p)
    for f in ours:
        if s==64: shutil.copy(f'{d}/{f}',f'{N}/toned/64/{f}')
    for f in ours: os.remove(f'{d}/{f}')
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
for p in [f'{N}/Style/{d}/scalable/{k}.svg' for d in ('devices','apps') for k in SIGNS]:       # what was copied under a name that is a sign now would be found before the sign
    if os.path.lexists(p): os.remove(p)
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
now=now if os.path.isdir(f'{OWN}/brands/{now}') else 'matte'
os.symlink(f'{OWN}/brands/{now}',N+'/Brand'); os.symlink(f'{OWN}/plates/{now}',N+'/Plate')      # the colour engine turns these to the chosen style
dirs=[('Brand/small','Applications'),('Brand/scalable','Applications')]+[(f'Style/{d}/scalable',c) for d,c in STYLE]+[('Plate/scalable','Applications')]+[(f'logo/{s}','Applications') for s in SZ]+[('apps/scalable','Applications'),('places/scalable','Places'),('mimes/scalable','MimeTypes'),('devices/scalable','Devices'),('preferences/scalable','Categories'),('emblems/scalable','Emblems'),('weather/scalable','Status')]+[(f'{d}/{n}',c) for n in(16,18,20,22) for d,c in(('status','Status'),('actions','Actions'))]
o='[Icon Theme]\nName=Avela\nComment=Matte icons\nInherits=Conflux,breeze-dark,hicolor\nExample=folder\nFollowsColorScheme=true\nDirectories='+','.join(d for d,_ in dirs)+'\n'
for d,c in dirs:
    if d.startswith('logo'): o+=f'\n[{d}]\nContext={c}\nSize={d[5:]}\nType=Fixed\n'; continue
    if d[-3:] in('/16','/18','/20'): o+=f'\n[{d}]\nContext={c}\nSize={d[-2:]}\nType=Fixed\n'; continue
    if d.startswith('Brand'): o+=f'\n[{d}]\nContext={c}\n'+('Size=16\nMinSize=8\nMaxSize=24' if d.endswith('small') else 'Size=64\nMinSize=25\nMaxSize=1024')+'\nType=Scalable\n'; continue
    o+=f'\n[{d}]\nContext={c}\nSize={22 if d.endswith("/22") else 64 if d.startswith('Style') else 48}\nMinSize=8\nMaxSize=1024\nType=Scalable\n'
if os.path.isdir(T+'/Style'): shutil.copytree(T+'/Style',N+'/Style',symlinks=True,dirs_exist_ok=True)      # until the colour engine paints them anew: a program that looks in between would remember that they are missing
open(N+'/index.theme','w').write(o); O=T+'.old'; shutil.rmtree(O,ignore_errors=True); os.path.exists(T) and shutil.move(T,O); os.rename(N,T); shutil.rmtree(O,ignore_errors=True); print(tot,'icons')
K=OWN+'/masters'; shutil.rmtree(K,ignore_errors=True); fam='a88560 b28d66 866a4d c4a27c 86694d 5f4a37'.split(); full=re.compile(r'/(places|mimes|devices|apps|preferences)/')      # every colour in these can follow
for r,ds,fs in os.walk(T):
    if r==T and 'Style' in ds: ds.remove('Style')
    for f in fs:
        p=os.path.join(r,f)
        if os.path.islink(p): continue
        if (f.endswith('.svg') and (full.search(p[len(T):]) or any(x in open(p).read() for x in fam))) or f in('plasmadiscover.png','org.kde.dolphin.png'):
            q=os.path.join(K,os.path.relpath(p,T)); os.makedirs(os.path.dirname(q),exist_ok=True); shutil.copy(p,q)
subprocess.run([sys.executable,'plates.py'])      # programs nobody drew for get a plate round their own icon
if not os.environ.get('AVELA_NO_APPLY'): subprocess.run(['../color/avela-color','--force'])
