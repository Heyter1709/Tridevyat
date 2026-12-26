class_name BossIzbushka
extends Boss
## Топает, прыгает, палит из трубы, выпускает злыдней, кружится веретеном.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _spin := 0.0
var _door := 0.0
var _squash := 0.0
var _ph := 0.0
func build() -> void:
	super.build(); part("torso", Vector3(0, 1.35, 0), 2.0, 1.0); part("door", Vector3(0.4, 0.7, -0.15), 0.8, 1.7, true); part("roof", Vector3(0, 0.8, 0), 1.6, 0.8); part("shin_l", Vector3(0, -0.6, 0), 0.6, 0.75); part("shin_r", Vector3(0, -0.6, 0), 0.6, 0.75); part("thigh_l", Vector3(0, -0.6, 0), 0.7, 0.75); part("thigh_r", Vector3(0, -0.6, 0), 0.7, 0.75)
func think(dt: float) -> void:
	_at += dt
	if _act == "leap":
		var u := clampf(_at / _dur, 0.0, 1.0); var p := _from.lerp(_to, u); global_position = p + Vector3(0, sin(u * PI) * 9.0, 0); speed_now = 0.0
		if u >= 1.0: _act = ""; global_position = at_ground(_to)
		return
	if _act == "kick":
		var d := (_to - _from); d.y = 0; global_position += d.normalized() * 21.0 * dt; global_position.y = w.level.height(global_position.x, global_position.z); speed_now = 12.0
		if _at > _dur: _act = ""
		return
	if _act == "spin": walk_to(tpos(), 6.2 * rage, dt, 0.5); if _at > _dur: _act = ""
	if atk != "": vel *= exp(-dt * 6.0); speed_now = vel.length(); return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.3), dt, 6.0); cd -= dt
	if cd <= 0.0:
		if l < 7.5: choose(["stomp", "stomp", "door", "leap", "eggs"] + (["spin", "yaga"] if phase > 1 else []) + (["firering", "firering"] if phase > 2 else []))
		else: choose(["leap", "mortar", "kick", "eggs"] + (["spin", "yaga", "yaga"] if phase > 1 else []) + (["firering", "firering"] if phase > 2 else []))
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg()
	match k:
		"stomp":
			busy(1.7); var p := at_ground(global_position + fwd() * 2.6); Vfx.warn(p, 5.0, 0.95); _squash = 1.0; Sfx.at("creak", center())
			seq(0.95, func() -> void: rock(p, Color("ffb347"), 1.8); Sfx.at("slam", p, 5.0, 0.8); Game.shake_at(p, 0.9, 30.0); w.foe_blast(p, 5.0, d, {"tall": 1.6, "push": 9.0}); w.wave(p, 24.0, 11.0, d * 0.6, Color("ffb347")); if phase > 1: seq(0.55, func() -> void: w.wave(p, 24.0, 11.0, d * 0.6, Color("ffb347"))))
		"leap":
			busy(2.7); var p := at_ground(tp); Vfx.warn(p, 5.6, 1.75); Sfx.at("creak", center(), 2.0, 0.8); _squash = 1.0
			seq(0.55, func() -> void: _from = global_position; _to = p; _at = 0.0; _dur = 1.2; if Net.is_host(): _act = "leap")
			seq(1.75, func() -> void: rock(p, Color("ffb347"), 2.2); Vfx.burst("bigsmoke", p, Color("6a6458"), 1.2); Sfx.at("slam", p, 7.0, 0.7); Game.shake_at(p, 1.0, 40.0); w.foe_blast(p, 5.6, d * 1.3, {"tall": 2.0, "push": 12.0}); w.wave(p, 26.0, 12.0, d * 0.6, Color("ffb347")))
		"kick":
			busy(2.3); var dir := (tp - global_position); dir.y = 0; Vfx.warn_line(global_position, dir, 20.0, 4.2, 0.95); Sfx.at("rooster", center(), 4.0, 0.6)
			seq(0.95, func() -> void: _from = global_position; _to = _from + dir; _at = 0.0; _dur = 0.95; if Net.is_host(): _act = "kick")
			for i in 10: seq(0.98 + i * 0.095, func() -> void: w.foe_blast(global_position, 2.6, d, {"once": 7, "push": 14.0}); Vfx.burst("dust", global_position, Color("8a7a68"), 1.4))
		"mortar":
			busy(2.6); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
			for i in 7 + 3 * phase:
				seq(0.3 + i * 0.16, func() -> void:
					var c := hero_at(int(a[1])) if i % 3 == 0 else tp + Vector3(g.randf_range(-8, 8), 0, g.randf_range(-8, 8)); var p := at_ground(c); var f: Vector3 = (j.chimney as Node3D).global_position + Vector3(0, 1.2, 0); var t := 1.15; var v := (p - f) / t; v.y += 0.5 * 18.0 * t; Vfx.warn(p, 2.3, t); Sfx.at("w_mortar", f, -2.0, 1.2); Vfx.burst("smoke", f, Color("5a5458"), 1.0)
					var s := w.foe_shot(f, v, 0.0, Color("ff7a26"), 1.0, {"grav": 18.0, "life": t, "ghost": 1, "trail": "puff"}); s.on_end = func(_q: Vector3) -> void: Vfx.explosion(p, 2.5, Color("ff7a26"), false); Sfx.at("boom", p, -4.0, 1.3); w.foe_blast(p, 2.3, d * 0.8, {"burn": 1.0}); if i % 2 == 0: w.add_zone("foe_fire", p, 1.7, 3.0, 0, d * 0.22, 0))
		"firering": # кольцо огня с одним выходом, а внутрь летят угли
			busy(4.4); var c := at_ground(tp); var g := RandomNumberGenerator.new(); g.seed = int(a[2]); var gap := g.randf() * TAU; Sfx.at("rooster", center(), 5.0, 0.7)
			for i in 16:
				var an := i * TAU / 16.0
				if absf(angle_difference(an, gap)) < 0.42: continue
				var p := at_ground(c + Vector3(cos(an), 0, sin(an)) * 9.0); Vfx.warn(p, 1.9, 1.0); seq(1.0, func() -> void: Vfx.explosion(p, 1.8, Color("ff7a26"), false); w.foe_blast(p, 1.9, d * 0.6, {"burn": 1.0}); w.add_zone("foe_fire", p, 1.9, 5.5, 0, d * 0.25, 0))
			for i in 7: seq(1.5 + i * 0.42, func() -> void: var p := at_ground(hero_at(int(a[1])) if i % 2 == 0 else c + Vector3(g.randf_range(-6, 6), 0, g.randf_range(-6, 6))); Vfx.warn(p, 2.5, 0.95); seq(0.95, func() -> void: Vfx.explosion(p, 2.6, Color("ff7a26"), false); Sfx.at("boom", p, -4.0, 1.2); w.foe_blast(p, 2.5, d * 0.8, {"burn": 1.0})))
		"eggs": # несёт яйца: через три секунды каждое рвётся, успейте уйти
			busy(2.4); _squash = 1.0; var g := RandomNumberGenerator.new(); g.seed = int(a[2]); Sfx.at("rooster", center(), 5.0, 0.8)
			for i in 4 + 2 * phase: seq(0.3 + i * 0.2, func() -> void:
				var p := at_ground((hero_at(int(a[1])) if i % 3 == 0 else tp) + Vector3(g.randf_range(-7, 7), 0, g.randf_range(-7, 7))); var m := MeshInstance3D.new(); m.mesh = Models.mesh_of("p_rock_c"); m.material_override = w.level.prop_mat; w.add_child(m); m.global_position = global_position + Vector3(0, 3.0, 0); m.scale = Vector3(1.3, 1.9, 1.3); var t := m.create_tween().set_speed_scale(1.0 / slow()); t.tween_property(m, "global_position", p, 0.45); t.tween_interval(2.15); t.tween_callback(m.queue_free)
				seq(1.4, func() -> void: Vfx.warn(p, 4.2, 1.2)); seq(2.6, func() -> void: Vfx.explosion(p, 4.2, Color("ffb347")); Sfx.at("boom", p, 1.0, 1.1); w.foe_blast(p, 4.2, d, {"burn": 1.0, "push": 9.0}); w.add_zone("foe_fire", p, 2.2, 3.5, 0, d * 0.22, 0)))
		"yaga": # хозяйка пролетает в ступе и метёт полосами огня
			busy(3.6); var c := at_ground(tp); var b0 := float(a[2]) * 0.01; Sfx.at("wail", center(), 7.0, 0.7); Game.ui.hud.word(center() + Vector3(0, 3.5, 0), "Фу-фу-фу!", Color("ffb347"))
			for i in 2 + phase: seq(0.2 + i * 0.75, func() -> void:
				var dr := Vector3(cos(b0 + i * 1.3), 0, sin(b0 + i * 1.3)); var o := at_ground(hero_at(int(a[1])) if i % 2 else c) - dr * 17.0; ray(o, atan2(-dr.x, -dr.z), 34.0, 4.0, 1.0, d * 0.9, Color("ff7a26"))
				var f := w.foe_shot(o + Vector3(0, 6.0, 0), dr * 30.0, 0.0, Color("ffb347"), 2.2, {"life": 1.2, "ghost": 1, "trail": "fire"}); f.r = 0.0; seq(1.0, func() -> void: for q in 5: w.add_zone("foe_fire", at_ground(o + dr * (4.0 + q * 6.5)), 1.8, 3.0, 0, d * 0.2, 0)))
		"door":
			busy(3.6); _door = 3.4; Sfx.at("creak", center(), 4.0, 0.7); seq(0.5, func() -> void: Sfx.at("growl", center(), 0.0, 1.5))
			if Net.is_host(): for i in 3 + phase + Net.count(): seq(0.6 + i * 0.25, func() -> void: if w.elist.size() < 26: w.spawn("zlyden", at_ground(global_position + fwd() * 3.5 + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5)))))
		"spin":
			busy(6.2); Vfx.warn(global_position, 4.4, 1.0); Sfx.at("creak", center(), 4.0, 1.3)
			seq(1.0, func() -> void: _at = 0.0; _dur = 4.6; _spin = 4.6; if Net.is_host(): _act = "spin")
			for i in 23: seq(1.0 + i * 0.2, func() -> void: w.foe_blast(global_position, 3.6, d * 0.6, {"once": 8, "push": 12.0}); Vfx.burst("dust", global_position, Color("8a7a68"), 1.2); var an := i * 0.9 + float(a[2]) * 0.01; for q in 2: w.foe_shot(center() + Vector3(0, -1.6, 0), Vector3(cos(an + q * PI), -0.09, sin(an + q * PI)) * 13.0, d * 0.55, Color("ff7a26"), 0.7, {"life": 2.2, "burn": 1.0}))
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 10.0); _lt += dt; _ph += speed_now * 0.42 * dt * PI; _squash = move_toward(_squash, 0.0, dt * 1.1); _door = maxf(_door - dt, 0.0); _spin = maxf(_spin - dt, 0.0); var a := clampf(speed_now / 4.0, 0.0, 1.0); var q := sin(_ph); var up := global_position.y - w.level.height(global_position.x, global_position.z) > 0.6; var sq := sin(clampf(_squash, 0, 1) * PI)
	rig.p("hips", Vector3(0, absf(cos(_ph)) * 0.35 * a - 1.0 * sq + sin(_lt * 1.6) * 0.06, 0)); rig.s("thigh_l", q * 0.6 * a + 0.5 * sq + (0.7 if up else 0.0)); rig.s("thigh_r", -q * 0.6 * a + 0.5 * sq + (0.7 if up else 0.0)); rig.s("shin_l", -maxf(cos(_ph), 0.0) * 0.8 * a - 0.9 * sq - (0.9 if up else 0.0)); rig.s("shin_r", -maxf(-cos(_ph), 0.0) * 0.8 * a - 0.9 * sq - (0.9 if up else 0.0)); rig.s("foot_l", 0.4 * sq); rig.s("foot_r", 0.4 * sq)
	rig.s("torso", -0.08 * a + sin(_lt * 1.3) * 0.02, 0, q * 0.09 * a + sin(_lt * 1.1) * 0.02); rig.s("roof", sin(_lt * 2.3) * 0.02 + 0.1 * sq, 0, 0); rig.s("door", 0, -1.9 if _door > 0.0 else 0.0, 0)
	if _spin > 0.0: model.rotation.y += dt * 15.0
	else: model.rotation.y = lerp_angle(model.rotation.y, 0.0, dt * 6.0)
	rig.inst("glow_mul", 1.0 + 1.6 * minf(_door, 1.0) + (0.8 if phase > 1 else 0.0) * (0.6 + 0.4 * sin(_lt * 6.0)))
	if parts.size() > 1: parts[1].mul = 3.6 if _door > 0.0 else 2.4
	if fmod(_lt, 0.35) < dt: Vfx.burst("smoke", (j.chimney as Node3D).global_position + Vector3(0, 1.0, 0), Color("4a4448") if phase == 1 else Color("8a3a20"), 0.7)
