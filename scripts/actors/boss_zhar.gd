class_name BossZhar
extends Boss
## Жар-птица: кружит над садом, пикирует, мечет перья, метёт лучами, слепит. Приземлилась — бейте.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _h := 3.4                  ## высота полёта
var _hw := 3.4
var _fl := 0.0
var _an := 0.0
var _flap := 0.0
var _dive := 0.0
var _spin := 0.0
var _rest := 0.0
var _beams: Array[MeshInstance3D] = []
const C := Color("ffb03a")
const HOT := Color("ff5a1e")
func build() -> void:
	super.build(); part("torso", Vector3(0, 0.2, 0), 1.25, 1.0); part("head", Vector3(0, 0.15, 0), 0.6, 2.0, true); part("neck", Vector3(0, 0.6, 0), 0.5, 0.9); part("tail", Vector3(0, 0.1, 0.8), 0.8, 0.7); part("wing_l", Vector3(0.9, 0.2, 0), 0.75, 0.6); part("wing_r", Vector3(-0.9, 0.2, 0), 0.75, 0.6)
	for i in 3:
		var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.5; c.bottom_radius = 0.9; c.height = 1.0; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 14; m.mesh = c; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/fx/swirl.gdshader")
		for q: Array in [["noise_tex", Vfx.noise], ["color", Color("fff0b0")], ["color2", HOT], ["glow", 1.6], ["speed", 5.0], ["twist", 0.3], ["tile", Vector2(2, 3)], ["wob", 0.04]]: sm.set_shader_parameter(q[0], q[1])
		m.material_override = sm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false; m.top_level = true; add_child(m); _beams.append(m)
	var l := OmniLight3D.new(); l.light_color = C; l.light_energy = 3.0; l.omni_range = 16.0; l.position.y = 2.5; add_child(l)
func _ground(p: Vector3) -> Vector3: var q := at_ground(p); q.y += _h; return q
func think(dt: float) -> void:
	_at += dt; _h = lerpf(_h, _hw, 1.0 - exp(-dt * 3.0))
	if _act == "swoop":
		var u := clampf(_at / _dur, 0.0, 1.0); var q := _from.lerp(_to, u); q.y = w.level.height(q.x, q.z) + 0.1 + _hw * pow(absf(u * 2.0 - 1.0), 2.0); global_position = q; speed_now = 14.0; if u >= 1.0: _act = ""
		return
	if atk != "":
		vel *= exp(-dt * 4.0); global_position += vel * dt; global_position.y = _ground(global_position).y; speed_now = 2.0; if _spin <= 0.0: _face(tpos() - global_position, dt, 2.4)
		return
	_hw = 1.7 if _rest > 0.0 else 3.0; _rest -= dt; var to := tpos() - global_position; to.y = 0; var l := to.length(); var sd := to.normalized().cross(Vector3.UP); var want := (to.normalized() * clampf((l - 11.0) * 0.4, -1.0, 1.0) + sd * (0.8 if id % 2 else -0.8)).limit_length(1.0) * float(def.speed) * (1.0 if phase == 1 else 1.25)
	vel = vel.lerp(want, 1.0 - exp(-dt * 2.5)); var n := (global_position + vel * dt); n = Vector3(n.x, 0, n.z).limit_length(w.level.R - 9.0); global_position = Vector3(n.x, w.level.height(n.x, n.z) + _h, n.z); speed_now = vel.length(); _face(to, dt, 3.5); cd -= dt
	if cd <= 0.0: choose((["gust", "dive", "plumes"] if l < 8.0 else ["plumes", "plumes", "dive", "seeds"]) + ["brood", "sweep"] + (["blind", "ring", "dive", "sweep"] if phase > 1 else []) + (["sun", "sun", "blind"] if phase > 2 else []))
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var who := int(a[1]); var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"plumes": # перья веером: каждый залп со сдвигом, со второй ступени возвращаются
			var n := 2 + phase; busy(0.9 + n * 0.42); _flap = 1.0 + n * 0.4
			for r in n: seq(0.35 + r * 0.42, func() -> void:
				var f := center(); var b := (lead(who, 0.25) + Vector3(0, 0.8, 0) - f).normalized(); Sfx.at("swing", f, 4.0, 1.2); for i in 7: w.foe_shot(f, b.rotated(Vector3.UP, (i - 3) * 0.17 + (0.085 if r % 2 else 0.0)) * 23.0, d * 0.5, C, 0.8, {"life": 2.4, "burn": 1.0, "trail": "fire"}))
		"dive": # пикирует и оставляет огненный след
			var n := 1 + phase; busy(0.7 + n * 1.35); _dive = 0.6 + n * 1.35
			for i in n: seq(i * 1.35, func() -> void:
				var s := at_ground(global_position); var q := lead(who, 0.45) - s; q.y = 0; var e := at_ground(s + q.normalized() * minf(q.length() + 14.0, 42.0)); Vfx.warn_line(s, q, s.distance_to(e), 5.2, 0.85); Sfx.at("rooster", center(), 5.0, 0.7)
				seq(0.85, func() -> void: _from = s; _to = e; _at = 0.0; _dur = 0.5; if Net.is_host(): _act = "swoop"; yaw = atan2(-q.x, -q.z))
				for r in 9: seq(0.85 + r * 0.055, func() -> void: var p := at_ground(s.lerp(e, r / 8.0)); w.foe_blast(p, 2.8, d * 1.1, {"once": 53, "push": 13.0, "tall": 3.4, "burn": 1.0}); Vfx.burst("fire", p + Vector3(0, 0.5, 0), HOT, 2.0); if r % 2 == 0: w.add_zone("foe_fire", p, 2.0, 5.0, 0, d * 0.25, 0)))
		"gust": # бьёт крыльями: сперва прочь
			busy(2.2); var c := at_ground(global_position); _flap = 1.6; Vfx.warn(c, 8.0, 0.9); seq(0.9, func() -> void: Vfx.ring(c, 9.0, C, 0.45, 0, 2.6); Vfx.burst("fire", c, HOT, 4.0); Sfx.at("swing", c, 7.0, 0.5); w.foe_blast(c, 8.0, d, {"push": 24.0, "tall": 4.0, "burn": 1.0}); w.wave(c, 26.0, 13.0, d * 0.55, C)); if phase > 1: seq(1.1, func() -> void: donut(c, 7.0, 30.0, 1.0, d, HOT))
		"seeds": # семена огня: круги растут от точки к точке
			var n := 5 + 2 * phase; busy(1.2 + n * 0.24); for i in n: seq(0.2 + i * 0.24, func() -> void: pound(at_ground(lead(who, 0.7) if i % 2 == 0 else tp + Vector3(g.randf_range(-9, 9), 0, g.randf_range(-9, 9))), 3.0, 1.0, d * 0.85, "fire", HOT, {"sky": 1, "zone": "foe_fire", "stay": 4.5, "burn": 1.0, "snd": "boom"}))
		"sweep": # лучи метут поле: бегите по кругу впереди них или перепрыгните
			var n := 1 if phase == 1 else (2 if phase == 2 else 3); var c := at_ground(global_position); var q := tp - c; var an0 := atan2(-q.x, -q.z) + 0.9; var sg := 1.0 if g.randf() < 0.5 else -1.0; if sg < 0.0: an0 -= 1.8
			var tm := 3.6; busy(1.2 + tm + 0.6); _spin = 1.2 + tm; for i in n: Vfx.warn_line(c, Vector3(-sin(an0 + i * TAU / n), 0, -cos(an0 + i * TAU / n)), 34.0, 2.2, 1.1, HOT)
			seq(1.1, func() -> void: _sw = {"c": c, "an": an0, "sg": -sg, "t": tm, "n": n, "d": d * 0.9, "v": 0.62 + 0.1 * phase}; Sfx.at("breath", center(), 6.0, 0.8))
		"brood": # роняет огненные яйца: живые бомбы
			busy(1.5); _flap = 0.8; for i in 1 + phase: var p := at_ground(global_position + Vector3(g.randf_range(-7, 7), 0, g.randf_range(-7, 7))); Vfx.warn(p, 1.6, 0.9, C); w.foe_shot(center(), (p - center()) / 0.9, 0.0, HOT, 1.3, {"life": 0.9, "ghost": 1, "trail": "fire"}); seq(0.9, func() -> void: Vfx.explosion(p + Vector3(0, 0.5, 0), 2.0, C, false); w.foe_blast(p, 1.6, d * 0.7, {"burn": 1.0}); if Net.is_host() and w.elist.size() < 22 + 4 * Net.count(): w.spawn("zharnik", p))
		"blind": # ослепительный свет: отвернитесь
			var m := 1 + int(phase > 2); hold(0.6 + m * 1.9)
			for r in m: seq(r * 1.9, func() -> void:
				Game.ui.hud.word(center() + Vector3(0, 3.4, 0), "Отвернитесь!", Color("fff0a0")); Sfx.at("inhale", center(), 6.0, 1.6); Vfx.ring(at_ground(global_position), 40.0, Color("ffe9a0"), 1.5, 1, 0.5); Vfx.light(center(), C, 6.0, 40.0, 1.5)
				seq(1.5, func() -> void: Vfx.flare("p_star", center(), Color("fff6d0"), 9.0, 0.5); Vfx.light(center(), Color("fff0c0"), 16.0, 60.0, 0.5); Sfx.at("zap", center(), 6.0, 0.5); var v := center() - w.me.eye(); if w.me.ok() and w.me.look().dot(v.normalized()) > 0.45 and w.sees(w.me.eye(), center()): w.me.hurt(d * 1.25, global_position, {"slow": 2.5, "burn": 1.0}); Vfx.flare("p_star", w.me.eye() + w.me.look() * 1.5, Color("fff6d0"), 6.0, 0.7)))
		"ring": # огненные кольца, прыгайте
			var n := 2 + phase; busy(0.8 + n * 0.62); var c := at_ground(global_position); _flap = 0.6 + n * 0.6; for i in n: seq(0.5 + i * 0.62, func() -> void: w.wave(c, 34.0, 13.5, d * 0.6, HOT); Sfx.at("ignite", c, 4.0, 0.8); if i == n - 1: for z in 12: var b := z * TAU / 12.0; w.foe_shot(c + Vector3(0, 1.0, 0), Vector3(cos(b), 0, sin(b)) * 12.0, d * 0.5, C, 0.8, {"life": 3.0, "burn": 1.0}))
		"sun": # малое солнце: горит всё, кроме тени трёх древ
			hold(4.9); _hw = 7.0; _flap = 4.6; Game.ui.hud.word(center() + Vector3(0, 3.4, 0), "Прячьтесь в тень!", Color("7dff9a")); seq(4.6, func() -> void: _hw = 1.7; _rest = 3.5); for r in 2: seq(r * 2.4, func() -> void: flood(isles(g), 3.5, 2.2, d * 1.4, HOT))
var _sw := {}
func _look(dt: float) -> void:
	super._look(dt)
	if _sw.is_empty(): return
	_sw.t -= dt; _sw.an += float(_sw.sg) * float(_sw.v) * dt; var c: Vector3 = _sw.c; var top := center()
	for i in _beams.size():
		var on: bool = i < int(_sw.n) and _sw.t > 0.0 and not dead; _beams[i].visible = on; if not on: continue
		var an := float(_sw.an) + i * TAU / int(_sw.n); var dir := Vector3(-sin(an), 0, -cos(an)); var e := at_ground(c + dir * 34.0) + Vector3(0, 0.5, 0); var s := c + Vector3(0, 0.6, 0) + dir * 1.2; var q := e - s; _beams[i].global_transform = Transform3D(Basis.looking_at(q.normalized()) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3(1.0, q.length(), 1.0)), (s + e) * 0.5)
		if randf() < dt * 14.0: Vfx.burst("fire", at_ground(c + dir * randf_range(3, 33)) + Vector3(0, 0.4, 0), HOT, 1.4)
		var m := w.me.global_position - c; m.y = 0.0; var al := m.dot(dir); if w.me.ok() and al > 0.8 and al < 34.0 and absf(m.cross(dir).y) < 1.15 and w.me.global_position.y < w.level.height(w.me.global_position.x, w.me.global_position.z) + 1.25: w.me.hurt(float(_sw.d), c, {"once": 57, "burn": 1.0, "push": 5.0})
	if _sw.t <= 0.0 or dead: _sw = {}; for b in _beams: b.visible = false
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 12.0)
	_flap = maxf(_flap - dt, 0.0); _dive = maxf(_dive - dt, 0.0); _spin = maxf(_spin - dt, 0.0); _an += dt * (5.0 + 5.0 * minf(_flap, 1.0)); rig.t += dt; var s := sin(_an); var amp := 0.42 + 0.35 * minf(_flap, 1.0); var fold := 0.0; if _act == "swoop": fold = 1.0; amp = 0.08
	rig.p("hips", Vector3(0, -0.22 * s * amp, 0)); rig.s("hips", -0.35 * fold + 0.12 * sin(_an * 0.3), 0.0, clampf(-vel.dot(global_transform.basis.x) * 0.04, -0.4, 0.4)); rig.s("torso", 0.0); rig.s("neck", 0.1 * sin(_an * 0.5) - 0.5 * fold, 0.12 * sin(_an * 0.21)); rig.s("head", 0.1 * sin(_an * 0.5 + 1.0) + 0.3 * fold, 0.2 * sin(_an * 0.17)); rig.s("jaw", -0.5 * maxf(minf(_spin, 0.4) * 2.0, 0.0)); rig.s("tail", 0.18 * sin(_an * 0.5 + 2.0) + 0.3 * fold, 0.15 * sin(_an * 0.3)); rig.s("tail2", 0.2 * sin(_an * 0.5 + 1.0), 0.2 * sin(_an * 0.3 - 0.8))
	for q: Array in [["l", 1.0], ["r", -1.0]]: rig.s("wing_" + q[0], 0.15 * cos(_an), float(q[1]) * -0.9 * fold, float(q[1]) * (s * amp + 0.12)); rig.s("tip_" + q[0], 0.0, float(q[1]) * -0.9 * fold, float(q[1]) * sin(_an - 0.9) * amp); rig.s("leg_" + q[0], -0.7 - 0.4 * fold); rig.s("foot_" + q[0], 0.4)
