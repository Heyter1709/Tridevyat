class_name Deeds
extends Node
## Побочные дела земли. Разметка у всех одна и та же (из зерна), ход дел ведёт хозяин и рассылает h_deed.
## st: 0 ещё не найдено, 1 найдено, 2 идёт, 3 сделано, 4 упущено
const INFO := {
	"shop": ["Лавка Баюна", "it_abacus"], "altar": ["Кровавый алтарь", "it_snakecrown"], "well": ["Колодец желаний", "it_livingwater"], "bell": ["Вечевой колокол", "it_bell"], "cursed": ["Проклятый сундук", "it_doll"],
	"cage": ["Пленник нечисти", "it_matryoshka"], "kurgan": ["Княжий курган", "it_tooth"], "race": ["Гонка на ступах", "it_carpet"], "tir": ["Скоморошье стрельбище", "it_eagle"], "choir": ["Поющие камни", "it_echo"], "champion": ["Лихой бродяга", "it_fang"], "star": ["Упавшая звезда", "it_sun"], "camp": ["Стан нечисти", "it_axe"],
	"repka": ["Репка-великанша", "it_onion"], "plyas": ["Плясовой круг", "it_drum"], "ryba": ["Щучья заводь", "it_pearl"], "banya": ["Баня по-чёрному", "it_whisk"], "domovoy": ["Домовой прячется", "it_latch"],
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
var _told := false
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
	boon = boon_of(int(w.desc.seed), false)
	if boon == "shop": _add("shop", take.call([sp], 26.0, 56.0, ["village", "camp"]))
	elif boon in ["altar", "well"]: _add(boon, take.call([sp], 25.0, 200.0, ["ruins", "graves", "work"]))
	_add(["bell", "cursed"][g.randi() % 2], take.call([sp], 25.0, 200.0, ["ruins", "graves", "work"]))
	var pool := ["cage", "kurgan", "race", "tir", "choir", "champion", "repka", "plyas", "ryba", "banya", "domovoy"]; _mix(pool, g); if Game.dev and OS.get_environment("TRI_DEED") != "": pool.erase(OS.get_environment("TRI_DEED")); pool.push_front(OS.get_environment("TRI_DEED"))
	var want := {"cage": ["camp"], "kurgan": ["graves"], "race": ["village", "work"], "tir": ["village", "camp"], "choir": ["stones"], "champion": ["ruins", "work"], "repka": ["village", "work"], "plyas": ["village", "stones"], "ryba": ["ruins", "work"], "banya": ["village", "camp"], "domovoy": ["village", "ruins"]}
	for i in 3: _add(pool[i], take.call([sp], 34.0, 200.0, want[pool[i]]))
	_add("star", take.call([sp], 50.0, 200.0, ["stones", "graves", "ruins"])); _star_at = g.randf_range(110.0, 210.0) if g.randf() < 0.45 else 1e9
	var camps := 0 # станов немного: на прочих местах спят стаи без сундука, а где-то просто тихо
	for i in S.size():
		if busy.has(i) or (S[i].p as Vector2).distance_to(sp) <= 30.0: continue
		if camps < 3: camps += 1; _add("camp", S[i])
		elif g.randf() < minf(0.7 + 0.03 * dp, 1.0): _pack(S[i].p, S[i].r, 7.5, "road", "", -1)
	for d: Dictionary in list: # у каждого дела своя стая: кто хочет добра, пусть сперва разгонит сторожей
		match String(d.k):
			"cage", "camp": _pack(d.p, d.r, 9.0, d.k, "", d.id)
			"champion": _pack(d.p, d.r, 7.0, "champion", "lead", d.id)
			"altar", "cursed", "race", "tir", "choir", "plyas", "banya", "domovoy", "repka": _pack(d.p, float(d.r) + 2.0, 6.0, "watch", "", d.id)
	_pack(main.beacon, 9.0, 5.0, "watch", "", -1)
	if ob == "slay": for i in pts.size(): _pack(pts[i], 10.0, 15.0, "slay", "elite", i, 1)
	elif ob not in ["escort", "defend"]: for i in pts.size(): _pack(pts[i], 9.0, 8.0, "guard", "", i, 1)
	for i in 4 + dp / 2: # дозоры на дорогах
		var a: Vector2 = S[g.randi() % S.size()].p; var b: Vector2 = S[g.randi() % S.size()].p; var m := (a + b) * 0.5
		if a.distance_to(b) < 90.0 and m.distance_to(sp) > 34.0 and S.all(func(q: Dictionary) -> bool: return (q.p as Vector2).distance_to(m) > 13.0) and L.walkable(m): _pack(m, 5.0, 5.0, "road", "", -1)
func _mix(a: Array, g: RandomNumberGenerator) -> void: for i in range(a.size() - 1, 0, -1): var j := g.randi() % (i + 1); var t: Variant = a[i]; a[i] = a[j]; a[j] = t
func _add(k: String, s: Dictionary) -> void: list.append({"id": list.size(), "k": k, "p": s.p, "r": float(s.r), "st": 0, "n": 0, "max": {"race": 10, "tir": 12, "choir": 3, "repka": 100, "plyas": 10, "ryba": 3, "banya": 100, "domovoy": 1}.get(k, 1), "t": 0.0, "ex": []})
func _pack(p: Vector2, r: float, b: float, tag: String, lead: String, d: int, act: int = 0) -> void: packs.append({"p": p, "r": r, "b": b, "on": false, "left": 0, "tag": tag, "lead": lead, "d": d, "act": act})
## Святыни на тихих прогалинах: стоят поодиночке, каждая со своей сделкой.
const NOOKS := ["brand", "mount", "riddle", "timed", "spring"]
const NOOK_N := 4
## Места, где за плату усиливают героя и снаряжение. На одной земле такое стоит самое большее одно, и то не всегда.
const BOONS := ["shop", "stall", "anvil", "lore", "mena", "mena", "luck", "well", "altar", "spirit", "torg"]
const REST_BOONS := ["shop", "anvil", "lore", "luck", "spirit"] # котёл мены на перекрёстке стоит всегда
const BOON_P := 0.55
const REST_P := 0.8            ## на перекрёстке между местностями везёт чаще
var boon := ""
static func boon_of(sd: int, rest: bool) -> String:
	if Game.dev and OS.get_environment("TRI_BOON") != "": return OS.get_environment("TRI_BOON").replace("нет", "")
	var g := RandomNumberGenerator.new(); g.seed = hash([sd, "boon"]); var l := REST_BOONS if rest else BOONS
	return l[g.randi() % l.size()] if g.randf() < (REST_P if rest else BOON_P) else ""
func nooks(add: Callable) -> void:
	var g := RandomNumberGenerator.new(); g.seed = int(w.desc.seed) * 11 + 77; var L: Array = w.level.pois.get("nook", []); var sp: Vector2 = w.level.pois.spawn; var kinds := NOOKS.duplicate(); _mix(kinds, g)
	for i in mini(L.size() - 1, NOOK_N): add.call(kinds[i], L[i], "nook%d" % i, {"t": 95.0 + (L[i] as Vector2).distance_to(sp) * 0.75} if kinds[i] == "timed" else {})
	var hv: Array = w.level.pois.get("haven", []); var lone: bool = boon in ["stall", "mena", "luck", "spirit", "torg"] or boon in ["anvil", "lore"] and hv.is_empty()
	if lone and L.size() > 0: add.call(boon, L[mini(NOOK_N, L.size() - 1)], "boon")
	var home := g.randi() % maxi(hv.size(), 1)
	for i in hv.size():
		var c: Vector2 = hv[i]; var a := g.randf() * TAU; add.call("churok", c, "haven%d" % i); var k := 0
		for q: String in ["spring", boon if boon in ["anvil", "lore"] and i == home else ""]: if q != "": add.call(q, c + Vector2.from_angle(a + k * TAU / 2.0) * 6.0, "boon" if q == boon else "spring_h%d" % i); k += 1
## Расставить вещи этих дел. Зовётся у всех в одном порядке.
func place(add: Callable) -> void:
	for d: Dictionary in list:
		match String(d.k):
			"domovoy": for i in 6: var a := i * TAU / 6.0 + 0.3; add.call("pot", d.p + Vector2(cos(a), sin(a)) * 6.0, "domovoy#%d#%d" % [d.id, i], {"i": i}, d.id)
			"shop", "altar", "well", "bell", "cursed", "race", "tir", "kurgan", "cage", "repka", "plyas", "ryba", "banya": add.call(d.k, d.p, "%s#%d" % [d.k, d.id], {}, d.id)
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
func racing() -> bool: return list.any(func(d: Dictionary) -> bool: return d.k == "race" and int(d.st) == 2)
func active() -> Dictionary:
	for d: Dictionary in list:
		if int(d.st) == 2: return d
	return {}

# ---------- Ход времени ----------
func _process(dt: float) -> void:
	if not w.ready_go or Game.state != "stage": return
	_t += dt; moon = maxf(moon - dt, 0.0)
	if not _told and _t > 9.0: _told = true; var nm: String = INFO[boon][0] if INFO.has(boon) else (Hud.NOOK[boon][0] if Hud.NOOK.has(boon) else ""); if nm != "": Game.ui.toast("Молва: на этой земле есть «%s». Ищите" % nm)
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
					var q: Vector3 = ring_at(d, int(d.n))
					for h: Hero in w.alive_heroes():
						var v := h.global_position - q
						if h.mounted and v.length() < RING_R:
							_upd(d, {"n": int(d.n) + 1})
							if int(d.n) >= (d.ex as Array).size(): _upd(d, {"st": 3}); w.reward_drop(q, 2)
							break
				if int(d.st) == 2 and float(d.t) <= 0.0: _upd(d, {"st": 1, "n": 0, "ex": []}); Net.ev("h_msg", ["Не успели", "Можно попробовать ещё раз"]); Net.ev("h_say", ["race_bad"])
			"tir":
				while int(d.n) + _tg < int(d.max) and _tg < 3: _target(d)
				if float(d.t) <= 0.0:
					for e in w.elist: if e.type == "target" and not e.dead: Net.ev("h_gone", [e.id])
					_tg = 0; if int(d.n) >= 6: _upd(d, {"st": 3}); w.reward_drop(w.level.at(d.p) + Vector3(0, 1.4, 0), 1)
					else: _upd(d, {"st": 1, "n": 0}); Net.ev("h_msg", ["Стрельбище закрыто", "Сбито мало. Попробуйте ещё раз"]); Net.ev("h_say", ["fail"])
			"repka", "plyas", "ryba", "banya": _play(d, dt)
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
	_goblin = w.spawn("goblin", w.level.spawn_point((hs[rng.randi() % hs.size()] as Hero).global_position, 16.0, 24.0, rng)); _gob_t = 32.0; Net.ev("h_msg", ["Золотой злыдень", "Догоните, пока не удрал с мешком"]); Net.ev("h_say", ["goblin"])
func _target(d: Dictionary) -> void:
	var a := rng.randf() * TAU; var r := rng.randf_range(9.0, 17.0); var p := w.level.at((d.p as Vector2) + Vector2(cos(a), sin(a)) * r); _tg += 1; w.spawn("target", p + Vector3(0, rng.randf_range(0.0, 4.2), 0))

## Поднять стаю на месте: она спит, пока её не потревожат.
func _wake_pack(q: Dictionary) -> void:
	q.on = true; var D := w.director; var b := D.call_size(float(q.b)) * D.many() * w.om("count") * Director.few * clampf((120.0 + 8.0 * Net.count() - w.elist.size()) / 50.0, 0.25, 1.0); var ix := packs.find(q); var fl := 3 if q.tag == "slay" else 1; var c: Vector2 = q.p; var spent := 0
	if q.lead != "":
		var ty: String = D.heavy(); var e := w.spawn(ty, _spot(c, 2.0, 3.5), ["fire", "frost", "storm", "rot"][rng.randi() % 4], 1.45 if q.lead == "lead" else 1.2, 2.4 if q.lead == "lead" else 1.0, fl); e.pack = ix; spent += 1; b -= float(Data.ENEMIES[ty].cost); if q.lead == "lead": _lead[ix] = e.id
	for x: Array in D.compose(maxf(b, 2.0)): var e := w.spawn(x[0], _spot(c, 2.5, float(q.r) * 0.95), x[1], 1.0, 1.0, fl); e.pack = ix; spent += 1
	q.left = spent; q.heft = 0.0; for e in w.elist: if e.pack == ix: q.heft += Director.heft(e)
	for i in 2: if rng.randf() < 0.6: w.spawn("keg", _spot(c, float(q.r) * 0.6, float(q.r) * 1.05))
var _lead := {}
func _spot(c: Vector2, a: float, b: float) -> Vector3:
	for i in 14: var an := rng.randf() * TAU; var p := c + Vector2(cos(an), sin(an)) * rng.randf_range(a, b); if w.level.walkable(p): return w.level.at(p)
	return w.level.at(c)

func on_death(e: Enemy) -> void:
	if e.pack >= 0:
		var q: Dictionary = packs[e.pack]; q.left = int(q.left) - 1; var d := int(q.d)
		if q.tag == "champion" and int(_lead.get(e.pack, -1)) == e.id: _upd(list[d], {"st": 3}); w.reward_drop(e.global_position + Vector3(0, 1, 0), 3); Net.ev("h_msg", ["Лихой бродяга повержен", ""])
		if int(q.left) <= 0:
			match String(q.tag):
				"cage": _upd(list[d], {"clear": true})
				"camp": _upd(list[d], {"clear": true, "st": 3})
				"slay": w.director.camp_done(d)
		elif q.tag == "slay": w.director.camp_left()
	match e.type:
		"star": w.director.calm_down("star"); for d: Dictionary in list: if d.k == "star" and int(d.st) == 2: _upd(d, {"st": 3}); w.reward_drop(e.global_position + Vector3(0, 1.5, 0), 3)
		"target": _tg = maxi(_tg - 1, 0); for d: Dictionary in list: if d.k == "tir" and int(d.st) == 2: _upd(d, {"n": int(d.n) + 1}); if int(d.n) >= int(d.max): _upd(d, {"st": 3}); w.reward_drop(w.level.at(d.p) + Vector3(0, 1.4, 0), 2)
		"goblin": w.reward_drop(e.global_position + Vector3(0, 0.8, 0), 2); _goblin = null
	if e == _prince: _prince = null; for d: Dictionary in list: if d.k == "kurgan" and int(d.st) == 2: _upd(d, {"st": 3}); w.reward_drop(w.level.at(d.p) + Vector3(0, 2.6, 0), 4)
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
		"cage": if d.get("clear", false) and st < 3: _upd(d, {"st": 3}); Net.ev("h_thing", [key, true]); w.later(1.0, func() -> void: w.reward_drop(p + Vector3(0, 1.4, 0), 2)); Net.ev("h_msg", ["Пленник на воле", "Он залечил ваши раны и оставил подарок"])
		"kurgan":
			if st < 2:
				_upd(d, {"st": 2}); Net.ev("h_thing", [key, true]); _beat2 = 9.0; _raised = 0; var th := thing(d.id); var q := th.global_position + th.fwd() * 5.2
				w.later(0.9, func() -> void: _prince = w.spawn("voevoda", w.level.at(Vector2(q.x, q.z)), "frost", 1.5, 3.0 + 0.2 * w.director.depth()); for i in 3 + Net.count(): w.spawn("upyr", w.level.spawn_point(p, 5.0, 9.0, rng)))
		"race":
			if st < 2:
				var ex := _track(d.p); var len := 0.0; for i in range(1, ex.size()): len += (ex[i] as Vector3).distance_to(ex[i - 1])
				_upd(d, {"st": 2, "n": 0, "ex": ex, "t": roundf(len / 10.5 + 7.0), "max": ex.size()}); for i in 1 + Net.count(): w.later(5.0 + 5.0 * i, _crow.bind(d))
		"tir": if st < 2: _tg = 0; _upd(d, {"st": 2, "n": 0, "t": 32.0})
		"repka":
			if st < 2: _begin(d, 40.0, 4); return
			if st == 2: var s: Dictionary = _st.get_or_add(int(d.id), {}); s.last = float(s.get("t", 0.0)); s.v = float(s.get("v", 0.0)) + 2.3 / (1.0 + 0.4 * (Net.count() - 1)); Net.ev_fast("h_thing", [key, from])
		"plyas": if st < 2: _begin(d, 0.0, 0)
		"banya": if st < 2: _begin(d, 0.0, 0)
		"ryba":
			if st < 2: _begin(d, 0.0, 2); return
			var s: Dictionary = _st.get_or_add(int(d.id), {})
			if s.get("bite", false):
				s.bite = false; s.b = rng.randf_range(2.0, 5.0); var n := int(d.n) + 1; _upd(d, {"n": n, "bite": 2}); if n == 2: w.spawn("vodyanoy", _spot(d.p, 3.0, 6.0), "", 1.0, 0.8)
				if n >= int(d.max): _win(d, 2, "ryba_win")
			elif float(s.get("t", 0.0)) > 0.6: s.b = rng.randf_range(2.5, 5.0); s.bad = int(s.get("bad", 0)) + 1; _upd(d, {"bite": 0}); Net.ev("h_msg", ["Рано!", "Ждите, пока поплавок нырнёт"]); if int(s.bad) >= 4: _lose(d, "Рыба ушла", "Заводь успокоится, и можно снова"); Net.ev("h_say", ["ryba_bad"])
		"domovoy":
			if st >= 3: return
			var i := int(a[2]); var s: Dictionary = _st.get_or_add(int(d.id), {"at": rng.randi() % 6, "bad": 0})
			if st < 2: _upd(d, {"st": 2, "n": 0, "ex": [], "t": 0.0})
			if i in d.ex: return
			if i == int(s.at): Net.ev("h_thing", [key, 1]); _win(d, 2, "domovoy_win"); return
			s.bad += 1; var far := absi(i - int(s.at)); far = mini(far, 6 - far); Net.ev("h_thing", [key, 0]); _upd(d, {"ex": d.ex + [i]}); w.spawn("zlyden", _spot(d.p, 5.0, 8.0)); w.spawn("zlyden", _spot(d.p, 5.0, 8.0))
			if s.bad >= 3: _st.erase(int(d.id)); _upd(d, {"st": 4}); Net.ev("h_msg", ["Домовой улизнул", "Он хихикает где-то за печью"]); w.director.release(p, w.director.call_size(5.0), 6.0, 12.0); return
			Net.ev("h_msg", ["Тепло!" if far == 1 else ("Прохладно" if far == 2 else "Холодно"), "Домовой в соседнем горшке" if far == 1 else ("Он через один горшок" if far == 2 else "Он напротив")]); Net.ev("h_say", ["domovoy_warm" if far == 1 else "domovoy_cold"])
		"stone":
			var i := int(a[2])
			if st < 2: _upd(d, {"st": 2, "n": 0, "t": 0.0, "ex": _tune([])}); _pos = 0; _wrong = 0; return
			if st != 2 or showing(int(d.id)): return
			if int(d.ex[_pos]) == i:
				_pos += 1; Net.ev("h_thing", [key, 1.0]); Net.ev("h_deed", [int(d.id), {"pos": _pos}])
				if _pos >= (d.ex as Array).size():
					_pos = 0; var n := int(d.n) + 1
					if n >= 3: _upd(d, {"st": 3, "n": 3}); w.later(0.6, func() -> void: w.reward_drop(w.level.at(d.p) + Vector3(0, 1.2, 0), 3))
					else: _upd(d, {"n": n, "ex": _tune(d.ex), "pos": 0})
			else:
				_pos = 0; Net.ev("h_thing", [key, -1.0]); _wrong += 1; Net.ev("h_msg", ["Не тот камень", "Слушайте напев снова" if _wrong == 1 else "Камни обозлились"]); Net.ev("h_say", ["choir_bad"]); if _wrong > 1 and _wrong < 6: w.director.release(w.level.at(d.p), w.director.call_size(4.0))
				_upd(d, {"ex": d.ex, "pos": 0})
var _pos := 0
var _wrong := 0
var _raised := 0
## Напев растёт: к прежнему прибавляется ещё один камень. Дважды подряд один и тот же не звучит.
func _tune(was: Array) -> Array:
	var o := was.duplicate()
	for i in 3 if was.is_empty() else 1: o.append(rng.randi() % 4 if o.is_empty() else (int(o[-1]) + 1 + rng.randi() % 3) % 4)
	return o

# ---------- Новые занятия ----------
var _st := {}                    ## что помнит хозяин об идущем занятии: дело -> числа
## Репка: тянут удержанием, чем больше рук, тем быстрее. Пляска: успеть на плиту к удару бубна.
## Рыбалка: подсечь, когда клюёт. Баня: выстоять в жару. Всё это под носом у нечисти.
func _play(d: Dictionary, dt: float) -> void:
	var id := int(d.id); var p := w.level.at(d.p); var s: Dictionary = _st.get_or_add(id, {}); var crew := Net.count(); s.t = float(s.get("t", 0.0)) + dt
	match String(d.k):
		"repka":
			s.v = maxf(float(s.get("v", 0.0)) - dt * (5.0 if s.t - float(s.get("last", 0.0)) > 0.9 else 0.8), 0.0); if int(s.v) != int(d.n): _upd(d, {"n": int(s.v)})
			if float(s.v) >= 100.0: _win(d, 2, "repka_win")
			elif float(d.t) <= 0.0: _lose(d, "Корни крепче рук", "Передохните и беритесь снова")
		"plyas":
			s.b = float(s.get("b", 2.6)) - dt
			if s.b > 0.0: return
			if s.has("on"): # удар бубна: стоит ли кто на каждой плите
				var ok := (s.on as Array).all(func(i: int) -> bool: return _heroes_near(pad(d, i), 1.75) > 0); s.erase("on"); s.bad = int(s.get("bad", 0)) + int(not ok); s.b = 0.35; _upd(d, {"n": int(d.n) + int(ok), "hit": ok, "ex": []}); if not ok: Net.ev("h_say", ["plyas_bad"])
				if int(d.n) + int(ok) >= int(d.max): _win(d, 2, "plyas_win")
				elif int(s.bad) >= 4: _lose(d, "Сбились с ноги", "Бубен ждёт новой пляски")
				return
			var a := rng.randi() % 8; if a == int(s.get("was", -1)): a = (a + 3) % 8
			s.was = a; s.on = [a, (a + 3 + rng.randi() % 3) % 8] if crew >= 2 else [a]; s.b = maxf(1.75 - 0.075 * int(d.n), 1.0) + (0.25 if crew >= 2 else 0.0); _upd(d, {"ex": s.on, "gap": s.b})
		"ryba":
			s.b = float(s.get("b", rng.randf_range(2.0, 5.0))) - dt
			if s.b > 0.0: return
			if s.get("bite", false):
				s.bite = false; s.b = rng.randf_range(1.8, 4.5); s.bad = int(s.get("bad", 0)) + 1; _upd(d, {"bite": 0}); if int(s.bad) >= 4: _lose(d, "Рыба ушла", "Заводь успокоится, и можно снова"); Net.ev("h_say", ["ryba_bad"])
			else: s.bite = true; s.b = maxf(0.95 - 0.1 * int(d.n), 0.65); _upd(d, {"bite": 1})
		"banya":
			var k := _heroes_near(d.p, 6.0); s.v = clampf(float(s.get("v", 0.0)) + dt * ((2.6 * k / maxf(w.alive_heroes().size(), 1.0)) if k > 0 else -4.0), 0.0, 100.0); if int(s.v) != int(d.n): _upd(d, {"n": int(s.v)})
			s.b = float(s.get("b", 4.0)) - dt; if s.b <= 0.0: s.b = 9.0; w.director.release(p, w.director.call_size(4.5), 10.0, 18.0)
			s.o = float(s.get("o", 0.0)) + dt if k == 0 else 0.0
			if float(s.v) >= 100.0: Net.ev("h_steam", [p]); _win(d, 1, "banya_win")
			elif float(s.o) > 12.0: _lose(d, "Баня остыла", "Затопите ещё раз")
func _win(d: Dictionary, tier: int, say: String) -> void: _st.erase(int(d.id)); w.director.calm_down("play"); _upd(d, {"st": 3, "ex": []}); Net.ev("h_say", [say]); w.later(0.5, func() -> void: w.reward_drop(w.level.at(d.p) + Vector3(0, 1.4, 0), tier))
func _lose(d: Dictionary, a: String, b: String) -> void: _st.erase(int(d.id)); w.director.calm_down("play"); _upd(d, {"st": 1, "n": 0, "ex": []}); Net.ev("h_msg", [a, b]); if d.k != "ryba": Net.ev("h_say", ["fail"])
## Восемь плит плясового круга.
func pad(d: Dictionary, i: int) -> Vector2: return (d.p as Vector2) + Vector2.from_angle(i * TAU / 8.0) * 5.2
func _begin(d: Dictionary, t: float, calls: int) -> void: _st.erase(int(d.id)); _upd(d, {"st": 2, "n": 0, "t": t, "ex": []}); if calls > 0: w.director.siege(w.level.at(d.p), w.director.call_size(4.0), calls, 8.0, "play", 11.0, 20.0)
const RING_R := 2.7
## Каждое третье кольцо качается: место считается по оставшимся секундам, они у всех одни.
func ring_at(d: Dictionary, i: int) -> Vector3:
	var p: Vector3 = d.ex[i]; if i % 3 != 2: return p
	var a: Vector3 = d.ex[maxi(i - 1, 0)]; var b: Vector3 = d.ex[mini(i + 1, (d.ex as Array).size() - 1)]; var s := Vector3(b.z - a.z, 0, a.x - b.x).normalized(); return p + s * sin(float(d.t) * 1.7) * 3.2 + Vector3(0, cos(float(d.t) * 1.3) * 0.9, 0)
func _crow(d: Dictionary) -> void: if int(d.st) == 2 and int(d.n) + 1 < (d.ex as Array).size(): w.spawn("anchutka", ring_at(d, int(d.n) + 1) + Vector3(0, 1, 0), "", 1.0, 0.5, 8)
var _hs := 0
## Кольца гонки: по дорогам от площадки к дальним местам, то у самой земли, то под облаками.
func _track(c: Vector2) -> Array:
	_hs = rng.randi() % 6; var L := w.level; var out := []; var from := c; var prev := c; var used_s := {}
	while out.size() < 10:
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
		for i in range(1, pt.size()): acc += pt[i].distance_to(pt[i - 1]); if acc > 19.0 and out.size() < 10: acc = 0.0; out.append(L.at(pt[i], 2.4 if out.is_empty() else [6.5, 3.0, 9.5, 5.0, 12.0, 4.0][(out.size() + _hs) % 6]))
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
				ui.banner("Гонка!", "%s: вверх. Отпустите: вниз. Колец %d, секунд %d" % [Controls.label("jump"), (d.ex as Array).size(), int(d.t)]); _ring_nodes(d.ex); if w.me.ok() and w.me.global_position.distance_to(p) < 16.0: w.me.mount_lock = 0.0; w.me.carry_drop(); w.me.set_mount(true)
			"tir": ui.banner("Стрельбище", "Двенадцать мишеней за 32 секунды")
			"kurgan": ui.banner("Княжий курган", "Одолейте мёртвого князя")
			"choir": ui.banner("Поющие камни", "Камни загорятся по очереди. Коснитесь их в том же порядке")
			"repka": ui.banner("Тянем репку!", "Держите %s у репки. Чем больше рук, тем быстрее" % Controls.label("use"))
			"plyas": ui.banner("Плясовой круг", "Вставайте на горящую плиту, пока кольцо не сошлось")
			"ryba": ui.banner("Щучья заводь", "Поплавок нырнёт: сразу жмите %s" % Controls.label("use"))
			"banya": ui.banner("Баня по-чёрному", "Не выходите из пара, пока не пропаритесь")
			"domovoy": ui.banner("Домовой прячется", "Он в одном из горшков. Ошибётесь трижды, и поминай как звали")
		Voice.note(String(d.k))
	if d.k == "choir" and ch.has("ex") and st == 2: _show_tune(d, 1.2 if was != 2 else 1.5)
	if d.k == "race" and int(d.n) != wn and st == 2 and int(d.n) > 0: Sfx.play("ring", -2.0, 0.9 + 0.06 * int(d.n))
	if st == 3 and was != 3 and d.k in ["race", "tir", "choir", "domovoy"]: Voice.note(String(d.k) + "_win")
	if d.k == "plyas" and st == 2 and ch.has("ex"): _show_pads(d, ch)
	if d.k == "ryba" and ch.has("bite"): var th := thing(id); if th: th.nibble(int(ch.bite))
	if d.k == "race" and st != 2: for q: Dictionary in _rings: q.t = 1.0
	if st == 3 and was != 3 and d.k not in ["camp", "shop", "altar", "well", "bell", "cursed"]: Sfx.play("objective", -2.0); if d.k != "cage" and d.k != "champion": ui.banner("Дело сделано", nm)
	if st == 4 and d.k == "star": ui.banner("Звезда погасла", ""); Sfx.play("deny")
func _show_tune(d: Dictionary, wait: float) -> void:
	var ex: Array = d.ex; _demo[int(d.id)] = w.time + wait + ex.size() * 0.62 + 0.2
	for i in ex.size(): w.later(wait + i * 0.62, func() -> void: var th := thing(int(d.id), int(ex[i])); if th: th.sing(1.0))
## Плита горит, пока кольцо сходится к ней: в этот миг на ней надо стоять.
func _show_pads(d: Dictionary, ch: Dictionary) -> void:
	if ch.has("hit"): Sfx.play("ring" if ch.hit else "deny", -3.0, 1.0 + 0.04 * int(d.n))
	for i: int in ch.ex: var q := w.level.at(pad(d, i)); var c: Color = STONE_COL[i % 4]; Vfx.warn(q, 1.75, float(ch.gap), c); Vfx.light(q + Vector3(0, 0.8, 0), c, 3.0, 5.0, float(ch.gap)); Sfx.at("tick", q, 2.0, 0.8 + 0.1 * (i % 4))
func _fall(p: Vector3) -> void:
	w.foe_shot(p + Vector3(34, 90, 20), Vector3(-34, -90, -20) / 2.2, 0.0, Color("ffe9a0"), 3.4, {"life": 2.2, "ghost": 1, "trail": "fire", "calm": 1}).on_end = func(_q: Vector3) -> void: Vfx.explosion(p, 8.0, Color("ffd98a")); Sfx.at("boom", p, 8.0, 0.6); Game.shake_at(p, 1.0, 120.0); Vfx.ring(p, 34.0, Color("ffe9a0"), 1.4)
	Sfx.play("whoosh_star", 0.0)
func _ring_nodes(ex: Array) -> void:
	for q: Dictionary in _rings: (q.n as Node3D).queue_free()
	_rings = []; _rmat = (Models.prop_mat("thing") as ShaderMaterial).duplicate(); _rmat.set_shader_parameter("glow_mul", 3.0)
	for i in ex.size():
		var n := Models.inst("p_ring", Models.prop_mat("thing")); w.add_child(n); n.global_position = (ex[i] as Vector3) - Vector3(0, 1.9, 0); var a: Vector3 = ex[maxi(i - 1, 0)]; var b: Vector3 = ex[mini(i + 1, ex.size() - 1)]; var q := b - a; n.rotation.y = atan2(-q.x, -q.z); n.scale = Vector3.ONE * 0.95; _rings.append({"n": n, "t": 0.0, "i": i})
var _rmat: ShaderMaterial
func _spin(dt: float) -> void:
	if _rings.is_empty(): return
	var d := {}; for x: Dictionary in list: if x.k == "race": d = x
	for q: Dictionary in _rings:
		var n: Node3D = q.n; var cur: bool = int(d.st) == 2 and int(d.n) == int(q.i)
		if int(d.n) > int(q.i) or float(q.t) >= 1.0:
			q.t = float(q.t) + dt * 2.5; if n.visible: n.scale = Vector3.ONE * (0.95 + float(q.t) * 0.8)
			if float(q.t) >= 1.0 and n.visible: n.visible = false; Vfx.burst("magic", n.global_position + Vector3(0, 1.9, 0), Color("ffe9a0"), 2.0); Vfx.ring(n.global_position, 5.0, Color("ffe9a0"), 0.5)
		if int(q.i) % 3 == 2 and int(d.st) == 2 and int(q.i) < (d.ex as Array).size(): n.global_position = ring_at(d, int(q.i)) - Vector3(0, 1.9, 0)
		if cur: n.scale = Vector3.ONE * (1.02 + 0.07 * sin(_t * 6.0)); if q.get("m", false) == false: q.m = true; for m in Models.meshes(n): m.material_override = _rmat
	if int(d.st) != 2 and _rings.all(func(q: Dictionary) -> bool: return not (q.n as Node3D).visible): for q: Dictionary in _rings: (q.n as Node3D).queue_free()
	if int(d.st) != 2 and _rings.all(func(q: Dictionary) -> bool: return (q.n as Node).is_queued_for_deletion()): _rings = []
