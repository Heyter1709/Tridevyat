class_name Ui
extends CanvasLayer
## Управляет всеми окнами: меню, загрузка, выборы, лавка, чат, сообщения.
var hud: Hud
var wheel: Wheel
var root: Control
var menu: Control
var loading: Control
var win: Control             ## открытое окно
var win_kind := ""
var queue: Array = []
var toasts: VBoxContainer
var ban: Control
var chat_box: VBoxContainer
var chat_in: LineEdit
var _bar: ProgressBar
var _tip: Label
var _votes := {}
var _vote_lab: Array = []
var _cards: VBoxContainer
var _ban_t := 0.0
const TIPS := ["Гниль и огонь дают вспышку. Мороз и гроза раскалывают врага.", "Вихорь впитывает стихию: пустите в него огненного петуха.", "Рывок на миг делает вас неуязвимым.", "Через волну по земле надо перепрыгнуть.", "Щит рудокопа держит лоб. Зайдите сбоку, оглушите или бейте в голову.", "Проклятый сундук даёт вещь не хуже доброй, но вокруг встанет нечисть.", "Каждый третий заговор Полыни бьёт на треть сильнее.", "Стрельба со ступы невозможна: чур спрыгнет сам и начнёт стрелять.", "Павшего друга поднимают три секунды. Рядом безопаснее под оберегом «Чур меня!».", "Избушка открывает дверь: это её слабое место.", "Горынычу можно сбить голову. Пока она повисла, змей лежит.", "Угли остаются с вами и после гибели: на них куются оружие, заговоры и новые герои.", "Опыт героя не пропадает. Вложите очки в древо, а разонравится расклад: верните их бесплатно.", "У каждого героя три лада древа. Один под вожаков, другой под толпу.", "В тихом месте Чура нечисть не тронет, а лихо стоит, пока внутри вся артель.", "У каждого оружия свой предел: дальше него пуля гаснет. Если прицел потускнел, подойдите ближе.", "Лихо растёт со временем. Долгие сборы дают больше добычи, но и нечисть злее.", "Усилиться на земле можно самое большее в одном месте: у лавки, наковальни, алтаря или иной святыни. А бывает, что и негде.", "Сундук открывает один, а своя вещь падает каждому в артели.", "Перебейте стражу у мест: грошей хватит на все сундуки земли.", "На карте колесо мыши приближает. Закрытые сундуки там отмечены, если вы их уже видели.", "Ларцы дают за походы и вожаков. Наряды, оружие и спутники лежат в разных ларцах.", "За повтор скина дают угли и лоскуты, а за каждые пять повторов ещё и расписной ларец.", "Погода меняет дело: в дождь огонь слабее, а гроза злее. Надпись справа вверху подскажет.", "Ящер-панцирник прикрыт спереди: заходите сбоку или бейте в голову.", "Говорящий дуб на Заставе играет только на угли. Чем больше чисел, тем щедрее выигрыш.", "Пока в дупле есть угли, дуб щедр. Опустеет дупло, и он начнёт хитрить.", "Вещи складываются в наборы: три огненных уже усиливают огонь, а двенадцать заставят врагов взрываться. Счёт виден в сводке похода.", "Некоторые вещи любят друг друга. Улей с Мухомором, например, даёт злых пчёл.", "Котёл мены берёт вашу вещь и даёт взамен одну из трёх на выбор той же редкости.", "Три вещи одной редкости котёл сварит в одну получше.", "Проклятая вещь сильна, но берёт плату. Котёл мены умеет снять проклятие.", "Диковину носят одну и пускают в ход сами. Потом ей нужен отдых.", "Рой растёт с каждым десятым поверженным врагом, если у вас есть Улей.", "Друзьям нужен только код комнаты: нажмите на него в лобби, и он скопируется."]

func _ready() -> void:
	layer = 10; process_mode = Node.PROCESS_MODE_ALWAYS; root = Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.theme = Deco.theme(); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root); hud = Hud.new(); root.add_child(hud); wheel = Wheel.new(); root.add_child(wheel)
	chat_box = Deco.vbox(2); chat_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); chat_box.position = Vector2(38, -330); chat_box.grow_vertical = Control.GROW_DIRECTION_BEGIN; chat_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(chat_box)
	toasts = Deco.vbox(6); toasts.set_anchors_preset(Control.PRESET_CENTER_TOP); toasts.position.y = 296; toasts.grow_horizontal = Control.GROW_DIRECTION_BOTH; toasts.alignment = BoxContainer.ALIGNMENT_BEGIN; toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(toasts)
	_cards = Deco.vbox(8); _cards.set_anchors_preset(Control.PRESET_CENTER_RIGHT); _cards.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _cards.grow_vertical = Control.GROW_DIRECTION_BOTH; _cards.position = Vector2(-14, 0); _cards.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_cards)
	chat_in = LineEdit.new(); chat_in.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); chat_in.position = Vector2(38, -196); chat_in.size = Vector2(420, 40); chat_in.max_length = 140; chat_in.placeholder_text = "Сказать артели…"; chat_in.visible = false; chat_in.text_submitted.connect(_say); root.add_child(chat_in)

func blocking() -> bool: return win != null or chat_in.visible or menu != null or loading != null
func modal() -> bool: return win != null or loading != null

func _process(dt: float) -> void:
	var play: bool = Game.state in ["hub", "stage"] and not blocking(); hud.visible = Game.state in ["hub", "stage", "over"] and menu == null and loading == null
	if not Game.dev:
		var mm := Input.MOUSE_MODE_CAPTURED if play and not Controls.pad else (Input.MOUSE_MODE_HIDDEN if Controls.pad else Input.MOUSE_MODE_VISIBLE)
		if play: mm = Input.MOUSE_MODE_CAPTURED
		if Input.mouse_mode != mm: Input.mouse_mode = mm
	var pz: bool = Net.mode == "solo" and win != null and win_kind not in ["results"] and Game.state in ["stage", "hub"] or Net.online() and Game.frozen()
	if get_tree().paused != pz: get_tree().paused = pz
	if win == null and queue.size() > 0 and Game.state in ["stage", "hub"] and loading == null: (queue.pop_front() as Callable).call()
	_hold_tick()
	if ban:
		_ban_t -= dt; ban.modulate.a = clampf(minf(_ban_t * 1.6, (3.6 - _ban_t) * 3.0), 0.0, 1.0)
		if _ban_t <= 0.0: ban.queue_free(); ban = null
	if _bar: _bar.value = lerpf(_bar.value, _prog, 0.2)
var _prog := 0.0
## Окна выбора останавливают игру всей артели.
const HOLDERS := {"gift": "выбирает дар", "choice": "выбирает награду", "vote": "выбирает тропу", "shop": "торгуется", "tree": "у древа умений"}
var _win_n := 0
var _told_hold := ""
var _veil: Control
var _veil_l: Label
var _veil_s: Label
func _hold_tick() -> void:
	if not Net.online():
		_told_hold = ""; if _veil: _veil.visible = false
		return
	var k := "%s#%d" % [win_kind, _win_n] if Game.state == "stage" and win != null and HOLDERS.has(win_kind) else ""
	if k != _told_hold: _told_hold = k; Net.req("hold", [k.get_slice("#", 0)])
	var on: bool = Game.frozen() and win == null
	if not on:
		if _veil: _veil.visible = false
		return
	if _veil == null:
		_veil = ColorRect.new(); (_veil as ColorRect).color = Color(0.02, 0.03, 0.06, 0.42); _veil.set_anchors_preset(Control.PRESET_FULL_RECT); _veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_veil); root.move_child(_veil, hud.get_index() + 1)
		var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); cc.mouse_filter = Control.MOUSE_FILTER_IGNORE; _veil.add_child(cc); var v := Deco.vbox(6); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; cc.add_child(v)
		_veil_l = Deco.label("", 46, Deco.CREAM, Deco.title(), 1); _veil_s = Deco.label("", 24, Deco.GOLD, Deco.bold(), 1)
		for l: Label in [_veil_l, _veil_s]: l.add_theme_constant_override("outline_size", 10); l.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07, 0.85)); v.add_child(l)
	_veil.visible = true
	if Game.held.is_empty(): _veil_l.text = "Продолжаем"; _veil_s.text = "Приготовьтесь"; return
	var who := []; for id: int in Game.held: if Net.players.has(id): who.append("%s %s" % [Net.players[id].name, HOLDERS.get(Game.held[id], "выбирает")])
	_veil_l.text = "Общая пауза"; _veil_s.text = "%s%s%s" % ["\n".join(who), "\nЕщё %d с" % ceili(Game.hold_left) if Game.hold_left < 100.0 else "", "\n%s: выбрать и свой дар" % Controls.label("gift") if Game.me and Game.me.gifts > 0 else ""]

func _input(e: InputEvent) -> void:
	if _bind_btn != null: _capture(e); return
	if menu != null or loading != null:
		if e.is_action_pressed("pause") and win != null and win_kind != "": close(); get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("pause"):
		if chat_in.visible: chat_in.visible = false
		elif win == null and Game.state in ["hub", "stage"]: Panels.pause(self)
		elif win_kind not in ["vote", "results", "choice"]: close()
		get_viewport().set_input_as_handled()
	elif chat_in.visible: return
	elif e.is_action_pressed("info") and Game.state in ["stage", "hub"]:
		if win_kind == "info": close()
		elif win == null: Panels.info(self)
		get_viewport().set_input_as_handled()
	elif win == null and Game.state in ["hub", "stage"]:
		if e.is_action_pressed("gift") and Game.me.gifts > 0: Panels.gift(self); get_viewport().set_input_as_handled()
		elif e.is_action_pressed("chat") and Net.online(): chat_in.visible = true; chat_in.text = ""; chat_in.grab_focus.call_deferred(); get_viewport().set_input_as_handled()
	elif win != null and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B and win_kind not in ["vote", "results", "choice"]: close(); get_viewport().set_input_as_handled()

# ---------- Окна ----------
func open(c: Control, kind: String, dim: float = 0.62) -> void:
	close(); _win_n += 1; win = Control.new(); win.set_anchors_preset(Control.PRESET_FULL_RECT); win_kind = kind; var bg := ColorRect.new(); bg.color = Color(0.02, 0.03, 0.06, dim); bg.set_anchors_preset(Control.PRESET_FULL_RECT); win.add_child(bg); var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); win.add_child(cc); cc.add_child(c); root.add_child(win); win.modulate.a = 0.0; create_tween().tween_property(win, "modulate:a", 1.0, 0.14); focus_first(c); Sfx.play("ui_open", -8.0)
func close() -> void:
	if win: win.queue_free(); win = null; win_kind = ""; _vote_lab = []
	if menu: focus_first(menu)
func focus_first(c: Control) -> void:
	await get_tree().process_frame
	if is_instance_valid(c) and Controls.pad: var b := _first(c); if b: b.grab_focus()
func _first(n: Node) -> Control:
	for x in n.get_children():
		if x is Button and not x.disabled and x.focus_mode != Control.FOCUS_NONE: return x
		var y := _first(x); if y: return y
	return null
func open_panel(k: String) -> void:
	match k:
		"tree": Panels.tree(self)
		"forge": Panels.forge(self)
		"yaga": Panels.yaga(self)
		"fox": Panels.fox(self)
		"cases":
			Wardrobe._from_fox = false
			if Skins.count() > 0: Wardrobe.cases(self)
			else: Wardrobe.open(self)
		"board": Panels.board(self)
		"bayun": Panels.help(self)
		"oak": Duplo.open(self)

# ---------- Меню и загрузка ----------
func show_menu(msg: String = "") -> void:
	close(); hide_loading(); queue.clear(); hud.reset(); if menu: menu.queue_free()
	menu = Panels.main_menu(self); root.add_child(menu); Sfx.theme("hub"); Sfx.place("hub"); Sfx.heat = 0.0; if msg != "": notice(msg)
func show_lobby() -> void:
	close(); hide_loading(); if menu is Lobby: (menu as Lobby).refresh(); return
	if menu: menu.queue_free()
	menu = Lobby.make(self); root.add_child(menu); root.move_child(menu, hud.get_index() + 1)
func hide_menu() -> void: if menu: menu.queue_free(); menu = null
func notice(msg: String) -> void:
	var p := PanelContainer.new(); var v := Deco.vbox(18); p.add_child(v); v.add_child(Deco.wrap(msg, 23, Deco.CREAM, 520, 1)); var b := Deco.btn("Понятно", close, 200); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(b); open(p, "notice")
func show_loading(d: Dictionary) -> void:
	close(); hide_menu(); hide_loading(); hud.reset(); queue.clear(); _prog = 0.0; loading = ColorRect.new(); (loading as ColorRect).color = Color("0a0d17"); loading.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(loading); var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); loading.add_child(cc); var v := Deco.vbox(14); v.alignment = BoxContainer.ALIGNMENT_CENTER; cc.add_child(v)
	var b: Dictionary = Data.BIOMES[d.biome]; v.add_child(Deco.label(b.name, 78, Deco.CREAM, Deco.title(), 1)); v.add_child(Deco.label(b.sub if d.kind != "boss" else ", ".join((d.get("bosses", [b.boss]) as Array).map(func(k: String) -> String: return Data.BOSSES[k].name)), 25, Deco.GOLD, null, 1)); var st := Deco.strip(480); st.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(st)
	if d.kind != "hub": v.add_child(Deco.label("%s · %s" % [Data.goal(d.objective, d.biome).name, Data.goal(d.objective, d.biome).text], 22, Deco.CREAM, null, 1))
	_bar = ProgressBar.new(); _bar.show_percentage = false; _bar.max_value = 1.0; _bar.step = 0.001; _bar.custom_minimum_size = Vector2(480, 10); _bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; var f := StyleBoxFlat.new(); f.bg_color = Color("c8502f"); var g := StyleBoxFlat.new(); g.bg_color = Color("1c2233"); _bar.add_theme_stylebox_override("fill", f); _bar.add_theme_stylebox_override("background", g); v.add_child(_bar); v.add_child(Deco.gap(16)); var tip := Deco.wrap(TIPS[randi() % TIPS.size()], 20, Deco.DIM, 640, 1); v.add_child(tip)
## Ждём хозяина игры: связь прервалась или артель ещё в прошлой земле.
func show_wait(a: String, b: String) -> void:
	close(); hide_menu(); hide_loading(); queue.clear(); loading = ColorRect.new(); (loading as ColorRect).color = Color("0a0d17f0"); loading.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(loading); var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); loading.add_child(cc); var v := Deco.vbox(18); cc.add_child(v)
	v.add_child(Deco.label(a, 60, Deco.CREAM, Deco.title(), 1)); v.add_child(Deco.label(b, 25, Deco.GOLD, null, 1)); var st := Deco.strip(420); st.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(st); var q := Deco.btn("Выйти в меню", func() -> void: Game.to_menu(), 240); q.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(q)
func set_loading(f: float) -> void: _prog = f
func hide_loading() -> void:
	_bar = null
	if loading: var l := loading; loading = null; var t := create_tween(); t.tween_property(l, "modulate:a", 0.0, 0.4); t.tween_callback(l.queue_free)

# ---------- Сообщения ----------
func toast(s: String) -> void:
	if toasts.get_child_count() > 4: toasts.get_child(0).queue_free()
	var l := Deco.label(s, 22, Deco.CREAM, Deco.bold(), 1); l.add_theme_constant_override("outline_size", 7); l.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07, 0.9)); toasts.add_child(l); var t := create_tween(); t.tween_interval(2.6); t.tween_property(l, "modulate:a", 0.0, 0.5); t.tween_callback(l.queue_free)
func banner(a: String, b: String) -> void:
	if ban: ban.queue_free()
	ban = Deco.vbox(0); ban.set_anchors_preset(Control.PRESET_CENTER_TOP); ban.grow_horizontal = Control.GROW_DIRECTION_BOTH; ban.position.y = 190; ban.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(ban); _ban_t = 3.6
	for q: Array in [[a, 54, Deco.CREAM, Deco.title()], [b, 25, Deco.GOLD, Deco.bold()]]:
		if q[0] == "": continue
		var l := Deco.label(q[0], q[1], q[2], q[3], 1); l.add_theme_constant_override("outline_size", 10); l.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07, 0.85)); ban.add_child(l)
func chat(who: String, s: String) -> void:
	if chat_box.get_child_count() > 6: chat_box.get_child(0).queue_free()
	var l := Deco.wrap("%s: %s" % [who, s], 19, Deco.CREAM, 420); l.add_theme_constant_override("outline_size", 5); l.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07, 0.9)); chat_box.add_child(l); Sfx.play("ping", -10.0, 1.3); var t := create_tween(); t.tween_interval(9.0); t.tween_property(l, "modulate:a", 0.0, 1.0); t.tween_callback(l.queue_free)
func _say(s: String) -> void:
	chat_in.visible = false
	if s.strip_edges() != "": Net.ev("chat", [s.strip_edges()])
## Карточка находки справа.
func item_card(id: String) -> void:
	var it: Dictionary = Data.ITEMS[id]; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Deco.box("card", 14, Vector4(14, 10, 18, 12), Color(1, 1, 1, 0.95))); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var h := Deco.hbox(12); p.add_child(h); h.add_child(Deco.pic("it_" + id, 62)); var v := Deco.vbox(0); h.add_child(v); v.add_child(Deco.label(it.name + (" ×%d" % Game.me.items[id] if int(Game.me.items.get(id, 1)) > 1 else ""), 22, Data.RARITY_COL[int(it.r)], Deco.bold())); v.add_child(Deco.wrap(Data.item_text(id, 1), 18, Deco.CREAM, 232)); _cards.add_child(p)
	var nt := Goods.note(id, Game.me); if nt != "": v.add_child(Deco.wrap(nt, 16, Color("ffd98a"), 232))
	if _cards.get_child_count() > 4: _cards.get_child(0).queue_free()
	p.modulate.a = 0.0; var t := create_tween(); t.tween_property(p, "modulate:a", 1.0, 0.2); t.tween_interval(4.5); t.tween_property(p, "modulate:a", 0.0, 0.5); t.tween_callback(p.queue_free)

## Собрался набор или пара: золотая карточка держится дольше обычной.
func syn_card(q: Array) -> void:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Deco.box("card", 14, Vector4(14, 10, 18, 12), Color(1.5, 1.28, 0.85) * (q[2] as Color).lerp(Color.WHITE, 0.5))); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var h := Deco.hbox(12); p.add_child(h); h.add_child(Deco.pic(q[3], 62)); var v := Deco.vbox(0); h.add_child(v); v.add_child(Deco.wrap("★ " + String(q[0]), 23, q[2], 232)); (v.get_child(0) as Label).add_theme_font_override("font", Deco.bold()); v.add_child(Deco.wrap(q[1], 19, Deco.CREAM, 232)); _cards.add_child(p)
	if _cards.get_child_count() > 4: _cards.get_child(0).queue_free()
	Sfx.play("boon", -3.0); p.modulate.a = 0.0; var t := create_tween(); t.tween_property(p, "modulate:a", 1.0, 0.25); t.tween_interval(7.0); t.tween_property(p, "modulate:a", 0.0, 0.5); t.tween_callback(p.queue_free)

# ---------- Выборы ----------
func pick_items(_seed: int, n: int, floor_r: int, title: String) -> void: queue.append(func() -> void: Panels.items(self, n, floor_r, title))
func offer_weapon(wp: Dictionary) -> void: queue.append(func() -> void: Panels.weapon(self, wp))
func offer_spell() -> void: queue.append(func() -> void: Panels.spell(self, ""))
func open_shop(t: Thing) -> void: Panels.shop(self, t)
func open_mena(t: Thing) -> void: Panels.mena(self, t)
func open_anvil(t: Thing) -> void: Panels.anvil(self, t)
func open_riddle(t: Thing) -> void: Panels.riddle(self, t)
func show_vote(opts: Array) -> void: _votes = {}; queue.clear() if false else null; Panels.vote(self, opts)
func set_votes(v: Dictionary) -> void:
	_votes = v
	for i in _vote_lab.size():
		var names := []; for id: int in v: if int(v[id]) == i and Net.players.has(id): names.append(Net.players[id].name)
		if is_instance_valid(_vote_lab[i]): _vote_lab[i].text = ", ".join(names)
func show_results(r: Dictionary) -> void: queue.clear(); Panels.results(self, r)

# ---------- Переназначение клавиш ----------
var _bind_btn: Button
var _bind_a := ""
func start_bind(a: String, b: Button) -> void: _bind_a = a; b.text = "Нажмите…"; await get_tree().process_frame; _bind_btn = b
func _capture(e: InputEvent) -> void:
	if not (e is InputEventKey or e is InputEventMouseButton) or not e.pressed: return
	get_viewport().set_input_as_handled(); var c := Controls.code_of(e); _bind_btn = null
	if c != "k:4194305" and c not in ["m:4", "m:5"]: Controls.bind(_bind_a, c)
	Panels.settings(self, 2)
