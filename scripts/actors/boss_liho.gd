class_name BossLiho
extends Boss
## Лихо Одноглазое: слепит взглядом, гребёт длинными руками, скачет на одной ноге, вешает беду на спину.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _ph := 0.0
var _gz := 0.0                 ## глаз раскрыт
var _ga := 0.0                 ## куда смотрит луч
var _slam := 0.0
var _hand := 0                 ## 0 обе, -1 левая, 1 правая
var _sweep := 0.0
var _pull := 0.0
var _beam: MeshInstance3D
const C := Color("ffd94a")
func build() -> void:
	super.build(); part("torso", Vector3(0, 1.0, 0), 1.05, 1.0); part("head", Vector3(0, 0.45, -0.4), 0.8, 2.2, true); part("hips", Vector3(0, -0.1, 0), 0.7, 0.8); part("fore_l", Vector3(0, -0.9, 0), 0.4, 0.6); part("fore_r", Vector3(0, -0.9, 0), 0.4, 0.6); part("shin_l", Vector3(0, -0.6, 0), 0.4, 0.7); part("shin_r", Vector3(0, -0.6, 0), 0.4, 0.7)
	_beam = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.3; c.bottom_radius = 1.7; c.height = 1.0; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 18; c.rings = 6; _beam.mesh = c; var m := ShaderMaterial.new(); m.shader = load("res://shaders/fx/swirl.gdshader")
	for q: Array in [["noise_tex", Vfx.noise], ["color", Color("fff2b0")], ["color2", C], ["glow", 1.1], ["speed", 3.0], ["twist", 0.6], ["tile", Vector2(2, 2)], ["wob", 0.05]]: m.set_shader_parameter(q[0], q[1])
	_beam.material_override = m; _beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _beam.visible = false; _beam.top_level = true; add_child(_beam)
func think(dt: float) -> void:
	_at += dt
	if _act == "leap":
		var u := clampf(_at / _dur, 0.0, 1.0); global_position = _from.lerp(_to, u) + Vector3(0, sin(u * PI) * 5.5, 0); speed_now = 0.0
		if u >= 1.0: _act = ""; global_position = at_ground(_to)
		return
	if atk != "":
		vel *= exp(-dt * 6.0); speed_now = vel.length()
		if _gz <= 0.0 and _sweep <= 0.0: _face(tpos() - global_position, dt, 1.6)
		return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.3), dt, 5.0); cd -= dt
	if cd <= 0.0: choose((["slam", "slam", "sweep", "hops"] if l < 8.0 else ["gaze", "stones", "hops", "mark"]) + (["mark", "wail"] if phase > 1 else []) + (["gaze", "millstone", "millstone"] if phase > 2 else []))
func eye_pos() -> Vector3: return (j.head as Node3D).global_transform * Vector3(0, 0.47, -0.9)
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"gaze": # глаз открыт: луч метёт землю, зато по глазу бить больнее
			var c := at_ground(global_position); var q := tp - c; var b := atan2(-q.x, -q.z); var sg := 1.0 if g.randf() < 0.5 else -1.0; var n := 13 + 4 * phase; busy(1.6 + n * 0.15 + 0.6); _gz = 1.0 + n * 0.15 + 0.5; _ga = b - sg * 0.85; Sfx.at("curse", eye_pos(), 6.0, 1.4)
			for i in n: seq(0.3 + i * 0.15, func() -> void: var an := b - sg * 0.85 + sg * i * 0.13; ray(c, an, 38.0, 3.2, 0.7, d * 0.85, C); seq(0.62, func() -> void: _ga = an; _beam.visible = true; if i % 3 == 0: Sfx.at("zap", eye_pos(), -2.0, 0.6)))
			seq(1.05 + n * 0.15, func() -> void: _beam.visible = false)
		"slam":
			var n := 1 + phase; busy(0.9 + n * 0.85)
			for i in n: seq(i * 0.85, func() -> void: _hand = [-1, 1, 0, 0][i % 4] if i < n - 1 else 0; _slam = 1.0; var p := at_ground(global_position + (hero_at(int(a[1])) - global_position).limit_length(6.5)); var r := 3.4 if _hand != 0 else 4.8; Vfx.warn(p, r, 0.75); seq(0.75, func() -> void: rock(p, Color("a8c0a0"), r * 0.42); Sfx.at("slam", p, 5.0, 0.85); Game.shake_at(p, 0.6, 30.0); w.foe_blast(p, r, d, {"tall": 2.2, "push": 9.0}); if r > 4.0: w.wave(p, 25.0, 12.0, d * 0.6, Color("a8d0a0"))))
		"sweep": # подсекает низко: можно перепрыгнуть
			busy(2.0); var c := at_ground(global_position); var q := tp - c; var an := atan2(-q.x, -q.z); if Net.is_host(): yaw = an
			cone(c, an, 1.25, 9.5, 0.9, d * 1.05, Color("a8c0a0"), {"push": 15.0, "tall": 1.2, "fx": "dust", "once": 54}); seq(0.7, func() -> void: _sweep = 0.5; Sfx.at("swing", center(), 6.0, 0.45)); if phase > 1: seq(0.75, func() -> void: cone(c, an, 1.25, 9.5, 0.75, d * 1.05, Color("a8c0a0"), {"push": 15.0, "tall": 1.2, "fx": "dust", "once": 54}); seq(0.55, func() -> void: _sweep = 0.5))
		"hops":
			var n := 2 + phase; busy(0.7 + n * 1.0)
			for i in n: seq(i * 1.0, func() -> void:
				var p := at_ground(global_position + (hero_at(int(a[1])) - global_position).limit_length(13.0)); Vfx.warn(p, 4.0, 0.95); seq(0.15, func() -> void: _from = global_position; _to = p; _at = 0.0; _dur = 0.8; if Net.is_host(): _act = "leap")
				seq(0.95, func() -> void: rock(p, Color("a8c0a0"), 1.6); Sfx.at("slam", p, 5.0, 0.95); Game.shake_at(p, 0.6, 30.0); w.foe_blast(p, 4.0, d, {"tall": 2.0, "push": 9.0}); w.wave(p, 18.0, 11.0, d * 0.5, Color("a8d0a0"))))
		"stones":
			busy(2.2); _slam = 1.0; _hand = 0
			for i in 5 + 3 * phase: seq(0.5 + i * 0.14, func() -> void:
				var p := at_ground(hero_at(int(a[1])) if i % 3 == 0 else tp + Vector3(g.randf_range(-10, 10), 0, g.randf_range(-10, 10))); var f := center() + Vector3(0, 2.2, 0); var t := 1.2; var v := (p - f) / t; v.y += 0.5 * 20.0 * t; Vfx.warn(p, 2.7, t); if i % 2 == 0: Sfx.at("swing", f, 0.0, 0.7)
				var s := w.foe_shot(f, v, 0.0, Color("b8c4cf"), 1.8, {"grav": 20.0, "life": t, "ghost": 1, "trail": "puff"}); s.on_end = func(_q: Vector3) -> void: rock(p, Color("b8c4cf"), 1.1); Sfx.at("slam", p, -3.0, 1.2); w.foe_blast(p, 2.7, d * 0.85, {"push": 6.0}))
		"mark": # беда ходит за каждым по пятам: не стойте
			busy(2.0); _gz = 1.0; Sfx.at("curse", eye_pos(), 5.0, 0.8); Game.ui.banner("", "Лихо привязалось: бегите, не останавливайтесь"); var n := 5 + 2 * phase
			for i in n: seq(0.4 + i * 0.5, func() -> void: for h: Hero in w.heroes.values(): if h.ok(): pound(at_ground(h.global_position), 2.6, 0.85, d * 0.8, "magic", C, {"zone": "foe_rot", "stay": 2.0 + phase, "snd": "curse"} if phase > 1 else {"snd": "curse"}))
		"wail": # тянет к себе, потом бьёт обеими руками
			busy(3.6); _pull = 2.2; Sfx.at("roar", center(), 7.0, 1.5); var p := at_ground(global_position); Vfx.warn(p, 7.5, 2.5)
			for i in 18: seq(0.25 + i * 0.12, func() -> void: var q := global_position - w.me.global_position; q.y = 0; if w.me.ok() and q.length() < 34.0 and q.length() > 3.0: w.me.velocity += q.normalized() * 3.1; if i % 3 == 0: Vfx.ring(p, 20.0 - i, Color("a8d0a0"), 0.4))
			seq(1.8, func() -> void: _slam = 1.0; _hand = 0); seq(2.5, func() -> void: rock(p, Color("a8c0a0"), 3.0); Sfx.at("slam", p, 8.0, 0.6); Game.shake_at(p, 1.0, 40.0); w.foe_blast(p, 7.5, d * 1.5, {"push": 14.0, "tall": 3.0}); w.wave(p, 30.0, 13.0, d * 0.6, Color("a8d0a0")))
		"millstone": # жернова: каменные круги катятся веером и возвращаются
			busy(4.6); var c := at_ground(global_position); var b0 := g.randf() * TAU; Sfx.at("rumble", c, 6.0)
			for r in 3: seq(0.1 + r * 1.35, func() -> void: _slam = 1.0; _hand = 0; seq(0.7, func() -> void: w.wave(c, 34.0, 11.0, d * 0.6, Color("b8c4cf"))); for i in 5: ray(c, b0 + i * TAU / 5.0 + r * 0.42, 36.0, 4.4, 1.1, d * 0.85, Color("b8c4cf")))
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 11.0); _lt += dt; _ph += speed_now * 0.36 * dt * PI; _gz = maxf(_gz - dt, 0.0); _slam = maxf(_slam - dt * 1.25, 0.0); _sweep = maxf(_sweep - dt, 0.0); _pull = maxf(_pull - dt, 0.0); var a := clampf(speed_now / 4.0, 0.0, 1.0); var q := sin(_ph); var up := global_position.y - w.level.height(global_position.x, global_position.z) > 0.6
	var ra := clampf((_slam - 0.2) * 2.5, 0.0, 1.0) if _slam > 0.0 else 0.0; var hit := clampf((0.25 - _slam) * 8.0, 0.0, 1.0) * (1.0 if _slam > 0.0 else 0.0); var sw := sin(clampf(_sweep / 0.5, 0.0, 1.0) * PI); var gz := minf(_gz * 3.0, 1.0); var pl := minf(_pull * 3.0, 1.0)
	gait(_ph, a, 0.45 if up else 0.25 * hit, 0.55); if up: rig.s("thigh_r", 1.2); rig.s("shin_r", -1.6)
	rig.p("hips", Vector3(0, absf(cos(_ph)) * 0.2 * a - 0.5 * hit + sin(_lt * 1.4) * 0.05, 0)); rig.s("torso", -0.16 - 0.1 * a + 0.28 * ra - 0.75 * hit - 0.3 * sw + 0.2 * pl, 1.3 * sw - 0.5 * float(_hand) * ra, sin(_lt * 1.1) * 0.03); rig.s("head", 0.12 - 0.2 * ra + 0.3 * hit + 0.15 * gz, sin(_lt * 0.6) * 0.2 * (1.0 - gz)); rig.s("lid", 1.15 * maxf(gz, 0.35 if fmod(_lt, 5.0) > 0.18 else 0.0)); rig.s("jaw", -0.1 - 0.5 * maxf(pl, ra) - 0.05 * sin(_lt * 2.0))
	var l1 := 1.0 if _hand <= 0 else 0.15; var r1 := 1.0 if _hand >= 0 else 0.15
	rig.s("arm_l", 0.25 + q * 0.45 * a + (2.7 * ra + 0.9 * hit) * l1 + 1.4 * pl + 0.9 * sw, 0, -0.18 - 0.5 * pl - 0.7 * sw); rig.s("arm_r", 0.25 - q * 0.45 * a + (2.7 * ra + 0.9 * hit) * r1 + 1.4 * pl + 0.9 * sw, 0, 0.18 + 0.5 * pl + 0.7 * sw); rig.s("fore_l", 0.45 + 0.35 * ra * l1 - 0.3 * hit); rig.s("fore_r", 0.45 + 0.35 * ra * r1 - 0.3 * hit); rig.s("hand_l", 0.2 + sin(_lt * 2.0) * 0.1); rig.s("hand_r", 0.2 + sin(_lt * 2.0 + 1.0) * 0.1); rig.s("cape", 0.1 + 0.3 * a + sin(_lt * 1.8) * 0.05); rig.s("cape2", 0.1 + 0.25 * a + sin(_lt * 1.8 - 0.8) * 0.08)
	if parts.size() > 1: parts[1].mul = 3.8 if _gz > 0.0 else 2.0
	if _beam.visible:
		var m := eye_pos(); var e := at_ground(global_position + Vector3(-sin(_ga), 0, -cos(_ga)) * 26.0) + Vector3(0, 0.6, 0); var ax := (e - m).normalized(); var l := m.distance_to(e); _beam.global_transform = Transform3D(Vfx._basis_y(-ax) * Basis.from_scale(Vector3(1, l, 1)), m + ax * l * 0.5); if _gz <= 0.0: _beam.visible = false
	rig.inst("glow_mul", 1.0 + 2.0 * gz + 0.4 * (phase - 1))
func _dying(dt: float) -> void: _beam.visible = false; super._dying(dt)
