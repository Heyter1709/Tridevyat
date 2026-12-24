class_name BossViy
extends Boss
## Вий: пока веки опущены, бьёт землёй и железом. Когда их поднимут, прячьтесь за надгробия.
var _ph := 0.0
var _fist := 0.0
var _hand := 0
var _lift := 0.0               ## веки ползут вверх
var _open := 0.0               ## глаза открыты
var _call := 0.0
var _slabs: Array = []         ## [узел, место]
var _lit: OmniLight3D
var _spin := 0.0
const C := Color("ff4a2e")
func build() -> void:
	super.build(); part("torso", Vector3(0, 1.1, 0), 1.7, 0.85); part("head", Vector3(0, 0.25, -0.1), 1.05, 1.1); part("lid_l", Vector3(0, -0.25, 0.15), 0.5, 1.0, true); part("lid_r", Vector3(0, -0.25, 0.15), 0.5, 1.0, true); part("hips", Vector3.ZERO, 1.1, 0.8); part("fore_l", Vector3(0, -0.7, 0), 0.65, 0.65); part("fore_r", Vector3(0, -0.7, 0), 0.65, 0.65)
	_lit = OmniLight3D.new(); _lit.light_color = C; _lit.light_energy = 0.0; _lit.omni_range = 26.0; (j.head as Node3D).add_child(_lit); _lit.position = Vector3(0, 0.3, -2.0)
func eye_pos() -> Vector3: return (j.head as Node3D).global_transform * Vector3(0, 0.25, -1.0)
func think(dt: float) -> void:
	if atk != "": vel *= exp(-dt * 6.0); speed_now = vel.length(); if _lift <= 0.0 and _open <= 0.0: _face(tpos() - global_position, dt, 1.5)
	if atk != "": return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.35), dt, 6.0); cd -= dt
	if cd <= 0.0: choose((["fists", "fists", "iron", "roots"] if l < 9.0 else ["hands", "roots", "quake", "iron"]) + ["lids"] + (["lids", "graves"] if phase > 1 else []) + (["look", "look"] if phase > 2 else []))
func covered(p: Vector3) -> bool:
	var a := Vector2(global_position.x, global_position.z); var b := Vector2(p.x, p.z)
	for q: Array in _slabs: var c := Vector2(q[1].x, q[1].z); if Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < 1.25 and a.distance_to(c) < a.distance_to(b): return true
	return false
## Где укрыться от взгляда: за ближайшим надгробием.
func refuge(p: Vector3) -> Vector3:
	var best := Vector3.INF; var bd := 1e9
	for q: Array in _slabs: var o: Vector3 = q[1] - global_position; o.y = 0; var s := at_ground(q[1] + o.normalized() * 1.9); var dd := s.distance_to(p); if dd < bd: bd = dd; best = s
	return best
func _slab(p: Vector3, face: Vector3) -> void:
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2.2, 4.0, 0.8); cs.shape = bx; cs.position.y = 2.0; b.add_child(cs); var m := Models.inst("boss_slab"); b.add_child(m); w.add_child(b); var q := face - p; b.global_position = p - Vector3(0, 4.6, 0); b.rotation.y = atan2(-q.x, -q.z); _slabs.append([b, p])
	var t := b.create_tween(); t.tween_property(b, "global_position:y", p.y, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Vfx.burst("dust", p, Color("6a5a58"), 2.4); Sfx.at("rumble", p, 0.0, 1.2)
func _drop_slabs() -> void:
	for q: Array in _slabs: var b: Node3D = q[0]; if is_instance_valid(b): var t := b.create_tween(); t.tween_property(b, "global_position:y", b.global_position.y - 5.0, 0.7); t.tween_callback(b.queue_free)
	_slabs.clear()
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"lids":
			busy(9.2); _drop_slabs(); _lift = 4.2; Game.ui.banner("«Поднимите мне веки!»", "Прячьтесь за надгробия от его взгляда"); Sfx.at("roar", eye_pos(), 8.0, 0.55); Sfx.at("bigbell", eye_pos(), 6.0, 0.5); var c := at_ground(global_position); var n := 4 + (1 if Net.count() > 2 else 0); var b := g.randf() * TAU
			for i in n: seq(0.7 + i * 0.12, func() -> void: var an := b + i * TAU / n + g.randf_range(-0.2, 0.2); _slab(at_ground(c + Vector3(cos(an), 0, sin(an)) * g.randf_range(9.5, 14.0)), c))
			for i in 4: seq(0.6 + i * 0.9, func() -> void: Vfx.ring(c, 40.0 - i * 6.0, C, 0.8, 0, 1.0); Sfx.at("creak", eye_pos(), 5.0, 0.5 + i * 0.1))
			seq(4.2, func() -> void: _open = 4.6; Sfx.at("curse", eye_pos(), 9.0, 0.5); Game.shake_at(c, 1.0, 80.0); Vfx.explosion(eye_pos(), 4.0, C, false))
			for i in 8: seq(4.25 + i * 0.2, func() -> void: Vfx.ring(c, 48.0, C, 0.5, 0, 2.0); if w.me.ok() and not covered(w.me.global_position): w.me.hurt(d * 1.15, eye_pos(), {"once": 57}); Vfx.burst("magic", w.me.global_position + Vector3(0, 1.0, 0), C, 1.4))
			seq(6.4, _drop_slabs); seq(6.0, func() -> void: Game.ui.banner("", "Глаза открыты: бейте в них"))
		"fists":
			var n := 1 + phase; busy(0.9 + n * 0.8)
			for i in n: seq(i * 0.8, func() -> void: _hand = (1 if i % 2 else -1) if i < n - 1 else 0; _fist = 1.0; var p := at_ground(global_position + (hero_at(int(a[1])) - global_position).limit_length(6.5)); var r := 3.8 if _hand != 0 else 5.4; Vfx.warn(p, r, 0.72); seq(0.72, func() -> void: rock(p, Color("8a6a5a"), r * 0.45); Vfx.burst("chip", p, Color("5a616b"), 2.0); Sfx.at("slam", p, 7.0, 0.65); Game.shake_at(p, 0.8, 36.0); w.foe_blast(p, r, d * 1.05, {"tall": 2.4, "push": 11.0}); if r > 5.0: w.wave(p, 28.0, 12.0, d * 0.6, C)))
		"hands": # мёртвые руки идут полосой к герою
			busy(2.4); _fist = 1.0; _hand = 0; var f0 := at_ground(global_position); var q := tp - f0; q.y = 0; var dr := q.normalized(); var n := 3 if phase == 1 else 5
			for r in n: for i in 10: var p := at_ground(f0 + dr.rotated(Vector3.UP, (r - (n - 1) * 0.5) * 0.32) * (3.5 + i * 3.0)); seq(0.35 + i * 0.09, func() -> void: Vfx.warn(p, 1.5, 0.75)); seq(1.1 + i * 0.09, func() -> void: _grab(p, d * 0.75))
		"roots": # кольцо рук вокруг каждого героя, выход один
			busy(2.6); _call = 1.6; Sfx.at("rumble", center(), 6.0, 0.7)
			for r in phase: for h: Hero in w.heroes.values(): if h.ok(): seq(r * 1.0, func() -> void:
				if not is_instance_valid(h): return
				var c := at_ground(h.global_position); var gp := g.randf() * TAU; Vfx.warn(c, 1.7, 1.35); seq(1.35, func() -> void: _grab(c, d))
				for i in 10: var an := i * TAU / 10.0; if absf(angle_difference(an, gp)) > 0.5: var p := at_ground(c + Vector3(cos(an), 0, sin(an)) * 4.2); Vfx.warn(p, 1.5, 0.8); seq(0.8, func() -> void: _grab(p, d * 0.7)))
		"quake":
			busy(3.0); var n := 2 + phase
			for i in n: seq(0.3 + i * 0.7, func() -> void: _fist = 0.75; _hand = 0; seq(0.5, func() -> void: var p := at_ground(global_position); w.wave(p, 38.0, 12.0 + (i % 2) * 5.0, d * 0.65, C); Sfx.at("slam", p, 6.0, 0.55 + i * 0.06); Game.shake_at(p, 0.7, 50.0); rock(at_ground(global_position + fwd() * 3.0), C, 1.5)))
		"iron": # железные гвозди сыплются сверху
			busy(2.6); _call = 1.8
			for i in 10 + 5 * phase: seq(0.3 + i * 0.12, func() -> void: pound(at_ground(hero_at(int(a[1])) if i % 3 == 0 else tp + Vector3(g.randf_range(-12, 12), 0, g.randf_range(-12, 12))), 2.0, 1.0, d * 0.75, "spark", Color("a9b4bf"), {"sky": 1, "snd": "clang"}))
		"graves":
			busy(2.0); _call = 1.6; Sfx.at("bigbell", center(), 5.0, 0.6); if Net.is_host(): seq(0.7, func() -> void: adds(4 + phase + Net.count()))
		"look": # два красных луча идут по кругу
			busy(7.2); _open = 6.6; _lift = 0.0; var c := at_ground(global_position); var b0 := g.randf() * TAU; var sg := 1.0 if g.randf() < 0.5 else -1.0; Sfx.at("curse", eye_pos(), 8.0, 0.6)
			for i in 20: for q in 3: seq(0.3 + i * 0.3, func() -> void: ray(c, b0 + sg * i * 0.19 + q * TAU / 3.0, 40.0, 3.8, 0.85, d * 0.8, C))
			for i in 3: seq(1.6 + i * 1.7, func() -> void: w.wave(c, 40.0, 13.0, d * 0.5, C))
func _grab(p: Vector3, d: float) -> void:
	Vfx.burst("dust", p, Color("6a5a58"), 1.4); Vfx.burst("rise", p, Color("7dffa0"), 0.7); Sfx.at("root", p, -4.0, 0.8); w.foe_blast(p, 1.6, d, {"tall": 2.4, "slow": 1.6}); var m := MeshInstance3D.new(); m.mesh = Models.mesh_of("p_hand"); m.material_override = w.level.prop_mat; w.add_child(m); var s := randf_range(0.5, 0.75); m.global_position = p - Vector3(0, 3.4 * s, 0); m.scale = Vector3.ONE * s; m.rotation.y = randf() * TAU; var t := m.create_tween(); t.tween_property(m, "global_position:y", p.y, 0.09); t.tween_interval(0.6); t.tween_property(m, "global_position:y", p.y - 3.6 * s, 0.4); t.tween_callback(m.queue_free)
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 10.0); _lt += dt; _ph += speed_now * 0.42 * dt * PI; _fist = maxf(_fist - dt * 1.3, 0.0); _lift = maxf(_lift - dt, 0.0); _open = maxf(_open - dt, 0.0); _call = maxf(_call - dt, 0.0); var a := clampf(speed_now / 3.2, 0.0, 1.0); var q := sin(_ph)
	var ra := clampf((_fist - 0.2) * 2.6, 0.0, 1.0) if _fist > 0.0 else 0.0; var hit := clampf((0.25 - _fist) * 8.0, 0.0, 1.0) * (1.0 if _fist > 0.0 else 0.0); var op := minf(_open * 3.0, 1.0); var li := clampf(1.0 - _lift / 4.2, 0.0, 1.0) * 0.4 if _lift > 0.0 else 0.0; var ca := minf(_call * 3.0, 1.0); var l1 := 1.0 if _hand <= 0 else 0.1; var r1 := 1.0 if _hand >= 0 else 0.1
	gait(_ph, a, 0.3 * hit + 0.1, 0.45); rig.p("hips", Vector3(0, absf(cos(_ph)) * 0.16 * a - 0.35 * hit + sin(_lt * 1.2) * 0.04, 0)); rig.s("torso", -0.06 * a + 0.24 * ra - 0.55 * hit + 0.12 * ca + 0.1 * op, -0.45 * float(_hand) * ra, q * 0.09 * a); rig.s("head", 0.06 - 0.14 * op + 0.3 * hit - 0.1 * ra + sin(_lt * 1.1) * 0.02, sin(_lt * 0.5) * 0.12 * (1.0 - op) + (sin(_lt * 1.4) * 0.35 if last == "look" and op > 0.0 else 0.0)); rig.s("jaw", -0.08 - 0.3 * maxf(op, ca) - 0.06 * sin(_lt * 2.0))
	var ld := li + 2.35 * op + 0.06 * sin(_lt * 1.5) * (1.0 - op) + 0.12 * a * q; rig.s("lid_l", ld); rig.s("lid_r", ld + 0.05 * sin(_lt * 1.2)); rig.s("crown", 0, sin(_lt * 0.6) * 0.04)
	rig.s("arm_l", 0.12 + q * 0.4 * a + (2.6 * ra + 0.7 * hit) * l1 + 1.3 * ca, 0, -0.12 - 0.5 * ca - 0.4 * op); rig.s("arm_r", 0.12 - q * 0.4 * a + (2.6 * ra + 0.7 * hit) * r1 + 1.3 * ca, 0, 0.12 + 0.5 * ca + 0.4 * op); rig.s("fore_l", 0.35 + 0.4 * ra * l1 + 0.5 * ca); rig.s("fore_r", 0.35 + 0.4 * ra * r1 + 0.5 * ca)
	_lit.light_energy = lerpf(_lit.light_energy, 9.0 * op, minf(dt * 8.0, 1.0)); rig.inst("glow_mul", 1.0 + 3.0 * op + 0.4 * (phase - 1)); if parts.size() > 3: parts[2].mul = 4.0 if op > 0.4 else 0.9; parts[3].mul = parts[2].mul
func part_pos(i: int) -> Vector3:
	if i in [2, 3] and _open > 0.0: return (j.head as Node3D).global_transform * Vector3(-0.42 if i == 2 else 0.42, 0.25, -0.85)
	return super.part_pos(i)
func aim_point() -> Vector3: return part_pos(2) if _open > 0.3 else part_pos(0)
func hud_note() -> String: return "ПРЯЧЬТЕСЬ ЗА НАДГРОБИЕ" if _lift > 0.0 else ("Глаза открыты: бейте в них" if _open > 0.0 else "")
func die(dir: Vector3) -> void: _drop_slabs(); super.die(dir)
