class_name Director
extends Node
## Ведущий вылазки. Есть только у хозяина: выпускает нечисть, ведёт главное дело, будит врата.
## Нечисть не сыплется без конца. Она стоит стаями у дел (Deeds.packs), а новая является лишь на зов:
## сторожевой огонь, часть главного дела, камень, колокол, врата. У каждого зова своя мера сил, и она кончается.
## Лихо похода (Game.ed) растёт и с землями, и со временем: кто мешкает, тому труднее.
## Ход земли (obj.act): 0 разведка, 1 главное дело, 2 дойти до врат, 3 будить врата, 4 путь открыт.
var w: World
var on := false
var t := 0.0
var done := false
var idol: Enemy                ## кого охраняем: идол или печь
var idol_on := false
var idol_t := 0.0
var hunt: Enemy
var rng := RandomNumberGenerator.new()
var sieges: Array = []         ## идущие зовы: {c, b, n, gap, t, near, away, tag}
var guards: Array = []         ## стражи врат, ещё живые
var mountain := 0              ## сколько раз потревожили Камень Горыни
var bell_t := 0.0
var bell_pos := Vector3.ZERO
var _over := 0.0
var _boss_spawned := false
var _bosses := 0
var _obj := {}
var _gob_at := 1e9
var _moon_at := 1e9
var _fill := []
var _carry := {}               ## игрок -> какой уголь несёт
var _road := PackedVector2Array()
var _ri := 0
var _tick := 0.0
var _hearts := {}
var _cried := {}
var _rest := 0.0
var _broken := 0.0
var _far := {}
var _ct_t := 0.0
var _tier := -1

## Гроши с нечисти. У каждой стаи свой кошель, и все вместе они несут в 1,6 раза больше, чем стоят все сундуки земли:
## хватит, даже если треть стай обойти. В артели сундук открывает один, а доля достаётся каждому, поэтому и гроши делятся, с запасом.
const RICH := 1.6
var _unit := 0.0               ## грошей за единицу силы у тех, кто пришёл на зов
static func share() -> float: var n := Net.count(); return 1.0 / n + (0.25 if n > 1 else 0.0)
func bill() -> float: return Thing.chest_price(depth()) * maxi((w.level.pois.get("chest", []) as Array).size(), 8)
func _purse() -> void:
	if w.desc.kind == "boss": _unit = Thing.chest_price(depth()) * 0.02 * share(); return
	var k := many() * w.om("count")
	if w.deeds == null or w.deeds.packs.is_empty(): _unit = RICH * bill() / maxf(call_size(127.0) * k, 40.0) * share(); return
	var sum := 0.0; for q: Dictionary in w.deeds.packs: sum += float(q.b)
	for q: Dictionary in w.deeds.packs: q.gold = RICH * bill() * float(q.b) / sum * share()
	_unit = 0.3 * RICH * bill() / (call_size(sum) * k) * share()
static func heft(e: Enemy) -> float: return maxf(float(e.def.get("cost", 0.0)), 0.3) * (4.0 if e.elite == "gold" else (2.0 if e.elite != "" else 1.0)) * (2.0 if e.big > 1.3 else 1.0)
func purse(e: Enemy) -> float:
	if e.is_boss(): return Thing.chest_price(depth()) * 3.0 * share()
	if float(e.def.get("cost", 0.0)) <= 0.0: return Thing.chest_price(depth()) * float(e.def.gold) / 50.0 * share()
	if e.pack >= 0: var q: Dictionary = w.deeds.packs[e.pack]; return float(q.get("gold", 0.0)) * heft(e) / maxf(float(q.get("heft", 1.0)), 0.3)
	return _unit * heft(e)
func depth() -> int: return int(w.desc.depth)
func ed() -> float: return Game.ed()
func pts() -> Array: return w.deeds.main.pts
func many() -> float: return 1.0 + 0.55 * Data.crew(depth(), Net.count())
func begin() -> void:
	rng.randomize(); on = w.desc.kind in ["stage", "boss"]; _tier = Data.menace_tier(ed())
	if not on: return
	_purse(); var k := String(w.desc.objective)
	if k == "boss": _push({"k": k, "n": 0, "max": 1, "done": false, "act": 1}); return
	if k == "arena": _push({"k": k, "n": 0, "max": 5, "done": false, "act": 1, "left": 0, "rest": 12.0}); _rest = 12.0; return
	_gob_at = rng.randf_range(70.0, 230.0) if rng.randf() < 0.7 else 1e9; _moon_at = rng.randf_range(150.0, 280.0) if rng.randf() < 0.3 and depth() > 0 else 1e9
	var mx: int = {"slay": pts().size(), "hearts": pts().size(), "defend": 75, "feathers": pts().size(), "hunt": pts().size(), "seals": pts().size(), "coals": mini(2 + Net.count(), 6), "escort": 100}[k]
	var st := []; for i in pts().size(): st.append(false)
	_push({"k": k, "n": 0, "max": mx, "done": false, "act": 0, "st": st, "left": 0, "g": 0.0})
func _push(d: Dictionary) -> void: _obj = d; Net.ev("h_obj", [d.duplicate(true)])

# ---------- Кого звать ----------
func _pick(most: float = 99.0) -> String:
	var e: Dictionary = (Data.BIOMES[w.desc.biome].enemies as Dictionary).duplicate(); var lv := ed() + 0.5
	for k: String in e.keys():
		var df: Dictionary = Data.ENEMIES[k]
		if float(df.get("from", 0)) > lv or float(df.cost) > most: e.erase(k)
		elif float(df.cost) >= 3.5 and ed() < 0.6: e[k] = float(e[k]) * 0.4
	return Data.pick_weighted(e, rng) if e.size() > 0 else "zlyden"
func heavy() -> String:
	var l: Array = (Data.BIOMES[w.desc.biome].enemies as Dictionary).keys().filter(func(k: String) -> bool: return float(Data.ENEMIES[k].cost) >= 2.4 and k != "vorozheya" and float(Data.ENEMIES[k].get("from", 0)) <= ed() + 1.0)
	return l[rng.randi() % l.size()] if l.size() > 0 else "volkolak"
func _elem() -> String: return ["fire", "frost", "storm", "rot"][rng.randi() % 4]
func elite_chance() -> float: return (0.05 + 0.03 * ed() + 0.02 * (Net.count() - 1)) * w.om("elite") * (2.0 if int(w.desc.heat) >= 3 else 1.0)
func alive() -> int:
	var n := 0
	for e in w.elist: if not e.dead and e.def.ai != "static" and not e.asleep: n += 1
	return n
static var few := 1.0         ## проверкам: доля обычного напора
func cap() -> int: return clampi(int(few * (12.0 + ed() * 2.6) * (1.0 + 0.32 * Data.crew(depth(), Net.count())) * sqrt(w.om("count"))), 1, 84)
## Обычная мера одного зова: растёт с лихом похода.
func call_size(k: float) -> float: return k * (1.0 + 0.21 * ed())
## Собрать отряд на b сил: одна главная порода, при ней немного другой. [[порода, лихость], ...]
func compose(b: float, most: float = 99.0) -> Array:
	var out := []; var a := _pick(minf(most, maxf(b * 0.6, 1.0))); var c := _pick(minf(most, maxf(b * 0.5, 1.0))); var ec := elite_chance(); var i := 0
	while b > 0.3 and i < 34:
		var ty := a if rng.randf() < 0.68 or i == 0 else c; var cost := float(Data.ENEMIES[ty].cost); i += 1
		if cost > b + 0.8: var kin: Dictionary = Data.BIOMES[w.desc.biome].enemies; ty = "zlyden" if kin.has("zlyden") else ("yashka" if kin.has("yashka") else "upyr"); cost = float(Data.ENEMIES[ty].cost)
		var el := "" if rng.randf() > ec else (["fire", "frost", "storm", "rot", "gold"][rng.randi() % 5] as String); out.append([ty, el]); b -= cost * (1.0 if el == "" else 2.0)
	return out
## Выпустить нечисть у точки: отряды одной породы вылезают из земли кучками, один за другим.
func release(c: Vector3, b: float, near: float = 15.0, away: float = 26.0, fl: int = 0) -> void:
	b *= many() * w.om("count") * few; var room := cap() + 6 - alive(); var i := 0
	while b > 0.4 and room > 0 and i < 9:
		var part := minf(b, rng.randf_range(3.0, 5.5) + 0.3 * ed()); var l := compose(part).slice(0, room); b -= part; room -= l.size(); var at := w.level.spawn_point(c, near, away, rng)
		for k in l.size(): w.later(0.35 * i + 0.14 * k, _rise.bind(at, l[k], fl))
		i += 1
func _rise(at: Vector3, q: Array, fl: int = 0) -> void:
	var p := Vector2(at.x, at.z) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.6, 3.2)
	if Game.state == "stage" and w.elist.size() < 140: w.spawn(q[0], w.level.at(p) if w.level.walkable(p) else at, q[1], 1.0, 1.0, fl)
## Зов из нескольких накатов. После последнего тишина.
func siege(c: Vector3, b: float, n: int, gap: float, tag: String = "", near: float = 16.0, away: float = 28.0) -> void: sieges.append({"c": c, "b": b, "n": n, "gap": gap, "t": 0.6, "near": near, "away": away, "tag": tag})
func calm_down(tag: String) -> void: sieges = sieges.filter(func(q: Dictionary) -> bool: return q.tag != tag)
func _sieges(dt: float) -> void:
	for q: Dictionary in sieges:
		q.t -= dt
		if q.t > 0.0 or alive() > cap(): continue
		q.t = q.gap; q.n -= 1; var c: Vector3 = q.c
		if q.tag == "idol" and is_instance_valid(idol): c = idol.global_position
		release(c, q.b, q.near, q.away)
	sieges = sieges.filter(func(q: Dictionary) -> bool: return q.n > 0)
func bell(p: Vector3) -> void: bell_t = 40.0; bell_pos = p; siege(p, call_size(6.5), 4, 8.5, "bell", 13.0, 24.0); Net.ev("h_msg", ["Вечевой колокол", "Продержитесь 40 секунд"]); Net.ev("h_say", ["bell"])

# ---------- Ход ----------
## Часы лиха идут, пока артель не отдыхает в безопасном месте.
func _clock(dt: float) -> void:
	if not w.at_ease(): Game.run.ct = float(Game.run.get("ct", 0.0)) + dt
	_ct_t -= dt
	if _ct_t > 0.0: return
	_ct_t = 2.0; Net.ev("h_clock", [float(Game.run.get("ct", 0.0)), w.at_ease()]); var k := Data.menace_tier(ed())
	if k > _tier: _tier = k; Net.ev("h_msg", [Data.MENACE[k][0], "Лихо крепнет: враги сильнее, лихих больше"])

func _process(dt: float) -> void:
	if not on or Game.state != "stage": return
	t += dt; var hs := w.alive_heroes(); _clock(dt)
	if w.omen.has("storm") and not done: w._storm(dt)
	w._sky_host(dt)
	if hs.is_empty():
		_over += dt; if _over > 2.2: on = false; Game.finish("lose")
		return
	_over = 0.0
	if w.desc.kind == "boss":
		if t > 2.5 and not _boss_spawned: _call_bosses()
		return
	var n := alive(); Sfx.heat = clampf(n / 12.0, 0.0, 1.0)
	if _obj.k == "arena": _arena(dt, n); return
	_sieges(dt); if not _brands.is_empty(): _brand(dt)
	if bell_t > 0.0: bell_t -= dt; if bell_t <= 0.0: Net.ev("h_msg", ["Колокол смолк", "Награда у колокола"]); w.reward_drop(bell_pos + Vector3(0, 1.0, 0), 3)
	var act := int(_obj.act)
	if t > _gob_at and act < 3: _gob_at = 1e9; w.deeds.goblin()
	if t > _moon_at and act < 3 and not idol_on: _moon_at = 1e9; Net.ev("h_moon", [48.0]); Net.ev("h_say", ["moon"]); siege((hs[rng.randi() % hs.size()] as Hero).global_position, call_size(5.0), 3, 13.0, "moon")
	_cull(dt)
	match act:
		1: _main(dt)
		3: _gate(dt)
func _call_bosses() -> void:
	_boss_spawned = true; var l: Array = w.desc.get("bosses", [Data.BIOMES[w.desc.biome].boss]); _bosses = l.size()
	for i in l.size(): w.spawn(l[i], w.level.at(Vector2((i - (l.size() - 1) * 0.5) * 16.0, -8)), "", 1.0, [1.0, 1.0, 0.65, 0.5][mini(l.size(), 3)]) # пара вместе крепче одного, но не вдвое
## Отставшая нечисть не тратит силы компьютера: исчезает вдали.
func _cull(dt: float) -> void:
	_tick -= dt
	if _tick > 0.0: return
	_tick = 1.0; var hs := w.alive_heroes()
	for e in w.elist.duplicate():
		if e.dead or e.def.ai == "static" or e.asleep or e.pack >= 0 or e.elite != "" or e == hunt or e.is_boss() or e.guard() or e.type in ["goblin", "voevoda"]: continue
		var m := 1e9; for h: Hero in hs: m = minf(m, h.global_position.distance_to(e.global_position))
		var q := float(_far.get(e.id, 0.0)); q = q + 1.0 if m > 66.0 else 0.0; _far[e.id] = q
		if q > 6.0: _far.erase(e.id); Net.ev("h_gone", [e.id])

func _main(dt: float) -> void:
	match String(_obj.k):
		"hearts":
			for e in w.elist: # раненое сердце кричит один раз, и на крик лезут
				if e.type == "heart" and not e.dead and e.hp < e.max_hp * 0.55 and not _cried.has(e.id): _cried[e.id] = true; Sfx.at("wail", e.center(), 2.0, 0.6); release(e.global_position, call_size(6.0), 9.0, 18.0)
		"defend":
			if idol_on:
				idol_t += dt
				if not is_instance_valid(idol) or idol.dead: idol_on = false; calm_down("idol"); _obj.on = false; _obj.n = 0; idol_t = 0.0; idol = w.spawn("idol", w.level.at(pts()[0]), "", 1.0, 1.0 + 0.35 * ed()); Net.ev("h_thing", ["idol", false]); _push(_obj); Net.ev("h_msg", ["Идол разбит", "Придётся начать заново"])
				elif int(idol_t) != int(_obj.n): _obj.n = mini(int(idol_t), int(_obj.max)); _push(_obj); if int(_obj.n) >= int(_obj.max): idol_on = false; calm_down("idol"); main_done()
		"seals":
			for i in pts().size():
				if _obj.st[i]: continue
				var c := w.level.at(pts()[i]); var k := 0; var foes := 0
				for h: Hero in w.alive_heroes(): if Vector2(h.global_position.x - c.x, h.global_position.z - c.z).length() < 5.4: k += 1
				if k > 0: for e in w.elist: if not e.dead and e.def.ai != "static" and e.global_position.distance_to(c) < 4.0: foes += 1
				var was: float = _fill[i]; var v := clampf(was + dt * (1.0 + 0.35 * (k - 1)) / (24.0 * (1.0 + 0.22 * mini(foes, 7))) if k > 0 else was, 0.0, 1.0); _fill[i] = v
				var step := int(v * 4.0) # четыре отряда на печать, не больше: уйти и вернуться новых не даст
				if k > 0 and v < 1.0 and step >= int(_cried.get(i, 0)): _cried[i] = step + 1; release(c, call_size(5.0), 13.0, 22.0)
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
		if pr / 14 > _leg: _leg = pr / 14; release(p, call_size(6.0), 16.0, 26.0)
	if _ri >= _road.size(): _obj.n = 100; idol_on = false; idol.immune = true; main_done()
var _leg := 0

# ---------- Врата ----------
## Врата просыпаются, пока артель стоит в их круге, и всё это время нечисть лезет без конца.
## От хитростей: пустой круг засыпает обратно, верхом и толпой врагов в круге дело не идёт,
## гроши и опыт дают лишь за первую меру нечисти, а кто тянет время, того давят всё сильнее.
const GATE_R := 22.0
func _gate_start() -> void:
	var c := w.level.at(w.level.pois.portal); _obj.act = 3; _obj.g = 0.0; _obj.gm = minf(46.0 + 1.6 * depth(), 66.0); _obj.gs = 1 + mountain; _push(_obj); _gt = 1.0; _gwave = 0; _gtime = 0.0; _gpay = call_size(8.0) * 6.0; Net.ev("h_say", ["gate"])
	w.later(3.2, func() -> void: for i in 1 + mountain: _guardian(c, i))
func _guardian(c: Vector3, i: int) -> void:
	var ty := heavy(); var hp := 1750.0 / float(Data.ENEMIES[ty].hp) * (1.0 + 0.62 * (Net.count() - 1)) / (1.0 + 0.42 * Data.crew(depth(), Net.count())) * (1.0 if i == 0 else 0.7); var e := w.spawn(ty, w.level.spawn_point(c, 9.0, 15.0, rng), _elem() if ed() > 1.5 or i > 0 else "", 1.9, hp * (1.0 if ed() <= 1.5 and i == 0 else 0.5), 4)
	guards.append(e.id); if i == 0: Net.ev("h_msg", ["Страж врат", "Одолейте его и держите круг"])
func _gate(dt: float) -> void:
	var c := w.level.at(w.level.pois.portal); var k := 0; var hs := w.alive_heroes()
	for h: Hero in hs: if not h.mounted and Vector2(h.global_position.x - c.x, h.global_position.z - c.z).length() < GATE_R: k += 1
	var foes := 0; for e in w.elist: if not e.dead and not e.friend() and e.def.ai != "static" and Vector2(e.global_position.x - c.x, e.global_position.z - c.z).length() < GATE_R * 0.75: foes += 1
	var full := float(_obj.g) >= float(_obj.gm); var was := int(_obj.g)
	if not full:
		_gtime += dt; _obj.g = clampf(float(_obj.g) + (dt * k / maxf(hs.size(), 1.0) / (1.0 + 0.06 * maxi(foes - 3, 0)) if k > 0 else -dt * 0.6), 0.0, float(_obj.gm))
		_empty = _empty + dt if k == 0 else 0.0; if _empty > 1.5 and _empty - dt <= 1.5: Net.ev("h_msg", ["Круг пуст", "Врата засыпают обратно"]); Net.ev("h_say", ["gate_out"])
		_gt -= dt
		if _gt <= 0.0 and alive() < cap():
			_gwave += 1; var late := maxf(_gtime / float(_obj.gm) - 1.3, 0.0); var b := call_size(6.5 + minf(_gwave * 0.35, 4.0)) * (1.0 + 0.25 * mountain) * (1.0 + minf(late * 0.6, 1.5)); _gt = maxf(7.5 - 0.12 * depth() - late * 2.0, 4.0)
			release(c, b, 14.0, 26.0, 0 if _gpay > 0.0 else 8); _gpay -= b
	if int(_obj.g) != was or full != (float(_obj.g) >= float(_obj.gm)): _push(_obj)
	if float(_obj.g) >= float(_obj.gm):
		if not full: Net.ev("h_say", ["gate_done"]); Net.ev("h_msg", ["Круг замкнулся", "Осталось добить стража" if int(_obj.gs) > 0 else ""])
		if int(_obj.gs) <= 0: complete()
var _gt := 0.0
var _gtime := 0.0
var _gwave := 0
var _gpay := 0.0
var _empty := 0.0

# ---------- Ночь без рассвета ----------
func _arena(dt: float, n: int) -> void:
	if _rest > 0.0:
		_rest -= dt
		if int(_rest) != int(_obj.get("rest", 0.0)): _obj.rest = maxf(ceilf(_rest), 0.0); _push(_obj)
		if _rest <= 0.0:
			_obj.n = int(_obj.n) + 1; _pool = call_size(12.0 + int(_obj.n) * 4.5); _pt = 0.0; _push(_obj); Net.ev("h_msg", ["Натиск %d" % (int(_obj.n) + int(Game.run.get("waves", 0))), "Отбейтесь"])
			if int(_obj.n) % 5 == 0: _guardian((w.alive_heroes()[0] as Hero).global_position, 0)
		return
	if done: return
	_pt -= dt; var hs := w.alive_heroes()
	if _pool > 0.0 and _pt <= 0.0 and n < cap(): _pt = 4.2; var b := minf(_pool, call_size(6.5)); _pool -= b; release((hs[rng.randi() % hs.size()] as Hero).global_position, b, 16.0, 27.0)
	if int(_obj.left) != n: _obj.left = n; _push(_obj)
	if _pool <= 0.0 and n <= 0 and _pt < 2.0:
		w.reward_drop((hs[rng.randi() % hs.size()] as Hero).global_position + Vector3(0, 1.2, 0), 2 if int(_obj.n) % 5 != 0 else 4); Net.ev("h_revive_all")
		if int(_obj.n) >= int(_obj.max): complete()
		else: _rest = 14.0; _obj.rest = 14.0; _push(_obj); Net.ev("h_msg", ["Натиск отбит", "Следующий через 14 секунд"])
var _pool := 0.0
var _pt := 0.0

# ---------- Перемены ----------
func light(p: Vector3) -> void:
	if int(_obj.act) != 0: return
	Net.ev("h_thing", ["beacon", true]); Net.ev("h_say", ["beacon"]); w.later(1.5, func() -> void: release(p, call_size(6.0), 15.0, 24.0)); var P := pts()
	match String(_obj.k):
		"hearts": for i in P.size(): var e := w.spawn("heart", w.level.at(P[i])); _hearts[e.id] = i
		"defend": idol = w.spawn("idol", w.level.at(P[0]), "", 1.0, 1.0 + 0.35 * ed())
		"escort":
			_road = w.level.path(P[0], w.level.pois.portal); idol = w.spawn("pech", w.level.at(P[0]), "", 1.0, 1.0 + 0.35 * ed())
			while _road.size() > 1 and _road[-1].distance_to(w.level.pois.portal) < 6.0: _road.resize(_road.size() - 1)
	for i in P.size(): _fill.append(0.0)
	_obj.act = 1; _obj.left = w.deeds.slay_left() if _obj.k == "slay" else 0; w.later(2.4, func() -> void: _push(_obj))
func camp_left() -> void: _obj.left = w.deeds.slay_left(); _push(_obj)
func camp_done(i: int) -> void:
	if done or _obj.st[i]: return
	_obj.st[i] = true; _obj.n = int(_obj.n) + 1; _obj.left = w.deeds.slay_left(); _push(_obj); w.reward_drop(w.level.at(pts()[i]) + Vector3(0, 1.2, 0), 1); Net.ev("h_msg", ["Стан разорён", "Осталось: %d" % (int(_obj.max) - int(_obj.n)) if int(_obj.n) < int(_obj.max) else ""])
	if int(_obj.n) >= int(_obj.max): main_done()

func on_death(e: Enemy) -> void:
	if not on: return
	if e.is_boss(): _bosses -= 1; if _bosses <= 0: complete()
	if e.is_boss(): return
	if guards.has(e.id):
		guards.erase(e.id); if _obj.has("gs"): _obj.gs = int(_obj.gs) - 1; _push(_obj)
		w.reward_drop(e.global_position + Vector3(0, 1, 0), 2); Net.ev("h_msg", ["Страж повержен", "Держите круг до конца" if _obj.has("gm") and float(_obj.g) < float(_obj.gm) else ""])
	if w.deeds: w.deeds.on_death(e)
	if done: return
	if _hearts.has(e.id): _obj.st[_hearts[e.id]] = true; _obj.n = int(_obj.n) + 1; _push(_obj); Net.ev("h_msg", ["Сердце разбито", "Осталось: %d" % (int(_obj.max) - int(_obj.n)) if int(_obj.n) < int(_obj.max) else "Земля вздохнула"]); if int(_obj.n) >= int(_obj.max): main_done()
	if e == hunt: hunt = null; w.reward_drop(e.global_position + Vector3(0, 1, 0), 3); main_done()

## Главное дело сделано: осталось дойти до врат и разбудить их.
func main_done() -> void:
	if int(_obj.act) != 1: return
	_obj.act = 2; _obj.n = _obj.max; _push(_obj); Net.ev("h_revive_all"); Net.ev("h_reward", [w.desc.reward])
func complete() -> void:
	if done: return
	done = true; sieges.clear(); _obj.act = 4; _obj.done = true
	if w.desc.kind == "boss" or _obj.k == "arena": _obj.n = _obj.max
	_push(_obj); Net.ev("h_revive_all"); Net.ev("h_done", [w.desc.kind == "boss", int(_obj.n) if _obj.k == "arena" else 0])
	if w.desc.kind == "boss": Net.ev("h_reward", ["boss"])
	else: w.reward_drop(w.level.at(w.level.pois.portal) + Vector3(0, 1.4, 0), 1); for i in mountain: w.reward_drop(w.level.at(w.level.pois.portal) + Vector3(i + 1.0, 1.4, 0), 3)
	if _obj.k == "arena": Net.ev("h_reward", [w.desc.reward])
	Net.ev("h_msg", ["Врата открыты", "Можно идти дальше или обойти оставшиеся места" if w.desc.kind == "stage" else ""])

func used(from: int, k: String, p: Vector3) -> void:
	if k.contains("#"): w.deeds.used(from, k, p); return
	match k:
		"cursed": release(p, call_size(6.5), 5.0, 10.0)
		"ambush": Net.ev("h_msg", ["Засада!", ""]); Net.ev("h_say", ["ambush"]); release(p, call_size(4.5), 5.0, 9.0)
		"beacon": light(p)
		"torg": Game.run.ct = float(Game.run.ct) + 120.0; Net.ev("h_clock", [Game.run.ct, false]); Net.ev("h_msg", ["Лихо довольно", "Поход стал опаснее на две минуты"])
		"idol": if not idol_on and int(_obj.act) == 1:
			if not is_instance_valid(idol) or idol.dead: idol = w.spawn("idol", w.level.at(pts()[0]), "", 1.0, 1.0 + 0.35 * ed())
			idol_on = true; idol_t = 0.0; siege(p, call_size(6.5), 7, 10.0, "idol", 16.0, 27.0); _obj.on = true; Net.ev("h_thing", ["idol", true]); _push(_obj); Net.ev("h_msg", ["Идол пробуждается", "Не подпускайте нечисть"])
		"gate": if int(_obj.get("act", 0)) == 2: _gate_start()
		"portal": if done or w.desc.kind == "rest": Game.next_land()
		"finish": if done: Game.finish("win")
		"furnace":
			if _carry.has(from): _carry.erase(from); Net.ev("h_thing", [k, from]); _obj.n = int(_obj.n) + 1; _push(_obj); release(p, call_size(4.5), 14.0, 24.0); if int(_obj.n) >= int(_obj.max): main_done()
		"drop": if _carry.has(from): Net.ev("h_thing", [_carry[from], w.level.at(Vector2(p.x, p.z))]); _carry.erase(from)
		_:
			for th in w.things:
				if th.key != k or th.used: continue
				match th.kind:
					"mount": Net.ev("h_thing", [k, true]); Net.ev("h_say", ["mount"]); mountain += 1; Net.ev("h_msg", ["Горыня услышал", "У врат выйдет ещё один страж, а добычи будет вдвое больше"])
					"brand": Net.ev("h_thing", [k, true]); Net.ev("h_say", ["brand"]); var tg := "brand_" + k; siege(p, call_size(7.0), 3, 7.0, tg, 9.0, 16.0); _brands.append({"tag": tg, "p": p, "t": 0.0}); Net.ev("h_msg", ["Бранный камень", "Три наката. Выстоите, и камень отдарится"])
					"feather": Net.ev("h_thing", [k, true]); _obj.st[int(k.trim_prefix("feather"))] = true; _obj.n = int(_obj.n) + 1; _push(_obj); release(p, call_size(4.5), 13.0, 23.0); if int(_obj.n) >= int(_obj.max): main_done()
					"track":
						Net.ev("h_thing", [k, true]); _obj.st[int(k.trim_prefix("track"))] = true; _obj.n = int(_obj.n) + 1; _push(_obj)
						if int(_obj.n) >= int(_obj.max): _beast(p)
						else: release(p, call_size(5.0), 13.0, 23.0); Net.ev("h_msg", ["Лихо прошло здесь", "Следы ведут дальше"])
					"coal": if not _carry.has(from): _carry[from] = k; Net.ev("h_thing", [k, from])
func _beast(p: Vector3) -> void:
	hunt = w.spawn(String(Data.BIOMES[w.desc.biome].get("beast", "volkolak")), w.level.spawn_point(p, 17.0, 25.0, rng), _elem(), 2.1, 7.0 + 0.5 * ed(), 4); release(p, call_size(4.0), 16.0, 25.0); _obj.hunt = true; _push(_obj); Net.ev("h_msg", ["Лихо!", "Одолейте зверя"])

# ---------- Бранные камни ----------
var _brands: Array = []
func _brand(dt: float) -> void:
	for q: Dictionary in _brands:
		if sieges.any(func(x: Dictionary) -> bool: return x.tag == q.tag): q.t = 0.0; continue
		q.t += dt; var near := w.elist.any(func(e: Enemy) -> bool: return not e.dead and not e.asleep and not e.friend() and e.def.ai != "static" and e.global_position.distance_to(q.p) < 38.0)
		if (float(q.t) > 2.5 and not near) or float(q.t) > 60.0: q.done = true; w.reward_drop((q.p as Vector3) + Vector3(0, 1.6, 0), 2); Net.ev("h_msg", ["Бой принят", "Камень отдарился"])
	_brands = _brands.filter(func(q: Dictionary) -> bool: return not q.has("done"))
