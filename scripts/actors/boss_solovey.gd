class_name BossSolovey
extends Boss
## Соловей-разбойник: валит с ног свистом, мечет перья-ножи, пикирует, пускает смерчи.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _ph := 0.0
var _puff := 0.0               ## надувает щёки
var _blow := 0.0               ## свистит
var _wing := 0.0               ## взмах
var _thr := 0.0                ## бросок
const C := Color("e8dca8")
func build() -> void:
	super.build(); part("torso", Vector3(0, 0.75, 0), 1.1, 1.0); part("head", Vector3(0, 0.5, 0), 0.68, 2.0, true); part("hips", Vector3(0, -0.2, 0), 0.7, 0.8); part("shin_l", Vector3(0, -0.3, 0), 0.4, 0.7); part("shin_r", Vector3(0, -0.3, 0), 0.4, 0.7)
func think(dt: float) -> void:
	_at += dt
	if _act == "leap":
		var u := clampf(_at / _dur, 0.0, 1.0); global_position = _from.lerp(_to, u) + Vector3(0, sin(u * PI) * 8.0, 0); speed_now = 0.0
		if u >= 1.0: _act = ""; global_position = at_ground(_to)
		return
	if _act == "swoop":
		var u := clampf(_at / _dur, 0.0, 1.0); global_position = _from.lerp(_to, u); global_position.y = w.level.height(global_position.x, global_position.z) + 1.0 + 5.0 * pow(absf(u * 2.0 - 1.0), 2.0) * (1.0 if u < 0.5 else 0.2); speed_now = 0.0
		if u >= 1.0: _act = ""; global_position = at_ground(_to)
		return
	if atk != "": vel *= exp(-dt * 6.0); speed_now = vel.length(); if _blow <= 0.0: _face(tpos() - global_position, dt, 2.6)
	if atk != "": return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.3), dt, 7.0); cd -= dt
	if cd <= 0.0: choose((["slap", "slap", "whistle", "hop"] if l < 6.5 else ["whistle", "knives", "knives", "swoop"]) + (["twisters", "gang"] if phase > 1 else ["gang"]) + (["storm", "storm"] if phase > 2 else []))
func mouth() -> Vector3: return (j.head as Node3D).global_transform * Vector3(0, 0.0, -0.7)
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"whistle": # щёки раздулись: уходите вбок из веера
			var n := phase; busy(1.6 + n * 1.15); Sfx.at("inhale", center(), 5.0, 1.3)
			for i in n: seq(i * 1.15, func() -> void:
				_puff = 1.0; var c := at_ground(global_position); var q := (hero_at(int(a[1])) if i > 0 else tp) - c; var an := atan2(-q.x, -q.z); if Net.is_host(): yaw = an
				cone(c, an, 0.42, 30.0, 1.05, d * 0.95, C, {"push": 24.0, "once": 52})
				seq(1.0, func() -> void: _puff = 0.0; _blow = 0.45; Sfx.at("whistle", mouth(), 8.0, 0.75); Game.shake_at(c, 0.6, 40.0); for r in 4: w.later(r * 0.07, func() -> void: Vfx.burst("puff", at_ground(c + Vector3(-sin(an), 0, -cos(an)) * (4.0 + r * 6.0)) + Vector3(0, 1.4, 0), C, 3.2))))
		"knives":
			busy(1.5 + phase * 0.42)
			for r in 1 + phase: seq(0.45 + r * 0.42, func() -> void:
				_thr = 0.4; Sfx.at("swing", center(), 3.0, 1.3); var f := center() + fwd() * 1.4 + Vector3(0, 0.3, 0); var t := hero_at(int(a[1])) + Vector3(0, 0.9, 0); var b := (t - f).normalized(); var m := 5 + 2 * phase
				for i in m: w.foe_shot(f, b.rotated(Vector3.UP, (i - (m - 1) * 0.5) * 0.15 + (0.075 if r % 2 else 0.0)) * 21.0, d * 0.5, Color("ffd94a"), 0.75, {"life": 2.6}))
		"slap":
			busy(1.6); var p := at_ground(global_position + fwd() * 1.6); Vfx.warn(p, 5.2, 0.75); _wing = 1.0; Sfx.at("wind", center(), 2.0, 0.8)
			seq(0.75, func() -> void: Vfx.ring(p, 6.0, C, 0.4, 0, 2.2); Vfx.burst("dust", p, Color("b8a878"), 2.4); Sfx.at("swing", p, 5.0, 0.6); w.foe_blast(p, 5.2, d, {"tall": 2.2, "push": 16.0}); if phase > 1: w.wave(p, 22.0, 13.0, d * 0.55, C))
		"hop":
			busy(2.3); var p := at_ground(tp); Vfx.warn(p, 4.8, 1.45); _wing = 1.6
			seq(0.35, func() -> void: _from = global_position; _to = p; _at = 0.0; _dur = 1.1; if Net.is_host(): _act = "leap")
			seq(1.45, func() -> void: rock(p, C, 1.9); Sfx.at("slam", p, 6.0, 0.9); Game.shake_at(p, 0.8, 36.0); w.foe_blast(p, 4.8, d * 1.2, {"tall": 2.0, "push": 11.0}); w.wave(p, 24.0, 12.0, d * 0.55, C))
		"swoop": # пикирует туда и обратно
			var n := 1 if phase == 1 else 2; busy(1.3 + n * 1.75); _wing = 1.2 + n * 1.7
			for i in n: seq(i * 1.75, func() -> void:
				var s := at_ground(global_position); var q := hero_at(int(a[1])) - s; q.y = 0; var e := at_ground(s + q.normalized() * minf(q.length() + 13.0, 40.0)); var ln := s.distance_to(e); Vfx.warn_line(s, q, ln, 5.0, 1.0); Sfx.at("rooster", center(), 3.0, 1.5)
				seq(1.0, func() -> void: _from = s; _to = e; _at = 0.0; _dur = 0.62; if Net.is_host(): _act = "swoop")
				for r in 9: seq(1.0 + r * 0.07, func() -> void: w.foe_blast(at_ground(s.lerp(e, r / 8.0)), 2.7, d * 1.1, {"once": 53, "push": 14.0, "tall": 3.4}); Vfx.burst("dust", at_ground(s.lerp(e, r / 8.0)), Color("b8a878"), 1.7)))
		"twisters":
			busy(2.6); _wing = 1.8; Sfx.at("whirl", center(), 6.0, 0.8); var n := 2 + phase; var b := g.randf() * TAU
			seq(0.9, func() -> void: for i in n: var an := b + i * TAU / n; var dr := Vector3(cos(an), 0, sin(an)); Hazard.make(w, "twister", at_ground(global_position + dr * 4.0), dr * 6.5, 2.2, 8.0, d * 0.7, Color("d8c890"), {"curl": 0.42 if i % 2 else -0.42}))
		"gang":
			busy(2.0); _blow = 0.8; Sfx.at("whistle", mouth(), 8.0, 1.2); Game.ui.hud.word(mouth() + Vector3(0, 1.6, 0), "Ко мне, молодцы!", C)
			if Net.is_host(): seq(0.8, func() -> void: adds(3 + phase + Net.count()))
		"storm": # три свиста по кругу: стойте между лучами
			busy(5.2); var c := at_ground(global_position); var b0 := g.randf() * TAU
			for r in 3: seq(r * 1.5, func() -> void:
				_puff = 1.0; seq(1.15, func() -> void: _puff = 0.0; _blow = 0.4; Sfx.at("whistle", mouth(), 8.0, 0.6 + r * 0.08); Game.shake_at(c, 0.8, 50.0))
				for i in 6: ray(c, b0 + i * TAU / 6.0 + r * TAU / 12.0, 36.0, 7.5, 1.2, d * 0.9, C))
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 13.0); _lt += dt; _ph += speed_now * 0.5 * dt * PI; _blow = maxf(_blow - dt, 0.0); _wing = maxf(_wing - dt, 0.0); _thr = maxf(_thr - dt, 0.0); var a := clampf(speed_now / 4.0, 0.0, 1.0); var q := sin(_ph); var up := global_position.y - w.level.height(global_position.x, global_position.z) > 0.7; var f := sin(_lt * 13.0); var wv := minf(_wing * 2.0, 1.0); var pu := _puff; var bl := minf(_blow * 4.0, 1.0); var th := minf(_thr * 5.0, 1.0)
	gait(_ph, a, 0.5 if up else 0.12 * pu); rig.p("hips", Vector3(0, absf(cos(_ph)) * 0.16 * a - 0.12 * pu + sin(_lt * 2.0) * 0.03, 0))
	rig.s("torso", -0.1 * a + 0.26 * pu - 0.36 * bl - 0.2 * th - (0.7 if _act == "swoop" or (up and _wing > 0.0) else 0.0), 0.25 * sin(_thr * 9.0) * th, q * 0.06 * a); rig.s("head", 0.05 + 0.22 * pu - 0.15 * bl + (0.5 if up else 0.0), sin(_lt * 0.7) * 0.12 * (1.0 - pu)); rig.s("jaw", -0.08 - 0.35 * bl)
	var wl := 0.35 + (1.25 + 0.55 * f) * wv + 0.5 * pu; rig.s("arm_l", 0.2 + q * 0.4 * a + 1.5 * th + 1.7 * (pu + bl) * 0.6, 0, -wl); rig.s("arm_r", 0.2 - q * 0.4 * a + 1.5 * th + 1.7 * (pu + bl) * 0.6, 0, wl); rig.s("fore_l", 0.5 + 0.9 * (pu + bl) * 0.7 - 0.35 * wv, 0, -0.2 - 0.4 * f * wv); rig.s("fore_r", 0.5 + 0.9 * (pu + bl) * 0.7 - 0.35 * wv, 0, 0.2 + 0.4 * f * wv)
	rig.s("cape", 0.15 + 0.4 * a + 0.6 * wv + sin(_lt * 2.2) * 0.05); rig.s("cape2", 0.1 + 0.3 * a + 0.4 * wv + sin(_lt * 2.2 - 0.8) * 0.08); (j.head as Node3D).scale = (j.head as Node3D).scale.lerp(Vector3(1.0 + 0.22 * pu, 1.0 + 0.06 * pu, 1.0 + 0.12 * pu), minf(dt * 10.0, 1.0)); rig.inst("glow_mul", 1.0 + 1.2 * pu + 0.5 * (phase - 1)); parts[1].mul = 3.4 if pu > 0.5 else 2.0
