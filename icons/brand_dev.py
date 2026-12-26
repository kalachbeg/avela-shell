"""Tools for people who write programs, games and pictures in three dimensions."""
from brand import *
W='ffffff'
app('vscode code visual-studio-code com.visualstudio.code com.microsoft.VSCode code-oss Code code-url-handler visual-studio-code-bin','33a5ee 0c6ec2',
    S('M70 74L21 37','d3e9fa',12),S('M70 26L21 63',W,12),F(rr(63.5,15,17.5,70,5.5),W))
def jet(names,t,a,b,c):
    """the family of one maker: three colours run into each other, a black card with two letters and a line"""
    app(names,a+' '+b,F(rr(21,21,58,58,6),'17181c'),letters(t,29.5,29.5,17.5,W,h=0),S('M29.5 68.500H52',W,4.4,h=0,cap='butt'),
        face=[F(rr(-10,-10,120,120),'\\'+a+' '+b),F(disc(8,104,74),'o'+c+' '+c+'@.9 '+c+'@0')],small=[F(rr(19,19,62,62,7),'17181c'),S('M30 66H56',W,8.5,h=0,cap='butt')])
jet('rider jetbrains-rider rider-eap com.jetbrains.Rider jetbrains-rider-eap','RD','e2145f','2a7bf4','fdb60d')
V=lambda a,r=32: at(50,50,r,a)
def unity(names,plate,c):
    h=lambda a: 'M%s %sL%s %sL%s %s'%tuple(f(q) for pt in ((V(a)[0]+(V(a+60)[0]-V(a)[0])*.7,V(a)[1]+(V(a+60)[1]-V(a)[1])*.7),V(a),(V(a)[0]+(V(a-60)[0]-V(a)[0])*.7,V(a)[1]+(V(a-60)[1]-V(a)[1])*.7)) for q in pt)
    app(names,plate,S(''.join(f'M50 50L{f(V(a)[0])} {f(V(a)[1])}' for a in (0,120,240))+h(0)+h(120)+h(240),c,10.5,cap='butt',join='miter'),small=[S(''.join(f'M50 50L{f(V(a)[0])} {f(V(a)[1])}' for a in (0,120,240))+h(0)+h(120)+h(240),c,13,cap='butt',join='miter')])
unity('unity unity-editor unity-editor-icon Unity com.unity.UnityEditor','34383e 1b1d20',W)
app('blender org.blender.Blender blender-4 blender-bin Blender','3d4147 25272b',
    F(poly([(33,22.500,6),(66,33,2),(62,54,2),(10,49,6)]),'ff9a2e f0760f'),S('M27 70L56 61','f7821c',11),F(disc(63,54,24.5),'ff9a2e ee6e0e'),F(disc(63,54,15),W),F(disc(63,54,8.5),'3a82c8 2562a5'))
