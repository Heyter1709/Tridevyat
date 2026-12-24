# Библиотека лепки моделей «Тридевять». Модели смотрят в +Y (в Godot это -Z), вверх +Z.
import bpy, bmesh, math, random, os
from mathutils import Vector, Matrix, Euler, noise
from mathutils.bvhtree import BVHTree

OUT = os.path.normpath(os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'models'))
os.makedirs(OUT, exist_ok=True)
V = Vector
PI = math.pi

# имя: цвет, шероховатость, металл, свечение, деталь, разброс цвета
# деталь: 0 гладко, 1 дерево, 2 камень, 3 ткань, 4 металл, 5 кость/кора; +10 краска A, +20 краска B
MATS = {}
def mat(name, col, rough=.75, metal=0., emit=0., detail=0, var=.08):
    MATS[name] = (tuple(int(col[i:i+2], 16)/255 for i in (0, 2, 4)), rough, metal, emit, detail, var)

def rotm(rot):
    return Euler([math.radians(a) for a in rot], 'XYZ').to_matrix().to_4x4()

def xf(at=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    s = Matrix.Diagonal((*scale, 1)) if hasattr(scale, '__len__') else Matrix.Scale(scale, 4)
    return Matrix.Translation(V(at)) @ rotm(rot) @ s

class Piece:
    def __init__(self, verts, faces, mats, sharp=38):
        self.v, self.f, self.m, self.sharp = verts, faces, mats, sharp
    def moved(self, M):
        return Piece([M @ p for p in self.v], self.f, self.m, self.sharp)
    def mirrored(self):
        return Piece([V((-p.x, p.y, p.z)) for p in self.v], [tuple(reversed(f)) for f in self.f], self.m, self.sharp)

def from_bm(bm, m, M=None, sharp=38):
    bm.verts.ensure_lookup_table(); bm.verts.index_update()
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    vs = [v.co.copy() for v in bm.verts]
    fs = [tuple(v.index for v in f.verts) for f in bm.faces]
    bm.free()
    p = Piece(vs, fs, [m]*len(fs), sharp)
    return p.moved(M) if M else p

def _warp(bm, taper=None, bend=0, twist=0, jit=0, seed=0, noise_amt=0, noise_scale=2., axis_len=1.):
    rnd = random.Random(seed)
    for v in bm.verts:
        t = v.co.z/axis_len + .5
        if taper is not None:
            tx, ty = taper if hasattr(taper, '__len__') else (taper, taper)
            v.co.x *= 1+(tx-1)*t; v.co.y *= 1+(ty-1)*t
        if twist:
            a = math.radians(twist)*t; c, s = math.cos(a), math.sin(a)
            v.co.x, v.co.y = v.co.x*c-v.co.y*s, v.co.x*s+v.co.y*c
        if bend:
            v.co.y += bend*(t*t)
        if noise_amt:
            n = noise.noise_vector(v.co*noise_scale + V((seed*7.3, seed*1.7, 0)))
            v.co += n*noise_amt
        if jit:
            v.co += V((rnd.uniform(-jit, jit), rnd.uniform(-jit, jit), rnd.uniform(-jit, jit)))

def box(size, m, at=(0,0,0), rot=(0,0,0), bevel=.02, segs=2, cuts=0, sharp=38, **w):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts: v.co = V((v.co.x*size[0], v.co.y*size[1], v.co.z*size[2]))
    if bevel: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(bevel, min(size)*.45), segments=segs, profile=.6, affect='EDGES')
    if cuts: bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    _warp(bm, axis_len=size[2], **w)
    return from_bm(bm, m, xf(at, rot), sharp)

def cyl(r1, r2, h, m, at=(0,0,0), rot=(0,0,0), seg=16, bevel=.012, rings=0, scale=(1,1,1), sharp=38, **w):
    prof = [(0, -h/2), (max(r1-bevel, .0005), -h/2), (r1, -h/2+bevel)]
    for i in range(1, rings+1):
        t = i/(rings+1); prof.append((r1+(r2-r1)*t, -h/2+h*t))
    prof += [(r2, h/2-bevel), (max(r2-bevel, .0005), h/2), (0, h/2)]
    return lathe(prof, m, at, rot, seg, scale, sharp, axis_len=h, **w)

def lathe(prof, m, at=(0,0,0), rot=(0,0,0), seg=20, scale=(1,1,1), sharp=38, axis_len=1., arc=360, **w):
    bm = bmesh.new(); rings = []
    full = arc >= 360; n = seg if full else seg+1
    for r, z in prof:
        if r <= .0004: rings.append([bm.verts.new((0, 0, z))])
        else: rings.append([bm.verts.new((r*math.cos(math.radians(arc)*i/seg), r*math.sin(math.radians(arc)*i/seg), z)) for i in range(n)])
    for a, b in zip(rings, rings[1:]):
        for i in range(seg):
            j = (i+1) % n
            if len(a) == 1 and len(b) == 1: continue
            if len(a) == 1: f = (a[0], b[j], b[i])
            elif len(b) == 1: f = (a[i], a[j], b[0])
            else: f = (a[i], a[j], b[j], b[i])
            try: bm.faces.new(f)
            except ValueError: pass
    _warp(bm, axis_len=axis_len, **w)
    return from_bm(bm, m, xf(at, rot, scale), sharp)

def ball(r, m, at=(0,0,0), rot=(0,0,0), scale=(1,1,1), sub=3, sharp=60, **w):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    _warp(bm, axis_len=2*r, **w)
    return from_bm(bm, m, xf(at, rot, scale), sharp)

def torus(R, r, m, at=(0,0,0), rot=(0,0,0), seg=24, rseg=8, scale=(1,1,1), arc=360):
    pts = [V((R*math.cos(math.radians(arc)*i/seg), R*math.sin(math.radians(arc)*i/seg), 0)) for i in range(seg if arc >= 360 else seg+1)]
    return tube(pts, r, m, rseg, closed=arc >= 360).moved(xf(at, rot, scale))

def tube(pts, radii, m, seg=8, closed=False, cap=True, sharp=60, flat=1., noise_amt=0, seed=0):
    pts = [V(p) for p in pts]; n = len(pts)
    if not hasattr(radii, '__len__'): radii = [radii]*n
    bm = bmesh.new(); rings = []; up = None
    for i, p in enumerate(pts):
        a = pts[(i-1) % n] if (closed or i > 0) else p
        b = pts[(i+1) % n] if (closed or i < n-1) else p
        d = (b-a).normalized()
        if up is None:
            up = V((0, 0, 1)) if abs(d.z) < .9 else V((0, 1, 0))
        side = d.cross(up)
        if side.length < 1e-4: side = d.cross(V((1, 0, 0)))
        side.normalize(); up = side.cross(d).normalized()
        ring = []
        for k in range(seg):
            an = 2*PI*k/seg
            off = side*math.cos(an)*radii[i] + up*math.sin(an)*radii[i]*flat
            if noise_amt: off *= 1+noise.noise((p+off)*3+V((seed*3.1, 0, 0)))*noise_amt
            ring.append(bm.verts.new(p+off))
        rings.append(ring)
    last = n if closed else n-1
    for i in range(last):
        a, b = rings[i], rings[(i+1) % n]
        for k in range(seg): bm.faces.new((a[k], a[(k+1) % seg], b[(k+1) % seg], b[k]))
    if not closed and cap:
        for ring, p, r, s in ((rings[0], pts[0], radii[0], -1), (rings[-1], pts[-1], radii[-1], 1)):
            d = ((pts[1]-pts[0]) if s < 0 else (pts[-1]-pts[-2])).normalized()
            c = bm.verts.new(p+d*s*r*.45)
            for k in range(seg): bm.faces.new((ring[k], ring[(k+1) % seg], c))
    return from_bm(bm, m, None, sharp)

def curve(pts, n=16):  # Катмулл — Ром через точки
    pts = [V(p) for p in pts]; P = [pts[0]*2-pts[1]]+pts+[pts[-1]*2-pts[-2]]; out = []
    segs = len(pts)-1
    for i in range(n+1):
        t = i/n*segs; k = min(int(t), segs-1); u = t-k
        a, b, c, d = P[k], P[k+1], P[k+2], P[k+3]
        out.append(.5*((2*b)+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3))
    return out

def lerp_list(a, n):
    out = []
    for i in range(n+1):
        t = i/n*(len(a)-1); k = min(int(t), len(a)-2); out.append(a[k]+(a[k+1]-a[k])*(t-k))
    return out

def horn(pts, r0, r1, m, n=12, seg=8, **k):
    c = curve(pts, n); return tube(c, [r0+(r1-r0)*(i/n)**.8 for i in range(n+1)], m, seg, **k)

def prism(poly, depth, m, at=(0,0,0), rot=(0,0,0), bevel=.012, segs=2, sharp=38, **w):
    """Плоский контур в XZ, толщина по Y."""
    bm = bmesh.new(); a = [bm.verts.new((x, -depth/2, z)) for x, z in poly]; b = [bm.verts.new((x, depth/2, z)) for x, z in poly]
    bm.faces.new(a); bm.faces.new(list(reversed(b)))
    for i in range(len(poly)):
        j = (i+1) % len(poly); bm.faces.new((a[j], a[i], b[i], b[j]))
    if bevel: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=segs, profile=.6, affect='EDGES', clamp_overlap=True)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    _warp(bm, **w)
    return from_bm(bm, m, xf(at, rot), sharp)

def _obj(p, name='tmp'):
    me = bpy.data.meshes.new(name); me.from_pydata(p.v, [], p.f); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); return o

def blob(pieces, voxel=.04, smooth=6, ratio=.5, noise_amt=0, noise_scale=3., seed=0, sharp=70):
    """Слить куски в единую вылепленную форму; материал берётся от ближайшего куска."""
    allp = merge(pieces); o = _obj(allp)
    r = o.modifiers.new('r', 'REMESH'); r.mode = 'VOXEL'; r.voxel_size = voxel
    if noise_amt == 0 and smooth:
        s = o.modifiers.new('s', 'SMOOTH'); s.iterations = smooth; s.factor = .5
    if noise_amt == 0 and ratio < 1:
        d = o.modifiers.new('d', 'DECIMATE'); d.ratio = ratio
    ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = ev.to_mesh()
    vs = [v.co.copy() for v in me.vertices]; fs = [tuple(p.vertices) for p in me.polygons]; ns = [v.normal.copy() for v in me.vertices]
    ev.to_mesh_clear(); bpy.data.objects.remove(o)
    if noise_amt:
        vs = [p+n*noise.fractal(p*noise_scale+V((seed*5.1, 0, 0)), .8, 2., 3)*noise_amt for p, n in zip(vs, ns)]
        o = _obj(Piece(vs, fs, []))
        s = o.modifiers.new('s', 'SMOOTH'); s.iterations = smooth; s.factor = .5
        d = o.modifiers.new('d', 'DECIMATE'); d.ratio = ratio
        ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); me = ev.to_mesh()
        vs = [v.co.copy() for v in me.vertices]; fs = [tuple(p.vertices) for p in me.polygons]
        ev.to_mesh_clear(); bpy.data.objects.remove(o)
    tree = BVHTree.FromPolygons(allp.v, allp.f); ms = []
    for f in fs:
        c = sum((vs[i] for i in f), V())/len(f); _, _, idx, _ = tree.find_nearest(c); ms.append(allp.m[idx])
    return Piece(vs, fs, ms, sharp)

def tuft(c, r, ms, n=10, seed=0, flat=.7, leaves=0, sub=2, sharp=46):
    """Крона: пучки по поверхности сплюснутого шара и листья, торчащие наружу."""
    q = random.Random(seed); out = [ball(r*.78, ms[0], tuple(c), scale=(1, 1, flat), sub=sub, noise_amt=r*.22, noise_scale=1.6/r, seed=seed, sharp=sharp)]
    for i in range(n):
        z = 1-2*(i+.5)/n; a = i*2.39996+q.random()*.6; k = math.sqrt(1-z*z); d = V((k*math.cos(a), k*math.sin(a), z*flat)); rr = r*q.uniform(.34, .52)
        out.append(ball(rr, q.choice(ms), tuple(V(c)+d*r*.8), (q.uniform(-30, 30), q.uniform(-30, 30), q.uniform(0, 360)), (1.15, 1.15, .8), sub=sub, noise_amt=rr*.3, noise_scale=1.3/rr, seed=seed+i, sharp=sharp))
    for i in range(leaves):
        z = q.uniform(-.7, 1); a = q.uniform(0, 6.283); k = math.sqrt(max(0, 1-z*z)); d = V((k*math.cos(a), k*math.sin(a), z*flat)); l = r*q.uniform(.12, .2)
        out.append(prism([(0, 0), (l*.55, l*.8), (l*.4, l*1.7), (0, l*2.2), (-l*.4, l*1.7), (-l*.55, l*.8)], l*.12, q.choice(ms), tuple(V(c)+d*r*1.1), (q.uniform(-70, 70), q.uniform(-70, 70), q.uniform(0, 360)), 0))
    return out

def merge(pieces):
    v, f, m = [], [], []
    for p in pieces:
        k = len(v); v += p.v; f += [tuple(i+k for i in q) for q in p.f]; m += p.m
    return Piece(v, f, m, min([p.sharp for p in pieces] or [38]))

class Model:
    def __init__(self, name, ao=.75, ao_dist=None, edge=.35, seed=1):
        self.name, self.ao, self.ao_dist, self.edge, self.seed = name, ao, ao_dist, edge, seed
        self.j = {}; self.order = []; self.joint('root', (0, 0, 0), None)
    def joint(self, n, at, parent='root'):
        self.j[n] = dict(at=V(at), parent=parent, parts=[]); self.order.append(n); return n
    def add(self, jn, *pieces):
        self.j[jn]['parts'] += [p for q in pieces for p in (q if isinstance(q, (list, tuple)) else [q])]
        return self
    def sym(self, jl, jr, *pieces):
        self.add(jl, *[p.mirrored() for p in pieces]); self.add(jr, *pieces); return self
    def build(self, path=None):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        rnd = random.Random(self.seed)
        av, af = [], []
        for n in self.order:
            for p in self.j[n]['parts']:
                k = len(av); av += p.v; af += [tuple(i+k for i in q) for q in p.f]
        tree = BVHTree.FromPolygons(av, af) if af else None
        size = max((max(p[i] for p in av)-min(p[i] for p in av)) for i in range(3)) if av else 1
        dist = self.ao_dist or size*.22
        dirs = []
        for i in range(20):
            z = math.sqrt((i+.5)/20); a = i*2.39996; r = math.sqrt(1-z*z); dirs.append((r*math.cos(a), r*math.sin(a), z))
        zmin = min(p.z for p in av) if av else 0
        tris = 0
        objs = {}
        for n in self.order:
            jd = self.j[n]; par = objs.get(jd['parent'])
            if jd['parts']:
                me = bpy.data.meshes.new(n); g = []; vv = []; ff = []; mm = []; sh = []
                for pi, p in enumerate(jd['parts']):
                    k = len(vv); vv += [q-jd['at'] for q in p.v]; ff += [tuple(i+k for i in q) for q in p.f]; mm += p.m
                    sh.append((k, len(vv), p.sharp)); g += [rnd.random()]*len(p.v)
                me.from_pydata(vv, [], ff); me.update()
                me.shade_smooth()
                bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table()
                si = 0; lim = {}
                for k0, k1, s in sh:
                    for i in range(k0, k1): lim[i] = math.radians(s)
                for e in bm.edges:
                    e.smooth = not (len(e.link_faces) == 2 and e.calc_face_angle(0) > lim[e.verts[0].index])
                cur, aos = [], []
                for v in bm.verts:
                    nn = v.normal; s = 0.
                    if v.link_edges:
                        for e in v.link_edges:
                            d = e.other_vert(v).co-v.co
                            if d.length > 1e-7: s += d.normalized().dot(nn)
                        s /= len(v.link_edges)
                    cur.append(-s)
                    if tree and self.ao > 0:
                        o = v.co+jd['at']+nn*size*.002
                        t = nn.orthogonal().normalized(); b = nn.cross(t); hit = 0.
                        for d in dirs:
                            loc, _, _, L = tree.ray_cast(o, t*d[0]+b*d[1]+nn*d[2], dist)
                            if loc is not None: hit += 1-(L/dist)*.7
                        aos.append(1-self.ao*hit/len(dirs))
                    else: aos.append(1.)
                bm.to_mesh(me); bm.free()
                ca = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
                u0 = me.uv_layers.new(name='UV0'); u1 = me.uv_layers.new(name='UV1')
                for poly in me.polygons:
                    c, ro, metl, em, det, var = MATS[mm[poly.index]]
                    for li in poly.loop_indices:
                        vi = me.loops[li].vertex_index; w = me.vertices[vi].co+jd['at']
                        k = 1.+(g[vi]-.5)*var*2 + noise.noise(w*(2.2/size)*3)*var*1.6
                        e = max(-1, min(1, cur[vi]*2.2))
                        k *= 1+(self.edge*.55*e if e > 0 else self.edge*.75*e)
                        ao = max(0, aos[vi]); k2 = k*(.55+.45*ao)
                        if em > 0: k2 = 1.
                        warm = (1-ao)*.06
                        ca.data[li].color = (min(1, c[0]*k2+warm*c[0]), min(1, c[1]*k2), min(1, c[2]*k2+(1-ao)*.03), ao)
                        u0.data[li].uv = (ro, 1-min(em/10., 1.)); u1.data[li].uv = (metl, 1-det/40.)
                tris += sum(len(p.vertices)-2 for p in me.polygons)
                o = bpy.data.objects.new(n, me)
            else: o = bpy.data.objects.new(n, None)
            bpy.context.collection.objects.link(o)
            if par: o.parent = par; o.location = jd['at']-self.j[jd['parent']]['at']
            else: o.location = jd['at']
            objs[n] = o
        fp = os.path.join(path or OUT, self.name+'.glb')
        bpy.ops.export_scene.gltf(filepath=fp, export_format='GLB', export_yup=True, export_vertex_color='ACTIVE',
            export_all_vertex_colors=True, export_materials='NONE', export_animations=False, export_apply=False, export_normals=True, export_texcoords=True)
        print('MODEL %-22s %6d tris' % (self.name, tris)); return tris
