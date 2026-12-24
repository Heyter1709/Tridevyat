class_name Deeds
extends Node
## Побочные дела земли. Разметка у всех одна и та же (из зерна), ход дел ведёт хозяин и рассылает h_deed.
## st: 0 ещё не найдено, 1 найдено, 2 идёт, 3 сделано, 4 упущено
const INFO := {
	"shop": ["Лавка Баюна", "it_abacus"], "altar": ["Кровавый алтарь", "it_snakecrown"], "well": ["Колодец желаний", "it_livingwater"], "bell": ["Вечевой колокол", "it_bell"], "cursed": ["Проклятый сундук", "it_doll"],
	"cage": ["Пленник нечисти", "it_matryoshka"], "kurgan": ["Княжий курган", "it_tooth"], "race": ["Гонка на ступах", "it_carpet"], "tir": ["Скоморошье стрельбище", "it_eagle"], "choir": ["Поющие камни", "it_echo"], "champion": ["Лихой бродяга", "it_fang"], "star": ["Упавшая звезда", "it_sun"], "camp": ["Стан нечисти", "it_axe"],
}
const STONE_COL := [Color("ff6a4a"), Color("ffd23f"), Color("4ff2a2"), Color("5fb8ff")]
var w: World
var list: Array = []
var packs: Array = []            ## стаи, спящие на местах: {p, r, n, on, left, tag, lead, trophy}
var main := {"beacon": Vector2.ZERO, "pts": []}
var rng := RandomNumberGenerator.new()
var _t := 0.0
var _scan := 0.0
var _star_at := 0.0
var _rings: Array = []
var _demo := {}                  ## дело -> до какого времени камни показывают напев
var moon := 0.0

func plan() -> void:
	var g := RandomNumberGenerator.new(); g.seed = int(w.desc.seed) * 7 + 501; var L := w.level; var S: Array = L.pois.site; var sp: Vector2 = L.pois.spawn; var gate: Vector2 = L.pois.portal; var busy := {}; var dp := int(w.desc.depth); rng.randomize()

	var take := func(from: Array, a: float, b: float, kinds: Array) -> Dictionary: var i: int = L.pick_site(from, a, b, busy, g, kinds); busy[i] = true; return S[i]

	main.beacon = (take.call([sp], 40.0, 62.0, ["stones", "ruins", "graves"]) as Dictionary).p
	var pts: Array = []; var ob := String(w.desc.objective)
	var rows: Dictionary = {"slay": [3, 45.0, ["camp", "village"]], "hearts": [3, 45.0, ["graves", "stones"]], "defend": [1, 75.0, ["stones", "ruins"]], "feathers": [5, 38.0, ["ruins", "graves"]], "hunt": [3, 42.0, ["work", "ruins"]], "seals": [3, 48.0, ["stones", "graves"]], "coals": [2, 48.0, ["work", "camp"]], "escort": [1, 60.0, ["village", "camp"]]}
	var row: Array = rows.get(ob, rows.slay)
	for i in int(row[0]): var from: Array = [sp, main.beacon] + pts; pts.append((take.call(from, row[1], 200.0 if ob not in ["coals", "hunt"] else 70.0, row[2]) as Dictionary).p)
	main.pts = pts
	_add("shop", take.call([sp], 26.0, 56.0, ["village", "camp"]))
	var misc := ["altar", "well", "bell", "cursed"]; _mix(misc, g); for i in 3: _add(misc[i], take.call([sp], 25.0, 200.0, ["ruins", "graves", "work"]))
	var pool := ["cage", "kurgan", "race", "tir", "choir", "champion"]; _mix(pool, g); var want := {"cage": ["camp"], "kurgan": ["graves"], "race": ["village", "work"], "tir": ["village", "camp"], "choir": ["stones"], "champion": ["ruins", "work"]}
	for i in 4 if dp == 0 else 5: _add(pool[i], take.call([sp], 34.0, 200.0, want[pool[i]]))
	_add("star", take.call([sp], 50.0, 200.0, ["stones", "graves", "ruins"])); _star_at = g.randf_range(110.0, 210.0) if g.randf() < 0.75 else 1e9
	# остальные места заняты станами
	for i in S.size(): if not busy.has(i) and (S[i].p as Vector2).distance_to(sp) > 30.0: _add("camp", S[i])
	for d: Dictionary in list: # у каждого дела своя стая: кто хочет добра, пусть сперва разгонит сторожей
		match String(d.k):
			"cage", "camp": _pack(d.p, d.r, 9.0, d.k, "", d.id)
			"champion": _pack(d.p, d.r, 7.0, "champion", "lead", d.id)
			"altar", "cursed", "race", "tir", "choir": _pack(d.p, float(d.r) + 2.0, 6.0, "watch", "", d.id)
	_pack(main.beacon, 9.0, 5.0, "watch", "", -1)
	if ob == "slay": for i in pts.size(): _pack(pts[i], 10.0, 15.0, "slay", "elite", i, 1)
	elif ob not in ["escort", "defend"]: for i in pts.size(): _pack(pts[i], 9.0, 8.0, "guard", "", i, 1)
	for i in 3 + dp / 3: # дозоры на дорогах
		var a: Vector2 = S[g.randi() % S.size()].p; var b: Vector2 = S[g.randi() % S.size()].p; var m := (a + b) * 0.5
		if a.distance_to(b) < 90.0 and m.distance_to(sp) > 34.0 and S.all(func(q: Dictionary) -> bool: return (q.p as Vector2).distance_to(m) > 13.0) and L.walkable(m): _pack(m, 5.0, 5.0, "road", "", -1)
func _mix(a: Array, g: RandomNumberGenerator) -> void: for i in range(a.size() - 1, 0, -1): var j := g.randi() % (i + 1); var t: Variant = a[i]; a[i] = a[j]; a[j] = t
func _add(k: String, s: Dictionary) -> void: list.append({"id": list.size(), "k": k, "p": s.p, "r": float(s.r), "st": 0, "n": 0, "max": {"race": 8, "tir": 12, "choir": 3}.get(k, 1), "t": 0.0, "ex": []})
func _pack(p: Vector2, r: float, b: float, tag: String, lead: String, d: int, act: int = 0) -> void: packs.append({"p": p, "r": r, "b": b, "on": false, "left": 0, "tag": tag, "lead": lead, "d": d, "act": act})
## Святыни на тихих прогалинах: стоят поодиночке, каждая со своей сделкой.
const NOOKS := ["luck", "brand", "stall", "mount", "mena", "spirit", "riddle", "timed", "torg", "spring", "luck", "brand", "stall", "spirit"]
func nooks(add: Callable) -> void:
	var g := RandomNumberGenerator.new(); g.seed = int(w.desc.seed) * 11 + 77; var L: Array = w.level.pois.get("nook", []); var sp: Vector2 = w.level.pois.spawn; var kinds := NOOKS.duplicate(); var must := kinds.slice(0, 4); var rest := kinds.slice(4); _mix(rest, g); kinds = must + rest
	for i in mini(L.size(), kinds.size()): add.call(kinds[i], L[i], "nook%d" % i, {"t": 95.0 + (L[i] as Vector2).distance_to(sp) * 0.75} if kinds[i] == "timed" else {})
	var hv: Array = w.level.pois.get("haven", [])
	for i in hv.size():
		var c: Vector2 = hv[i]; var a := g.randf() * TAU; add.call("churok", c, "haven%d" % i); var k := 0
		for q: String in ["anvil", "lore", "spring"]: add.call(q, c + Vector2.from_angle(a + k * TAU / 3.0) * 6.0, "%s_h%d" % [q, i]); k += 1
## Расставить вещи этих дел. Зовётся у всех в одном порядке.
func place(add: Callable) -> void:
	for d: Dictionary in list:
		match String(d.k):
			"shop", "altar", "well", "bell", "cursed", "race", "tir", "kurgan", "cage": add.call(d.k, d.p, "%s#%d" % [d.k, d.id], {}, d.id)
			"choir": for i in 4: var a := i * TAU / 4.0 + 0.6; add.call("stone", d.p + Vector2(cos(a), sin(a)) * 3.6, "stone#%d#%d" % [d.id, i], {"i": i, "col": STONE_COL[i]}, d.id)
			"camp": add.call("trophy", d.p, "trophy#%d" % d.id, {}, d.id)
func thing(d: int, i: int = 0) -> Thing:
	var n := 0
	for th in w.things:
		if th.deed != d: continue
		if n == i: return th
		n += 1
	return null
func showing(id: int) -> bool: return w.time < float(_demo.get(id, 0.0))
func active() -> Dictionary:
	for d: Dictionary in list:
		if int(d.st) == 2: return d
	return {}

# ---------- Ход времени ----------
func _process(dt: float) -> void:
	if not w.ready_go or Game.state != "stage": return
	_t += dt; moon = maxf(moon - dt, 0.0)
	for d: Dictionary in list: if int(d.st) == 2 and float(d.t) > 0.0: d.t = maxf(float(d.t) - dt, 0.0)
	_spin(dt)
	if Net.is_host() and w.director: _host(dt)
func _upd(d: Dictionary, ch: Dictionary) -> void:
	if Game.dev and ch.has("st"): print("DEED %s -> %s (n %d)" % [d.k, ch.st, d.n])
	Net.ev("h_deed", [int(d.id), ch])
func _heroes_near(p: Vector2, r: float) -> int:
	var n := 0
	for h: Hero in w.alive_heroes(): if Vector2(h.global_position.x, h.global_position.z).distance_to(p) < r: n += 1
	return n

func _host(dt: float) -> void:
	_scan -= dt
	if _scan <= 0.0:
		_scan = 0.3
		for d: Dictionary in list: if int(d.st) == 0 and d.k != "star" and _heroes_near(d.p, 30.0) > 0: _upd(d, {"st": 1})
		for q: Dictionary in packs: if not q.on and int(w.obj.get("act", 0)) >= int(q.act) and _heroes_near(q.p, 78.0) > 0: _wake_pack(q)
	for d: Dictionary in list:
		var id := int(d.id)
		if d.k == "star" and int(d.st) == 0 and _t > _star_at and not w.director.done and int(w.obj.get("act", 0)) < 3: _upd(d, {"st": 2, "t": 80.0}); w.later(2.2, func() -> void: _star = w.spawn("star", w.level.at(d.p), "", 1.0, 1.0); w.director.siege(w.level.at(d.p), w.director.call_size(6.0), 5, 13.0, "star"))
		if int(d.st) != 2: continue
		match String(d.k):
			"star":
				
				if float(d.t) <= 0.0: if is_instance_valid(_star) and not _star.dead: Net.ev("h_gone", [_star.id]); _upd(d, {"st": 4}); w.director.calm_down("star")
			"race":
				if int(d.n) < (d.ex as Array).size():
					var q: Vector3 = d.ex[int(d.n)]
					for h: Hero in w.alive_heroes():
						var v := h.global_position - q
						if Vector2(v.x, v.z).length() < 3.6 and absf(v.y) < 6.0:
							_upd(d, {"n": int(d.n) + 1})
							if int(d.n) >= (d.ex as Array).size(): _upd(d, {"st": 3}); Net.ev("h_loot", [q, 2])
							break
				if int(d.st) == 2 and float(d.t) <= 0.0: _upd(d, {"st": 1, "n": 0, "ex": []}); Net.ev("h_msg", ["Не успели", "Можно попробовать ещё раз"])
			"tir":
				while int(d.n) + _tg < int(d.max) and _tg < 3: _target(d)
				if float(d.t) <= 0.0:
					for e in w.elist: if e.type == "target" and not e.dead: Net.ev("h_gone", [e.id])
					_tg = 0; if int(d.n) >= 6: _upd(d, {"st": 3}); Net.ev("h_loot", [w.level.at(d.p) + Vector3(0, 1.4, 0), 1])
					else: _upd(d, {"st": 1, "n": 0}); Net.ev("h_msg", ["Стрельбище закрыто", "Сбито мало. Попробуйте ещё раз"])
			"kurgan":
				_beat2 -= dt; if _beat2 <= 0.0 and _raised < 4: _raised += 1; _beat2 = 12.0; for i in 2 + Net.count(): w.spawn("strelec" if i == 0 else "upyr", w.level.spawn_point(w.level.at(d.p), 5.0, 9.0, rng))
	if _goblin and is_instance_valid(_goblin) and not _goblin.dead: _gob_t -= dt; if _gob_t <= 0.0: Net.ev("h_gone", [_goblin.id]); Net.ev("h_msg", ["Золотой злыдень удрал", ""]); _goblin = null
var _star: Enemy
var _beat := 0.0
var _beat2 := 12.0
var _prince: Enemy
var _tg := 0
var _goblin: Enemy
var _gob_t := 0.0
func goblin() -> void:
	var hs := w.alive_heroes(); if hs.is_empty(): return
	_goblin = w.spawn("goblin", w.level.spawn_point((hs[rng.randi() % hs.size()] as Hero).global_position, 16.0, 24.0, rng)); _gob_t = 32.0; Net.ev("h_msg", ["Золотой злыдень", "Догоните, пока не удрал с мешком"])
func _target(d: Dictionary) -> void:
	var a := rng.randf() * TAU; var r := rng.randf_range(9.0, 17.0); var p := w.level.at((d.p as Vector2) + Vector2(cos(a), sin(a)) * r); _tg += 1; w.spawn("target", p + Vector3(0, rng.randf_range(0.0, 4.2), 0))

## Поднять стаю на месте: она спит, пока её не потревожат.
func _wake_pack(q: Dictionary) -> void:
	q.on = true; var D := w.director; var b := D.call_size(float(q.b)) * D.many() * w.om("count") * Director.few; var ix := packs.find(q); var fl := 3 if q.tag == "slay" else 1; var c: Vector2 = q.p; var spent := 0
	if q.lead != "":
		var ty: String = D.heavy(); var e := w.spawn(ty, _spot(c, 2.0, 3.5), ["fire", "frost", "storm", "rot"][rng.randi() % 4], 1.45 if q.lead == "lead" else 1.2, 2.4 if q.lead == "lead" else 1.0, fl); e.pack = ix; spent += 1; b -= float(Data.ENEMIES[ty].cost); if q.lead == "lead": _lead[ix] = e.id
	for x: Array in D.compose(maxf(b, 2.0)): var e := w.spawn(x[0], _spot(c, 2.5, float(q.r) * 0.95), x[1], 1.0, 1.0, fl); e.pack = ix; spent += 1
	q.left = spent
	for i in 2: if rng.randf() < 0.6: w.spawn("keg", _spot(c, float(q.r) * 0.6, float(q.r) * 1.05))
var _lead := {}
func _spot(c: Vector2, a: float, b: float) -> Vector3:
	for i in 14: var an := rng.randf() * TAU; var p := c + Vector2(cos(an), sin(an)) * rng.randf_range(a, b); if w.level.walkable(p): return w.level.at(p)
	return w.level.at(c)

func on_death(e: Enemy) -> void:
	if e.pack >= 0:
		var q: Dictionary = packs[e.pack]; q.left = int(q.left) - 1; var d := int(q.d)
		if q.tag == "champion" and int(_lead.get(e.pack, -1)) == e.id: _upd(list[d], {"st": 3}); Net.ev("h_loot", [e.global_position + Vector3(0, 1, 0), 3]); Net.ev("h_msg", ["Лихой бродяга повержен", ""])
		if int(q.left) <= 0:
			match String(q.tag):
				"cage": _upd(list[d], {"clear": true})
				"camp": _upd(list[d], {"clear": true, "st": 3})
				"slay": w.director.camp_done(d)
		elif q.tag == "slay": w.director.camp_left()
	match e.type:
		"star": w.director.calm_down("star"); for d: Dictionary in list: if d.k == "star" and int(d.st) == 2: _upd(d, {"st": 3}); Net.ev("h_loot", [e.global_position + Vector3(0, 1.5, 0), 3])
		"target": _tg = maxi(_tg - 1, 0); for d: Dictionary in list: if d.k == "tir" and int(d.st) == 2: _upd(d, {"n": int(d.n) + 1}); if int(d.n) >= int(d.max): _upd(d, {"st": 3}); Net.ev("h_loot", [w.level.at(d.p) + Vector3(0, 1.4, 0), 2])
		"goblin": Net.ev("h_loot", [e.global_position + Vector3(0, 0.8, 0), 2]); _goblin = null
	if e == _prince: _prince = null; for d: Dictionary in list: if d.k == "kurgan" and int(d.st) == 2: _upd(d, {"st": 3}); Net.ev("h_loot", [w.level.at(d.p) + Vector3(0, 2.6, 0), 4])
func slay_left() -> int:
	var n := 0
	for q: Dictionary in packs:
		if q.tag == "slay": n += int(q.left) if q.on else roundi(float(q.b) * 0.6)
	return n

## Кто-то взялся за вещь побочного дела.
func used(from: int, key: String, p: Vector3) -> void:
	var a := key.split("#"); if a.size() < 2: return
	var d: Dictionary = list[clampi(int(a[1]), 0, list.size() - 1)]; var st := int(d.st)
	match a[0]:
		"bell": if st < 2: _upd(d, {"st": 3}); Net.ev("h_thing", [key, true]); w.director.bell(p)
		"cage": if d.get("clear", false) and st < 3: _upd(d, {"st": 3}); Net.ev("h_thing", [key, true]); w.later(1.0, func() -> void: Net.ev("h_loot", [p + Vector3(0, 1.4, 0), 2])); Net.ev("h_msg", ["Пленник на воле", "Он залечил ваши раны и оставил подарок"])
		"kurgan":
			if st < 2:
				_upd(d, {"st": 2}); Net.ev("h_thing", [key, true]); _beat2 = 9.0; _raised = 0; var th := thing(d.id); var q := th.global_position + th.fwd() * 5.2
				w.later(0.9, func() -> void: _prince = w.spawn("voevoda", w.level.at(Vector2(q.x, q.z)), "frost", 1.5, 3.0 + 0.2 * w.director.depth()); for i in 3 + Net.count(): w.spawn("upyr", w.level.spawn_point(p, 5.0, 9.0, rng)))
		"race":
			if st < 2: _upd(d, {"st": 2, "n": 0, "ex": _track(d.p), "t": 40.0})
		"tir": if st < 2: _tg = 0; _upd(d, {"st": 2, "n": 0, "t": 32.0})
		"stone":
			var i := int(a[2])
			if st < 2: _upd(d, {"st": 2, "n": 0, "t": 0.0, "ex": _tune(0)}); _pos = 0; return
			if st != 2 or showing(int(d.id)): return
			if int(d.ex[_pos]) == i:
				_pos += 1; Net.ev("h_thing", [key, 1.0])
				if _pos >= (d.ex as Array).size():
					_pos = 0; var n := int(d.n) + 1
					if n >= 3: _upd(d, {"st": 3, "n": 3}); w.later(0.6, func() -> void: Net.ev("h_loot", [w.level.at(d.p) + Vector3(0, 1.2, 0), 3]))
					else: _upd(d, {"n": n, "ex": _tune(n)})
			else:
				_pos = 0; Net.ev("h_thing", [key, -1.0]); Net.ev("h_msg", ["Не тот напев", "Камни обозлились"]); _wrong += 1; if _wrong < 5: w.director.release(w.level.at(d.p), w.director.call_size(4.0))
				_upd(d, {"ex": _tune(int(d.n))})
var _pos := 0
var _wrong := 0
var _raised := 0
func _tune(n: int) -> Array:
	var o := []
	for i in 3 + n: o.append(rng.randi() % 4)
	return o
## Кольца гонки: по дорогам от площадки к дальним местам.
func _track(c: Vector2) -> Array:
	var L := w.level; var out := []; var from := c; var prev := c; var used_s := {}
	while out.size() < 8:
		var best := Vector2.ZERO; var bs := -1e9
		for s: Dictionary in L.pois.site:
			var q: Vector2 = s.p; var l := q.distance_to(from)
			if l < 24.0 or l > 70.0 or used_s.has(q): continue
			var sc := -absf(l - 40.0) + minf(q.distance_to(prev), 60.0) * 0.4 + rng.randf() * 12.0
			if sc > bs: bs = sc; best = q
		if bs < -1e8: best = -from * 0.6
		used_s[best] = true; var pt := L.path(from, best); var acc := 0.0
		if pt.size() < 2: from = best; if used_s.size() > 18: break
		if pt.size() < 2: continue
		for i in range(1, pt.size()): acc += pt[i].distance_to(pt[i - 1]); if acc > 17.0 and out.size() < 8: acc = 0.0; out.append(L.at(pt[i], 1.9))
		prev = from; from = best
	return out

# ---------- Общее для всех ----------
func apply(id: int, ch: Dictionary) -> void:
	if id >= list.size(): return
	var d: Dictionary = list[id]; var was := int(d.st); var wn := int(d.n); d.merge(ch, true); var st := int(d.st); var nm: String = INFO[d.k][0]; var ui := Game.ui; var p := w.level.at(d.p)
	if ch.has("clear"):
		var th := thing(id); if th: th.info["clear"] = true; Vfx.ring(th.global_position, 5.0, Color("7dffb0"), 0.7)
		if w.me.global_position.distance_to(p) < 50.0: ui.banner("Стража перебита", "Сундук ваш" if d.k == "camp" else "Откройте клетку"); Sfx.play("objective", -4.0)
		return
	if st == 1 and was == 0 and d.k != "camp": ui.toast("Найдено: %s" % nm); Sfx.play("found", -4.0)
	if st == 2 and was != 2:
		Sfx.play("deed", -2.0)
		match String(d.k):
			"star": ui.banner("Звезда падает!", "Расколите её, пока не погасла"); _fall(p)
			"race":
				ui.banner("Гонка!", "Восемь колец за 40 секунд"); _ring_nodes(d.ex); if w.me.ok() and w.me.global_position.distance_to(p) < 16.0: w.me.mount_lock = 0.0; w.me.carry_drop(); w.me.set_mount(true)
			"tir": ui.banner("Стрельбище", "Двенадцать мишеней за 32 секунды")
			"kurgan": ui.banner("Княжий курган", "Одолейте мёртвого князя")
			"choir": ui.banner("Поющие камни", "Запомните напев и повторите его")
	if d.k == "choir" and ch.has("ex") and st == 2: _show_tune(d, 1.2 if was != 2 else 1.5)
	if d.k == "race" and int(d.n) != wn and st == 2 and int(d.n) > 0: Sfx.play("ring", -2.0, 0.9 + 0.06 * int(d.n))
	if d.k == "race" and st != 2: for q: Dictionary in _rings: q.t = 1.0
	if st == 3 and was != 3 and d.k not in ["camp", "shop", "altar", "well", "bell", "cursed"]: Sfx.play("objective", -2.0); if d.k != "cage" and d.k != "champion": ui.banner("Дело сделано", nm)
	if st == 4: ui.banner("Звезда погасла", ""); Sfx.play("deny")
func _show_tune(d: Dictionary, wait: float) -> void:
	var ex: Array = d.ex; _demo[int(d.id)] = w.time + wait + ex.size() * 0.62 + 0.2
	for i in ex.size(): w.later(wait + i * 0.62, func() -> void: var th := thing(int(d.id), int(ex[i])); if th: th.sing(1.0))
func _fall(p: Vector3) -> void:
	w.foe_shot(p + Vector3(34, 90, 20), Vector3(-34, -90, -20) / 2.2, 0.0, Color("ffe9a0"), 3.4, {"life": 2.2, "ghost": 1, "trail": "fire", "calm": 1}).on_end = func(_q: Vector3) -> void: Vfx.explosion(p, 8.0, Color("ffd98a")); Sfx.at("boom", p, 8.0, 0.6); Game.shake_at(p, 1.0, 120.0); Vfx.ring(p, 34.0, Color("ffe9a0"), 1.4)
	Sfx.play("whoosh_star", 0.0)
func _ring_nodes(ex: Array) -> void:
	for q: Dictionary in _rings: (q.n as Node3D).queue_free()
	_rings = []; _rmat = (Models.prop_mat("thing") as ShaderMaterial).duplicate(); _rmat.set_shader_parameter("glow_mul", 3.0)
	for i in ex.size():
		var n := Models.inst("p_ring", Models.prop_mat("thing")); w.add_child(n); n.global_position = (ex[i] as Vector3) - Vector3(0, 1.9, 0); var a: Vector3 = ex[maxi(i - 1, 0)]; var b: Vector3 = ex[mini(i + 1, ex.size() - 1)]; var q := b - a; n.rotation.y = atan2(-q.x, -q.z); n.scale = Vector3.ONE * 1.15; _rings.append({"n": n, "t": 0.0, "i": i})
var _rmat: ShaderMaterial
func _spin(dt: float) -> void:
	if _rings.is_empty(): return
	var d := {}; for x: Dictionary in list: if x.k == "race": d = x
	for q: Dictionary in _rings:
		var n: Node3D = q.n; var cur: bool = int(d.st) == 2 and int(d.n) == int(q.i)
		if int(d.n) > int(q.i) or float(q.t) >= 1.0:
			q.t = float(q.t) + dt * 2.5; if n.visible: n.scale = Vector3.ONE * (1.15 + float(q.t) * 0.8)
			if float(q.t) >= 1.0 and n.visible: n.visible = false; Vfx.burst("magic", n.global_position + Vector3(0, 1.9, 0), Color("ffe9a0"), 2.0); Vfx.ring(n.global_position, 5.0, Color("ffe9a0"), 0.5)
		elif cur: n.scale = Vector3.ONE * (1.25 + 0.08 * sin(_t * 6.0)); if q.get("m", false) == false: q.m = true; for m in Models.meshes(n): m.material_override = _rmat
	if int(d.st) != 2 and _rings.all(func(q: Dictionary) -> bool: return not (q.n as Node3D).visible): for q: Dictionary in _rings: (q.n as Node3D).queue_free()
	if int(d.st) != 2 and _rings.all(func(q: Dictionary) -> bool: return (q.n as Node).is_queued_for_deletion()): _rings = []
