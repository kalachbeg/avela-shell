#!/usr/bin/env python3
"""Programs nobody drew for: their own icon on the plate of each pack.
usage: plates.py [output folder]      default ~/.local/share/avela/icons/plates; run build.py first
Looks at the programs installed on this computer. An icon that is a tile already is cut to our plate, a free shape lies on it;
in clear glass what stands out becomes white and the ground is let through. The pictures stay on this computer: logos belong to their owners.
More names go in ~/.config/avela/logos, one per line: icon-name alias alias"""
import colorsys,glob,os,re,shutil,subprocess,sys,tempfile
from concurrent.futures import ThreadPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from packs import GLASS,INK,PACKS,WIDTH,SHARE,SIZES as SHOWN,svg
H=os.path.expanduser; OWN=H('~/.local/share/avela/icons'); OUT=os.path.abspath(sys.argv[1]) if len(sys.argv)>1 else OWN+'/plates'; THEME=H('~/.local/share/icons/Avela'); BRANDS=OWN+'/brands'
DATA=list(dict.fromkeys([H(os.environ.get('XDG_DATA_HOME') or '~/.local/share')]+[d.rstrip('/') for d in (os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':') if d]
    +['/var/lib/flatpak/exports/share',H('~/.local/share/flatpak/exports/share'),'/var/lib/snapd/desktop']))
PIXELS={'scalable':192,**{str(s):2*s for s in SHOWN}}      # folder -> how large its pictures are, as in packs.py
SIZES=('scalable','512x512','256x256','192x192','128x128','96x96','72x72','64x64','48x48')
def known():
    """every name that has a drawing in the packs"""
    r=set()
    for top in (OWN+'/brands',OWN+'/styles'):
        for _,_,fs in os.walk(top,followlinks=True): r.update(f.rsplit('.',1)[0] for f in fs)
    return r
def programs():
    """the icon names of the programs that can be started here"""
    r={}
    for p in [p for d in DATA for p in sorted(glob.glob(d+'/applications/**/*.desktop',recursive=True))]:
        try: t=open(p,errors='ignore').read()
        except OSError: continue
        t=t.partition('[Desktop Entry]')[2].split('\n[',1)[0]; m=re.search(r'^Icon=(.+)$',t,re.M)      # the entry itself, not its actions
        if not m or '/' in m[1]: continue
        n=re.sub(r'\.(png|svg|xpm)$','',m[1].strip())
        if own(n,False) or not re.search(r'^NoDisplay=true',t,re.M) and not n.endswith('-symbolic'): r.setdefault(n,[])      # what no menu shows may use the name of an action
    p=H('~/.config/avela/logos')
    for l in open(p) if os.path.exists(p) else ():
        if l.split(): r[l.split()[0]]=l.split()[1:]
    return r
def own(n,ours=True):
    """the program's own picture, the largest there is: from hicolor or the pixmaps; without one, our flat drawing of it"""
    for s in SIZES:
        for d in DATA:
            for e in ('svg','png') if s=='scalable' else ('png',):
                if os.path.isfile(f'{d}/icons/hicolor/{s}/apps/{n}.{e}'): return f'{d}/icons/hicolor/{s}/apps/{n}.{e}'
    return next((f'{d}/pixmaps/{n}.{e}' for d in DATA for e in ('svg','png','xpm') if os.path.isfile(f'{d}/pixmaps/{n}.{e}')),
        next((f'{THEME}/{d}/scalable/{n}.svg' for d in ('apps','preferences') if ours and os.path.isfile(f'{THEME}/{d}/scalable/{n}.svg')),None))
def run(*a): return subprocess.run(['env','LC_ALL=C.UTF-8','magick',*a],capture_output=True,text=True)
def hls(c): return colorsys.rgb_to_hls(*[int(c[i:i+2],16)/255 for i in (0,2,4)])
def lum(c): return sum(w*int(c[i:i+2],16) for w,i in ((.2126,0),(.7152,2),(.0722,4)))
def of(h,l,s): return '#%02x%02x%02x'%tuple(round(v*255) for v in colorsys.hls_to_rgb(h,l,s))
def look(n,src,tmp):
    """the picture without its empty border, and what it is like: how much of its box it fills, its colour, the colour of its upper edge, wide, high"""
    a=src
    if src.endswith('.svg'):
        a=f'{tmp}/{n}.in.png'
        if subprocess.run(['rsvg-convert','-w','256','-h','256','-a',src,'-o',a],capture_output=True).returncode: return None
    r=run(a+'[0]','-background','none','-alpha','on','-resize','256x256','-trim','+repage','-strip','(','+clone','-resize','64x64!','-write','mpr:q','+delete',')',
        '(','mpr:q','-alpha','extract','-format','%[fx:mean] ','-write','info:','+delete',')','(','mpr:q','-resize','1x1!','-format','%[hex:u.p{0,0}] ','-write','info:','+delete',')',
        '(','mpr:q','-crop','32x4+16+4','+repage','-resize','1x1!','-format','%[hex:u.p{0,0}] ','-write','info:','+delete',')','-format','%w %h','-write','info:',f'PNG32:{tmp}/{n}.png')
    v=r.stdout.split()
    if r.returncode or len(v)!=5 or int(v[3])<40: return None      # too small to look good on a plate
    return float(v[0]),v[1][:6].lower(),v[2][:6].lower(),int(v[3]),int(v[4])
def drawing(n,src,tmp):
    """pack -> the picture on its plate"""
    v=look(n,src,tmp)
    if not v: return None
    fill,c,edge,w,h=v; tile=fill>=.86 and abs(w-h)<=.08*max(w,h); pic=f'{tmp}/{n}.png'; r={}; hue,l,s=hls(c)
    k=120 if fill>=.7 and abs(w-h)<=.08*max(w,h) else 111      # a round sign may be a little larger than a ragged one
    for p in PACKS[:4]:
        if not os.path.isfile(f'{BRANDS}/{p}/plate.png'): continue      # this pack is not drawn yet, see session/prepare
        plate=f'{BRANDS}/{p}/plate.png'; o=f'{tmp}/{n}.{p}.png'; mid=['-gravity','center','-background','none','-compose','over','-extent','192x192']
        if p=='clear':
            grey=['(',pic,'-resize','168x168!' if tile else f'{k}x{k}',*mid,')','(','-clone','0','-background',f'#{c}' if tile else 'black','-alpha','remove','-colorspace','Gray',
                *([*(['-negate'] if lum(c)<lum(edge) else []),'-auto-level','-level','25%,85%'] if tile else ['-auto-level','+level','45%,100%']),')',      # on a tile the ground goes, lighter or darker than its sign
                '(','-clone','0','-alpha','extract',*(['(','-size','192x192','xc:black','-fill','white','-draw','roundrectangle 36,36 155,155 26,26',')','-compose','multiply','-composite'] if tile else []),')','(','-clone','1,2','-compose','multiply','-composite',')','-delete','0-2']
            on=lambda plate,o,px: run(plate,'(',sign,'-filter','Lanczos','-resize',f'{px}x{px}',')','-compose','over','-composite','-strip','PNG32:'+o).returncode
            sign=f'{tmp}/{n}.sign.png'; q=run(*grey,'-write','mpr:m','+delete','-size','192x192','xc:white','mpr:m','-alpha','off','-compose','CopyOpacity','-composite','-strip','PNG32:'+sign)
            if q.returncode or on(plate,o,192): return None
        elif tile: q=run(pic,'-resize','174x174!',*mid,'(',f'{BRANDS}/normal/plate.png','-alpha','extract',')','-alpha','off','-compose','CopyOpacity','-composite','-strip','PNG32:'+o)
        else:
            g=min(s,.6); up,down=((of(hue,.27,g*.3),of(hue,.16,g*.3)) if l>.7 else (of(hue,.96,g*.6),of(hue,.88,g*.55)))      # pale in the shape's own hue, dark under a pale shape
            ground=['(','-size','192x192',f'gradient:{up}-{down}','(',plate,'-alpha','extract',')','-alpha','off','-compose','CopyOpacity','-composite',')'] if p=='normal' else [plate]
            tone=['-modulate','170,100'] if p=='dark' and l<.3 and s>.25 else ['-channel','RGB','-negate','+channel'] if (p=='dark' and l<.3 or p=='light' and l>.82) else []      # a dark sign would drown in graphite, a white one in porcelain
            q=run(*ground,'(',pic,'-resize',f'{k}x{k}',*mid,*tone,')','-compose','over','-composite','-strip','PNG32:'+o)
        if q.returncode: return None
        r[p]={'scalable':o}
        for z,px in PIXELS.items():
            if z=='scalable' or p!='clear' and int(z) in SHARE: continue
            r[p][z]=f'{tmp}/{n}.{p}.{z}.png'
            if on(f'{BRANDS}/clear/{z}/plate.png',r[p][z],px) if p=='clear' else run(o,'-filter','Lanczos','-resize',f'{px}x{px}','-strip','PNG32:'+r[p][z]).returncode: return None
    if 'clear' not in r: return r      # paper and line are made from its sign
    r['paper']={}; r['line']={}; r['line-ink']={}
    card=f'{tmp}/{n}.card.png'      # the shape in white card on a grey sheet, which shows at its edge and through its holes
    if run('-size','192x192','(',sign,'-alpha','extract','-trim','+repage','-resize','168x168','-background','black','-gravity','center','-extent','192x192','-level','35%,65%','-write','mpr:t','+delete',')',
        '(','mpr:t','-morphology','Dilate','Disk:6','-threshold','50%','-fill','#888','-draw','color 0,0 floodfill','-fill','white','+opaque','#888','-fill','black','-opaque','#888','-blur','0x.9','-write','mpr:b','+delete',')',
        '(','gradient:#999-#808080','(','mpr:t','-blur','0x4','-roll','+0+5','-negate','-level','0,100%','+level','58%,100%',')','-compose','Multiply','-composite',')','(','gradient:#f6f6f6-#d2d2d2',')','mpr:t','-compose','Over','-composite',
        '(','mpr:b','(','mpr:b','-blur','0x4','-roll','+0+4','-evaluate','multiply','.34',')','-compose','Lighten','-composite',')','-alpha','off','-compose','CopyOpacity','-composite','-strip','PNG32:'+card).returncode: return None
    for z,px in PIXELS.items():
        o=r['paper'][z]=f'{tmp}/{n}.paper.{z}.png'
        if run(card,'-filter','Lanczos','-resize',f'{px}x{px}','-strip','PNG32:'+o).returncode: return None
    for z,px in PIXELS.items():      # one line around the shape, as thick as in the drawings of lines.py; what is narrower than two lines becomes one
        o=r['line'][z]=f'{tmp}/{n}.line.{z}.png'; w=WIDTH.get(int(z) if z.isdigit() else 96)*192/(int(z) if z.isdigit() else 96)
        if run('-size','192x192','xc:white','(',sign,'-alpha','extract','-trim','+repage','-resize','186x186','-background','black','-gravity','center','-extent','192x192','-threshold','57%','-morphology','Close',f'Disk:{w*.5:.1f}','-morphology','EdgeIn',f'Disk:{w:.1f}','-blur','0x.6',')',
            '-alpha','off','-compose','CopyOpacity','-composite','-filter','Lanczos','-resize',f'{px}x{px}','-strip','PNG32:'+o).returncode: return None
        d=r['line-ink'][z]=f'{tmp}/{n}.ink.{z}.png'
        if run(o,'-fill',INK,'-colorize','100','-strip','PNG32:'+d).returncode: return None
    return r
if __name__=='__main__':
    if not os.path.isdir(THEME): sys.exit('The icon theme is not built yet: run build.py first.')
    have=known(); todo={n:(own(n),a) for n,a in programs().items() if n not in have}; new=OUT+'.new'; shutil.rmtree(new,ignore_errors=True)
    for pack in (*PACKS,'line-ink'):
        for s in PIXELS:
            if pack in PACKS[:3] and s.isdigit() and int(s) in SHARE: os.makedirs(f'{new}/{pack}',exist_ok=True); os.symlink(str(SHARE[int(s)]),f'{new}/{pack}/{s}')
            else: os.makedirs(f'{new}/{pack}/{s}')
    with tempfile.TemporaryDirectory(dir=os.path.dirname(OUT)) as tmp, ThreadPoolExecutor(4) as pool:
        got=list(pool.map(lambda q: (q[0],drawing(q[0],q[1][0],tmp)) if q[1][0] else (q[0],None),todo.items()))
        for n,b in got:
            for pack,s in [(p,s) for p in b or () for s in b[p]]:
                d=f'{new}/{pack}/{s}'; open(f'{d}/{n}.svg','w').write(svg(b[pack][s]))
                for x in todo[n][1]:
                    if x not in have and not os.path.lexists(f'{d}/{x}.svg'): os.symlink(n+'.svg',f'{d}/{x}.svg')
    old=OUT+'.old'; shutil.rmtree(old,ignore_errors=True); os.path.exists(OUT) and os.rename(OUT,old); os.rename(new,OUT); shutil.rmtree(old,ignore_errors=True)
    print(sum(1 for _,b in got if b),'plates for programs of this computer,',sum(1 for _,b in got if not b),'without a picture of their own')
