"""Write the translucent panel and popup backgrounds: build.py THEME_DIR"""
import gzip,sys,os
R=14; C=40; N=R+C+R; BG='class="ColorScheme-Background" fill="currentColor" fill-opacity=".90"'; LN='class="ColorScheme-Text" fill="currentColor" fill-opacity=".13"'
def pieces(pre,bg,ln,ox,oy):
    o=[]; a=R; b=R+C; k=R-1
    def g(n,s): o.append(f'<g id="{pre}{n}" transform="translate({ox},{oy})">{s}</g>')
    box=lambda x,y,w,h:f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#000" fill-opacity="0"/>'
    def corner(cx,cy,sx,sy):
        p=lambda r:f'{cx+sx*r},{cy} '; f=f'<path {bg} d="M{cx},{cy} L{cx+sx*R},{cy} A{R},{R} 0 0 {1 if sx*sy>0 else 0} {cx},{cy+sy*R} Z"/>'
        l=f'<path {ln} d="M{cx+sx*R},{cy} A{R},{R} 0 0 {1 if sx*sy>0 else 0} {cx},{cy+sy*R} L{cx},{cy+sy*k} A{k},{k} 0 0 {0 if sx*sy>0 else 1} {cx+sx*k},{cy} Z"/>' if ln else ''
        return f+l
    rc=lambda x,y,w,h,f:f'<rect x="{x}" y="{y}" width="{w}" height="{h}" {f}/>'
    g('topleft',box(0,0,R,R)+corner(a,a,-1,-1)); g('topright',box(b,0,R,R)+corner(b,a,1,-1)); g('bottomleft',box(0,b,R,R)+corner(a,b,-1,1)); g('bottomright',box(b,b,R,R)+corner(b,b,1,1))
    g('top',rc(a,0,C,R,bg)+(rc(a,0,C,1,ln) if ln else '')); g('bottom',rc(a,b,C,R,bg)+(rc(a,N-1,C,1,ln) if ln else ''))
    g('left',rc(0,a,R,C,bg)+(rc(0,a,1,C,ln) if ln else '')); g('right',rc(b,a,R,C,bg)+(rc(N-1,a,1,C,ln) if ln else '')); g('center',rc(a,a,C,C,bg))
    return ''.join(o)
def make(path,margins):
    h=''
    for p in('','thick-'):
        for i,(n,w,ht) in enumerate(margins): h+=f'<rect id="{p}hint-{n}-margin" x="{200+i*14}" y="{0 if p=="" else 14}" width="{w}" height="{ht}" fill="#f0f"/>'
    h+='<rect id="hint-tile-center" x="200" y="40" width="4" height="4" fill="#f0f"/>'
    s=f'<svg xmlns="http://www.w3.org/2000/svg" width="300" height="160" viewBox="0 0 300 160"><style id="current-color-scheme" type="text/css">.ColorScheme-Background {{ color:#231e1a; }} .ColorScheme-Text {{ color:#eadfd0; }}</style>{pieces("",BG,LN,0,0)}{pieces("mask-","fill=\"#000\"",None,80,0)}{h}</svg>'
    os.makedirs(os.path.dirname(path),exist_ok=True)
    with gzip.open(path,'wt') as f: f.write(s)
root=sys.argv[1]
make(root+'/widgets/panel-background.svgz',[('top',10,3),('bottom',10,3),('left',6,10),('right',6,10)])
for d in ('','/translucent'): make(root+d+'/dialogs/background.svgz',[('top',10,8),('bottom',10,8),('left',8,10),('right',8,10)])
