"""Build the glossy theme: masters in the accent family's base colours for the colour engine, and the theme itself in the default green.
usage: gloss_build.py <output folder>"""
import os,sys,shutil
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
if len(sys.argv)<2: sys.exit(__doc__)
import gloss
from glossm import svg,retint
OUT=os.path.abspath(sys.argv[1]); T,MS=OUT+'/Avela-Gloss',OUT+'/masters'
for q in (T,MS): shutil.rmtree(q,ignore_errors=True)
CTX={'places':'Places','mimes':'MimeTypes','devices':'Devices','apps':'Applications','preferences':'Categories'}; n=0
for d,icons in gloss.SETS.items():
    for q in (T,MS): os.makedirs(f'{q}/{d}/scalable')
    first={}
    for k,v in icons.items():           # the same drawing under another name is only a link
        o=first.setdefault(v,k); n+=1
        for root,t in ((MS,svg(v)),(T,retint(svg(v)))):
            q=f'{root}/{d}/scalable/{k}.svg'
            if o==k: open(q,'w').write(t)
            else: os.symlink(o+'.svg',q)
o='[Icon Theme]\nName=Avela Gloss\nComment=Glossy icons\nInherits=Avela,breeze-dark,hicolor\nExample=folder\nDirectories='+','.join(f'{d}/scalable' for d in gloss.SETS)+'\n'
for d in gloss.SETS: o+=f'\n[{d}/scalable]\nContext={CTX[d]}\nSize=48\nMinSize=8\nMaxSize=1024\nType=Scalable\n'
open(T+'/index.theme','w').write(o); print(n,'names in',T)
