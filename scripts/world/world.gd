class_name World
extends Node3D
## Земля с людьми и нечистью: события, снаряды, круги, находки. Урон врагам утверждает хозяин.
var level: Level
var me: Player
var heroes := {}
var enemies := {}
var elist: Array[Enemy] = []
var shots: Array[Shot] = []
var zones: Array[Zone] = []
var things: Array[Thing] = []
var loots: Array[Loot] = []
var deeds: Deeds
var moon := 0.0                 ## сколько ещё светит кровавый месяц
var director: Director
var desc := {}
var omen := {}
func om(k: String) -> float: return float(omen.get(k, 1.0))
var ready_go := false
var closing := false
var backdrop := false
var stage_no := 0
var obj := {}                  ## состояние задачи, одинаковое у всех
var boss: Enemy
var portal_open := false
var gate: Ward
var time := 0.0
var _later: Array = []
var _hits: Array = []
var _ht := 0.0
var _snap_t := 0.0
var _st_t := 0.0
var _next := 1
var _cam: Camera3D
var rng := RandomNumberGenerator.new()
static var counter := 0

func build(d: Dictionary, progress: Callable) -> void:
	desc = d; omen = Data.OMENS.get(String(d.get("omen", "")), {}); if Game.me: Game.me.omen = omen
	counter += 1; stage_no = int(d.seed) % 200; rng.randomize(); level = Level.new(); add_child(level); level.setup(d); await level.build(progress)
	if closing: return
	if backdrop:
		_cam = Camera3D.new(); _cam.fov = 48; add_child(_cam); _cam.current = true; add_child(Post.new(self)); _dress_hub(); Game.apply_view(); return
	for id: int in Net.players: _add_hero(id)
	Net.roster_changed.connect(_roster)
	add_child(Post.new(self)); _place_things()
	if Net.is_host(): director = Director.new(); director.w = self; add_child(director)
	Game.apply_view()
	await _warm(); if closing: return
	for i in 2: await get_tree().physics_frame  # тела должны встать в физику
	if not closing: level.refine(space())

## Всё, что понадобится в бою, поднимается с диска на экране загрузки, а не посреди схватки.
static var _warmed := {}
func _warm() -> void:
	var l: Array = []; var t0 := Time.get_ticks_msec()
	for k: String in Data.ENEMIES: l.append(["m", Data.ENEMIES[k].model]); l.append(["s", "a_" + k]); l.append(["s", "die_" + k])
	for k: String in Data.WEAPONS: l.append(["m", String(Data.WEAPONS[k].get("model", "w_" + k))]); l.append(["s", "w_" + String(Data.WEAPONS[k].sfx)])
	for k: String in ["hit", "crit", "kill", "coin", "step", "step_snow", "step_water", "spawn", "chest", "pop", "boom", "hurt", "dash", "wind", "found", "deed"]: l.append(["s", k])
	if desc.kind == "boss": for k: String in desc.get("bosses", []): l.append(["m", "boss_" + k])
	for q: Array in l:
		if _warmed.has(q[1]): continue
		_warmed[q[1]] = true
		if q[0] == "s":
			for i in 3: Sfx.pick(q[1])
		elif Models.has(q[1]): Models.scene(q[1])
		if Time.get_ticks_msec() - t0 > 30: await get_tree().process_frame; t0 = Time.get_ticks_msec(); if closing: return
func go() -> void:
	ready_go = true
	if me: me.active = true
	if director: director.begin()
	if desc.kind == "rest": # с привала уходят, когда захотят: врата открыты сразу
		portal_open = true
		for th in things: if th.kind == "portal": th.open()
	var wk: Dictionary = Weather.KINDS[level.sky.kind]; if desc.kind == "stage" and me and String(wk.get("say", "")) != "": later(randf_range(11.0, 16.0), func() -> void: me.talk(wk.say, 0.8 / Net.count()))
	if desc.kind != "hub" and me: later(2.2, func() -> void: me.talk("yasher" if "yasher" in desc.get("bosses", []) else String({"boss": "boss", "rest": "haven"}.get(desc.kind, "start")), 1.0 / Net.count()))

func _roster() -> void:
	if closing: return
	for id: int in Net.players:
		if not heroes.has(id): _add_hero(id)
		else: (heroes[id] as Hero).refresh_info()

 ## Подобрать ближнюю добычу, вытолкнуть новую.
func drop(kind: String, p: Vector3, data: Dictionary, vel: Vector3, auto: bool = false) -> Loot:
	var l := Loot.new(); l.w = self; l.kind = kind; l.vel = vel; l.auto_home = auto
	for k: String in data: l.set(k, data[k])
	add_child(l); l.global_position = p; l.build(); loots.append(l); return l
## Высыпать свои гроши: их видит и поднимает только этот игрок.
func spill(p: Vector3, g: int, c: int, auto: bool = false) -> void:
	if loots.size() > 90: me.st.gold += g; Game.ui.hud.gold_pop(g); return
	c = clampi(c, 1, maxi(g, 1)); for i in c: var a := randf() * TAU; var s := randf_range(1.2, 3.6); drop("coin", p, {"n": g / c + (1 if i < g % c else 0)}, Vector3(cos(a) * s, randf_range(4.5, 7.5), sin(a) * s), auto)
var dry := 0                   ## коробов подряд без оберега
var _lid := 0
var _ground := {}              ## что ещё лежит: знает хозяин
## Хозяин кладёт на землю общую добычу: {item: [...], weapon: [...], spell: [...], potion, heart, ember}
func give(p: Vector3, pr: Dictionary, to: Vector3 = Vector3.ZERO) -> void:
	var l := []; var big := []; for q: String in pr.get("item", []): big.append(["item", {"id": q}])
	for q: Dictionary in pr.get("weapon", []): big.append(["weapon", {"wp": q}])
	for q: String in pr.get("spell", []): big.append(["spell", {"id": q}])
	var base := atan2(-to.x, -to.z) if to.length() > 0.1 else rng.randf() * TAU; var hv := clampf(Vector2(to.x, to.z).length() * 0.62, 1.4, 3.0) if to.length() > 0.1 else 2.4 # ложится между сундуком и героем
	for i in big.size(): var a := base + (i - (big.size() - 1) * 0.5) * 0.75 + rng.randf_range(-0.12, 0.12); l.append(big[i] + [Vector3(-sin(a) * hv, 6.0, -cos(a) * hv)])
	for k: String in ["heart", "potion", "ember"]:
		var c := int(pr.get(k, 0)); if k == "ember" and c > 0: pr.ember_n = c; c = 1
		for i in c: var a := rng.randf() * TAU; var s := rng.randf_range(1.2, 3.0); l.append([k, {"n": int(pr.ember_n)} if k == "ember" else {}, Vector3(cos(a) * s, rng.randf_range(4.5, 7.0), sin(a) * s)])
	for q: Array in l: _lid += 1; q.append(_lid); _ground[_lid] = true
	if not l.is_empty(): Net.ev("h_drop", [p, l])
## Своя доля: видна и достаётся только этому игроку. Кто далеко, тому Чур кладёт её под ноги.
const NEAR := 34.0
func mine(p: Vector3, pr: Dictionary, what: String) -> void:
	if me.dead: # павшему вещи идут сразу в суму
		for id: String in pr.get("item", []): if int(Data.ITEMS[id].r) < 6: me.st.add_item(id); Game.ui.item_card(id)
		me.st.potions = mini(me.st.potions + int(pr.get("potion", 0)), RunState.POTIONS); Game.run.embers = int(Game.run.get("embers", 0)) + int(pr.get("ember", 0)); return
	var mp := me.global_position; var far := mp.distance_to(p) > NEAR; var to := mp - p; to.y = 0.0
	if far:
		var f := Vector3(-sin(me.yaw), 0, -cos(me.yaw)); p = mp + Vector3(0, 1.3, 0); to = f * 3.2; Vfx.burst("magic", p, Color("ffd98a"), 1.2); if pr.has("item") or pr.has("weapon"): Game.ui.toast("%s: ваша доля у ног" % what)
	var big := []; for q: String in pr.get("item", []): big.append(["item", {"id": q}])
	for q: Dictionary in pr.get("weapon", []): big.append(["weapon", {"wp": q}])
	for q: String in pr.get("diva", []): big.append(["diva", {"id": q}])
	for i in range(big.size() - 1, -1, -1): if big[i][0] == "item" and big[i][1].id in me.st.full(): big.remove_at(i); pr.ember = int(pr.get("ember", 0)) + 3 # больше такого не унести: Древу угли
	var base := atan2(-to.x, -to.z) if to.length() > 0.1 else randf() * TAU; var hv := clampf(to.length() * 0.62, 1.4, 3.0) if to.length() > 0.1 else 2.4
	for i in big.size(): var a := base + (i - (big.size() - 1) * 0.5) * 0.75 + randf_range(-0.12, 0.12); drop(big[i][0], p, big[i][1], Vector3(-sin(a) * hv, 6.0, -cos(a) * hv))
	for k: String in ["heart", "potion", "ember"]:
		var c := int(pr.get(k, 0)); var nn := c if k == "ember" else 1; if k == "ember": c = mini(c, 1)
		for i in c: var a := randf() * TAU; var s := randf_range(1.2, 3.0); drop(k, p, {"n": nn}, Vector3(cos(a) * s, randf_range(4.5, 7.0), sin(a) * s), k != "heart")
## Награда за дело: 1 мелочь, 2 вещь, 3 хорошая вещь, 4 княжья. Каждый в артели получает свою.
func reward_drop(p: Vector3, tier: int) -> void: Net.ev("h_prize", [p, tier])
func _prize(p: Vector3, tier: int) -> void:
	var st := me.st; var l := st.luck(); var r := st.rng; var no := st.full(); var pr := {}; Vfx.light(p, Color("ffd98a"), 5.0, 10.0, 0.6); Vfx.burst("coin", p, Color("ffd23f"), 2.0)
	match tier:
		1:
			if r.randf() < 0.5: pr.item = [Data.roll_item(l, r, 0, no)]
			else: pr[["potion", "heart"][r.randi() % 2]] = 1
		2:
			pr.item = [Data.roll_item(l + 0.4, r, 0, no)]; if r.randf() < 0.3: pr.potion = 1
		3: pr = {"item": [Data.roll_item(l + 0.8, r, 1, no), Data.roll_item(l, r, 0, no)], "ember": 2}
		_: pr = {"item": [Data.roll_item(l + 0.8, r, 1, no), Data.roll_item(l + 0.5, r, 1, no), Data.roll_item(l, r, 0, no)], "weapon": [Data.roll_weapon(l + 1.5, int(desc.depth) + 1, r, st.weapons.map(func(x: Dictionary) -> String: return x.id))], "ember": 4}; if r.randf() < 0.3: pr.diva = [Goods.roll_diva(r, st.act)]
	mine(p, pr, "Награда")
## Земля остаётся позади, а свои вещи, до которых руки не дошли, Чур приносит.
func sweep() -> void:
	var n := 0
	for l in loots: if l.kind == "item" and not l.cursed() and l.lid == 0 and not l.used and l.id not in me.st.full(): l.used = true; me.st.add_item(l.id); n += 1
	if n > 0: Game.ui.toast("Чур подобрал забытое: %d" % n)

func _add_hero(id: int) -> void:
	var h: Hero
	if id == Net.me(): me = Player.new(); h = me
	else: h = Hero.new()
	h.peer = id; h.w = self; var ids := Net.players.keys(); ids.sort(); var a := float(ids.find(id)) * TAU / 4.0; var c: Vector2 = level.pois.spawn
	add_child(h); h.global_position = level.at(c + Vector2(cos(a), sin(a)) * 1.6, 0.1)
	var look_to: Vector2 = level.pois.get("portal", Vector2.ZERO) if desc.kind != "boss" else Vector2.ZERO; if desc.kind == "hub": look_to.x -= 6.5 # чтобы дуб попал на глаза
	h.yaw = atan2(-(look_to.x - h.global_position.x), -(look_to.y - h.global_position.z)); heroes[id] = h; h.build()
func drop_player(id: int) -> void:
	if heroes.has(id): (heroes[id] as Hero).queue_free(); heroes.erase(id)
func alive_heroes() -> Array:
	return heroes.values().filter(func(h: Hero) -> bool: return h.ok())
## Новичок пришёл на Заставу: рассказать ему о мире нечего, кроме состава.
func sync_to(_id: int) -> void: pass

## Бегущая по земле волна: через неё надо перепрыгнуть.
func wave(pos: Vector3, reach: float, speed: float, dmg: float, col: Color, o: Dictionary = {}) -> void:
	speed /= Vfx.slow
	Vfx.ring(pos, reach / 0.96, col, reach / speed, 4, 2.6); waves.append({"p": pos, "t": 0.0, "v": speed, "m": reach, "d": dmg, "o": o, "hit": false})
var waves: Array = []
func _waves(dt: float) -> void:
	for q: Dictionary in waves:
		q.t += dt; var rr: float = q.t * q.v
		if me and me.ok() and not q.hit:
			var c := me.global_position; var d := Vector2(c.x - q.p.x, c.z - q.p.z).length()
			if absf(d - rr) < 0.55 and c.y - level.height(c.x, c.z) < 0.55: q.hit = true; me.hurt(q.d, q.p, (q.o as Dictionary).merged({"push": 5.0}))
	waves = waves.filter(func(q: Dictionary) -> bool: return q.t * q.v < q.m)

func later(t: float, f: Callable) -> void: _later.append([t * Vfx.slow, f, f.get_object_id(), Vfx.slow])  # хозяин действия мог погибнуть раньше срока; отложенное идёт по тем же часам

# ---------- Кадр ----------
func _process(dt: float) -> void:
	dt = minf(dt, 0.06); time += dt
	if backdrop:
		if _cam and level: var a := time * 0.035 + 0.5; _cam.look_at_from_position(Vector3(sin(a) * 15.0, 4.6 + sin(time * 0.1), 3.0 + cos(a) * 15.0), Vector3(0, 3.4, -1.0) + _cam.basis.x * 3.2)
		return
	if not ready_go: return
	var i := 0
	while i < _later.size():
		_later[i][0] -= dt
		if _later[i][0] <= 0.0:
			var q: Array = _later[i]; _later.remove_at(i)
			if is_instance_id_valid(q[2]): Vfx.slow = q[3]; (q[1] as Callable).call(); Vfx.slow = 1.0
		else: i += 1
	_hf += 1; if _hf % 4 == 0: _rehash()
	for e in elist.duplicate(): if not e.gone: e.step(dt)
	elist = elist.filter(func(e: Enemy) -> bool: return not e.gone)
	_shots(dt); _waves(dt)
	for l in loots: l.step(dt)
	for l: Loot in loots.duplicate(): if l.used: loots.erase(l); l.queue_free()
	if moon > 0.0: moon -= dt; level.set_moon(clampf(moon * 0.5, 0.0, 1.0))
	for z in zones: z.step(dt)
	zones = zones.filter(func(z: Zone) -> bool: return not z.gone)
	_ht -= dt
	if _ht <= 0.0 and _hits.size() > 0: _ht = 0.045; var hh := _hits; _hits = []; Net.req("hits", [hh])
	_snap_t -= dt; _st_t -= dt
	if _snap_t <= 0.0 and Net.mode == "host" and elist.size() > 0: _snap_t = 0.066; _send_snap()
	if _st_t <= 0.0 and me and Net.online(): _st_t = 0.05; Net.my_state(me.pack())
	if me: RenderingServer.global_shader_parameter_set("player_pos", Vector4(me.global_position.x, me.global_position.y, me.global_position.z, 0))

# ---------- Попадания ----------
func space() -> PhysicsDirectSpaceState3D: return get_world_3d().direct_space_state
func ray(a: Vector3, b: Vector3) -> Dictionary: return space().intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1))
func sees(a: Vector3, b: Vector3) -> bool: return ray(a, b).is_empty()

## Луч по миру и врагам. Возвращает конец пути и список поражённых по порядку.
func cast(a: Vector3, dir: Vector3, reach: float, rad: float = 0.0, pierce: int = 0) -> Dictionary:
	var b := a + dir * reach; var g := ray(a, b); var end: Vector3 = g.position if g else b; var lim := a.distance_to(end); var hs: Array = []
	for e in elist:
		if e.dead or e.hidden: continue
		var c := e.center(); var tt := clampf((c - a).dot(dir), 0.0, lim)
		if (a + dir * tt).distance_squared_to(c) > pow(e.bound + rad, 2.0): continue
		var q := e.test(a, end, rad)
		if q.size() > 0: hs.append({"e": e, "d": q[0], "head": q[1], "pos": a + dir * float(q[0]), "part": q[2]})
	hs.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.d < y.d)
	if hs.size() > pierce: hs = hs.slice(0, pierce + 1); end = hs[-1].pos
	return {"end": end, "hits": hs, "wall": g if hs.size() <= pierce else {}}

func in_radius(p: Vector3, r: float) -> Array[Enemy]:
	var out: Array[Enemy] = []
	for e in elist: if not e.dead and not e.hidden and e.near(p) < r: out.append(e)
	return out
## Кто с кем стоит рядом: клетки по 2.5 м, чтобы толпа не сверяла всех со всеми.
var near_cells := {}
var _hf := 0
func _rehash() -> void:
	near_cells.clear()
	for e in elist:
		if e.dead or e.asleep: continue
		var c := Vector2i(floori(e.global_position.x * 0.4), floori(e.global_position.z * 0.4))
		if near_cells.has(c): (near_cells[c] as Array).append(e)
		else: near_cells[c] = [e]
func nearest(p: Vector3, r: float, need_sight: bool = false, dir: Vector3 = Vector3.ZERO, cone: float = 0.0, skip: Dictionary = {}) -> Enemy:
	var best: Enemy = null; var bd := r
	for e in elist:
		if e.dead or e.hidden or skip.has(e.id) or e.friend() or e.type == "keg": continue
		var c := e.aim_point(); var d := p.distance_to(c)
		if d > r: continue
		if cone > 0.0 and dir.dot((c - p) / maxf(d, 0.01)) < cone: continue
		var sc := d if cone == 0.0 else d * (1.6 - dir.dot((c - p) / maxf(d, 0.01)))
		if sc < bd and (not need_sight or sees(p, c)): bd = sc; best = e
	return best

## Мой удар по врагу: число показываем сразу, утверждает хозяин.
func deal(e: Enemy, dmg: float, crit: bool, st: Dictionary, push: Vector3, pos: Vector3, part: int = -1) -> void:
	e.flash(); _hits.append([e.id, dmg, st, push, part]); me.st.damage += dmg
	if Game.dev and dmg > 6000.0: print("УРОН %d %s %s" % [dmg, e.type, str(get_stack().slice(1, 4).map(func(q: Dictionary) -> String: return "%s:%s" % [q.function, q.line]))])
	if Save.opt("dmgnum"): Game.ui.hud.number(pos, dmg, crit)

func on_request(from: int, kind: String, a: Array) -> void:
	if kind in ["hits", "area"] and heroes.has(from) and haven((heroes[from] as Hero).global_position): return
	match kind:
		"hits":
			for h: Array in a[0]:
				var e: Enemy = enemies.get(int(h[0]))
				if e and not e.dead: e.damage(clampf(float(h[1]), 0.0, 1e6), from, h[2], h[3], int(h[4]))
		"area": area(from, a[0], float(a[1]), clampf(float(a[2]), 0.0, 1e6), a[3], float(a[4]))
		"use": if director: director.used(from, String(a[0]), a[1])
		"open": for th in things: if th.key == a[0]: th.serve(from, a[1], a[2]); break
		"take": if _ground.has(int(a[0])): _ground.erase(int(a[0])); Net.ev("h_take", [int(a[0]), from])
		"drop": _lid += 1; _ground[_lid] = true; Net.ev("h_drop", [a[0], [["weapon", {"wp": a[1]}, a[2], _lid]]])
		"foe_hit": pass

## Урон по кругу, считает хозяин. st может нести stun и pull.
func area(from: int, pos: Vector3, r: float, dmg: float, st: Dictionary, push: float) -> void:
	var nums := []
	var l := in_radius(pos, r); l.sort_custom(func(x: Enemy, y: Enemy) -> bool: return x.near(pos) - (99.0 if x.is_boss() else 0.0) < y.near(pos) - (99.0 if y.is_boss() else 0.0)); var k := -1
	for e in l:
		if e.def.ai != "static": k += 1
		var d := e.near(pos); var f := (1.0 - 0.45 * clampf(d / r, 0.0, 1.0)) * Data.wide(maxi(k, 0)); var dir := (e.center() - pos); dir.y = maxf(dir.y, 0.0) + 0.6; dir = dir.normalized(); var q := e.damage(dmg * f, from, st, dir * push, -1)
		if q > 0.5: nums.append([e.id, q])
	if nums.size() > 0: Net.to(from, "h_nums", [nums])

# ---------- События ----------
func on_event(from: int, kind: String, a: Array) -> void:
	var h: Hero = heroes.get(from)
	match kind:
		"talk": if h: h.speak(String(a[0]))
		"emote": if h: h.emote(String(a[0]))
		"oak": if oak and h: oak.hear(h, String(a[0]), int(a[1]))
		"h_spawn": spawn_enemy(a)
		"h_atk": var e: Enemy = enemies.get(int(a[0])); if e and not e.dead: e.attack(String(a[1]), a[2])
		"h_die": var e2: Enemy = enemies.get(int(a[0])); if e2: _died(e2, int(a[1]), a[2], int(a[3]), int(a[4]))
		"h_nums":
			for q: Array in a[0]:
				me.st.damage += float(q[1]); var e3: Enemy = enemies.get(int(q[0])); if e3: e3.flash(); if Save.opt("dmgnum"): Game.ui.hud.number(e3.aim_point() + Vector3(0, 0.4, 0), float(q[1]), false, Data.ELEM.get(q[2], Color.WHITE) if q.size() > 2 else Color.WHITE)
		"h_react": _react(int(a[0]), String(a[1]), a[2])
		"h_obj": _objective(a[0])
		"h_deed": if deeds: deeds.apply(int(a[0]), a[1])
		"h_drop": for q: Array in a[1]: drop(q[0], a[0], (q[1] as Dictionary).merged({"lid": int(q[3])}), q[2])
		"h_take":
			for l in loots:
				if l.lid != int(a[0]) or l.used: continue
				if int(a[1]) == Net.me(): l.got()
				else: l.lost(heroes.get(int(a[1])))
				break
		"h_open": for th in things: if th.key == a[0]: th.opened(int(a[1]), a[2]); break
		"h_prize": _prize(a[0], int(a[1]))
		"h_shine": Vfx.light(a[0], Color("ffd98a"), 5.0, 10.0, 0.6); Vfx.burst("coin", a[0], Color("ffd23f"), 2.0)
		"h_bolt": _sky(a[0])
		"h_sky": _weather(a[0])
		"h_done":
			if a[0]: Game.run.bosses = int(Game.run.get("bosses", 0)) + 1
			Game.run.waves = int(Game.run.get("waves", 0)) + int(a[1])
			if omen.has("embers"): Game.run.iron = int(Game.run.get("iron", 0)) + 10
		"h_gone": var e4: Enemy = enemies.get(int(a[0])); if e4: e4.vanish(); enemies.erase(e4.id); elist = elist.filter(func(x: Enemy) -> bool: return x != e4)
		"h_fill": for th in things: if th.kind == "seal" and int(th.info.get("i", -1)) == int(a[0]) and not th.used: th.fill = float(a[1])
		"h_wake": for q: Variant in a[0]: var e5: Enemy = enemies.get(int(q)); if e5: e5.rouse(false)
		"h_clock": Game.run.ct = float(a[0]); Game.run.ease = a[1]
		"h_moon": moon = float(a[0]); Game.ui.banner("Кровавый месяц", "Нечисть лютует, зато гроши звенят чаще"); Sfx.play("curse", 2.0, 0.6)
		"h_thing": for th in things: if th.key == a[0]: th.remote(a[1])
		"h_msg": Game.ui.banner(a[0], a[1])
		"h_reward": me.reward(a[0])
		"h_say": Voice.note(String(a[0]))
		"h_steam":
			Vfx.burst("bigsmoke", a[0], Color("f2eee4"), 1.6); Sfx.at("steam", a[0], 4.0)
			if me.ok() and me.global_position.distance_to(a[0]) < 9.0: me.st.temper += 1; me.st.recompute(); me.heal(me.st.max_hp() * 0.6); Game.ui.toast("Пропарились: здоровья и брони прибавилось до конца похода")
		"h_revive_all": for x: Hero in heroes.values(): x.come_back()
		"h_zone_el": for z in zones: if z.key == int(a[0]): z.set_elem(a[1])
		"shot": if h and from != Net.me(): h.see_shot(a)
		"cast": if h: Spells.cast(self, h, a)
		"abil": if h: Spells.ability(self, h, a)
		"swing": if h and from != Net.me(): h.see_swing(a)
		"hero": if h: h.on_hero(String(a[0]), a.slice(1))
		"revive": if int(a[0]) == Net.me(): me.revived(from)
		"sip": if from != Net.me() and me.ok() and me.global_position.distance_to(a[0]) < 9.0: me.heal(me.st.max_hp() * 0.17); Game.ui.toast("Медовар угостил всю артель")
		"ally": if h: var z := add_zone("bear", a[0], 3.0, 170.0, from, 1.0 + 0.16 * Game.ed(), 0); z.hero = h; Sfx.at("growl", a[0], 3.0, 0.8)
		"boom": if from != Net.me(): Vfx.explosion(a[0], a[1], a[2]); Sfx.at("boom", a[0], 0.0)
		"ping": Game.ui.hud.add_ping(a[0], Net.players[from].name, a[1])

func spawn_enemy(a: Array) -> Enemy:
	var id := int(a[0]); var type := String(a[1]); var e: Enemy
	if enemies.has(id): return enemies[id]
	match type:
		"izbushka": e = BossIzbushka.new()
		"poloz": e = BossPoloz.new()
		"gorynych": e = BossGorynych.new()
		"koschei": e = BossKoschei.new()
		"solovey": e = BossSolovey.new()
		"liho": e = BossLiho.new()
		"chudo": e = BossChudo.new()
		"viy": e = BossViy.new()
		"morskoy": e = BossMorskoy.new()
		"zhar": e = BossZhar.new()
		"idolishe": e = BossIdolishe.new()
		"yasher": e = BossYasher.new()
		_: e = Enemy.new()
	e.w = self; e.id = id; e.type = type; e.elite = String(a[3]); e.big = float(a[4]); e.max_hp = float(a[5]); e.hp = e.max_hp; e.dmg_mult = float(a[6]); e.flags = int(a[7]) if a.size() > 7 else 0; add_child(e); e.global_position = a[2]; e.build(); enemies[id] = e; elist.append(e)
	if Data.BOSSES.has(type): boss = e
	if Data.BOSSES.has(type) or e.guard(): Game.ui.hud.set_boss(e)
	return e

## Хозяин: родить врага у всех.
func spawn(type: String, pos: Vector3, elite: String = "", big: float = 1.0, hp_mul: float = 1.0, fl: int = 0) -> Enemy:
	var id := _next; _next = _next % 60000 + 1; var df: Dictionary = Data.ENEMIES.get(type, Data.BOSSES.get(type, Enemy.EXTRA.get(type, {}))); var n := Net.count(); var is_boss := Data.BOSSES.has(type)
	var hp: float = float(df.hp) * hp_mul
	if is_boss: hp *= Data.boss_hp_mult(int(desc.depth), Game.ed(), n, int(desc.heat)) * (1.2 if String(desc.get("mode", "")) == "bosses" else 1.0)
	elif not df.has("flat"): hp *= Data.enemy_hp_mult(Game.ed(), n, int(desc.heat)) * om("hp")
	if elite != "": hp *= 2.6
	Net.ev("h_spawn", [id, type, pos, elite, big, hp, Data.enemy_dmg_mult(Game.ed(), int(desc.heat), n) * (1.25 if elite != "" else 1.0) * om("dmg"), fl]); return enemies.get(id)

## Засидевшимся на одной земле достаётся всё меньше: иначе силу можно копить бесконечно.
## Артель отдыхает: на Заставе, на перекрёстке или вся внутри безопасного круга.
func at_ease() -> bool:
	if desc.kind in ["hub", "rest"]: return true
	if havens.is_empty(): return false
	var hs := alive_heroes(); return not hs.is_empty() and hs.all(func(h: Hero) -> bool: return haven(h.global_position))
## Тихие места Чура: нечисть туда не входит, но и оттуда не бьют.
const HAVEN_R := 11.0
var liz := false               ## про ящеров на этой земле уже сказано
var havens: Array[Vector3] = []
func haven(p: Vector3) -> bool:
	for q in havens: if Vector2(p.x - q.x, p.z - q.z).length() < HAVEN_R: return true
	return false

func _died(e: Enemy, by: int, dir: Vector3, xp: int, gold: int) -> void:
	if e.dead: return
	e.die(dir); enemies.erase(e.id)
	if e == boss:
		boss = null; for x in elist: if x.is_boss() and not x.dead: boss = x; Game.ui.hud.set_boss(x)
		if boss == null: later(1.6, func() -> void: Voice.note("yasher_win" if e.type == "yasher" else "boss_win", heroes.get(by)))
	if e.def.ai != "static": Game.run.kills = int(Game.run.get("kills", 0)) + 1
	if moon > 0.0: gold *= 2
	if xp > 0 or gold > 0: me.gain(xp, 0, e.center())
	if xp > 0 and me.ok():
		var q := Data.stick(25.0 if e.is_boss() or e.guard() else (8.0 if e.elite != "" else 1.0)); if not q.is_empty(): mine(e.center(), {"weapon": q}, "Палка")
	if gold > 0: # гроши роняет только нечисть, и помалу
		gold = me.st.gold_of(gold); var c := e.center()
		if me.global_position.distance_to(c) < 42.0: spill(c, gold, clampi(1 + gold / 4, 1, 12 if e.is_boss() else 3), true)
		else: me.st.gold += gold; Game.ui.hud.gold_pop(gold)
	if by == Net.me(): me.on_kill(e)

## Сухая гроза: круг на земле, через миг молния. Бьёт всех без разбора.
var _bolt_t := 9.0
func _storm(dt: float) -> void:
	_bolt_t -= dt
	if _bolt_t > 0.0: return
	_bolt_t = rng.randf_range(1.6, 3.4); var hs := alive_heroes()
	if hs.is_empty(): return
	var h: Hero = hs[rng.randi() % hs.size()]; var a := rng.randf() * TAU; var q := rng.randf_range(0.0, 13.0); Net.ev("h_bolt", [level.at(Vector2(h.global_position.x + cos(a) * q, h.global_position.z + sin(a) * q))])
## Погода переменилась: рассказать, чем она помогает и чем мешает.
func _weather(k: String) -> void:
	if level.sky.kind == k: return
	level.sky.turn(k); if k == "clear": Game.ui.toast("Распогодилось"); return
	var q: Dictionary = Weather.KINDS[k]; Game.ui.toast("%s: %s" % [q.new if desc.biome != "dno" else Weather.title(k, "dno"), q.text]); if q.say != "": later(randf_range(2.0, 4.0), func() -> void: me.talk(q.say, 0.8 / Net.count()))
## Раз в несколько секунд гроза бьёт рядом, но не в темя.
var _wb := 9.0
func _sky_host(dt: float) -> void:
	var k := level.sky.host(dt); if k != "": Net.ev("h_sky", [k])
	if level.sky.kind != "storm" or desc.kind != "stage" or (director and director.done): return
	_wb -= dt; if _wb > 0.0: return
	_wb = rng.randf_range(7.0, 13.0); var hs := alive_heroes(); if hs.is_empty(): return
	var h: Hero = hs[rng.randi() % hs.size()]; var a := rng.randf() * TAU; var q := rng.randf_range(5.0, 18.0); Net.ev("h_bolt", [level.at(Vector2(h.global_position.x + cos(a) * q, h.global_position.z + sin(a) * q))])
func _sky(p: Vector3) -> void:
	Vfx.warn(p, 3.0, 1.15, Color("a58bff"))
	later(1.15, func() -> void:
		Spells.strike(self, p, 1.5); foe_blast(p, 3.0, 26.0 * Data.enemy_dmg_mult(Game.ed(), 0, 1))
		if Net.is_host(): area(0, p + Vector3(0, 0.5, 0), 3.4, 90.0 * Data.enemy_hp_mult(Game.ed(), 1, 0), {"storm": 60.0}, 6.0))
func _react(id: int, what: String, pos: Vector3) -> void:
	var e: Enemy = enemies.get(id); var names := {"flare": ["Вспышка", Color("ffa83a")], "shatter": ["Раскол", Color("b9e8ff")], "steam": ["Пар", Color("f2eee4")], "plague": ["Зараза", Color("c6f04a")], "freeze": ["", Color("9fe6ff")]}
	match what:
		"flare": Vfx.explosion(pos, 3.6, Color("ff8a2a")); Sfx.at("boom", pos, -3.0, 1.3)
		"shatter": Vfx.burst("frost", pos, Color("c9f0ff"), 1.7); Vfx.ring(pos, 2.6, Color("a8d8ff"), 0.35); Sfx.at("shatter", pos)
		"steam": Vfx.burst("bigsmoke", pos, Color("e8e6e0"), 0.8); Sfx.at("steam", pos)
		"plague": Vfx.ring(pos, 7.0, Color("b8f03a"), 0.5); Vfx.burst("magic", pos, Color("b8f03a"), 1.5); Sfx.at("plague", pos)
		"freeze": Vfx.burst("frost", pos, Color("c9f0ff"), 1.0); Sfx.at("freeze", pos, -4.0)
	if names[what][0] != "" and e: Game.ui.hud.word(e.aim_point() + Vector3(0, 0.7, 0), names[what][0], names[what][1])

# ---------- Снимки ----------
var _roll := 0
func _send_snap() -> void:
	var b := PackedByteArray(); var n := mini(elist.size(), 96); b.resize(2 + n * 13); b[0] = stage_no; b[1] = n; var k := 2; _roll = (_roll + n) % elist.size() if elist.size() > 96 else 0
	for i in n:
		var e := elist[(i + _roll) % elist.size()]; var p := e.global_position; b.encode_u16(k, e.id); b.encode_s16(k + 2, clampi(int(p.x * 200.0), -32000, 32000)); b.encode_s16(k + 4, clampi(int(p.y * 200.0), -32000, 32000)); b.encode_s16(k + 6, clampi(int(p.z * 200.0), -32000, 32000))
		b[k + 8] = int(fposmod(e.yaw, TAU) / TAU * 255.0); b.encode_u16(k + 9, int(clampf(e.hp / e.max_hp, 0.0, 1.0) * 65000.0)); b[k + 11] = e.status_bits(); b[k + 12] = e.extra_byte(); k += 13
	Net.snap(b)
func read_snap(b: PackedByteArray) -> void:
	if not ready_go or b.size() < 2 or b[0] != stage_no or b.size() < 2 + b[1] * 13: return
	var k := 2
	for i in b[1]:
		var e: Enemy = enemies.get(b.decode_u16(k)); if e: e.net_state(Vector3(b.decode_s16(k + 2) / 200.0, b.decode_s16(k + 4) / 200.0, b.decode_s16(k + 6) / 200.0), b[k + 8] / 255.0 * TAU, b.decode_u16(k + 9) / 65000.0, b[k + 11], b[k + 12])
		k += 13
func read_state(id: int, b: PackedByteArray) -> void:
	var h: Hero = heroes.get(id); if h and h != me and b.size() >= 28: h.unpack(b)

# ---------- Снаряды ----------
func shoot(sh: Shot) -> void: shots.append(sh); if sh.node: add_child(sh.node); sh.node.global_position = sh.pos

func orb(col: Color, size: float, model: String = "") -> Node3D:
	var n := Node3D.new()
	if model != "": n.add_child(Models.inst(model))
	var m := MeshInstance3D.new(); m.mesh = Vfx.quad(size, "p_soft", col, 3.0); m.material_override = Vfx.mat("p_soft", col, 1.35, true, BaseMaterial3D.BILLBOARD_ENABLED); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m)
	var m2 := MeshInstance3D.new(); m2.mesh = Vfx.quad(size * 0.34, "p_soft", Color.WHITE, 3.0); m2.material_override = Vfx.mat("p_soft", Color.WHITE, 1.15, true, BaseMaterial3D.BILLBOARD_ENABLED); m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m2); return n

## Вражеский снаряд: летит у каждого, попадание каждый проверяет на себе.
func foe_shot(pos: Vector3, vel: Vector3, dmg: float, col: Color, size: float, o: Dictionary = {}) -> Shot:
	var s := Shot.new(); s.side = 2; s.pos = pos; s.vel = vel; s.dmg = dmg; s.col = col; s.r = size * 0.32 if not o.has("calm") else 0.0; s.life = o.get("life", 5.0); s.grav = o.get("grav", 0.0); s.blast = o.get("blast", 0.0); s.homing = o.get("homing", 0.0); s.target = o.get("target"); s.trail = o.get("trail", ""); s.o = o; s.node = orb(col, size, o.get("model", "")); var sl := Vfx.slow; s.vel /= sl; s.life *= sl; s.grav /= sl * sl; s.homing /= sl; shoot(s); return s # путь тот же, только медленнее

func _shots(dt: float) -> void:
	for s in shots:
		s.life -= dt; s.age += dt; s.tt -= dt
		if s.life <= 0.0: _end(s, s.pos, Vector3.UP, s.blast > 0.0); continue
		if s.homing > 0.0:
			if s.side < 2 and not (is_instance_valid(s.target) and s.target is Enemy and not (s.target as Enemy).dead) and s.tt <= 0.0: s.target = nearest(s.pos, 11.0 if s.far > 0.0 else 18.0, false, s.vel.normalized(), 0.55, s.seen)
			if s.target and is_instance_valid(s.target):
				var tp: Vector3 = (s.target as Enemy).aim_point() if s.target is Enemy else s.target.global_position + Vector3(0, 1.0, 0); s.vel = s.vel.lerp((tp - s.pos).normalized() * s.vel.length(), clampf(s.homing * dt, 0.0, 1.0)).normalized() * s.vel.length()
		if s.back and s.age > float(s.o.turn) and is_instance_valid(s.back):
			var bd := s.back.global_position + Vector3(0, 1.2, 0) - s.pos; s.vel = s.vel.lerp(bd.normalized() * 30.0, clampf(9.0 * dt, 0, 1))
			if s.age < float(s.o.turn) + dt * 1.5: s.seen.clear()
			if bd.length() < 1.2: s.life = 0.0; continue
		s.vel.y -= s.grav * dt; var a := s.pos; var b := a + s.vel * dt; var l := a.distance_to(b); var dir := (b - a) / maxf(l, 0.0001)
		if s.trail != "" and s.tt <= 0.0: s.tt = 0.05; Vfx.burst(s.trail, a, s.col, 0.7 if s.trail == "puff" else 0.5)
		if s.side == 2:
			var hp := me.global_position + Vector3(0, 0.95, 0)
			if me.ok() and s.life > 0.0 and not s.o.has("calm"):
				var c := Geometry3D.get_closest_points_between_segments(a, b, hp - Vector3(0, 0.5, 0), hp + Vector3(0, 0.6, 0))
				if c[0].distance_to(c[1]) < s.r + 0.38:
					if me.st.t("reflect") and randf() * 100.0 < me.st.tv("reflect"): s.side = 0; s.vel = -s.vel * 1.4; s.o = {"src": "item"}; s.dmg *= 2.5; Sfx.play("reflect"); Vfx.burst("spark", c[0], Color.WHITE); continue
					if s.blast <= 0.0: me.hurt(s.dmg, a, s.o)
					_end(s, c[0], -dir, true); continue
			for z in zones: if z.kind in ["chur", "wall"] and z.pos.distance_to(b) < z.r and z.pos.distance_to(a) >= z.r: _end(s, b, -dir, true); break
			if s.life <= 0.0: continue
		var stop := false
		if s.side == 0:
			smash_line(a, b, s.r)
			for e in elist:
				if e.dead or e.hidden or s.seen.has(e.id) or e.center().distance_squared_to(a) > pow(e.bound + l + s.r + 0.3, 2.0): continue
				var q := e.test(a, b, s.r)
				if q.size() > 0:
					s.seen[e.id] = true; var hp2 := a + dir * float(q[0])
					if s.blast > 0.0: _end(s, hp2, -dir, true); stop = true; break
					me.hit(e, s.dmg, s.o.merged({"head": q[1], "part": q[2], "dir": dir, "pos": hp2, "dist": s.gone + float(q[0]), "nth": s.seen.size() - 1}, true))
					if s.o.has("hops"):
						s.o.hops -= 1; var nx := nearest(e.aim_point(), 7.0, true, Vector3.ZERO, 0.0, s.seen)
						if s.o.hops <= 0 or nx == null: _end(s, hp2, -dir, true); stop = true; break
						s.vel = (nx.aim_point() - hp2).normalized() * s.vel.length(); b = hp2; Sfx.at("disc_hit", hp2, -4.0); break
					if s.pierce <= 0 and s.back == null: _end(s, hp2, -dir, true); stop = true; break
					s.pierce -= 1
		if stop: continue
		var g := ray(a, b) if not s.o.has("ghost") else {}
		if g:
			if s.bounce > 0:
				s.bounce -= 1; var nn: Vector3 = g.normal
				if s.o.has("pop"):
					Vfx.explosion(g.position, s.blast * 0.7, s.col, false); Sfx.at("pop", g.position, -2.0)
					if s.side == 0: me.blast(g.position, s.blast * 0.8, s.dmg * 0.55, s.o)
				s.vel = s.vel.bounce(nn) * float(s.o.get("damp", 0.55)); b = g.position + nn * 0.05; Sfx.at("tick", b, -6.0); if s.vel.length() < 2.0: s.bounce = 0
			elif s.back: s.age = maxf(s.age, float(s.o.turn))
			else: _end(s, g.position, g.normal, true); continue
		s.pos = b; s.gone += l
		if s.far > 0.0 and s.gone >= s.far: Vfx.burst("spark", b, s.col, 0.4); _end(s, b, Vector3.UP, s.blast > 0.0) # дальше оружие не бьёт
		if s.node:
			s.node.global_position = b; if s.vel.length_squared() > 0.1 and s.spin == Vector3.ZERO: s.node.basis = Basis.looking_at(s.vel.normalized(), Vector3.UP if absf(s.vel.normalized().y) < 0.98 else Vector3.RIGHT)
		elif s.spin != Vector3.ZERO: pass
		if s.node and s.spin != Vector3.ZERO: s.node.rotate_object_local(s.spin.normalized(), s.spin.length() * dt)
	var dead := shots.filter(func(s: Shot) -> bool: return s.life <= 0.0)
	for s: Shot in dead: if s.node: s.node.queue_free()
	if dead.size() > 0: shots = shots.filter(func(s: Shot) -> bool: return s.life > 0.0)

func _end(s: Shot, pos: Vector3, n: Vector3, hit: bool) -> void:
	s.life = 0.0; s.pos = pos
	if s.end_id != 0 and is_instance_id_valid(s.end_id): s.on_end.call(pos)
	if not hit: return
	if s.blast > 0.0:
		Vfx.explosion(pos, s.blast, s.col); Sfx.at("boom", pos, 0.0)
		if s.side == 0: me.blast(pos, s.blast, s.dmg, s.o)
		elif s.side == 2: foe_blast(pos, s.blast, s.dmg, s.o)
	else: Vfx.burst("spark", pos + n * 0.05, s.col, 0.8, n)

## Удар врага по кругу: каждый считает только себя.
func foe_blast(pos: Vector3, r: float, dmg: float, o: Dictionary = {}) -> bool:
	if me == null or not me.ok(): return false
	var c := me.global_position; var d := Vector2(c.x - pos.x, c.z - pos.z).length(); var dy := absf(c.y + 0.9 - pos.y)
	if d < r + 0.3 and dy < maxf(float(o.get("tall", 3.0)), 1.6): me.hurt(dmg, pos, o); return true
	return false

func add_zone(kind: String, pos: Vector3, r: float, dur: float, by: int, power: float, key: int) -> Zone:
	var z := Zone.new(); z.w = self; z.kind = kind; z.pos = pos; z.r = r; z.dur = dur; z.by = by; z.power = power; z.key = key; add_child(z); z.build(); zones.append(z); return z

# ---------- Задача ----------
func _objective(d: Dictionary) -> void:
	var was_done: bool = obj.get("done", false); var was := int(obj.get("act", -1)); obj = d; var act := int(d.get("act", 1))
	if act != was and desc.kind == "stage": _act(act, was)
	if act == 3: # круг врат: черта на земле и заполнение
		if gate == null: gate = Ward.make(self, level.at(level.pois.portal), Director.GATE_R, Color("6ff2e2"), 0.0)
		gate.fill = float(obj.get("g", 0.0)) / maxf(float(obj.get("gm", 1.0)), 1.0)
	elif gate: gate.show_v = 0.0
	if d.get("done", false) and not was_done:
		portal_open = true; Sfx.play("objective"); Sfx.at("portal", level.at(level.pois.portal), 4.0)
		for th in things: if th.kind == "portal": th.open()
## Земля раскрывается по частям: разведка, главное дело, побудка врат.
func _act(act: int, was: int) -> void:
	var ob: Dictionary = Data.goal(obj.k, desc.biome)
	match act:
		0: later(1.6, func() -> void: Game.ui.banner(Data.BIOMES[desc.biome].name, "Осмотритесь и найдите сторожевой огонь"))
		1:
			for th in things: if th.main: th.wake()
			if was == 0: later(1.4, func() -> void: Game.ui.banner(ob.name, ob.text)); Sfx.play("reveal", 0.0)
			else: later(1.6, func() -> void: Game.ui.banner(ob.name, ob.text))
		2: later(2.4, func() -> void: Game.ui.banner("Врата найдены", "Дойдите до них и разбудите")); Sfx.play("reveal", 0.0, 0.8)
		3:
			for th in things: if th.kind == "portal": th.stir()
			Game.ui.banner("Врата просыпаются", "Не отходите от них: держите круг"); Sfx.play("boss", -2.0, 1.2)

func _place_things() -> void:
	var add := func(kind: String, p: Vector2, key: String, extra: Dictionary = {}, deed: int = -1, main: bool = false) -> void:
		var t := Thing.new(); t.w = self; t.kind = kind; t.key = key; t.info = extra; t.deed = deed; t.main = main; add_child(t); t.global_position = level.at(p); t.build(); things.append(t)
	var P := level.pois
	add.call("portal", P.portal, "portal")
	if desc.kind == "hub":
		_dress_hub()
		_dummies()
		for q: Array in [["npc_bear", "forge"], ["npc_bayun", "bayun"], ["npc_yaga", "yaga"], ["npc_fox", "fox"], ["cases", "cases"], ["tree", "tree"], ["board", "board"], ["oak_t", "oak"]]: add.call(q[1], P[q[0]], q[1])
		return
	if desc.kind == "boss": return
	if desc.kind == "rest":
		for q: Array in [["npc_fox", "shop"], ["anvil", "anvil"], ["mena", "mena"], ["lore", "lore"], ["luck", "luck"], ["spring", "spring"], ["cage", "spirit"]]: if q[1] in ["spring", "mena", Deeds.boon_of(int(desc.seed), true)]: add.call(q[1], P[q[0]], "rest_" + String(q[1]))
		return
	for i in (P.chest as Array).size(): add.call("chest", P.chest[i], "chest%d" % i)
	for i in (P.urn as Array).size(): add.call("urn", P.urn[i], "urn%d" % i)
	deeds = Deeds.new(); deeds.w = self; deeds.plan(); add_child(deeds); deeds.place(add); deeds.nooks(add); for q: Vector2 in P.haven: havens.append(level.at(q)); Ward.make(self, level.at(q), HAVEN_R, Color("ffd98a"))
	var pts: Array = deeds.main.pts
	if desc.objective == "arena": return
	add.call("beacon", deeds.main.beacon, "beacon")
	match String(desc.objective):
		"feathers": for i in pts.size(): add.call("feather", pts[i], "feather%d" % i, {}, -1, true)
		"defend": add.call("idol", pts[0], "idol", {}, -1, true)
		"hunt": for i in pts.size(): add.call("track", pts[i], "track%d" % i, {"i": i}, -1, true)
		"seals": for i in pts.size(): add.call("seal", pts[i], "seal%d" % i, {"i": i}, -1, true)
		"coals":
			add.call("furnace", pts[0], "furnace", {}, -1, true)
			for i in 6: var a := i * TAU / 6.0; add.call("coal", (pts[1] as Vector2) + Vector2(cos(a), sin(a)) * 4.2, "coal%d" % i, {}, -1, true)
## Всё, что можно разбить выстрелом по дороге.
func smash_line(a: Vector3, b: Vector3, r: float = 0.0) -> void:
	for th in things:
		if th.kind != "urn" or th.used: continue
		var c := th.global_position + Vector3(0, 0.45, 0)
		if Geometry3D.get_closest_point_to_segment(c, a, b).distance_to(c) < 0.45 + r: th.smash()
func smash_area(p: Vector3, r: float) -> void:
	for th in things: if th.kind == "urn" and not th.used and th.global_position.distance_to(p) < r: th.smash()

## Чучела для пробы оружия: одинаковые у всех, поэтому рождаются без рассылки.
func _dummies() -> void:
	var spots: Array = level.pois.get("dummy", []); var i := 0
	for p: Vector2 in spots: spawn_enemy([60010 + i, "dummy", level.at(p), "", 1.0, 1e7, 1.0, 0]); i += 1
var oak: Oak
func _dress_hub() -> void:
	oak = Oak.new(); if not backdrop: oak.w = self
	add_child(oak); oak.global_position = level.at(level.pois.oak); oak.rotation.y = level.pois.oak_yaw
	for q: Array in [["npc_bear", 1.0], ["npc_bayun", 1.0], ["npc_yaga", 1.0], ["npc_fox", 1.0]]:
		var p: Vector2 = level.pois[q[0]]; var n := Models.inst(q[0]); add_child(n); n.global_position = level.at(p); n.rotation.y = atan2(p.x, p.y - 2.0); var npc := Npc.new(); npc.m = n; add_child(npc)
	var fire := level.at(level.pois.campfire); var pf := Vfx.fire_node(0.8); add_child(pf); pf.global_position = fire + Vector3(0, 0.25, 0); var pt := Vfx.portal_node(1.75); add_child(pt); pt.global_position = level.at(level.pois.portal, 2.35)
