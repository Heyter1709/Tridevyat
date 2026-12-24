class_name Director
extends Node
## Ведущий вылазки. Есть только у хозяина: рождает нечисть, ведёт главное дело, будит врата.
## Земля раскрывается по частям (obj.act): 0 разведка до сторожевого огня, 1 главное дело, 2 дойти до врат, 3 держать врата, 4 путь открыт.
var w: World
var on := false
var t := 0.0
var wave := 9.0
var done := false
var idol: Enemy                ## кого охраняем: идол или печь
var idol_on := false
var idol_t := 0.0
var hunt: Enemy
var bell_t := 0.0
var bell_pos := Vector3.ZERO
var rng := RandomNumberGenerator.new()
var _over := 0.0
var _boss_spawned := false
var _obj := {}
var _threat := 0
var _event := 100.0
var _fill := []
var _carry := {}               ## игрок -> какой уголь несёт
var _road := PackedVector2Array()
var _ri := 0
var _tick := 0.0
var _hearts := {}
var _rest := 0.0
var _broken := 0.0
var _far := {}

func depth() -> int: return int(w.desc.depth)
func pts() -> Array: return w.deeds.main.pts
func many() -> float: return 1.0 + 0.57 * Data.crew(depth(), Net.count())
func begin() -> void:
	rng.randomize(); on = w.desc.kind != "hub"
	if not on: return
	var k := String(w.desc.objective); _event = rng.randf_range(80.0, 130.0)
	if k == "boss": wave = 9999.0; _push({"k": k, "n": 0, "max": 1, "done": false, "act": 1}); return
	if k == "arena": wave = 6.0; _push({"k": k, "n": 0, "max": 5, "done": false, "act": 1, "left": 0, "rest": 12.0}); _rest = 12.0; return
	var mx: int = {"slay": pts().size(), "hearts": pts().size(), "defend": 75, "feathers": pts().size(), "hunt": pts().size(), "seals": pts().size(), "coals": mini(2 + Net.count(), 6), "escort": 100}[k]
	var st := []; for i in pts().size(): st.append(false)
	_push({"k": k, "n": 0, "max": mx, "done": false, "act": 0, "st": st, "left": 0, "g": 0.0, "thr": 0}); wave = 14.0
func _push(d: Dictionary) -> void: _obj = d; Net.ev("h_obj", [d.duplicate(true)])

# ---------- Кого звать ----------
func _pick() -> String:
	var e: Dictionary = (Data.BIOMES[w.desc.biome].enemies as Dictionary).duplicate(); var lv := depth() + int(t / 150.0)
	for k: String in e.keys():
		var df: Dictionary = Data.ENEMIES[k]
		if int(df.get("from", 0)) > lv: e.erase(k)
		elif float(df.cost) >= 3.5 and depth() == 0 and t < 50.0: e[k] = float(e[k]) * 0.4
	return Data.pick_weighted(e, rng)
func heavy() -> String:
	var l: Array = (Data.BIOMES[w.desc.biome].enemies as Dictionary).keys().filter(func(k: String) -> bool: return float(Data.ENEMIES[k].cost) >= 2.6 and int(Data.ENEMIES[k].get("from", 0)) <= depth() + 1)
	return l[rng.randi() % l.size()] if l.size() > 0 else "volkolak"
func _elem() -> String: return ["fire", "frost", "storm", "rot"][rng.randi() % 4]
func _born(p: Vector3, ty: String = "") -> void:
	if ty == "": ty = _pick()
	var ec := (0.04 + 0.015 * depth() + 0.012 * minf(_threat, 8.0) + 0.02 * (Net.count() - 1)) * w.om("elite") * (2.0 if int(w.desc.heat) >= 3 else 1.0); w.spawn(ty, p, ["fire", "frost", "storm", "rot", "gold"][rng.randi() % 5] if rng.randf() < ec else "")
	if ty == "zlyden": for i in 3: w.spawn("zlyden", p + Vector3(rng.randf_range(-1.8, 1.8), 0, rng.randf_range(-1.8, 1.8)))
func alive() -> int:
	var n := 0
	for e in w.elist: if not e.dead and e.def.ai != "static" and not e.asleep: n += 1
	return n
static var few := 1.0         ## проверкам: доля обычного напора
func cap() -> int: return mini(int(few * (18.0 + depth() * 2.1 + minf(_threat, 8.0) * 1.7) * (1.0 + 0.37 * Data.crew(depth(), Net.count())) * sqrt(w.om("count"))), 80)
func budget() -> float: return (4.7 + depth() * 1.0 + _threat * 0.9) * many() * w.om("count") * few
## Выпустить стаю вокруг точки.
func surge(c: Vector3, b: float, near: float = 16.0, away: float = 27.0) -> void:
	b *= many() * (1.0 + 0.07 * depth()); var a := rng.randf() * TAU; var lim := cap() + int(9 * few)
	while b > 0.0 and alive() < lim:
		var ty := _pick(); b -= float(Data.ENEMIES[ty].cost); var r := rng.randf_range(near, away); var an := a + rng.randf_range(-1.0, 1.0); var p := Vector2(c.x + cos(an) * r, c.z + sin(an) * r)
		_born(w.level.at(p) if w.level.walkable(p) and p.length() < w.level.R else w.level.spawn_point(c, near, away + 2.0, rng), ty)
## Погоня: лихие тяжеловесы, по одному на каждого в артели.
func _posse(c: Vector3) -> void:
	for i in Net.count(): w.spawn(heavy(), w.level.spawn_point(c, 20.0, 30.0, rng), _elem())
	Net.ev("h_msg", ["По вашему следу", "Лихой отряд уже близко" if Net.count() > 1 else "Лихой боец уже близко"])
func bell(p: Vector3) -> void: bell_t = 38.0; bell_pos = p; wave = 0.5; Net.ev("h_msg", ["Вечевой колокол", "Продержитесь 38 секунд"])

# ---------- Ход ----------
func _process(dt: float) -> void:
	if not on or Game.state != "stage": return
	t += dt; var hs := w.alive_heroes()
	if w.omen.has("storm") and not done: w._storm(dt)
	if hs.is_empty():
		_over += dt; if _over > 2.2: on = false; Game.finish("lose")
		return
	_over = 0.0
	if w.desc.kind == "boss":
		if t > 2.5 and not _boss_spawned: _boss_spawned = true; w.spawn(Data.BIOMES[w.desc.biome].boss, w.level.at(Vector2(0, -8)))
		return
	var n := alive(); Sfx.heat = clampf(n / 14.0, 0.0, 1.0)
	if _obj.k == "arena": _arena(dt, n); return
	var th := int(t / 110.0)
	if th > _threat:
		_threat = th; _obj.thr = th; _push(_obj)
		if th <= 6 and not done: Net.ev("h_msg", ["Ночь сгущается", "Нечисти всё больше" if th != 4 else "Нечисть крепнет, а добычи с неё всё меньше"])
		if not done and few >= 1.0 and th >= 2 and (Net.count() > 2 or th % 2 == 0): _posse((hs[rng.randi() % hs.size()] as Hero).global_position)
	var act := int(_obj.act); var tense := idol_on or bell_t > 0.0 or act == 3 or w.moon > 0.0; var calm := 0.62 if act == 0 or act == 2 else (0.5 if act >= 4 else 1.0)
	wave -= dt * (1.75 if tense else calm)
	if wave <= 0.0 and n < cap() + (8 if tense else 0):
		wave = maxf(10.5 - depth() * 0.3 - _threat * 0.4, 5.5); var c: Vector3 = (hs[rng.randi() % hs.size()] as Hero).global_position
		if bell_t > 0.0: c = bell_pos
		elif idol_on and is_instance_valid(idol): c = idol.global_position
		elif act == 3: c = w.level.at(w.level.pois.portal)
		surge(c, budget() / many() / (1.0 + 0.07 * depth()), 19.0, 31.0)
	if bell_t > 0.0: bell_t -= dt; if bell_t <= 0.0: Net.ev("h_msg", ["Колокол смолк", "Награда каждому"]); Net.ev("h_loot", [bell_pos + Vector3(0, 1.0, 0), 3])
	_event -= dt
	if _event <= 0.0 and act < 3 and not idol_on and bell_t <= 0.0:
		_event = rng.randf_range(120.0, 170.0)
		if rng.randf() < 0.55 or t < 100.0: w.deeds.goblin()
		else: Net.ev("h_moon", [45.0])
	_cull(dt)
	match act:
		1: _main(dt)
		3: _gate(dt)
## Отставшая нечисть не тратит силы компьютера: исчезает вдали и вернётся с новой стаей.
func _cull(dt: float) -> void:
	_tick -= dt
	if _tick > 0.0: return
	_tick = 1.0; var hs := w.alive_heroes()
	for e in w.elist.duplicate():
		if e.dead or e.def.ai == "static" or e.asleep or e.pack >= 0 or e.elite != "" or e == hunt or e.is_boss() or e.type in ["goblin", "voevoda"]: continue
		var m := 1e9; for h: Hero in hs: m = minf(m, h.global_position.distance_to(e.global_position))
		var q := float(_far.get(e.id, 0.0)); q = q + 1.0 if m > 62.0 else 0.0; _far[e.id] = q
		if q > 5.0: _far.erase(e.id); Net.ev("h_gone", [e.id])

func _main(dt: float) -> void:
	match String(_obj.k):
		"defend":
			if idol_on:
				idol_t += dt
				if not is_instance_valid(idol) or idol.dead: idol_on = false; _obj.on = false; _obj.n = 0; idol_t = 0.0; idol = w.spawn("idol", w.level.at(pts()[0]), "", 1.0, 1.0 + 0.35 * depth()); Net.ev("h_thing", ["idol", false]); _push(_obj); Net.ev("h_msg", ["Идол разбит", "Придётся начать заново"])
				elif int(idol_t) != int(_obj.n): _obj.n = mini(int(idol_t), int(_obj.max)); _push(_obj); if int(_obj.n) >= int(_obj.max): idol_on = false; main_done()
		"seals":
			for i in pts().size():
				if _obj.st[i]: continue
				var c := w.level.at(pts()[i]); var k := 0; var foes := 0
				for h: Hero in w.alive_heroes(): if Vector2(h.global_position.x - c.x, h.global_position.z - c.z).length() < 5.4: k += 1
				if k > 0: for e in w.elist: if not e.dead and e.def.ai != "static" and e.global_position.distance_to(c) < 4.0: foes += 1
				var was: float = _fill[i]; var v := clampf(was + dt * (1.0 + 0.35 * (k - 1)) / (24.0 * (1.0 + 0.22 * mini(foes, 7))) if k > 0 else was - dt / 90.0, 0.0, 1.0); _fill[i] = v
				if k > 0 and int(was * 5.0) != int(v * 5.0) and v < 1.0: surge(c, 5.0 + depth() * 0.6, 15.0, 24.0)
				if int(was * 60.0) != int(v * 60.0): Net.ev_fast("h_fill", [i, v])
				if v >= 1.0: _obj.st[i] = true; _obj.n = int(_obj.n) + 1; Net.ev("h_thing", ["seal%d" % i, true]); _push(_obj); if int(_obj.n) >= int(_obj.max): main_done()
		"escort": _stove(dt)
## Печь едет к вратам, пока кто-то рядом и нечисть не облепила.
func _stove(dt: float) -> void:
	if not is_instance_valid(idol) or idol.dead: return
	var p := idol.global_position; var by := 0; var foes := 0
	for h: Hero in w.alive_heroes(): if h.global_position.distance_to(p) < 13.0: by += 1
	for e in w.elist: if not e.dead and e.def.ai != "static" and e.global_position.distance_to(p) < 4.2: foes += 1
	idol_on = by > 0; var hurt := idol.hp < idol.max_hp * 0.06
	if hurt and _broken <= 0.0: _broken = 9.0; Net.ev("h_msg", ["Печь заглохла", "Отбейте её: сама разгорится"])
	if _broken > 0.0: _broken -= dt if foes == 0 else 0.0; if _broken <= 0.0: idol.hp = idol.max_hp * 0.6; Net.ev("h_msg", ["Печь снова едет", ""])
	var sp := 0.0 if by == 0 or _broken > 0.0 else (1.2 if foes > 2 else 3.7 + 0.25 * by); idol.speed_now = sp
	if sp > 0.0 and _ri < _road.size():
		var to := _road[_ri] - Vector2(p.x, p.z)
		if to.length() < 1.0: _ri += 1
		else:
			idol.yaw = lerp_angle(idol.yaw, atan2(-to.x, -to.y), clampf(dt * 2.4, 0, 1)); var q := Vector2(p.x, p.z) + to.normalized() * sp * dt; idol.global_position = w.level.at(q)
	var pr := clampi(int(100.0 * _ri / maxf(_road.size(), 1.0)), 0, 100)
	if pr != int(_obj.n):
		_obj.n = pr; _push(_obj)
		if pr / 12 != _leg: _leg = pr / 12; surge(p, 6.0 + depth() * 0.7, 17.0, 27.0)
	if _ri >= _road.size(): _obj.n = 100; idol_on = false; idol.immune = true; main_done()
var _leg := 0

func _gate(dt: float) -> void:
	var c := w.level.at(w.level.pois.portal); var k := 0
	for h: Hero in w.alive_heroes(): if h.global_position.distance_to(c) < 24.0: k += 1
	if k == 0: return
	var was := int(_obj.g); _obj.g = float(_obj.g) + dt
	if int(_obj.g) != was: _push(_obj); if int(_obj.g) % 12 == 5: surge(c, 7.0 + depth() * 0.8, 15.0, 26.0)
	if float(_obj.g) >= float(_obj.gm): complete()
	elif float(_obj.g) > 8.0 and not _guard: _guard = true; w.spawn(heavy(), w.level.spawn_point(c, 12.0, 18.0, rng), _elem(), 1.6, 2.6 + 0.2 * depth()); Net.ev("h_msg", ["Страж врат", "Он не хочет вас отпускать"])
var _guard := false

# ---------- Ночь без рассвета ----------
func _arena(dt: float, n: int) -> void:
	if _rest > 0.0:
		_rest -= dt
		if int(_rest) != int(_obj.get("rest", 0.0)): _obj.rest = maxf(ceilf(_rest), 0.0); _push(_obj)
		if _rest <= 0.0:
			_obj.n = int(_obj.n) + 1; _pool = (13.0 + depth() * 2.2 + int(_obj.n) * 5.0) * many(); wave = 0.0; _threat = int(_obj.n) + depth() / 2; _push(_obj); Net.ev("h_msg", ["Натиск %d" % (int(_obj.n) + int(Game.run.get("waves", 0))), "Отбейтесь"])
			if int(_obj.n) % 5 == 0: _mini = w.spawn(heavy(), w.level.spawn_point((w.alive_heroes()[0] as Hero).global_position, 16.0, 24.0, rng), _elem(), 1.7, 3.4 + 0.25 * depth())
		return
	if done: return
	wave -= dt; var hs := w.alive_heroes()
	if _pool > 0.0 and wave <= 0.0 and n < cap(): wave = 3.4; var b := minf(_pool, budget() * 1.15); _pool -= b; surge((hs[rng.randi() % hs.size()] as Hero).global_position, b / many() / (1.0 + 0.07 * depth()), 17.0, 28.0)
	if int(_obj.left) != n: _obj.left = n; _push(_obj)
	if _pool <= 0.0 and n <= 0:
		Net.ev("h_loot", [(hs[rng.randi() % hs.size()] as Hero).global_position + Vector3(0, 1.2, 0), 2 if int(_obj.n) % 5 != 0 else 4]); Net.ev("h_revive_all")
		if int(_obj.n) >= int(_obj.max): complete()
		else: _rest = 14.0; _obj.rest = 14.0; _push(_obj); Net.ev("h_msg", ["Натиск отбит", "Следующий через 14 секунд"])
var _pool := 0.0
var _mini: Enemy

# ---------- Перемены ----------
func light(p: Vector3) -> void:
	if int(_obj.act) != 0: return
	Net.ev("h_thing", ["beacon", true]); wave = 5.0; surge(p, 5.0 + depth() * 0.5, 18.0, 27.0); var P := pts()
	match String(_obj.k):
		"hearts": for i in P.size(): var e := w.spawn("heart", w.level.at(P[i])); _hearts[e.id] = i
		"defend": idol = w.spawn("idol", w.level.at(P[0]), "", 1.0, 1.0 + 0.35 * depth())
		"escort":
			_road = w.level.path(P[0], w.level.pois.portal); idol = w.spawn("pech", w.level.at(P[0]), "", 1.0, 1.0 + 0.35 * depth())
			while _road.size() > 1 and _road[-1].distance_to(w.level.pois.portal) < 6.0: _road.resize(_road.size() - 1)
	for i in P.size(): _fill.append(0.0)
	_obj.act = 1; _obj.left = w.deeds.slay_left() if _obj.k == "slay" else 0; w.later(2.4, func() -> void: _push(_obj))
func camp_left() -> void: _obj.left = w.deeds.slay_left(); _push(_obj)
func camp_done(i: int) -> void:
	if done or _obj.st[i]: return
	_obj.st[i] = true; _obj.n = int(_obj.n) + 1; _obj.left = w.deeds.slay_left(); _push(_obj); Net.ev("h_loot", [w.level.at(pts()[i]) + Vector3(0, 1.2, 0), 1]); Net.ev("h_msg", ["Стан разорён", "Осталось: %d" % (int(_obj.max) - int(_obj.n)) if int(_obj.n) < int(_obj.max) else ""])
	if int(_obj.n) >= int(_obj.max): main_done()

func on_death(e: Enemy) -> void:
	if not on: return
	if e.is_boss(): complete(); return
	if w.deeds: w.deeds.on_death(e)
	if done: return
	if _hearts.has(e.id): _obj.st[_hearts[e.id]] = true; _obj.n = int(_obj.n) + 1; _push(_obj); Net.ev("h_msg", ["Сердце разбито", "Осталось: %d" % (int(_obj.max) - int(_obj.n)) if int(_obj.n) < int(_obj.max) else "Земля вздохнула"]); if int(_obj.n) >= int(_obj.max): main_done()
	if e == hunt: hunt = null; Net.ev("h_loot", [e.global_position + Vector3(0, 1, 0), 3]); main_done()

## Главное дело сделано: осталось дойти до врат и разбудить их.
func main_done() -> void:
	if int(_obj.act) != 1: return
	_obj.act = 2; _obj.n = _obj.max; _obj.g = 0.0; _obj.gm = 32.0 + minf(depth() * 1.5, 14.0); _push(_obj); Net.ev("h_revive_all"); Net.ev("h_reward", [w.desc.reward]); wave = maxf(wave, 8.0)
func complete() -> void:
	if done: return
	done = true; _obj.act = 4; _obj.done = true
	if w.desc.kind == "boss" or _obj.k == "arena": _obj.n = _obj.max
	_push(_obj); Net.ev("h_revive_all"); Net.ev("h_done", [w.desc.kind == "boss", int(_obj.n) if _obj.k == "arena" else 0])
	if w.desc.kind == "boss": Net.ev("h_reward", ["boss"])
	elif _obj.k == "arena": Net.ev("h_reward", [w.desc.reward]); Net.ev("h_loot", [w.level.at(w.level.pois.portal) + Vector3(0, 1.4, 0), 3])
	Net.ev("h_msg", ["Врата открыты", "Можно идти дальше или ещё погулять" if w.desc.kind == "stage" else ""])

func used(from: int, k: String, p: Vector3) -> void:
	if k.contains("#"): w.deeds.used(from, k, p); return
	match k:
		"cursed": for i in roundi((4 + depth() / 3) * many()): w.spawn(_pick(), w.level.spawn_point(p, 5.0, 10.0, rng), _elem() if i == 0 else "")
		"ambush": Net.ev("h_msg", ["Засада!", ""]); surge(p, 5.0, 5.0, 9.0)
		"beacon": light(p)
		"idol": if not idol_on and int(_obj.act) == 1 and is_instance_valid(idol): idol_on = true; idol_t = 0.0; wave = 1.0; _obj.on = true; Net.ev("h_thing", ["idol", true]); _push(_obj); Net.ev("h_msg", ["Идол пробуждается", "Не подпускайте нечисть"])
		"gate": if int(_obj.act) == 2: _obj.act = 3; wave = 2.0; _push(_obj)
		"portal": if done: Game.next_land()
		"finish": if done: Game.finish("win")
		"furnace":
			if _carry.has(from): _carry.erase(from); Net.ev("h_thing", [k, from]); _obj.n = int(_obj.n) + 1; _push(_obj); surge(p, 4.0 + depth() * 0.4, 14.0, 24.0); if int(_obj.n) >= int(_obj.max): main_done()
		"drop": if _carry.has(from): Net.ev("h_thing", [_carry[from], w.level.at(Vector2(p.x, p.z))]); _carry.erase(from)
		_:
			for th in w.things:
				if th.key != k or th.used: continue
				match th.kind:
					"feather": Net.ev("h_thing", [k, true]); _obj.st[int(k.trim_prefix("feather"))] = true; _obj.n = int(_obj.n) + 1; _push(_obj); wave = minf(wave, 1.5); surge(p, 4.0 + depth() * 0.5, 14.0, 24.0); if int(_obj.n) >= int(_obj.max): main_done()
					"track":
						Net.ev("h_thing", [k, true]); _obj.st[int(k.trim_prefix("track"))] = true; _obj.n = int(_obj.n) + 1; _push(_obj); surge(p, 4.0, 14.0, 24.0)
						if int(_obj.n) >= int(_obj.max): _beast(p)
						else: Net.ev("h_msg", ["Лихо прошло здесь", "Следы ведут дальше"])
					"coal": if not _carry.has(from): _carry[from] = k; Net.ev("h_thing", [k, from])
func _beast(p: Vector3) -> void:
	var ty: String = {"swamp": "volkolak", "mines": "rudokop", "burnt": "penek", "koschei": "mara"}[w.desc.biome]; hunt = w.spawn(ty, w.level.spawn_point(p, 17.0, 25.0, rng), _elem(), 2.1, 7.0 + 0.5 * depth()); _obj.hunt = true; _push(_obj); Net.ev("h_msg", ["Лихо!", "Одолейте зверя"])
