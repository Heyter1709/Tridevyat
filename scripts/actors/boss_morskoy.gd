class_name BossMorskoy
extends Boss
## Морской Царь: пляшет так, что ходит дно, бьёт трезубцем, хлещет щупальцами, тянет в воронку, топит всё, кроме островков.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _wv := 0.0
var _thr := 0.0                ## выпад трезубцем
var _lash := 0.0               ## щупальца подняты
var _up := 0.0                 ## трезубец над головой
var _dance := 0.0
var _slot := false             ## трезубец брошен
const C := Color("5fd0f0")
func build() -> void:
	super.build(); part("torso", Vector3(0, 0.9, 0), 1.2, 1.0); part("head", Vector3(0, 0.5, 0.0), 0.75, 2.0, true); part("hips", Vector3(0, -0.2, 0), 1.05, 0.8)
	for i in 8: part("t%db" % i, Vector3(0, 0, 0), 0.42, 0.6)
func think(dt: float) -> void:
	_at += dt
	if _act == "leap":
		var u := clampf(_at / _dur, 0.0, 1.0); global_position = _from.lerp(_to, u) + Vector3(0, sin(u * PI) * 6.5, 0); speed_now = 0.0; if u >= 1.0: _act = ""; global_position = at_ground(_to)
		return
	if atk != "": vel *= exp(-dt * 6.0); speed_now = vel.length(); if _thr <= 0.0 and _dance <= 0.0: _face(tpos() - global_position, dt, 2.0)
	if atk != "": return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.3), dt, 7.0); cd -= dt
	if cd <= 0.0: choose((["lash", "lash", "trident", "hop"] if l < 9.0 else ["trident", "geyser", "bubbles", "hurl", "hop"]) + ["vortex"] + (["dance", "dance", "tides"] if phase > 1 else ["tides"]) + (["drown", "drown"] if phase > 2 else []))
func tip() -> Vector3: return (j.weapon as Node3D).global_transform * Vector3(0, 3.6, 0) if j.has("weapon") else center() + Vector3(0, 3, 0)
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var who := int(a[1]); var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"trident": # три зуба: средний длинный, крайние шире
			var n := 1 + phase; busy(0.8 + n * 0.8)
			for i in n: seq(i * 0.8, func() -> void:
				var c := at_ground(global_position); var q := hero_at(who) - c; var an := atan2(-q.x, -q.z); if Net.is_host(): yaw = an
				_thr = 1.0; seq(0.66, func() -> void: Sfx.at("w_sword", center(), 6.0, 0.6); Sfx.at("splash", c, 2.0)); for z in 3: ray(c, an + (z - 1) * 0.2, 30.0 if z == 1 else 22.0, 2.2, 0.72, d * 0.9, C))
		"lash": # щупальца хлещут по кругу, половина поля свободна и меняется
			var n := 2 + phase; busy(0.9 + n * 0.75); _lash = 0.9 + n * 0.75; var c := at_ground(global_position); var b := g.randf() * TAU
			for r in n: seq(r * 0.75, func() -> void: seq(0.72, func() -> void: Sfx.at("slam", c, 4.0, 1.1); Game.shake_at(c, 0.4, 26.0)); for i in 4: ray(c, b + (i * 2 + r % 2) * TAU / 8.0, 14.5, 4.2, 0.75, d * 0.9, C))
		"geyser":
			var n := 6 + 3 * phase; busy(1.0 + n * 0.27); _up = 1.0 + n * 0.27
			for i in n: seq(0.3 + i * 0.27, func() -> void: pound(at_ground(lead(who, 0.8 if i % 2 else 0.0)), 2.6, 0.85, d * 0.8, "splash", C, {"zone": "foe_wet", "stay": 4.0, "push": 9.0, "snd": "splash"}))
		"bubbles": # пузыри плывут медленно, а лопаются веером
			var n := 3 + phase; busy(2.0); _up = 1.6
			for i in n: seq(0.3 + i * 0.22, func() -> void:
				var q := hero_at(who) - global_position; var b := atan2(-q.x, -q.z) + (i - (n - 1) * 0.5) * 0.42; Sfx.at("splash", tip(), -2.0, 1.5); var s := w.foe_shot(at_ground(global_position) + Vector3(0, 1.3, 0), Vector3(-sin(b), 0, -cos(b)) * 6.5, d * 0.7, Color("a8ecff"), 2.0, {"life": 2.4 + 0.2 * i, "blast": 1.8})
				s.on_end = func(p: Vector3) -> void: if not dead: Sfx.at("pop", p, 1.0, 1.4); for z in 7: var x := b + z * TAU / 7.0; w.foe_shot(p, Vector3(-sin(x), 0, -cos(x)) * 12.0, d * 0.45, C, 0.6, {"life": 2.0}))
		"hurl": # бросает трезубец: туда и обратно
			busy(3.0); var c := at_ground(global_position); var q := tp - c; var an := atan2(-q.x, -q.z); var f := Vector3(-sin(an), 0, -cos(an)); if Net.is_host(): yaw = an
			_thr = 1.0; ray(c, an, 40.0, 3.4, 0.9, d * 1.1, C); seq(0.85, func() -> void: _slot = true; Sfx.at("throw", center(), 6.0, 0.5); w.foe_shot(c + Vector3(0, 1.4, 0), f * 44.0, 0.0, C, 1.6, {"life": 0.85, "ghost": 1, "trail": "puff"}))
			seq(1.5, func() -> void: var e := at_ground(c + f * 38.0); var q2 := lead(who, 0.3) - e; var b := atan2(-q2.x, -q2.z); ray(e, b, 46.0, 3.4, 0.9, d * 1.1, C); if phase > 1: ray(e, b + 0.35, 46.0, 2.6, 1.05, d, C); ray(e, b - 0.35, 46.0, 2.6, 1.05, d, C)); seq(2.6, func() -> void: _slot = false)
		"vortex": # тянет к себе, потом рвёт вблизи
			busy(3.7); _up = 3.2; var c := at_ground(global_position); Sfx.at("inhale", c, 6.0, 0.6); w.add_zone("pull", c, 24.0, 2.7, 0, 30.0 + 6.0 * phase, 0); Vfx.warn(c, 8.5, 2.8)
			seq(2.8, func() -> void: rock(c, C, 3.0); Vfx.burst("splash", c + Vector3(0, 1, 0), Color("dff6ff"), 5.0); Sfx.at("splash", c, 8.0, 0.5); Game.shake_at(c, 0.8, 40.0); w.foe_blast(c, 8.5, d * 1.35, {"push": 16.0, "tall": 5.0}); if phase > 1: w.wave(c, 32.0, 13.0, d * 0.6, C))
		"hop":
			busy(2.2); var p := at_ground(tp); Vfx.warn(p, 5.6, 1.4); seq(0.35, func() -> void: _from = global_position; _to = p; _at = 0.0; _dur = 1.05; if Net.is_host(): _act = "leap")
			seq(1.4, func() -> void: rock(p, C, 2.2); Vfx.burst("splash", p, Color("dff6ff"), 4.0); Sfx.at("slam", p, 7.0, 0.7); Game.shake_at(p, 0.9, 40.0); w.foe_blast(p, 5.6, d * 1.2, {"tall": 2.6, "push": 12.0}); w.wave(p, 26.0, 12.0, d * 0.6, C))
		"tides":
			var n := 1 + phase; busy(1.6 + n * 1.2); _up = 1.0 + n * 1.2; Sfx.at("roar", center(), 4.0, 0.9)
			for i in n: seq(0.4 + i * 1.25, func() -> void: var q := hero_at(who) - global_position; q.y = 0; var f := q.normalized().rotated(Vector3.UP, 0.0 if i % 2 == 0 else (PI * 0.5 if g.randf() < 0.5 else -PI * 0.5)); Hazard.make(w, "tide", at_ground(hero_at(who) - f * 24.0), f * (12.0 + phase), 1.0, 5.5, d * 0.85, Color("4fb0d8"), {"gap": g.randf_range(-9, 9), "gw": 5.5}))
		"dance": # пляс Морского царя: прыгайте в такт
			var n := 4 + phase; var bt := 0.72 if phase < 3 else 0.6; hold(1.1 + n * bt); _dance = 0.6 + n * bt; var c := at_ground(global_position); Sfx.at("song", c, 6.0, 1.2); Game.ui.hud.word(center() + Vector3(0, 4, 0), "Царь пляшет: прыгайте в такт!", C)
			for i in n: seq(0.6 + i * bt, func() -> void: Sfx.at("slam", c, 3.0, 0.9 + 0.08 * (i % 3)); Game.shake_at(c, 0.35, 50.0); w.wave(c, 34.0, 15.0, d * 0.6, C); if i % 3 == 2: Vfx.burst("splash", c, Color("dff6ff"), 3.0))
		"drown": # топит всё, спасают островки
			hold(5.0); _up = 4.4; Game.ui.hud.word(center() + Vector3(0, 4, 0), "Ищите сухое место!", Color("7dff9a"))
			for r in 2: seq(r * 2.4, func() -> void: flood(isles(g), 3.6, 2.2, d * 1.4, C))
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 12.0)
	_wv += dt * (1.0 + 0.35 * speed_now); _thr = maxf(_thr - dt * 1.3, 0.0); _lash = maxf(_lash - dt, 0.0); _up = maxf(_up - dt, 0.0); _dance = maxf(_dance - dt, 0.0); rig.t += dt; var u := smoothstep(0.0, 0.5, minf(_up, 0.5)); var th := _thr; var back := smoothstep(1.0, 0.55, th) * smoothstep(0.0, 0.2, th); var hit := smoothstep(0.25, 0.1, th) * smoothstep(0.0, 0.05, th); var dn := sin(_wv * 8.0) * smoothstep(0.0, 0.3, _dance)
	rig.p("hips", Vector3(0, 0.14 * sin(_wv * 2.0) + 0.3 * absf(dn) + (0.5 if _act == "leap" else 0.0), 0)); rig.s("torso", 0.05 * sin(_wv) - 0.15 * u + 0.3 * hit, 0.35 * dn + 0.5 * back - 0.5 * hit, 0.06 * sin(_wv * 0.7) + 0.2 * dn); rig.s("head", 0.08 * sin(_wv * 1.3), -0.25 * dn, 0.0); rig.s("jaw", -0.12 - 0.35 * maxf(u, absf(dn))); rig.s("beard", 0.12 * sin(_wv * 1.8), 0.0, 0.1 * sin(_wv * 1.1))
	for i in 8:
		var an := i * TAU / 8.0 + 0.39; var s := sin(_wv * 2.4 + i * 1.7) * (0.14 + 0.05 * minf(speed_now, 6.0)); var up := smoothstep(0.0, 0.3, _lash) * maxf(sin(_wv * 6.0 + i * PI), 0.0) * 0.9 + (0.5 if _act == "leap" else 0.0); rig.s("t%d" % i, -cos(an) * 0.0 + sin(an) * -(s * 0.4 + up * 0.5), s * 0.7, cos(an) * (s * 0.4 + up * 0.5)); rig.s("t%db" % i, sin(an) * -(s * 0.8 + up * 0.7), s * 1.2, cos(an) * (s * 0.8 + up * 0.7))
	rig.s("arm_r", 0.12 + 2.3 * u + 1.2 * back + 1.5 * hit, 0.0, 0.25 * u); rig.s("fore_r", 0.25 + 0.5 * back); rig.s("arm_l", 0.1 + 0.9 * u + 0.5 * dn + 0.1 * sin(_wv), 0.0, -0.25 - 0.6 * absf(dn)); rig.s("fore_l", 0.4 + 0.5 * absf(dn)); rig.s("weapon", 0.0 - 1.6 * u - 1.4 * hit - 1.0 * back); if j.has("weapon"): (j.weapon as Node3D).visible = not _slot
