class_name BossGorynych
extends Boss
## Три головы: огонь, гроза, гниль. Каждую можно сбить, тогда змей оседает и открывается.
const HN := ["a", "b", "c"]
const HC := [Color("ff6a1e"), Color("a58bff"), Color("9be24a")]
const HE := ["fire", "storm", "rot"]
var head_hp := [1.0, 1.0, 1.0]
var head_off := [0.0, 0.0, 0.0]
var fly := 0.0
var _fly_to := 0.0
var _act := ""
var _at := 0.0
var _p := Vector3.ZERO
var _br := [0.0, 0.0, 0.0]
var _ba := [0.0, 0.0, 0.0]
var _lunge_h := -1
var _lunge_t := 0.0
var _flap := 0.0
var _tail := 0.0
var _dn := 0.0
var _ph := 0.0
var _down := 0.0
var _fxn: Array[MeshInstance3D] = []
func build() -> void:
	super.build(); for i in 3: part("head_" + HN[i], Vector3(0, 0.1, -0.5), 0.85, 1.3, true)
	part("torso", Vector3(0, 0.3, 0), 2.1, 0.7); part("hips", Vector3(0, 0, 0.6), 1.9, 0.7); for i in 3: part("neck_%s2" % HN[i], Vector3.ZERO, 0.6, 0.8)
	for i in 3:
		var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.25; c.bottom_radius = 2.7; c.height = 15.0; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 20; c.rings = 8; m.mesh = c; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/fx/swirl.gdshader"); sm.set_shader_parameter("noise_tex", Vfx.noise); sm.set_shader_parameter("color", (HC[i] as Color).lightened(0.12)); sm.set_shader_parameter("near_fade", 9.0); sm.set_shader_parameter("color2", HC[i]); sm.set_shader_parameter("glow", 1.35); sm.set_shader_parameter("speed", -3.5); sm.set_shader_parameter("twist", 0.6); sm.set_shader_parameter("tile", Vector2(3, 1.4)); sm.set_shader_parameter("cut", 0.36); m.material_override = sm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false; m.top_level = true; add_child(m); _fxn.append(m)
func alive_heads() -> Array: return [0, 1, 2].filter(func(i: int) -> bool: return float(head_off[i]) <= 0.0)
func on_hurt(d: float, _f: int, p: int) -> void:
	var i := p - 10; if i >= 5: i -= 5
	if i < 0 or i > 2 or float(head_off[i]) > 0.0: return
	head_hp[i] = float(head_hp[i]) - d / (max_hp * 0.13)
	if float(head_hp[i]) <= 0.0: head_hp[i] = 1.0; Net.ev("h_atk", [id, "head", [Vector3.ZERO, 0, i]])
func think(dt: float) -> void:
	_at += dt; fly = lerpf(fly, _fly_to, 1.0 - exp(-dt * 2.2)); air = fly
	if _down > 0.0: vel *= 0.9; speed_now = 0.0; global_position.y = w.level.height(global_position.x, global_position.z) + fly; return
	if _act == "strafe": var q := _p - global_position; q.y = 0; if q.length() > 1.0: global_position += q.normalized() * 20.0 * dt; _face(q, dt, 4.0)
	if atk != "":
		if _act == "": vel *= exp(-dt * 5.0); speed_now = vel.length(); _face(tpos() - global_position, dt, 1.6)
	else:
		var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.25), dt, 8.5); cd -= dt
		if cd <= 0.0:
			var near_l := ["bite", "tail", "breath", "gust"] if l < 9.0 else ["breath", "balls", "fly", "balls"]
			choose(near_l + (["triple", "meteor", "elements"] if phase > 1 else ["stamp"]) + (["inferno", "inferno"] if phase > 2 else []))
	global_position = Vector3(global_position.x, 0, global_position.z).limit_length(w.level.R - 6.0); global_position.y = w.level.height(global_position.x, global_position.z) + fly
func mouth(i: int) -> Vector3: return (j["head_" + HN[i]] as Node3D).global_transform * Vector3(0, 0.0, -1.35)
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2]); var hs := alive_heads()
	match k:
		"head":
			var i := int(a[2]); head_off[i] = 13.0; _down = 3.6; busy(4.0); _fly_to = 0.0; _act = ""; _br = [0.0, 0.0, 0.0]; Vfx.explosion(mouth(i), 3.5, HC[i]); Sfx.at("roar", mouth(i), 5.0, 1.2); Game.ui.hud.word(mouth(i), "Голова сбита!", HC[i]); Game.shake_at(center(), 0.6, 50.0)
		"breath", "triple":
			busy(3.4); var use: Array = hs if k == "triple" else [hs[g.randi() % hs.size()]] if hs.size() > 0 else []; Sfx.at("inhale", center(), 5.0)
			var sgn := 1.0 if g.randf() < 0.5 else -1.0
			for i: int in use: _ba[i] = sgn; _cone(i, 0.95)
			seq(0.95, func() -> void: for i: int in use: _br[i] = 2.1; Sfx.at("breath", center(), 6.0))
		"balls":
			busy(2.4)
			for r in 1 + phase: for i: int in hs: seq(0.55 + r * 0.42 + i * 0.12, _ball.bind(i, int(a[1]), d))
		"bite":
			busy(1.7); if hs.is_empty(): return
			var i: int = hs[g.randi() % hs.size()]; var p := at_ground(tp); Vfx.warn(p, 2.8, 0.75); seq(0.45, func() -> void: _lunge_h = i; _lunge_t = 0.55; _p2 = p); seq(0.75, func() -> void: rock(p, HC[i], 1.2); Sfx.at("slam", p, 3.0); w.foe_blast(p, 2.8, d * 1.1, {"tall": 2.4, "push": 9.0}))
		"tail":
			busy(2.0); var p := at_ground(global_position); Vfx.warn(p, 9.0, 1.0); Sfx.at("creak", p, 3.0, 0.7); seq(0.75, func() -> void: _tail = 0.7; Sfx.at("swing", p, 6.0, 0.5)); seq(1.0, func() -> void: Vfx.ring(p, 10.0, Color("ffb347"), 0.4, 0, 2.4); Vfx.burst("dust", p, Color("8a6a5a"), 3.0); w.foe_blast(p, 9.0, d, {"tall": 1.5, "push": 15.0}); Game.shake_at(p, 0.7, 30.0))
		"stamp": # топает, и по земле бегут три трещины огня
			busy(2.6); var c := at_ground(global_position); var q := tp - c; q.y = 0; var b := atan2(-q.x, -q.z); Sfx.at("roar", center(), 4.0, 1.1)
			for r in 2: seq(r * 0.9, func() -> void: for i in 3: ray(c, b + (i - 1) * 0.36 + (0.18 if r else 0.0), 32.0, 3.6, 1.0, d * 0.85, HC[i]); seq(1.0, func() -> void: Game.shake_at(c, 0.6, 36.0); Sfx.at("slam", c, 5.0, 0.7)))
		"elements": # каждая голова бьёт своей стихией по-своему
			busy(4.2); Sfx.at("roar", center(), 6.0, 0.9); _flap = 1.2; var c := at_ground(global_position)
			if 0 in hs: for i in 8: seq(0.3 + i * 0.4, func() -> void: pound(at_ground(hero_at(int(a[1])) + Vector3(g.randf_range(-3, 3), 0, g.randf_range(-3, 3))), 2.6, 1.0, d * 0.7, "fire", HC[0], {"zone": "foe_fire", "burn": 1.0, "snd": "boom"}))
			if 1 in hs: for i in 3: seq(0.6 + i * 1.1, func() -> void: for q in 4: ray(c, i * 0.4 + q * PI * 0.5, 34.0, 2.6, 0.9, d * 0.7, HC[1]); seq(0.9, func() -> void: Sfx.at("zap", c, 5.0, 0.8)))
			if 2 in hs: for i in 6: seq(0.5 + i * 0.5, func() -> void: pound(at_ground(tp + Vector3(g.randf_range(-13, 13), 0, g.randf_range(-13, 13))), 3.2, 1.1, d * 0.6, "splash", HC[2], {"zone": "foe_rot", "stay": 5.0, "snd": "splash"}))
		"gust":
			busy(2.2); _flap = 2.0; Sfx.at("whirl", center(), 6.0); for i in 12: seq(0.4 + i * 0.12, func() -> void: var q := w.me.global_position - global_position; q.y = 0; if q.length() < 22.0 and w.me.ok(): w.me.velocity += q.normalized() * 5.2; Vfx.burst("dust", at_ground(global_position + fwd().rotated(Vector3.UP, randf_range(-0.8, 0.8)) * randf_range(4, 12)), Color("a8806a"), 1.6))
			seq(1.7, func() -> void: w.wave(at_ground(global_position), 28.0, 14.0, d * 0.6, Color("ff8a4a")))
		"fly":
			busy(6.4); _fly_to = 10.0; Sfx.at("roar", center(), 6.0); _flap = 6.0; var b := Vector3(cos(float(a[2])), 0, sin(float(a[2]))); if Net.is_host(): seq(1.0, func() -> void: _act = "strafe"; _p = at_ground(tp + b * 22.0))
			for pass_ in 2: seq(1.4 + pass_ * 1.9, func() -> void: var c := hero_at(int(a[1])); var dd := (b if pass_ == 0 else b.rotated(Vector3.UP, 1.5)); if Net.is_host(): _p = at_ground(c - dd * 24.0); for i in 9: var p := at_ground(c + dd * (i - 4) * 4.0); w.later(i * 0.07, func() -> void: Vfx.warn(p, 2.9, 1.05)); w.later(1.05 + i * 0.07, func() -> void: Vfx.explosion(p, 3.0, Color("ff6a1e"), i % 2 == 0); Sfx.at("boom", p); w.foe_blast(p, 2.9, d * 0.8, {"burn": 1.0}); if i % 3 == 0: w.add_zone("foe_fire", p, 2.0, 3.0, 0, d * 0.2, 0)))
			seq(5.0, func() -> void: var p := at_ground(hero_at(int(a[1]))); Vfx.warn(p, 6.0, 1.2); if Net.is_host(): _p = p; seq(0.55, func() -> void: _fly_to = 0.0)); seq(6.2, func() -> void: _act = ""; var p := at_ground(global_position); rock(p, Color("ff8a4a"), 2.4); Sfx.at("slam", p, 7.0, 0.7); Game.shake_at(p, 1.0, 40.0); w.foe_blast(p, 6.0, d * 1.2, {"push": 12.0}); w.wave(p, 26.0, 12.0, d * 0.6, Color("ff8a4a")))
		"inferno": # земля горит полосами: перебегайте на то, что уже отгорело
			busy(5.6); Sfx.at("roar", center(), 7.0, 0.7); _flap = 2.0; var c := at_ground(global_position); var b0 := g.randf() * TAU
			for k2 in 3: for i in 7: seq(0.1 + k2 * 1.55, func() -> void: ray(c, b0 + i * TAU / 7.0 + k2 * TAU / 14.0, 36.0, 7.0, 1.25, d * 0.9, HC[k2])); if i == 0: seq(1.35 + k2 * 1.55, func() -> void: Sfx.at("boom", c, 5.0, 0.7 + k2 * 0.1); Game.shake_at(c, 0.7, 50.0))
		"meteor":
			busy(3.0); Sfx.at("roar", center(), 6.0, 0.8)
			for i in 18: seq(0.4 + i * 0.13, func() -> void: var p := at_ground(hero_at(int(a[1])) if i % 4 == 0 else Vector3(g.randf_range(-24, 24), 0, g.randf_range(-24, 24))); Vfx.warn(p, 2.6, 1.1); w.foe_shot(p + Vector3(6, 26, 0), Vector3(-6, -26, 0) / 1.1, 0.0, Color("ff7a26"), 1.5, {"life": 1.1, "ghost": 1, "trail": "fire"}); w.later(1.1, func() -> void: Vfx.explosion(p, 2.8, Color("ff6a1e"), false); Sfx.at("boom", p, -2.0, 1.1); w.foe_blast(p, 2.6, d * 0.8, {"burn": 1.0})))
var _p2 := Vector3.ZERO
func _cone(i: int, t: float) -> void: for q in 3: var an: float = _ba[i] * lerpf(-0.75, 0.75, q * 0.5); Vfx.warn_line(at_ground(global_position), fwd().rotated(Vector3.UP, an), 16.0, 3.2, t, HC[i])
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 7.0); _lt += dt; _ph += speed_now * 0.36 * dt * PI; var a := clampf(speed_now / 4.0, 0.0, 1.0); var q := sin(_ph); _flap = maxf(_flap - dt, 0.0); _tail = maxf(_tail - dt, 0.0); _lunge_t = maxf(_lunge_t - dt, 0.0); _down = maxf(_down - dt, 0.0); var dn := 1.0 if _down > 0.0 else 0.0; var hgt2 := global_position.y - w.level.height(global_position.x, global_position.z); var up := clampf(hgt2 / 3.0, 0.0, 1.0)
	for i in 3: head_off[i] = maxf(float(head_off[i]) - dt, 0.0)
	rig.p("hips", Vector3(0, absf(cos(_ph)) * 0.18 * a - 1.1 * dn, 0)); rig.s("thigh_l", q * 0.5 * a + 0.5 * up); rig.s("thigh_r", -q * 0.5 * a + 0.5 * up); rig.s("shin_l", -maxf(cos(_ph), 0.0) * 0.6 * a - 0.4 * up); rig.s("shin_r", -maxf(-cos(_ph), 0.0) * 0.6 * a - 0.4 * up); rig.s("torso", 0.12 * up - 0.12 * dn + sin(_lt * 1.3) * 0.02, 0, 0); rig.s("arm_l", 0.4 + sin(_lt * 1.7) * 0.1); rig.s("arm_r", 0.4 - sin(_lt * 1.7) * 0.1)
	var f := sin(_lt * (7.5 if up > 0.1 or _flap > 0.0 else 1.4)); var fa := 0.75 if up > 0.1 or _flap > 0.0 else 0.1; rig.s("wing_l", 0, 0.1 - 0.5 * (1.0 - maxf(up, minf(_flap, 1.0))), 0.25 + f * fa, 0.4); rig.s("wing_r", 0, -0.1 + 0.5 * (1.0 - maxf(up, minf(_flap, 1.0))), -0.25 - f * fa, 0.4); rig.s("wtip_l", 0, 0, f * fa * 0.5 - 0.15, 0.4); rig.s("wtip_r", 0, 0, -f * fa * 0.5 + 0.15, 0.4)
	for i in 6: rig.s("tail_%d" % i, 0.04 - 0.05 * dn, sin(_lt * 1.5 - i * 0.6) * 0.12 + sin(_tail / 0.7 * PI) * 0.75)
	var tpl := to_local(w.me.global_position) if Net.count() == 1 else (to_local(target.global_position) if is_instance_valid(target) else Vector3(0, 0, -10)); var ty := clampf(atan2(-tpl.x, -tpl.z), -0.9, 0.9)
	for i in 3:
		var n: String = HN[i]; var side := (i - 1) * 0.16; var off: bool = float(head_off[i]) > 0.0; _br[i] = maxf(float(_br[i]) - dt, 0.0); var br: float = _br[i]; var sweep: float = _ba[i] * lerpf(0.75, -0.75, br / 2.1) if br > 0.0 else 0.0; var lu := sin(_lunge_t / 0.55 * PI) if i == _lunge_h else 0.0
		for s in 5: rig.s("neck_%s%d" % [n, s], (0.05 + sin(_lt * 1.2 + i * 2.0 + s * 0.7) * 0.05 - (0.24 if br > 0.0 else 0.0) * (1.0 if s > 1 else 0.2) - lu * 0.34) if not off else -0.36, (ty * 0.12 + sweep * 0.2 + sin(_lt * 0.9 + i * 1.7 + s * 0.5) * 0.06 if not off else side), 0)
		rig.s("head_" + n, -0.1 if br > 0.0 else (0.05 if not off else -0.3), ty * 0.3, 0); rig.s("jaw_" + n, -0.65 if br > 0.0 or lu > 0.2 else -0.12 - 0.1 * sin(_lt * 2.0 + i))
		var on := br > 0.0 and br < 2.05 and not off; _fxn[i].visible = on
		if on:
			var m := mouth(i); var yy := yaw + sweep; var dir := Vector3(-sin(yy), 0, -cos(yy)); var e := at_ground(global_position + dir * 15.0) + Vector3(0, 0.8, 0); var ax := (e - m).normalized(); var l := m.distance_to(e); _fxn[i].global_transform = Transform3D(Vfx._basis_y(-ax) * Basis.from_scale(Vector3(1, l / 15.0, 1)), m + ax * l * 0.5); _bt[i] = float(_bt[i]) - dt
			if float(_bt[i]) <= 0.0:
				_bt[i] = 0.1; Vfx.burst("fire" if i == 0 else "magic", e, HC[i], 1.4); Vfx.light(m + ax * 5.0, HC[i], 2.0, 12.0, 0.2); var p := w.me.global_position - global_position; p.y = 0; var ln := p.length()
				if w.me.ok() and ln < 16.5 and absf(p.normalized().signed_angle_to(dir, Vector3.UP)) < 0.17 + 0.5 / maxf(ln, 1.0): w.me.hurt(dmg() * 0.75, m, {"once": 20 + i, "burn": 1.0} if i == 0 else {"once": 20 + i, "slow": 1.0})
	rig.inst("glow_mul", 1.0 + 0.7 * (phase - 1) * (0.7 + 0.3 * sin(_lt * 5.0)))
var _bt := [0.0, 0.0, 0.0]
func center() -> Vector3: return (j.torso as Node3D).global_position
func aim_point() -> Vector3: return part_pos(1) if float(head_off[1]) <= 0.0 else center()
func _dying(dt: float) -> void:
	for m in _fxn: m.visible = false
	super._dying(dt); fly = move_toward(fly, 0.0, dt * 14.0); global_position.y = w.level.height(global_position.x, global_position.z) + fly
func _ball(i: int, tid: int, d: float) -> void:
	if float(head_off[i]) > 0.0: return
	var f := mouth(i); var t := hero_at(tid) + Vector3(0, 0.9, 0); Sfx.at("cast_foe", f, 3.0, 0.8); var s := w.foe_shot(f, (t - f).normalized() * 19.0, d * 0.8, HC[i], 1.3, {"blast": 2.6, "homing": 0.7, "trail": "puff", "burn": 1.0} if i == 0 else {"blast": 2.6, "homing": 0.7, "trail": "puff", "slow": 1.0}); s.target = w.heroes.get(tid)
