class_name Dev
extends Node
## Проверочный запуск из командной строки. В обычной игре не участвует.
var a: Array
var shots: Array = []
var t := 0.0
var tl: Array = []
var quit_t := 0.0
var fps_log := []
func arg(k: String, d: String = "") -> String: var i := a.find(k); return a[i + 1] if i >= 0 and i + 1 < a.size() else d
static func start(main: Node, args: Array) -> void:
	var d := Dev.new(); d.a = args; d.process_mode = Node.PROCESS_MODE_ALWAYS; main.add_child(d); d.run()
## Рост силы по землям: во сколько раз герой бьёт и терпит больше, чем на первой, рядом крепость нечисти.
func _power() -> void:
	for dp in [0, 1, 2, 4, 6, 8, 10, 12]:
		var q := 0.0; var sv := 0.0; var h := 0.0; var n := 60
		for i in n: Game.me = RunState.new(); Game.me.setup("smith"); if dp > 0: _gear(dp)
		for i in n:
			Game.me = RunState.new(); Game.me.setup("smith"); if dp > 0: _gear(dp)
			var st := Game.me; st.cur = 0; q += st.w_mult() * (1.0 + st.s("dmg")) * st.rate() / float(st.w().rate) * (1.0 + minf(st.crit(), 1.0) * (st.crit_mult() - 1.0)); sv += st.max_hp() * (1.0 + st.s("armor") / 100.0); h += st.s("regen")
		var ed := float(dp); print("СИЛА земля %d: урон x%.2f, живучесть %d, живица %.2f | враги: здоровье x%.2f урон x%.2f" % [dp, q / n, sv / n, h / n, Data.enemy_hp_mult(ed, 1, 0), Data.enemy_dmg_mult(ed, 0, 1)])
	get_tree().quit()
func run() -> void:
	if a.has("--power"): Net.solo(); _power(); return
	if a.has("--check"): _check(); return
	if a.has("--rolls"): Save.hold = true
	if a.has("--rolls"): # честны ли ларцы: доли редкостей и предел неудач
		for box: String in Skins.BOXES: for i in 3:
			var c := [0, 0, 0, 0, 0]; var bad := [0, 0]; var mx := [0, 0]; Save.p.pity = {"h": [0, 0], "g": [0, 0], "p": [0, 0]}; Save.p.skins = []; Save.p.shreds = 0; Save.p.knot = 0; var full := 0; var N := 1500; var pool := Skins.all().filter(func(id: String) -> bool: return id[0] in Skins.BOXES[box][2]).size(); var alien := 0; var dup := 0; var back := 0; var gifts := 0
			for k in N:
				Save.p.cases[box] = [1, 1, 1]; var q: Array = Skins.open(box, i); var r := Skins.rar(q[0]); c[r] += 1; if q[0][0] not in Skins.BOXES[box][2]: alien += 1
				if q[1]: dup += 1; if full > 0: back += int(q[3]); gifts += int(q[5])
				if (Save.p.skins as Array).size() == pool and full == 0: full = k + 1
				for z in 2: bad[z] = 0 if r >= 3 + z else bad[z] + 1; mx[z] = maxi(mx[z], bad[z])
			var r2 := RandomNumberGenerator.new(); r2.seed = 5; var o := [0, 0, 0, 0, 0]; for k in 20000: o[Skins.roll_rar(i, r2)] += 1
			print("ЛАРЕЦ %s: бросок %s, без дивного подряд %d, без сказочного %d, чужих %d, собрано %d из %d (всё на %d), повторов %d, углей назад за ларец, когда всё собрано: %.0f при цене %d, подарков %d" % [Skins.case_name(box, i), str(o.map(func(x: int) -> String: return "%.1f" % (x / 200.0))), mx[0], mx[1], alien, (Save.p.skins as Array).size(), pool, full, dup, float(back) / maxi(N - full, 1) if full > 0 else -1.0, Skins.CASES[i].cost, gifts])
		get_tree().quit(); return
	Save.p.set.full = false; Save.p.set.vsync = false
	if a.has("--mute"): Save.p.set.master = 0.0; Sfx.apply_volumes()
	if a.has("--q"): Save.p.set.quality = int(arg("--q"))
	Game.dev = true; DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true); Game.apply_view(); Game.god = a.has("--god"); Game.bot = a.has("--bot"); quit_t = float(arg("--quit", "0"))
	if a.has("--speed"): Game.pace = float(arg("--speed")); Engine.time_scale = Game.pace; Engine.max_physics_steps_per_frame = 16
	Director.few = float(arg("--few", "1"))
	if a.has("--cls"): Save.p.cls = arg("--cls")
	if a.has("--name"): Save.p.name = arg("--name")
	for i in a.size(): if a[i] == "--shot": var p := String(a[i + 1]).rsplit("@", true, 1); shots.append([p[0], float(p[1])])
	for x in arg("--tl").split(";", false): var c := x.split("|"); tl.append([float(c[0]), c[1]])
	match arg("--start", "menu"):
		"menu": Game.to_menu()
		"solo": Net.solo(); _go()
		"host": Net.host(int(arg("--port", "27015")), false); _go()
		"room": Game.to_menu(); Game.open_room({"name": arg("--room", "Проба"), "max": int(arg("--max", "4")), "pw": arg("--pw", ""), "port": int(arg("--port", "27015")), "upnp": false})
		"join": Game.ui.show_menu(); Net.join(arg("--ip", "127.0.0.1"), int(arg("--port", "27015")), arg("--pw", ""))
	if Game.bot: var b := Bot.new(); b.side = a.has("--side"); b._need = 99 if a.has("--wait") and not a.has("--hub") else int(arg("--wait", "1")); add_child(b)
func _go() -> void:
	if a.has("--hub"): Game.enter_hub(); return
	var need := int(arg("--wait", "1"))
	if need > 1:
		Game.enter_hub()
		while Net.players.size() < need or Game.state != "hub": await get_tree().create_timer(0.3).timeout
		await get_tree().create_timer(2.0).timeout
	Game.run = {}; var dp := int(arg("--depth", "0")); var d := Game._stage_desc(dp, int(arg("--seed", "12345")), arg("--obj", "slay"), arg("--rew", "item"), int(arg("--heat", "0")), arg("--biome", ""))
	if a.has("--relief"): d.relief = arg("--relief")
	if a.has("--boss"): d.bosses = Array(arg("--boss").split("+")); d.kind = "boss"; d.objective = "boss"
	if a.has("--rest"): Game.run = {"depth": dp, "heat": 0, "num": dp}; Game._desc = d; d = Game._rest_desc()
	Game._plan = [0, 1, 2, "r", 3, 4, 5, "r", 6, 7, 8, "r", 9, 10, "r", 11, 12]; d.step = Game._plan.find(dp); d.num = dp
	if dp > 0: Game.me = RunState.new(); Game.me.setup(Save.p.cls); Game.run = {"on": true, "t": 0.0, "ct": float(arg("--ct", str(dp * 300.0 / 0.917))), "kills": 0, "embers": 0, "heat": int(d.heat), "bosses": dp / 3}; if not a.has("--bare"): _gear(dp)
	var md := arg("--mode", "path"); d.merge({"mode": md, "len": int(Data.MODES[md].len)}, true); Game.run.merge({"mode": md, "len": int(Data.MODES[md].len)}, true)
	Game.load_level(d)
## Снаряжение, похожее на то, с чем игрок приходит на эту глубину.
static func _gear(dp: int, per: int = 2) -> void:
	var st := Game.me; st.set_weapon(1, Data.roll_weapon(1.0, dp, st.rng, [st.weapons[0].id]))
	for i in dp * per: st.add_item(Data.roll_item(0.5, st.rng, 0, st.full()))
	var up := roundi(dp * 1.3); st.level = 1 + up; st.gifts = up
	for i in up: st.take_boon(st.offer()[0])
	if dp > 2: st.weapons[0].r = mini(dp / 3, 4)
	if dp > 1 and st.spells.size() < 2: st.spells.append({"id": "storm" if st.spells[0].id != "storm" else "frost", "lvl": 0})
	st.recompute(); st.hp = st.max_hp()
var _fire := false
static func _texts(n: Node) -> String:
	var s := (n as Label).text + " | " if n is Label else ""
	for c in n.get_children(): s += _texts(c)
	return s
var _hb := 0.0
func _process(dt: float) -> void:
	if a.has("--pulse") and Time.get_ticks_msec() / 1000.0 - _hb > 1.0: _hb = Time.get_ticks_msec() / 1000.0; print("ПУЛЬС %.1f состояние %s t=%.1f мир %s готов %s грузится %s кадр %d" % [_hb, Game.state, t, Game.world != null, Game.world.ready_go if Game.world else false, Game.ui.win_kind if Game.ui else "", Engine.get_frames_drawn()])
	if Game.bot and not a.has("--bot") and not _bn and Game.world and Game.world.me: for k: String in ["s1", "s2", "abil", "dash", "reload", "use_p", "fire_p"]: Game.world.me.inp[k] = false
	if _fire and Game.world and Game.world.me: var ip: Variant = Game.world.me.inp; ip.fire = Game.world.me.gun != "luk" or Game.world.me.draw < 1.0; ip.fire_p = int(t * 8.0) % 2 == 0
	if Net.spectate: t += dt
	if Game.state in ["stage", "hub", "menu", "over", "lobby"] and (Game.world and (Game.world.ready_go or Game.world.backdrop and Game.world._cam)):
		t += dt; fps_log.append(dt); if dt > 0.025 and a.has("--hitch"): print("РЫВОК на %.2f с: %.0f мс, узлов %d, врагов %d" % [t, dt * 1000.0, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), Game.world.elist.size()])
		if t > 9.0 and a.has("--perf") and Game.world: _measure()
	if shots.size() > 0 and t >= shots[0][1]: var s: Array = shots.pop_front(); _shot(s[0])
	while tl.size() > 0 and t >= tl[0][0]: _cmd(tl.pop_front()[1])
	if a.has("--nan") and _nan_t < 4 and Game.world and Engine.get_process_frames() % 3 == 0: _nan(Game.world)
	if a.has("--cmd") and t > float(arg("--cmdt", "2.0")): var c := arg("--cmd"); a.erase("--cmd"); _cmd(c)
	_twin_go(dt); _zoo_go(dt); _pet_go(dt)
	if quit_t > 0.0 and t > quit_t: _report(); quit_t = 0.0; get_tree().quit()
## Сверка таблиц: у всего, что названо, есть модель, значок, поза и описание.
func _check() -> void:
	var bad := []; var ic := func(n: String) -> void: if Deco.icon(n) == null: bad.append("нет значка " + n)
	var md := func(n: String) -> void: if not ResourceLoader.exists("res://assets/models/%s.glb" % n): bad.append("нет модели " + n)
	for c: String in Data.CLASSES:
		var q: Dictionary = Data.CLASSES[c]; md.call(q.model); ic.call("ab_" + c); ic.call("hero_" + c); if not Data.WEAPONS.has(q.weapon) or not Data.SPELLS.has(q.spell): bad.append("оружие или заговор у " + c)
		if not Voice.PITCH.has(c): bad.append("голос " + c)
		var N := Drevo.nodes(c); var b := {"s": 0, "n": 0, "t": 0, "a": 0, "k": 0}; var worst := 1e9; var wp := ""
		for id: String in N:
			var n: Dictionary = N[id]; if id == "root": continue
			b[n.kind] += 1; ic.call(n.icon); var t := Drevo.text(c, id); if t.strip_edges() == "" or t.contains("{"): bad.append("%s %s пустое описание: %s" % [c, id, t])
			for k: String in n.mods: if float(n.mods[k]) < 0.0 and k != "hurt": bad.append("%s %s убавляет %s" % [c, id, k])
			for o: String in N: if o < id: var d := (N[o].p as Vector2).distance_to(n.p); if d < worst: worst = d; wp = id + "-" + o
		print("ДРЕВО %s узлов %d %s ближе всего %s %.0f" % [c, N.size(), b, wp, worst])
	for w: String in Data.WEAPONS:
		md.call(Data.WEAPONS[w].model); if not Player.POSE.has(w): bad.append("нет хвата " + w)
		if w not in Hero.GUNS: bad.append("нет в списке " + w)
		if w != "palka" and not Data.WEAPON_UNLOCK.has(w) and not Data.CLASSES.values().any(func(q: Dictionary) -> bool: return q.weapon == w): bad.append("не купить " + w)
	for s: String in Data.SPELLS: ic.call("sp_" + s); if not Data.SPELL_UNLOCK.has(s) and not Data.CLASSES.values().any(func(q: Dictionary) -> bool: return q.spell == s): bad.append("не купить " + s)
	for i: String in Data.ITEMS: ic.call("it_" + i); var t := Data.item_text(i, 1); if t == "" or t.contains("{"): bad.append("оберег %s: %s" % [i, t])
	for i: String in Data.ITEMS: md.call("it_" + i); for f: String in Data.ITEMS[i].get("f", []): if not Goods.FAM.has(f): bad.append("набор %s у %s" % [f, i])
	for f: String in Goods.FAM: ic.call(Goods.FAM[f].icon); var cnt := Data.ITEMS.keys().filter(func(k: String) -> bool: return f in Data.ITEMS[k].get("f", [])).size(); print("НАБОР %s: вещей %d" % [Goods.FAM[f].name, cnt])
	for k: String in Goods.SYN: for q: String in [Goods.SYN[k].a, Goods.SYN[k].b]: if not Data.ITEMS.has(q): bad.append("пара %s: нет %s" % [k, q])
	for k: String in Goods.DIVA: ic.call("it_" + k); md.call("it_" + k)
	md.call("p_bee"); print("РЕДКОСТИ ", range(7).map(func(r: int) -> int: return Data.pool_of(r).size()))
	for e: String in Data.ENEMIES: md.call(Data.ENEMIES[e].model)
	for b: String in Data.BOSSES:
		if b != "poloz": md.call(Data.BOSSES[b].get("model", "boss_" + b))
		if not Boss.ARSENAL.has(b): bad.append("нет приёмов у " + b)
	for b: String in Data.BIOMES:
		for q: Array in [["LOOK", Level.LOOK], ["PROPS", Level.PROPS], ["RELIEF", Level.RELIEF], ["GRADE", Post.GRADE]]: if not (q[1] as Dictionary).has(b): bad.append("%s нет в %s" % [b, q[0]])
		if not Sfx.ECHO.has(b) or Sfx.stream("amb_" + b) == null: bad.append("звук земли " + b)
		for e: String in Data.BIOMES[b].enemies: if not Data.ENEMIES.has(e): bad.append("%s: кто такой %s" % [b, e])
		if b != "hub" and not Data.BOSSES.has(Data.BIOMES[b].boss): bad.append("вожак земли " + b)
		for row: Array in Level.PROPS.get(b, []): md.call(row[0])
	print("СВЕРКА героев %d оружия %d заговоров %d оберегов %d нечисти %d вожаков %d земель %d" % [Data.CLASSES.size(), Data.WEAPONS.size(), Data.SPELLS.size(), Data.ITEMS.size(), Data.ENEMIES.size(), Data.BOSSES.size(), Data.BIOMES.size() - 1])
	for q: String in bad: print("ПЛОХО: ", q)
	print("ПЛОХОГО %d" % bad.size()); get_tree().quit()
var _d0 := 0.0
var _bn := false                 ## идёт стенд: ввод держит он
## Вложить очки туда, где больше урона: так растит героя игрок, который хочет только бить.
const DMGK := {"dmg": 1.0, "rate": 1.0, "crit": 0.8, "crit_dmg": 0.12, "elem": 0.3, "fire": 1.0, "storm": 1.0, "rot": 1.0, "frost": 0.4, "near": 0.6, "move": 0.7, "melee": 0.3, "spell": 0.4, "abil": 0.3, "reload": 0.3, "mag": 0.2, "far": 0.2}
func _best(n: int) -> void:
	var c := Game.me.cls; var s := Drevo.state(c); s.lvl = mini(n, 60); s.extra = maxi(n - 60, 0); Drevo.taken(c).clear(); var N := Drevo.nodes(c)
	var val := func(id: String) -> float:
		var v := 0.002
		for k: String in N[id].mods: v += float(N[id].mods[k]) * float(DMGK.get(k, 0.0))
		return v
	for i in n:
		var b := ""; var bv := -1.0
		for id: String in N:
			if not Drevo.can_add(c, id): continue
			var v: float = val.call(id); for l: String in N[id].links: if Drevo.rank(c, l) == 0 and l != "root": v = maxf(v, 0.45 * (float(val.call(id)) + float(val.call(l))))
			if v > bv: bv = v; b = id
		if b == "": break
		Drevo.add(c, b)
	Game.me.retree(); print("ДРЕВО ", Drevo.spent(c), " ", Game.me.tree)
## Найти ровное место, откуда видно всех мишеней.
func _flat(pl: Player, w: World, far: float) -> void:
	var c := Vector2(pl.global_position.x, pl.global_position.z)
	for i in 400:
		var p := c + Vector2.from_angle(i * 2.4) * 0.9 * sqrt(float(i)); var y := i * 1.7; var f := Vector2(-sin(y), -cos(y)); var h := w.level.height(p.x, p.y); var good := w.level.walkable(p)
		for v: Vector2 in [Vector2(0, 0), Vector2(1.7, 0.6), Vector2(-1.7, 0.6), Vector2(0, 2.2), Vector2(0, -far * 0.5)]:
			if not good: break
			var t := p + f * (far + v.y) + Vector2(-f.y, f.x) * v.x; var th := w.level.height(t.x, t.y); good = w.level.walkable(t) and absf(th - h) < 0.5 and w.sees(Vector3(p.x, h + 1.5, p.y), Vector3(t.x, th + 0.9, t.y))
		if good: pl.set_mount(false); pl.global_position = Vector3(p.x, h + 0.05, p.y); pl._cur = pl.global_position; pl._prev = pl._cur; pl.velocity = Vector3.ZERO; pl.yaw = y; return
	print("СТЕНД не нашёл ровного места")
## Стенд: bench:g:даль:редкость:секунд:a+b+c (оружие), bench:s:даль:0:секунд:a+b (заговоры), bench:a:... (умения). Урон в секунду по одному и по четверым.
func _bench(q: PackedStringArray) -> void:
	var w := Game.world; var pl := w.me; var far := float(q[2]); var sec := float(q[4]); var st := Game.me; Game.bot = true; w.director.on = false; _bn = true
	for id in q[5].split("+"):
		for e in w.elist.duplicate(): e.queue_free(); w.enemies.erase(e.id); w.elist.erase(e)
		if q[1] == "g": st.weapons[0] = {"id": id, "r": int(q[3]), "aff": []}; st.cur = 0; st.ammo[0] = st.mag(0); pl.equip(); pl.rel = -1.0
		_flat(pl, w, far); var d := minf(far, float(Data.WEAPONS[id].range) - 1.2) if q[1] == "g" and Data.WEAPONS[id].mode == "melee" else (5.0 if q[1] == "g" and Data.WEAPONS[id].mode == "stream" else far)
		var f := Vector2(-sin(pl.yaw), -cos(pl.yaw)); var o := Vector2(pl.global_position.x, pl.global_position.z); var l: Array[Enemy] = []
		for v: Vector2 in [Vector2(0, 0), Vector2(1.7, 0.6), Vector2(-1.7, 0.6), Vector2(0, 2.2)]: l.append(w.spawn("upyr", w.level.at(o + f * (d + v.y) + Vector2(-f.y, f.x) * v.x), "", 1.0, 1.0))
		for e in l: e.hp = 1e7; e.asleep = false; e.set_physics_process(true)
		var at := l.map(func(e: Enemy) -> Vector3: return e.global_position); var t0 := w.time; var h0 := pl.global_position; pl.fcd = 0.0; st.scd = [0.0, 0.0]; pl.acd = 0.0; pl.spin_up = 0.0
		if q[1] == "s": st.spells[0] = {"id": id, "lvl": 0}
		if q[1] == "a": st.abil = id
		var first := true
		while w.time - t0 < sec:
			for i in l.size(): l[i].stun = 9.0; l[i].global_position = at[i]; l[i].knock = Vector3.ZERO
			pl.global_position = h0; pl.velocity = Vector3.ZERO; var to := l[0].aim_point() - pl.eye(); pl.yaw = atan2(-to.x, -to.z); pl.pitch = atan2(to.y, Vector2(to.x, to.z).length())
			if q[1] == "g": pl.inp.fire = id != "luk" or pl.draw < 1.0; pl.inp.fire_p = int(w.time * 12.0) % 2 == 0
			elif first: first = false; pl.inp["s1" if q[1] == "s" else "abil"] = true
			else: pl.inp.s1 = false; pl.inp.abil = false
			await get_tree().process_frame
		pl.inp.fire = false; pl.inp.fire_p = false; var one := (1e7 - l[0].hp); var all := 0.0; for e in l: all += 1e7 - e.hp
		if q[1] == "g":
			print("СТЕНД %s %.0f %.0f" % [id, one / sec, all / sec])
			if a.has("--why"): print("  оружие %s выстрелов %d патронов %s видно %s дошёл %.1f высота %.2f/%.2f" % [pl.gun, pl.shot_n, st.ammo, w.sees(pl.eye(), l[0].aim_point()), pl.eye().distance_to(l[0].aim_point()), pl.eye().y, l[0].aim_point().y])
		else: print("СТЕНД %s %.0f %.0f %.1f" % [id, one, all, st.spell_cd(0) if q[1] == "s" else st.ability_cd()])
func _cmd(c: String) -> void:
	print("CMD ", c)
	for x in c.split(","):
		if x.begins_with("shot:"): _shot(OS.get_environment("TRI_SHOTS").path_join("%s.png" % x.substr(5)))
		elif x == "noads": Game.world.me.inp.aim = false
		elif x == "bothold": Game.bot = true
		elif x == "clear": for e in Game.world.elist.duplicate(): e.queue_free(); Game.world.enemies.erase(e.id); Game.world.elist.erase(e)
		elif x == "nodir": Game.world.director = null
		elif x == "close": Game.ui.close()
		elif x.begins_with("panel:"): Game.ui.open_panel(x.substr(6))
		elif x.begins_with("skins"): # skins: все скины; skins:вид:номер надеть
			var sq := x.split(":"); if sq.size() < 3: Save.p.skins = Skins.all().duplicate(); Save.p.cases = {"h": [9, 9, 9], "g": [9, 9, 9], "p": [9, 9, 9]}; Save.p.shreds = 900; Save.p.embers = 2000
			else: Skins.wear(sq[1], Save.p.cls if sq[1] == "h" else (sq[3] if sq.size() > 3 else (Game.me.weapons[Game.me.cur].id if Game.me else Save.cls_weapon(Save.p.cls))) if sq[1] == "g" else "", sq[1] + "_" + sq[2]); Panels._renew(); Net.send_info(); if Game.world: for hh: Hero in Game.world.heroes.values(): hh.refresh_info()
		elif x.begins_with("ward"): Wardrobe.gun = ""; Wardrobe.open(Game.ui, x.get_slice(":", 1) if x.contains(":") else "h", x.get_slice(":", 2) if x.count(":") > 1 else "")
		elif x.begins_with("wx:"): var sk := Game.world.level.sky; sk.kind = x.substr(3); _wxset(sk)
		elif x == "wxt": var sk2 := Game.world.level.sky; print("ПОГОДА %s %s" % [sk2.kind, str(sk2.v)])
		elif x.begins_with("ward:"): Wardrobe.open(Game.ui, x.get_slice(":", 1), x.get_slice(":", 2))
		elif x.begins_with("arms:"): _arms(int(x.get_slice(":", 1)))
		elif x == "oaksim": _oaksim()
		elif x.begins_with("cases"): Wardrobe.cases(Game.ui, x.get_slice(":", 1) if ":" in x else "")
		elif x.begins_with("spin"): Wardrobe.spin(Game.ui, x.get_slice(":", 1), int(x.get_slice(":", 2)))
		elif x.begins_with("look:"): Game.world.me.yaw += deg_to_rad(float(x.get_slice(":", 1))); Game.world.me.pitch = deg_to_rad(float(x.get_slice(":", 2)))
		elif x.begins_with("room:"): var rq := x.split(":"); Net.set_room(rq[1], int(rq[2]) if rq[1] == "max" else rq[2] == "1")
		elif x == "texts": print("ОКНО %s: %s" % [Game.ui.win_kind, _texts(Game.ui.win) if Game.ui.win else ""])
		elif x.begins_with("pos:"): var pq := x.split(":"); Game.world.me.global_position = Vector3(float(pq[1]), Game.world.level.height(float(pq[1]), float(pq[2])) + 0.3, float(pq[2])); Game.world.me.yaw = deg_to_rad(float(pq[3]))
		elif x == "hubgo": Net.req("to_hub")
		elif x == "overlap": _overlap()
		elif x == "jit": _jit()
		elif x == "stupa": Game.world.me.toggle_mount()
		elif x.begins_with("twin:"): _twin(x.split(":"))
		elif x.begins_with("zoo:"): _zoo(x.split(":"))
		elif x == "pcheck": _pet_say()
		elif x == "ready": Net.ready_me = not Net.ready_me; Net.send_info()
		elif x == "start": Net.req("start_run", [0, "path"])
		elif x.begins_with("say:"): Net.ev("chat", [x.substr(4)])
		elif x.begins_with("kick"):
			for kid: int in Net.players.keys(): if kid != 1: Net.kick(kid); break
		elif x == "who": print("КОМНАТА %s вид %s, моё окно %s, состав %s, рядом %s, коды %s" % [Net.room, Game.state, Game.ui.win_kind, Net.players.values().map(func(q: Dictionary) -> String: return "%s:%s:%s" % [q.name, q.cls, q.get("ready", false)]), Net.lan.values().map(func(q: Dictionary) -> String: return "%s %d/%d %s" % [q.room, q.count, q.max, q.st]), Rooms.codes().size()])
		elif x == "codes": # туда и обратно
			var bad := 0; var rg := RandomNumberGenerator.new(); rg.seed = 3
			for i in 20000: var ip := "%d.%d.%d.%d" % [rg.randi() % 256, rg.randi() % 256, rg.randi() % 256, rg.randi() % 256]; var po := Net.PORT if i % 2 == 0 else rg.randi_range(1024, 65535); var cz := Rooms.code(ip, po); if Rooms.parse(cz) != [ip, po] or Rooms.parse(cz.to_lower().replace("-", " ")) != [ip, po]: bad += 1
			var typo := 0; for i in 4000: var cz := Rooms.code("26.%d.%d.%d" % [rg.randi() % 256, rg.randi() % 256, rg.randi() % 256], Net.PORT).replace("-", ""); var k := rg.randi() % 8; cz[k] = Rooms.ABC[(Rooms.ABC.find(cz[k]) + 1 + rg.randi() % 30) % 32]; if not Rooms.parse(cz).is_empty(): typo += 1
			print("КОДЫ не сошлось %d из 20000, описка прошла %d из 4000, пример %s, адрес %s" % [bad, typo, Rooms.code("26.1.2.3", 27015), Rooms.parse(" 26.1.2.3:27020 ")])
		elif x == "gift": Game.me.gifts = 2; Panels.gift(Game.ui)
		elif x == "shop":
			for th in Game.world.things: if th.kind == "shop": Game.ui.open_shop(th)
		elif x.begins_with("give:"): for q: String in x.substr(5).split("+"): Game.me.add_item(q)
		elif x.begins_with("dv:"): Game.me.act = "dv_" + x.substr(3); Game.me.act_cd = 0.0
		elif x == "diva": Game.world.me.diva()
		elif x == "divacheck": await _divacheck()
		elif x.begins_with("bossay"): await _bossay()
		elif x == "mena":
			for th in Game.world.things: if th.kind == "mena": Game.ui.open_mena(th)
		elif x == "items": Game.ui.pick_items(0, 3, 1, "Награда за дело")
		elif x == "weapon": Game.ui.offer_weapon(Data.roll_weapon(5.0, 5, Game.me.rng))
		elif x == "spell": Game.ui.offer_spell()
		elif x == "info": Panels.info(Game.ui)
		elif x == "vote": Game.open_vote()
		elif x == "next": Game.next_land()
		elif x.begins_with("pick:"): Net.req("vote", [int(x.substr(5))])
		elif x == "nav": _nav()
		elif x == "over": Game.finish("lose")
		elif x == "win": Game.finish("win")
		elif x.begins_with("stall:"): print("СТОЮ ", x); OS.delay_msec(int(float(x.substr(6)) * 1000.0))
		elif x == "homer": Net.req("home_ready")
		elif x == "cut": print("ОБРЫВ"); Net.multiplayer.multiplayer_peer.close(); Net._lost()
		elif x == "clock": print("ЧАСЫ мир %.2f стоит %s держат %s ждать %.0f" % [Game.world.time if Game.world else -1.0, get_tree().paused, Game.held, Game.hold_left])
		elif x == "state": print("СОСТОЯНИЕ %s режим %s игроков %d ждём %s окно %s" % [Game.state, Net.mode, Net.players.size(), Net.spectate, Game.ui.win_kind])
		elif x.begins_with("settings"): Panels.settings(Game.ui, int(x.get_slice(":", 1)) if ":" in x else 0)
		elif x == "keys": Panels.settings(Game.ui, 2)
		elif x == "join": Lobby.browse(Game.ui)
		elif x.begins_with("join:"): Lobby.ask(Game.ui, "127.0.0.1", int(arg("--port", "27015"))); Net.join("127.0.0.1", int(arg("--port", "27015")), x.substr(5))
		elif x == "create": Lobby.create(Game.ui)
		elif x == "rich": Save.p.embers = 900
		elif x.begins_with("pts:"): Drevo.state(Game.me.cls).lvl = int(x.substr(4))
		elif x.begins_with("bench:"): await _bench(x.split(":"))
		elif x.begins_with("best:"): _best(int(x.substr(5)))
		elif x.begins_with("mytree:"): # mytree:1a*3+1b1*3
			var st0 := Drevo.state(Game.me.cls); st0.lvl = 60; var tk := Drevo.taken(Game.me.cls); tk.clear(); for q in x.substr(7).split("+"): tk[q.split("*")[0]] = int(q.split("*")[1])
			Game.me.retree(); print("ДРЕВО ", Drevo.spent(Game.me.cls), " ", Game.me.tree)
		elif x.begins_with("gear:"): seed(7); Game.me.rng.seed = 7; var gq := x.substr(5).split(":"); _gear(int(gq[0]), int(gq[1]) if gq.size() > 1 else 2); print("СНАРЯЖЕНИЕ жизнь %d броня %d " % [Game.me.max_hp(), Game.me.s("armor")], Game.me.items, " ", Game.me.boons)
		elif x == "quit": quit_t = 0.01
		elif x == "mus": print("МУЗЫКА %s, слой %s %.0f дБ, жар %.2f, играет %s, громкость %.0f, земля %s" % [Sfx.cur, "есть" if Sfx.drum.playing else "нет", Sfx.drum.volume_db, Sfx.heat, Sfx.mus[0].playing, Sfx.mus[0].volume_db, Sfx.land])
		elif x == "sys": # места усиления на этой земле и частота их на многих зёрнах
			var l := []; for th in Game.world.things: if th.kind in Deeds.BOONS: l.append(th.kind)
			var n := {}; for i in 6000: var k := Deeds.boon_of(i * 37 + 5, false); n[k] = int(n.get(k, 0)) + 1
			var r := 0; for i in 6000: r += 1 if Deeds.boon_of(i * 37 + 5, true) != "" else 0
			var K := {}; for th in Game.world.things: if th.kind not in ["urn", "chest", "pot", "stone"]: K[th.kind] = int(K.get(th.kind, 0)) + 1
			print("МЕСТА %d %s | стай %d | всё: %s" % [l.size(), l, Game.world.deeds.packs.size() if Game.world.deeds else 0, K]); print("ЧАСТОТА %.3f, перекрёсток %.3f %s" % [1.0 - n.get("", 0) / 6000.0, r / 6000.0, n])
		elif x == "dmg0": _d0 = Game.me.damage
		elif x.begins_with("dmg:"): print("УРОН %s %.0f" % [x.substr(4), (Game.me.damage) - _d0])
		elif x == "grow": for i in 900: Drevo.add(Game.me.cls, Drevo.nodes(Game.me.cls).keys()[randi() % Drevo.nodes(Game.me.cls).size()])
		elif x.begins_with("take:"): for id in x.substr(5).split("+"): print("УЗЕЛ ", id, " ", Drevo.add(Game.me.cls, id))
		elif x.begins_with("ab:"): Game.me.abil = x.substr(3); Game.world.me.acd = 0.0
		elif x.begins_with("th:"):
			for th in Game.world.things:
				if th.kind != x.substr(3) or th.used: continue
				var pl := Game.world.me; var q := th.global_position; var v := Vector3(-q.x, 0, -q.z).normalized() * (2.6 + maxf(th.reach, 0.0)); if v.length() < 1.0: v = Vector3(0, 0, 3.5)
				pl.global_position = Game.world.level.at(Vector2(q.x + v.x, q.z + v.z), 0.3); pl._cur = pl.global_position; pl._prev = pl._cur; pl.velocity = Vector3.ZERO; pl.yaw = atan2(v.x, v.z); pl.pitch = -0.12; break
		elif x.begins_with("goto:"): var q := x.substr(5); var p: Vector2 = Game.world.level.pois[q][0] if Game.world.level.pois[q] is Array else Game.world.level.pois[q]; var pl := Game.world.me; var v := (Vector2.ZERO - p).normalized() * 4.2; pl.global_position = Game.world.level.at(p + v, 0.3); pl._cur = pl.global_position; pl._prev = pl._cur; pl.velocity = Vector3.ZERO; pl.yaw = atan2(v.x, v.y); pl.pitch = -0.08
		elif x.begins_with("yaw:"): Game.world.me.yaw += deg_to_rad(float(x.substr(4)))
		elif x.begins_with("gun:"): Game.me.weapons[0] = {"id": x.substr(4), "r": 2, "aff": ["dmg"]}; Game.me.cur = 0; Game.me.ammo[0] = Game.me.mag(0); Game.world.me.equip()
		elif x.begins_with("spawn:"): var pl := Game.world.me; var i := 0; for ty in x.substr(6).split("+"): var p := pl.global_position + (Vector3(-sin(pl.yaw), 0, -cos(pl.yaw)) * 6.0).rotated(Vector3.UP, (i - 2) * 0.28); Game.world.spawn(ty, Game.world.level.at(Vector2(p.x, p.z))); i += 1
		elif x == "ads": Game.world.me.inp.aim = true
		elif x == "fire": _fire = true; Game.bot = true
		elif x == "nofire": _fire = false; Game.bot = false; Game.world.me.inp.fire = false
		elif x.begins_with("cast:"): Game.me.spells[0] = {"id": x.substr(5), "lvl": 0}; Game.me.scd[0] = 0.0; Game.world.me.inp.s1 = true
		elif x == "abil": Game.world.me.acd = 0.0; Game.world.me.inp.abil = true
		elif x == "die": Game.god = false; Game.world.me._raw_hurt(9999.0)
		elif x.begins_with("go:"): _to(x.substr(3))
		elif x.begins_with("near:"): # встать в 7 м от ближайшего такого врага и смотреть на него
			for e: Enemy in Game.world.elist:
				if e.type == x.substr(5) and not e.dead: var pl := Game.world.me; var q := Game.world.level.at(Vector2(e.global_position.x, e.global_position.z) + (Vector2.ZERO - Vector2(e.global_position.x, e.global_position.z)).normalized() * 7.0, 0.3); pl.global_position = q; pl._cur = q; pl._prev = q; var to := e.global_position - q; pl.yaw = atan2(-to.x, -to.z); pl.pitch = 0.1; break
		elif x == "stick": Game.world.mine(Game.world.me.global_position + Game.world.me.look() * 3.0 + Vector3(0, 1, 0), {"weapon": [{"id": "palka", "r": 5, "aff": []}]}, "Палка")
		elif x == "use": var u: Node3D = Game.world.me.use_t; print("USE ", u.kind if u else "нет"); (u as Node).call("use") if u else null
		elif x == "only": Game.me.weapons.resize(1); Game.me.ammo.resize(1); Game.me.cur = 0
		elif x.begins_with("deed:"): _deed(x.substr(5))
		elif x.begins_with("race:"): _race(float(x.substr(5)))
		elif x.begins_with("boss:"): # поставить героя в 15 м от вожака и велеть тому ударить
			for e: Enemy in Game.world.elist:
				if e is Boss:
					var pl := Game.world.me; var bp := Vector3(e.global_position.x, 0, e.global_position.z); var q := (bp + Vector3(0, 0, 15)).limit_length(Game.world.level.R - 12.0); pl.global_position = Vector3(q.x, Game.world.level.height(q.x, q.z) + 0.2, q.z)
					var to := bp - q; pl.yaw = atan2(-to.x, -to.z); pl.pitch = 0.05; e.set("phase", 3); e.set("rest_t", 0.0); e.target = pl; Net.ev("h_atk", [e.id, x.substr(5), e._args()])
		elif x == "light": Game.world.director.light(Game.world.me.global_position)
		elif x == "main": Game.world.director.main_done()
		elif x.begins_with("setn:"): Game.world.director._obj.n = int(x.substr(5)); Game.world.director._push(Game.world.director._obj)
		elif x == "star": Game.world.deeds._star_at = 0.0
		elif x == "goblin": Game.world.deeds.goblin()
		elif x == "moon": Net.ev("h_moon", [30.0])
		elif x == "map": Game.ui.hud.big_map = not Game.ui.hud.big_map
		elif x.begins_with("drop:"): Game.world.reward_drop(Game.world.me.global_position + Game.world.me.look() * 4.0 + Vector3(0, 0.6, 0), int(x.substr(5)))
		elif x == "gold": Game.me.gold += 9999
		elif x == "clearland": # разогнать все стаи, потом открыть все сундуки: хватит ли грошей и сколько вещей
			var cw := Game.world; var cs := Game.me; var need := 0; for th in cw.things: if th.kind == "chest": need += th.cost()
			var g0 := cs.gold; var i0 := cs.items.values().reduce(func(p: int, q: int) -> int: return p + q, 0) as int; var kn := 0; var part := []; var N: int = cw.deeds.packs.size(); var k0 := 0
			for q: Dictionary in cw.deeds.packs:
				if not q.on: cw.deeds._wake_pack(q)
				for e in cw.elist.duplicate(): if not e.dead and e.def.ai != "static": e._kill(1, Vector3.UP); kn += 1
				k0 += 1; if k0 == int(N * 0.5) or k0 == int(N * 0.75): part.append(cs.gold - g0)
			for l in cw.loots: if l.kind == "coin" and not l.used: cs.gold += l.n; l.used = true
			print("ЗЕМЛЯ %d: сундуков %d на %d грошей; с %d врагов из %d стай %d (на половине стай %d, на трёх четвертях %d)" % [cw.desc.depth, cw.things.filter(func(t: Thing) -> bool: return t.kind == "chest").size(), need, kn, N, cs.gold - g0, part[0], part[1]])
			for th in cw.things: if th.kind in ["chest", "trophy", "cursed", "timed"]: th.info.clear = true; Net.ev("h_open", [th.key, Net.me(), {}])
			await get_tree().create_timer(1.5).timeout; var wn := 0
			for l in cw.loots.duplicate():
				if not l.big() or l.used: continue
				if l.kind == "item": cs.add_item(l.id); l.used = true
				else: wn += 1
			print("  вещей из коробов %d, оружия %d, грошей осталось %d" % [(cs.items.values().reduce(func(p: int, q: int) -> int: return p + q, 0) as int) - i0, wn, cs.gold - g0])
		elif x == "calm": Game.world.director.on = false
		elif x.begins_with("lay:"): # выложить вещи дугой перед собой: lay:hive+dv_rog
			var lm := Game.world.me; var ll := x.substr(4).split("+"); var i := 0
			for q: String in ll: var an := lm.yaw + (i - (ll.size() - 1) * 0.5) * -0.3; i += 1; Game.world.drop("diva" if q.begins_with("dv_") else "item", lm.global_position + Vector3(-sin(an), 0.3, -cos(an)) * 3.4, {"id": q}, Vector3.ZERO)
		elif x == "loot": var lw := Game.world; print("ДОБЫЧА вижу %s, у меня вещей %d, грошей %d, коробов открыто %d" % [lw.loots.filter(func(l: Loot) -> bool: return l.big()).map(func(l: Loot) -> String: return l.kind + ":" + l.id), Game.me.items.values().reduce(func(a: int, b: int) -> int: return a + b, 0) if Game.me.items is Dictionary else Game.me.items.size(), Game.me.gold, lw.things.filter(func(q: Thing) -> bool: return q.kind == "chest" and q.used).size()])
		elif x == "grab":
			for l in Game.world.loots:
				if l.big() and l.kind == "item": var pl := Game.world.me; pl.global_position = l.global_position + Vector3(0.6, 0.3, 0); pl._cur = pl.global_position; pl._prev = pl._cur; print("БЕРУ ", l.id); l.use(); break
		elif x.begins_with("icon:"): # нажать N-ю живую вещь в котле
			var k := int(x.substr(5)); var l := Game.ui.win.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.disabled and b.tooltip_text != "") if Game.ui.win else []
			print("ВЕЩЕЙ В КОТЛЕ %d" % l.size()); if k < l.size(): print("КЛАДУ ", (l[k] as Button).tooltip_text.get_slice("\n", 0)); (l[k] as Button).pressed.emit()
		elif x == "sum": print("СУМА ", Game.me.items, " наборы ", Game.me.sets, " пары ", Game.me.syn, " пчёл ", Game.me.bees())
		elif x == "swarms": for h: Hero in Game.world.heroes.values(): print("РОЙ у %s: %d" % [h.hname, h.swarm.n if h.swarm else 0])
		elif x == "card":
			var l := Game.ui.win.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "") if Game.ui.win else []
			print("КАРТ %d: %s" % [l.size(), l.map(func(b: Button) -> String: return _texts(b).get_slice(" |", 0))]); if l.size() > 1: (l[1] as Button).pressed.emit()
		elif x.begins_with("press:"): # нажать кнопку окна по надписи
			var hit := false
			for b in Game.ui.find_children("*", "Button", true, false):
				var bt := b as Button; var tx := bt.text
				for lb in bt.find_children("*", "Label", true, false): tx += " " + (lb as Label).text
				if bt.is_visible_in_tree() and (bt.text == x.substr(7) if x[6] == "=" else tx.containsn(x.substr(6))): print("НАЖАЛ ", tx, " выключена=", bt.disabled); hit = true; if not bt.disabled: bt.pressed.emit()
				if hit: break
			if not hit: print("НЕТ КНОПКИ ", x.substr(6))
		elif x == "talkbench":
			var pb := (load("res://assets/voice/rus_gate_0.ogg") as AudioStream).instantiate_playback(); pb.start(0.0); var mr := AudioServer.get_mix_rate(); var src := PackedVector2Array(); src = pb.mix_audio(16000.0 / mr, 16000 * 3) if false else pb.mix_audio(1.0, int(mr * 3.0)); var id2 := 0; var ce := 0; var cd := 0; var es := 0.0; var ss := 0.0; var r := mr / 16000.0
			for k in 70:
				var pcm := PackedFloat32Array(); pcm.resize(640); for i in 640: pcm[i] = src[mini(int((k * 640 + i) * r), src.size() - 1)].x
				var t0 := Time.get_ticks_usec(); var b := Talk.encode(pcm, k, id2); id2 = Talk._end; var t1 := Time.get_ticks_usec(); var o := Talk.decode(b); var t2 := Time.get_ticks_usec(); ce += t1 - t0; cd += t2 - t1
				for i in 640: es += pow(o[i].x * 32768.0 / 32000.0 - pcm[i], 2); ss += pcm[i] * pcm[i]
			print("ГОЛОС сжатие %.2f мс, раскрытие %.2f мс на посылку, чистота %.1f дБ, частота %d" % [ce / 70000.0, cd / 70000.0, 10.0 * log(ss / maxf(es, 1e-9)) / log(10.0), int(mr)])
		elif x.begins_with("fake:"): var pb2 := (load("res://assets/voice/%s.ogg" % x.substr(5)) as AudioStream).instantiate_playback(); pb2.start(0.0); Talk.fake = pb2
		elif x == "listen": Talk.keep = true
		elif x.begins_with("opt:"): var oq := x.split(":"); Save.p.set[oq[1]] = float(oq[2]); Sfx.apply_volumes()
		elif x.begins_with("quiet:"): Talk.fake_k = float(x.substr(6))
		elif x == "talkeven": # одна и та же речь с микрофонов разной громкости: что слышал друг раньше и что слышит теперь
			for f: String in ["rus_gate_0", "witch_gate_0"]:
				for k: float in [1.0, 0.3, 0.1, 0.03, 0.01]:
					var pb := (load("res://assets/voice/%s.ogg" % f) as AudioStream).instantiate_playback(); pb.start(0.0); var mr := AudioServer.get_mix_rate(); var need := ceili(640 * mr / 16000.0); var o1 := []; var o2 := []; var pk := 0.0; var idle := []
					Talk.agc = 6.0; Talk._env = 0.025; Talk._hush = 0.0015
					for i in 100:
						var b := pb.mix_audio(1.0, need); if b.size() < need: b.resize(need)
						for j in need: b[j] = b[j] * k + Vector2.ONE * randf_range(-0.0006, 0.0006)
						var pcm := Talk.even(b, mr / 16000.0, 1.0); var s := 0.0
						for v in pcm: s += v * v; pk = maxf(pk, absf(v))
						if Talk.speech and i > 20: o1.append(Talk.raw); o2.append(sqrt(s / 640.0))
						if Talk._hang <= 0.2: idle.append(sqrt(s / 640.0))
					o1.sort(); o2.sort(); idle.sort(); var db := func(l: Array, q: float) -> float: return 20.0 * log(maxf(l[int(l.size() * q)], 1e-6)) / log(10.0) if l.size() > 0 else -120.0
					print("РОВНО %s ×%.2f: было %.0f дБ (с ползунком ×3 %.0f), стало %.0f дБ, пик %.2f, шум в паузе %.0f дБ, усиление %.1f, речи %d" % [f, k, db.call(o1, 0.6), db.call(o1, 0.6) + 9.5, db.call(o2, 0.6), pk, db.call(idle, 0.5), Talk.agc, o1.size()])
		elif x == "heard":
			for id: int in Talk.ears: print("СЛЫШУ %d: посылок %d, громкость %.2f, говорит сейчас %.2f" % [id, Talk.ears[id].got, Talk.ears[id].level, Talk.talking(id)])
			print("ГОВОРЮ послано %d, вещаю %s, усиление %.1f | на выходе пик %.1f дБ" % [Talk.sent, Talk.live, Talk.agc, Talk.loud]); var by := PackedByteArray(); by.resize(Talk.dump.size() * 2)
			for i in Talk.dump.size(): by.encode_s16(i * 2, clampi(int(Talk.dump[i] * 32767.0), -32768, 32767))
			if by.size() > 0: var wv := AudioStreamWAV.new(); wv.format = AudioStreamWAV.FORMAT_16_BITS; wv.mix_rate = 16000; wv.data = by; wv.save_to_wav(OS.get_environment("TRI_SHOTS").path_join("heard_%s.wav" % Net.mode))
		elif x.begins_with("emf:"): var ef := x.split(":"); var pm: Player = Game.world.me; pm.emo_freeze = float(ef[2]); pm._emo_last = -9.0; pm.start_emote(ef[1])
		elif x.begins_with("wheel:"): Input.action_press("emote"); await get_tree().create_timer(0.15).timeout; Game.ui.wheel.push(Vector2.from_angle(float(x.substr(6)) * TAU / 8.0 - PI * 0.5) * 140.0)
		elif x == "wheelgo": Input.action_release("emote")
		elif x.begins_with("scroll:"):
			for i in absi(int(x.substr(7))): var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_WHEEL_UP if int(x.substr(7)) > 0 else MOUSE_BUTTON_WHEEL_DOWN; ev.pressed = true; ev.position = get_viewport().get_visible_rect().size * 0.5; ev.global_position = ev.position; Input.parse_input_event(ev)
		elif x == "count":
			print("СЧЁТ героев %d, оружия %d, заговоров %d, оберегов %d, даров %d, нечисти %d, вожаков %d, земель %d, дел %d, режимов %d, примет %d" % [Data.CLASSES.size(), Data.WEAPONS.size(), Data.SPELLS.size(), Data.ITEMS.size(), Data.BOONS.size(), Data.ENEMIES.size(), Data.BOSSES.size(), Data.BIOMES.size() - 1, Data.OBJECTIVES.size(), Data.MODES.size(), Data.OMENS.size()])
			for hc: String in Data.CLASSES:
				var ns := Drevo.nodes(hc); var s := 0
				for q: Variant in ns.values(): s += int((q as Dictionary).get("max", 1))
				print("  древо ", hc, " ", ns.size(), " узлов, очков ", s)
			print("  с пределом: ", Data.ITEMS.keys().filter(func(id: String) -> bool: return Data.item_max(id) < 10).size())
		elif x == "ears": Voice.said.connect(func(who: String, s: String, _c: Color) -> void: print("РЕЧЬ %.0f %s: %s" % [Game.world.time, who, s]))
		elif x == "slayboss":
			for e in Game.world.elist.duplicate(): if e.is_boss(): e.hp = 1.0; e.immune = false; Net.ev("h_die", [e.id, Net.me(), Vector3.FORWARD, 10, 40])
		elif x == "hudoff": Game.ui.hud.visible = false
		elif x.begins_with("emo:"): Game.world.me.start_emote(x.substr(4))
		elif x == "siege":
			var D: Director = Game.world.director; var pt: Vector2 = Game.world.level.pois.portal; Game.world.me.global_position = Game.world.level.at(pt + Vector2(5, 5), 0.3); Game.world.me._cur = Game.world.me.global_position; Game.world.me._prev = Game.world.me._cur; D._gate_start()
		elif x == "done": if Game.world.director: Game.world.director.complete()
var _pf := [0.0, 0.0, 0.0, 0.0, 0.0]
var _pn := 0
func _measure() -> void:
	var v := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true)
	_pf[0] += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0; _pf[1] += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0; _pf[2] += RenderingServer.viewport_get_measured_render_time_cpu(v) + RenderingServer.get_frame_setup_time_cpu(); _pf[3] += RenderingServer.viewport_get_measured_render_time_gpu(v); _pf[4] += Game.world.elist.size(); _pn += 1
func _shot(p: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(p); print("SHOT ", p)
## Встать лицом к вещи: go:chest, go:trophy, go:seal...
func _to(k: String) -> void:
	var w := Game.world; var pl := w.me; var p := Vector3.INF; var bd := 1e9; var r := 3.4
	if k.begins_with("pt"): p = w.level.at(w.deeds.main.pts[int(k.substr(2))]); r = 3.4
	elif k == "dummy": p = w.level.at(w.level.pois.dummy[1]); r = 6.5
	elif k == "main": p = w.level.at(w.deeds.main.pts[0]); r = 9.0
	elif k == "camp":
		for q: Dictionary in w.deeds.list:
			if q.k == "camp" and p == Vector3.INF: p = w.level.at(q.p); r = 16.0
	else:
		for th in w.things: if th.kind == k and not th.used: var d := th.global_position.distance_to(pl.global_position); if d < bd: bd = d; p = th.global_position; r = 3.2 + maxf(th.reach, 0.0)
	if p == Vector3.INF: print("нет такой вещи: ", k); return
	var a := 0.0; var q2 := Vector2(p.x, p.z)
	for i in 12: a = i * TAU / 12.0; q2 = Vector2(p.x, p.z) + Vector2(cos(a), sin(a)) * r; if w.level.walkable(q2): break
	pl.global_position = w.level.at(q2, 0.3); pl._cur = pl.global_position; pl._prev = pl._cur; pl.velocity = Vector3.ZERO; pl.yaw = atan2(q2.x - p.x, q2.y - p.z); pl.pitch = -0.08
func _report() -> void:
	if _pn > 0: print("PERF логика=%.2f физика=%.2f рисование_ЦП=%.2f ВИДЕО=%.2f мс, при врагах %.0f" % [_pf[0] / _pn, _pf[1] / _pn, _pf[2] / _pn, _pf[3] / _pn, _pf[4] / _pn])
	fps_log.sort(); var n := fps_log.size(); if n < 10: print("REPORT few frames"); return
	var sum := 0.0; for x: float in fps_log: sum += x
	var st := Game.me; print("REPORT t=%.1f fps_avg=%.0f p99_ms=%.1f max_ms=%.0f state=%s obj=%s hp=%.0f/%.0f lvl=%d gold=%d kills=%d dmg=%.0f taken=%.0f enemies=%d items=%d draw=%d nodes=%d" % [t, n / sum, fps_log[int(n * 0.99)] * 1000.0, fps_log[-1] * 1000.0, Game.state, Game.world.obj if Game.world else {}, st.hp if st else 0.0, st.max_hp() if st else 0.0, st.level if st else 0, st.gold if st else 0, st.kills if st else 0, st.damage if st else 0.0, st.taken if st else 0.0, Game.world.elist.size() if Game.world else 0, st.items.size() if st else 0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])

## Сверка сетки путей с настоящими телами: где сетка обещает проход, а капсула не помещается.
func _nav() -> void:
	var l := Game.world.level; var sp := Game.world.space(); var q := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.4; c.height = 1.6; q.shape = c; q.collision_mask = 1
	var free := 0; var bad := 0; var steep := 0; var who := {}
	for y in l.GN:
		for x in l.GN:
			var i := Vector2i(x, y); if l.grid.is_point_solid(i): continue
			var p := l.grid.get_point_position(i); if p.length() > l.R - 1.0: continue
			free += 1; var h := l.height(p.x, p.y); var g := maxf(absf(l.height(p.x + 0.4, p.y) - l.height(p.x - 0.4, p.y)), absf(l.height(p.x, p.y + 0.4) - l.height(p.x, p.y - 0.4))) / 0.8
			if g > 1.28: steep += 1
			q.transform = Transform3D(Basis(), Vector3(p.x, h + 1.45, p.y))
			for r in sp.intersect_shape(q, 2):
				var n: Node = r.collider; if n.name.begins_with("Ground") or n.has_meta("ground"): continue
				bad += 1; var k := "%s/%s" % [n.get_parent().name, n.name]; k = k.rstrip("0123456789@"); who[k] = int(who.get(k, 0)) + 1; break
	var lost := []; var a: Vector2 = Vector2(Game.world.me.global_position.x, Game.world.me.global_position.z)
	for k: String in l.pois: for p: Variant in (l.pois[k] if l.pois[k] is Array else [l.pois[k]]): if p is Vector2: var w := l.path(a, p); if w.size() == 0 or w[-1].distance_to(p) > 4.0: lost.append([k, p.round(), w[-1].distance_to(p) if w.size() > 0 else -1.0])
	for th in Game.world.things: var p := Vector2(th.global_position.x, th.global_position.z); var w := l.path(a, p); if w.size() == 0 or w[-1].distance_to(p) > 4.5: if th.kind != "urn": lost.append([th.key, p.round(), w[-1].distance_to(p) if w.size() > 0 else -1.0])
	print("ЯМЫ %d клеток из %d, подъёмов %d" % [l.pockets, l.GN * l.GN, l.ramps]); print("NAV %s свободно %d, не пройти %d (%.1f%%), круто %d, виновники %s, недостижимы %s" % [Game.world.desc.biome, free, bad, 100.0 * bad / maxi(free, 1), steep, who, lost])
## Кто в кого врос: след каждой модели на трёх высотах, пересечения по площади.
var _hulls := {}
func _hull(m: String) -> Array:
	if _hulls.has(m): return _hulls[m]
	var me := Models.mesh_of(m); var o := []
	for z: Vector2 in [Vector2(0.15, 1.1), Vector2(1.1, 2.6), Vector2(2.6, 7.0)]:
		var pts := PackedVector2Array()
		for s in me.get_surface_count(): for v: Vector3 in me.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: if v.y >= z.x and v.y <= z.y: pts.append(Vector2(v.x, v.z))
		o.append(Geometry2D.convex_hull(pts) if pts.size() > 3 else PackedVector2Array())
	_hulls[m] = o; return o
static func _area(p: PackedVector2Array) -> float:
	var s := 0.0; for i in p.size(): var a := p[i]; var b := p[(i + 1) % p.size()]; s += a.x * b.y - a.y * b.x
	return absf(s) * 0.5
func _overlap() -> void:
	var w := Game.world; var l: Array = w.level.placed.duplicate(); var nb := l.size()
	for th in w.things: if th.mesh and Thing.MODEL.has(th.kind): l.append(["#" + th.kind, th.mesh.global_transform, Thing.MODEL[th.kind]])
	for p: Node3D in w.loots: l.append(["#добыча", p.global_transform, "p_urn"])
	var S := []; var grid := {}; var who := {}; var ex := {}; var n := 0
	for i in l.size():
		var t: Transform3D = l[i][1]; var hs := _hull(l[i][2] if l[i].size() > 2 else l[i][0]); var o := []; var mx := 0.0
		for h: PackedVector2Array in hs:
			var q := PackedVector2Array(); for v in h: var g := t * Vector3(v.x, 0, v.y); q.append(Vector2(g.x, g.z)); mx = maxf(mx, Vector2(g.x - t.origin.x, g.z - t.origin.z).length())
			o.append(q)
		S.append([o, mx, Vector2(t.origin.x, t.origin.z), t.origin.y]); (grid.get_or_add(Vector2i((S[i][2] as Vector2 / 12.0).floor()), []) as Array).append(i)
	for i in l.size():
		var c := Vector2i((S[i][2] as Vector2 / 12.0).floor())
		for y in range(-1, 2): for x in range(-1, 2):
			for j: int in grid.get(c + Vector2i(x, y), []):
				if j <= i or (S[i][2] as Vector2).distance_to(S[j][2]) > S[i][1] + S[j][1]: continue
				var bad := 0.0; var lv := -1
				for k in 3:
					var a: PackedVector2Array = S[i][0][k]; var b: PackedVector2Array = S[j][0][k]; if a.size() < 3 or b.size() < 3: continue
					var ar := 0.0; for r: PackedVector2Array in Geometry2D.intersect_polygons(a, b): ar += _area(r)
					var f := ar / maxf(minf(_area(a), _area(b)), 0.01); if f > bad: bad = f; lv = k
				if bad > 0.12:
					var nm := [l[i][0], l[j][0]]; nm.sort(); var key := "%s+%s/%d" % [nm[0], nm[1], lv]; who[key] = int(who.get(key, 0)) + 1; n += 1
					if not ex.has(key): ex[key] = (S[i][2] as Vector2).round()
	var ks := who.keys(); ks.sort_custom(func(a: String, b: String) -> bool: return who[a] > who[b]); var s := ""
	for k: String in ks.slice(0, 40): s += "%s=%d@%d,%d  " % [k, who[k], ex[k].x, ex[k].y]
	print("ВРОСЛИ %s/%s: %d пар из %d предметов: %s" % [w.desc.kind, w.desc.biome, n, l.size(), s])
## Второй чур рядом, как его видят друзья: twin:герой:верхом:скорость:облик:ступа:спутник:оружие
var _tw: Hero
var _twv := [0.0, 0.0]
func _twin(q: PackedStringArray) -> void:
	var w := Game.world; var me := w.me; var g := func(i: int, d: String) -> String: return q[i] if q.size() > i and q[i] != "" else d
	if _tw: w.heroes.erase(99); _tw.queue_free(); if _tw.pet: _tw.pet.queue_free()
	var i: Dictionary = (Net.players[Net.me()] as Dictionary).duplicate(true); i.cls = g.call(1, "smith"); i.name = "Двойник"; i.w = g.call(7, Data.CLASSES[i.cls].weapon); i["sk"] = {"h": g.call(4, ""), "s": g.call(5, ""), "p": g.call(6, ""), "g": {}}; Net.players[99] = i
	_tw = Hero.new(); _tw.peer = 99; _tw.w = w; w.add_child(_tw); var f := me.look(); f.y = 0; _tw.global_position = me.global_position + f.normalized() * 3.4; _tw.yaw = me.yaw + PI; _tw.build(); w.heroes[99] = _tw; _tw.set_mount(q.size() > 2 and q[2] == "1"); _twv = [float(g.call(3, "0")), 0.0]; _tw._np = _tw.global_position; _tw._ny = _tw.yaw
func _twin_go(dt: float) -> void:
	if _tw == null or not is_instance_valid(_tw): return
	var s := float(_twv[0]); if s == 0.0: _tw._nv = Vector3.ZERO; return
	_twv[1] += dt; var a := float(_twv[1]) * s / 5.0; var c := Vector2(Game.world.me.global_position.x, Game.world.me.global_position.z) + Vector2.from_angle(a) * 5.0; var o := _tw._np; _tw._np = Game.world.level.at(c); _tw._nv = (_tw._np - o) / maxf(dt, 0.001); _tw._nt = 0.0; _tw.ground = true; _tw._ny = atan2(-_tw._nv.x, -_tw._nv.z)
func _wxset(sk: Weather) -> void:
	for k: String in Weather.KEYS: sk.v[k] = float(Weather.MIX[sk.kind].get(k, 0.0))
	sk._tone()
## Все стволы в именных скинах: arms:1 или arms:2.
func _arms(n: int) -> void:
	var f := Panels._frame("Именные скины %d" % n, 1500); var g := GridContainer.new(); g.columns = 6; (f[1] as VBoxContainer).add_child(g); g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6)
	for w: String in Data.WEAPONS: g.add_child(Wardrobe.tile("g_%s_%d" % [w, n], Vector2(244, 172), false, false, Data.WEAPONS[w].name))
	Game.ui.open(f[0], "skins")
## Зверинец: zoo:скорость:стоит:первый:сколько ставит спутников в ряд перед камерой.
var _zo := []
var _zs := [0.0, 0.0]
func _zoo(q: PackedStringArray) -> void:
	for z: Array in _zo: z[0].queue_free()
	_zo.clear(); var me := Game.world.me; var f := me.look(); f.y = 0; f = f.normalized(); var r := Vector3(-f.z, 0, f.x); var l: Array = Skins.PETS.keys().slice(int(q[3]), int(q[3]) + int(q[4])); _zs = [float(q[1]), float(q[2])]
	for i in l.size():
		var id := "p_" + String(l[i]); var n := Pet.make(id); Game.world.add_child(n); var p := me.global_position + f * 3.3 + r * (i - (l.size() - 1) * 0.5 - 0.5) * 0.92; n.global_position = Game.world.level.at(Vector2(p.x, p.z), float(Skins.row(id)[4]) * 0.35); n.rotation.y = me.yaw + PI + float(q[5] if q.size() > 5 else "0.5"); _zo.append([n, Pet.beast(id, n), float(Skins.row(id)[4]) > 0.3])
func _zoo_go(dt: float) -> void:
	for z: Array in _zo: (z[1] as Beast).tick(dt, float(_zs[0]), z[2], float(_zs[1]))
## Проверка спутников: сколько кадров тело было внутри предмета, как далеко отставали, сколько раз прыгали.
var _pc := {}
func _pet_go(dt: float) -> void:
	if not a.has("--pets") or Game.world == null or Game.world.level == null or Game.world.me == null: return
	for p in Pet.all:
		if not p.visible or p.h == null or p.h.w.level == null: continue
		var c: Dictionary = _pc.get_or_add(p.id, {"n": 0, "in": 0, "soft": 0, "far": 0.0, "max": 0.0, "jump": 0, "last": p.global_position, "ex": "", "hero": 0, "old": 0, "g": p.global_position, "gv": Vector3.ZERO}); c.n += 1
		var q := p._probe(p.global_position + Vector3(0, p.rad + 0.12, 0)); (q.shape as SphereShape3D).radius = p.rad * 0.8; var hit := p.h.w.space().intersect_shape(q, 1); (q.shape as SphereShape3D).radius = p.rad
		if not hit.is_empty(): c.in += 1; c.ex = "%s в %s" % [str(p.global_position.round()), str((hit[0].collider as Node).get_parent().name)]
		if p.h.w.level._blocked(p.h.w.level.soft, Vector2(p.global_position.x, p.global_position.z), p.rad * 0.5): c.soft += 1
		var d := p.global_position.distance_to(p.h.global_position); c.far += d; c.max = maxf(c.max, d); if d < 0.45 + p.rad: c.hero += 1
		if p.global_position.distance_to(c.last) > maxf(2.0, 45.0 * dt): c.jump += 1
		c.last = p.global_position; var f := Vector3(-sin(p.h.yaw), 0, -cos(p.h.yaw)); var to := p.h.global_position + Vector3(-f.z, 0, f.x) * 1.9 + f * 2.8; to.y = p.h.w.level.height(to.x, to.z) + p._fly; c.gv = (c.gv as Vector3).lerp((to - c.g) * 3.4, 1.0 - exp(-dt * 6.0)); c.g += c.gv * dt # как ходил прежний спутник: прямо к месту
		q = p._probe(c.g + Vector3(0, p.rad + 0.12, 0)); (q.shape as SphereShape3D).radius = p.rad * 0.8; if not p.h.w.space().intersect_shape(q, 1).is_empty() or p.h.w.level._blocked(p.h.w.level.soft, Vector2(c.g.x, c.g.z), p.rad * 0.5): c.old += 1
		(q.shape as SphereShape3D).radius = p.rad
func _pet_say() -> void: for k: String in _pc: var c: Dictionary = _pc[k]; print("СПУТНИК %s: кадров %d, в предмете %.2f%%, в кусте %.2f%%, вплотную к герою %.2f%%, до хозяина в среднем %.1f м, наибольшее %.1f, прыжков %d, по-старому был бы в предметах %.2f%% %s" % [k, c.n, 100.0 * c.in / c.n, 100.0 * c.soft / c.n, 100.0 * c.hero / c.n, c.far / c.n, c.max, c.jump, 100.0 * c.old / c.n, c.ex])
## Дрожит ли ступа под собственной камерой: разброс места в кадре на ходу.
func _jit() -> void:
	var me := Game.world.me; Game.bot = true; var a := []; var t0 := t
	while t - t0 < 3.0:
		me.inp.mv = Vector2(0, -1); await get_tree().process_frame; if me.stupa == null or t - t0 < 1.0: continue
		a.append(me.cam.global_transform.affine_inverse() * me.stupa.global_position)
	me.inp.mv = Vector2.ZERO; Game.bot = false; var m := Vector3.ZERO; for q: Vector3 in a: m += q / a.size()
	var d := 0.0; var st := 0.0; for i in a.size(): d = maxf(d, (a[i] - m).length()); st += (a[i] - a[maxi(i - 1, 0)]).length() / a.size()
	print("СТУПА кадров %d, наибольший сдвиг %.3f м, в среднем за кадр %.4f м" % [a.size(), d, st])
## Гонка живым полётом: ступа летит по-настоящему, правит автомат. Второе число: насколько поздно он замечает кольцо.
func _race(late: float) -> void:
	var w := Game.world; var D: Deeds = w.deeds; var pl := w.me; var d := {}; Game.bot = true
	for q: Dictionary in D.list: if q.k == "race": d = q
	if d.is_empty(): print("ГОНКА: на этой земле нет"); return
	pl.global_position = w.level.at(d.p + Vector2(3, 3), 0.3); pl._cur = pl.global_position; pl._prev = pl._cur; D.used(1, "race#%d" % int(d.id), pl.global_position); await get_tree().create_timer(0.3).timeout
	var all := float(d.t); var len := (d.ex as Array).size(); var seen := 0; var wait := 0.0; var aim := pl.global_position
	while int(d.st) == 2:
		var dt := get_process_delta_time(); if not pl.mounted: pl.set_mount(true)
		if int(d.n) != seen: seen = int(d.n); wait = late
		wait -= dt; if int(d.n) < (d.ex as Array).size() and wait <= 0.0: aim = D.ring_at(d, int(d.n))
		var v := aim - pl.global_position; pl.yaw = lerp_angle(pl.yaw, atan2(-v.x, -v.z), 1.0 - exp(-dt * 6.0)); pl.inp.mv = Vector2(0, -1); pl.inp.jump_h = v.y > 0.3; await get_tree().process_frame
	print("ГОНКА late=%.2f: итог %s, осталось %.0f из %.0f с, колец %d из %d" % [late, "победа" if int(d.st) == 3 else "не успел", d.t, all, seen if int(d.st) != 3 else len, len]); pl.inp.mv = Vector2.ZERO; Game.bot = false
## Пройти побочное дело так, как это сделал бы игрок: начать, выполнить, дождаться награды.
func _deed(k: String) -> void:
	var w := Game.world; var D: Deeds = w.deeds; var pl := w.me; var d := {}
	for q: Dictionary in D.list: if q.k == k: d = q
	if d.is_empty(): print("ДЕЛО %s: на этой земле нет" % k); return
	pl.global_position = w.level.at(d.p) + Vector3(0, 0.3, 0); var l0 := w.loots.size(); await get_tree().create_timer(0.5).timeout
	if k == "star": D._star_at = 0.0
	else: D.used(1, ("stone#%d#0" if k == "choir" else ("domovoy#%d#0" if k == "domovoy" else k + "#%d")) % int(d.id), pl.global_position)
	if k == "plyas": pl.yaw = 0.0; pl.pitch = -0.5
	for i in 160 if k not in ["plyas", "ryba", "repka", "banya"] else 700:
		await get_tree().create_timer(0.4 if k not in ["plyas", "ryba", "repka"] else 0.12).timeout
		if int(d.st) >= 3: break
		if i == (5 if k not in ["plyas", "ryba", "repka"] else 26) and Game.world.me: _shot(OS.get_environment("TRI_SHOTS").path_join("deed_%s.png" % k))
		match k:
			"race": if (d.ex as Array).size() > int(d.n): pl.global_position = d.ex[int(d.n)]
			"tir": for e: Enemy in w.elist.duplicate(): if e.type == "target" and not e.dead: e.damage(9999.0, 1, {}, Vector3.ZERO); break
			"repka":
				var rp: Vector3 = w.level.at(d.p); pl.global_position = rp + Vector3(0, 0.2, 5.5); pl.yaw = 0.0; pl.pitch = -0.12; D.used(1, "repka#%d" % int(d.id), rp)
				if i == 2: _shot(OS.get_environment("TRI_SHOTS").path_join("deed_repka0.png"))
			"ryba": if (D._st.get(int(d.id), {}) as Dictionary).get("bite", false): D.used(1, "ryba#%d" % int(d.id), pl.global_position)
			"domovoy":
				if i % 5 == 4: for q in 6: if q not in d.ex: D.used(1, "domovoy#%d#%d" % [int(d.id), q], pl.global_position); break
			"plyas": if not (d.ex as Array).is_empty(): var c := D.pad(d, int(d.ex[0])); pl.global_position = w.level.at(c) + Vector3(0, 0.2, 0)
			"kurgan": if D._prince and i > 8: D._prince.damage(99999.0, 1, {}, Vector3.ZERO)
			"star": if is_instance_valid(D._star) and i > 10: D._star.damage(99999.0, 1, {}, Vector3.ZERO)
			"choir": if int(d.st) == 2 and not D.showing(int(d.id)): D.used(1, "stone#%d#%d" % [int(d.id), int(d.ex[D._pos])], pl.global_position)
	if k == "repka": await get_tree().create_timer(2.5).timeout; _shot(OS.get_environment("TRI_SHOTS").path_join("deed_repka2.png"))
	await get_tree().create_timer(1.5).timeout; print("ДЕЛО %s: итог %d, добычи прибыло %d" % [k, int(d.st), w.loots.size() - l0])
## Честность дуба: сто тысяч игр по тем же правилам, что в окне. Диск не трогает.
func _oaksim() -> void:
	Save.hold = true; var was: Dictionary = Save.p.oak.duplicate(true); var e0 := int(Save.p.embers)
	for i in Duplo.RANGES.size():
		var wins := 0; Save.p.embers = 1 << 40; var a := int(Save.p.embers); for k in 60000: if Duplo.play_num(i, 1 + k % int(Duplo.RANGES[i][0]), 20).pay > 0: wins += 1
		print("ДУБ число 1-%d: побед %.3f%%, возврат %.1f%%" % [Duplo.RANGES[i][0], wins / 600.0, 100.0 + (int(Save.p.embers) - a) / 12000.0])
	var w := 0; var t := 0; var ups := [0, 0]; Save.p.embers = 1 << 40
	for k in 60000: Save.p.oak.bank = 1000; var q := Duplo.pull(10); var r := Duplo.rank(int(q.c)); var g := Duplo.guess(r < 4 or r == 4 and k % 2 == 0); w += int(g.win); t += int(g.tie)
	print("ДУБ щедрый: побед %.2f%%, ровня %.2f%%, возврат %.1f%%" % [w / 600.0, t / 600.0, (w * 2 + t) / 600.0]); w = 0; t = 0
	for k in 60000: Save.p.oak.bank = 0; var q := Duplo.pull(10); var r := Duplo.rank(int(q.c)); var g := Duplo.guess(r < 4 or r == 4 and k % 2 == 0); w += int(g.win); t += int(g.tie)
	print("ДУБ хитрый: побед %.2f%%, ровня %.2f%%, возврат %.1f%%, дупло %d" % [w / 600.0, t / 600.0, (w * 2 + t) / 600.0, int(Save.p.oak.bank)]); var sum := 0
	for k in 3000: # дупло конечно: сколько можно вынести за один поход
		Save.p.embers = 200; Save.p.oak = {"bank": 60, "card": {}, "played": 0, "won": 0, "best": 0}
		for z in 400:
			var v := mini(20, mini(int(Save.p.oak.bank), int(Save.p.embers))); if v < 5: break
			var q := Duplo.pull(v); var r := Duplo.rank(int(q.c)); Duplo.guess(r < 4 or r == 4 and z % 2 == 0)
		sum += int(Save.p.embers) - 200; ups[int(int(Save.p.embers) > 200)] += 1
	print("ДУБ дупло 60: в среднем вынесено %.1f, в плюсе %d из 3000" % [sum / 3000.0, ups[1]]); Save.p.oak = was; Save.p.embers = e0; Save.hold = false
## Диковины настоящими находками: отдых не должен обрываться от смены вещи, кости уходят с одного броска.
func _divacheck() -> void:
	var me := Game.world.me; var st := Game.me; var say := func(t: String) -> void: print("ДИКОВИНА %s: в руках %s, отдых %.1f, вещей %d" % [t, st.act if st.act != "" else "пусто", st.act_cd, st.items.size()])
	for q: String in ["whetstone", "goosefat", "horseshoe"]: st.add_item(q)
	var grab := func(id: String) -> void:
		var l := Game.world.drop("diva", me.global_position + Vector3(0.6, 0.4, 0), {"id": id}, Vector3.ZERO); await get_tree().create_timer(0.8).timeout
		l.take(); await get_tree().process_frame
	await grab.call("dv_tonic"); say.call("взял настойку"); me.diva(); say.call("выпил"); var was := st.act_cd
	await grab.call("dv_rog"); say.call("сменил на рог"); me.diva(); var ok1 := st.act_cd > 0.0 and st.act_cd <= was; say.call("дунул, пока руки отдыхают")
	await grab.call("dv_tonic"); say.call("вернул настойку"); var ok2 := st.act_cd > was - 6.0 and st.act_cd < was
	await grab.call("dv_dice"); say.call("взял кости"); var set0 := str(st.items); me.diva(); say.call("бросил"); var ok3 := st.act == "" and str(st.items) != set0
	var set1 := str(st.items); me.diva(); say.call("бросил ещё раз"); var ok4 := str(st.items) == set1; await grab.call("dv_rog"); say.call("взял рог"); var ok5 := st.act_cd > 0.0
	print("ДИКОВИНЫ ИТОГ отдых держится %s %s, кости разовые %s, второй бросок пуст %s, кости отдых не сняли %s" % [ok1, ok2, ok3, ok4, ok5])
## Все речи всех вожаков: есть ли запись, звучит ли, и не просела ли песня.
func _bossay() -> void:
	var b := Game.world.boss
	if b == null: print("РЕЧЬ нет вожака"); return
	var n := 0; var bad := []; var bus := AudioServer.get_bus_index("Music"); var t0: String = b.type
	for t: String in Data.BOSSES:
		b.type = t
		for sub: String in ["", "2", "_end", "_kill"]: for i in (Rus.T.get("b_" + t + sub, []) as Array).size(): Voice._bl = -99.0; Voice._bp.stream = null; Voice.boss(b, i, sub); n += 1; if Voice._bp.stream == null or not Voice._bp.playing: bad.append(t + sub + str(i))
	b.type = t0; print("РЕЧЬ проверено %d, без звука %s, песня %s, глушение %s" % [n, bad, Sfx.cur, AudioServer.is_bus_effect_enabled(bus, 0)])
## Ловушка на нечисловые положения (--nan): называет первую испорченную вещь и её хозяина.
var _nan_t := 0
func _nan(n: Node) -> bool:
	if n is Node3D and not (n as Node3D).transform.is_finite():
		var o := n; while o and o.get_script() == null: o = o.get_parent()
		print("НЕЧИСЛО %s у %s, %s, хозяин %s %s, время %.1f, шаг %.3f" % [n.name, n.get_parent().name, (n as Node3D).transform, o.get_script().resource_path.get_file() if o else "-", str(o.get("type")) + " " + str(o.get("kind")) + " " + str(o.get("vel")) + " " + str(o.get("knock")) if o else "", Game.world.time, get_process_delta_time()]); _nan_t += 1; return true
	for c in n.get_children(): if _nan(c): return true
	return false
