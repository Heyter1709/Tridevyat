class_name BossChudo
extends Boss
## Чудо-Юдо рыба-кит: втягивает воздух пастью, гонит валы, бьёт фонтаном, ныряет под землю.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _ph := 0.0
var _open := 0.0               ## пасть раскрыта
var _chomp := 0.0
var _spout := 0.0
var _tail := 0.0
var _deep := 0.0
var _under := false
var _lure := 0.0
const C := Color("5fc8ff")
func build() -> void:
	super.build(); bound = 18.0; part("torso", Vector3(0, 0.3, 0), 2.3, 0.75); part("head", Vector3(0, 0.6, -0.6), 1.7, 0.85); part("jaw", Vector3(0, 0.3, -0.7), 1.25, 1.4, true); part("lure", Vector3(0, 0.05, -2.45), 0.55, 2.4, true); part("tail1", Vector3(0, 0, 0.9), 1.0, 0.8); part("fin_fl", Vector3(0, -0.7, 0), 0.8, 0.7); part("fin_fr", Vector3(0, -0.7, 0), 0.8, 0.7)
func think(dt: float) -> void:
	_at += dt; ex = 1 if _under else 0
	if _act == "leap":
		var u := clampf(_at / _dur, 0.0, 1.0); global_position = _from.lerp(_to, u) + Vector3(0, sin(u * PI) * 8.0, 0); speed_now = 0.0
		if u >= 1.0: _act = ""; global_position = at_ground(_to)
		return
	if _act == "swim":
		var q := tpos() - global_position; q.y = 0; global_position = at_ground(global_position + q.limit_length(1.0) * 10.5 * rage * dt); _face(q, dt, 5.0); speed_now = 6.0
		if _at > _dur: _act = "up"; Net.ev("h_atk", [id, "rise", [at_ground(global_position), 0, 0]])
		return
	if _act == "up": return
	if atk != "": vel *= exp(-dt * 6.0); speed_now = vel.length(); _face(tpos() - global_position, dt, 1.1 if _open <= 0.0 else 0.7); return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.3), dt, 7.0); cd -= dt
	if cd <= 0.0: choose((["bite", "bite", "tail", "belly"] if l < 9.5 else ["tide", "spout", "belly", "inhale"]) + (["dive", "dive", "inhale"] if phase > 1 else ["dive"]) + (["flood", "flood"] if phase > 2 else ["orbs"]))
func maw() -> Vector3: return global_position + fwd() * 4.6 + Vector3(0, 1.6, 0)
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"bite":
			var n := 1 + phase; busy(0.8 + n * 0.8)
			for i in n: seq(i * 0.8, func() -> void: _open = 0.7; var p := at_ground(global_position + fwd() * 5.6); Vfx.warn(p, 4.2, 0.7); seq(0.7, func() -> void: _open = 0.0; _chomp = 0.3; Sfx.at("slam", p, 4.0, 1.2); Vfx.burst("chip", p + Vector3(0, 1, 0), Color("f3ead0"), 1.6); w.foe_blast(p, 4.2, d * 1.15, {"push": 9.0, "tall": 3.4})))
		"tail":
			busy(1.9); var p := at_ground(global_position); Vfx.warn(p, 10.0, 1.0); seq(0.7, func() -> void: _tail = 0.7; Sfx.at("swing", p, 7.0, 0.45)); seq(1.0, func() -> void: Vfx.ring(p, 11.0, C, 0.45, 0, 2.4); Vfx.burst("splash", p, C, 3.6); w.foe_blast(p, 10.0, d, {"tall": 1.4, "push": 16.0}); Game.shake_at(p, 0.7, 34.0); if phase > 1: w.wave(p, 32.0, 13.0, d * 0.55, C))
		"tide": # водяные валы: ищите проход или прыгайте
			var n := 1 + phase; busy(1.6 + n * 1.0); _spout = 1.0; Sfx.at("roar", center(), 6.0, 0.7); var q := tp - global_position; q.y = 0; var b := q.normalized()
			for i in n: seq(0.7 + i * 1.25, func() -> void: var dr := b if phase < 3 or i % 2 == 0 else b.rotated(Vector3.UP, PI * 0.5); Hazard.make(w, "tide", at_ground(-dr * 38.0), dr * 12.5, 1.0, 6.4, d * 0.8, Color("4fb0d8"), {"gap": g.randf_range(-15, 15), "gw": 7.5 - phase * 0.8}))
		"spout":
			busy(2.8); _spout = 2.4; var f := center() + Vector3(0, 3.0, 0); Sfx.at("splash", f, 7.0, 0.6)
			for i in 10 + 5 * phase: seq(0.4 + i * 0.12, func() -> void:
				var p := at_ground(hero_at(int(a[1])) + w.me.velocity * 0.0 if i % 3 == 0 else tp + Vector3(g.randf_range(-14, 14), 0, g.randf_range(-14, 14))); var t := 1.35; var v := (p - f) / t; v.y += 0.5 * 24.0 * t; Vfx.warn(p, 2.4, t); Vfx.burst("splash", f, C, 1.2)
				var s := w.foe_shot(f, v, 0.0, C, 1.4, {"grav": 24.0, "life": t, "ghost": 1, "trail": "puff"}); s.on_end = func(_q: Vector3) -> void: Vfx.burst("splash", p, C, 2.0); Sfx.at("splash", p, -3.0, 1.2); w.foe_blast(p, 2.4, d * 0.75, {"slow": 1.0}); if i % 3 == 0: w.add_zone("foe_wet", p, 2.4, 4.0, 0, d * 0.12, 0))
		"inhale": # засасывает; пока пасть открыта, бейте в неё
			busy(4.6); _open = 3.6; Sfx.at("inhale", maw(), 8.0, 0.6); Game.ui.banner("", "Рыба-кит тянет воздух: бейте в пасть и держитесь")
			for i in 26: seq(0.5 + i * 0.12, func() -> void: var m := maw(); var q := m - w.me.global_position; q.y = 0; if w.me.ok() and q.length() < 32.0 and (-q).normalized().dot(fwd()) > 0.2 and q.length() > 2.0: w.me.velocity += q.normalized() * (2.6 + 0.35 * phase); if i % 2 == 0: Vfx.burst("puff", at_ground(m + fwd().rotated(Vector3.UP, randf_range(-0.6, 0.6)) * randf_range(4, 16)) + Vector3(0, 1.0, 0), Color("dff4ff"), 1.4, -fwd()))
			seq(2.8, func() -> void: Vfx.warn(at_ground(global_position + fwd() * 5.4), 5.0, 0.85)); seq(3.65, func() -> void: _open = 0.0; _chomp = 0.35; var p := at_ground(global_position + fwd() * 5.4); Sfx.at("slam", p, 8.0, 0.7); Game.shake_at(p, 0.9, 40.0); w.foe_blast(p, 5.0, d * 1.9, {"push": 18.0, "tall": 4.0}); w.wave(p, 28.0, 13.0, d * 0.5, C))
		"belly":
			busy(2.9); var p := at_ground(tp); Vfx.warn(p, 7.0, 1.8); Sfx.at("creak", center(), 4.0, 0.5)
			seq(0.55, func() -> void: _from = global_position; _to = p; _at = 0.0; _dur = 1.25; if Net.is_host(): _act = "leap"); seq(1.8, func() -> void: rock(p, C, 2.8); Vfx.burst("splash", p, C, 4.0); Sfx.at("slam", p, 9.0, 0.5); Game.shake_at(p, 1.0, 50.0); w.foe_blast(p, 7.0, d * 1.4, {"tall": 2.0, "push": 15.0}); w.wave(p, 34.0, 12.0, d * 0.65, C); if phase > 1: seq(0.6, func() -> void: w.wave(p, 34.0, 12.0, d * 0.65, C)))
		"dive": # уходит под землю и всплывает под героем
			busy(7.5); Sfx.at("splash", center(), 8.0, 0.5); _under = true; _age = 0.0; for i in 5: seq(i * 0.16, func() -> void: Vfx.burst("splash", at_ground(global_position), C, 3.0))
			if Net.is_host(): seq(1.0, func() -> void: _at = 0.0; _dur = 2.6; _act = "swim")
		"rise":
			busy(3.4 if phase < 3 else 2.6); var p := tp; Vfx.warn(p, 6.8, 1.05); Sfx.at("rumble", p, 7.0); Game.shake_at(p, 0.5, 30.0)
			seq(0.85, func() -> void: _under = false; _deep = minf(_deep, 3.0)); seq(1.05, func() -> void: _act = ""; Vfx.burst("splash", p, C, 5.0); rock(p, C, 2.6); Sfx.at("splash", p, 9.0, 0.5); Game.shake_at(p, 1.0, 50.0); w.foe_blast(p, 6.8, d * 1.5, {"push": 17.0, "tall": 6.0}); w.wave(p, 32.0, 13.0, d * 0.6, C))
		"orbs":
			busy(2.2); _lure = 1.8; var n := 6 + phase * 3; for i in n: seq(0.5 + i * 0.1, func() -> void: var f := part_pos(3); var an := i * TAU / n; Sfx.at("cast_foe", f, 0.0, 1.5); var s := w.foe_shot(f, Vector3(cos(an), 0.4, sin(an)) * 9.0, d * 0.55, Color("4ff2e2"), 1.0, {"homing": 1.8, "life": 5.0, "trail": "puff"}); var ks := w.heroes.keys(); s.target = w.heroes[ks[i % ks.size()]])
		"flood": # вода поднимается кругами, а валы идут с двух сторон
			busy(5.4); _spout = 5.0; _lure = 5.0; Sfx.at("roar", center(), 8.0, 0.6); var c := at_ground(global_position); var b0 := g.randf() * TAU
			for i in 5: seq(0.6 + i * 0.85, func() -> void: w.wave(c, 40.0, 11.0, d * 0.6, C); Sfx.at("splash", c, 5.0, 0.7 + i * 0.06)); for t in 2: seq(1.0 + t * 2.0, func() -> void: var dr := Vector3(cos(b0 + t * 1.7), 0, sin(b0 + t * 1.7)); Hazard.make(w, "tide", at_ground(-dr * 38.0), dr * 11.0, 1.0, 7.0, d * 0.8, Color("4fb0d8"), {"gap": g.randf_range(-12, 12), "gw": 7.0}))
var _age := 0.0
func _animate(dt: float) -> void:
	if not Net.is_host() and _age > 1.2: _under = ex == 1
	_age += dt; rig.k = 1.0 - exp(-dt * 9.0); _lt += dt; _ph += speed_now * 0.34 * dt * PI; _open = maxf(_open - dt, 0.0); _chomp = maxf(_chomp - dt, 0.0); _spout = maxf(_spout - dt, 0.0); _tail = maxf(_tail - dt, 0.0); _lure = maxf(_lure - dt, 0.0); _deep = move_toward(_deep, 8.0 if _under else 0.0, dt * (9.0 if _under else 26.0)); hidden = _deep > 5.0; model.position.y = -_deep; model.visible = _deep < 7.6
	var a := clampf(speed_now / 4.0, 0.0, 1.0); var q := sin(_ph); var c := cos(_ph); var up := global_position.y - w.level.height(global_position.x, global_position.z) > 0.7; var op := minf(_open * 4.0, 1.0); var bt := minf(_chomp * 5.0, 1.0); var sp := minf(_spout * 2.0, 1.0)
	rig.p("hips", Vector3(0, absf(c) * 0.22 * a - 0.35 * sp + 0.1 * sin(_lt * 1.2) + (0.25 if up else 0.0), 0)); rig.s("hips", 0.12 * op + (0.35 * clampf(1.0 - _at / maxf(_dur, 0.1) * 2.0, -1.0, 1.0) if up else 0.0), 0, q * 0.05 * a); rig.s("torso", 0.05 * sin(_lt * 1.2), 0, 0); rig.s("head", 0.28 * op - 0.2 * bt + 0.03 * sin(_lt * 1.7) + 0.12 * sp, 0.06 * sin(_lt * 0.7), 0); rig.s("jaw", -0.62 * op - 0.05 * sin(_lt * 1.4) - 0.04, 0, 0)
	rig.s("fin_fl", q * 0.45 * a + (0.5 if up else 0.0), 0, -0.15 * maxf(c, 0.0) * a - (0.7 if up else 0.0)); rig.s("fin_fr", -q * 0.45 * a + (0.5 if up else 0.0), 0, 0.15 * maxf(-c, 0.0) * a + (0.7 if up else 0.0)); rig.s("fin_bl", -q * 0.4 * a - (0.4 if up else 0.0), 0, -(0.5 if up else 0.0)); rig.s("fin_br", q * 0.4 * a - (0.4 if up else 0.0), 0, 0.5 if up else 0.0)
	var tw := sin(clampf(_tail / 0.7, 0.0, 1.0) * PI); rig.s("tail1", 0.1 * sin(_lt * 1.6), sin(_lt * 1.5) * 0.16 + q * 0.12 * a + 1.0 * tw, 0); rig.s("tail2", 0.12 * sin(_lt * 1.6 - 0.8), sin(_lt * 1.5 - 0.9) * 0.22 + 1.0 * tw, 0); rig.s("lure", 0.1 * sin(_lt * 2.1) - 0.3 * op, 0.12 * sin(_lt * 1.3), 0); rig.s("isle", 0.02 * sin(_lt * 1.2 - 0.5), 0, 0.03 * sin(_lt * 0.9))
	rig.inst("glow_mul", 1.0 + 1.8 * minf(_lure, 1.0) + 0.4 * (phase - 1)); if parts.size() > 3: parts[2].mul = 4.2 if op > 0.4 else 1.1
	if fmod(_lt, 0.12) < dt:
		if sp > 0.2 and not hidden: Vfx.burst("splash", center() + Vector3(0, 2.6, 0), C, 1.8)
		if hidden: Vfx.burst("splash", at_ground(global_position), C, 1.5); Vfx.burst("dust", at_ground(global_position), Color("8a7a68"), 1.5)
func center() -> Vector3: return (j.torso as Node3D).global_position + Vector3(0, 0.4, 0)
func aim_point() -> Vector3: return part_pos(2) if _open > 0.2 else part_pos(1)
func hud_note() -> String: return "Пасть открыта: бейте в неё" if _open > 0.4 and _chomp <= 0.0 else ("Рыба-кит под землёй" if hidden else "")
