extends Node
## Ход игры: меню, Застава, поход, итог. Держит состояние похода и переходы между землями.
var world: World
var ui: Ui
var me: RunState                 ## моё состояние в походе (на Заставе — пробное)
var run := {}                     ## общее: depth, heat, seed, t, kills, players
var state := "menu"              ## menu, load, hub, stage, over
var root: Node
var paused := false
var _loaded := {}
var _load_t := 0.0
var _desc := {}
var vote := {}                    ## варианты и голоса
var bot := false
var pace := 1.0                ## обычный ход времени, проверки его ускоряют
var dev := false ## проверочный запуск: мышь не захватываем
var god := false
var time := 0.0

func in_run() -> bool: return state in ["stage", "over"] or (state == "load" and _desc.get("kind", "hub") != "hub")
## Лихо похода в эту минуту. От него зависят сила врагов, их добыча и цены.
func ed() -> float: return Data.menace(float(run.get("depth", 0)), float(run.get("ct", 0.0)) / 60.0)
func opt(k: String) -> Variant: return Save.opt(k)
func player() -> Player: return world.me if world else null
func shake_at(pos: Vector3, amount: float, reach: float) -> void:
	if world and world.me: world.me.shake(amount * clampf(1.0 - world.me.global_position.distance_to(pos) / maxf(reach, 1.0), 0.0, 1.0))

func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; Net.link.connect(_link)

## Настройки картинки: масштаб, синхронизация, окно.
func apply_view() -> void:
	var v := get_viewport(); v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if float(Save.opt("scale")) < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR; v.scaling_3d_scale = float(Save.opt("scale")); v.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if float(Save.opt("scale")) >= 0.99 else Viewport.SCREEN_SPACE_AA_DISABLED; v.mesh_lod_threshold = [4.0, 2.5, 1.5, 1.0][int(Save.opt("quality"))]
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 4096, 8192][int(Save.opt("quality"))], true); Engine.max_fps = int(Save.opt("fps"))
	if DisplayServer.get_name() == "headless": return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if Save.opt("vsync") else DisplayServer.VSYNC_DISABLED)
	if world and world.level and world.level.env: world.level.env.tonemap_exposure = float(world.level.look.exp) * float(Save.opt("bright"))
func apply_window() -> void:
	if DisplayServer.get_name() == "headless": return
	var full: bool = Save.opt("full"); DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
	if not full: var s := DisplayServer.screen_get_size(); var z := Vector2i(mini(1600, int(s.x * 0.85)), mini(900, int(s.y * 0.85))); DisplayServer.window_set_size(z); DisplayServer.window_set_position(DisplayServer.screen_get_position() + (s - z) / 2)
## Замедление на миг. В сетевой игре время у всех общее, поэтому только в одиночку.
func slow(s: float, t: float) -> void:
	if Net.online(): return
	Engine.time_scale = s * pace; await get_tree().create_timer(t, true, false, true).timeout; Engine.time_scale = pace

# ---------- Начало ----------
func start_solo() -> void: Net.solo(); enter_hub()
func start_host(p: int, upnp: bool) -> String:
	var e := Net.host(p, upnp)
	if e != OK: return "Не удалось открыть порт %d. Возможно, игра уже запущена: выберите другой порт." % p
	enter_hub(); return ""
## Комната: сначала все собираются в ней, а уж потом идут на Заставу или сразу в поход.
func open_room(o: Dictionary) -> String:
	var e := Net.host(int(o.port), bool(o.upnp)); if e != OK: return "Не удалось открыть порт %d. Возможно, игра уже запущена: выберите другой порт." % int(o.port)
	Net.scan(false); if String(o.name) != "": Net.room.name = String(o.name).left(28)
	Net.room.max = clampi(int(o.max), 2, 4); Net._pass = Net.print_of(String(o.pw)); Net.room.lock = String(o.pw) != ""; Net.room.mode = String(Save.p.get("mode", "path")); Net.room.heat = clampi(int(Save.p.get("heat", 0)), 0, int(Save.p.heat_max)); state = "lobby"; ui.show_lobby(); return ""
## Хозяин не пустил или связь не вышла. С паролем можно попробовать ещё раз.
func refused(m: String) -> void:
	var ad: Array = Net._addr.duplicate(); if not m.begins_with("#"): to_menu(m); return
	to_menu(); Lobby.ask(ui, ad[0], ad[1], m == "#badpass")
## Полоса: отдельная земля для скачек в ступе, без нечисти и добычи.
func start_park(k: String, day: String = Park.today()) -> void:
	load_level({"kind": "park", "biome": Park.info(k, day).bio, "seed": 4000 + Park.KEYS.find(k), "objective": "", "depth": 0, "heat": 0, "course": k, "day": day})
func enter_hub() -> void: load_level({"kind": "hub", "biome": "hub", "seed": 777, "objective": "", "depth": 0, "heat": 0})

func to_menu(msg: String = "") -> void:
	if state == "stage": _bank("lose")
	if state != "menu": Net.leave()
	state = "menu"; paused = false; _free_world(); ui.show_menu(msg); _backdrop()

## Живая Застава за главным меню.
func _backdrop() -> void:
	var w := World.new(); w.backdrop = true; world = w; root.add_child(w); await w.build({"kind": "hub", "biome": "hub", "seed": 777, "objective": "", "depth": 0, "heat": 0}, func(_f: float) -> void: pass)

func _free_world() -> void:
	Vfx.clear()
	if world: world.closing = true; world.queue_free(); world = null

# ---------- Загрузка земли ----------
## Вызывает только хозяин: рассылает описание, каждый строит землю сам из одного зерна.
func load_level(d: Dictionary) -> void:
	if dev: print("LEVEL %s %s глубина %d дело %s примета %s номер %s из %s" % [d.get("mode", ""), d.biome, d.depth, d.objective, d.get("omen", ""), d.get("num", 0), d.get("len", 0)]); if me and d.kind != "hub": print("ПУТЬ t=%d ступень %d оберегов %d грошей %d оружие %s урон/с %d жизнь %d получено %d падений %d" % [int(run.get("t", 0)), me.level, me.items.size(), me.gold, str(me.weapons.map(func(q: Dictionary) -> String: return "%s+%d" % [q.id, q.r])), int(me.damage / maxf(float(run.get("t", 1)), 1.0)), int(me.max_hp()), int(me.taken), int(me.get_meta("falls", 0))])
	Net.admit(); d.players = Net.count(); Net.ev("h_load", [d])

func _load(d: Dictionary) -> void:
	_no_hold(); _desc = d; state = "load"; Net.ready_me = false; _loaded = {}; _load_t = 0.0; paused = false; ui.show_loading(d); await get_tree().process_frame; await get_tree().process_frame
	if world and world.me and world.ready_go and me and d.kind not in ["hub", "park"] and not d.get("first", false): world.sweep()
	_free_world(); await get_tree().process_frame
	if d.kind in ["hub", "park"]: me = RunState.new(); me.setup(Save.p.cls); run = {}
	elif d.get("first", false) or not run.get("on", false):
		me = RunState.new(); me.setup(Save.p.cls); run = {"on": true, "t": 0.0, "kills": 0, "embers": 0, "heat": int(d.heat), "players": int(d.players), "ct": int(d.depth) * 300.0 / 0.917, "bosses": 0, "mode": String(d.get("mode", "path")), "len": int(d.get("len", 13)), "waves": 0}
		me.prep(int(d.depth), {"bosses": 1, "arena": 0}.get(run.mode, 0))
	elif String(run.get("mode", "")) == "bosses" and d.kind == "boss": me.grow(3); for q: Dictionary in me.weapons: q.r = mini(int(q.r) + 1, 3)
	run.depth = int(d.depth); run.num = int(d.get("num", int(d.depth))); run.step = int(d.get("step", 0)); if d.has("len"): run.len = int(d.len); run.mode = String(d.get("mode", "path"))
	if d.get("won", false): run.won = true
	me.barrier = me.max_barrier()
	var w := World.new(); world = w; root.add_child(w); await w.build(d, ui.set_loading)
	if world != w: return
	Net.req("loaded")
	if Net.is_host(): _load_t = 0.001

## После похода артель возвращается на Заставу вместе: когда готовы все или вышло время.
var home_t := 0.0
var homers := {}
func _check_home() -> void:
	if Net.is_host() and state == "over" and homers.size() >= Net.players.size(): home_t = minf(home_t, 0.6)
func _link(s: String) -> void:
	match s:
		"lost": ui.show_wait("Связь прервалась", "Возвращаемся к артели…")
		"wait": state = "load"; _desc = {"kind": "stage"}; vote = {}; _free_world(); ui.show_wait("Артель в походе", "Вы войдёте вместе с ней в следующую землю")
		"back": ui.toast("Связь восстановлена")
func _go() -> void:
	if world == null: return
	state = "hub" if _desc.kind in ["hub", "park"] else "stage"; ui.hide_loading(); world.go(); Sfx.place(_desc.biome); Sfx.theme("prival" if _desc.kind == "rest" else (Data.BIOMES[_desc.biome].music if _desc.kind != "boss" else "")); Sfx.heat = 0.0
	if _desc.kind == "hub" and Save.p.has("regrow"):
		Save.p.erase("regrow"); Save.save(); ui.queue.append(func() -> void: ui.notice("Древа героев выросли до 157 узлов, и расплаты в них больше нет.\nСтупени героев целы, все очки снова свободны: разложите их у древа."))
	if _desc.kind == "hub" and Save.p.has("back"):
		var bk := int(Save.p.back); Save.p.erase("back"); Save.save()
		if bk > 0: ui.queue.append(func() -> void: ui.notice("Древо рода сменилось древами героев: теперь у каждого своё, на 157 узлов.\nУгли за старое древо вернулись: %d. На память о нём у каждого героя уже есть очков: %d." % [bk, int(Save.p.legacy)]))
	if state == "stage" and _desc.get("first", false): Save.p.runs = int(Save.p.runs) + 1; Save.save()

## Общая пауза: пока кто-то в артели выбирает, стоят все. Хозяин помнит, кто держит и сколько ему ещё можно.
const HOLD := 45.0
const HOLD_ALL := 120.0
var holds := {}                ## у хозяина: игрок -> [окно, осталось, всего держит]
var held := {}                 ## у всех: игрок -> окно
var hold_left := 0.0
var thaw := 0.0                ## миг на то, чтобы взяться за оружие
var _spent := {}               ## кто исчерпал срок, тому до этой минуты паузы нет
func frozen() -> bool: return state == "stage" and (thaw > 0.0 or not held.is_empty())
func _hold(from: int, k: String) -> void:
	var no: bool = k == "" or not bool(Net.room.get("pause", true)) or state != "stage" or _desc.get("kind", "") == "rest"
	if no and not holds.erase(from): return
	elif no: pass
	elif time < float(_spent.get(from, 0.0)): return
	else: holds[from] = [k, 600.0 if k == "vote" else HOLD, (holds[from] as Array)[2] if holds.has(from) else 0.0]
	_tell_hold()
func _tell_hold() -> void:
	var d := {}; var l := 0.0
	for id: int in holds: d[id] = holds[id][0]; l = maxf(l, holds[id][1])
	Net.ev("h_hold", [d, l])
func _no_hold() -> void: holds = {}; held = {}; thaw = 0.0; _spent = {}
func _process(dt: float) -> void:
	time += dt; thaw = maxf(thaw - dt, 0.0); hold_left = maxf(hold_left - dt, 0.0)
	if Net.is_host() and not holds.is_empty():
		for id: int in holds.keys():
			var q: Array = holds[id]; q[1] -= dt; q[2] += dt
			if q[1] <= 0.0 or q[2] > HOLD_ALL and q[0] != "vote": holds.erase(id); _spent[id] = time + 20.0; _tell_hold(); Net.ev("h_msg", ["Время вышло", "Игра идёт дальше, выбор остаётся открытым"])
	if state == "stage" and not get_tree().paused: run.t = float(run.get("t", 0.0)) + dt
	if state == "over" and home_t > 0.0:
		home_t -= dt
		if home_t <= 0.0 and Net.is_host(): enter_hub()
	if state == "load" and Net.is_host() and _load_t > 0.0:
		_load_t += dt; var all := true
		for id: int in Net.players: if not _loaded.has(id): all = false
		if all or _load_t > 75.0: _load_t = 0.0; Net.ev("h_go")
	if not vote.is_empty() and Net.is_host() and vote.has("t"):
		vote.t -= dt
		if vote.t <= 0.0: _count_vote()

# ---------- Поход ----------
## Поход складывается из шагов: "s" вылазка, "b" вожак, "r" перекрёсток. Каждая вылазка и вожак делают землю глубже на одну.
var _plan := []
func start_run(heat: int, mode: String = "path") -> void:
	run = {"mode": mode}; var sd := randi() % 1000000; _plan = []; var d0 := 0
	match mode:
		"short": var b := randi() % 3 if int(Save.p.best) >= 3 else 0; d0 = b * 3; _plan = [d0, d0 + 1, "r", d0 + 2]
		"bosses": _plan = Data.BOSS_AT.duplicate()
		"daily": var dt := Time.get_date_dict_from_system(); sd = (int(dt.year) * 372 + int(dt.month) * 31 + int(dt.day)) * 7919 % 1000000; _plan = [0, 1, 2, "r", 3, 4, 5]
		"arena", "endless": _plan = [0]
		_: _plan = [0, 1, 2, "r", 3, 4, 5, "r", 6, 7, 8, "r", 9, 10, "r", 11, 12]
	seed(sd); var d := _stage_desc(int(_plan[0]), sd, _first_obj(mode), "item", heat); randomize()
	d.merge({"mode": mode, "len": int(Data.MODES[mode].len), "num": 0, "step": 0, "first": true}, true); load_level(d)
func _first_obj(mode: String) -> String: return "arena" if mode == "arena" else ["slay", "hearts", "feathers"][randi() % 3]
## Глубина считается и дальше тринадцатой: в бесконечном походе каждая третья земля с вожаками.
func _stage_desc(depth: int, sd: int, obj: String, rew: String, heat: int, bio: String = "") -> Dictionary:
	var arena := obj == "arena"; var mode := String(run.get("mode", "")); var wild := mode == "endless" or depth > 12 or arena; var boss := (depth % 3 == 2 if wild else Data.boss_land(depth)) and not arena
	var pool: Array = Data.WILD if wild else Data.ACTS[Data.act_of(depth)]; var b: String = bio if bio != "" else pool[randi() % pool.size()]; var om := ""
	if not boss and (mode == "daily" or mode == "endless" and depth >= 6 or depth > 0 and randf() < 0.5): om = Data.OMENS.keys()[randi() % Data.OMENS.size()]
	var d := {"kind": "boss" if boss else "stage", "biome": b, "seed": sd + depth * 101, "objective": "boss" if boss else obj, "reward": rew, "depth": depth, "heat": heat, "omen": om}
	d.relief = Level.relief_of(b, int(d.seed))
	if boss:
		var l := [String(Data.BIOMES[b].boss)]; var all := Data.BOSSES.keys(); all.erase(l[0]); all.shuffle()
		if wild: for i in mini(depth / 6, 2): l.append(all[i])
		d.bosses = l
	return d
## Перекрёсток: нечисти нет, время лиха стоит. Лавка, наковальня, котёл мены, камень умений.
func _rest_desc() -> Dictionary:
	var b: String = _desc.biome; return {"kind": "rest", "biome": b, "seed": randi() % 1000000, "objective": "rest", "reward": "item", "depth": int(run.depth), "heat": int(run.heat), "omen": "", "num": int(run.num)}

## Последняя земля похода кончается победой, прочие выбором тропы.
func last_land() -> bool: return _desc.kind != "rest" and int(run.get("len", 13)) > 0 and int(run.get("num", 0)) + 1 >= int(run.get("len", 13))
func next_land() -> void:
	if last_land():
		if String(run.get("mode", "")) == "path": _beyond()
		else: finish("win")
		return
	var mode := String(run.get("mode", "path")); var st := int(run.get("step", 0)) + 1; var rest: bool = _desc.kind == "boss" if mode == "endless" or st >= _plan.size() else _plan[st] is String
	if rest and mode != "arena" and _desc.kind != "rest": var d := _rest_desc(); d.merge({"mode": mode, "len": int(run.get("len", 13)), "step": st}, true); load_level(d)
	else: open_vote()
## Кощей пал: можно вернуться с победой, а можно идти дальше без конца. Победа уже не пропадёт.
func _beyond() -> void:
	if not vote.is_empty(): return
	run.mode = "endless"; var n := int(run.get("num", 0)) + 1; var bl: Array = (Data.WILD as Array).duplicate(); bl.shuffle(); var objs := ["slay", "hearts", "defend", "feathers", "hunt", "seals", "coals", "escort"]; objs.shuffle(); var opts := []; var rw := Data.REWARDS.keys(); rw.shuffle()
	for i in 2: var o := _stage_desc(int(run.depth) + 1, randi() % 1000000, objs[i], rw[i], int(run.heat), bl[i]); o.merge({"mode": "endless", "len": 0, "num": n, "step": 99, "won": true}, true); opts.append(o)
	run.mode = "path"; opts.append({"kind": "home", "won": true}); vote = {"opts": opts, "v": {}, "t": 90.0}; Net.ev("h_vote", [opts])
func open_vote() -> void:
	if not vote.is_empty(): return
	var mode := String(run.get("mode", "path")); var n: int = int(run.get("num", 0)) + 1; var L := int(run.get("len", 13)); var st := int(run.get("step", 0)) + 1
	if L > 0 and n >= L: return
	if mode == "daily": var dt := Time.get_date_dict_from_system(); seed((int(dt.year) * 372 + int(dt.month) * 31 + int(dt.day)) * 104729 + n) # у всех одни и те же развилки
	var opts := []; var ht := int(run.heat); var rw := Data.REWARDS.keys(); rw.shuffle()
	if mode == "arena":
		for i in 2: opts.append(_stage_desc(n * 2, randi() % 1000000, "arena", rw[i], ht))
	else:
		var d: int = int(_plan[st]) if st < _plan.size() and not _plan[st] is String else int(run.depth) + 1; var wild := mode == "endless" or d > 12; var bl: Array = (Data.WILD if wild else Data.ACTS[Data.act_of(d)] as Array).duplicate(); bl.shuffle()
		if d % 3 == 2 if wild else Data.boss_land(d):
			for i in mini(bl.size(), 2): opts.append(_stage_desc(d, randi() % 1000000, "boss", "item", ht, bl[i]))
		else:
			var objs := ["slay", "hearts", "defend", "feathers", "hunt", "seals", "coals", "escort"]; objs.erase(_desc.objective); objs.shuffle()
			for i in 3: opts.append(_stage_desc(d, randi() % 1000000, objs[i], rw[i], ht, bl[i % bl.size()]))
			if opts[0].omen != "" and opts[1].omen != "" and opts[2].omen != "" and mode != "daily": opts[randi() % 3].omen = ""
	for o: Dictionary in opts: o.merge({"mode": mode, "len": L, "num": n, "step": st}, true)
	if mode == "daily": randomize()
	opts.append({"kind": "home"}); vote = {"opts": opts, "v": {}, "t": 60.0}; Net.ev("h_vote", [opts])
func _count_vote() -> void:
	var c := {}
	for id: int in vote.v: c[vote.v[id]] = int(c.get(vote.v[id], 0)) + 1
	var best := 0; var bn := 0
	for i: int in c: if c[i] > bn: bn = c[i]; best = i
	var d: Dictionary = vote.opts[best]; vote = {}
	if d.kind == "home": finish("win" if d.get("won", false) else "home")
	else: load_level(d)

## how: win (пройдено до конца), home (ушли сами с добычей), lose
func finish(how: String) -> void:
	if state == "stage": Net.ev("h_over", [how])

## Угли за поход получает каждый.
func _bank(how: String) -> Dictionary:
	var d: int = int(run.get("depth", 0)); var num := int(run.get("num", 0)); var mode := String(run.get("mode", "path")); var over: bool = run.get("won", false); var win := how == "win" or over; var bs := int(run.get("bosses", 0)); var rows := []; var daily := false
	rows.append(["Найдено в пути", int(run.get("embers", 0))]); rows.append(["Пройденные земли", num * 7 + d * 3 + int(run.get("iron", 0))]); if bs > 0: rows.append(["Вожаки", bs * 25])
	if mode == "arena": rows.append(["Отбитые натиски", int(run.get("waves", 0)) * 5])
	if win: rows.append(["Победа", {"path": 120, "short": 35, "bosses": 90, "daily": 40, "endless": 120}.get(mode, 60)])
	if over: rows.append(["Земли за мостом", (num - 12) * 12])
	if win and mode == "daily" and String(Save.p.get("daily", "")) != Time.get_date_string_from_system(): daily = true; Save.p.daily = Time.get_date_string_from_system(); rows.append(["Первая победа дня", 60])
	var base := 0
	for q: Array in rows: base += int(q[1])
	var mult := (1.0 + me.s("embers")) * (1.0 + 0.25 * int(run.get("heat", 0))) * (1.0 + 0.1 * (Net.count() - 1)) * (0.65 if how == "lose" and not over else 1.0); var e := maxi(roundi(base * mult), 3)
	Save.p.embers = int(Save.p.embers) + e; Save.p.embers_total = int(Save.p.embers_total) + e; Save.p.kills = int(Save.p.kills) + me.kills
	if mode == "path" or over: Save.p.best = maxi(int(Save.p.best), mini(d + (1 if win else 0), 13))
	if mode == "endless": Save.p.best_far = maxi(int(Save.p.get("best_far", 0)), num + 1)
	if mode == "arena": Save.p.best_night = maxi(int(Save.p.get("best_night", 0)), int(run.get("waves", 0)))
	if win:
		Save.p.wins = int(Save.p.wins) + 1
		if mode == "path" or over: Save.p.heat_max = clampi(maxi(int(Save.p.heat_max), int(run.heat) + 1), 0, 5)
	var cs := 2 if over or win and mode == "path" else (1 if daily or win and mode in ["short", "bosses"] else (0 if num >= 3 or mode == "arena" and int(run.get("waves", 0)) > 0 else -1)); if cs >= 0: Skins.give_case(cs)
	Save.save(); return {"case": cs, "embers": e, "win": win, "how": "win" if over else how, "rows": rows, "mult": mult}

# ---------- Сетевые события ----------
func on_peer_joined(id: int) -> void:
	if Net.is_host() and state in ["hub", "load"]: Net.to(id, "h_load", [_desc])
	if state == "lobby": Net.to(id, "h_lobby"); Net.ev("chat_sys", ["%s входит в комнату" % Net.players[id].name]); Sfx.play("ring", -6.0); return
	ui.toast("%s приходит на Заставу" % Net.players[id].name)
func on_peer_left(id: int, n: String) -> void:
	if state == "lobby" and ui.menu is Lobby: (ui.menu as Lobby).say("", "%s уходит" % n)
	else: ui.toast("%s уходит" % n)
	_loaded.erase(id); homers.erase(id); _check_home()
	if holds.erase(id): _tell_hold()
	if world: world.drop_player(id)
	if not vote.is_empty() and vote.has("v"): (vote.v as Dictionary).erase(id); _check_vote()

func on_event(from: int, kind: String, a: Array) -> void:
	if Net.spectate and kind not in ["h_load", "chat"]: return
	match kind:
		"h_load": _load(a[0])
		"h_lobby": state = "lobby"; ui.show_lobby()
		"chat_sys": if from == 1 and ui.menu is Lobby: (ui.menu as Lobby).say("", String(a[0]).left(80))
		"h_go": _go()
		"park": if world and world.park: world.park.news(from, a)
		"h_park": if world and world.park and not Net.is_host(): world.park._want = float(a[0])
		"h_go_one": if state == "load": _go()
		"h_vote":
			if not Net.is_host(): vote = {"opts": a[0], "v": {}}
			ui.show_vote(a[0])
		"h_votes": ui.set_votes(a[0])
		"h_ready": homers = a[0]
		"h_hold":
			if (a[0] as Dictionary).is_empty() and not held.is_empty(): thaw = 1.0
			held = a[0]; hold_left = float(a[1])
		"h_over":
			if state != "stage": return
			state = "over"; home_t = 45.0; homers = {}; var r := _bank(String(a[0])); Sfx.music(""); Sfx.place(""); Sfx.play("win" if a[0] != "lose" else "lose"); if world and world.me: world.me._said = -99.0; world.me.speak("win") if a[0] != "lose" else null
			run.on = false; ui.show_results(r)
		"chat":
			if ui.menu is Lobby: (ui.menu as Lobby).say(Net.players[from].name, String(a[0]).left(140))
			else: ui.chat(Net.players[from].name, String(a[0]).left(140))
		_: if world and world.ready_go or kind.begins_with("h_spawn"): if world: world.on_event(from, kind, a)

func on_request(from: int, kind: String, a: Array) -> void:
	match kind:
		"hold": _hold(from, String(a[0]).left(8))
		"loaded":
			_loaded[from] = true
			if state in ["hub"]: Net.to(from, "h_go_one"); world.sync_to(from)
		"vote":
			if vote.is_empty(): return
			vote.v[from] = clampi(int(a[0]), 0, (vote.opts as Array).size() - 1); Net.ev("h_votes", [vote.v]); _check_vote()
		"start_run": if state in ["hub", "lobby"] and from == 1: start_run(clampi(int(a[0]), 0, 5), String(a[1]) if a.size() > 1 and Data.MODES.has(a[1]) else "path")
		"to_hub": if from == 1 and (state in ["over", "stage", "lobby"] or _desc.get("kind", "") == "park"): enter_hub()
		"park": if from == 1 and state in ["hub", "lobby", "menu"] and a[0] in Park.KEYS: start_park(a[0])
		"home_ready": if state == "over": homers[from] = true; Net.ev("h_ready", [homers]); _check_home()
		_: if world and world.ready_go: world.on_request(from, kind, a)
func _check_vote() -> void:
	if not Net.is_host() or vote.is_empty(): return
	if (vote.v as Dictionary).size() >= Net.players.size(): vote.t = minf(vote.t, 0.8)
	elif (vote.v as Dictionary).size() > 0: vote.t = minf(vote.t, 20.0)

## Как назвать нынешнюю землю в углу экрана.
func stage_label() -> String:
	if String(run.get("mode", "")) == "arena": return "ночь %d" % (int(run.get("num", 0)) + 1)
	if _desc.get("kind", "") == "rest": return "перекрёсток"
	return "%d из %d" % [int(run.get("num", 0)) + 1, int(run.get("len", 13))] if int(run.get("len", 13)) > 0 else "земля %d" % (int(run.get("num", 0)) + 1)
