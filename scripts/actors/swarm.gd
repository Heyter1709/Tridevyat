class_name Swarm
extends MultiMeshInstance3D
## Рой пчёл вокруг героя. Летает на каждом компьютере сам по себе, а жалит только у хозяина: укусы копятся и уходят одним ударом.
var h: Hero
var own := false
var n := 0
var _p: PackedVector3Array = []
var _v: PackedVector3Array = []
var _cool: PackedFloat32Array = []
var _tg: Array = []
var _pend := {}
var _flush := 0.0
var _look := 0.0
var _near: Array = []
var _bites := 0
static var _mesh: Mesh

static func make(hero: Hero) -> Swarm:
	var s := Swarm.new(); s.h = hero; s.own = hero is Player; hero.w.add_child(s); return s
func _ready() -> void:
	if _mesh == null:
		var m := Models.inst("p_bee"); var mi: MeshInstance3D = Models.meshes(m)[0]; _mesh = mi.mesh.duplicate(); m.free()
		var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.vertex_color_is_srgb = true; mt.roughness = 0.6; mt.emission_enabled = true; mt.emission = Color("7a4a08"); mt.emission_energy_multiplier = 0.5
		for i in _mesh.get_surface_count(): _mesh.surface_set_material(i, mt)
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.mesh = _mesh; multimesh.instance_count = Goods.BEE_MAX; multimesh.visible_instance_count = 0; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-600, -100, -600), Vector3(1200, 300, 1200))
func size(k: int) -> void:
	n = clampi(k, 0, Goods.BEE_MAX)
	while _p.size() < n: _p.append(h.eye()); _v.append(Vector3(randf_range(-3, 3), 2.0, randf_range(-3, 3))); _cool.append(randf()); _tg.append(null)
	multimesh.visible_instance_count = n; set_process(n > 0)
func _process(dt: float) -> void:
	if not is_instance_valid(h) or h.w == null: queue_free(); return
	var w := h.w; dt = minf(dt, 0.05); visible = not h.dead; _look -= dt
	if _look <= 0.0:
		_look = 0.2; _near.clear(); var c := h.global_position
		if h.ok() and not h.mounted:
			for e: Enemy in w.elist: if not e.dead and not e.hidden and not e.friend() and not e.asleep and e.global_position.distance_to(c) < 13.0 + e.rad: _near.append(e)
			_near.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(c) < b.global_position.distance_squared_to(c))
	var fast := own and (h as Player).st.lv("bee") > 2; var home := h.global_position + Vector3(0, 1.5, 0); var tm := w.time
	for i in n:
		_cool[i] -= dt; var a := tm * (1.3 + 0.11 * (i % 5)) + i * 2.4; var rr := 1.5 + 0.2 * (i % 4); var want := home + Vector3(cos(a) * rr, 0.25 + sin(a * 1.7 + i) * 0.4, sin(a) * rr); var sp := 7.0
		var e: Variant = _tg[i]
		if e != null and (not is_instance_valid(e) or (e as Enemy).dead): e = null; _tg[i] = null
		if e == null and _cool[i] <= 0.0 and _near.size() > 0: var q: Variant = _near[i % mini(_near.size(), 5)]; if is_instance_valid(q): e = q; _tg[i] = q
		if e != null:
			var en: Enemy = e; want = en.aim_point(); sp = 17.0
			if _p[i].distance_to(want) < 0.55 + en.rad * 0.8:
				_tg[i] = null; _cool[i] = (0.55 if fast else 1.1) + randf() * 0.3; _v[i] = Vector3(randf_range(-5, 5), randf_range(2, 6), randf_range(-5, 5))
				if own: _pend[en] = int(_pend.get(en, 0)) + 1
		var to := want - _p[i]; _v[i] = _v[i].lerp(to.limit_length(1.0) * sp + Vector3(sin(tm * 9.0 + i * 3.0), cos(tm * 11.0 + i), sin(tm * 8.0 - i)) * 1.1, 1.0 - exp(-dt * (6.0 if e != null else 4.0))); _p[i] += _v[i] * dt
		if _p[i].distance_squared_to(home) > 900.0: _p[i] = home
		var f := _v[i]; f.y *= 0.4; var sz := 0.1 + 0.012 * sin(tm * 40.0 + i); if own: sz *= smoothstep(0.7, 2.0, _p[i].distance_to(h.eye())) # у самых глаз не мельтешат
		var b := Basis.looking_at(f.normalized() if f.length() > 0.05 else Vector3.FORWARD, Vector3.UP); multimesh.set_instance_transform(i, Transform3D(b.scaled_local(Vector3.ONE * maxf(sz, 0.001)), _p[i]))
	if own: _flush -= dt; if _flush <= 0.0: _flush = 0.3; _sting()
func _sting() -> void:
	if _pend.is_empty(): return
	var p := h as Player; var st := p.st; var d := Goods.BEE_DMG * (1.0 + st.s("bee_dmg")); var o := {}
	var br := []
	for q: Array in [["venom", "rot", 9.0], ["blaze", "fire", 12.0], ["rime", "frost", 10.0]]: if q[0] in st.syn: br.append(q)
	if br.size() > 0 and randf() < 0.28: var q: Array = br[randi() % br.size()]; o[q[1]] = q[2] # по одному состоянию, иначе рой сам себе вызывал бы вспышку без конца
	for e: Variant in _pend:
		if not is_instance_valid(e) or (e as Enemy).dead: continue
		var k := int(_pend[e]); _bites += k; p.hit(e, d * k, {"src": "item", "st": o, "pos": (e as Enemy).aim_point(), "quiet": true})
	_pend.clear(); if "apiary" in st.syn and _bites >= 10: _bites = 0; p.leech(2.0)
