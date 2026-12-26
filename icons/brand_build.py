"""Build the marks of programs in the four packs.
usage: brand_build.py <output folder>      gives <folder>/<pack>/scalable and <folder>/<pack>/small (for 16 and 22 px)"""
import os,sys,shutil
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
if len(sys.argv)<2: sys.exit(__doc__)
import brand,brand_packs
import brand_web,brand_dev,brand_office,brand_media,brand_games,brand_tools
import apps,colour
OURS=set(apps.A)|set(colour.Z)|{x for k,v in apps.ALIAS.items() if k in apps.A for x in v}      # what the desktop draws itself (files, settings, Discover ...) keeps the style's own picture in the chosen colour
OUT=os.path.abspath(sys.argv[1]); n=0
for pack in brand_packs.PACKS:
    shutil.rmtree(f'{OUT}/{pack}',ignore_errors=True)
    for size,small in (('scalable',False),('small',True)):
        d=f'{OUT}/{pack}/{size}'; os.makedirs(d)
        for k,b in brand.B.items():
            names=[x for x in [k]+brand.NAMES[k] if x not in OURS]
            if not names: continue
            open(f'{d}/{names[0]}.svg','w').write(brand_packs.icon(pack,k,b,small)); n+=1
            for x in names[1:]:
                if not os.path.lexists(f'{d}/{x}.svg'): os.symlink(names[0]+'.svg',f'{d}/{x}.svg')
print(n//8,'marks,',n,'drawings in',OUT)
