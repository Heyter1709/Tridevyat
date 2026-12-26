class_name BossYasher
extends Boss
## Царь Ящер: пришёл выпить Байкал. Бьёт посохом, подсекает хвостом, плюётся ядом, гонит валы и пьёт озеро. Пока пьёт, капля на посохе открыта: от сильного урона он поперхнётся.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _ph := 0.0
var _slam := 0.0               ## 1..0: замах посохом, у нуля удар
var _spin := 0.0               ## 1..0: полный оборот с хвостом
var _coil := 0.0               ## хвост взводится перед оборотом
var _dr := 0.0                 ## пьёт
var _spit := 0.0
var _roar := 0.0
var _dizzy := 0.0              ## поперхнулся
var _sip := 0                  ## номер глотка: сорванный глоток уже не взорвётся
var _hp0 := 0.0
var _say := 9.0
const W1 := Color("4fc8ff")
const G1 := Color("9be24a")
func build() -> void:
	super.build(); part("torso", Vector3(0, 1.05, -0.35), 1.15, 1.0); part("head", Vector3(0, 0.33, -0.75), 0.78, 2.1, true); part("hips", Vector3(0, 0.0, 0.05), 0.8, 0.8); part("shin_l", Vector3(0, -0.4, 0), 0.42, 0.7); part("shin_r", Vector3(0, -0.4, 0), 0.42, 0.7); part("tail", Vector3(0, -0.5, 0.95), 0.6, 0.7); part("orb", Vector3.ZERO, 0.62, 0.7)
func orb() -> Vector3: return (j.orb as Node3D).global_position
func mouth() -> Vector3: return (j.head as Node3D).global_transform * Vector3(0, 0.1, -1.7)
func hud_note() -> String: return "ЯЩЕР ПЬЁТ БАЙКАЛ: бейте в каплю на посохе" if _dr > 0.0 else ("Ящер поперхнулся: бейте" if _dizzy > 0.0 else "")
func think(dt: float) -> void:
	_at += dt; _say -= dt
	if _say <= 0.0: _say = randf_range(12.0, 17.0); Net.ev("h_atk", [id, "say", _args()])
	if _act == "leap":
		var u := clampf(_at / _dur, 0.0, 1.0); global_position = _from.lerp(_to, u) + Vector3(0, sin(u * PI) * 7.0, 0); speed_now = 0.0
		if u >= 1.0: _act = ""; global_position = at_ground(_to)
		return
	if _dr > 0.0 and _hp0 - hp > max_hp * (0.03 + 0.006 * Net.count()): _hp0 = -1e9; Net.ev("h_atk", [id, "choke", _args()]); return
	if atk != "":
		vel *= exp(-dt * 6.0); speed_now = vel.length()
		if _spin <= 0.0 and _coil <= 0.0 and _dizzy <= 0.0: _face(tpos() - global_position, dt, 1.8)
		return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.3), dt, 5.5); cd -= dt
	if cd <= 0.0: choose((["slam", "tail", "tail", "leap"] if l < 9.5 else ["slam", "spit", "spit", "leap", "geysers"]) + ["drink"] + (["tide", "tribe", "geysers"] if phase > 1 else ["tribe"]) + (["boil", "drink"] if phase > 2 else []))
func attack(k: String, a: Array) -> void:
	super.attack(k, a)
	if k == "phase": _roar = 1.6; w.level.water_to([-0.38, -0.38, -0.62, -0.92][clampi(phase, 1, 3)], 5.0); w.later(1.2, func() -> void: Game.ui.toast("Байкал мелеет: Ящер отпил ещё"))
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var who := int(a[1]); var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"say": Voice.boss(self, -1, "2" if phase > 1 and randf() < 0.5 else "")
		"slam": # посох в землю, и по прямой встают водяные столбы
			var n := 1 + int(phase > 1) + int(phase > 2); busy(1.1 + n * 1.25)
			for i in n: seq(i * 1.25, func() -> void:
				_slam = 1.0; var c := at_ground(global_position); var q := hero_at(who) - c; q.y = 0.0; var f := q.normalized() if q.length() > 0.5 else fwd(); var p := at_ground(c + f * 5.0); Vfx.warn(p, 4.4, 0.85); Vfx.warn_line(c, f, 30.0, 4.2, 1.0, W1)
				seq(0.85, func() -> void: rock(p, W1, 1.9); Sfx.at("slam", p, 6.0, 0.8); Game.shake_at(p, 0.7, 36.0); w.foe_blast(p, 4.4, d, {"tall": 2.2, "push": 10.0}); w.wave(p, 26.0, 12.0, d * 0.55, W1))
				for r in 7: seq(0.98 + r * 0.09, func() -> void: var s := at_ground(c + f * (8.5 + r * 3.2)); Vfx.burst("splash", s, Color("dff4ff"), 2.6); Vfx.ring(s, 2.4, W1, 0.35); w.foe_blast(s, 2.2, d * 0.85, {"push": 8.0, "once": 57}); if r % 2 == 0: Sfx.at("splash", s, 0.0, 0.8)))
		"tail": # подсекает низко: перепрыгните или отбегите
			var n := 1 + int(phase > 1) + int(phase > 2); busy(1.2 + n * 1.15); var c := at_ground(global_position); Sfx.at("growl", center(), 5.0, 0.6)
			if w.me.ok() and w.me.global_position.distance_to(c) < 13.0: Game.ui.hud.word(w.me.global_position + Vector3(0, 2.0, 0) + fwd() * 0.01, "ПРЫГАЙТЕ!", Color("ffd94a"))
			for i in n: seq(i * 1.15, func() -> void:
				var r := 9.8; var wt := 0.8 if i % 2 == 0 else 0.95; _coil = wt; Vfx.warn(c, r, wt)
				seq(wt, func() -> void: _spin = 1.0; _coil = 0.0; Sfx.at("swing", center(), 8.0, 0.4); Vfx.ring(c, r + 0.8, G1, 0.35, 0, 1.6); for z in 12: var an := z * TAU / 12.0; Vfx.burst("dust", at_ground(c + Vector3(cos(an), 0, sin(an)) * (r - 2.0)), Color("a89878"), 1.6))
				seq(wt + 0.02, func() -> void: w.foe_blast(c, r, d * 1.05, {"tall": 1.6, "push": 15.0})))
		"spit": # ядовитые плевки навесом, лужи остаются
			var n := 5 + 3 * phase; busy(1.2 + n * 0.16); _spit = 0.7 + n * 0.16; Sfx.at("inhale", center(), 4.0, 0.8)
			for i in n: seq(0.6 + i * 0.16, func() -> void:
				var p := at_ground(hero_at(who) if i % 3 == 0 else tp + Vector3(g.randf_range(-11, 11), 0, g.randf_range(-11, 11))); var f := mouth(); var t := 1.05; var v := (p - f) / t; v.y += 0.5 * 20.0 * t; Vfx.warn(p, 2.5, t); if i % 2 == 0: Sfx.at("splat", f, 0.0, 0.8)
				var s := w.foe_shot(f, v, 0.0, G1, 1.4, {"grav": 20.0, "life": t, "ghost": 1, "trail": "puff"}); s.on_end = func(_q: Vector3) -> void: Vfx.burst("splash", p, G1, 1.8); Vfx.ring(p, 2.6, G1, 0.3); Sfx.at("splat", p, -2.0); w.foe_blast(p, 2.5, d * 0.8, {}); w.add_zone("foe_rot", p, 2.2, 3.0 + phase, 0, d * 0.22, 0))
		"leap":
			busy(2.5); var p := at_ground(tp); Vfx.warn(p, 5.2, 1.45); _roar = 0.4
			seq(0.35, func() -> void: _from = global_position; _to = p; _at = 0.0; _dur = 1.1; if Net.is_host(): _act = "leap")
			seq(1.45, func() -> void: rock(p, W1, 2.2); Vfx.burst("splash", p, Color("dff4ff"), 4.0); Sfx.at("slam", p, 7.0, 0.8); Game.shake_at(p, 0.9, 40.0); w.foe_blast(p, 5.2, d * 1.2, {"tall": 2.2, "push": 12.0}); w.wave(p, 26.0, 12.0, d * 0.55, W1); if phase > 1: seq(0.5, func() -> void: w.wave(p, 26.0, 12.0, d * 0.5, W1)))
		"geysers": # вода бьёт из-под ног: не стойте
			var n := 5 + 2 * phase; busy(1.0 + n * 0.32); _roar = 0.8 + n * 0.3; Sfx.at("rumble", center(), 5.0, 1.2)
			for i in n: seq(0.3 + i * 0.32, func() -> void: for h: Hero in w.alive_heroes(): pound(at_ground(h.global_position + Vector3(h.velocity.x, 0, h.velocity.z) * (0.5 if i % 2 else 0.0)), 2.7, 0.8, d * 0.75, "splash", W1, {"snd": "splash", "push": 7.0}))
		"drink": # тянет воду в каплю и всех вместе с ней, потом выплёскивает
			_sip += 1; var my := _sip; _hp0 = hp; hold(4.7); _dr = 3.4; var c := at_ground(global_position); Sfx.at("inhale", center(), 8.0, 0.55); Vfx.warn(c, 11.5, 3.4); Voice.boss(self)
			for i in 34: seq(i * 0.1, func() -> void:
				if my != _sip or _dr <= 0.0: return
				var an := g.randf() * TAU; var s := at_ground(c + Vector3(cos(an), 0, sin(an)) * 45.0) + Vector3(0, 0.6, 0); Vfx.tracer(s, orb(), W1, 0.22, 0.4); Vfx.burst("splash", s, Color("dff4ff"), 1.6)
				if i % 4 == 0: Vfx.ring(c, 26.0 - i * 0.4, W1, 0.5, 0, 1.0)
				var q := c - w.me.global_position; q.y = 0.0; if w.me.ok() and q.length() < 32.0 and q.length() > 3.0: w.me.velocity += q.normalized() * (2.0 + 0.25 * phase))
			seq(3.4, func() -> void:
				if my != _sip: return
				_dr = 0.0; _slam = 0.24; Vfx.explosion(c + Vector3(0, 1.5, 0), 9.0, W1); Vfx.burst("splash", c, Color("dff4ff"), 6.0); Vfx.ring(c, 12.5, W1, 0.5, 0, 2.4); Sfx.at("splash", c, 8.0, 0.5); Sfx.at("boom", c, 4.0, 0.7); Game.shake_at(c, 1.0, 50.0); w.foe_blast(c, 11.5, d * 1.45, {"push": 16.0, "tall": 4.0}); w.wave(c, 34.0, 13.0, d * 0.6, W1)
				if Net.is_host(): hp = minf(hp + max_hp * 0.015, max_hp))
		"choke":
			_sip += 1; _dr = 0.0; _dizzy = 3.0; hold(3.2); Sfx.at("splat", mouth(), 6.0, 0.6); Sfx.at("a_yapan", center(), 5.0, 0.8); Vfx.burst("splash", mouth(), Color("dff4ff"), 4.0); Vfx.ring(global_position, 9.0, W1, 0.5); Game.shake_at(center(), 0.6, 40.0); Game.ui.banner("", "Ящер поперхнулся! Бейте, пока кашляет"); Sfx.play("objective", -4.0)
		"tide":
			busy(2.4); _roar = 1.4; Sfx.at("roar", center(), 5.0, 1.1); var b := g.randf() * TAU
			for i in phase: seq(0.4 + i * 1.6, func() -> void: var an := b + i * PI * 0.5; var f := Vector3(cos(an), 0, sin(an)); Hazard.make(w, "tide", at_ground(-f * 36.0), f * 11.5, 1.0, 6.6, d * 0.85, W1, {"gap": g.randf_range(-13, 13), "gw": 6.5}))
		"tribe":
			busy(1.9); _roar = 1.3; Sfx.at("roar", center(), 6.0, 1.3); Game.ui.hud.word(mouth() + Vector3(0, 1.8, 0), "Пей, моё племя!", G1)
			if Net.is_host(): seq(0.7, func() -> void: for i in 2 + phase + Net.count(): if w.elist.size() < 9 + 5 * Net.count(): w.spawn("yakop" if i % 4 == 3 else "yashka", at_ground(global_position + Vector3.FORWARD.rotated(Vector3.UP, i * 1.3) * 7.0)))
		"boil": # озеро вскипело: спасение только на островках
			busy(4.4); _roar = 3.4; Game.ui.banner("", "Байкал вскипел! Бегите на зелёные островки"); flood(isles(g, 3 if Net.count() < 3 else 4), 4.2, 3.4, d * 1.35, W1)
func die(dir: Vector3) -> void:
	super.die(dir); _dr = 0.0; _sip += 1; w.level.water_to(-0.38, 7.0); w.later(3.4, func() -> void: Game.ui.banner("Байкал спасён", "Вода возвращается в берега"))
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 12.0); _lt += dt; _ph += speed_now * 0.36 * dt * PI; _slam = maxf(_slam - dt * 1.1, 0.0); _spin = maxf(_spin - dt * 1.7, 0.0); _coil = maxf(_coil - dt, 0.0); _dr = maxf(_dr - dt, 0.0); _spit = maxf(_spit - dt, 0.0); _roar = maxf(_roar - dt, 0.0); _dizzy = maxf(_dizzy - dt, 0.0)
	var a := clampf(speed_now / 4.0, 0.0, 1.0); var q := sin(_ph); var up := global_position.y - w.level.height(global_position.x, global_position.z) > 0.7; var t := _lt
	var ra := clampf((_slam - 0.24) * 2.6, 0.0, 1.0) if _slam > 0.0 else 0.0; var hit := clampf((0.24 - _slam) * 9.0, 0.0, 1.0) * float(_slam > 0.0); var co := minf(_coil * 3.0, 1.0); var sp := sin(clampf(_spin, 0.0, 1.0) * PI); var dr := minf(_dr * 3.0, 1.0); var st := minf(_spit * 4.0, 1.0); var ro := minf(_roar * 4.0, 1.0); var dz := minf(_dizzy * 3.0, 1.0)
	model.rotation.y = TAU * (1.0 - pow(1.0 - _spin, 0.6)) if _spin > 0.0 else lerpf(model.rotation.y if model.rotation.y < PI else 0.0, 0.0, rig.k)
	gait(_ph, a, 0.5 if up else 0.28 * hit + 0.3 * co + 0.25 * sp + 0.35 * dz, 0.55)
	rig.p("hips", Vector3(0, absf(cos(_ph)) * 0.2 * a - 0.45 * hit - 0.4 * co - 0.35 * sp - 0.45 * dz + sin(t * 1.5) * 0.05, 0)); rig.s("hips", 0, -q * 0.14 * a, 0)
	var tx := -0.2 - 0.12 * a + 0.4 * ra - 0.55 * hit + 0.42 * dr - 0.3 * st * (0.6 + 0.4 * sin(t * 18.0)) + 0.35 * ro - 0.5 * dz - 0.25 * co; rig.s("torso", tx, q * 0.12 * a - 0.7 * co + 0.25 * sin(t * 9.0) * dz, sin(t * 1.2) * 0.03)
	rig.s("head", 0.16 - 0.25 * ra + 0.35 * hit + 0.4 * dr + 0.15 * st + 0.35 * ro - 0.35 * dz * absf(sin(t * 7.0)), sin(t * 0.7) * 0.2 * (1.0 - dr) + 0.5 * co, 0.05 * sin(t * 1.1)); rig.s("jaw", -0.08 - 0.05 * sin(t * 2.1) - 0.5 * maxf(maxf(ro, dr), st) - 0.45 * dz * absf(sin(t * 7.0)) - 0.35 * ra)
	var ar := 0.75 + 0.15 * sin(t * 1.5) - q * 0.2 * a + 1.95 * ra + 0.35 * hit + 1.9 * dr - 0.3 * dz; var fr := 0.55 + 0.1 * ra - 0.45 * hit - 0.4 * dr; rig.s("arm_r", ar, 0, 0.2 + 0.25 * dr); rig.s("fore_r", fr)
	var lean := 0.0 + 0.5 * ra - 1.35 * hit + 0.1 * a - 0.35 * co; rig.s("hand_r", clampf(lean - tx - ar - fr, -3.4, 1.2), 0, -0.2 - 0.25 * dr)
	rig.s("arm_l", 0.35 + q * 0.4 * a + 1.3 * st + 1.6 * dr + 2.0 * ro + 0.9 * hit + 0.5 * dz, 0, -0.25 - 0.5 * dr - 0.7 * ro - 0.5 * sp); rig.s("fore_l", 0.75 - 0.3 * dr - 0.4 * ro + 0.6 * dz); rig.s("hand_l", 0.2 + 0.15 * sin(t * 2.0))
	rig.s("tail", 0.22 + 0.1 * a + 0.1 * sin(t * 1.3) + 0.2 * sp, 0.28 * sin(t * 1.1) + 0.2 * q * a - 0.9 * co + 0.8 * sp); rig.s("tail2", 0.12 + 0.12 * sin(t * 1.3 - 0.9), 0.4 * sin(t * 1.1 - 0.9) - 0.9 * co + 1.0 * sp); rig.s("cape", 0.12 + 0.35 * a + 0.5 * sp + sin(t * 1.9) * 0.05)
	(j.orb as Node3D).rotation.y += dt * (1.2 + 9.0 * dr); (j.orb as Node3D).scale = Vector3.ONE * lerpf((j.orb as Node3D).scale.x, 1.0 + 1.3 * dr + 0.08 * sin(t * 3.0), rig.k); if parts.size() > 6: parts[6].mul = 3.4 if _dr > 0.0 else 0.7; parts[1].mul = 2.8 if _dizzy > 0.0 else 2.1
	rig.inst("glow_mul", 1.0 + 1.6 * dr + 0.4 * (phase - 1))
