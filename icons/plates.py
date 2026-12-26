#!/usr/bin/env python3
"""Programs nobody drew for: their own icon on a plate that suits it, in the four packs.
usage: plates.py [output folder]      default ~/.local/share/avela/icons/plates; run build.py first
Looks at the programs installed on this computer. An icon that is a tile already is cut to our plate and takes the pack's light,
a free shape lies on a plate tinted with its own colour. The pictures stay on this computer: logos belong to their owners.
More names go in ~/.config/avela/logos, one per line: icon-name alias alias"""
import base64,glob,os,re,shutil,subprocess,sys,tempfile
from concurrent.futures import ThreadPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
import brand_packs as BP
from brand import I
H=os.path.expanduser; OWN=H('~/.local/share/avela/icons'); OUT=os.path.abspath(sys.argv[1]) if len(sys.argv)>1 else OWN+'/plates'; THEME=H('~/.local/share/icons/Avela')
DATA=list(dict.fromkeys([H(os.environ.get('XDG_DATA_HOME') or '~/.local/share')]+[d.rstrip('/') for d in (os.environ.get('XDG_DATA_DIRS') or '/usr/local/share:/usr/share').split(':') if d]
    +['/var/lib/flatpak/exports/share',H('~/.local/share/flatpak/exports/share'),'/var/lib/snapd/desktop']))
SIZES=('scalable','512x512','256x256','192x192','128x128','96x96','72x72','64x64','48x48')
def known():
    """every name that has a drawing of ours, in whatever style"""
    r=set()
    for top in [f'{THEME}/{d}' for d in os.listdir(THEME) if d not in ('logo','toned','Plate')]+[OWN+'/brands',OWN+'/styles']:
        for _,_,fs in os.walk(top,followlinks=True): r.update(f.rsplit('.',1)[0] for f in fs)
    return r
def programs():
    """the icon names of the programs that can be started here"""
    r={}
    for p in [p for d in DATA for p in sorted(glob.glob(d+'/applications/**/*.desktop',recursive=True))]:
        try: t=open(p,errors='ignore').read()
        except OSError: continue
        m=re.search(r'^Icon=(.+)$',t.split('\n[',1)[0],re.M)      # the entry itself, not its actions
        if m and '/' not in m[1]: r.setdefault(re.sub(r'\.(png|svg|xpm)$','',m[1].strip()),[])
    p=H('~/.config/avela/logos')
    for l in open(p) if os.path.exists(p) else ():
        if l.split(): r[l.split()[0]]=l.split()[1:]
    return r
def own(n):
    """the program's own picture, the largest there is: from hicolor or the pixmaps, never another theme's drawing"""
    for s in SIZES:
        for d in DATA:
            for e in ('svg','png') if s=='scalable' else ('png',):
                if os.path.isfile(f'{d}/icons/hicolor/{s}/apps/{n}.{e}'): return f'{d}/icons/hicolor/{s}/apps/{n}.{e}'
    return next((f'{d}/pixmaps/{n}.{e}' for d in DATA for e in ('svg','png','xpm') if os.path.isfile(f'{d}/pixmaps/{n}.{e}')),None)
def look(n,src,tmp):
    """the picture without its empty border, and what it is like: wide, high, how much of its box it fills, its colour, its upper and lower edge"""
    a=src
    if src.endswith('.svg'):
        a=f'{tmp}/{n}.in.png'
        if subprocess.run(['rsvg-convert','-w','256','-h','256','-a',src,'-o',a],capture_output=True).returncode: return None
    mean=lambda *crop: ['(','mpr:q',*crop,'-resize','1x1!','-format','%[hex:u.p{0,0}] ','-write','info:','+delete',')']
    r=subprocess.run(['magick',a+'[0]','-background','none','-alpha','on','-resize','256x256','-trim','+repage','-strip','(','+clone','-resize','64x64!','-write','mpr:q','+delete',')',
        *mean(),*mean('-crop','32x4+16+6','+repage'),*mean('-crop','32x4+16+53','+repage'),'(','mpr:q','-alpha','extract','-format','%[fx:mean] ','-write','info:','+delete',')',
        '-format','%w %h','-write','info:','-resize','128x128>',f'PNG32:{tmp}/{n}.png'],capture_output=True,text=True)
    v=r.stdout.split()
    if r.returncode or len(v)!=6 or int(v[4])<40: return None      # too small to look good on a plate
    return int(v[4]),int(v[5]),float(v[3]),v[0][:6].lower(),v[1][:6].lower(),v[2][:6].lower()
def plate(c):
    """a ground for a free shape: pale in the shape's own hue, dark under a pale shape"""
    h,l,s=BP.hls(c); s=min(s,.6)
    if l>.7: return BP.of(h,.27,s*.3)+' '+BP.of(h,.16,s*.3)
    return BP.mix(BP.of(h,.95,s*.6),'f3efe8',.35)+' '+BP.mix(BP.of(h,.87,s*.55),'ddd6ca',.35)
def drawing(n,src,tmp):
    v=look(n,src,tmp)
    if not v: return None
    w,h,fill,c,up,down=v; tile=fill>=.86 and abs(w-h)<=.08*max(w,h)
    k=(98/min(w,h)) if tile else (70 if fill>=.7 and abs(w-h)<=.08*max(w,h) else 64)/max(w,h)      # a round sign may be a little larger than a ragged one
    pic=I('data:image/png;base64,'+base64.b64encode(open(f'{tmp}/{n}.png','rb').read()).decode(),50-w*k/2,50-h*k/2,w*k,h*k)
    return {'plate':up+' '+down if tile else plate(c),'mark':[] if tile else [pic],'face':[pic] if tile else [],'small':None,'k':1,'bleed':0}
if __name__=='__main__':
    if not os.path.isdir(THEME): sys.exit('The icon theme is not built yet: run build.py first.')
    have=known(); todo={n:(own(n),a) for n,a in programs().items() if n not in have}; new=OUT+'.new'; shutil.rmtree(new,ignore_errors=True)
    for pack in BP.PACKS: os.makedirs(f'{new}/{pack}/scalable')
    with tempfile.TemporaryDirectory(dir=os.path.dirname(OUT)) as tmp, ThreadPoolExecutor(4) as pool:
        got=list(pool.map(lambda q: (q[0],drawing(q[0],q[1][0],tmp)) if q[1][0] else (q[0],None),todo.items()))
    for n,b in got:
        if not b: continue
        for pack in BP.PACKS:
            d=f'{new}/{pack}/scalable'; open(f'{d}/{n}.svg','w').write(BP.icon(pack,n,b).replace('<svg ','<svg xmlns:xlink="http://www.w3.org/1999/xlink" ',1))
            for x in todo[n][1]:
                if x not in have and not os.path.lexists(f'{d}/{x}.svg'): os.symlink(n+'.svg',f'{d}/{x}.svg')
    old=OUT+'.old'; shutil.rmtree(old,ignore_errors=True); os.path.exists(OUT) and os.rename(OUT,old); os.rename(new,OUT); shutil.rmtree(old,ignore_errors=True)
    print(sum(1 for _,b in got if b),'plates for programs of this computer,',sum(1 for _,b in got if not b),'without a picture of their own')
