"""Build the four packs of icons out of the pictures in packs/: normal, light, dark and clear glass.
usage: packs.py <output folder>
gives <folder>/styles/<pack>/masters/<kind>/scalable    folders, devices, settings, files
      <folder>/styles/<pack>/tint                       the folders as pictures, for the colour engine to turn
      <folder>/brands/<pack>/{small,dock,mid,scalable}     programs and settings, for up to 24, 32 and 48 px, and above
clear/small has drawings of its own for the first three sizes: a fine rim and glints of light break up at that size
packs/names.txt has a line for every picture: its kind, its file and the other names it goes by.
The pictures end up inside SVG files: that way a name keeps its place in the theme whatever it is drawn with."""
import base64,glob,os,shutil,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=HERE+'/packs'
PACKS=('normal','light','dark','clear')
KINDS=('places','devices','preferences','apps','mimes')
SIZE={'small':48,'dock':60,'mid':96,'scalable':192}; STYLE=128      # how many pixels each holds: twice what is shown most, so that every pixel is made of whole ones
TINY=('small','dock','mid'); BIN=('avela-trash','avela-trash-full')      # the bin of the dock lies on a plate like the programs; glass has it drawn, in the other packs the colour engine makes it
COLOURS={'black':'35,0,0','grey':'95,0,0','white':'190,0,0','blue':'118,120,-41','cyan':'150,115,-75','green':'115,95,-128','yellow':'205,150,140','orange':'165,150,121','red':'112,125,92','magenta':'135,125,52','violet':'100,100,0','brown':'80,65,122'}      # folder-red and the like: light, strength and turn of the violet one
def names():
    r={}
    for l in open(SRC+'/names.txt'):
        kind,first,*more=l.split(); r.setdefault(kind,{})[first]=more
    return r
def svg(png,n=64):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 {n} {n}" width="{n}" height="{n}"><image width="{n}" height="{n}" '
            'xlink:href="data:image/png;base64,'+base64.b64encode(open(png,'rb').read()).decode()+'"/></svg>')
def turned(v):
    """light, strength and a turn in degrees, as ImageMagick wants them"""
    b,s,h=map(float,v.split(',')); return f'{b:.0f},{s:.0f},{100+((h+180)%360-180)/1.8:.1f}'
def pictures(files,to,px,*how):
    os.makedirs(to,exist_ok=True); subprocess.run(['magick','mogrify','-path',to,'-format','png','-filter','Lanczos','-resize',f'{px}x{px}',*how,'-define','png:exclude-chunks=date,time','-strip',*files],check=True)
def pack(p,out,known):
    tmp=f'{out}/styles/.{p}'; n=0; shutil.rmtree(tmp,ignore_errors=True)
    src=lambda k: f'{SRC}/{p}/{k}' if os.path.isdir(f'{SRC}/{p}/{k}') else f'{SRC}/normal/{k}'      # white paper is white in the light pack too
    st,br=f'{out}/styles/{p}.new',f'{out}/brands/{p}.new'
    for d in (st,br): shutil.rmtree(d,ignore_errors=True); os.makedirs(d)
    def write(d,pics):
        nonlocal n; os.makedirs(d)
        for k,more in pics:
            open(f'{d}/{k}.svg','w').write(svg(f'{tmp}/{k}.png')); n+=1
            for x in more:
                if not os.path.lexists(f'{d}/{x}.svg'): os.symlink(k+'.svg',f'{d}/{x}.svg')
    for k in KINDS:
        pictures(sorted(glob.glob(src(k)+'/*.webp')),tmp,STYLE)
        d=f'{st}/masters/{k}/scalable'; write(d,known[k].items())
        if k=='places':       # a colour of its own instead of another name for the plain folder
            for c in COLOURS:
                if os.path.lexists(f'{d}/folder-{c}.svg'): os.remove(f'{d}/folder-{c}.svg')
        if k=='places' and p!='clear':
            shutil.copytree(tmp,st+'/tint')
            for c,v in COLOURS.items(): subprocess.run(['magick',tmp+'/folder.png','-modulate',turned(v),'-strip',f'{tmp}/c.png'],check=True); open(f'{d}/folder-{c}.svg','w').write(svg(tmp+'/c.png'))
        elif k=='places':
            for c in COLOURS: os.symlink('folder.svg',f'{d}/folder-{c}.svg')      # glass has no colour
        shutil.rmtree(tmp)
    for s,px in SIZE.items():
        want=dict(known['programs']); files={k:f"{src('programs')}/{k}.webp" for k in want}
        for k,v in known['preferences'].items(): want.setdefault(k,v); files.setdefault(k,f"{src('preferences')}/{k}.webp")
        for k in BIN:
            if os.path.exists(f'{SRC}/{p}/small/{k}.webp'): want[k]=(); files[k]=f'{SRC}/{p}/small/{k}.webp'
        if s in TINY: files={k:f'{SRC}/{p}/small/{k}.webp' if os.path.exists(f'{SRC}/{p}/small/{k}.webp') else f for k,f in files.items()}
        pictures(sorted(files.values()),tmp,px); write(f'{br}/{s}',want.items()); shutil.rmtree(tmp)
    pictures([f'{SRC}/{p}/plate.webp'],br,192)
    if os.path.exists(f'{SRC}/{p}/small/plate.webp'): pictures([f'{SRC}/{p}/small/plate.webp'],br+'/tiny',192)
    for d in (st,br):
        to=d[:-4]; shutil.rmtree(to+'.old',ignore_errors=True)
        if os.path.exists(to): os.rename(to,to+'.old')
        os.rename(d,to); shutil.rmtree(to+'.old',ignore_errors=True)
    return n
if __name__=='__main__':
    if len(sys.argv)<2: sys.exit(__doc__)
    out=os.path.abspath(sys.argv[1]); known=names()
    for d in ('styles','brands'): os.makedirs(f'{out}/{d}',exist_ok=True)
    with ThreadPoolExecutor(4) as e: print(sum(e.map(lambda p: pack(p,out,known),PACKS)),'drawings in four packs')
    for d in ('styles','brands'):       # packs of an earlier version
        for old in ('matte','gloss','drawn','glass'): shutil.rmtree(f'{out}/{d}/{old}',ignore_errors=True)
