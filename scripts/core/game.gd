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
	_desc = d; state = "load"; _loaded = {}; _load_t = 0.0; paused = false; ui.show_loading(d); await get_tree().process_frame; await get_tree().process_frame
	_free_world(); await get_tree().process_frame
	if d.kind == "hub": me = RunState.new(); me.setup(Save.p.cls); run = {}
	elif d.get("first", false) or not run.get("on", false):
		me = RunState.new(); me.setup(Save.p.cls); run = {"on": true, "t": 0.0, "kills": 0, "embers": 0, "heat": int(d.heat), "players": int(d.players), "ct": int(d.depth) * 300.0 / 0.917, "bosses": 0, "mode": String(d.get("mode", "path")), "len": int(d.get("len", 12)), "waves": 0}
		me.prep(int(d.depth), {"bosses": 1, "arena": 0}.get(run.mode, 0))
	elif String(run.get("mode", "")) == "bosses": me.grow(3); for q: Dictionary in me.weapons: q.r = mini(int(q.r) + 1, 3)
	run.depth = int(d.depth); run.num = int(d.get("num", int(d.depth))); me.barrier = me.max_barrier()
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
	state = "hub" if _desc.kind == "hub" else "stage"; ui.hide_loading(); world.go(); Sfx.place(_desc.biome); Sfx.music(Data.BIOMES[_desc.biome].music if _desc.kind != "boss" else "boss"); Sfx.heat = 0.0
	if state == "stage" and _desc.get("first", false): Save.p.runs = int(Save.p.runs) + 1; Save.save()

func _process(dt: float) -> void:
	time += dt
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
var _plan := []
func start_run(heat: int, mode: String = "path") -> void:
	run = {"mode": mode}; var sd := randi() % 1000000; var L: int = Data.MODES[mode].len; _plan = []
	match mode:
		"short": var b := randi() % 4 if int(Save.p.best) >= 3 else 0; _plan = [b * 3, b * 3 + 1, b * 3 + 2]
		"bosses": _plan = [2, 5, 8, 11]
		"daily": var dt := Time.get_date_dict_from_system(); sd = (int(dt.year) * 372 + int(dt.month) * 31 + int(dt.day)) * 7919 % 1000000; _plan = [0, 1, 2, 3, 4, 5]
		"arena": _plan = [0]
		_: _plan = range(12)
	seed(sd); var d := _stage_desc(int(_plan[0]), sd, _first_obj(mode), "item", heat); randomize()
	d.merge({"mode": mode, "len": L, "num": 0, "first": true}, true); load_level(d)
func _first_obj(mode: String) -> String: return "arena" if mode == "arena" else ["slay", "hearts", "feathers"][randi() % 3]
func _stage_desc(depth: int, sd: int, obj: String, rew: String, heat: int) -> Dictionary:
	var arena := obj == "arena"; var b: String = Data.BIOME_ORDER[clampi(depth / 3, 0, 3)] if not arena else Data.BIOME_ORDER[randi() % 4]; var boss := depth % 3 == 2 and not arena
	var om := ""; var mode := String(run.get("mode", "")); if not boss and (mode == "daily" or depth > 0 and randf() < 0.5): om = Data.OMENS.keys()[randi() % Data.OMENS.size()]
	return {"kind": "boss" if boss else "stage", "biome": b, "seed": sd + depth * 101, "objective": "boss" if boss else obj, "reward": rew, "depth": depth, "heat": heat, "omen": om}

## Врата открыты и кто-то в них вошёл: предложить тропы.
## Последняя земля похода кончается победой, прочие выбором тропы.
func last_land() -> bool: return int(run.get("len", 12)) > 0 and int(run.get("num", 0)) + 1 >= int(run.get("len", 12))
func next_land() -> void:
	if last_land(): finish("win")
	else: open_vote()
func open_vote() -> void:
	if not vote.is_empty(): return
	var mode := String(run.get("mode", "path")); var n: int = int(run.get("num", 0)) + 1; var L := int(run.get("len", 12))
	if L > 0 and n >= L: return
	if mode == "daily": var dt := Time.get_date_dict_from_system(); seed((int(dt.year) * 372 + int(dt.month) * 31 + int(dt.day)) * 104729 + n) # у всех одни и те же развилки
	var opts := []; var ht := int(run.heat); var rw := Data.REWARDS.keys(); rw.shuffle()
	if mode == "arena":
		for i in 2: opts.append(_stage_desc(n * 2, randi() % 1000000, "arena", rw[i], ht))
	else:
		var d: int = _plan[n] if n < _plan.size() else int(run.depth) + 1
		if d % 3 == 2: opts = [_stage_desc(d, randi() % 1000000, "boss", "item", ht)]
		else:
			var objs := ["slay", "hearts", "defend", "feathers", "hunt", "seals", "coals", "escort"]; objs.erase(_desc.objective); objs.shuffle()
			for i in 3: opts.append(_stage_desc(d, randi() % 1000000, objs[i], rw[i], ht))
			if opts[0].omen != "" and opts[1].omen != "" and opts[2].omen != "" and mode != "daily": opts[randi() % 3].omen = ""
	for o: Dictionary in opts: o.merge({"mode": mode, "len": L, "num": n}, true)
	if mode == "daily": randomize()
	opts.append({"kind": "home"}); vote = {"opts": opts, "v": {}, "t": 60.0}; Net.ev("h_vote", [opts])
func _count_vote() -> void:
	var c := {}
	for id: int in vote.v: c[vote.v[id]] = int(c.get(vote.v[id], 0)) + 1
	var best := 0; var bn := 0
	for i: int in c: if c[i] > bn: bn = c[i]; best = i
	var d: Dictionary = vote.opts[best]; vote = {}
	if d.kind == "home": finish("home")
	else: load_level(d)

## how: win (пройдено до конца), home (ушли сами с добычей), lose
func finish(how: String) -> void:
	if state == "stage": Net.ev("h_over", [how])

## Угли за поход получает каждый.
func _bank(how: String) -> Dictionary:
	var d: int = int(run.get("depth", 0)); var num := int(run.get("num", 0)); var mode := String(run.get("mode", "path")); var win := how == "win"; var bs := int(run.get("bosses", 0)); var rows := []; var daily := false
	rows.append(["Найдено в пути", int(run.get("embers", 0))]); rows.append(["Пройденные земли", num * 7 + d * 3 + int(run.get("iron", 0))]); if bs > 0: rows.append(["Вожаки", bs * 25])
	if mode == "arena": rows.append(["Отбитые натиски", int(run.get("waves", 0)) * 5])
	if win: rows.append(["Победа", {"path": 120, "short": 35, "bosses": 90, "daily": 40}.get(mode, 60)])
	if win and mode == "daily" and String(Save.p.get("daily", "")) != Time.get_date_string_from_system(): daily = true; Save.p.daily = Time.get_date_string_from_system(); rows.append(["Первая победа дня", 60])
	var base := 0
	for q: Array in rows: base += int(q[1])
	var mult := (1.0 + me.s("embers")) * (1.0 + 0.25 * int(run.get("heat", 0))) * (1.0 + 0.1 * (Net.count() - 1)) * (0.65 if how == "lose" else 1.0); var e := maxi(roundi(base * mult), 3)
	Save.p.embers = int(Save.p.embers) + e; Save.p.embers_total = int(Save.p.embers_total) + e; Save.p.kills = int(Save.p.kills) + me.kills
	if mode == "path": Save.p.best = maxi(int(Save.p.best), d + (1 if win else 0))
	if mode == "arena": Save.p.best_night = maxi(int(Save.p.get("best_night", 0)), int(run.get("waves", 0)))
	if win:
		Save.p.wins = int(Save.p.wins) + 1
		if mode == "path": Save.p.heat_max = clampi(maxi(int(Save.p.heat_max), int(run.heat) + 1), 0, 5)
	Save.save(); return {"embers": e, "win": win, "how": how, "rows": rows, "mult": mult}

# ---------- Сетевые события ----------
func on_peer_joined(id: int) -> void:
	if Net.is_host() and state in ["hub", "load"]: Net.to(id, "h_load", [_desc])
	ui.toast("%s приходит на Заставу" % Net.players[id].name)
func on_peer_left(id: int, n: String) -> void:
	ui.toast("%s уходит" % n); _loaded.erase(id); homers.erase(id); _check_home()
	if world: world.drop_player(id)
	if not vote.is_empty() and vote.has("v"): (vote.v as Dictionary).erase(id); _check_vote()

func on_event(from: int, kind: String, a: Array) -> void:
	if Net.spectate and kind not in ["h_load", "chat"]: return
	match kind:
		"h_load": _load(a[0])
		"h_go": _go()
		"h_go_one": if state == "load": _go()
		"h_vote":
			if not Net.is_host(): vote = {"opts": a[0], "v": {}}
			ui.show_vote(a[0])
		"h_votes": ui.set_votes(a[0])
		"h_ready": homers = a[0]
		"h_over":
			if state != "stage": return
			state = "over"; home_t = 45.0; homers = {}; var r := _bank(String(a[0])); Sfx.music(""); Sfx.place(""); Sfx.play("win" if a[0] != "lose" else "lose"); if world and world.me: world.me._said = -99.0; world.me.speak("win") if a[0] != "lose" else null
			run.on = false; ui.show_results(r)
		"chat": ui.chat(Net.players[from].name, String(a[0]).left(140))
		_: if world and world.ready_go or kind.begins_with("h_spawn"): if world: world.on_event(from, kind, a)

func on_request(from: int, kind: String, a: Array) -> void:
	match kind:
		"loaded":
			_loaded[from] = true
			if state in ["hub"]: Net.to(from, "h_go_one"); world.sync_to(from)
		"vote":
			if vote.is_empty(): return
			vote.v[from] = clampi(int(a[0]), 0, (vote.opts as Array).size() - 1); Net.ev("h_votes", [vote.v]); _check_vote()
		"start_run": if state == "hub" and from == 1: start_run(clampi(int(a[0]), 0, 5), String(a[1]) if a.size() > 1 and Data.MODES.has(a[1]) else "path")
		"to_hub": if from == 1 and state in ["over", "stage"]: enter_hub()
		"home_ready": if state == "over": homers[from] = true; Net.ev("h_ready", [homers]); _check_home()
		_: if world and world.ready_go: world.on_request(from, kind, a)
func _check_vote() -> void:
	if not Net.is_host() or vote.is_empty(): return
	if (vote.v as Dictionary).size() >= Net.players.size(): vote.t = minf(vote.t, 0.8)
	elif (vote.v as Dictionary).size() > 0: vote.t = minf(vote.t, 20.0)

## Как назвать нынешнюю землю в углу экрана.
func stage_label() -> String:
	if String(run.get("mode", "")) == "arena": return "ночь %d" % (int(run.get("num", 0)) + 1)
	return "%d из %d" % [int(run.get("num", 0)) + 1, int(run.get("len", 12))]
