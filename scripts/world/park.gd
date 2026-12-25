class_name Park
extends Node3D
## Полоса: висячая тропа над пропастью, по которой скачут в ступе. Тропа строится из зерна и у всех одна.
## Плоты, маятники и вертушки ходят по общим часам; рассыпается под ногами у каждого своё.
const RUN := 13.0
const JUMP := 11.0
const G := 26.0
const HOVER := 0.9            ## сколько секунд ступа парит с полного запаса
const SEGS := ["isles", "planks", "movers", "crumble", "leap", "shrooms", "wind", "blink", "spin", "swing", "boost", "pillars"]
const KEYS := ["birch", "paint", "prince", "day"]
const COURSES := {
	"birch": {"name": "Берёзовая полоса", "icon": "it_lapti", "bio": "iriy", "seed": 11, "lo": 0.0, "hi": 0.3, "segs": ["isles", "planks", "leap", "shrooms", "movers", "wind", "crumble"], "text": "Первая полоса над Ирийским садом: острова, мостки, грибы и плоты. Учит прыжку, парению и рывку."},
	"paint": {"name": "Расписная полоса", "icon": "it_spoon", "bio": "rifei", "seed": 23, "lo": 0.35, "hi": 0.65, "segs": ["isles", "blink", "wind", "movers", "spin", "boost", "swing"], "text": "Над Рифейскими горами: мигающие плиты, столбы ветра, вертушки и кольца разгона."},
	"prince": {"name": "Княжья полоса", "icon": "it_snakecrown", "bio": "burnt", "seed": 37, "lo": 0.7, "hi": 1.0, "segs": ["pillars", "movers", "blink", "leap", "spin", "crumble", "wind", "swing", "boost"], "text": "Над огненной рекой. Девять участков без поблажек. Золото здесь берут немногие."},
	"day": {"name": "Полоса дня", "icon": "it_sun", "lo": 0.3, "hi": 0.75, "text": "Одна на всех и каждый день новая: другой край, другие участки. Медали считаются заново."}}
const MEDAL := ["", "бронза", "серебро", "золото"]
const MCOL := [Color("8a8f9c"), Color("d08a52"), Color("cfdbe8"), Color("ffd24a")]
static func today() -> String: return Time.get_date_string_from_system()
static func info(k: String, day: String = "") -> Dictionary:
	if k != "day": return COURSES.get(k, COURSES.birch)
	var d: Dictionary = (COURSES.day as Dictionary).duplicate(); var r := RandomNumberGenerator.new(); r.seed = hash("полоса " + (day if day != "" else today())); d.seed = int(r.randi() % 100000); var s: Array = SEGS.duplicate(); var o := []
	for i in 7: o.append(s.pop_at(r.randi() % s.size()))
	d.segs = o; d.bio = ["iriy", "rifei", "burnt", "luko", "steppe", "nav", "koschei", "dno"][r.randi() % 8]; return d
static func saved(k: String) -> Dictionary:
	var q: Variant = (Save.p.park as Dictionary).get(k, {}); return q if q is Dictionary and (k != "day" or q.get("d", "") == today()) else {}
static func clock(s: float) -> String: return "%d:%05.2f" % [int(s) / 60, fmod(s, 60.0)]

var w: World
var key := "birch"
var cfg := {}
var g := RandomNumberGenerator.new()
var pcs: Array[Dictionary] = []   ## всё, на чём стоят
var rings: Array[Dictionary] = []
var winds: Array[Dictionary] = []
var balls: Array[Dictionary] = []
var bars: Array[Dictionary] = []
var cps: Array[Dictionary] = []   ## заставы: место, поворот, номер плиты
var route: Array[Dictionary] = [] ## вехи по порядку: для хода пути и для проверочного наездника
var length := 0.0
var par := 0.0
var t := 0.0                      ## общие часы
var _want := -1.0
var _ang := 0.0
var _y := 0.0
var _half := 0.0
var _seg := ""
var mat: ShaderMaterial
var L := {}
# ---------- Сборка сеток ----------
class Mk:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var u := PackedVector2Array(); var u2 := PackedVector2Array()
	## o: точка внутри тела, от неё считается, где наружу.
	func tri(a: Vector3, b: Vector3, d: Vector3, o: Vector3, col: Color, em: float = 0.0, det: int = 2) -> void:
		var m := (b - a).cross(d - a)
		if m.length_squared() < 0.0000001: return
		if m.dot((a + b + d) / 3.0 - o) > 0.0: var z := b; b = d; d = z
		else: m = -m
		m = m.normalized(); var k := Color(col.r, col.g, col.b, 1.0)
		for q: Vector3 in [a, b, d]: v.append(q); n.append(m); c.append(k); u.append(Vector2(0.85, em / 10.0)); u2.append(Vector2(0.0, det / 40.0))
	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, o: Vector3, col: Color, em: float = 0.0, det: int = 2) -> void: tri(a, b, d, o, col, em, det); tri(a, d, e, o, col, em, det)
	func box(p: Vector3, h: Vector3, col: Color, em: float = 0.0, det: int = 1) -> void:
		var q := []
		for i in 8: q.append(p + Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
		for f: Array in [[0, 1, 3, 2], [4, 5, 7, 6], [0, 1, 5, 4], [2, 3, 7, 6], [0, 2, 6, 4], [1, 3, 7, 5]]: quad(q[f[0]], q[f[1]], q[f[2]], q[f[3]], p, col, em, det)
	## Тело вращения: кольца [высота, радиус, цвет, свечение] сверху вниз.
	func lathe(p: Vector3, rs: Array, k: int, o: Vector3, pts: Array = [], det: int = 2) -> void:
		var at := func(j: int, i: int) -> Vector3: var a := (i % k) * TAU / k; var f: Vector2 = pts[i % k] if pts.size() > 0 else Vector2(cos(a), sin(a)); return p + Vector3(f.x * float(rs[j][1]), rs[j][0], f.y * float(rs[j][1]))
		for i in k:
			tri(p + Vector3(0, rs[0][0], 0), at.call(0, i), at.call(0, i + 1), o, rs[0][2], rs[0][3], det)
			for j in rs.size() - 1: quad(at.call(j, i), at.call(j, i + 1), at.call(j + 1, i + 1), at.call(j + 1, i), o, rs[j + 1][2], rs[j + 1][3], det)
			tri(p + Vector3(0, rs[-1][0], 0), at.call(rs.size() - 1, i), at.call(rs.size() - 1, i + 1), o, rs[-1][2], rs[-1][3], det)
	func mesh() -> ArrayMesh:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = u2; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _show(m: Mesh, p: Vector3, yaw: float = 0.0, mt: Material = null) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = m; i.material_override = mt if mt else mat; add_child(i); i.position = p; i.rotation.y = yaw; return i
func _col(k: String, i: int) -> Color: return Color((L[k] as Array)[i])
func _isle(p: Vector3, r: float, h: float, bare: bool = false) -> Dictionary:
	var k := clampi(int(r * 3.2), 7, 22); var pts := []
	for i in k: pts.append(Vector2.from_angle(i * TAU / k) * g.randf_range(0.93, 1.07))
	var a := _col("rock", 1) if bare else _col("base", 1); var b := _col("rock", 0) if bare else _col("base", 0); var m := Mk.new()
	m.lathe(Vector3.ZERO, [[0.0, 1.0 * r, a.lightened(0.12), 0.0], [-0.28, 1.05 * r, b.lerp(a, 0.45), 0.0], [-h * 0.3, 0.84 * r, _col("rock", 1), 0.0], [-h * 0.62, 0.52 * r, _col("rock", 0).lerp(_col("rock", 1), 0.5), 0.0], [-h, 0.1 * r, _col("rock", 0), 0.0]], k, Vector3(0, -h * 0.32, 0), pts)
	var sh := ConvexPolygonShape3D.new(); var cp := PackedVector3Array()
	for q: Vector2 in pts: cp.append(Vector3(q.x * r, 0, q.y * r)); cp.append(Vector3(q.x * r * 0.9, -minf(h * 0.3, 1.4), q.y * r * 0.9))
	sh.points = cp; return {"n": _show(m.mesh(), p), "sh": sh, "off": Vector3.ZERO}
func _slab(p: Vector3, yaw: float, hx: float, hz: float, glow: Color = Color.BLACK) -> Dictionary:
	var m := Mk.new(); var n := maxi(int(hz * 2.0 / 0.62), 2); var s := hz * 2.0 / n; var c := Color("9a6a40")
	for i in n: m.box(Vector3(0, -0.13, -hz + s * (i + 0.5)), Vector3(hx * g.randf_range(0.97, 1.03), 0.13, s * 0.46), c.lerp(Color("c89a64"), g.randf()) if glow == Color.BLACK else c.lerp(glow, 0.2 + 0.15 * g.randf()))
	for x: float in [-hx * 0.72, hx * 0.72]: m.box(Vector3(x, -0.36, 0), Vector3(0.12, 0.12, hz * 0.98), Color("5c3a24"))
	if glow != Color.BLACK:
		for x: float in [-hx, hx]: m.box(Vector3(x, -0.08, 0), Vector3(0.07, 0.1, hz * 1.01), glow, 2.6, 0)
		for z: float in [-hz, hz]: m.box(Vector3(0, -0.08, z), Vector3(hx * 1.01, 0.1, 0.07), glow, 2.6, 0)
	var sh := BoxShape3D.new(); sh.size = Vector3(hx * 2.0, 0.5, hz * 2.0); return {"n": _show(m.mesh(), p, yaw), "sh": sh, "off": Vector3(0, -0.25, 0)}
func _piece(k: String, p: Vector3, yaw: float, half: float, look: Dictionary, more: Dictionary = {}) -> int:
	var mv: bool = more.has("amp"); var b: PhysicsBody3D = AnimatableBody3D.new() if mv else StaticBody3D.new()
	if mv: (b as AnimatableBody3D).sync_to_physics = false
	b.collision_layer = 1; b.collision_mask = 0; var cs := CollisionShape3D.new(); cs.shape = look.sh; cs.position = look.off; b.add_child(cs); add_child(b); b.position = p; b.rotation.y = yaw; b.set_meta("pc", pcs.size())
	var d := {"k": k, "p": p, "yaw": yaw, "h": half, "n": look.n, "b": b, "cs": cs, "st": 0.0, "off": false, "seg": _seg}; d.merge(more); d.a = p; d.b0 = p; pcs.append(d); route.append({"i": pcs.size() - 1, "p": p, "cp": cps.size() - 1, "seg": _seg}); return pcs.size() - 1
## Шаг вдоль большой дуги: просвет, половина новой плиты, подъём, уход вбок.
func _adv(gap: float, half: float, dy: float = 0.0, side: float = 0.0) -> Vector3:
	var l := _half + gap + half; _half = half; length += l; var r := 92.0 - length * 0.07; _ang += l / r; _y += dy; return Vector3(cos(_ang) * (r + side), _y, sin(_ang) * (r + side))
func _yaw() -> float: return atan2(sin(_ang), -cos(_ang))
func _fwd() -> Vector3: return Vector3(-sin(_ang), 0, cos(_ang))
func _out() -> Vector3: return Vector3(cos(_ang), 0, sin(_ang))
func build() -> void:
	key = String(w.desc.get("course", "birch")); cfg = info(key, String(w.desc.get("day", ""))); g.seed = int(cfg.seed) * 7717 + 5; L = w.level.look; mat = Models.prop_mat("park"); process_physics_priority = -10
	var n: int = (cfg.segs as Array).size(); _cp(5.0)
	for i in n:
		_seg = cfg.segs[i]; var hard := lerpf(cfg.lo, cfg.hi, float(i) / maxf(n - 1, 1)); call("_s_" + _seg, hard); _seg = "cp"; _cp(4.2 if i < n - 1 else 6.2, 2.5 + 3.5 * hard)
	_dress(); par = length / 9.4 + n * 1.2; _mark = MeshInstance3D.new(); var mm := Mk.new()
	for i in 20:
		var a := i * TAU / 20.0; var b := (i + 1) * TAU / 20.0; var A := Vector3(cos(a), 0, sin(a)); var B := Vector3(cos(b), 0, sin(b)); mm.quad(A * 0.62, B * 0.62, B * 0.5, A * 0.5, Vector3(0, -1, 0), Color.WHITE)
	var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.albedo_color = Color(1.0, 0.95, 0.7, 0.85); sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.cull_mode = BaseMaterial3D.CULL_DISABLED; sm.disable_fog = true
	_mark.mesh = mm.mesh(); _mark.material_override = sm; _mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _mark.top_level = true; add_child(_mark); best = saved(key); reset()
func _cp(r: float, gap: float = 0.0) -> void:
	var p := _adv(gap, r, 0.3 if gap > 0.0 else 0.0); var i := _piece("cp", p, _yaw(), r, _isle(p, r, r * 1.5)); var last := cps.size() == (cfg.segs as Array).size(); var nd: Array = []
	for q: Array in [[Color("6f7a8a"), 0.6], [Color("ffcf4a"), 7.0]]:
		var m := Mk.new()
		for k in 28: var a := k * TAU / 28.0; var b := (k + 1) * TAU / 28.0; var A := Vector3(cos(a), 0, sin(a)); var B := Vector3(cos(b), 0, sin(b)); m.quad(A * r * 0.8, B * r * 0.8, B * r * 0.72, A * r * 0.72, Vector3(0, -1, 0), q[0], q[1], 0)
		nd.append(_show(m.mesh(), p + Vector3(0, 0.04, 0)))
	cps.append({"p": p, "yaw": _yaw(), "i": i, "r": r, "n": nd}); route[-1].cp = cps.size() - 1
	for s: float in [-1.0, 1.0]:
		var lp := p + _out() * s * r * 0.82; var l := Models.inst("p_lamp", mat); add_child(l); l.position = lp; l.rotation.y = _yaw() + (PI if s > 0.0 else 0.0)
	var li := OmniLight3D.new(); li.light_color = Color(L.fire_c); li.light_energy = 2.0; li.omni_range = 11.0; add_child(li); li.position = p + Vector3(0, 3.0, 0)
	if last: var pt := Models.inst("p_portal", mat); add_child(pt); pt.position = p + _fwd() * r * 0.45; pt.rotation.y = _yaw(); var pn := Vfx.portal_node(1.6); add_child(pn); pn.position = pt.position + Vector3(0, 2.3, 0); pn.rotation.y = _yaw()
# ---------- Участки ----------
func _s_isles(h: float) -> void:
	for i in 5: var r := lerpf(2.7, 1.8, h) + g.randf() * 0.5; var p := _adv(lerpf(4.0, 7.5, h) + g.randf(), r, g.randf_range(-0.5, 1.2), g.randf_range(-2.0, 2.0)); _piece("isle", p, _yaw(), r, _isle(p, r, r * 1.9))
func _s_pillars(h: float) -> void:
	for i in 9:
		var r := lerpf(1.5, 1.05, h); var p := _adv(lerpf(3.4, 5.4, h), r, lerpf(0.7, 1.3, h), (2.4 if i % 2 == 0 else -2.4) * (0.4 + 0.6 * h)); _piece("isle", p, _yaw(), r, _isle(p, r, 9.0, true))
func _s_planks(h: float) -> void:
	for i in 4: var hz := lerpf(5.0, 6.5, h); var p := _adv(lerpf(3.0, 6.0, h), hz, 0.6, 1.6 if i % 2 == 0 else -1.6); var y := _yaw() + (0.12 if i % 2 == 0 else -0.12); _piece("plank", p, y, hz, _slab(p, y, lerpf(0.95, 0.5, h), hz))
func _s_movers(h: float) -> void:
	for i in 4 + int(h * 2.0):
		var s := lerpf(2.0, 1.55, h); var p := _adv(lerpf(4.6, 7.4, h), s, 0.5); var amp := _out() * lerpf(3.0, 5.2, h)
		if i % 3 == 1: amp = Vector3(0, lerpf(1.6, 2.6, h), 0)
		_piece("mover", p, _yaw(), s, _slab(p, _yaw(), s, s, Color("3fd0ff")), {"amp": amp, "per": lerpf(5.0, 3.5, h), "ph": i * 1.9})
	_y += 1.0 * h
func _s_crumble(h: float) -> void:
	for i in 6 + int(h * 4.0): var s := lerpf(1.5, 1.25, h); var p := _adv(lerpf(3.2, 6.2, h), s, 0.35, 2.2 if i % 2 == 0 else -2.2); _piece("crumble", p, _yaw(), s, _slab(p, _yaw(), s, s, Color("ff8a3a")), {"life": lerpf(0.95, 0.5, h)})
func _s_leap(h: float) -> void:
	for i in 3:
		var gap := lerpf(9.5, 15.0, h); var r := lerpf(3.0, 2.3, h)
		if h > 0.5: # посреди пропасти кольцо: в нём запас парения и рывок полны снова
			var q := _adv(13.5, 0.0, 0.0); _ring(q + Vector3(0, 0.6, 0), "fresh"); gap = 12.5
		var p := _adv(gap, r, 0.2); _piece("isle", p, _yaw(), r, _isle(p, r, r * 1.9))
func _s_shrooms(h: float) -> void:
	for i in 3:
		var p := _adv(lerpf(3.0, 5.0, h), 1.7, 0.2); var m := Mk.new(); m.lathe(Vector3.ZERO, [[0.1, 0.5, Color("ff6a4a"), 0.8], [0.0, 1.2, Color("f04a34"), 0.6], [-0.35, 1.75, Color("c8301f"), 0.3], [-0.6, 1.7, Color("f0dcc0"), 0.0], [-0.7, 0.6, Color("e8d0b0"), 0.0], [-3.4, 0.45, Color("d8c09a"), 0.0], [-3.8, 0.9, _col("rock", 1), 0.0], [-6.0, 0.15, _col("rock", 0), 0.0]], 12, Vector3(0, -0.5, 0), [], 0)
		for k in 6: var a := k * 1.05 + i; m.lathe(Vector3(cos(a), 0, sin(a)) * (0.95 if k % 2 == 0 else 1.25) + Vector3(0, 0.02 if k % 2 == 0 else -0.08, 0), [[0.08, 0.16, Color("fff4e0"), 1.0], [0.0, 0.2, Color("fff4e0"), 0.6]], 6, Vector3(cos(a), -1, sin(a)), [], 0)
		var sh := CylinderShape3D.new(); sh.radius = 1.7; sh.height = 0.6; _piece("shroom", p, _yaw(), 1.7, {"n": _show(m.mesh(), p), "sh": sh, "off": Vector3(0, -0.28, 0)})
		var r := lerpf(2.8, 2.0, h); var q := _adv(lerpf(3.0, 5.5, h), r, lerpf(4.4, 5.6, h)); _piece("isle", q, _yaw(), r, _isle(q, r, r * 1.9))
func _s_wind(h: float) -> void:
	for i in 2 + int(h * 1.5):
		var up := lerpf(9.0, 15.0, h); var q := _adv(3.6, 2.4, 0.0); _wind(q + Vector3(0, -7.0, 0), 2.6, up + 7.0); route.append({"i": -1, "wind": winds.size() - 1, "p": q, "cp": cps.size() - 1, "seg": _seg})
		var r := lerpf(2.8, 2.0, h); var p := _adv(lerpf(2.6, 5.0, h), r, up - 0.6); _piece("isle", p, _yaw(), r, _isle(p, r, r * 1.9))
func _s_blink(h: float) -> void:
	for i in 6 + int(h * 3.0): var s := lerpf(1.8, 1.45, h); var p := _adv(lerpf(3.2, 5.4, h), s, 0.3, 1.2 if i % 2 == 0 else -1.2); _piece("blink", p, _yaw(), s, _slab(p, _yaw(), s, s, Color("ff4a6a") if i % 2 == 0 else Color("5a8aff")), {"grp": i % 2, "beat": lerpf(2.0, 1.35, h)})
func _s_spin(h: float) -> void:
	for i in 2:
		var p := _adv(lerpf(3.0, 6.0, h), 6.3, 0.5); _piece("isle", p, _yaw(), 6.3, _isle(p, 6.3, 5.0, true)); var m := Mk.new(); m.box(Vector3(0, 0.55, 0), Vector3(6.0, 0.2, 0.2), Color("7a4a2a"))
		m.lathe(Vector3(0, 0, 0), [[1.5, 0.35, Color("ffcf4a"), 3.0], [1.1, 0.5, Color("6a4028"), 0.0], [0.0, 0.62, Color("5a3420"), 0.0]], 8, Vector3(0, 0.6, 0), [], 1)
		for s: float in [-1.0, 1.0]: m.box(Vector3(5.75 * s, 0.55, 0), Vector3(0.36, 0.34, 0.34), Color("ff4a2a"), 5.0, 0)
		bars.append({"p": p, "r": 6.1, "w": lerpf(1.15, 2.0, h) * (1.0 if i % 2 == 0 else -1.0), "n": _show(m.mesh(), p)})
func _s_swing(h: float) -> void:
	var hz := 13.0; var p := _adv(lerpf(3.0, 5.0, h), hz, 0.4); var y := _yaw(); _piece("plank", p, y, hz, _slab(p, y, lerpf(1.7, 1.15, h), hz)); var fw := Basis(Vector3.UP, y) * Vector3.FORWARD; var rt := Basis(Vector3.UP, y) * Vector3.RIGHT; var n := 3 + int(h * 1.9)
	for i in n:
		var c := p + fw * (-hz + 7.0 + 15.5 * i / (n - 1.0)); # первые шаги моста свободны: есть куда приземлиться
		var m := Mk.new()
		for s: float in [-1.0, 1.0]: m.box(Vector3(s * 7.4, 2.2, 0), Vector3(0.22, 6.2, 0.22), Color("5c3a24"))
		m.box(Vector3(0, 8.3, 0), Vector3(7.8, 0.22, 0.26), Color("6e4a2c")); _show(m.mesh(), c, y); var b := Mk.new(); b.box(Vector3(0, -3.2, 0), Vector3(0.06, 3.2, 0.06), Color("3a3038"), 0.0, 0)
		b.lathe(Vector3(0, -7.0, 0), [[0.95, 0.3, Color("6a7080"), 0.0], [0.62, 0.78, Color("565c6c"), 0.0], [0.12, 1.0, Color("ff5a34"), 4.0], [-0.12, 1.0, Color("ff5a34"), 4.0], [-0.62, 0.78, Color("565c6c"), 0.0], [-0.95, 0.3, Color("444a58"), 0.0]], 10, Vector3(0, -7.0, 0), [], 3)
		balls.append({"p": c + Vector3(0, 8.2, 0), "x": rt, "yaw": y, "per": lerpf(3.2, 2.3, h), "ph": i * 1.7, "n": _show(b.mesh(), c + Vector3(0, 8.2, 0), y), "c": Vector3.ZERO, "v": 0.0})
func _s_boost(h: float) -> void:
	for i in 4 + int(h * 2.0): var q := _adv(6.0 if i == 0 else 15.0, 0.0, 0.0, 0.0); _ring(q + Vector3(0, 0.9, 0), "boost")
	var r := lerpf(4.2, 3.3, h); var p := _adv(14.0, r, -0.8); _piece("isle", p, _yaw(), r, _isle(p, r, r * 1.9))
func _ring(p: Vector3, k: String) -> void:
	var m := (Models.prop_mat("thing") as ShaderMaterial).duplicate() as ShaderMaterial; m.set_shader_parameter("tint", Color(2.4, 1.1, 0.4) if k == "boost" else Color(0.5, 1.6, 2.2)); m.set_shader_parameter("glow_mul", 4.0)
	var n := Models.inst("p_ring", m); add_child(n); n.position = p - Vector3(0, 1.1, 0); n.rotation.y = _yaw(); n.scale = Vector3.ONE * 1.25
	rings.append({"p": p, "dir": _fwd(), "k": k, "n": n, "cd": 0.0}); route.append({"i": -1, "ring": rings.size() - 1, "p": p, "cp": cps.size() - 1, "seg": _seg})
func _wind(p: Vector3, r: float, h: float) -> void:
	var cm := CylinderMesh.new(); cm.top_radius = r * 1.1; cm.bottom_radius = r * 0.8; cm.height = h; cm.cap_top = false; cm.cap_bottom = false; cm.radial_segments = 24; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/wind.gdshader"); sm.set_shader_parameter("tex", load("res://assets/textures/fx_noise.png")); sm.set_shader_parameter("tall", h)
	var i := _show(cm, p + Vector3(0, h * 0.5, 0), 0.0, sm); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; winds.append({"p": p, "r": r, "h": h, "n": i})
## Острова в стороне от тропы: просто для красоты.
func _dress() -> void:
	var top := _y; var trees := []
	for q: Array in Level.PROPS[cfg.bio]: if float(q[5]) > 0.3 and q[7] in ["o", "e"] and not String(q[0]).contains("cliff"): trees.append(q)
	var mid := Vector3(0, top * 0.45 - 6.0, 0); _isle(mid, 15.0, 26.0); var tr := Models.inst("h_tree", Models.prop_mat("prop_hub")); add_child(tr); tr.position = mid; tr.scale = Vector3.ONE * 1.5; var tl := OmniLight3D.new(); tl.light_color = Color(L.fire_c); tl.light_energy = 5.0; tl.omni_range = 34.0; add_child(tl); tl.position = mid + Vector3(0, 9, 0)
	for i in 16:
		var a := i * TAU / 16.0 + g.randf() * 0.3; var r := g.randf_range(118.0, 150.0) if i % 2 == 0 else g.randf_range(26.0, 40.0); var p := Vector3(cos(a) * r, g.randf_range(-12.0, top + 6.0), sin(a) * r); var R := g.randf_range(3.0, 7.0)
		if route.any(func(q: Dictionary) -> bool: return Vector2(q.p.x - p.x, q.p.z - p.z).length() < R + 11.0): continue
		_isle(p, R, R * 1.7)
		for k in 2 + int(R * 0.4):
			if trees.is_empty(): break
			var q: Array = trees[g.randi() % trees.size()]; var n := Models.inst(q[0], w.level.prop_mat); add_child(n); n.position = p + Vector3(cos(k * 2.4), 0, sin(k * 2.4)) * R * 0.55 * g.randf_range(0.3, 1.0); n.rotation.y = g.randf() * TAU; n.scale = Vector3.ONE * g.randf_range(q[3], q[4]) * 0.8

# ---------- Ход ----------
func place(d: Dictionary, tt: float) -> Vector3: return d.p + (d.amp as Vector3) * sin(TAU * tt / float(d.per) + float(d.ph)) if d.has("amp") else d.p
## Сколько ещё гореть мигающей плите. Соседняя загорается чуть раньше, чем гаснет эта.
static func glow(d: Dictionary, tt: float) -> float: return float(d.beat) + 0.3 - fposmod(tt - int(d.grp) * float(d.beat), 2.0 * float(d.beat))
static func lit(d: Dictionary, tt: float) -> bool: return glow(d, tt) > 0.0
func _physics_process(dt: float) -> void:
	if not w.ready_go: return
	if _want >= 0.0: _want += dt; var e := _want - t; t = _want if absf(e) > 1.0 else t + e * minf(dt * 1.5, 1.0) # часы гостей мягко догоняют часы хозяина
	t += dt; _beat -= dt
	if _beat <= 0.0 and Net.mode == "host": _beat = 2.0; Net.ev("h_park", [t])
	for d in pcs:
		match String(d.k):
			"mover": d.b0 = d.a; d.a = place(d, t); (d.b as Node3D).position = d.a
			"crumble":
				if float(d.st) > 0.0:
					d.st += dt
					if not d.off and float(d.st) > float(d.life): d.off = true; (d.cs as CollisionShape3D).disabled = true; Sfx.play("creak", -10.0, 1.3); Vfx.burst("dust", d.p, Color("c89a64"), 1.0)
					elif d.off and float(d.st) > float(d.life) + 2.4: _mend(d)
			"blink": var on := lit(d, t); if on == d.off: d.off = not on; (d.cs as CollisionShape3D).disabled = not on
	for b in balls: var a := sin(TAU * t / float(b.per) + float(b.ph)); var an := a * 1.02; b.v = cos(TAU * t / float(b.per) + float(b.ph)); b.an = an; b.c = b.p + (b.x as Vector3) * sin(an) * 7.0 - Vector3(0, cos(an) * 7.0, 0)
var _beat := 0.0
func _mend(d: Dictionary) -> void: d.st = 0.0; d.off = false; (d.cs as CollisionShape3D).disabled = false
func _process(dt: float) -> void:
	var f := clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0)
	for d in pcs:
		var n: Node3D = d.n
		match String(d.k):
			"mover": n.position = (d.b0 as Vector3).lerp(d.a, f)
			"crumble":
				var s := float(d.st); n.visible = not d.off or s < float(d.life) + 0.5; n.position = d.p + (Vector3(sin(s * 61.0), cos(s * 47.0), 0) * 0.05 if s > 0.0 and not d.off else Vector3.ZERO) - (Vector3(0, pow((s - float(d.life)) * 5.0, 2.0) * 0.8, 0) if d.off else Vector3.ZERO)
			"blink":
				var left := glow(d, t); var on: bool = not d.off; var z := (n as MeshInstance3D); z.transparency = (0.0 if left > 0.45 or fmod(left, 0.15) > 0.07 else 0.45) if on else 0.82; n.scale = n.scale.lerp(Vector3.ONE * (1.0 if on else 0.82), 1.0 - exp(-dt * 16.0))
			"shroom": d.st = maxf(float(d.st) - dt * 3.0, 0.0); var q := sin(float(d.st) * 9.0) * float(d.st) * 0.35; n.scale = Vector3(1.0 + q, 1.0 - q, 1.0 + q)
	for b in balls: (b.n as Node3D).basis = Basis(Vector3.UP, b.yaw) * Basis(Vector3.BACK, sin(TAU * (t + f / 60.0) / float(b.per) + float(b.ph)) * 1.02)
	for b in bars: (b.n as Node3D).rotation.y = float(b.w) * (t + f / 60.0)
	for q in rings: q.cd = maxf(float(q.cd) - dt, 0.0); (q.n as Node3D).rotation.z = t * 1.2 if q.k == "boost" else 0.0; (q.n as Node3D).scale = Vector3.ONE * (1.25 + float(q.cd) * 0.5)

# ---------- Наездник ----------
var cp := 0
var run_t := 0.0
var running := false
var done := false
var sp: Array = []
var falls := 0
var best := {}
var fin := {}                    ## итог последнего захода
var flash := 0.0
var split := [0.0, 0.0]          ## разница с лучшим, сколько ещё показывать
var table := {}                  ## игрок -> [лучшее мс, застава, медаль]
var _mark: MeshInstance3D
var _r_hold := 0.0
var on := -1                      ## на какой плите стоим
func start_at(i: int) -> Vector3: return (cps[0].p as Vector3) + Basis(Vector3.UP, cps[0].yaw) * Vector3((i - 1.5) * 1.8, 0.1, 1.4)
func reset() -> void:
	cp = 0; run_t = 0.0; running = false; done = false; sp = []; falls = 0; _lights()
func _lights() -> void: for i in cps.size(): (cps[i].n[0] as Node3D).visible = i > cp; (cps[i].n[1] as Node3D).visible = i <= cp
## Медальные сроки: золото, серебро; бронза за любой финиш.
func times() -> Array: return [par, par * 1.5, 1e9]
func back(me: Player, from_start: bool = false) -> void:
	if from_start: reset()
	else: falls += 1
	var c: Dictionary = cps[cp]; me.global_position = start_at(int(Net.players.keys().find(me.peer)) % 4) if cp == 0 else (c.p as Vector3) + Vector3(0, 0.1, 0); me.velocity = Vector3.ZERO; me.yaw = c.yaw; me.pitch = -0.22; me.ride_reset(); flash = 1.0; Sfx.play("blink", -8.0, 1.2); Vfx.ring(me.global_position, 2.4, Color("9fe6ff"), 0.4)
	for d in pcs: if d.k == "crumble" and float(d.st) > 0.0: _mend(d)
func tick(me: Player, dt: float) -> void:
	flash = maxf(flash - dt * 3.0, 0.0); split[1] = maxf(float(split[1]) - dt, 0.0); var p := me.global_position; var up := false
	if running: run_t += dt
	elif not done and cp == 0 and Vector2(p.x - cps[0].p.x, p.z - cps[0].p.z).length() > float(cps[0].r) + 0.3: running = true; run_t = 0.0; Sfx.play("ring", -4.0, 1.4)
	for i in me.get_slide_collision_count():
		var b := me.get_slide_collision(i).get_collider() as Node; if b == null or not b.has_meta("pc") or me.get_slide_collision(i).get_normal().y < 0.5: continue
		on = int(b.get_meta("pc")); var d: Dictionary = pcs[on]
		match String(d.k):
			"crumble": if float(d.st) == 0.0: d.st = 0.001; Sfx.play("creak", -12.0, 1.6)
			"shroom": me.velocity.y = 19.5; me.launch(0.0); d.st = 1.0; Sfx.play("jump", -2.0, 0.65); up = true
	if up: me.ground = false
	for q in winds:
		var c: Vector3 = q.p; if Vector2(p.x - c.x, p.z - c.z).length() < float(q.r) and p.y > c.y and p.y < c.y + float(q.h): me.velocity.y = move_toward(me.velocity.y, 12.0, dt * 75.0); me.launch(0.0); if fmod(t, 0.4) < dt: Sfx.play("wind", -16.0, 1.5)
	for q in rings:
		if float(q.cd) > 0.0 or (q.p as Vector3).distance_to(p + Vector3(0, 0.9, 0)) > 2.7: continue
		q.cd = 1.2; me.launch(0.42 if q.k == "boost" else 0.0); Sfx.play("ring", -2.0, 1.2 if q.k == "boost" else 0.9); Vfx.ring(q.p, 3.0, Color("ff9a3a") if q.k == "boost" else Color("6fe0ff"), 0.35)
		if q.k == "boost": var nx := _next_ring(q); var dr: Vector3 = q.dir if nx == Vector3.ZERO else (nx - p - Vector3(0, 0.9, 0)); dr.y = 0.0; me.velocity = dr.normalized() * 27.0 + Vector3(0, 1.6, 0); me.trauma = minf(me.trauma + 0.15, 0.5)
	if me.knock <= 0.0:
		for b in bars:
			var l := p - (b.p as Vector3); if absf(l.y) > 2.0 or l.y > 0.72: continue
			var q := Basis(Vector3.UP, -float(b.w) * t) * Vector3(l.x, 0, l.z); if absf(q.z) < 0.6 and absf(q.x) < float(b.r) and absf(q.x) > 0.3: _hit(me, (Basis(Vector3.UP, float(b.w) * t) * Vector3(0, 0, -signf(float(b.w)) * signf(q.x))) * 11.0 + Vector3(0, 7.0, 0))
		for b in balls: if (b.c as Vector3).distance_to(p + Vector3(0, 0.95, 0)) < 1.5: _hit(me, (b.x as Vector3) * signf(float(b.v)) * 13.0 + Vector3(0, 6.0, 0))
	for i in cps.size():
		if i != cp + 1 or not running: continue
		var c: Dictionary = cps[i]; if me.ground and Vector2(p.x - c.p.x, p.z - c.p.z).length() < float(c.r) * 1.05 and absf(p.y - c.p.y) < 1.2: _reach(me, i)
	var lo: float = minf(cps[cp].p.y, cps[mini(cp + 1, cps.size() - 1)].p.y) - 11.0
	if p.y < lo: Sfx.play("down", -10.0, 1.4); back(me)
	if me.inp.reload: _r_hold = 0.001
	if _r_hold > 0.0:
		if Input.is_action_pressed("reload") and not Game.bot:
			_r_hold += dt
			if _r_hold > 0.55: _r_hold = 0.0; back(me, true)
		else:
			_r_hold = 0.0; back(me, done)
	var h := w.ray(p + Vector3(0, 0.3, 0), p - Vector3(0, 40, 0)); _mark.visible = not me.ground and not h.is_empty()
	if _mark.visible: _mark.global_position = (h.position as Vector3) + Vector3(0, 0.05, 0); _mark.scale = Vector3.ONE * (1.0 + 0.04 * (p.y - float(h.position.y)))
func _next_ring(q: Dictionary) -> Vector3:
	var i := rings.find(q) + 1; return rings[i].p if i < rings.size() and rings[i].k == "boost" and (rings[i].p as Vector3).distance_to(q.p) < 22.0 else Vector3.ZERO
func _hit(me: Player, v: Vector3) -> void: me.velocity = v; me.knock = 0.5; me.dash_t = 0.0; me.trauma = 0.7; Sfx.play("clang", -4.0); Vfx.burst("spark", me.global_position + Vector3(0, 1, 0), Color("ffcf6a"), 1.2)
func _reach(me: Player, i: int) -> void:
	cp = i; sp.append(run_t); _lights(); var bs: Array = best.get("sp", []); if bs.size() >= i: split = [run_t - float(bs[i - 1]), 2.6]
	Vfx.ring(cps[i].p + Vector3(0, 0.2, 0), 5.0, Color("ffcf4a"), 0.6)
	if i < cps.size() - 1: Sfx.play("found", -6.0, 1.0 + 0.05 * i); Net.ev("park", [int(table.get(me.peer, [0])[0]), i, int(best.get("m", 0))]); return
	running = false; done = true; Sfx.play("win", -4.0); Vfx.burst("magic", me.global_position + Vector3(0, 1.5, 0), Color("ffcf4a"), 2.0); fin = settle(run_t); Net.ev("park", [int(float(best.t) * 1000.0), i, int(best.m)])
## Записать итог и выдать награду: новая медаль даёт ларец, любой финиш немного углей.
func settle(s: float) -> Dictionary:
	var T := times(); var m := 0
	for i in 3: if s <= float(T[i]): m = 3 - i; break
	var was := int(best.get("m", 0)); var old := float(best.get("t", 0.0)); var rec := old <= 0.0 or s < old; var cs := []; var em := 3
	for k in range(was + 1, m + 1):
		em += [0, 8, 14, 22][k]
		if k == 3: cs.append(1)
		elif k == 2 or key != "day": cs.append(0)
	for c: int in cs: Skins.give_case(c)
	Save.p.embers = int(Save.p.embers) + em; Save.p.embers_total = int(Save.p.embers_total) + em; best = {"t": s if rec else old, "sp": sp.duplicate() if rec else best.get("sp", []), "m": maxi(was, m)}
	if key == "day": best.d = String(w.desc.get("day", today()))
	(Save.p.park as Dictionary)[key] = best; Save.save(); return {"t": s, "m": m, "rec": rec, "d": s - old if old > 0.0 else 0.0, "cs": cs, "em": em, "falls": falls}
func news(from: int, a: Array) -> void:
	if a.size() < 3 or not Net.players.has(from): return
	table[from] = [clampi(int(a[0]), 0, 36000000), clampi(int(a[1]), 0, cps.size()), clampi(int(a[2]), 0, 3)]
	if from != Net.me() and int(a[1]) == cps.size() - 1: Game.ui.toast("%s на финише: лучшее %s" % [Net.players[from].name, clock(int(a[0]) / 1000.0)])
