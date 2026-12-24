class_name Boss
extends Enemy
## Общее для вожаков: части тела, выбор ударов, ступени ярости.
var parts: Array = []          ## {n: сустав, off, r, mul, weak}
var phase := 1
var rest_t := 2.6
var last := ""
var rage := 1.0
var intro := 2.6
var j := {}
var _hard := 0.0               ## закалка: шкура каменеет от слишком частых ударов
var _im := 0.0
var _add_t := 20.0
const GATE := [0.66, 0.33, 0.0]
func gate() -> float: return max_hp * float(GATE[clampi(phase, 1, 3) - 1])
func breather() -> bool: return true
func damage(d: float, from: int, st: Dictionary, push: Vector3, part_: int = 0) -> float:
	d /= 1.0 + maxf(_hard - 0.08, 0.0) * 9.0
	if phase < 3: d = minf(d, maxf(hp - gate(), 0.0) / 1.4 + 1.0) # ступень ярости не перепрыгнуть одним ударом
	var r := super.damage(d, from, st, push, part_); _hard += r / max_hp; return r
## Подмога из здешней нечисти.
func adds(n: int) -> void:
	var l: Array = (Data.BIOMES[w.desc.biome].enemies as Dictionary).keys().filter(func(k: String) -> bool: return float(Data.ENEMIES[k].cost) < 2.6)
	for i in n: if w.elist.size() < 20 + 5 * Net.count(): w.spawn(l[randi() % l.size()], w.level.at(Vector2.from_angle(randf() * TAU) * randf_range(16.0, 28.0)))
## Луч по земле: сперва красная полоса, потом удар по всей длине.
func ray(c: Vector3, an: float, ln: float, wd: float, t: float, d: float, col: Color) -> void:
	var dir := Vector3(-sin(an), 0, -cos(an)); Vfx.warn_line(c, dir, ln, wd, t, col)
	seq(t, func() -> void:
		for i in int(ln / 5.0): Vfx.burst("magic" if i % 2 else "fire", at_ground(c + dir * (i * 5.0 + 3.0)) + Vector3(0, 0.4, 0), col, clampf(wd * 0.42, 1.3, 2.6))
		var q := w.me.global_position - c; q.y = 0.0; var al := q.dot(dir)
		if w.me.ok() and al > 0.0 and al < ln and absf(q.cross(dir).y) < wd * 0.5 + 0.25: w.me.hurt(d, c + dir * al, {"push": 8.0, "once": 41}))

## Веер: расходящиеся полосы, потом удар по всему сектору.
func cone(c: Vector3, an: float, half: float, ln: float, t: float, d: float, col: Color, o: Dictionary = {}) -> void:
	var n := maxi(3, roundi(half * 2.0 / 0.27)); for i in n: var a := an + lerpf(-half, half, i / float(n - 1)) * 0.9; Vfx.warn_line(c, Vector3(-sin(a), 0, -cos(a)), ln, ln * half * 1.5 / n, t, Color("ff3b26"))
	seq(t, func() -> void:
		for i in 9: var a := an + randf_range(-half, half); Vfx.burst(String(o.get("fx", "puff")), at_ground(c + Vector3(-sin(a), 0, -cos(a)) * randf_range(3.0, ln)) + Vector3(0, 1.0, 0), col, 2.0)
		var q := w.me.global_position - c; q.y = 0.0; if w.me.ok() and q.length() < ln and absf(angle_difference(atan2(-q.x, -q.z), an)) < half + 0.4 / maxf(q.length(), 1.0) and w.me.global_position.y - c.y < float(o.get("tall", 9.0)): w.me.hurt(d, c, o))
## Нечто падает с неба или бьёт из-под земли в отмеченный круг.
func pound(p: Vector3, r: float, t: float, d: float, fx: String, col: Color, o: Dictionary = {}) -> void:
	Vfx.warn(p, r, t); if o.has("sky"): w.foe_shot(p + Vector3(5, 26, 2), Vector3(-5, -26, -2) / t, 0.0, col, r * 0.5, {"life": t, "ghost": 1, "trail": "puff"})
	seq(t, func() -> void:
		Vfx.burst(fx, p + Vector3(0, 0.3, 0), col, r * 0.75); Vfx.ring(p, r * 1.15, col, 0.35); Sfx.at(String(o.get("snd", "slam")), p, -5.0, randf_range(0.95, 1.25)); w.foe_blast(p, r, d, o); if o.has("zone"): w.add_zone(o.zone, p, r, float(o.get("stay", 3.5)), 0, d * 0.25, 0))
## Земля помогает хозяину: со второй ступени раз в несколько секунд бьёт сама местность.
func env(a: Array) -> void:
	var g := RandomNumberGenerator.new(); g.seed = int(a[2]); var d := dmg() * 0.62; var ph := phase
	var spots := func(n: int, gap: float, f: Callable) -> void:
		for i in n: seq(i * gap, func() -> void: f.call(at_ground(hero_at(int(a[1])) + Vector3(g.randf_range(-2, 2), 0, g.randf_range(-2, 2)) if i % 3 == 0 else Vector3(g.randf_range(-26, 26), 0, g.randf_range(-26, 26)))))
	match String(w.desc.biome):
		"steppe": for i in ph - 1: var an := g.randf() * TAU; var p := at_ground(Vector3(cos(an), 0, sin(an)) * 34.0); Hazard.make(w, "twister", p, (hero_at(int(a[1])) - p).normalized() * 7.5, 2.3, 9.0, d, Color("d8c890"), {"curl": g.randf_range(-0.12, 0.12)})
		"luko": for i in ph - 1: seq(i * 2.2, func() -> void: var an := g.randf() * TAU; var f := Vector3(cos(an), 0, sin(an)); Hazard.make(w, "tide", at_ground(-f * 36.0), f * 11.0, 1.0, 7.0, d, Color("4fb0d8"), {"gap": g.randf_range(-13, 13), "gw": 7.0}))
		"swamp": spots.call(3 + ph * 2, 0.25, func(p: Vector3) -> void: pound(p, 2.6, 1.2, d, "splash", Color("9be24a"), {"zone": "foe_rot", "snd": "splash"}))
		"mines": spots.call(4 + ph * 2, 0.2, func(p: Vector3) -> void: pound(p, 2.2, 1.15, d, "chip", Color("45e0a4"), {"sky": 1, "snd": "root"}))
		"rifei": spots.call(4 + ph * 2, 0.22, func(p: Vector3) -> void: pound(p, 2.7, 1.25, d, "frost", Color("cfe8ff"), {"sky": 1, "slow": 1.5}))
		"burnt": spots.call(3 + ph * 2, 0.25, func(p: Vector3) -> void: pound(p, 2.5, 1.15, d, "fire", Color("ff6a1e"), {"zone": "foe_fire", "burn": 1.0, "snd": "boom"}))
		"nav": spots.call(5 + ph * 2, 0.16, func(p: Vector3) -> void: pound(p, 2.0, 1.0, d, "rise", Color("7dffa0"), {"slow": 1.8, "snd": "root"}))
		_: spots.call(4 + ph * 2, 0.2, func(p: Vector3) -> void: pound(p, 2.2, 1.1, d, "magic", Color("b26bff"), {"snd": "root"}))
var _env_t := 8.0
## Шаг на двух ногах: общий для человекоподобных вожаков.
func gait(ph: float, a: float, crouch: float = 0.0, st: float = 0.6) -> void:
	var q := sin(ph); rig.s("thigh_l", q * st * a + 0.06 + 0.6 * crouch); rig.s("thigh_r", -q * st * a + 0.06 + 0.6 * crouch); rig.s("shin_l", -maxf(cos(ph), 0.0) * 0.9 * a - 0.1 - 1.1 * crouch); rig.s("shin_r", -maxf(-cos(ph), 0.0) * 0.9 * a - 0.1 - 1.1 * crouch); rig.s("foot_l", 0.5 * crouch); rig.s("foot_r", 0.5 * crouch)

func build() -> void:
	super.build(); st_t = intro; rage = (1.25 if int(w.desc.heat) >= 5 else 1.0) * (1.0 + 0.07 * (Net.count() - 1)); bound = 14.0; yaw = 0.0; var c := w.level.at(Vector2.ZERO); look_at_flat(w.me.global_position)
	Game.ui.banner(def.name, def.sub); Sfx.play("boss", 0.0); w.later(0.4, func() -> void: Game.shake_at(c, 0.8, 80.0)); Sfx.heat = 1.0
func look_at_flat(p: Vector3) -> void: var q := p - global_position; yaw = atan2(-q.x, -q.z)
func part(n: String, off: Vector3, r: float, mul: float, weak: bool = false) -> void: parts.append({"n": j[n], "off": off, "r": r, "mul": mul, "weak": weak})
func part_pos(i: int) -> Vector3: var q: Dictionary = parts[i]; return (q.n as Node3D).global_transform * (q.off as Vector3)
func test(a: Vector3, b: Vector3, extra: float) -> Array:
	var best := []; var bd := 1e9
	for i in parts.size():
		var c := part_pos(i); var r := float(parts[i].r) * big + extra; var q := Geometry3D.get_closest_point_to_segment(c, a, b); var d := q.distance_to(c)
		if d < r: var l := maxf(a.distance_to(q) - sqrt(r * r - d * d), 0.0) - (0.4 if parts[i].weak else 0.0); if l < bd: bd = l; best = [maxf(l, 0.0), parts[i].weak, i + 10]
	return best
func part_mul(p: int) -> float: return (float(parts[p - 10].mul) * (0.5 if parts[p - 10].weak else 1.0)) if p >= 10 and p - 10 < parts.size() else 0.8
func near(p: Vector3) -> float:
	var m := 1e9
	for i in parts.size(): m = minf(m, part_pos(i).distance_to(p) - float(parts[i].r))
	return maxf(m, 0.0)
func center() -> Vector3: return part_pos(0)
func aim_point() -> Vector3: return part_pos(0)
func near_point(from: Vector3, dir: Vector3) -> Vector3:
	var best := aim_point(); var bs := from.distance_to(best) - rad + (1.0 - (best - from).normalized().dot(dir)) * 30.0
	for i in parts.size():
		var c := part_pos(i); var r := float(parts[i].r) * big; var s := from.distance_to(c) - r + (1.0 - (c - from).normalized().dot(dir)) * 30.0
		if s < bs: bs = s; best = c + (from - c).normalized() * (r - rad)
	return best
func head_pos() -> Vector3: return part_pos(0)

func _brain(dt: float) -> void:
	if not is_instance_valid(target): target = null # цель могла исчезнуть: вышла из игры или погибла
	if state == "spawn": st_t -= dt; if st_t <= 0.0: state = "move"
	_tt -= dt; if _tt <= 0.0 or not (target is Hero and (target as Hero).ok()): _tt = randf_range(4.0, 7.0); var l := w.alive_heroes(); target = l[randi() % l.size()] if l.size() > 0 else null
	_hard = maxf(_hard - dt * 0.011, 0.0)
	if phase < 3 and hp <= gate() + max_hp * 0.012:
		phase += 1; Net.ev("h_atk", [id, "phase", [phase]]); adds(1 + phase + Net.count() * 2)
		if breather(): immune = true; _im = 3.4
	if _im > 0.0: _im -= dt; if _im <= 0.0: immune = false
	if state == "spawn" or target == null: return
	_add_t -= dt; if _add_t <= 0.0: _add_t = 27.0 - 4.0 * phase; adds(phase + Net.count())
	if phase > 1: _env_t -= dt; if _env_t <= 0.0: _env_t = 13.0 - 2.5 * phase; Net.ev("h_atk", [id, "env", _args()])
	think(dt)
func think(_dt: float) -> void: pass
var _spoke := false
func attack(k: String, a: Array) -> void:
	if k == "phase" or not _spoke or randf() < 0.07: _spoke = true; Voice.boss(self)
	if k == "phase": phase = a[0]; Game.ui.banner("", ("%s в ярости" if phase == 2 else "%s бьётся насмерть") % def.name); w.wave(at_ground(global_position), 30.0, 12.0, dmg() * 0.6, def.blood); Sfx.at("roar", center(), 6.0, 0.85); Vfx.ring(global_position, 18.0, def.blood, 1.2); Game.shake_at(center(), 0.9, 60.0)
	elif k == "cancel": pass
	elif k == "env": env(a)
	else: play(k, a)
func play(_k: String, _a: Array) -> void: pass
## Выбрать удар, не повторяя прошлый.
func choose(l: Array) -> void:
	var o := l.filter(func(x: String) -> bool: return x != last); if o.is_empty(): o = l
	last = o[randi() % o.size()]; Net.ev("h_atk", [id, last, _args()])
func busy(t: float) -> void: rest_t = t / (rage * [1.08, 1.25, 1.42][clampi(phase, 1, 3) - 1]); atk = "x"; wind = 0.0; wind_t = 99.0
func _run_attack(dt: float) -> void: if atk != "": wind += dt; if wind >= rest_t: atk = ""; cd = randf_range(0.7, 1.3) / rage * [1.0, 0.7, 0.55][clampi(phase, 1, 3) - 1]; if randf() < [0.0, 0.3, 0.5][clampi(phase, 1, 3) - 1]: cd = 0.05
func at_ground(p: Vector3) -> Vector3: p = Vector3(p.x, 0, p.z).limit_length(w.level.R - 8.0); p.y = w.level.height(p.x, p.z); return p
func seq(t: float, f: Callable) -> void: w.later(t, func() -> void: if not dead: f.call())
func die(dir: Vector3) -> void:
	dead = true; knock = Vector3.ZERO; vy = 0.0; _dir = dir; Sfx.at("roar", center(), 6.0, 0.7); Sfx.heat = 0.0; w.waves.clear(); get_tree().call_group("hazard", "fade")
	for i in 9: w.later(i * 0.22, func() -> void: var c := part_pos(randi() % parts.size()) if is_instance_valid(self) and not gone else global_position; Vfx.explosion(c, randf_range(2.5, 5.0), def.blood); Sfx.at("boom", c, 0.0, randf_range(0.8, 1.2)))
	Game.slow(0.25, 1.1)
var _dir := Vector3.ZERO
func _dying(dt: float) -> void:
	dis += dt / 2.6; model.rotation.x = lerpf(model.rotation.x, 0.35, dt * 1.5); model.position.y -= dt * 0.5; rig.inst("dissolve", clampf(dis * 1.15 - 0.15, 0.0, 1.0))
	if dis >= 1.0: gone = true; queue_free()
func make_model() -> void:
	model = Models.inst(def.get("model", "boss_" + type)); add_child(model); rig = Rig.new(); rig.setup(model, "none"); j = rig.j; rig.k = 0.2
func walk_to(p: Vector3, sp: float, dt: float, stop: float = 0.0) -> float:
	var q := p - global_position; q.y = 0; var l := q.length(); var want := q / maxf(l, 0.01) * sp if l > stop else Vector3.ZERO; vel = vel.lerp(want, 1.0 - exp(-dt * 4.0)); global_position += vel * dt; global_position.y = w.level.height(global_position.x, global_position.z) + air; speed_now = vel.length(); _face(q, dt, 3.5); return l
func rock(p: Vector3, col: Color, sc: float = 1.0) -> void: Vfx.burst("dust", p, Color("8a7a68"), 1.6 * sc); Vfx.burst("chip", p, col, 1.6 * sc); Vfx.ring(p, 3.0 * sc, col, 0.35)
func hud_note() -> String: return ""
