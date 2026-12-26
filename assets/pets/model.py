"""The little animals of the dock and the bar, modelled as soft bodies and rendered in Blender:
    blender -b --factory-startup -P model.py -- OUT [NAME ...] [--poses walk0,sit,...]
writes OUT/NAME/00.png and so on, one picture for each pose; sheets.py lays them side by side.

A body is a list of parts (balls, limbs) that melt into each other; each part knows its colours, so stripes and patches go along with every movement.
Lengths are in points of the animal's cell: 34 wide, 24 high, the ground at 0, looking to the right (+x), the viewer at -y.
"""
import bpy, math, os, random, sys
import numpy as np
import openvdb
V = lambda *a: np.array(a, np.float32)
STEP = .2; POSES = ['walk%d' % i for i in range(8)] + ['sit', 'blink', 'sleep0', 'sleep1', 'act0', 'act1', 'play']
def srgb(h): c = np.array([int(h[i:i+2], 16) / 255 for i in (0, 2, 4)], np.float32); return np.where(c > .04045, ((c + .055) / 1.055) ** 2.4, c / 12.92)
def turn(yaw=0, pitch=0, roll=0):
    """columns: forward, to the far side, up. yaw turns towards the viewer, pitch lifts the nose, roll leans towards the viewer"""
    a, b, c = map(math.radians, (-yaw, pitch, roll)); ca, sa, cb, sb, cc, sc = math.cos(a), math.sin(a), math.cos(b), math.sin(b), math.cos(c), math.sin(c)
    return (np.array([[ca, -sa, 0], [sa, ca, 0], [0, 0, 1]]) @ np.array([[cb, 0, -sb], [0, 1, 0], [sb, 0, cb]]) @ np.array([[1, 0, 0], [0, cc, -sc], [0, sc, cc]])).astype(np.float32)
class Frame:
    def __init__(s, at=(0, 0, 0), rot=None): s.at, s.rot = V(*at), np.eye(3, dtype=np.float32) if rot is None else rot
    def inn(s, p): return (p - s.at) @ s.rot
    def out(s, q): return np.asarray(q, np.float32) @ s.rot.T + s.at
    def on(s, at, rot=None): return Frame(s.out(at), s.rot @ (np.eye(3, dtype=np.float32) if rot is None else rot))
def mix(a, b, t): t = np.clip(t, 0, 1)[..., None]; return a * (1 - t) + b * t
def soft(x, lo, hi): t = np.clip((x - lo) / (hi - lo), 0, 1); return t * t * (3 - 2 * t)
def flat(h): c = srgb(h); return lambda q, t: np.broadcast_to(c, q.shape)
class Ball:
    """an egg in a frame"""
    def __init__(s, frame, at, r, col, k=1.2, rot=None): s.f = frame.on(at, rot); s.home = frame; s.r = V(*(r if hasattr(r, '__len__') else (r, r, r))); s.col = col; s.k = k
    def box(s): e = np.abs(s.f.rot) @ s.r; return s.f.at - e, s.f.at + e
    def dist(s, p): q = s.f.inn(p); a = np.linalg.norm(q / s.r, axis=-1); b = np.linalg.norm(q / s.r ** 2, axis=-1); return a * (a - 1) / np.maximum(b, 1e-5)
    def paint(s, p): return s.col(s.home.inn(p), None)
class Limb:
    """a round stick through points that may each have their own thickness; flat: how thin it is along the frame's axis"""
    def __init__(s, frame, pts, r, col, k=.8): s.home = frame; s.p = np.array([frame.out(q) for q in pts], np.float32); s.r = np.array(r if hasattr(r, '__len__') else [r] * len(pts), np.float32); s.col = col; s.k = k
    def box(s): return (s.p - s.r[:, None]).min(0), (s.p + s.r[:, None]).max(0)
    def near(s, p):
        best = np.full(p.shape[:-1], 9e9, np.float32); at = np.zeros_like(best); n = len(s.p) - 1
        for i in range(n):
            a, d = s.p[i], s.p[i+1] - s.p[i]; t = np.clip(((p - a) @ d) / max(float(d @ d), 1e-6), 0, 1); e = np.linalg.norm(p - a - t[..., None] * d, axis=-1) - (s.r[i] + (s.r[i+1] - s.r[i]) * t); m = e < best; best = np.where(m, e, best); at = np.where(m, (i + t) / n, at)
        return best, at
    def dist(s, p): return s.near(p)[0]
    def paint(s, p): return s.col(s.home.inn(p), s.near(p)[1])
class Ear:
    """a leaf: an egg cut to a point, thin from front to back. The inside looks forward."""
    def __init__(s, frame, at, rot, wide, tall, col, thin=.5, tip=1.0, k=.5): s.f = frame.on(at, rot); s.w, s.h, s.t, s.tip = wide, tall, thin, tip; s.col = col; s.k = k
    def box(s): c = s.f.out([[x, y, z] for x in (-1, 1) for y in (-s.w, s.w) for z in (-1, s.h + .5)]); return c.min(0), c.max(0)
    def dist(s, p):
        q = s.f.inn(p); u = np.clip(q[..., 2] / s.h, 0, 1); w = s.wide(u); x = q[..., 0] + .3 * np.clip(1 - (q[..., 1] / s.w) ** 2, 0, 1) * (1 - u); z = np.where(q[..., 2] < 0, q[..., 2], np.where(q[..., 2] > s.h, q[..., 2] - s.h, 0))
        return (np.sqrt((x / s.t) ** 2 + (q[..., 1] / w) ** 2 + (z / .6) ** 2) - 1) * s.t * .9
    def wide(s, u): return s.w * np.sqrt(np.clip(1.02 - ((u - .56) / .62) ** 2, .02, 1)) if s.tip > 2 else s.w * (1 - u ** (1.5 / s.tip)) + .5      # a long ear is widest in its middle
    def paint(s, p): q = s.f.inn(p); u = np.clip(q[..., 2] / s.h, 0, 1); w = s.wide(u); return s.col(q, np.where(q[..., 0] > .02, 1 - np.abs(q[..., 1]) / w, -1))
def field(parts, p):
    d = None
    for a in parts: e = a.dist(p); d = e if d is None else smin(d, e, a.k)
    return d
def smin(a, b, k): h = np.maximum(k - np.abs(a - b), 0) / k; return np.minimum(a, b) - h * h * k / 4
def skin(parts, name='skin', step=STEP):
    lo = np.min([a.box()[0] for a in parts], 0) - 1.2; hi = np.max([a.box()[1] for a in parts], 0) + 1.2; n = np.ceil((hi - lo) / step).astype(int) + 1
    ax = [lo[i] + step * np.arange(n[i], dtype=np.float32) for i in range(3)]; D = np.full(n, 2, np.float32)
    for a in parts:
        l, h = a.box(); s = [slice(max(0, int((l[i] - 1.4 - lo[i]) / step)), min(n[i], int((h[i] + 1.4 - lo[i]) / step) + 2)) for i in range(3)]
        g = np.stack(np.meshgrid(*[ax[i][s[i]] for i in range(3)], indexing='ij'), -1); D[tuple(s)] = smin(D[tuple(s)], np.minimum(a.dist(g), 2).astype(np.float32), a.k)
    grid = openvdb.FloatGrid(2.0); grid.copyFromArray(D); v, quads = grid.convertToQuads(0.0); v = v.astype(np.float32) * step + lo
    w = np.zeros(len(v), np.float32); c = np.zeros((len(v), 3), np.float32)
    for a in parts:
        l, h = a.box(); m = np.all((v > l - 1) & (v < h + 1), 1)
        if m.any(): q = v[m]; e = np.exp(-np.maximum(a.dist(q) + .15, 0) / .13); w[m] += e; c[m] += a.paint(q) * e[:, None]
    return mesh(name, v, quads[:, ::-1], c / np.maximum(w, 1e-6)[:, None], FUR)
def mesh(name, v, faces, colour, m):
    me = bpy.data.meshes.new(name); me.from_pydata((v * .1).tolist(), [], faces.tolist() if hasattr(faces, 'tolist') else faces)
    a = me.color_attributes.new('c', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.concatenate([np.broadcast_to(colour, (len(v), 3)), np.ones((len(v), 1))], 1).astype(np.float32).ravel()); me.shade_smooth(); o = bpy.data.objects.new(name, me); S.collection.objects.link(o); me.materials.append(m); return o
def orb(frame, at, r, col, m, rot=None, n=28):
    """a small ball of its own, for eyes and noses. col(direction) in its own frame"""
    f = frame.on(at, rot); a, b = np.meshgrid(np.linspace(0, math.pi, n), np.linspace(0, 2 * math.pi, 2 * n, endpoint=False), indexing='ij'); d = np.stack([np.cos(a), np.sin(a) * np.cos(b), np.sin(a) * np.sin(b)], -1).reshape(-1, 3).astype(np.float32); k = 2 * n
    fs = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(n - 1) for j in range(k)]
    return mesh('orb', f.out(d * V(*(r if hasattr(r, '__len__') else (r, r, r)))), fs, col(d) if callable(col) else srgb(col), m)
def material(name, rough, coat, sheen=0, glow=0):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree; b = n.nodes['Principled BSDF']; a = n.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'c'; n.links.new(a.outputs[0], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = rough; b.inputs['Coat Weight'].default_value = coat; b.inputs['Coat Roughness'].default_value = .15; b.inputs['Sheen Weight'].default_value = sheen; b.inputs['Subsurface Weight'].default_value = 0
    if glow: n.links.new(a.outputs[0], b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value = glow
    return m
def stage(wide, tall, px, low=0, up=6):
    global S, FUR, GLOSS, LIGHT, FELT
    bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; FUR = material('fur', .62, .12, .25); GLOSS = material('gloss', .12, .8); LIGHT = material('light', 1, 0, 0, 1.6); FELT = material('felt', .8, 0, .3)
    w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; b = w.node_tree.nodes['Background']; b.inputs[0].default_value = (.86, .9, 1, 1); b.inputs[1].default_value = .62
    for x, y, z, size, e, c in ((-2.4, -3.6, 4.6, 3, 150, (1, .97, .92)), (3.6, -2.4, 1.4, 2, 45, (.9, .88, 1)), (.6, 3.4, 3.6, 2.4, 190, (.85, .92, 1))):
        d = bpy.data.lights.new('a', 'AREA'); d.size = size; d.energy = e; d.color = c; o = bpy.data.objects.new('a', d); S.collection.objects.link(o); o.location = (x, y, z + low * .1); t = bpy.data.objects.new('t', None); t.location = (0, 0, 1 + low * .1); S.collection.objects.link(t); k = o.constraints.new('TRACK_TO'); k.target = t; k.track_axis = 'TRACK_NEGATIVE_Z'; k.up_axis = 'UP_Y'
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = max(wide, tall) * .1; o = bpy.data.objects.new('c', c); S.collection.objects.link(o); a = math.radians(up); o.rotation_euler = (math.pi / 2 - a, 0, 0); m = (low + tall / 2 - 1.0) * .1; o.location = (0, -20 * math.cos(a), m / math.cos(a) * 1 + 20 * math.sin(a)); S.camera = o
    S.render.engine = 'CYCLES'; S.cycles.samples = 48; S.cycles.use_denoising = True; S.cycles.max_bounces = 4
    try: p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices(); [setattr(d, 'use', d.type != 'CPU') for d in p.devices]; S.cycles.device = 'GPU'
    except Exception as e: print('without the graphics card:', e)
    S.render.use_persistent_data = True; S.render.film_transparent = True; S.render.resolution_x, S.render.resolution_y = round(wide * px), round(tall * px); S.view_settings.view_transform = 'Standard'
def clean():
    for o in [o for o in S.collection.objects if o.type == 'MESH']: m = o.data; bpy.data.objects.remove(o); bpy.data.meshes.remove(m)
def shoot(to): S.render.filepath = to; bpy.ops.render.render(write_still=True)

# ---------- colours
def coat(main, light=None, dark=None, stripes=None, n=.95, belly=True):
    """a body: darker along the back, light below, stripes around it"""
    m, l, d = srgb(main), srgb(light or main), srgb(dark or main); s = srgb(stripes) if stripes else None
    def f(q, t):
        c = mix(np.broadcast_to(m, q.shape), d, soft(q[..., 2], 2.2, 5.5) * .55)
        if s is not None: c = mix(c, s, soft(np.sin(q[..., 0] * n * 2.2 + .5 * np.sin(q[..., 2] * .9)), .25, .75) * soft(q[..., 2], -.6, 1.4) * .85)
        return mix(c, l, soft(-q[..., 2], .8, 2.6)) if belly else c
    return f
def limb(main, tip=None, at=.7, rings=None, n=5):
    m, e = srgb(main), srgb(tip or main); r = srgb(rings) if rings else None
    def f(q, t):
        c = np.broadcast_to(m, q.shape)
        if r is not None: c = mix(c, r, soft(np.sin(t * n * 2 * math.pi), .1, .6) * .85)
        return mix(c, e, soft(t, at - .06, at + .06))
    return f
def spots(base, *marks):
    """patches on a coat: (colour, centre, size), in the frame of the body"""
    ms = [(srgb(c), V(*p), V(*(r if hasattr(r, '__len__') else (r, r, r)))) for c, p, r in marks]
    def f(q, t):
        c = base(q, t)
        for col, p, r in ms: d = np.linalg.norm((q - p) / r, axis=-1) + .1 * np.sin(q[..., 0] * 2.1 + q[..., 2] * 1.7); c = mix(c, col, soft(-d, -1.06, -.94))
        return c
    return f

# ---------- a head with its face, for everything with four legs
class Face:
    """at: where its middle is; the frame looks along the nose. Eyes sit on the skin, wherever that is."""
    def __init__(s, at, yaw, pitch=0, roll=0): s.f = Frame(at, turn(yaw, pitch, roll)); s.parts = []; s.lines = []; s.after = []
    def surface(s, side, up):
        """the skin in this direction: side and up in degrees from the nose"""
        a, b = math.radians(side), math.radians(up); d = V(math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)); t = np.linspace(1, 12, 400, dtype=np.float32); e = field(s.parts, s.f.out(t[:, None] * d)); i = int(np.argmax(e > 0)); return t[i] * d, d
    def eyes(s, side, up, r, iris='241c26', pupil='120d14', closed=False, slit=0, white=None, lid=None, happy=True):
        for k in (-1, 1):
            p, d = s.surface(k * side, up); a = math.degrees(math.atan2(d[1], d[0])); rot = turn(-a, up * .5)
            if closed: s.lines.append((p, r * (1.05 if happy else 1), happy, lid or '3a2a30')); continue
            i, q, w = srgb(iris), srgb(pupil), srgb(white or iris); size = .68 if iris != '241c26' else .8
            def look(d, i=i, q=q, w=w):
                b = np.hypot(d[:, 1] * (1 + slit), d[:, 2]); c = mix(np.broadcast_to(i, d.shape) * (1.25 - .55 * soft(d[:, 2], -.8, .8))[:, None], q, soft(-b, -size - .07, -size + .07)); return mix(c, q, soft(b, .84, .93))
            s.after.append(lambda p=p, d=d, rot=rot, look=look: (orb(s.f, p - d * r * .32, (r * .62, r, r * 1.14), look, GLOSS, rot), orb(s.f, p + d * r * .2 + V(0, -.34 * r - .1 * abs(k), .44 * r) @ np.eye(3), r * .30, 'ffffff', LIGHT, rot, 12), orb(s.f, p + d * r * .2 + V(0, .3 * r, -.42 * r), r * .15, 'ffffff', LIGHT, rot, 10)))
    def nose(s, up, r, col, wide=1.25, side=0): p, d = s.surface(side, up); s.after.append(lambda: orb(s.f, p - d * r * .25, (r * .8, r * wide, r * .85), col, GLOSS)); return p
    def paint(s, base):
        """the colours of the head, with closed eyes drawn in"""
        lines = [(p, r, h, srgb(c)) for p, r, h, c in s.lines]
        def f(q, t):
            c = base(q, t)
            for p, r, h, col in lines:
                side = 1 if p[1] > 0 else -1; b = (np.arctan2(q[..., 1], q[..., 0]) - math.atan2(p[1], p[0])) * math.hypot(p[0], p[1]); z = q[..., 2] - p[2]; arc = (.5 * (1 - (b / r) ** 2) - .25) * r * (-1 if h else 1); near = np.linalg.norm(q - p, axis=-1) < r * 2.2
                c = mix(c, col, soft(-np.hypot(np.maximum(np.abs(b) - r, 0), z - arc), -.34, -.16) * near)
            return c
        return f
def mouth(base, nose, size=.9, col='5a3a40'):
    """a small w below the nose"""
    c0 = srgb(col)
    def f(q, t):
        c = base(q, t); y, z = q[..., 1] - nose[1], q[..., 2] - nose[2]; d = np.minimum(np.abs(np.hypot(np.abs(y) - size * .5, z + size * .62) - size * .5) + np.maximum(z + size * .62, 0) * 2, np.hypot(y, np.maximum(np.abs(z + size * .3) - size * .3, 0))); return mix(c, c0, soft(-d, -.26, -.1) * (q[..., 0] > nose[0] - 2.4) * .85)
    return f
def ear_paint(out, inn, tip=None):
    o, i, e = srgb(out), srgb(inn), srgb(tip or out)
    return lambda q, t: mix(mix(np.broadcast_to(o, q.shape), e, soft(q[..., 2], 1.6, 3.2)), i, soft(t, .22, .42))

# ---------- how it goes: eight pictures, one point and a fifth of ground for each
def step(phase, reach=3.0, lift=1.7):
    """where a foot is: (forward, up)"""
    p = phase % 1
    if p < .62: return reach - 2 * reach * p / .62, 0
    u = (p - .62) / .38; return -reach + 2 * reach * (.5 - .5 * math.cos(math.pi * u)), lift * math.sin(math.pi * u)
def leg(B, hip, foot, r, col, bend=.6, paw=None, pr=None, k=1.0):
    """two bones and a paw; bend: how far the joint stands out to the front"""
    h, f = V(*hip), V(*foot); m = (h + f) / 2 + V(bend, 0, .1); pr = pr or r * 1.12
    return [Limb(B, [h, m, f + V(0, 0, pr * .55)], [r * 1.25, r, r * .92], col, k), Ball(B, f + V(.45, 0, pr * .72), (pr * 1.22, pr, pr * .78), paw or (lambda q, t: col(q, np.ones(q.shape[:-1]))), .5)]
def bezier(pts, n=9): t = np.linspace(0, 1, n)[:, None]; p = [V(*q) for q in pts]; return (1 - t) ** 3 * p[0] + 3 * (1 - t) ** 2 * t * p[1] + 3 * (1 - t) * t * t * p[2] + t ** 3 * p[3]

# ---------- cats, dogs and the fox share a body
KIND = dict(size=1, long=1, fat=1, head=1.06, leg=1, legs=1.35, yaw=57, tail=(1.15, .8), tailform='up', socks=None, ears='cat', ear=(2.1, 3.2), eye=1.34, iris='241c26', slit=0, muzzle=(1.9, 1.75, 1.3), snout=0, noser=.52, nose='d9777f', cheek=1, line='5a3a40')
ANIMALS = {
 'cat': dict(main='f0a04e', light='fff3e2', dark='de8636', stripes='cf702a', iris='6f9a3a', inner='f3a6a0', socks='fff3e2', tailtip='f0a04e', blaze='fff3e2'),
 'british-cat': dict(main='8694ad', light='a0adc3', dark='6d7b96', iris='f39a24', inner='8d8aa6', nose='56607a', fat=1.2, head=1.1, leg=.86, legs=1.6, ear=(2.3, 2.6), cheek=1.25, tail=(1.55, 1.3), eye=1.36, tailtip='8694ad', line='4b556e'),
 'scottish-cat': dict(main='d3c6b8', light='fcf7ef', dark='b8a796', stripes='b19f8c', iris='cf8730', inner='e6b8b0', ears='fold', fat=1.12, head=1.1, leg=.92, legs=1.5, cheek=1.18, tail=(1.45, 1.15), eye=1.45, socks='fcf7ef', blaze='fcf7ef', tailtip='b19f8c'),
 'tuxedo-cat': dict(main='34333f', light='ffffff', dark='24232d', iris='9ccf4a', inner='e59aa2', socks='ffffff', blaze='ffffff', bib='ffffff', tailtip='34333f', nose='e58a94', line='4a4350'),
 'black-cat': dict(main='3a3644', light='3f3b4a', dark='2a2733', iris='ffcc3d', inner='6d5a70', nose='1c1a22', ear=(2.6, 4.1), legs=1.25, tailtip='3a3644', line='16141b', fat=.95),
 'grey-cat': dict(main='a3abbd', light='f6f7fb', dark='848da3', stripes='69728a', iris='7fae58', inner='eab0b0', socks='f6f7fb', blaze='f6f7fb', tailtip='69728a', rings='69728a'),
 'siamese-cat': dict(main='f3e6d2', light='fbf3e6', dark='dcc6a8', iris='3f9df0', inner='7a5a50', points='54392f', nose='33221d', ear=(2.9, 4.4), fat=.88, legs=1.15, head=.95, cheek=.85, leg=1.08, tail=(.95, .65), socks='54392f', tailtip='54392f', line='2c1c18'),
 'calico-cat': dict(main='fdf8f0', light='ffffff', dark='f3eadd', iris='c08a2c', inner='f3a6a0', patches=True, socks='ffffff', tailtip='3f3840'),
 'white-cat': dict(main='f0edf4', light='f8f6fb', dark='dcd6e6', iris='4aa3f2', inner='f6b3bd', fat=1.08, cheek=1.3, tail=(1.9, 1.5), tailtip='f0edf4', nose='ee95a3', long=1),
 'dog': dict(form='dog', main='dba062', light='fff4e4', dark='c4864a', ears='flop', earcol='8a5633', inner='a56c45', socks='fff4e4', blaze='fff4e4', tailtip='fff4e4', nose='2b2024', tail=(1.1, .8), tailform='wag'),
 'husky-dog': dict(form='dog', main='66728a', light='ffffff', dark='4d586e', ears='cat', ear=(2.2, 3.4), inner='e8c8c4', socks='ffffff', mask='ffffff', iris='6cc6ff', tail=(2.2, 1.7), tailform='curl', tailtip='ffffff', nose='23232c', fat=1.08),
 'black-dog': dict(form='dog', main='3f3a42', light='d9995a', dark='2d2930', ears='flop', earcol='2a262c', inner='4a434c', socks='d9995a', brows='d9995a', muzzled='d9995a', tailtip='3f3a42', nose='151217', tail=(.9, .55), tailform='wag', leg=.74, long=1.12, legs=1.45),
 'fox': dict(form='fox', main='f07a34', light='fff6ec', dark='dc6222', ears='cat', ear=(2.4, 4.1), inner='fbe3d2', eartip='46302e', socks='46302e', cheeks='fff6ec', tail=(1.7, 3.0), tailform='brush', tailtip='fff6ec', nose='2a1f22', legs=1.2, leg=1.05, fat=.94, sleepy=True),
}
def four(name, pose):
    K = {**KIND, **ANIMALS[name]}; form = K.get('form', 'cat'); dog, fox = form == 'dog', form == 'fox'
    if dog: K = {**K, 'muzzle': (2.5, 1.75, 1.45), 'snout': 1.5, 'noser': .8, 'eye': 1.2 if K['iris'] != '241c26' else 1.12, 'line': '3a2a2c'}
    if fox: K = {**K, 'muzzle': (2.6, 1.25, 1.05), 'snout': 1.8, 'noser': .82, 'eye': 1.12, 'cheek': 1.05}
    if K['ears'] == 'flop' : K = {**K, 'ear': (1.9, 4.6)}
    fat, hs = K['fat'], K['head']; body = coat(K['main'], K['light'], K['dark'], K.get('stripes'))
    if K.get('patches'): body = spots(coat(K['main'], K['light'], K['dark']), ('ef9a48', (-4.6, 0, 2.2), (3.0, 9, 3.2)), ('453d46', (1.6, 0, 3.4), (2.3, 9, 2.8)))
    if K.get('bib'): body = spots(body, (K['bib'], (6.6, 0, -.8), (3.4, 9, 3.6)))
    if K.get('points'): body = coat(K['main'], K['light'], K['dark'])
    sock = K['socks'] or K['main']; lc = limb(K['main'], sock, .62 if not fox else .5); lfar = lc
    walk = pose.startswith('walk'); i = int(pose[-1]) if walk else 0; ph = i / 8; sit = pose in ('sit', 'blink', 'act0', 'act1'); sleep = pose.startswith('sleep'); closed = pose in ('blink', 'sleep0', 'sleep1') or sit and pose.startswith('act') and not dog
    parts = []; L = K['long']
    tr = K['tail']; tcol = limb(K['main'], K['tailtip'], .72 if fox or K['tailtip'] in ('ffffff', 'fff4e4') else .8, K.get('rings') or K.get('stripes'), 3.4)
    if K.get('points'): tcol = limb('54392f', '54392f')
    def tail(B, a, b, c, d, r=None):
        r = r or tr; n = 21; u = np.linspace(0, 1, n)
        rad = (np.interp(u, (0, .25, .62, .88, 1), (r[0] * .75, r[1] * .8, r[1], r[1] * .72, .35)) if fox else np.interp(u, (0, .5, 1), (r[0], (r[0] + r[1]) / 2 * (1.08 if r[1] > 1 else 1), r[1])))
        parts.append(Limb(B, bezier((a, b, c, d), n), rad, tcol, 1.0))
    if walk or pose == 'play':
        bob = .28 * math.cos(4 * math.pi * ph) if walk else 0; low = 7.4 * K['leg']; B = Frame((-1.4, 0, low + bob), turn(16, -13 if pose == 'play' else 0))
        parts += [Ball(B, (-3.8 * L, 0, .1), (4.1, 3.5 * fat, 3.65 * fat), body, 2), Ball(B, (0, 0, -.1), (4.6 * L, 3.25 * fat, 3.35 * fat), body, 2.4), Ball(B, (3.9 * L, 0, .3), (3.6, 3.35 * fat, 3.7 * fat), body, 2.4)]
        lr = K['legs']
        for far, front, p0 in ((1, 0, .5), (1, 1, .75), (0, 0, 0), (0, 1, .25)):
            x, z = step(ph + p0) if walk else ((3.4, 0) if front else (-.8, 0)); s = (1.75 if far else -1.75) * fat ** .5; hx = (4.1 if front else -4.4) * L
            foot = B.inn(np.asarray(Frame(B.at * V(1, 1, 0), turn(16)).out((hx + x * .92, s, z)), np.float32)); parts += leg(B, (hx - (0 if front else .2), s, -1.0), foot, lr, lc, -.5 if front else .7)
        sw = math.sin(2 * math.pi * ph) * 1.1
        if K['tailform'] == 'up': tail(B, (-6.6 * L, 0, 1.4), (-10.2, sw * .3, 1.6), (-9.6, sw, 7), (-12.2, sw * 1.5, 9.6))
        elif K['tailform'] == 'wag': tail(B, (-6.9 * L, 0, 1.6), (-8.4, 0, 2.6), (-9.6, sw * 1.6, 5), (-10.0, sw * 2.8, 7.6))
        elif K['tailform'] == 'curl': tail(B, (-6.6 * L, 0, 2.0), (-9.6, 0, 5.2), (-7.4, sw * .5 - .5, 9.4), (-4.4, sw - 1, 6.3))
        else: tail(B, (-6.4, 0, .8), (-10, sw * .4, .6), (-11.5, sw, 3.4), (-15.4, sw * 1.4, 2.6))
        hp = B.out((6.9 * L, -.8, 5.6 + (0 if not dog else .1))) + V(0, 0, .25 * math.sin(4 * math.pi * ph) if walk else .6); F = Face(hp, K['yaw'], 0 if walk else 14, 0); neck = (B, (4.4 * L, -.2, 1.6))
        if form == 'dog' and K['leg'] < .8: F.f.at[2] += .8
    elif sit:
        lean = 0; B = Frame((-2.2, 0, 0), turn(22)); T = Frame(B.out((0, 0, 6.6)), turn(22, 52)); chest = spots(body, (K['light'], (2.4, 0, -3.0), (4.6, 2.7, 2.6))) if (K['light'] != K['main']) else body
        parts += [Ball(B, (-1.6, 0, 4.4), (4.6, 4.5 * fat, 4.5), lambda q, t: body(q - V(0, 0, 4.2), t), 2), Ball(T, (1.2, 0, -.1), (5.2, 3.35 * fat, 3.3 * fat), chest, 2.6)]
        lr = K['legs']; up = pose.startswith('act')
        for far in (1, 0):
            s = 1.65 if far else -1.65; parts += [Ball(B, (-.4, 3.3 * (1 if far else -1) * fat ** .5, 3.0), (3.4, 1.7, 3.0), lambda q, t: body(q - V(0, 0, 3.2), t), 1.2), Ball(B, (2.2, 3.7 * (1 if far else -1) * fat ** .5, 1.0), (2.1, 1.25, 1.0), flat(sock), .6)]
            if up and not far and not dog: h = B.inn(hw := V(5.6, -5.4, 11.0 if pose == 'act0' else 12.8)); parts += [Limb(B, [(3.0, s, 8.6), (5.4, s - 1.6, 7.6), h], [lr * 1.2, lr, lr], lc, 1), Ball(B, h, (1.55, 1.45, 1.5), flat(sock), .5)]
            else: parts += leg(B, (2.7, s, 8.2), (4.5, s * .95, 0), lr, lc, .25)
        w = {'act0': 1.6, 'act1': -1.6}.get(pose, 0) if dog else 0
        if fox: tail(B, (-5.0, 0, 2.2), (-9.5, -1, 1.2), (-9.4, -5.5, 2.2), (-2.6, -6.6, 2.4), (1.6, 2.5))
        elif K['tailform'] == 'curl': tail(B, (-5.0, 0, 3), (-9.4, w, 3.2), (-9.6, w, 9), (-6.6, w, 7.6))
        elif dog: tail(B, (-5.2, 0, 2), (-8, 0, 1.6), (-9.6, w, 3), (-11, w * 1.6, 5.6 + abs(w) * .4))
        else: tail(B, (-5.0, 0, 1.5), (-10, -.5, .4), (-9.6, -5.5, 1), (-3.2, -6.0, 1.3))
        F = Face(B.out((3.1, -1.0, 14.3)), K['yaw'] + 4, (-8 if up and not dog else 2 if not (up and dog) else 7), 6 if up and not dog else 0); neck = (B, (1.8, 0, 10.4))
    else:
        g = 1.05 if pose == 'sleep1' else 1; B = Frame((-1.5, 0, 0), turn(8)); mound = lambda q, t: body((q - V(0, 0, 3.4)) * V(1, 1, 1.1), t)
        parts += [Ball(B, (-1.0, 1.0, 3.7 * g), (8.0, 5.6, 3.9 * fat ** .5 * g), mound, 2), Ball(B, (-4.6, -.6, 3.7 * g), (4.6, 4.9, 3.8 * fat ** .5 * g), mound, 2.4), Ball(B, (-4.0, -4.2, 2.0), (3.6, 2.0, 2.0), mound, 1.0)]
        parts += [Limb(B, [(2.5, -3.4, 1.8), (6.0, -4.9, 1.6), (9.6, -5.4, 1.6)], [1.5, 1.35, 1.3], limb(K['main'], sock, .6), .8)]
        if fox: tail(B, (-8.0, 1, 1.8), (-13.0, -4, 2.0), (-8, -8.0, 2.8), (3.2, -7.2, 2.9), (1.5, 2.3))
        elif K['tailform'] == 'curl' or dog: tail(B, (-8.0, 1, 2), (-12, -3, 1.7), (-9.5, -6, 2.0), (-4.4, -6.6, 2.3))
        else: tail(B, (-8.2, 1, 1.6), (-12.6, -4, 1.4), (-8, -7.4, 1.7), (1.0, -7.0, 1.9))
        F = Face(B.out((5.4, -3.2, 5.7 * hs ** .5 + (g - 1) * 4)), 58, -8, 5); neck = (B, (3.2, -1.2, 3.6))
    # ---- the head
    f = F.f; hx, hy, hz = 4.35 * hs, 4.95 * hs * (.96 if fox else 1), 4.25 * hs; mz = K['muzzle']; sn = K['snout']; main, light = K['main'], K['light']; white = K.get('blaze') or K.get('mask') or K.get('cheeks')
    skull = Ball(f, (0, 0, 0), (hx, hy, hz), None, 1.4); cheeks = [Ball(f, (.9, k * 2.5 * hs, -1.5 * hs), (2.6 * hs, 2.2 * hs * K['cheek'], 2.1 * hs), None, 1.4) for k in (-1, 1)]; ml = Ball(f, (2.9 * hs + sn * .75, 0, -1.75 * hs), (mz[0] + sn * .35, mz[1], mz[2]), None, 1.0)
    puffs = [] if dog or fox else [Ball(f, (3.7 * hs, k * .85, -1.65 * hs), (1.25, 1.12, .98), None, .5) for k in (-1, 1)]
    F.parts = [skull, *cheeks, ml, *puffs]; np_ = F.nose(-12 if not dog and not fox else -9, K['noser'], K['nose'], 1.25)
    F.eyes(29 if not fox else 31, 7 if not dog else 13, K['eye'] * hs ** .5, K['iris'], closed=closed, slit=K['slit'], happy=True, lid='17131a' if name in ('black-cat', 'tuxedo-cat', 'black-dog') else '4a3238')
    if name in ('black-cat', 'black-dog', 'tuxedo-cat'): F.lines = [(p, r, h, 'a79db4') for p, r, h, c in F.lines]
    m0, l0, w0 = srgb(main), srgb(light), srgb(white) if white else None; st = srgb(K['stripes']) if K.get('stripes') else None; ptc = srgb(K['points']) if K.get('points') else None; dk = srgb(K['dark'])
    def face(q, t):
        x, y, z = q[..., 0] / hs, q[..., 1] / hs, q[..., 2] / hs; c = mix(np.broadcast_to(m0, q.shape), dk, soft(z, 1.5, 4.2) * .4)
        if st is not None:
            c = mix(c, st, soft(np.cos(y * 2.6), .35, .8) * soft(z, 1.9, 2.8) * (np.abs(y) < 3) * .9); c = mix(c, st, soft(np.sin(z * 3.0 + 1.0), .3, .8) * soft(np.abs(y) - x * .5, 2.4, 3.2) * soft(-z, -1.4, -.4) * .8)
        if K.get('patches'): c = mix(c, srgb('ef9a48'), soft(-np.hypot(y + 3.0, z - 2.8), -3.25, -3.0)); c = mix(c, srgb('453d46'), soft(-np.hypot(y - 3.2, z - 2.6), -3.05, -2.8))
        if K.get('blaze'): c = mix(c, w0, np.maximum(soft(-(np.hypot(y / 2.5, (z + 2.2) / 2.2)), -1.08, -.92), soft(-np.abs(y) - .28 * (z - .5), -.75, -.45) * soft(-z, -3.0 if K.get('bib') or dog else -.8, 0)) * soft(x, .2, 1.6))
        if K.get('mask'): c = mix(c, w0, soft(-np.minimum(np.hypot((np.abs(y) - 2.0) / 2.5, (z + .2) / 2.6), np.hypot(y / 3.6, (z + 2.6) / 2.4)), -1.06, -.94) * soft(x, -.6, .6))
        if K.get('cheeks'): c = mix(c, w0, soft(np.abs(y) * 1.1 - z * 1.25, 1.75, 2.25) * soft(-z, -.6, -.1)); 
        if K.get('muzzled'): c = mix(c, srgb(K['muzzled']), soft(-np.hypot(y / 2.3, (z + 2.2) / 1.7), -1.08, -.92) * soft(x, 1, 2)); c = mix(c, srgb(K['muzzled']), soft(-np.hypot(np.abs(y) - 1.75, z - 2.6), -.95, -.7) * soft(x, 1, 2))
        if ptc is not None: c = mix(c, ptc, soft(-np.hypot(y / 3.1, (z + .8) / 3.0), -1.25, -.55) * soft(x, .8, 2.4))
        if not white and ptc is None and not K.get('muzzled') and l0 is not m0: c = mix(c, l0, soft(-np.hypot(y / 2.3, (z + 2.3) / 1.8), -1.1, -.9) * soft(x, 1, 2) * .8)
        return c
    look = F.paint(mouth(face, np_ - V(0, 0, K['noser'] * .5), .95 if not fox else .6, K['line']))
    for p in F.parts: p.col = look
    parts.append(Limb(neck[0], [neck[1], neck[0].inn(f.out((-1.2, 0, -1.6)))], [3.0 * fat ** .5, 2.8], (spots(body, (K['light'], (6.5, -2, 5), (3.6, 6, 6))) if K.get('bib') or fox and False else (lambda q, t: np.broadcast_to(m0, q.shape))), 2.0)); parts += F.parts
    ew, eh = K['ear']; ec = K.get('earcol') or (K['points'] if K.get('points') else main)
    for k in (-1, 1):
        col = 'ef9a48' if K.get('patches') and k < 0 else '453d46' if K.get('patches') else ec
        if K['ears'] == 'cat': parts.append(Ear(f, (-.5 * hs, k * 2.5 * hs, 2.75 * hs), turn(-k * 24, -4) @ turn(0, 0, -k * 17), ew, eh, ear_paint(col, K['inner'], K.get('eartip') or col), .6, 1.0, .6))
        elif K['ears'] == 'fold': parts.append(Ear(f, (.7 * hs, k * 2.7 * hs, 3.7 * hs), turn(-k * 28, -4) @ turn(0, -112) @ turn(0, 0, -k * 10), 1.9, 2.5, ear_paint(K['stripes'], K['stripes']), .55, 1.3, .6))
        else: w = 7 * math.sin(4 * math.pi * ph) if walk else 0; R = turn(k * 8, 6 + w, -k * 9); parts += [Ball(f, (-.5, k * 4.3 * hs, 2.0 * hs), (1.7, 1.1, 1.5), flat(ec), .7, R), Ball(f, (-.7, k * 5.0 * hs, -.9 * hs), (1.95, .8, 3.1), flat(ec), .5, R)]
    skin(parts); [a() for a in F.after]
    if dog and pose in ('act0', 'act1', 'play'):
        p, d = F.surface(0, -34); orb(f, p + V(-.1, 0, -.5), (.45, .8, 1.0), 'f0808c', FUR)

# ---------- rabbits
def rabbit(name, pose):
    main, light, dark, inner, nose = dict(rabbit=('f6f1f6', 'ffffff', 'e3d8e6', 'f5b0bd', 'ee95a3'), **{'brown-rabbit': ('b98659', 'fcefdd', '9a6a42', 'eab0a4', '7a4a3c')})[name]; body = coat(main, light, dark); lc = limb(main, light, .75); parts = []
    walk = pose.startswith('walk'); i = int(pose[-1]) if walk else 0; ph = i / 8; sleep = pose.startswith('sleep'); hop = max(0, math.sin(2 * math.pi * (ph - .12))) if walk else 0; closed = sleep or pose in ('blink', 'act0', 'act1'); act = pose.startswith('act')
    if act: B = Frame((-2.2, 0, 6.2), turn(24, 42))
    else: B = Frame((-2.0, 0, 5.0 + hop * 3.0 - (1.0 if sleep else 0)), turn(18, (13 * math.cos(2 * math.pi * (ph - .12)) if walk else 6 if not sleep else 0) - (14 if pose == 'play' else 0)))
    g = 1.05 if pose == 'sleep1' else 1; st = 1 + .1 * hop
    parts += [Ball(B, (-2.4 * st, 0, .4), (5.1, 4.4, 4.7 * g), body, 2.4), Ball(B, (2.8 * st, 0, 0), (4.2, 3.5, 3.6 * g), body, 2.6), Ball(B, (-7.2 * st, 0, 1.4), (2.0, 2.0, 2.0), flat(light), .5)]
    G = Frame(B.at * V(1, 1, 0), turn(18)); reach = math.cos(2 * math.pi * (ph - .12)) if walk else 0
    for s in (1, -1):
        parts.append(Ball(B, (-2.6 * st, s * 3.3, -1.6), (3.3, 1.7, 3.0), body, 1.2))
        if act: parts += [Ball(G, (1.8, s * 3.0, .95), (3.0, 1.25, .95), flat(light), .5), Limb(B, [(4.6, s * 1.6, -1.6), (6.6, s * 1.9, -3.8), (8.6 if pose == 'act0' else 9.7, s * 1.3 - .4, -3.0)], [1.4, 1.2, 1.25], lc, .9)]
        else:
            hf = G.out((-1.6 - 3.4 * hop * reach - (2.2 * hop), s * 3.0, .95 + hop * 1.6)); ff = G.out((4.6 + 2.0 * hop * (.4 + reach), s * 1.7, .1 + hop * 2.6)); parts += [Ball(G, G.inn(hf), (3.0, 1.3, .95), flat(light), .7, turn(0, -28 * hop)), Limb(B, [B.inn(hf + V(-1, 0, .3)), (-2.6 * st, s * 3, -2)], [1.2, 1.8], body, 1), *leg(B, (3.6 * st, s * 1.7, -1.4), B.inn(ff), 1.2, lc, -.2)]
    F = Face(B.out((6.0 * st, -.9, 5.2 - (1.6 if sleep else 0))) if not act else B.out((5.8, -.8, 3.7)), 54, -4 if act or sleep else 2, 0); f = F.f
    F.parts = [Ball(f, (0, 0, 0), (4.0, 4.1, 3.9), None, 1.4), *[Ball(f, (1.5, k * 1.9, -1.5), (2.3, 2.1, 1.9), None, 1.2) for k in (-1, 1)], *[Ball(f, (3.4, k * .75, -1.35), (1.1, 1.0, .9), None, .5) for k in (-1, 1)]]
    n = F.nose(-8, .48, nose); F.eyes(36, 9, 1.28, '241c26', closed=closed, lid='5a3f48'); m0, l0, bl = srgb(main), srgb(light), srgb('f7b9c0')
    def face(q, t): c = np.broadcast_to(m0, q.shape); c = mix(c, l0, soft(-np.hypot(q[..., 1] / 2.6, (q[..., 2] + 2) / 1.9), -1.1, -.9) * soft(q[..., 0], 1, 2)); return mix(c, bl, soft(-np.hypot(np.abs(q[..., 1]) - 3.0, q[..., 2] + 1.5), -1.3, -.4) * .55 * soft(q[..., 0], .5, 1.5))
    look = F.paint(mouth(face, n - V(0, 0, .25), .75))
    for p in F.parts: p.col = look
    parts += F.parts + [Limb(B, [(4.2 * st, 0, 1.4), B.inn(f.out((-1, 0, -1.2)))], [2.8, 2.7], body, 1.8)]; back = (62 if sleep else 24 + 26 * hop if walk else 16 if not act else 40)
    for k in (-1, 1): parts.append(Ear(f, (-.7, k * 1.5, 2.9), turn(-k * 14, back) @ turn(0, 0, -k * (13 if k < 0 else 15)), 1.5, 6.7, ear_paint(main, inner), .62, 2.6, .7))
    skin(parts); [a() for a in F.after]

# ---------- birds
def duck(name, pose, young=False):
    main, light, dark, bill = ('ffd84a', 'ffeb98', 'f3bd2c', 'ff9430') if young else ('fbfaf6', 'ffffff', 'e2e4ea', 'ff9a2e'); parts = []; walk = pose.startswith('walk'); i = int(pose[-1]) if walk else 0; ph = i / 8; sleep = pose.startswith('sleep'); act = pose.startswith('act'); roll = 7 * math.sin(2 * math.pi * ph) if walk else 0; g = 1.05 if pose == 'sleep1' else 1; closed = sleep or pose == 'blink'
    O = Frame(); B = Frame(O.out((-1.6, 0, (6.4 if not sleep else 4.0) + (.3 * abs(math.sin(2 * math.pi * ph)) if walk else 0))), turn(20, 6 if not pose == 'play' else -8, roll)); body = coat(main, light, dark)
    parts += [Ball(B, (0, 0, 0), (6.6 if not young else 5.2, 4.5, 4.3 * g), body, 2), Ball(B, (3.4, 0, .6), (3.6, 3.7, 3.8), body, 2.2), Limb(B, [(-4.4, 0, 1.2), (-7.0, 0, 2.8), (-8.4, 0, 4.6)], [2.6, 1.5, .5], body, 1.6)]
    flap = {'act0': 34, 'act1': -4}.get(pose, 0)
    for s in (1, -1): parts.append(Ball(B, (-1.4, s * (4.0 + flap * .05), .7 + flap * .07), (4.2, 1.15, 2.5), coat(dark if not young else main, main, dark), .5, turn(-s * 6, -10, s * flap)))
    if not sleep:
        for s, p0 in ((1, .5), (-1, 0)):
            x, z = step(ph + p0, 2.6, 1.5) if walk else (.6, 0); G = Frame(O.out((-1.2, 0, 0)), turn(20)); ft = V(x, s * 1.9, z); parts += [Limb(G, [(-.4, s * 1.8, 4), ft + V(-.5, 0, .7)], [.75, .62], flat(bill), .4), Ball(G, ft + V(.6, 0, .55), (2.0, 1.55, .55), flat(bill), .5)]
    hs = 1.0 if not young else 1.12; F = Face(B.out((4.6, -.6, 9.4 if not young else 7.4) if not sleep else (3.0, -2.6, 5.0)), 50, 0 if not sleep else -14, 0); f = F.f
    F.parts = [Ball(f, (0, 0, 0), (3.7 * hs, 3.75 * hs, 3.65 * hs), None, 1.4), *[Ball(f, (1.1, s * 1.7, -1.1), (2.1, 1.8, 1.7), None, 1) for s in (-1, 1)]]
    if not young or True: F.eyes(37, 13, 1.12 * hs, '241c26', closed=closed, lid='4a3a3a')
    m0, bl = srgb(main), srgb('ffb9a0'); look = F.paint(lambda q, t: mix(np.broadcast_to(m0, q.shape), bl, soft(-np.hypot(np.abs(q[..., 1]) - 2.7, q[..., 2] + 1.1), -1.2, -.4) * .5 * soft(q[..., 0], .5, 1.5)))
    for p in F.parts: p.col = look
    if not sleep: parts.append(Limb(B, [(3.6, 0, 2), B.inn(f.out((-.6, 0, -1.6)))], [3.0, 2.3], body, 1.8))
    parts += F.parts + [Ball(f, (4.0 * hs, 0, -.55), (2.0, 1.75, .72), flat(bill), .35, turn(0, 6)), Ball(f, (3.7 * hs, 0, -1.15), (1.6, 1.4, .55), flat('e87d22'), .3)]
    skin(parts); [a() for a in F.after]
def penguin(name, pose):
    navy, white, deep, bill = '3a4a70', 'fbfcff', '2a3757', 'ffa42e'; parts = []; walk = pose.startswith('walk'); i = int(pose[-1]) if walk else 0; ph = i / 8; sleep = pose.startswith('sleep'); act = pose.startswith('act'); g = 1.04 if pose == 'sleep1' else 1; roll = 8 * math.sin(2 * math.pi * ph) if walk else 0; yaw = 48
    B = Frame((0, 0, (7.6 if not sleep else 6.3) + (.3 * abs(math.sin(2 * math.pi * ph)) if walk else 0)), turn(yaw, -5 if walk or pose == 'play' else 0, 0) @ turn(0, 0, roll)); n, w, d = srgb(navy), srgb(white), srgb(deep)
    def body(q, t): c = mix(np.broadcast_to(n, q.shape), d, soft(-q[..., 0], -1, 4)); return mix(c, w, soft(-np.hypot(q[..., 1] / 3.9, (q[..., 2] + .8) / 6.2), -1.05, -.95) * soft(q[..., 0], .2, .9))
    parts += [Ball(B, (0, 0, -.6), (5.0, 5.3, 6.6 * g if not sleep else 5.6 * g), body, 2), Limb(B, [(-3.6, 0, -4.4), (-6.0, 0, -5.8)], [1.5, .5], flat(deep), 1)]
    up = {'act0': 62, 'act1': 28, 'play': 48}.get(pose, 9 if not walk else 16)
    for s in (1, -1): a = math.radians(up); parts.append(Limb(B, [(0, s * 4.3, 2.2), (.2, s * (4.6 + 2.6 * math.sin(a)), 2.2 - 2.6 * math.cos(a)), (.4, s * (4.7 + 5.2 * math.sin(a)), 2.2 - 5.2 * math.cos(a))], [1.2, 1.25, .75], flat(navy), .6))
    for s, p0 in ((1, .5), (-1, 0)): x, z = step(ph + p0, 2.0, 1.2) if walk else (1.6, 0); G = Frame((0, 0, 0), turn(yaw)); parts.append(Ball(G, (x + (.8 if walk else 1.8), s * 2.2, .75 + z), (2.2, 1.6, .75), flat(bill), .4))
    F = Face(B.out((.7, 0, 7.4 if not sleep else 5.5)), yaw + 4, 0 if not sleep else -16, roll * .5 if walk else 0); f = F.f; F.parts = [Ball(f, (0, 0, 0), (4.4, 4.75, 4.35), None, 1.8)]; F.eyes(27, 5, 1.2, '241c26', closed=sleep or pose == 'blink', lid='3a3548'); bl = srgb('ffb6b0'); ye = srgb('ffd36a')
    def face(q, t):
        y, z = q[..., 1], q[..., 2]; c = np.broadcast_to(n, q.shape); m = np.minimum(np.hypot((np.abs(y) - 1.75) / 2.1, (z - .3) / 2.5), np.hypot(y / 3.4, (z + 2.2) / 2.4)); c = mix(c, w, soft(-m, -1.06, -.94) * soft(q[..., 0], .4, 1.1)); return mix(c, bl, soft(-np.hypot(np.abs(y) - 3.0, z + 1.6), -1.1, -.4) * .7 * soft(q[..., 0], .4, 1.2))
    F.parts[0].col = F.paint(face); parts += F.parts + [Limb(f, [(4.0, 0, -.8), (5.9, 0, -1.15)], [.95, .4], flat(bill), .3)]
    skin(parts); [a() for a in F.after]

# ---------- the hedgehog: a dome of soft spines
def hedgehog(name, pose):
    parts = []; cream, brown = 'f8e3c8', '7a5642'; walk = pose.startswith('walk'); i = int(pose[-1]) if walk else 0; ph = i / 8; sleep = pose.startswith('sleep'); act = pose.startswith('act'); g = 1.04 if pose == 'sleep1' else 1
    B = Frame((-2.2, 0, (6.6 if not sleep else 6.0) + (.22 * math.cos(4 * math.pi * ph) if walk else 0)), turn(20, 0 if not act else 9)); C = Ball(B, (0, 0, .2), (7.4, 5.6, 6.0 * g), flat(brown), 1); parts += [C, Ball(B, (3.4, -.4, -1.6), (4.6, 4.3, 3.7), flat(cream), 1.2), Ball(B, (0, 0, -2.2), (6.0, 4.7, 3.2), flat(cream), .8)]
    if not sleep:
        for far, front, p0 in ((1, 0, .5), (1, 1, 0), (0, 0, 0), (0, 1, .5)): x, z = step(ph + p0, 1.6, .9) if walk else (0, 0); s = 2.3 if far else -2.9; G = Frame((-2.2, 0, 0), turn(20)); parts.append(Ball(G, ((3.8 if front else -2.4) + x, s, 1.05 + z), (1.75, 1.25, 1.05), flat('e3b58f'), .6))
    F = Face(B.out((6.8, -1.4, -.9) if not sleep else (5.0, -2.6, -1.8)), 46, 8 if act else -2 if not sleep else -14); f = F.f; F.parts = [Ball(f, (0, 0, 0), (3.5, 3.7, 3.4), None, 1.6), Limb(f, [(1.8, 0, -.7), (4.9, 0, -.5 + (.5 if pose == 'act1' else 0))], [2.1, .8], None, 1.2)]
    F.nose(-6, .78, '2b2024', 1.1); F.eyes(37, 13, 1.12, '241c26', closed=sleep or pose == 'blink' , lid='4a3238'); m0, bl = srgb(cream), srgb('f5a99a'); look = F.paint(lambda q, t: mix(np.broadcast_to(m0, q.shape), bl, soft(-np.hypot(np.abs(q[..., 1]) - 2.7, q[..., 2] + 1.0), -1.2, -.4) * .6 * soft(q[..., 0], .4, 1.4)))
    for p in F.parts: p.col = look
    parts += F.parts
    for k in (-1, 1): parts.append(Ball(f, (-.4, k * 2.9, 2.7), (.7, 1.35, 1.35), flat('d9a27f'), .4))
    skin(parts); [a() for a in F.after]
    rnd = random.Random(3); v, fs, cs = [], [], []; N = 420; gold = math.pi * (3 - 5 ** .5); base, tip = srgb('6a4736'), srgb('e9c9a4'); fc = B.inn(f.at)
    for j in range(N):      # spines, laid evenly over the back and combed towards the tail
        z = 1 - 2 * (j + .5) / N; r = math.sqrt(1 - z * z); d = V(r * math.cos(j * gold), r * math.sin(j * gold), z); p = C.r * d + V(0, 0, .2)
        if d[2] < -.42 - .2 * d[0] or np.linalg.norm((p - fc) * V(1, 1, 1)) < (4.3 if not sleep else 4.1) or d[0] > .93: continue
        nrm = d / C.r; nrm /= np.linalg.norm(nrm); h = nrm + V(-.62, 0, .12) + V(*(rnd.uniform(-.1, .1) for _ in range(3))); h /= np.linalg.norm(h); a = np.cross(h, V(0, .3, 1)); a /= np.linalg.norm(a); b = np.cross(h, a); o = len(v); ln = rnd.uniform(2.0, 2.7); m = 7
        for q in range(4):
            for e in range(m): t = q / 3; rr = (.62, .56, .36, .1)[q]; an = 2 * math.pi * e / m; v.append(B.out(p - nrm * .5 + h * ln * t + (a * math.cos(an) + b * math.sin(an)) * rr)); cs.append(base * (1 - t) + tip * t if q > 1 else base * (.8 + .4 * t))
        fs += [(o + q * m + e, o + q * m + (e + 1) % m, o + (q + 1) * m + (e + 1) % m, o + (q + 1) * m + e) for q in range(3) for e in range(m)] + [tuple(o + 3 * m + e for e in range(m))]
    mesh('spines', np.array(v), fs, np.array(cs), FUR)

# ---------- what hangs from the bar
def widow(i):
    """24 by 20, the thread comes from above; four pictures"""
    parts = []; f = Frame((0, 0, 0), turn(90)); k, kk = '2a2731', '3a3644'; A = Ball(f, (0, 0, 11.6), (4.9, 4.9, 5.0), None, .9); red, dark = srgb('f0364a'), srgb(k)
    def back(q, t): z = q[..., 2] - 11.8; return mix(np.broadcast_to(dark, q.shape), red, soft(-(np.abs(q[..., 1]) - .35 - .62 * np.abs(z)), -.12, .12) * soft(-np.abs(z), -2.5, -2.3) * (q[..., 0] > 0))
    A.col = back; H = Ball(f, (.6, 0, 4.9), (3.4, 3.8, 3.3), flat(kk), 1.0); parts = [A, H, Ball(f, (0, 0, 16.4), (.7, .7, .7), flat(k), .6)]
    for s in (-1, 1):
        for j, (ky, kz, ty, tz) in enumerate(((6.4, 10.4, 10.2, 14.6), (7.6, 7.6, 11.0, 9.4), (7.4, 4.4, 10.6, 2.8), (5.4, 1.8, 7.0, -1.6))): w = .55 * math.sin(2 * math.pi * (i / 4 + j * .29 + (s > 0) * .5)); parts.append(Limb(f, [(-.2, s * 2.6, 6.2 - j * .7), (.4, s * ky, kz + 1.3 + w), (.2, s * ty, tz + 1.0 - w)], [.85, .72, .42], limb(k, 'c23a4c', .93), .5))
    F = Face((0, 0, 0), 90); F.f = Frame(H.f.at, turn(90)); F.parts = [H]; H.home = F.f; F.eyes(24, 6, 1.3, '241c26'); F.eyes(52, 26, .5, '241c26'); l = srgb('f08a96'); H.col = lambda q, t: mix(np.broadcast_to(srgb(kk), q.shape), l, soft(-np.hypot(np.abs(q[..., 1]) - 2.2, q[..., 2] + 1.0), -.9, -.3) * .6)
    parts[1] = H; skin(parts, step=.16); [a() for a in F.after]; orb(F.f, (3.15, 0, -1.35), (.2, .55, .28), 'f3a0a8', FUR)
def mamba(i):
    """40 by 64, comes out of the bar at the top; eight pictures of one sway"""
    ph = 2 * math.pi * i / 8; n = 34; u = np.linspace(0, 1, n); x = (4.6 * np.sin(u * 7.2 + ph) * (.25 + .75 * u) * (1 - .25 * u)); z = 65 - 51 * u; y = -1.6 * u + 1.2 * np.cos(u * 7.2 + ph) * u; end = V(x[-1] + 1.2, y[-1] - 3.2, 8.6); pts = [*np.stack([x, y, z], 1), (x[-1] + .3, y[-1] - 1.2, 11.2), end]; r = np.interp(np.linspace(0, 1, n + 2), (0, .7, .93, 1), (3.6, 3.2, 2.4, 2.5)); w = Frame(); m, l, d = srgb('4d5262'), srgb('c9cbd2'), srgb('343845')
    def body(q, t):
        cx = np.interp(t, np.linspace(0, 1, n + 2), [p[0] for p in pts]); s = q[..., 0] - cx; c = mix(np.broadcast_to(m, q.shape), d, soft(s, -.6, 1.8)); c = mix(c, srgb('6b7184'), soft(np.sin(t * 130), .2, .9) * .5); return mix(c, l, soft(-s, .9, 1.7) * .9)
    F = Face(end + V(.2, -.8, -.2), 66, -10, 0); f = F.f; F.parts = [Ball(f, (0, 0, 0), (4.9, 4.5, 3.6), None, 1.4), Ball(f, (3.6, 0, -.7), (3.7, 3.2, 2.4), None, 1.4)]; F.eyes(40, 17, 1.5, 'ffc93d', slit=.9); m1, l1 = srgb('565c6e'), srgb('d9dbe2'); ln = srgb('2a2d38')
    look = lambda q, t: mix(mix(np.broadcast_to(m1, q.shape), l1, soft(-q[..., 2], .95, 1.5)), ln, soft(-np.abs(q[..., 2] + 1.0 - .25 * np.abs(q[..., 1]) * .4), -.24, -.08) * soft(q[..., 0], .6, 1.4) * .9)
    for p in F.parts: p.col = look
    skin([Limb(w, pts, r, body, 1), *F.parts], step=.22); [a() for a in F.after]
    if i in (2, 3): skin([Limb(f, [(6.4, 0, -1.4), (9.4, 0, -2.0), (10.8, 1.1, -1.7)], [.5, .45, .3], flat('f0465a'), .2), Limb(f, [(9.4, 0, -2.0), (10.8, -1.1, -2.5)], [.45, .3], flat('f0465a'), .2)], step=.12)

# ---------- toys, in cells of 14: balls have their middle at (6, 6) from the lower left
TOYS = ['wool%d' % i for i in range(8)] + ['ball%d' % i for i in range(8)] + ['snow', 'apple', 'carrot0', 'carrot1', 'carrot2', 'carrot3', 'wings0', 'wings1', 'wings2', 'young0', 'young1', 'young2', 'young3']
def toy(name):
    young = name.startswith('young'); high = 23 if young else 14; S.camera.data.ortho_scale = high * .1; S.camera.location.z = (high / 2 - 1) * .1 / math.cos(math.radians(6)) + 20 * math.sin(math.radians(6))      # the young are drawn like the old ones, from further away
    kind, i = name.rstrip('0123456789'), int(name[-1]) if name[-1].isdigit() else 0; a = 2 * math.pi * i / 8; f = Frame((-1, 0, 5.6)); spin = lambda q: np.stack([q[..., 0] * math.cos(a) - q[..., 2] * math.sin(a), q[..., 1], q[..., 0] * math.sin(a) + q[..., 2] * math.cos(a)], -1)
    if kind == 'wool':
        b, l, d = srgb('e0567f'), srgb('f58fae'), srgb('b83a62')
        def wool(q, t):
            p = spin(q); n = p / np.maximum(np.linalg.norm(p, axis=-1, keepdims=True), 1e-5); c = np.array(np.broadcast_to(b, q.shape)); axes = [V(.3, -.9, .3), V(.9, -.2, .5), V(-.5, -.4, .8), V(-.8, -.6, -.2), V(.1, -.5, -.9)]; ds = np.stack([(n @ (x / np.linalg.norm(x))) for x in axes], -1); w = np.argmax(ds, -1)
            for j, x in enumerate(axes): s = np.cross(x, V(.4, .5, -.7)); s /= np.linalg.norm(s); v = np.sin((n @ s) * 5.2 * 3.1); e = mix(mix(np.broadcast_to(b, q.shape), l, soft(v, 0, .9)), d, soft(-v, .3, 1)); c = np.where((w == j)[..., None], e, c)
            return c
        skin([Ball(f, (0, 0, 0), 5.3, wool)], step=.14)
    elif kind == 'ball':
        r, w, bl, y = map(srgb, ('f04a4a', 'fffaf2', '3f8df0', 'ffc93a'))
        def ball(q, t):
            p = spin(q); an = np.arctan2(p[..., 2], p[..., 0]) + math.pi; s = (an / (2 * math.pi) * 6).astype(int) % 6; c = np.stack([r, w, bl, w, y, w])[s]; return mix(c, w, soft(-np.hypot(p[..., 0], p[..., 2]), -1.25, -1.05))
        skin([Ball(f, (0, 0, 0), 5.3, ball)], step=.12)
    elif kind == 'snow': skin([Ball(f, (0, 0, -.1), 5.3, coat('f4f9ff', 'dfeafa', 'ffffff')), *[Ball(f, p, r, flat('f8fbff'), 1.2) for p, r in (((-3, -3, 2.4), 1.9), ((2.6, -3.4, -2), 2.2), ((3, -2, 3), 1.7), ((-3.2, -3, -2.2), 1.8))]], step=.16)
    elif kind == 'apple':
        rd, gl = srgb('e8353f'), srgb('ff7a5c'); f = Frame((-1, 0, 4.9)); skin([Ball(f, (-1.3, 0, 0), (3.7, 4.4, 4.5), lambda q, t: mix(np.broadcast_to(rd, q.shape), gl, soft(q[..., 2] - q[..., 0], 1, 6) * .6), 1.4), Ball(f, (1.3, 0, 0), (3.7, 4.4, 4.5), lambda q, t: np.broadcast_to(rd, q.shape), 1.4)], step=.14); skin([Limb(f, [(0, 0, 3.4), (.3, 0, 5), (1, 0, 6.2)], [.45, .4, .5], flat('7a4a30'))], step=.12); skin([Ear(f, (.7, -.4, 5.2), turn(90, 0) @ turn(0, 0, 68), 1.15, 3.4, flat('6fc04a'), .45, 1.4)], step=.12)
    elif kind == 'carrot':
        f = Frame((-.2, 0, 2.6), turn(0, 0)); o, d = srgb('ff8f36'), srgb('ea6e1c'); full = [(-4.6, 0, 0), (-1, 0, .1), (3.0, 0, 0), (5.2, 0, -.3)][:4]; end = (5.4, 2.6, .2, -2.2)[i]; p = [(-4.4, 0, 0), ((end - 4.4) / 2, 0, 0), (end, 0, 0)]; rad = lambda x: np.interp(x, (-4.4, -3, 5.4), (2.0, 2.35, .7)); parts = [Limb(f, p, [rad(q[0]) for q in p], lambda q, t: mix(np.broadcast_to(o, q.shape), d, soft(np.sin(q[..., 0] * 3.2), .75, .98) * .8))]
        skin(parts, step=.12); skin([Limb(f, [(-5.6, 0, .2), (-5.8, y * .6, 1.4 + z * .5), (-5.7 - abs(z) * .1, y, 3.0 + z)], [.75, .8, .4], flat(c), .3) for y, z, c in ((0, 2.4, '5cb84a'), (-1.6, .6, '74cc58'), (1.4, .9, '4aa03c'))], step=.12)
    elif kind == 'wings':
        f = Frame((-1, 0, 3.6), turn(52, 14)); open_ = (74, 42, 8)[i]; c1, c2, wh = srgb('8f7bff'), srgb('4a3fb8'), srgb('ffe9ff')
        def wing(q, t): r = np.linalg.norm(q - V(0, 0, 0), axis=-1); return mix(mix(np.broadcast_to(c1, q.shape), c2, soft(r, 5.4, 7.4)), wh, soft(-np.abs(r - 7.0) - .55 * np.abs(np.sin(np.arctan2(q[..., 0], q[..., 2] + 9) * 9)), -.55, -.25))
        parts = []
        for s in (-1, 1): R = turn(0, 0, s * (90 - open_)); parts += [Ball(f, R @ V(1.8, 0, 4.4), (3.6, .36, 3.9), wing, .3, R), Ball(f, R @ V(-2.3, 0, 2.8), (2.8, .36, 2.8), wing, .3, R)]
        skin(parts, step=.12); skin([Limb(f, [(-2.4, 0, -.2), (0, 0, 0), (2.2, 0, .4)], [.4, .65, .7], flat('3a3154')), Limb(f, [(2.4, .2, .8), (3.8, .8, 2.4)], .16, flat('3a3154'), .1), Limb(f, [(2.4, -.2, .8), (3.8, -.8, 2.4)], .16, flat('3a3154'), .1)], step=.1)
    else: duck('duck', 'walk%d' % (i * 2), True)

DRAW = {**{k: four for k in ANIMALS}, 'rabbit': rabbit, 'brown-rabbit': rabbit, 'duck': duck, 'penguin': penguin, 'hedgehog': hedgehog}
if __name__ == '__main__':
    args = sys.argv[sys.argv.index('--') + 1:]; out = args[0]; only = next((a.split('=')[1].split(',') for a in args if a.startswith('--poses=')), None); names = [a for a in args[1:] if not a.startswith('--')] or [*DRAW, 'toys', 'widow', 'mamba']; PX = 12
    for n in names:
        os.makedirs(f'{out}/{n}', exist_ok=True)
        if n in DRAW: stage(34, 24, PX); jobs = [(p, lambda p=p, n=n: DRAW[n](n, p)) for p in POSES]
        elif n == 'toys': stage(14, 14, PX); jobs = [(p, lambda p=p: toy(p)) for p in TOYS]
        elif n == 'widow': stage(24, 20, PX, -2.4, 4); jobs = [(str(i), lambda i=i: widow(i)) for i in range(4)]
        else: stage(40, 64, PX / 2, 0, 0); jobs = [(str(i), lambda i=i: mamba(i)) for i in range(8)]
        for i, (p, job) in enumerate(jobs):
            if not only or p in only: clean(); job(); shoot(f'{out}/{n}/{i:02d}.png')
