# The bin and the settings of the coloured pack, modelled in Blender: blender -b -P things.py -- <bin|bin-full|gear|hub> <out.png>
# They lie in packs/normal/layers; the colour engine (color/avela-color, on_glass) puts them on a plate in the colour of the desktop.
import bpy, bmesh, math, random, sys
what, out = sys.argv[sys.argv.index('--')+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
def srgb(h): return [((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in (0,2,4)]+[1]
def mat(name, top, low, rough=.32, coat=.5, glow=0, z=(-1,1)):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree.nodes; l = m.node_tree.links; b = n['Principled BSDF']
    g = n.new('ShaderNodeNewGeometry'); s = n.new('ShaderNodeSeparateXYZ'); r = n.new('ShaderNodeMapRange'); c = n.new('ShaderNodeValToRGB')
    r.inputs['From Min'].default_value, r.inputs['From Max'].default_value = z; c.color_ramp.elements[0].color = srgb(low); c.color_ramp.elements[1].color = srgb(top)
    l.new(g.outputs['Position'], s.inputs[0]); l.new(s.outputs['Z'], r.inputs['Value']); l.new(r.outputs[0], c.inputs[0]); l.new(c.outputs[0], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = rough; b.inputs['Coat Weight'].default_value = coat; b.inputs['Coat Roughness'].default_value = .12
    if glow: b.inputs['Emission Color'].default_value = srgb(top); b.inputs['Emission Strength'].default_value = glow
    return m
def give(o, m, smooth=True):
    o.data.materials.append(m)
    if smooth and o.type == 'MESH':
        for p in o.data.polygons: p.use_smooth = True
    return o
def lathe(profile, m, seg=128, wave=None):
    """profile: (radius, z) from the bottom up; wave(angle, i) changes the radius"""
    me = bpy.data.meshes.new('l'); bm = bmesh.new(); rings = []
    for i, (r, z) in enumerate(profile): rings.append([bm.verts.new(((r+(wave(2*math.pi*k/seg, i) if wave else 0))*math.cos(2*math.pi*k/seg), (r+(wave(2*math.pi*k/seg, i) if wave else 0))*math.sin(2*math.pi*k/seg), z)) for k in range(seg)])
    for a, b in zip(rings, rings[1:]):
        for k in range(seg): bm.faces.new((a[k], a[(k+1)%seg], b[(k+1)%seg], b[k]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1]); bm.to_mesh(me); o = bpy.data.objects.new('l', me); S.collection.objects.link(o); return give(o, m)
def arc(x, z, r, a, b, n=8): return [(x+r*math.cos(math.radians(a+(b-a)*i/n)), z+r*math.sin(math.radians(a+(b-a)*i/n))) for i in range(n+1)]
if what.startswith('bin'):
    body = mat('body', 'dfe2ea', '6d727f', z=(-1.15,.6)); lid = mat('lid', 'f3f4f8', 'a9aeba', z=(.45,1.1)); dark = mat('dark', '2a2387', '1c1766')
    N = 14; k = 40; prof = arc(.62, -.98, .1, -90, 0)+[(.72+.2*i/k, -.96+1.5*i/k) for i in range(1, k+1)]
    def ribs(a, i):
        t = (i-9)/k
        if not .1 < t < .86: return 0
        e = min(1, (t-.1)/.07, (.86-t)/.07); s = max(0, math.cos(a*N))**.55 if math.cos(a*N) > 0 else 0
        return -.075*s*math.sin(e*math.pi/2)
    lathe(prof, body, 448, ribs); lathe(arc(.93, .53, .05, -90, 90)+[(.84, .58)], lid)
    G = bpy.data.objects.new('g', None); S.collection.objects.link(G)
    L = [lathe([(.9,.62)]+arc(1.0, .69, .075, -90, 90)+[(.85,.80),(.6,.865),(.3,.895),(.02,.9)], lid)]
    cu = bpy.data.curves.new('h', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = .062; cu.bevel_resolution = 8; cu.use_fill_caps = True; sp = cu.splines.new('BEZIER'); pts = [(-.26,.84),(-.2,1.06),(.2,1.06),(.26,.84)]; sp.bezier_points.add(3)
    for p, (x, z) in zip(sp.bezier_points, pts): p.co = (x, 0, z); p.handle_left_type = p.handle_right_type = 'AUTO'
    h = bpy.data.objects.new('h', cu); S.collection.objects.link(h); h.data.materials.append(lid); L.append(h)
    if what == 'bin-full':
        for o in L: o.parent = G
        G.location = (.10, -.02, .36); G.rotation_euler = (0, math.radians(17), 0); paper = mat('paper', 'fffdf6', 'e6dfcf', .7, 0, z=(.3,1.2)); random.seed(4)
        for x, y, z, r in ((-.5,-.28,.74,.34),(.08,-.42,.70,.33),(-.2,.1,.86,.36),(.5,-.2,.62,.28)):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=r, location=(x,y,z)); o = bpy.context.object; give(o, paper, False)
            for v in o.data.vertices: v.co *= 1+random.uniform(-.16,.1)
    tilt = (12, 0)
else:
    n = 8; ro, ri, st = 1.0, .76, 2*math.pi/8; P = []
    for i in range(n):
        for da, r in ((-.33,ri),(-.215,ro),(.215,ro),(.33,ri)): P.append((r, i*st+da*st*1.0+math.pi/2))
    import itertools
    cu = bpy.data.curves.new('g', 'CURVE'); cu.dimensions = '2D'; cu.fill_mode = 'BOTH'; cu.extrude = .13; cu.bevel_depth = .055; cu.bevel_resolution = 8
    def spline(q):
        s = cu.splines.new('POLY'); s.points.add(len(q)-1); s.use_cyclic_u = True
        for p, (x, y) in zip(s.points, q): p.co = (x, y, 0, 1)
    raw = []
    for j, (r, a) in enumerate(P):
        r2, a2 = P[(j+1) % len(P)]; a2 += 2*math.pi if a2 < a-1e-6 else 0
        for t in range(24): u = t/24; raw.append(((r+(r2-r)*u)*math.cos(a+(a2-a)*u), (r+(r2-r)*u)*math.sin(a+(a2-a)*u)))
    for _ in range(26): raw = [tuple((raw[i-1][c]+2*raw[i][c]+raw[(i+1)%len(raw)][c])/4 for c in (0,1)) for i in range(len(raw))]
    spline(raw); spline([(.46*math.cos(-2*math.pi*i/160), .46*math.sin(-2*math.pi*i/160)) for i in range(160)])
    steel = mat('steel', 'ffffff', 'aab4cc', .28, .6); o = bpy.data.objects.new('g', cu); S.collection.objects.link(o); o.data.materials.append(steel); o.rotation_euler = (math.pi/2, 0, 0)
    if what == 'hub':      # grey: it takes the colour of the desktop
        bpy.data.objects.remove(o)
        bpy.ops.mesh.primitive_torus_add(major_radius=.40, minor_radius=.075, major_segments=160, minor_segments=40, rotation=(math.pi/2,0,0), location=(0,-.03,0)); give(bpy.context.object, mat('ring','9a9a9a','4c4c4c',.4,.3))
        bpy.ops.mesh.primitive_cylinder_add(radius=.42, depth=.05, vertices=128, rotation=(math.pi/2,0,0), location=(0,.1,0)); give(bpy.context.object, mat('back','101010','060606',.8,0), False)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=.19, segments=96, ring_count=48, location=(0,-.02,0)); q = bpy.context.object; q.scale.y = .5; give(q, mat('eye','c4c4c4','787878',.45,.25,0,(-.2,.2)))
    tilt = (7, 0)
W = bpy.data.worlds.new('w'); S.world = W; W.use_nodes = True; W.node_tree.nodes['Background'].inputs[0].default_value = (.75,.82,1,1); W.node_tree.nodes['Background'].inputs[1].default_value = .55
def light(x, y, z, size, e, c=(1,1,1)):
    d = bpy.data.lights.new('a', 'AREA'); d.size = size; d.energy = e; d.color = c; o = bpy.data.objects.new('a', d); S.collection.objects.link(o); o.location = (x,y,z); t = bpy.data.objects.new('t', None); S.collection.objects.link(t); k = o.constraints.new('TRACK_TO'); k.target = t; k.track_axis = 'TRACK_NEGATIVE_Z'; k.up_axis = 'UP_Y'
light(-2.2,-3.2,4,3.2,170); light(3.6,-1.6,1.2,1.6,70,(.75,.7,1)); light(0,3,3,2,60,(.7,.85,1))
c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = 2.95 if what == 'bin-full' else 2.5; c.shift_y = .075 if what == 'bin-full' else 0; c.shift_x = .035 if what == 'bin-full' else 0; o = bpy.data.objects.new('c', c); S.collection.objects.link(o); a = math.radians(tilt[0]); o.location = (0,-8*math.cos(a),8*math.sin(a)); o.rotation_euler = (math.pi/2-a,0,0); S.camera = o
S.render.engine = 'CYCLES'; S.cycles.samples = 96; S.cycles.use_denoising = True
try:
    p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices(); [setattr(d,'use',True) for d in p.devices]; S.cycles.device = 'GPU'
except Exception as e: print('cpu', e)
S.render.film_transparent = True; S.render.resolution_x = S.render.resolution_y = 768; S.view_settings.view_transform = 'Standard'; S.render.filepath = out; bpy.ops.render.render(write_still=True)
