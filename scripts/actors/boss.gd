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
## Часы вожака: замах, предупреждение, полёт снаряда, волна и шаг идут во столько раз медленнее, чем записано в приёмах.
const SLOW := 1.35
func slow() -> float: return SLOW
## Всё, что вожак делает внутри f, идёт по его часам.
func timed(f: Callable) -> void: var was := Vfx.slow; Vfx.slow = slow(); f.call(); Vfx.slow = was
func step(dt: float) -> void:
	if dead: _dying(dt); return
	if drunk > 0.0: drunk -= dt; if randf() < dt * 3.0: Vfx.burst("puff", head_pos(), Color("ffd98a"), 0.4)
	if Net.is_host(): _statuses(dt); _brain(dt)
	else: _follow(dt)
	timed(func() -> void: _run_attack(dt / slow()); _look(dt / slow()))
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
	for i in n: if w.elist.size() < 9 + 5 * Net.count(): w.spawn(l[randi() % l.size()], w.level.at(Vector2.from_angle(randf() * TAU) * randf_range(16.0, 28.0)))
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
		"luko", "baikal": for i in ph - 1: seq(i * 2.2, func() -> void: var an := g.randf() * TAU; var f := Vector3(cos(an), 0, sin(an)); Hazard.make(w, "tide", at_ground(-f * 36.0), f * 11.0, 1.0, 7.0, d, Color("4fb0d8"), {"gap": g.randf_range(-13, 13), "gw": 7.0}))
		"swamp": spots.call(3 + ph * 2, 0.25, func(p: Vector3) -> void: pound(p, 2.6, 1.2, d, "splash", Color("9be24a"), {"zone": "foe_rot", "snd": "splash"}))
		"mines": spots.call(4 + ph * 2, 0.2, func(p: Vector3) -> void: pound(p, 2.2, 1.15, d, "chip", Color("45e0a4"), {"sky": 1, "snd": "root"}))
		"rifei": spots.call(4 + ph * 2, 0.22, func(p: Vector3) -> void: pound(p, 2.7, 1.25, d, "frost", Color("cfe8ff"), {"sky": 1, "slow": 1.5}))
		"burnt": spots.call(3 + ph * 2, 0.25, func(p: Vector3) -> void: pound(p, 2.5, 1.15, d, "fire", Color("ff6a1e"), {"zone": "foe_fire", "burn": 1.0, "snd": "boom"}))
		"dno": for i in ph - 1: seq(i * 2.4, func() -> void: var an := g.randf() * TAU; var f := Vector3(cos(an), 0, sin(an)); Hazard.make(w, "tide", at_ground(-f * 36.0), f * 11.5, 1.0, 7.0, d, Color("4fb0d8"), {"gap": g.randf_range(-13, 13), "gw": 6.5}))
		"iriy": spots.call(4 + ph * 2, 0.2, func(p: Vector3) -> void: pound(p, 2.4, 1.1, d, "fire", Color("ffc23a"), {"sky": 1, "burn": 1.0}))
		"kapishche": for i in 1 + ph: seq(i * 0.55, func() -> void: var an := g.randf() * TAU; ray(at_ground(Vector3(cos(an), 0, sin(an)) * 30.0), atan2(cos(an), sin(an)) + g.randf_range(-0.35, 0.35), 58.0, 2.8, 1.25, d, Color("ff6a3a")))
		"nav": spots.call(5 + ph * 2, 0.16, func(p: Vector3) -> void: pound(p, 2.0, 1.0, d, "rise", Color("7dffa0"), {"slow": 1.8, "snd": "root"}))
		_: spots.call(4 + ph * 2, 0.2, func(p: Vector3) -> void: pound(p, 2.2, 1.1, d, "magic", Color("b26bff"), {"snd": "root"}))
var _env_t := 8.0
# ---------- Общие приёмы ----------
# Каждый вожак владеет частью из них. Второй голос (со второй ступени) поёт поверх главного удара.
const ARSENAL := {
	"izbushka": ["x_chase", "x_twice", "x_rain", "x_fan"], "solovey": ["x_spiral", "x_lanes", "x_twice", "x_chase"], "poloz": ["x_cross", "x_rain", "x_chase", "x_inout"], "liho": ["x_mark", "x_inout", "x_orbs", "x_twice"], "morskoy": ["x_inout", "x_orbs", "x_lanes", "x_spiral"],
	"gorynych": ["x_cross", "x_lanes", "x_chase", "x_fan"], "chudo": ["x_inout", "x_lanes", "x_rain", "x_orbs"], "zhar": ["x_spiral", "x_fan", "x_cross", "x_mark"], "viy": ["x_mark", "x_cross", "x_orbs", "x_inout"], "yasher": ["x_lanes", "x_chase", "x_orbs", "x_inout"], "idolishe": ["x_cross", "x_twice", "x_inout", "x_rain"], "koschei": ["x_spiral", "x_cross", "x_mark", "x_lanes", "x_inout"]}
const SECOND := ["x_chase", "x_orbs", "x_mark", "x_rain", "x_fan"]
var _two := 7.0
## Куда герой придёт, если не свернёт: вожак бьёт с упреждением, но не каждый раз.
func lead(p: int, t: float) -> Vector3:
	if not w.heroes.has(p): return super.hero_at(p)
	var h: Hero = w.heroes[p]; return h.global_position + (Vector3(h.velocity.x, 0, h.velocity.z) * t).limit_length(7.0)
func hero_at(p: int) -> Vector3: return lead(p, [0.1, 0.18, 0.26][clampi(phase, 1, 3) - 1] if int(w.time * 1.7) % 2 != 0 else 0.0)
func _args() -> Array: return [lead(target.peer, 0.08 + 0.07 * phase) if target is Hero else tpos(), target.peer if target is Hero else -1, randi() % 100000]
## Кольцо: бьёт всё от r0 до r1, посередине безопасно.
func donut(c: Vector3, r0: float, r1: float, t: float, d: float, col: Color) -> void:
	Vfx.warn_hole(c, r0, r1, t); seq(t, func() -> void:
		Vfx.ring(c, r1, col, 0.45, 0, 2.4); Sfx.at("slam", c, 3.0, 0.8); Game.shake_at(c, 0.5, 40.0); for i in 14: var an := i * TAU / 14.0; Vfx.burst("fire" if i % 2 else "dust", at_ground(c + Vector3(cos(an), 0, sin(an)) * randf_range(r0 + 1.0, r1 - 1.0)) + Vector3(0, 0.5, 0), col, 2.2)
		var q := w.me.global_position - c; q.y = 0.0; if w.me.ok() and q.length() > r0 + 0.2 and q.length() < r1: w.me.hurt(d, c, {"push": -7.0, "once": 43}))
## Всё поле под ударом, кроме островков.
func flood(isles: Array, r: float, t: float, d: float, col: Color) -> void:
	for p: Vector3 in isles: Vfx.ring(p, r, Color("7dff9a"), t + 0.3, 2, 2.4); Vfx.burst("rise", p, Color("7dff9a"), 2.0)
	Vfx.ring(at_ground(Vector3.ZERO), 46.0, Color("ff3b26"), t, 1, 0.75); Sfx.at("rumble", global_position, 6.0, 0.8)
	seq(t, func() -> void:
		Game.shake_at(global_position, 0.9, 70.0); Sfx.play("boom", 0.0, 0.7); for i in 26: Vfx.burst("fire" if i % 2 else "splash", at_ground(Vector3(randf_range(-34, 34), 0, randf_range(-34, 34))) + Vector3(0, 0.6, 0), col, 3.0)
		if w.me.ok() and not isles.any(func(p: Vector3) -> bool: return Vector2(p.x - w.me.global_position.x, p.z - w.me.global_position.z).length() < r + 0.3): w.me.hurt(d, w.me.global_position + Vector3(0.1, 0, 0), {"push": 4.0, "once": 44}))
## soft: приём звучит вторым голосом и бьёт слабее.
func common(k: String, a: Array, soft: bool) -> void:
	var tp: Vector3 = a[0]; var who := int(a[1]); var g := RandomNumberGenerator.new(); g.seed = int(a[2]); var d := dmg() * (0.6 if soft else 0.9); var col: Color = def.blood; var c := at_ground(global_position); var ph := phase; var q := tp - c; var an := atan2(-q.x, -q.z)
	if not soft: Sfx.at("roar", center(), 2.0, 1.25)
	match k:
		"x_cross": # крест из полос, потом ещё раз со сдвигом
			var n := 4 + 2 * int(ph > 1); var m := 1 + ph; if not soft: busy(1.5 + m * 0.95)
			for r in m: seq(0.2 + r * 0.95, func() -> void: for i in n: ray(c, an + i * TAU / n + r * PI / n, 40.0, 3.0, 1.0, d, col))
		"x_inout": # сперва прочь, потом назад, вплотную
			var m := 1 + ph; if not soft: busy(1.0 + m * 1.7)
			var first := g.randi() % 2
			for r in m: seq(r * 1.7, func() -> void:
				if (r + first) % 2 == 0: Vfx.warn(c, 9.5, 1.45); seq(1.45, func() -> void: Vfx.ring(c, 10.5, col, 0.4, 0, 2.4); Vfx.burst("dust", c, col, 3.0); Sfx.at("slam", c, 5.0, 0.7); Game.shake_at(c, 0.6, 40.0); w.foe_blast(c, 9.5, d, {"push": 9.0, "tall": 4.0}))
				else: donut(c, 9.0, 34.0, 1.5, d, col))
		"x_chase": # удары идут по следу и наперерез
			var n := 4 + 2 * ph; if not soft: busy(1.2 + n * 0.36)
			for i in n: seq(i * 0.36, func() -> void: pound(at_ground(lead(who, 0.0 if i % 2 == 0 else 0.45)), 2.5, 0.85, d * 0.8, "magic", col, {"snd": "root"}))
		"x_lanes": # полосы через всё поле, проход один
			var m := ph; if not soft: busy(1.4 + m * 1.45)
			for r in m: seq(r * 1.45, func() -> void:
				var b := an + (PI * 0.5 if r % 2 else 0.0) + g.randf_range(-0.2, 0.2); var f := Vector3(-sin(b), 0, -cos(b)); var sd := f.cross(Vector3.UP); var free := g.randi_range(-3, 3); Sfx.at("wind", center(), 3.0, 0.7)
				for i in range(-5, 6): if i != free and i != free + (4 if free < 0 else -4): ray(at_ground(sd * i * 5.6 - f * 40.0), b, 80.0, 5.4, 1.3, d, col))
		"x_spiral": # закрученный веер медленных снарядов
			var n := 16 + 7 * ph; var ar := 2 + int(ph > 1); if not soft: busy(0.9 + n * 0.11)
			for i in n: seq(0.4 + i * 0.11, func() -> void:
				if i % 4 == 0: Sfx.at("cast_foe", center(), -5.0, 1.3)
				for z in ar: var b := an + i * 0.27 + z * TAU / ar; w.foe_shot(c + Vector3(-sin(b), 0, -cos(b)) * (rad + 0.6) + Vector3(0, 1.0, 0), Vector3(-sin(b), 0, -cos(b)) * 11.5, d * 0.55, col, 0.85, {"life": 4.2}))
		"x_fan": # два веера со сдвигом: щель меняется
			var m := 1 + ph; if not soft: busy(1.0 + m * 0.7)
			for r in m: seq(0.4 + r * 0.7, func() -> void: var f := center(); var b := (lead(who, 0.1) + Vector3(0, 0.9, 0) - f).normalized(); Sfx.at("cast_foe", f, 0.0, 0.9); for i in 9: w.foe_shot(f + b * rad, b.rotated(Vector3.UP, (i - 4) * 0.23 + (0.115 if r % 2 else 0.0)) * 16.0, d * 0.5, col, 0.7, {"life": 3.2}))
		"x_twice": # замах обманный: второй удар ловит того, кто ушёл рано
			var m := 1 + ph; if not soft: busy(0.9 + m * 1.45)
			for r in m: seq(r * 1.45, func() -> void: var p := at_ground(lead(who, 0.1)); pound(p, 4.0, 0.85, d, "dust", col, {"push": 7.0}); seq(0.7, func() -> void: pound(at_ground(lead(who, 0.3)), 3.0, 0.75, d * 0.8, "fire", col, {"push": 5.0})))
		"x_rain":
			var n := 9 + 5 * ph; if not soft: busy(1.4 + n * 0.12)
			for i in n: seq(i * 0.12, func() -> void: pound(at_ground(lead(who, 0.4) if i % 5 == 0 else Vector3(g.randf_range(-24, 24), 0, g.randf_range(-24, 24))), 2.6, 1.15, d * 0.8, "fire", col, {"sky": 1}))
		"x_orbs": # медленные шары гонятся и рвутся
			var n := 2 + ph; if not soft: busy(1.8)
			for i in n: seq(0.3 + i * 0.25, func() -> void: var b := an + (i - n * 0.5) * 0.7; var l := w.alive_heroes(); var s := w.foe_shot(center() + Vector3(0, 1.0, 0), Vector3(-sin(b), 0.1, -cos(b)) * (7.5 + ph), d * 0.8, col, 1.5, {"homing": 1.15, "life": 6.0, "blast": 2.4, "trail": "puff"}); s.target = l[i % l.size()] if l.size() > 0 else null; Sfx.at("cast_foe", center(), 0.0, 0.7))
		"x_mark": # метка на каждом: унеси её от друзей
			if not soft: busy(2.6)
			for h: Hero in w.alive_heroes(): var o := Vfx.ring(h.global_position, 4.2, Color("ff3b26"), 2.3, 1, 1.7); o.follow = h; seq(2.3, func() -> void: if is_instance_valid(h): var p := h.global_position; Vfx.warn(p, 4.2, 0.38); seq(0.38, func() -> void: Vfx.explosion(p + Vector3(0, 0.6, 0), 4.2, col); Sfx.at("boom", p, 2.0, 1.1); Vfx.ring(p, 4.6, col, 0.4, 0, 2.4); w.foe_blast(p, 4.2, d * 1.1, {"push": 9.0})))
## Шаг на двух ногах: общий для человекоподобных вожаков.
func gait(ph: float, a: float, crouch: float = 0.0, st: float = 0.6) -> void:
	var q := sin(ph); rig.s("thigh_l", q * st * a + 0.06 + 0.6 * crouch); rig.s("thigh_r", -q * st * a + 0.06 + 0.6 * crouch); rig.s("shin_l", -maxf(cos(ph), 0.0) * 0.9 * a - 0.1 - 1.1 * crouch); rig.s("shin_r", -maxf(-cos(ph), 0.0) * 0.9 * a - 0.1 - 1.1 * crouch); rig.s("foot_l", 0.5 * crouch); rig.s("foot_r", 0.5 * crouch)

func build() -> void:
	super.build(); st_t = intro; rage = (1.25 if int(w.desc.heat) >= 5 else 1.0) * (1.0 + 0.07 * (Net.count() - 1)); bound = 14.0; yaw = 0.0; var c := w.level.at(Vector2.ZERO); look_at_flat(w.me.global_position)
	Game.ui.banner(def.name, def.sub); Sfx.play("boss", 0.0); w.later(0.4, func() -> void: Game.shake_at(c, 0.8, 80.0)); Sfx.boss_music(type); Sfx.heat = 0.3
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
	_add_t -= dt; if _add_t <= 0.0: _add_t = 33.0 - 4.0 * phase; adds(phase + Net.count())
	if phase > 1: _env_t -= dt; if _env_t <= 0.0: _env_t = 18.0 - 2.5 * phase; Net.ev("h_atk", [id, "env", _args()])
	if phase > 2: # второй голос поёт только на последней ступени
		_two -= dt
		if _two <= 0.0:
			_two = randf_range(11.0, 15.0)
			var l: Array = (ARSENAL[type] as Array).filter(func(x: String) -> bool: return x in SECOND)
			if l.is_empty(): l = ["x_chase"]
			Net.ev("h_atk", [id, l[randi() % l.size()], _args() + [1]])
	timed(func() -> void: think(dt / slow()))
func think(_dt: float) -> void: pass
var _spoke := false
func attack(k: String, a: Array) -> void: timed(_attack.bind(k, a))
func _attack(k: String, a: Array) -> void:
	if k == "phase" or not _spoke or type != "yasher" and randf() < 0.1: _spoke = true; Voice.boss(self, -1, "2" if phase > 1 or k == "phase" else "")
	if k == "phase": phase = a[0]; Sfx.heat = maxf(Sfx.heat, [0.3, 0.65, 1.0][clampi(phase, 1, 3) - 1]); Game.ui.banner("", ("%s в ярости" if phase == 2 else "%s бьётся насмерть") % def.name); w.wave(at_ground(global_position), 30.0, 12.0, dmg() * 0.6, def.blood); Sfx.at("roar", center(), 6.0, 0.85); Vfx.ring(global_position, 18.0, def.blood, 1.2); Game.shake_at(center(), 0.9, 60.0)
	elif k == "cancel": pass
	elif k == "env": env(a)
	elif k.begins_with("x_"): common(k, a, a.size() > 3)
	else: play(k, a)
func play(_k: String, _a: Array) -> void: pass
var _tries := 0
## Выбрать удар, не повторяя прошлый.
func choose(l: Array) -> void:
	var o := l.filter(func(x: String) -> bool: return x != last); if o.is_empty(): o = l
	if _tries > 0 and randf() < [0.34, 0.42, 0.46][clampi(phase, 1, 3) - 1]: _tries = 0; var x: Array = ARSENAL[type]; last = x[randi() % x.size()]
	else: _tries += 1; last = o[randi() % o.size()]
	Net.ev("h_atk", [id, last, _args()])
func busy(t: float) -> void: rest_t = t / minf(rage, 1.1); atk = "x"; wind = 0.0; wind_t = 99.0
func _run_attack(dt: float) -> void: if atk != "": wind += dt; if wind >= rest_t: atk = ""; cd = randf_range(0.8, 1.3) / rage * [1.0, 0.85, 0.7][clampi(phase, 1, 3) - 1]; if randf() < [0.0, 0.1, 0.2][clampi(phase, 1, 3) - 1]: cd = 0.15
func at_ground(p: Vector3) -> Vector3: p = Vector3(p.x, 0, p.z).limit_length(w.level.R - 8.0); p.y = w.level.height(p.x, p.z); return p
## Удар, поверх которого другого не начнут.
func hold(t: float) -> void: busy(1.0); rest_t = t
func isles(g: RandomNumberGenerator, n: int = 3) -> Array:
	var l := []
	for i in n: var an := g.randf() * TAU; l.append(at_ground(Vector3(cos(an), 0, sin(an)) * g.randf_range(6.0, 24.0)))
	return l
func seq(t: float, f: Callable) -> void: w.later(t, func() -> void: if not dead: f.call())
func die(dir: Vector3) -> void:
	dead = true; knock = Vector3.ZERO; vy = 0.0; _dir = dir; Sfx.at("roar", center(), 6.0, 0.7); Sfx.heat = 0.0; w.waves.clear(); w.later(2.5, func() -> void: if not w.elist.any(func(e: Enemy) -> bool: return e.is_boss() and not e.dead): Sfx.theme(Data.BIOMES[w.desc.biome].music)); get_tree().call_group("hazard", "fade")
	for i in 9: w.later(i * 0.22, func() -> void: var c := part_pos(randi() % parts.size()) if is_instance_valid(self) and not gone else global_position; Vfx.explosion(c, randf_range(2.5, 5.0), def.blood); Sfx.at("boom", c, 0.0, randf_range(0.8, 1.2)))
	Game.slow(0.25, 1.1); w.later(0.7, func() -> void: Voice.boss(self, -1, "_end"))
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
