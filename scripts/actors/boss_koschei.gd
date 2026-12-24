class_name BossKoschei
extends Boss
## Кощей: пока целы яйца, бить его без толку. Дважды прячет смерть.
var eggs: Array = []
var sets := 0
var _combo := 0.0
var _arm := 0.0
var _cast := 0.0
var _dome: MeshInstance3D
var _ph := 0.0
var _lung := Vector3.ZERO
var _st := 0.0
var _float := 0.0
func build() -> void:
	super.build(); part("torso", Vector3(0, 0.45, 0), 0.95, 1.0); part("head", Vector3(0, 0.3, 0), 0.52, 2.1, true); part("hips", Vector3.ZERO, 0.75, 0.9); part("shin_l", Vector3.ZERO, 0.42, 0.7); part("shin_r", Vector3.ZERO, 0.42, 0.7)
	_dome = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 2.9; s.height = 5.8; _dome.mesh = s; var m := ShaderMaterial.new(); m.shader = load("res://shaders/fx/dome.gdshader"); m.set_shader_parameter("noise_tex", Vfx.noise); m.set_shader_parameter("color", Color("b26bff")); _dome.material_override = m; _dome.position.y = 2.2; _dome.visible = false; _dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_dome)
func think(dt: float) -> void:
	_st = maxf(_st - dt, 0.0)
	if sets < 2 and hp < max_hp * ([0.68, 0.36][sets] as float) and not immune: sets += 1; immune = true; _eggs(); Net.ev("h_atk", [id, "hide", [Vector3.ZERO, 0, sets]]); return
	if immune:
		eggs = eggs.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not (e as Enemy).dead)
		if eggs.is_empty(): immune = false; Net.ev("h_atk", [id, "open", [Vector3.ZERO, 0, 0]]); return
		walk_to(w.level.at(Vector2.ZERO), 6.0, dt, 0.6); cd -= dt; if cd <= 0.0 and atk == "": choose(["skulls", "spikes", "needles", "wave"]); return
		return
	if _st > 0.0: vel = Vector3.ZERO; speed_now = 0.0; return
	if _lung.length() > 0.5: global_position += _lung * dt; _lung *= exp(-dt * 5.0); global_position = Vector3(global_position.x, 0, global_position.z).limit_length(w.level.R - 5.0); global_position.y = w.level.height(global_position.x, global_position.z); return
	if atk != "": vel *= exp(-dt * 6.0); speed_now = vel.length(); _face(tpos() - global_position, dt, 4.0); return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.2), dt, 3.4); cd -= dt
	if cd <= 0.0: choose((["combo", "combo", "wave", "blink"] if l < 7.0 else ["blink", "spikes", "skulls", "dash", "needles"]) + (["wave", "combo", "swords", "needle"] if phase > 1 else ["swords"]) + (["clock", "clock"] if phase > 2 else []))
func breather() -> bool: return false # у него для этого яйца
func _eggs() -> void:
	eggs = []; var n := 2 + sets + (1 if Net.count() > 2 else 0); var a := randf() * TAU
	for i in n: eggs.append(w.spawn("egg", w.level.at(Vector2(cos(a + i * TAU / n), sin(a + i * TAU / n)) * 24.0), "", 1.0, 0.55))
	for i in 2 + sets * 2 + Net.count(): w.spawn(["strelec", "upyr", "mara"][randi() % 3], w.level.at(Vector2.from_angle(randf() * TAU) * randf_range(14, 26)))
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2]); var vio := Color("b26bff")
	match k:
		"hide": busy(1.6); cd = 0.8; Game.ui.banner("Смерть Кощея спрятана", "Разбейте яйца, пока он неуязвим"); Sfx.at("curse", center(), 6.0, 0.7); Vfx.ring(global_position, 30.0, vio, 1.4); Vfx.explosion(center(), 5.0, vio, false)
		"open": _st = 4.2; busy(4.0); Game.ui.banner("", "Кощей смертен! Бейте"); Sfx.at("shatter", center(), 6.0, 0.6); Vfx.explosion(center(), 6.0, vio); _cast = 0.0
		"combo":
			busy(2.9)
			for i in 3: seq(0.15 + i * 0.8, func() -> void: _combo = 1.0; Sfx.at("wind", center(), 0.0, 0.7); Vfx.warn(at_ground(global_position + fwd() * 2.6), 4.0, 0.55)); seq(0.45 + i * 0.8, func() -> void: if Net.is_host(): _lung = fwd() * (15.0 if i < 2 else 24.0)); seq(0.7 + i * 0.8, func() -> void: Sfx.at("w_sword", center(), 4.0, 0.7); var p := at_ground(global_position + fwd() * 1.6); Vfx.ring(p, 4.4, vio, 0.3, 0, 2.4); w.foe_blast(p, 4.0, d * (0.85 if i < 2 else 1.2), {"push": 8.0, "tall": 4.0}); if i == 2: for q in 5: w.foe_shot(p + Vector3(0, 1.0, 0), fwd().rotated(Vector3.UP, (q - 2) * 0.24) * 20.0, d * 0.6, vio, 0.8, {"life": 2.0}))
		"dash":
			busy(1.9); var dir := tp - global_position; dir.y = 0; Vfx.warn_line(global_position, dir, 20.0, 2.8, 0.7, vio); _combo = 1.0; Sfx.at("wind", center(), 2.0, 0.6)
			seq(0.7, func() -> void: if Net.is_host(): _lung = dir.normalized() * 78.0); for i in 6: seq(0.7 + i * 0.07, func() -> void: w.foe_blast(global_position, 2.4, d * 1.2, {"once": 31, "push": 10.0, "tall": 4.0}); Vfx.burst("frost", center(), vio, 1.2))
			seq(1.15, func() -> void: Sfx.at("w_sword", center(), 5.0, 0.6); if phase > 1: w.wave(at_ground(global_position), 20.0, 13.0, d * 0.5, vio))
		"blink":
			busy(1.7); Vfx.burst("smoke", center(), Color("2a1f4a"), 1.8); Vfx.burst("magic", center(), vio, 1.8); Sfx.at("blink", center(), 5.0); if Net.is_host(): var h := hero_at(int(a[1])); var p := at_ground(h + Vector3(g.randf_range(-1, 1), 0, g.randf_range(-1, 1)).normalized() * 4.2); global_position = p; look_at_flat(h)
			seq(0.2, func() -> void: _combo = 1.0; Vfx.burst("magic", center(), vio, 1.8); Vfx.warn(at_ground(global_position + fwd() * 2.0), 4.4, 0.6)); seq(0.8, func() -> void: Sfx.at("w_sword", center(), 5.0, 0.65); var p := at_ground(global_position + fwd() * 2.0); Vfx.ring(p, 5.0, vio, 0.35, 0, 2.6); w.foe_blast(p, 4.4, d * 1.1, {"push": 9.0, "tall": 4.0}))
		"swords": # булатные мечи встают кольцом и летят по одному
			busy(3.0); _cast = 2.2; var n := 8 + 4 * phase; var c := at_ground(tp); var o := g.randf() * TAU; Sfx.at("curse", center(), 4.0, 1.2)
			for i in n: var an := o + i * TAU / n; var f := at_ground(c + Vector3(cos(an), 0, sin(an)) * 15.0) + Vector3(0, 1.2, 0); seq(0.2 + i * 0.05, func() -> void: Vfx.burst("magic", f, vio, 1.0)); seq(1.0 + i * 0.11, func() -> void: var q := hero_at(int(a[1])) + Vector3(0, 0.9, 0) - f; Sfx.at("w_throw", f, 0.0, 0.8); w.foe_shot(f, q.normalized() * 27.0, d * 0.65, vio, 0.9, {"life": 1.8}))
		"needle": # игла: одна тонкая полоса через всю землю, бьёт страшно
			busy(3.6); _cast = 3.0
			for i in 3 + phase: seq(0.2 + i * 0.6, func() -> void: var h := hero_at(int(a[1])) + (w.me.velocity * 0.35 if i % 2 else Vector3.ZERO); var an := g.randf() * TAU; var dr := Vector3(-sin(an), 0, -cos(an)); ray(at_ground(h) - dr * 24.0, an, 48.0, 2.2, 0.8, d * 1.35, Color("f0e6ff")); seq(0.8, func() -> void: Sfx.at("zap", h, 4.0, 1.3)))
		"spikes":
			busy(2.2); _cast = 1.4; var dir := (tp - global_position); dir.y = 0; dir = dir.normalized(); var f0 := at_ground(global_position); var n := 5 if phase == 1 and not immune else 8
			for r in n: for i in 9: var p := at_ground(f0 + dir.rotated(Vector3.UP, (r - (n - 1) * 0.5) * (0.3 if n == 5 else TAU / 8.0)) * (3.0 + i * 2.7)); seq(0.2 + i * 0.08, func() -> void: Vfx.warn(p, 1.25, 0.7, vio)); seq(0.9 + i * 0.08, func() -> void: _bone(p, d * 0.7))
		"skulls":
			busy(2.2); _cast = 1.6; var n := 6 + phase * 2
			for i in n: seq(0.6 + i * 0.09, func() -> void: var an := i * TAU / n; var f := center() + Vector3(cos(an) * 1.8, 1.6, sin(an) * 1.8); Sfx.at("cast_foe", f, 0.0, 1.3); var s := w.foe_shot(f, Vector3(cos(an), 0.5, sin(an)) * 10.0, d * 0.6, vio, 0.95, {"homing": 1.9, "life": 5.0, "trail": "puff"}); var ks := w.heroes.keys(); s.target = w.heroes[ks[i % ks.size()]])
		"needles":
			busy(2.6); _cast = 1.8
			for i in 16: seq(0.4 + i * 0.12, func() -> void: var p := at_ground(hero_at(int(a[1])) + w.me.velocity * 0.25 * float(i % 2) if i % 3 == 0 else tp + Vector3(g.randf_range(-11, 11), 0, g.randf_range(-11, 11))); Vfx.warn(p, 1.8, 0.85, vio); seq(0.85, func() -> void: _bone(p, d * 0.75)))
		"clock": # четыре костяных луча идут по кругу: бегите вместе с ними
			busy(6.0); _cast = 5.0; var c := at_ground(global_position); var b0 := g.randf() * TAU; var sg := 1.0 if g.randf() < 0.5 else -1.0; Sfx.at("curse", c, 5.0, 0.6)
			for i in 15: for q in 4: seq(0.1 + i * 0.33, func() -> void: ray(c, b0 + sg * i * 0.17 + q * PI * 0.5, 34.0, 3.4, 0.85, d * 0.7, vio))
		"wave":
			busy(2.6); _cast = 1.0; for i in 2 + phase: seq(0.7 + i * 0.6, func() -> void: _cast = 0.5; var p := at_ground(global_position); w.wave(p, 32.0, 12.5, d * 0.7, vio); Sfx.at("slam", p, 3.0, 0.9 + i * 0.1); Game.shake_at(p, 0.4, 30.0))
func _bone(p: Vector3, d: float) -> void:
	Vfx.burst("chip", p, Color("e8e0ff"), 1.4); Vfx.burst("magic", p, Color("b26bff"), 0.8); Sfx.at("root", p, -3.0, 1.3); w.foe_blast(p, 1.5, d, {"tall": 2.2}); var m := MeshInstance3D.new(); m.mesh = Models.mesh_of("p_ice_a"); m.material_override = w.level.prop_mat; w.add_child(m); m.global_position = p - Vector3(0, 2.6, 0); m.scale = Vector3(0.7, 1.0, 0.7); var t := m.create_tween(); t.tween_property(m, "global_position:y", p.y, 0.07); t.tween_interval(0.5); t.tween_property(m, "global_position:y", p.y - 3.2, 0.35); t.tween_callback(m.queue_free)
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 12.0); _lt += dt; _ph += speed_now * 0.5 * dt * PI; _combo = maxf(_combo - dt * 1.7, 0.0); _cast = maxf(_cast - dt, 0.0); var a := clampf(speed_now / 4.0, 0.0, 1.0); var q := sin(_ph); var c := minf(_cast * 2.0, 1.0); var b := sin(_lt * 1.7) * 0.03; var im := immune; _dome.visible = im; _float = lerpf(_float, 1.6 if im else 0.0, 1.0 - exp(-dt * 2.0)); model.position.y = _float + (sin(_lt * 1.5) * 0.15 if im else 0.0); var dn := 1.0 if _st > 0.0 or (atk != "" and rest_t > 3.0 and not im and _combo <= 0.0 and _cast <= 0.0 and wind < 3.6 and last != "combo") else 0.0
	rig.s("thigh_l", q * 0.6 * a + 0.05 + 1.4 * dn); rig.s("thigh_r", -q * 0.6 * a + 0.05); rig.s("shin_l", -maxf(cos(_ph), 0.0) * 0.9 * a - 0.1 - 1.4 * dn); rig.s("shin_r", -maxf(-cos(_ph), 0.0) * 0.9 * a - 0.1 - 1.5 * dn); rig.p("hips", Vector3(0, absf(cos(_ph)) * 0.08 * a - 0.85 * dn, 0))
	var w0 := clampf((_combo - 0.5) * 2.4, 0.0, 1.0); var h0 := clampf((0.5 - _combo) * 4.0, 0.0, 1.0) * (1.0 if _combo > 0.0 else 0.0); rig.s("torso", -0.1 * a + b - 0.4 * dn + 0.2 * w0 - 0.35 * h0 + 0.15 * c, 0.7 * w0 - 0.8 * h0); rig.s("head", 0.05 - 0.3 * dn - b, sin(_lt * 0.6) * 0.15); rig.s("jaw", -0.12 - 0.3 * c - 0.1 * sin(_lt * 3.0)); rig.s("arm_r", 0.35 - q * 0.3 * a + 2.3 * w0 + 0.7 * h0 + 0.9 * c, 0, 0.15 - 0.4 * h0, 0.45 if h0 > 0.0 else -1.0); rig.s("fore_r", 0.4 + 0.5 * w0 - 0.3 * h0); rig.s("arm_l", 0.3 + q * 0.4 * a + 2.0 * c, 0, -0.2 - 0.3 * c); rig.s("fore_l", 0.5 - 0.2 * c); rig.s("cape", 0.12 + 0.35 * a + sin(_lt * 2.0) * 0.05); rig.s("cape2", 0.1 + 0.3 * a + sin(_lt * 2.0 - 0.8) * 0.08)
	rig.inst("glow_mul", 1.0 + 0.9 * c + 0.7 * (phase - 1))
func center() -> Vector3: return part_pos(0)
func hud_note() -> String: return "НЕУЯЗВИМ: разбейте яйца" if immune else ""
