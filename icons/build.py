"""Build the Avela icon theme. Optional: run logos.sh first to add the logos of installed programs."""
import os,shutil,subprocess,sys
os.chdir(os.path.dirname(os.path.abspath(__file__)))
import apps,sys_,pref,panel
from lib import svg
T=os.path.expanduser('~/.local/share/icons/Avela'); N=T+'.new'; shutil.rmtree(N,ignore_errors=True)
def al(d,a):
    r=dict(d)
    for k,v in a.items():
        if k not in d: continue
        for x in v:
            if not x.endswith('-x') and x not in r: r[x]=d[k]
    return r
sets={'places':al(sys_.PL,sys_.PLA),'mimes':sys_.M,'devices':al(sys_.D,sys_.DA),'apps':al(apps.A,apps.ALIAS),'preferences':al(pref.X,pref.XA)}
seen=set(); tot=0
SZ=(16,22,24,32,48,64,96,128,256); jobs=[]
for s in SZ: os.makedirs(f'{N}/logo/{s}')
for f in sorted(os.listdir('logos')) if os.path.isdir('logos') else []:
    k=f[:-4]; names=[k]+[x for x in apps.ALIAS.get(k,[]) if not x.endswith('-x')]; seen.update(names); tot+=len(names)
    jobs.append(subprocess.Popen(['magick','logos/'+f]+sum([['(','+clone','-filter','Lanczos','-resize',f'{s}x{s}','-write',f'{N}/logo/{s}/{f}','+delete',')'] for s in SZ],[])+['null:']))
    if len(jobs)>=8: [j.wait() for j in jobs]; jobs=[]
    links=[(s,x,f) for s in SZ for x in names[1:]]
    for s,x,_ in links: os.symlink(f,f'{N}/logo/{s}/{x}.png')
[j.wait() for j in jobs]
for d in('apps','places','mimes','devices','preferences'):
    os.makedirs(f'{N}/{d}/scalable')
    for k,v in sets[d].items():
        if k in seen: continue
        seen.add(k); tot+=1; open(f'{N}/{d}/scalable/{k}.svg','w').write(svg(v))
os.makedirs(N+'/status/22')
for k,v in panel.N.items():
    if k in seen: print('skipped, exists already:',k); continue
    tot+=1; open(f'{N}/status/22/{k}.svg','w').write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 22 22" width="22" height="22"><style id="current-color-scheme" type="text/css">.ColorScheme-Text { color: #f0eae2; }</style><g class="ColorScheme-Text" color="#f0eae2">'+v.replace('fill="currentColor"','fill="currentColor" class="ColorScheme-Text"').replace('stroke="currentColor"','stroke="currentColor" class="ColorScheme-Text"')+'</g></svg>')
dirs=[(f'logo/{s}','Applications') for s in SZ]+[('apps/scalable','Applications'),('places/scalable','Places'),('mimes/scalable','MimeTypes'),('devices/scalable','Devices'),('preferences/scalable','Categories'),('status/22','Status')]
o='[Icon Theme]\nName=Avela\nComment=Matte icons\nInherits=Conflux,breeze-dark,hicolor\nExample=folder\nFollowsColorScheme=true\nDirectories='+','.join(d for d,_ in dirs)+'\n'
for d,c in dirs:
    if d.startswith('logo'): o+=f'\n[{d}]\nContext={c}\nSize={d[5:]}\nType=Fixed\n'; continue
    o+=f'\n[{d}]\nContext={c}\nSize={22 if d[:2]=="st" else 48}\nMinSize=8\nMaxSize=1024\nType=Scalable\n'
open(N+'/index.theme','w').write(o); O=T+'.old'; shutil.rmtree(O,ignore_errors=True); os.path.exists(T) and os.rename(T,O); os.rename(N,T); shutil.rmtree(O,ignore_errors=True); print(tot,'icons')
K='masters'; shutil.rmtree(K,ignore_errors=True); fam='a88560 b28d66 866a4d c4a27c 86694d 5f4a37'.split(); paper='f4e9d9 c9baa5 b8b0a4 a3968a'.split()
for r,_,fs in os.walk(T):
    for f in fs:
        p=os.path.join(r,f)
        if os.path.islink(p): continue
        if (f.endswith('.svg') and any(x in open(p).read() for x in (fam+paper if '/mimes/' in p else fam))) or f in('plasmadiscover.png','org.kde.dolphin.png'):
            q=os.path.join(K,os.path.relpath(p,T)); os.makedirs(os.path.dirname(q),exist_ok=True); shutil.copy(p,q)
if not os.environ.get('AVELA_NO_APPLY'): subprocess.run([os.path.expanduser('~/.local/share/avela/color/avela-color'),'--force'])
