"""Build the packs of icons out of the pictures in packs/: normal, light, dark, and three without colour: clear (glass), paper (cut out of card, no plate) and line (no plate, only the drawing).
usage: packs.py <output folder>
gives <folder>/styles/<pack>/masters/<kind>/scalable    folders, devices, settings, files
      <folder>/styles/<pack>/tint                       the folders as pictures, for the colour engine to turn
      <folder>/brands/<pack>/{16,18,...,48,scalable}     programs and settings, for each size they are shown at, and above
These three are drawn for every size by themselves, or their fine rims would break up: glass/<pack>-<size>.webp has all signs side by side, 16 in a row, in the order of glass/glass.txt.
Each pixel of the screen has two in them. Folders, devices and files of paper and line are drawn by cards.py.
packs/names.txt has a line for every picture: its kind, its file and the other names it goes by.
The pictures end up inside SVG files: that way a name keeps its place in the theme whatever it is drawn with."""
import base64,glob,os,shutil,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=HERE+'/packs'
PACKS=('normal','light','dark','clear','paper','line'); GLASS=PACKS[3:]
KINDS=('places','devices','preferences','apps','mimes')
SIZES=(16,18,20,22,24,26,28,30,32,40,48); SHARE={18:20,22:24,26:30,28:30,40:48}; BIG=192; STYLE=128      # in the colour packs some sizes use the pictures of the next one, they have no fine rim; pictures hold twice the pixels that are shown, so that every one is made of whole ones
BIN=('avela-trash','avela-trash-full')      # the bin of the dock lies on a plate like the programs; glass has it drawn, in the other packs the colour engine makes it
OWN=os.path.expanduser('~/.config/avela/icons')      # pictures of yours for the coloured pack: <name of the program>.png or .webp, square
COLOURS={'black':'#2b2b30','grey':'#7d7d86','white':'#d9d9df','blue':'#2f6be6','cyan':'#1aa5bd','green':'#3f9d4c','yellow':'#e0a812','orange':'#e8701f','red':'#d63a44','magenta':'#c93f9c','violet':'#7341b9','brown':'#8d6242'}      # folder-red and the like
def names():
    r={}
    for l in open(SRC+'/names.txt'):
        kind,first,*more=l.split(); r.setdefault(kind,{})[first]=more
    return r
def svg(png,n=64):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 {n} {n}" width="{n}" height="{n}"><image width="{n}" height="{n}" '
            'xlink:href="data:image/png;base64,'+base64.b64encode(open(png,'rb').read()).decode()+'"/></svg>')
def dyed(png,colour,to,pale):
    """the folder in another colour: its light stays, and what has no colour, like the paper, stays as it is"""
    part=lambda c: ['(','-clone','0','-alpha','off','-colorspace','HSL','-channel',c,'-separate','+channel','-set','colorspace','sRGB']
    subprocess.run(['magick',png,*part('B'),*(['-level','30%,100%'] if pale else []),'(','-size','1x128',f'gradient:black-{colour}',f'gradient:{colour}-white','-append',')','-clut',')',
        *part('G'),'-level','8%,30%',')','(','-clone','0','-alpha','off',')','(','-clone','3','-clone','1','-clone','2','-composite',')','-delete','1-3',
        '(','-clone','0','-alpha','extract',')','-delete','0','-alpha','off','-compose','CopyOpacity','-composite','-strip',to],check=True)
def pictures(files,to,px,*how):
    os.makedirs(to,exist_ok=True); subprocess.run(['magick','mogrify','-path',to,'-format','png','-filter','Lanczos','-resize',f'{px}x{px}',*how,'-define','png:exclude-chunks=date,time','-strip',*files],check=True)
def signs(p,s,to,which,px):
    """cut the glass signs of one size out of their picture"""
    order=open(SRC+'/glass/glass.txt').read().split(); c=2*s; os.makedirs(to,exist_ok=True)
    wide,tall=map(int,subprocess.run(['magick','identify','-format','%w %h',f'{SRC}/glass/{p}-{s}.webp'],capture_output=True,text=True,check=True).stdout.split())
    for y in range(0,tall,c):      # row by row: some distributions allow ImageMagick no more than 32 pictures at once, and no %d in a name
        subprocess.run(['magick',f'{SRC}/glass/{p}-{s}.webp[{wide}x{c}+0+{y}]','+repage','-crop',f'{c}x{c}','+repage',*(['-filter','Lanczos','-resize',f'{px}x{px}'] if c!=px else []),'-define','png:exclude-chunks=date,time','-strip','-scene',str(y//c*(wide//c)),f'{to}/cut.png'],check=True)
    for i,k in enumerate(order):
        if k in which: os.rename(f'{to}/cut-{i}.png',f'{to}/{k}.png')
    for f in glob.glob(to+'/cut-*.png'): os.remove(f)
def pack(p,out,known):
    tmp=f'{out}/styles/.{p}'; n=0; shutil.rmtree(tmp,ignore_errors=True)
    look='clear' if p in GLASS else p; src=lambda k: next(d for d in (f'{SRC}/{x}/{k}' for x in (p,look,'normal')) if os.path.isdir(d))      # white paper is white in the light pack too
    st,br=f'{out}/styles/{p}.new',f'{out}/brands/{p}.new'
    for d in (st,br): shutil.rmtree(d,ignore_errors=True); os.makedirs(d)
    def write(d,pics,of=tmp):
        nonlocal n; os.makedirs(d)
        for k,more in pics:
            open(f'{d}/{k}.svg','w').write(svg(f'{of}/{k}.png')); n+=1
            for x in more:
                if not os.path.lexists(f'{d}/{x}.svg'): os.symlink(k+'.svg',f'{d}/{x}.svg')
    for k in KINDS:
        pictures(sorted(glob.glob(src(k)+'/*.webp')),tmp,STYLE)
        d=f'{st}/masters/{k}/scalable'; write(d,known[k].items())
        if k=='places':       # a colour of its own instead of another name for the plain folder
            for c in COLOURS:
                if os.path.lexists(f'{d}/folder-{c}.svg'): os.remove(f'{d}/folder-{c}.svg')
        if k=='places' and p not in GLASS:
            shutil.copytree(tmp,st+'/tint')
            for c,v in COLOURS.items(): dyed(tmp+'/folder.png',v,f'{tmp}/c.png',p=='light'); open(f'{d}/folder-{c}.svg','w').write(svg(tmp+'/c.png'))
        elif k=='places':
            for c in COLOURS: os.symlink('folder.svg',f'{d}/folder-{c}.svg')      # glass has no colour
        shutil.rmtree(tmp)
    want=dict(known['programs']); files={k:f"{src('programs')}/{k}.webp" for k in want}
    for k,v in known['preferences'].items(): want.setdefault(k,v); files.setdefault(k,f"{src('preferences')}/{k}.webp")
    if p in GLASS: want.update({k:() for k in BIN})
    if p=='normal':
        for k in files: files[k]=next((f for f in (f'{OWN}/{k}.png',f'{OWN}/{k}.webp') if os.path.isfile(f)),files[k])
    if p not in GLASS or p=='clear':
        pictures([f for k,f in sorted(files.items()) if k not in BIN],tmp,BIG)
        if p=='clear': signs(p,48,tmp,BIN,BIG)
    else: signs(p,96,tmp,want,BIG)
    write(f'{br}/scalable',want.items())
    for s in SIZES:
        if p not in GLASS and s in SHARE: os.symlink(str(SHARE[s]),f'{br}/{s}'); continue
        small=f'{tmp}/{s}'
        if p in GLASS: signs(p,s,small,[*want,'plate'],2*s)
        else:
            pictures(sorted(glob.glob(tmp+'/*.png')),small,2*s); simple=[f for f in sorted(glob.glob(f'{SRC}/{p}/small/*.webp')) if s<=32 and OWN not in files.get(os.path.basename(f)[:-5],'')]
            if simple: pictures(simple,small,2*s)      # without the fine lines, which only blur at this size
        write(f'{br}/{s}',want.items(),small)
        if p=='clear': shutil.copy(small+'/plate.png',f'{br}/{s}/plate.png')
    shutil.rmtree(tmp)
    pictures([f'{SRC}/{look}/plate.webp'],br,BIG)
    if p=='normal': pictures(sorted(glob.glob(f'{SRC}/normal/layers/*.webp')),br+'/layers',384)      # its bin and its settings take the colour of the desktop
    if p in ('light','dark'): pictures([f'{SRC}/normal/bin.webp',f'{SRC}/normal/bin-full.webp'],br,BIG)      # white, for the colour engine
    for d in (st,br):
        to=d[:-4]; shutil.rmtree(to+'.old',ignore_errors=True)
        if os.path.exists(to): os.rename(to,to+'.old')
        os.rename(d,to); shutil.rmtree(to+'.old',ignore_errors=True)
    return n
if __name__=='__main__':
    if len(sys.argv)<2: sys.exit(__doc__)
    out=os.path.abspath(sys.argv[1]); known=names()
    for d in ('styles','brands'): os.makedirs(f'{out}/{d}',exist_ok=True)
    with ThreadPoolExecutor(3) as e: print(sum(e.map(lambda p: pack(p,out,known),PACKS)),'drawings in',len(PACKS),'packs')
    for d in ('styles','brands'):       # packs of an earlier version
        for old in ('matte','gloss','drawn','glass','sharp'): shutil.rmtree(f'{out}/{d}/{old}',ignore_errors=True)
