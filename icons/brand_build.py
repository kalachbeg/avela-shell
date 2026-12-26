"""Build the marks of programs in the four packs.
usage: brand_build.py <output folder>      gives <folder>/<pack>/scalable and <folder>/<pack>/small (for 16 and 22 px)"""
import os,sys,shutil
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
if len(sys.argv)<2: sys.exit(__doc__)
import brand,brand_packs
import brand_web,brand_dev,brand_office,brand_media,brand_games,brand_tools,brand_set
OUT=os.path.abspath(sys.argv[1]); n=0
for pack in brand_packs.PACKS:
    shutil.rmtree(f'{OUT}/{pack}',ignore_errors=True)
    for size,small in (('scalable',False),('small',True)):
        d=f'{OUT}/{pack}/{size}'; os.makedirs(d)
        for k,b in brand.B.items():
            open(f'{d}/{k}.svg','w').write(brand_packs.icon(pack,k,b,small)); n+=1
            for x in brand.NAMES[k]:
                if not os.path.lexists(f'{d}/{x}.svg'): os.symlink(k+'.svg',f'{d}/{x}.svg')
print(len(brand.B),'marks,',n,'drawings in',OUT)
