class_name BossPoloz
extends Boss
## Великий Полоз: голова ведёт, тело тянется следом. Ныряет в землю и бьёт снизу.
const SEG := 15
const GAP := 1.75
var segs: Array[Node3D] = []
var trail: Array[Vector3] = []
var alt := 0.0                  ## высота головы над землёй
var valt := 0.0
var dirv := Vector3(0, 0, 1)
var _act := "roam"
var _at := 0.0
var _p := Vector3.ZERO
var _side := 1.0
var _hd := Vector3.FORWARD
var _jaw := 0.0
var _segrig: Array[Rig] = []
func make_model() -> void:
	model = Node3D.new(); add_child(model); var h := Models.inst("boss_poloz_head"); model.add_child(h); rig = Rig.new(); rig.setup(model, "none"); j = rig.j
	for i in SEG:
		var s := Models.inst("boss_poloz_seg" if i < SEG - 1 else "boss_poloz_tail"); s.top_level = true; add_child(s); segs.append(s); s.scale = Vector3.ONE * (lerpf(1.0, 0.55, pow(float(i) / SEG, 1.6)) * (0.94 if i == 0 else 1.0)); rig.mis.append_array(Models.meshes(s))
	for i in 200: trail.append(global_position - Vector3(0, 6.0, -i * 0.3))
func build() -> void:
	super.build(); alt = -5.0; model.position = Vector3.ZERO; parts = [{"n": model, "off": Vector3(0, 0.1, -0.7), "r": 1.35, "mul": 2.6, "weak": true}]
	for i in SEG: parts.append({"n": segs[i], "off": Vector3.ZERO, "r": 1.05 * segs[i].scale.x, "mul": 0.62, "weak": false})
func think(dt: float) -> void:
	_at += dt; cd -= dt; var tp := tpos(); var sp := float(def.speed) * rage * (1.0 if phase == 1 else 1.18); var want := dirv
	match _act:
		"roam":
			var q := global_position - tp; q.y = 0; var l := q.length(); want = (q.normalized().cross(Vector3.UP) * _side + q.normalized() * clampf((13.0 - l) * 0.18, -1.0, 1.0)).normalized(); _alt_to(0.9 + sin(w.time * 2.2) * 0.35, dt); sp *= 0.78
			if cd <= 0.0 and atk == "": _side = -_side if randf() < 0.4 else _side; choose(["dive", "dive", "spit", "spikes", "charge"] + (["rain", "coil", "shards", "breath"] if phase > 1 else ["coil", "breath"]) + (["cage", "cage"] if phase > 2 else []))
		"charge": want = (_p - global_position).normalized() if _at < 0.25 else dirv; _alt_to(0.7, dt); sp *= 2.0; if _at > 1.25: _act = "roam"
		"dive": _alt_to(-5.0, dt * 1.3); if alt < -3.6: hidden = true
		"rise":
			valt -= 24.0 * dt; alt += valt * dt; sp *= 0.62; want = dirv
			if alt > -2.0: hidden = false
			if valt < 0.0 and alt < 0.8: _act = "roam"; valt = 0.0; Net.ev("h_atk", [id, "land", [global_position, 0, 0]])
		"coil":
			var q := global_position - _p; q.y = 0; var r := lerpf(13.0, 6.5, clampf(_at / 5.0, 0.0, 1.0)); want = (q.normalized().cross(Vector3.UP) + q.normalized() * clampf((r - q.length()) * 0.4, -1.0, 1.0)).normalized(); _alt_to(0.9, dt); sp *= 1.45; if _at > 5.6: _act = "roam"
	if _act == "dive" and _at > 0.4: sp *= 0.6
	want.y = 0; dirv = dirv.slerp(want.normalized(), clampf(dt * (3.2 if _act != "charge" else 9.0), 0, 1)).normalized() if want.length() > 0.01 else dirv; var n := global_position + dirv * sp * dt; var f := Vector2(n.x, n.z)
	if f.length() > w.level.R - 3.0: f = f.limit_length(w.level.R - 3.0); dirv = dirv.lerp(-Vector3(f.x, 0, f.y).normalized(), 0.2).normalized()
	global_position = Vector3(f.x, w.level.height(f.x, f.y) + alt, f.y); ex = 1 if hidden else 0
func _alt_to(a: float, dt: float) -> void: alt = lerpf(alt, a, 1.0 - exp(-dt * 3.0))
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"dive":
			busy(4.2); _at = 0.0; _act = "dive"; Sfx.at("dig", global_position, 5.0); Vfx.burst("dust", at_ground(global_position), Color("7a8a72"), 2.0)
			seq(1.5, func() -> void: var p := at_ground(hero_at(int(a[1]))); _p = p; Vfx.warn(p, 4.6, 1.15); Sfx.at("rumble", p, 5.0); Game.shake_at(p, 0.4, 20.0); if Net.is_host(): var o := Vector3(g.randf_range(-1, 1), 0, g.randf_range(-1, 1)).normalized() * 4.5; w.later(0.75, func() -> void: if not dead: global_position = Vector3(p.x + o.x, p.y - 5.0, p.z + o.z); alt = -5.0; dirv = -o.normalized(); valt = 21.5; _act = "rise"; hidden = false; trail_reset()))
			seq(2.65, func() -> void: rock(_p, Color("45e0a4"), 2.2); Sfx.at("slam", _p, 6.0, 0.8); Sfx.at("roar", _p, 4.0); Game.shake_at(_p, 1.0, 40.0); w.foe_blast(_p, 4.6, d * 1.25, {"tall": 6.0, "push": 13.0}); w.wave(_p, 20.0, 12.0, d * 0.5, Color("45e0a4")))
		"land": var p := at_ground(global_position); rock(p, Color("45e0a4"), 1.6); Sfx.at("slam", p, 3.0); Game.shake_at(p, 0.6, 24.0); w.foe_blast(p, 3.6, d * 0.8, {"tall": 2.0})
		"spit":
			busy(1.9); _jaw = 1.6; Sfx.at("roar", global_position, 0.0, 1.3)
			for q in 1 + phase: seq(0.6 + q * 0.55, func() -> void: var f := global_position + _hd * 1.6; var t := hero_at(int(a[1])) + Vector3(0, 0.9, 0); var b := (t - f).normalized(); Sfx.at("ice_foe", f, 0.0, 0.8); for i in 7: w.foe_shot(f, b.rotated(Vector3.UP, (i - 3) * 0.17) * 17.0, d * 0.6, Color("45ffb0"), 0.6, {"life": 3.0}))
		"spikes":
			busy(1.8); _jaw = 0.8; var f0 := at_ground(global_position); var dir := tp - f0; dir.y = 0; dir = dir.normalized()
			for r in (1 if phase == 1 else 3): for i in 13: var p := at_ground(f0 + dir.rotated(Vector3.UP, (r - (0 if phase == 1 else 1)) * 0.42) * (3.0 + i * 2.1)); seq(0.1 + i * 0.07, func() -> void: Vfx.warn(p, 1.6, 0.75, Color("45e0a4"))); seq(0.85 + i * 0.07, func() -> void: _spike(p, d * 0.75))
		"charge":
			busy(2.0); Vfx.warn_line(at_ground(global_position), tp - global_position, 26.0, 3.4, 0.8, Color("45e0a4")); Sfx.at("roar", global_position, 3.0)
			seq(0.8, func() -> void: _p = tp; _at = 0.0; _act = "charge")
		"coil": busy(6.0); _p = at_ground(tp); _at = 0.0; _act = "coil"; for i in 9: seq(0.6 + i * 0.55, func() -> void: var p := at_ground(hero_at(int(a[1])) if i % 2 == 0 else _p + Vector3(g.randf_range(-6, 6), 0, g.randf_range(-6, 6))); Vfx.warn(p, 2.2, 0.9, Color("45e0a4")); seq(0.9, func() -> void: _spike(p, d * 0.7)))
		"cage": # кольца самоцветов сжимаются, в каждом свой проход
			busy(5.0); _jaw = 1.0; var c := at_ground(tp); var a0 := g.randf() * TAU; Sfx.at("rumble", c, 6.0)
			for r in 5:
				var rad := 13.5 - 2.6 * r; var gap := a0 + r * 0.75; var n := int(rad * 1.7)
				for i in n:
					var an := i * TAU / n
					if absf(angle_difference(an, gap)) < 0.3 + 1.3 / rad: continue
					var p := at_ground(c + Vector3(cos(an), 0, sin(an)) * rad); seq(0.3 + r * 0.6, func() -> void: Vfx.warn(p, 1.5, 0.95, Color("45e0a4"))); seq(1.25 + r * 0.6, func() -> void: _spike(p, d * 0.75))
		"breath": # каменящий выдох веером, трижды
			var n := 1 + phase; busy(1.0 + n * 0.95); _jaw = 1.0 + n * 0.95
			for i in n: seq(i * 0.95, func() -> void: var c := at_ground(global_position); var q := hero_at(int(a[1])) - c; Sfx.at("inhale", c, 3.0, 1.2); cone(c, atan2(-q.x, -q.z), 0.36, 24.0, 0.85, d * 0.8, Color("45ffb0"), {"slow": 2.0, "fx": "frost", "once": 58}); seq(0.85, func() -> void: Sfx.at("breath", c, 5.0, 1.2)))
		"shards": # самоцветы встают кругами от змея и рвутся наружу
			busy(3.2); _jaw = 2.0; var c := at_ground(global_position); var o := g.randf(); Sfx.at("rumble", c, 6.0, 1.2)
			for r in 6: var n := 7 + r * 4; for i in n: if (i + r) % 3 != 0: var an := (i + o) * TAU / n; var p := at_ground(c + Vector3(cos(an), 0, sin(an)) * (4.0 + r * 3.6)); seq(0.2 + r * 0.3, func() -> void: Vfx.warn(p, 1.5, 0.8, Color("45e0a4"))); seq(1.0 + r * 0.3, func() -> void: _spike(p, d * 0.7))
			seq(2.6, func() -> void: w.wave(c, 30.0, 14.0, d * 0.55, Color("45e0a4")))
		"rain":
			busy(2.6); Sfx.at("roar", global_position, 4.0, 0.9)
			for i in 16: seq(0.3 + i * 0.13, func() -> void: var p := at_ground(hero_at(int(a[1])) if i % 4 == 0 else tp + Vector3(g.randf_range(-13, 13), 0, g.randf_range(-13, 13))); Vfx.warn(p, 2.0, 1.0, Color("45e0a4")); w.foe_shot(p + Vector3(0, 24, 0), Vector3(0, -24, 0), 0.0, Color("45ffb0"), 1.1, {"life": 1.0, "ghost": 1, "trail": "puff"}); seq(1.0, func() -> void: _spike(p, d * 0.7)))
func trail_reset() -> void: for i in trail.size(): trail[i] = global_position - Vector3(0, 0.3 * i, 0)
func _spike(p: Vector3, d: float) -> void:
	Vfx.burst("chip", p, Color("45e0a4"), 1.6); Vfx.burst("frost", p, Color("6fffc0"), 0.8); Vfx.ring(p, 2.0, Color("45e0a4"), 0.3); Sfx.at("shatter", p, -2.0); w.foe_blast(p, 1.9, d, {"tall": 2.0}); var m := MeshInstance3D.new(); m.mesh = Models.mesh_of("p_crystal_b"); m.material_override = w.level.prop_mat; w.add_child(m); m.global_position = p - Vector3(0, 2.0, 0); m.scale = Vector3.ONE * 1.8; var t := m.create_tween(); t.tween_property(m, "global_position:y", p.y, 0.08); t.tween_interval(0.7); t.tween_property(m, "global_position:y", p.y - 3.0, 0.4); t.tween_callback(m.queue_free)
func _look(dt: float) -> void: super._look(dt); rotation.y = 0.0
func _animate(dt: float) -> void:
	_lt += dt; _jaw = maxf(_jaw - dt, 0.0); model.position = Vector3.ZERO
	if not Net.is_host(): hidden = ex == 1
	var h := global_position; if trail[0].distance_to(h) > 6.0: trail_reset()
	var mv := h - trail[0]
	while trail[0].distance_to(h) > 0.3: trail.push_front(trail[0].move_toward(h, 0.3)); trail.pop_back()
	if mv.length() > 0.02: _hd = _hd.slerp(mv.normalized(), clampf(dt * 10.0, 0, 1)).normalized()
	model.global_basis = _bas(_hd); rig.s("jaw", -0.15 - 0.6 * minf(_jaw, 1.0) - 0.08 * sin(_lt * 3.0)); rig.inst("glow_mul", 1.0 + (0.9 + 0.5 * sin(_lt * 5.0)) * (phase - 1) + minf(_jaw, 1.0))
	for i in SEG:
		var d := (i + 1) * GAP * lerpf(1.0, 0.78, float(i) / SEG) - 0.1; var q := d / 0.3; var a := clampi(int(q), 0, trail.size() - 3); var p := trail[a].lerp(trail[a + 1], q - a); var f := trail[maxi(a - 2, 0)] - trail[mini(a + 3, trail.size() - 1)]; var sc := segs[i].scale.x
		segs[i].global_position = p + Vector3(0, sin(_lt * 3.0 - i * 0.6) * 0.1, 0); if f.length() > 0.05: segs[i].global_basis = _bas(f.normalized()).scaled(Vector3.ONE * sc)
	if w.me.ok() and not hidden and w.me.dash_t <= 0.0:
		for i in SEG: if segs[i].global_position.distance_to(w.me.global_position + Vector3(0, 0.8, 0)) < 1.35 * segs[i].scale.x + 0.3: w.me.hurt(dmg() * (0.9 if _act == "charge" else 0.45), segs[i].global_position, {"once": 11, "push": 9.0}); break
		if global_position.distance_to(w.me.global_position + Vector3(0, 0.8, 0)) < 2.0: w.me.hurt(dmg(), global_position, {"once": 12, "push": 13.0})
func _bas(f: Vector3) -> Basis: return Basis.looking_at(f, Vector3.UP if absf(f.y) < 0.97 else Vector3.BACK)
func _dying(dt: float) -> void:
	super._dying(dt); if not gone: for i in SEG: segs[i].global_position.y -= dt * 0.4
func center() -> Vector3: return global_position
func aim_point() -> Vector3: return global_position + _hd * 0.6
