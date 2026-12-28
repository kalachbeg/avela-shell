"""Build the packs of icons out of the pictures in packs/: normal, light, dark, and three without colour: clear (glass), paper (cut out of card, no plate) and line (no plate, one thin line, hollow inside).
usage: packs.py <output folder> [pack] ...      all of them, or only these
gives <folder>/styles/<pack>/masters/<kind>/scalable    folders, devices, settings, files
      <folder>/styles/<pack>/tint                       the folders as pictures, for the colour engine to turn
      <folder>/brands/<pack>/{16,18,...,48,scalable}     programs and settings, for each size they are shown at, and above
These three are drawn for every size by themselves, or their fine rims would break up. Clear and paper: glass/<pack>-<size>.webp has all signs side by side, 16 in a row, in the order of glass/glass.txt,
with two pixels for each one of the screen; folders, devices and files of paper are drawn by cards.py. Line: line/<size>.txt and line/<kind>.txt have the paths, drawn by lines.py; brands/line-ink is the same in dark, for a light ground.
packs/names.txt has a line for every picture: its kind, its file and the other names it goes by.
The pictures end up inside SVG files: that way a name keeps its place in the theme whatever it is drawn with."""
import base64,glob,os,shutil,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=HERE+'/packs'
PACKS=('normal','light','dark','clear','paper','line'); GLASS=PACKS[3:]
KINDS=('places','devices','preferences','apps','mimes')
SIZES=(16,18,20,22,24,26,28,30,32,40,48); SHARE={18:20,22:24,26:30,28:30,40:48}; BIG=192; STYLE=128      # in the colour packs some sizes use the pictures of the next one, they have no fine rim; pictures hold twice the pixels that are shown, so that every one is made of whole ones
WIDTH={16:1,18:1.05,20:1.1,22:1.15,24:1.2,26:1.25,28:1.3,30:1.35,32:1.4,40:1.6,48:1.8,96:3}      # how thick the line of the pack line is, in pixels of the screen; 96 is for everything above 48
INK='#2a2826'
BIN=('avela-trash','avela-trash-full')      # the bin of the dock; glass has one of its own, the packs in colour have a bucket (bin.webp)
OWN=os.path.expanduser('~/.config/avela/icons')      # pictures of yours: <name of the program>.png or .webp, square, for the coloured pack; in its folders light and dark for those two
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
    subprocess.run(['env','LC_ALL=C.UTF-8','magick',png,*part('B'),*(['-level','30%,100%'] if pale else []),'(','-size','1x128',f'gradient:black-{colour}',f'gradient:{colour}-white','-append',')','-clut',')',
        *part('G'),'-level','8%,30%',')','(','-clone','0','-alpha','off',')','(','-clone','3','-clone','1','-clone','2','-composite',')','-delete','1-3',
        '(','-clone','0','-alpha','extract',')','-delete','0','-alpha','off','-compose','CopyOpacity','-composite','-strip',to],check=True)
def lines(f):
    """the drawings of the pack line: paths, made by lines.py"""
    return {k:f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 70 70" width="64" height="64"><path fill="#fff" d="{d}"/></svg>' for k,d in (l.rstrip('\n').split('\t') for l in open(f'{SRC}/line/{f}.txt'))}
ROOM={16:(16,18,20),22:(22,24)}; EMPTY=('places','devices'); FILES=(16,22)      # a drawing for 16 pixels stands in the middle of 18 and 20, too
THIN='line','clear','dark'      # clear glass and graphite are lost at 16 pixels: there these packs take the outline
def little(p,out,known):
    """folders and drives for the side bar of the file manager, where the large drawing would only blur; and the sign of a drive that is not mounted"""
    to=f'{out}/small/{p}.new'; shutil.rmtree(to,ignore_errors=True)
    for k in EMPTY:
        for s in (s for v in ROOM.values() for s in v): os.makedirs(f'{to}/{k}/{s}')
    for s in FILES: os.makedirs(f'{to}/mimes/{s}')
    os.makedirs(to+'/emblems/scalable')
    if p in THIN:
        for l in open(SRC+'/line/small.txt'):
            at,d=l.rstrip('\n').split('\t'); kind,z,n=at.split('/'); z=int(z)
            if p!='line' and (z!=16 or kind=='mimes'): continue      # the larger ones are clear enough as they are
            for s in ROOM[z] if kind!='mimes' else (z,):
                m=(s-z)//2; open(f'{to}/{kind}/{s}/{n}.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{-m} {-m} {s} {s}" width="{s}" height="{s}">{d}</svg>')
                for x in known[kind][n]:
                    if not os.path.lexists(f'{to}/{kind}/{s}/{x}.svg'): os.symlink(n+'.svg',f'{to}/{kind}/{s}/{x}.svg')
        for n,d in () if p!='line' else (('emblem-unmounted','<circle cx="5.500" cy="5.500" r="1.500" fill="none" stroke="#fff" stroke-width="1.200"/>'),('emblem-mounted','')):
            open(f'{to}/emblems/scalable/{n}.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 8 8" width="8" height="8">{d}</svg>')
    return to
def dark(a,b):
    """the pack line once more, in ink"""
    shutil.rmtree(b,ignore_errors=True); shutil.copytree(a,b,symlinks=True)
    for f in glob.glob(b+'/**/*.svg',recursive=True):
        if not os.path.islink(f): t=open(f).read(); open(f,'w').write(t.replace('"#fff"',f'"{INK}"'))
def workers():
    """how many pictures are worked on at once: one for each core, as long as there is memory for them"""
    try: free=next(int(l.split()[1]) for l in open('/proc/meminfo') if l.startswith('MemAvailable'))//1024
    except (OSError,StopIteration): free=2000
    return max(2,min(12,len(os.sched_getaffinity(0)),free//400))
POOL=ThreadPoolExecutor(workers()); ALONE={**os.environ,'MAGICK_THREAD_LIMIT':'1'}      # many small programs side by side, each on one core
def together(jobs):
    for f in [POOL.submit(subprocess.run,['env','LC_ALL=C.UTF-8','magick',*j],check=True,env=ALONE) for j in jobs]: f.result()
def pictures(files,to,px,*how):
    os.makedirs(to,exist_ok=True); files=list(files)
    together(['mogrify','-path',to,'-format','png','-filter','Lanczos','-resize',f'{px}x{px}',*how,'-define','png:exclude-chunks=date,time','-strip',*files[i:i+40]] for i in range(0,len(files),40))
def signs(p,s,to,which,px):
    """cut the glass signs of one size out of their picture"""
    order=open(SRC+'/glass/glass.txt').read().split(); c=2*s; os.makedirs(to,exist_ok=True)
    sheet=f'{to}/sheet.miff'; together([[f'{SRC}/glass/{p}-{s}.webp','-depth','8',sheet]])      # unpacked once, not again for every row
    wide,tall=map(int,subprocess.run(['env','LC_ALL=C.UTF-8','magick','identify','-ping','-format','%w %h',sheet],capture_output=True,text=True,check=True).stdout.split())
    # row by row: some distributions allow ImageMagick no more than 32 pictures at once, and no %d in a name
    together([f'{sheet}[{wide}x{c}+0+{y}]','+repage','-crop',f'{c}x{c}','+repage',*(['-filter','Lanczos','-resize',f'{px}x{px}'] if c!=px else []),'-define','png:exclude-chunks=date,time','-strip','-scene',str(y//c*(wide//c)),f'{to}/cut.png'] for y in range(0,tall,c))
    os.remove(sheet)
    for i,k in enumerate(order):
        if k in which: os.rename(f'{to}/cut-{i}.png',f'{to}/{k}.png')
    for f in glob.glob(to+'/cut-*.png'): os.remove(f)
def pack(p,out,known):
    tmp=f'{out}/styles/.{p}'; n=0; shutil.rmtree(tmp,ignore_errors=True)
    look='clear' if p in GLASS else p; src=lambda k: next(d for d in (f'{SRC}/{x}/{k}' for x in (p,look,'normal')) if os.path.isdir(d))      # white paper is white in the light pack too
    st,br=f'{out}/styles/{p}.new',f'{out}/brands/{p}.new'
    for d in (st,br): shutil.rmtree(d,ignore_errors=True); os.makedirs(d)
    def write(d,pics,of=tmp,texts=None):
        nonlocal n; os.makedirs(d)
        for k,more in pics:
            open(f'{d}/{k}.svg','w').write(texts[k] if texts else svg(f'{of}/{k}.png')); n+=1
            for x in more:
                if not os.path.lexists(f'{d}/{x}.svg'): os.symlink(k+'.svg',f'{d}/{x}.svg')
    for k in KINDS:
        if p!='line': pictures(sorted(glob.glob(src(k)+'/*.webp')),tmp,STYLE)
        d=f'{st}/masters/{k}/scalable'; write(d,known[k].items(),texts=lines(96 if k=='preferences' else k) if p=='line' else None)
        if k=='places':       # a colour of its own instead of another name for the plain folder
            for c in COLOURS:
                if os.path.lexists(f'{d}/folder-{c}.svg'): os.remove(f'{d}/folder-{c}.svg')
        if k=='places' and p not in GLASS:
            shutil.copytree(tmp,st+'/tint')
            for c,v in COLOURS.items(): dyed(tmp+'/folder.png',v,f'{tmp}/c.png',p=='light'); open(f'{d}/folder-{c}.svg','w').write(svg(tmp+'/c.png'))
        elif k=='places':
            for c in COLOURS: os.symlink('folder.svg',f'{d}/folder-{c}.svg')      # glass has no colour
        shutil.rmtree(tmp,ignore_errors=True)
    want=dict(known['programs']); files={k:f"{src('programs')}/{k}.webp" for k in want}
    for k,v in known['preferences'].items(): want.setdefault(k,v); files.setdefault(k,f"{src('preferences')}/{k}.webp")
    if p in GLASS: want.update({k:() for k in BIN})
    more=sorted(glob.glob(f'{SRC}/{p}/more/*.webp'))      # hardware, dialogs and the weather in card and glass
    if more: want.update({l.split()[0]:l.split()[1:] for l in open(SRC+'/line/more.txt')})
    if p=='line':      # the general programs, hardware, dialogs and the weather at every size, too
        want.update(known['apps']); want.update(known['devices']); want.update({l.split()[0]:l.split()[1:] for l in open(SRC+'/line/more.txt')})
    if p in ('normal','light','dark'):
        mine=OWN if p=='normal' else f'{OWN}/{p}'
        for k in files: files[k]=next((f for f in (f'{mine}/{k}.png',f'{mine}/{k}.webp') if os.path.isfile(f)),files[k])
    if p not in GLASS or p=='clear':
        pictures([f for k,f in sorted(files.items()) if k not in BIN],tmp,BIG)
        if p=='clear': signs(p,48,tmp,BIN,BIG)
    elif p=='paper': signs(p,96,tmp,want,BIG)
    if more: pictures(more,tmp,BIG)
    write(f'{br}/scalable',want.items(),texts=lines(96) if p=='line' else None)
    own=[s for s in SIZES if p!='line' and (p in GLASS or s not in SHARE)]; large=sorted(glob.glob(tmp+'/*.png'))      # the sizes with pictures of their own
    def size(s):
        small=f'{tmp}/{s}'
        if p in GLASS: signs(p,s,small,[*want,'plate'],2*s); more and pictures(more,small,2*s)
        else:
            pictures(large,small,2*s); simple=[f for f in sorted(glob.glob(f'{SRC}/{p}/small/*.webp')) if s<=32 and OWN not in files.get(os.path.basename(f)[:-5],'')]
            if simple: pictures(simple,small,2*s)      # without the fine lines, which only blur at this size
    with ThreadPoolExecutor(len(SIZES)) as e: list(e.map(size,own))
    for s in SIZES:
        if p=='line': write(f'{br}/{s}',want.items(),texts=lines(s)); continue
        if s not in own: os.symlink(str(SHARE[s]),f'{br}/{s}'); continue
        write(f'{br}/{s}',want.items(),f'{tmp}/{s}')
        if p=='clear': shutil.copy(f'{tmp}/{s}/plate.png',f'{br}/{s}/plate.png')
    shutil.rmtree(tmp,ignore_errors=True)
    pictures([f'{SRC}/{look}/plate.webp'],br,BIG)
    if p not in GLASS: pictures([f'{SRC}/{p}/bin.webp',f'{SRC}/{p}/bin-full.webp'],br,BIG)      # the same bucket in all three, whiter in light and of graphite in dark; places/user-trash is this drawing, too
    sm=little(p,out,known); ink=[]
    if p in THIN:
        for a in (br,sm) if p=='line' else (sm,): ink.append(a[:-4]+'-ink.new'); dark(a,ink[-1])
    for d in (br,*ink):      # what lies packed is from before
        if os.path.exists(d[:-4]+'.tar.zst'): os.remove(d[:-4]+'.tar.zst')
    for d in (st,br,sm,*ink):
        to=d[:-4]; shutil.rmtree(to+'.old',ignore_errors=True)
        if os.path.exists(to): os.rename(to,to+'.old')
        os.rename(d,to); shutil.rmtree(to+'.old',ignore_errors=True)
    return n
if __name__=='__main__':
    if len(sys.argv)<2: sys.exit(__doc__)
    out=os.path.abspath(sys.argv[1]); known=names()
    for d in ('styles','brands','small'): os.makedirs(f'{out}/{d}',exist_ok=True)
    these=[p for p in PACKS if p in sys.argv[2:]] or PACKS
    with ThreadPoolExecutor(len(these)) as e: print(sum(e.map(lambda p: pack(p,out,known),these)),'drawings in',len(these),'packs')
    for d in ('styles','brands'):       # packs of an earlier version
        for old in ('matte','gloss','drawn','glass','sharp'): shutil.rmtree(f'{out}/{d}/{old}',ignore_errors=True)
