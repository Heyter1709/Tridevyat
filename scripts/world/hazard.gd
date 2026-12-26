class_name Hazard
extends Node3D
## Напасть, которая ходит по земле сама: смерч или водяной вал с проходом. У всех игроков идёт одинаково.
var w: World
var kind := "twister"
var v := Vector3.ZERO
var r := 2.4
var dur := 7.0
var dmg := 10.0
var col := Color.WHITE
var curl := 0.0                ## доворот, рад/с
var half := 26.0               ## полуширина вала
var gap := 0.0                 ## где проход, м от середины
var gw := 5.5                  ## ширина прохода
var _t := 0.0
var _fx := 0.0
var _n: Array[MeshInstance3D] = []
var _mat: ShaderMaterial
var _off: Array[float] = []
static func make(wd: World, k: String, p: Vector3, vel: Vector3, rad: float, life: float, d: float, c: Color, o: Dictionary = {}) -> Hazard:
	var h := Hazard.new(); h.w = wd; h.kind = k; h.v = vel / Vfx.slow; h.r = rad; h.dur = life * Vfx.slow; h.dmg = d; h.col = c
	for q: String in o: h.set(q, o[q])
	h.curl /= Vfx.slow
	wd.add_child(h); h.global_position = p; return h
func _swirl(a: Color, b: Color, glow: float, speed: float, twist: float, tile: Vector2, wob: float) -> void:
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/fx/swirl.gdshader"); _mat.set_shader_parameter("noise_tex", Vfx.noise)
	for q: Array in [["color", a], ["color2", b], ["glow", glow], ["speed", speed], ["twist", twist], ["tile", tile], ["wob", wob]]: _mat.set_shader_parameter(q[0], q[1])
func _ready() -> void:
	add_to_group("hazard")
	if kind == "twister":
		var c := CylinderMesh.new(); c.top_radius = r * 1.15; c.bottom_radius = r * 0.22; c.height = 9.0; c.radial_segments = 26; c.rings = 12; c.cap_top = false; c.cap_bottom = false; _swirl(col.lightened(0.45), col.darkened(0.25), 1.1, 2.6, 1.8, Vector2(3, 1), 0.4); _add(c, Vector3(0, 4.3, 0)); Sfx.at("whirl", global_position, 3.0)
	else:
		var side := v.normalized().cross(Vector3.UP); _swirl(col.lightened(0.5), col, 0.9, 1.4, 0.4, Vector2(2, 1), 0.12); var c := CylinderMesh.new(); c.top_radius = 1.25; c.bottom_radius = 1.25; c.height = 3.3; c.radial_segments = 14; c.rings = 2; var x := -half
		while x < half:
			if absf(x - gap) > gw * 0.5 + 1.2: _add(c, side * x); _off.append(x); _n.back().basis = Basis(side.cross(Vector3.UP).normalized(), side, Vector3.UP).orthonormalized() if side.length() > 0.1 else Basis()
			x += 3.0
		Sfx.at("splash", global_position, 6.0, 0.6)
func _add(m: Mesh, p: Vector3) -> void:
	var q := MeshInstance3D.new(); q.mesh = m; q.material_override = _mat; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); q.position = p; _n.append(q)
func fade() -> void: dur = minf(dur, _t + 0.35)
func _process(dt: float) -> void:
	_t += dt; if _t >= dur: queue_free(); return
	var k := minf(minf(_t * 2.5, (dur - _t) * 3.0), 1.0); v = v.rotated(Vector3.UP, curl * dt); var p := global_position + v * dt; p.y = w.level.height(p.x, p.z); global_position = p; _fx -= dt; var me := w.me; var live := me != null and me.ok() and k > 0.6
	if kind == "twister":
		_n[0].scale = Vector3(k, k, k); if _fx <= 0.0: _fx = 0.16; Vfx.burst("dust", p, col, 1.1)
		if live and Vector2(me.global_position.x - p.x, me.global_position.z - p.z).length() < r + 0.4: me.hurt(dmg, p, {"once": 55, "push": 9.0})
		if Vector2(p.x, p.z).length() > w.level.R + 4.0: fade()
		return
	var side := v.normalized().cross(Vector3.UP); var fw := v.normalized()
	for i in _n.size(): var q := p + side * _off[i]; _n[i].global_position = Vector3(q.x, w.level.height(q.x, q.z) + 0.35 * k - 1.2 * (1.0 - k), q.z)
	if _fx <= 0.0 and not _off.is_empty(): _fx = 0.05; var q := p + side * _off[randi() % _off.size()]; q.y = w.level.height(q.x, q.z) + 1.3; Vfx.burst("splash", q, Color("dff4ff"), 1.2)
	if live:
		var o := me.global_position - p; var al := o.dot(fw); var sd := o.dot(side)
		if absf(al) < 1.1 and absf(sd) < half and absf(sd - gap) > gw * 0.5 and me.global_position.y < w.level.height(me.global_position.x, me.global_position.z) + 1.35: me.hurt(dmg, me.global_position - fw * 2.0, {"once": 56, "push": 13.0, "slow": 1.2})
