class_name Panels
extends RefCounted
## Содержимое всех окон.

static func _frame(title: String, w: float = 0.0) -> Array:
	var p := PanelContainer.new(); var v := Deco.vbox(12); p.add_child(v)
	if title != "": v.add_child(Deco.label(title, 42, Deco.CREAM, Deco.title(), 1)); var s := Deco.strip(260, true); s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(s)
	if w > 0.0: v.custom_minimum_size.x = w
	return [p, v]
static func _center(c: Control) -> Control: c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; return c
static func _scroll(w: float, h: float, c: Control) -> ScrollContainer:
	var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(w, h); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.follow_focus = true; c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.add_child(c); return s

## Карточка выбора: картинка, имя, подпись, текст.
static func card(icon: String, name: String, sub: String, text: String, col: Color, f: Callable, sz: Vector2 = Vector2(270, 350), foot: String = "") -> Button:
	var b := Button.new(); b.custom_minimum_size = sz
	for q: Array in [["normal", Color(1, 1, 1)], ["hover", Color(1.55, 1.4, 1.3)], ["pressed", Color(0.8, 0.8, 0.8)], ["focus", Color(1.55, 1.4, 1.3)], ["disabled", Color(0.55, 0.55, 0.6)]]: b.add_theme_stylebox_override(q[0], Deco.box("card", 14, Vector4(16, 14, 16, 16), (q[1] as Color) * col.lerp(Color.WHITE, 0.45)))
	b.pressed.connect(func() -> void: Sfx.play("ui_click", -6.0); f.call()); b.mouse_entered.connect(func() -> void: Sfx.play("ui_hover", -16.0))
	var v := Deco.vbox(5 if sz.y >= 300.0 else 2); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 16; v.offset_right = -16; v.offset_top = 14 if sz.y >= 300.0 else 9; v.offset_bottom = -14 if sz.y >= 300.0 else -9; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v)
	if icon != "": v.add_child(_center(Deco.pic(icon, minf(sz.y * (0.29 if sz.y < 300.0 else 0.36), 130.0))))
	v.add_child(Deco.wrap(name, 25, col, sz.x - 32, 1)); (v.get_child(-1) as Label).add_theme_font_override("font", Deco.bold())
	if sub != "": v.add_child(Deco.wrap(sub, 17, Deco.DIM, sz.x - 32, 1))
	v.add_child(Deco.wrap(text, 19, Deco.CREAM, sz.x - 32, 1))
	if foot != "": var e := Control.new(); e.size_flags_vertical = Control.SIZE_EXPAND_FILL; e.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(e); v.add_child(Deco.label(foot, 21, Deco.GOLD, Deco.bold(), 1))
	for c in v.get_children(): (c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

# ---------- Главное меню ----------
static func main_menu(ui: Ui) -> Control:
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sh := TextureRect.new(); sh.texture = Deco.tex("side"); sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sh.set_anchors_preset(Control.PRESET_LEFT_WIDE); sh.offset_right = 900; sh.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(sh)
	var v := Deco.vbox(10); v.set_anchors_preset(Control.PRESET_CENTER_LEFT); v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.offset_left = 96; c.add_child(v); var t := Deco.label("Тридевять", 118, Deco.CREAM, Deco.title()); t.add_theme_constant_override("outline_size", 14); t.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.06, 0.7)); v.add_child(t); var sb := Deco.label("Живой Огонь угас. Нечисть перешла Калинов мост.", 24, Deco.GOLD); sb.add_theme_constant_override("outline_size", 9); sb.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08, 0.85)); v.add_child(sb); var st := Deco.strip(480); st.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(st); v.add_child(Deco.gap(12))
	for q: Array in [["Играть одному", func() -> void: Game.start_solo()], ["Создать комнату", func() -> void: Lobby.create(ui)], ["Найти комнату", func() -> void: Lobby.browse(ui)], ["Скины и ларцы" + _new_cases(), func() -> void: Wardrobe.cases(ui) if Skins.count() > 0 else Wardrobe.open(ui)], ["Настройки", func() -> void: settings(ui, 0)], ["Выйти", func() -> void: Save.save(); ui.get_tree().quit()]]:
		var b := Deco.btn(q[0], q[1], 340, 26); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(b)
	v.add_child(Deco.gap(14)); var h := Deco.hbox(12); v.add_child(h); h.add_child(Deco.label("Ваше имя", 20, Deco.DIM)); var n := LineEdit.new(); n.text = Save.p.name; n.max_length = 18; n.custom_minimum_size = Vector2(240, 0); n.text_changed.connect(func(s: String) -> void: if s.strip_edges() != "": Save.p.name = s.strip_edges(); Save.save()); h.add_child(n)
	if int(Save.p.runs) > 0: v.add_child(Deco.label("Походов: %d   Побед: %d   Углей: %d" % [Save.p.runs, Save.p.wins, Save.p.embers], 19, Deco.DIM))
	return c
static func _new_cases() -> String: var n := Skins.count(); return " · %d" % n if n > 0 else ""

# ---------- Настройки ----------
static func settings(ui: Ui, tab: int) -> void:
	var f := _frame("Настройки", 760); var v: VBoxContainer = f[1]; var h := Deco.hbox(8); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h); var s: Dictionary = Save.p.set
	for i in 3: var b := Deco.btn(["Картинка", "Звук и игра", "Управление"][i], func() -> void: settings(ui, i), 200); b.disabled = i == tab; h.add_child(b)
	var g := Deco.vbox(10); v.add_child(_scroll(760, 440, g)); var apply := func() -> void: Save.save(); Game.apply_view(); Sfx.apply_volumes()
	var row := func(name: String, c: Control) -> void: var r := Deco.hbox(16); var l := Deco.label(name, 21); l.custom_minimum_size.x = 330; r.add_child(l); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(c); r.add_child(Deco.gap(8)); g.add_child(r)
	var slide := func(name: String, k: String, a: float, b: float, st: float, fmt: Callable) -> void: var x := Deco.hbox(12); var sl := HSlider.new(); sl.min_value = a; sl.max_value = b; sl.step = st; sl.value = float(s[k]); sl.custom_minimum_size = Vector2(260, 26); sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var l := Deco.label(fmt.call(s[k]), 20, Deco.GOLD); l.custom_minimum_size.x = 64; sl.value_changed.connect(func(q: float) -> void: s[k] = q; l.text = fmt.call(q); apply.call()); x.add_child(sl); x.add_child(l); row.call(name, x)
	var check := func(name: String, k: String, after: Callable) -> void: var c := CheckButton.new(); c.button_pressed = s[k]; c.toggled.connect(func(q: bool) -> void: s[k] = q; apply.call(); after.call()); c.alignment = HORIZONTAL_ALIGNMENT_RIGHT; row.call(name, c)
	var pct := func(q: float) -> String: return "%d%%" % roundi(q * 100.0)
	var none := func() -> void: pass
	match tab:
		0:
			var o := Deco.hbox(6); for i in 4: var b := Deco.btn(["Низкое", "Среднее", "Высокое", "Предел"][i], func() -> void: s.quality = i; apply.call(); settings(ui, 0), 0, 19); b.disabled = int(s.quality) == i; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; o.add_child(b)
			row.call("Качество", o); if Game.state != "menu": g.add_child(Deco.label("Трава, тени и туман сменятся на следующей земле.", 17, Deco.DIM)) 
			slide.call("Чёткость (масштаб 3D)", "scale", 0.5, 1.0, 0.05, pct); slide.call("Яркость", "bright", 0.6, 1.6, 0.05, pct); slide.call("Угол обзора", "fov", 75.0, 115.0, 1.0, func(q: float) -> String: return "%d°" % int(q)); check.call("Во весь экран", "full", func() -> void: Game.apply_window()); check.call("Вертикальная синхронизация", "vsync", none)
			var fo := Deco.hbox(6); for n: int in [0, 60, 120, 144]: var b := Deco.btn("Без предела" if n == 0 else str(n), func() -> void: s.fps = n; apply.call(); settings(ui, 0), 0, 19); b.disabled = int(s.fps) == n; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; fo.add_child(b)
			row.call("Предел кадров", fo)
		1: slide.call("Общая громкость", "master", 0.0, 1.0, 0.05, pct); slide.call("Музыка", "music", 0.0, 1.0, 0.05, pct); slide.call("Звуки", "sfx", 0.0, 1.0, 0.05, pct); slide.call("Голоса героев", "voice", 0.0, 1.0, 0.05, pct); check.call("Реплики строкой", "subs", none); _talk_rows(ui, s, row, slide, pct, apply, g); slide.call("Тряска камеры", "shake", 0.0, 1.0, 0.1, pct); check.call("Числа урона", "dmgnum", none)
		2:
			slide.call("Чувствительность", "sens", 0.2, 3.0, 0.05, func(q: float) -> String: return "%.2f" % q); check.call("Обратная вертикаль", "invert", none)
			for a: String in Controls.ACTIONS: var b := Deco.btn(Controls.code_name((s.keys as Dictionary).get(a, Controls.ACTIONS[a][1])), func() -> void: pass, 0, 20); b.pressed.connect(func() -> void: ui.start_bind(a, b)); row.call(Controls.ACTIONS[a][0], b)
			g.add_child(Deco.btn("Вернуть как было", func() -> void: Controls.reset(); settings(ui, 2), 0, 20))
	v.add_child(_center(Deco.btn("Готово", func() -> void: ui.close(); if Game.state != "menu": pause(ui), 200))); ui.open(f[0], "settings")
## Живой голос: как говорить, чей микрофон, проба.
static func _talk_rows(ui: Ui, s: Dictionary, row: Callable, slide: Callable, pct: Callable, apply: Callable, g: Control) -> void:
	g.add_child(Deco.label("Голосовой чат", 23, Deco.CREAM, Deco.bold())); var o := Deco.hbox(6)
	for i in 3: var b := Deco.btn(["Выключен", "По кнопке " + Controls.label("voice"), "Всегда"][i], func() -> void: s.vmode = i; Talk.test = false; apply.call(); settings(ui, 1), 0, 19); b.disabled = int(s.vmode) == i; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; o.add_child(b)
	row.call("Говорить", o); slide.call("Громкость друзей", "talk", 0.0, 3.0, 0.05, pct); slide.call("Мой голос у друзей", "mic_vol", 0.2, 3.0, 0.05, pct)
	var devs := Array(AudioServer.get_input_device_list()); var m := OptionButton.new(); m.clip_text = true; m.custom_minimum_size = Vector2(260, 34)
	for i in devs.size(): m.add_item("Как в Windows" if devs[i] == "Default" else String(devs[i]).left(44), i); if devs[i] == AudioServer.get_input_device(): m.select(i)
	m.item_selected.connect(func(i: int) -> void: s.mic = String(devs[i]); AudioServer.set_input_device(devs[i]); apply.call()); row.call("Микрофон", m)
	var t := Deco.hbox(12); var lv := ProgressBar.new(); lv.max_value = 1.0; lv.show_percentage = false; lv.custom_minimum_size = Vector2(120, 22); lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; lv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tb := Deco.btn("Проверить", func() -> void: pass, 170, 19); tb.toggle_mode = true; tb.button_pressed = Talk.test; tb.toggled.connect(func(q: bool) -> void: Talk.test = q; tb.text = "Слышу себя" if q else "Проверить"); t.add_child(tb); t.add_child(lv); row.call("Проба (лучше в наушниках)", t)
	var hint := Deco.label("", 17, Deco.DIM); g.add_child(hint)
	lv.draw.connect(func() -> void: pass); var tm := Timer.new(); tm.wait_time = 0.05; tm.autostart = true; lv.add_child(tm); tm.process_mode = Node.PROCESS_MODE_ALWAYS
	tm.timeout.connect(func() -> void: lv.value = Talk.level; hint.text = "Микрофон не открылся. Разрешите его в настройках Windows: Конфиденциальность, Микрофон." if Talk.denied else ("Микрофон молчит. Проверьте, не выключен ли он." if Talk.dead_mic() else ("Микрофон тихий, игра усиливает его в %d раз. Записи не хранятся." % roundi(Talk.agc) if Talk.test and Talk.agc > 8.0 else "Громкость голоса выравнивается сама. Записи не хранятся.")))
	lv.tree_exiting.connect(func() -> void: Talk.test = false)
static func pause(ui: Ui) -> void:
	var f := _frame("Передышка", 360); var v: VBoxContainer = f[1]; v.add_child(Deco.btn("Продолжить", ui.close, 360)); v.add_child(Deco.btn("Как играть", func() -> void: help(ui), 360)); v.add_child(Deco.btn("Настройки", func() -> void: settings(ui, 0), 360))
	if Game.state == "stage" and Net.is_host(): v.add_child(Deco.btn("Бросить поход (угли на треть меньше)", func() -> void: ui.close(); Game.finish("lose"), 360))
	if Net.online(): v.add_child(Deco.btn("Комната: %d из %d" % [Net.count(), int(Net.room.get("max", 4))], func() -> void: Lobby.window(ui), 360))
	v.add_child(Deco.btn("Выйти в меню", func() -> void: ui.close(); Game.to_menu(), 360)); ui.open(f[0], "pause")
static func help(ui: Ui) -> void:
	var f := _frame("Как играть", 860); var v: VBoxContainer = f[1]; var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 34); g.add_theme_constant_override("v_separation", 6); v.add_child(g); var K := func(a: String) -> String: return Controls.label(a)
	for q: Array in [["Ходить", "W A S D" if not Controls.pad else "Левый стик"], ["Стрелять / прицел", "%s / %s" % [K.call("fire"), K.call("aim")]], ["Рывок (спасает от удара)", K.call("dash")], ["Прыжок", K.call("jump")], ["Заговоры", "%s и %s" % [K.call("spell1"), K.call("spell2")]], ["Умение героя", K.call("ability")], ["Действие, поднять друга", K.call("use")], ["Летучая ступа", K.call("mount")], ["Зелье", K.call("potion")], ["Диковина", K.call("diva")], ["Выбрать дар", K.call("gift")], ["Сводка похода", K.call("info")], ["Карта земли (колесо: ближе)", K.call("map")], ["Метка для артели", K.call("ping")], ["Говорить голосом (держать)", K.call("voice")], ["Колесо эмоций (держать)", K.call("emote")]]: g.add_child(Deco.label(q[0], 20)); g.add_child(Deco.label(q[1], 20, Deco.GOLD, Deco.bold()))
	v.add_child(Deco.wrap("Поход идёт через пять царств: восемь вылазок, пять вожаков и тихие перекрёстки. Нечисть стоит у своих мест и выходит, когда вы берётесь за дело. Зажгите сторожевой огонь, сделайте дело и удержите Врата. Лихо растёт с каждой минутой. Гроши падают с нечисти, обереги лежат в сундуках и достаются за дела. Сундук открывает один, а своя вещь падает каждому. Пока кто-то выбирает, игра стоит у всех. Угли остаются навсегда: на них куются оружие и заговоры на Заставе, а опыт растит древо героя.", 20, Deco.CREAM, 860)); v.add_child(Deco.wrap("Обереги складываются в наборы на 3, 7 и 12 вещей и в именные пары: счёт виден в сводке похода. Котёл мены на перекрёстке берёт вашу вещь и даёт одну из трёх на выбор, а из трёх вещей варит одну получше.", 20, Deco.CREAM, 860)); v.add_child(Deco.wrap("Стихии складываются: гниль и огонь дают вспышку, мороз и гроза раскалывают, огонь и мороз ошпаривают паром, гроза и гниль разносят заразу.", 20, Deco.DIM, 860)); v.add_child(_center(Deco.btn("Понятно", ui.close, 200))); ui.open(f[0], "help")

# ---------- Выборы в походе ----------
static func _row(cs: Array) -> HBoxContainer:
	var h := Deco.hbox(16); h.alignment = BoxContainer.ALIGNMENT_CENTER
	for c: Control in cs: h.add_child(c)
	return h
static func gift(ui: Ui) -> void:
	var st := Game.me
	if st.gifts <= 0: return
	if st.cur_offer.is_empty(): st.cur_offer = st.offer()
	var f := _frame("Дар за ступень %d" % (st.level - st.gifts + 1)); var v: VBoxContainer = f[1]; var cs := []
	for id: String in st.cur_offer:
		var b: Dictionary = Data.BOONS[id]; var n := int(st.boons.get(id, 0)); var ico: String = b.icon if b.icon != "" else "sp_" + String(st.spells[int(b.spell)].id); cs.append(card(ico, b.name, "взято %d из %d" % [n, b.max] if n > 0 else "", Data.boon_text(id, st.spells), Color("ffd98a"), func() -> void:
			st.take_boon(id); st.cur_offer = []; Sfx.play("boon")
			if Game.world and Game.world.me: Vfx.burst("rise", Game.world.me.global_position, Color("ffd98a"), 1.3)
			if st.gifts > 0: gift(ui)
			else: ui.close(), Vector2(250, 330)))
	v.add_child(_row(cs)); var h := Deco.hbox(12); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	if st.rerolls > 0: h.add_child(Deco.btn("Другие дары (%d)" % st.rerolls, func() -> void: st.rerolls -= 1; st.cur_offer = st.offer(); gift(ui), 240))
	h.add_child(Deco.btn("Позже", ui.close, 140)); ui.open(f[0], "gift", 0.5)
## Текст вещи и строкой ниже: с чем она складывается.
static func itx(id: String) -> String: var n := Goods.note(id, Game.me); return Data.item_text(id, 1) + ("\n" + n if n != "" else "")
static func items(ui: Ui, n: int, floor_r: int, title: String) -> void:
	var st := Game.me; var f := _frame(title); var v: VBoxContainer = f[1]; var cs := []; var ids := []
	while ids.size() < n: var id := Data.roll_item(st.luck() + 1.0, st.rng, floor_r); if id not in ids: ids.append(id)
	for id: String in ids: var it: Dictionary = Data.ITEMS[id]; cs.append(card("it_" + id, it.name, Data.RARITY[int(it.r)] + (" · уже есть %d" % st.items[id] if st.items.has(id) else ""), itx(id), Data.RARITY_COL[int(it.r)], func() -> void: ui.close(); st.add_item(id); ui.item_card(id); Sfx.play("item%d" % mini(int(it.r), 3)); if Game.world and Game.world.me: Game.world.me.refresh_orbs()))
	v.add_child(_row(cs)); ui.open(f[0], "choice", 0.5)
static func wtext(w: Dictionary, st: RunState = null) -> String:
	if w.id == "palka": return "Урон: да. Выстрелов: 1. Бьёт: вон туда."
	var d: Dictionary = Data.WEAPONS[w.id]; var m: float = Data.RARITY_MULT[int(w.r)]; var t := "Урон %d%s" % [roundi(float(d.dmg) * m), (" × %d" % d.pellets) if int(d.pellets) > 1 else ""]; t += ", %.1f в секунду" % float(d.rate); if int(d.mag) > 0: t += ", запас %d" % int(d.mag)
	t += ", бьёт на %d шагов" % roundi(float(d.range))
	for a: String in w.aff: t += "\n• " + Data.describe(Data.AFFIXES[a].mods)
	return t
static func weapon(ui: Ui, wp: Dictionary, back: Callable = Callable()) -> void:
	var st := Game.me; var d: Dictionary = Data.WEAPONS[wp.id]; var f := _frame("Находка"); var v: VBoxContainer = f[1]; var col: Color = Data.RARITY_COL[int(wp.r)]; var h := Deco.hbox(20); v.add_child(h); h.add_child(Deco.pic(d.model, 190)); var q := Deco.vbox(4); h.add_child(q); q.add_child(Deco.label(Data.weapon_title(wp), 32, col, Deco.bold())); q.add_child(Deco.label(Data.RARITY[int(wp.r)], 19, Deco.DIM)); q.add_child(Deco.wrap(d.text, 20, Deco.CREAM, 460)); q.add_child(Deco.wrap(wtext(wp), 20, Deco.GOLD, 460))
	var done := func(slot: int) -> void: st.set_weapon(slot, wp); st.cur = mini(slot, st.weapons.size() - 1); ui.close(); Game.world.me.equip(); Sfx.play("item%d" % mini(int(wp.r), 3)); if back.is_valid(): back.call()
	var hb := Deco.hbox(12); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb)
	if st.weapons.size() < 2: hb.add_child(Deco.btn("Взять вторым", func() -> void: done.call(1), 260))
	else: for i in 2: var o: Dictionary = st.weapons[i]; var c := card(Data.WEAPONS[o.id].model, "Вместо: " + Data.weapon_title(o), Data.RARITY[int(o.r)], wtext(o), Data.RARITY_COL[int(o.r)], func() -> void: done.call(i), Vector2(330, 300)); hb.add_child(c)
	if not back.is_valid(): v.add_child(_center(Deco.btn("Оставить (+%d грошей)" % (20 + 15 * int(wp.r)), func() -> void: st.gold += 20 + 15 * int(wp.r); ui.close(), 300)))
	ui.open(f[0], "choice", 0.5)
static func spell(ui: Ui, only: String, back: Callable = Callable()) -> void:
	var st := Game.me; var f := _frame("Новый заговор"); var v: VBoxContainer = f[1]; var pool: Array = [only]
	if only == "": pool = Data.SPELLS.keys().filter(func(s: String) -> bool: return not st.spells.any(func(x: Dictionary) -> bool: return x.id == s)); pool.shuffle(); pool = pool.slice(0, 3)
	var cs := []
	for id: String in pool:
		var s: Dictionary = Data.SPELLS[id]; cs.append(card("sp_" + id, s.name, "готов за %d с" % int(s.cd), s.text, s.color, func() -> void:
			if st.spells.size() < 2:
				st.spells.append({"id": id, "lvl": 0}); ui.close(); Sfx.play("boon"); if back.is_valid(): back.call()
			else: _swap(ui, id, back)))
	v.add_child(_row(cs)); if only == "": v.add_child(_center(Deco.btn("Не надо (+40 грошей)", func() -> void: st.gold += 40; ui.close(), 280)))
	ui.open(f[0], "choice", 0.5)
static func _swap(ui: Ui, id: String, back: Callable) -> void:
	var st := Game.me; var f := _frame("Какое слово забыть?"); var cs := []
	for i in 2: var o: Dictionary = st.spells[i]; var s: Dictionary = Data.SPELLS[o.id]; cs.append(card("sp_" + String(o.id), s.name, "сила +%d" % int(o.lvl), "Усиления перейдут новому слову.", s.color, func() -> void: st.spells[i] = {"id": id, "lvl": o.lvl}; st.scd[i] = 0.0; ui.close(); Sfx.play("boon"); if back.is_valid(): back.call(), Vector2(270, 310)))
	(f[1] as VBoxContainer).add_child(_row(cs)); ui.open(f[0], "choice", 0.5)

static func _buy(ui: Ui, t: Thing, q: Dictionary) -> void:
	var st := Game.me
	if st.gold < int(q.cost): Sfx.play("deny"); ui.toast("Баюн в долг не даёт"); Voice.note("nomoney", Game.world.me, 0.8); return
	if q.k == "potion" and st.potions >= RunState.POTIONS: Sfx.play("deny"); ui.toast("Больше %d зелий не унести" % RunState.POTIONS); return
	var pay := func() -> void: st.gold -= int(q.cost); q.sold = true; Sfx.play("buy")
	match String(q.k):
		"item": pay.call(); t.give(q.id); shop(ui, t)
		"diva":
			pay.call(); var me := Game.world.me; if st.act != "": Game.world.drop("diva", me.global_position + Vector3(0, 1, 0), {"id": st.act}, me.look() * 3.0 + Vector3(0, 3, 0))
			st.act = q.id; st.act_cd = 0.0; shop(ui, t)
		"weapon": weapon(ui, q.wp, func() -> void: pay.call(); shop(ui, t))
		"spell": spell(ui, q.id, func() -> void: pay.call(); shop(ui, t))
		"potion": pay.call(); st.potions += 1; shop(ui, t)
		"heal": pay.call(); Game.world.me.heal(st.max_hp() * 0.6); shop(ui, t)
static func shop(ui: Ui, t: Thing) -> void:
	t.fill_stock(); var st := Game.me; var f := _frame("Лавка кота Баюна"); var v: VBoxContainer = f[1]; v.add_child(Deco.label("Ваши гроши: %d" % st.gold, 25, Color("ffd65a"), Deco.bold(), 1)); var a := []; var b := []
	for i in t.stock.size():
		var q: Dictionary = t.stock[i]; var ico := ""; var nm := ""; var sub := ""; var tx := ""; var col := Deco.CREAM
		match String(q.k):
			"item": var it: Dictionary = Data.ITEMS[q.id]; ico = "it_" + String(q.id); nm = it.name; sub = Data.RARITY[int(it.r)]; tx = itx(q.id); col = Data.RARITY_COL[int(it.r)]
			"diva": ico = "it_" + String(q.id); nm = Goods.DIVA[q.id].name; sub = "Диковина · " + Controls.label("diva"); tx = Goods.DIVA[q.id].text; col = Goods.DIVA_COL
			"weapon": ico = Data.WEAPONS[q.wp.id].model; nm = Data.weapon_title(q.wp); sub = Data.RARITY[int(q.wp.r)]; tx = wtext(q.wp); col = Data.RARITY_COL[int(q.wp.r)]
			"spell": ico = "sp_" + String(q.id); nm = Data.SPELLS[q.id].name; sub = "Заговор"; tx = Data.SPELLS[q.id].text; col = Data.SPELLS[q.id].color
			"potion": ico = "it_honey"; nm = "Зелье"; tx = "Лечит 35% здоровья. С собой не больше четырёх."
			"heal": ico = "it_livingwater"; nm = "Щи да каша"; tx = "Сразу 60% здоровья."
		var c := card(ico, nm, sub, tx, col, func() -> void: _buy(ui, t, q), Vector2(236, 290), "продано" if q.sold else "%d грошей" % q.cost); c.disabled = q.sold
		if q.sold: c.modulate = Color(1, 1, 1, 0.45)
		elif st.gold < int(q.cost): c.modulate = Color(0.75, 0.72, 0.72)
		(a if i < 4 else b).append(c)
	v.add_child(_row(a)); v.add_child(_row(b)); var h := Deco.hbox(12); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h); var lf := Thing.ROLLS - t.rerolls
	var rb := Deco.btn("Сменить товар · %d (осталось %d)" % [t.reroll_cost(), lf] if lf > 0 else "Больше не перекладывает", func() -> void:
		if t.rerolls >= Thing.ROLLS: Sfx.play("deny"); return
		if st.gold < t.reroll_cost(): Sfx.play("deny"); Voice.note("nomoney", Game.world.me, 0.8); return
		st.gold -= t.reroll_cost(); t.rerolls += 1; t.fill_stock(true); Sfx.play("coin"); Voice.note("reroll" if t.rerolls < Thing.ROLLS else "reroll_end", Game.world.me, 0.7); shop(ui, t), 360)
	rb.disabled = lf <= 0; h.add_child(rb); h.add_child(Deco.btn("Уйти", ui.close, 160)); ui.open(f[0], "shop")

## Походная наковальня: гроши превращаются в силу. Цена каждой ступени выше прежней.
static func anvil(ui: Ui, t: Thing) -> void:
	var st := Game.me; var f := _frame("Походная наковальня"); var v: VBoxContainer = f[1]; v.add_child(Deco.label("Ваши гроши: %d" % st.gold, 25, Color("ffd65a"), Deco.bold(), 1)); var cs := []; var k := 1.0 + Game.ed() * 0.22
	var buy := func(cost: int, fn: Callable) -> void:
		if st.gold < cost: Sfx.play("deny"); return
		st.gold -= cost; fn.call(); st.recompute(); Sfx.play("anvil"); Voice.note("anvil", Game.world.me, 0.6); if Game.world and Game.world.me: Game.world.me.refresh_orbs()
		anvil(ui, t)
	for i in st.weapons.size():
		var wp: Dictionary = st.weapons[i]; var r := int(wp.r); var top := r >= 4; var c := st.price((90.0 + 85.0 * r) * k)
		cs.append(card(Data.WEAPONS[wp.id].model, Data.weapon_title(wp), Data.RARITY[r] + ("" if top else " → " + Data.RARITY[r + 1].to_lower()), "Лучше уже не выковать." if top else "Урон вырастет на %d%%, прибавится одно свойство." % roundi((Data.RARITY_MULT[r + 1] / Data.RARITY_MULT[r] - 1.0) * 100.0), Data.RARITY_COL[mini(r + 1, 4)], func() -> void: if not top: buy.call(c, func() -> void: wp.r = r + 1; Data.add_affix(wp, st.rng)), Vector2(250, 330), "" if top else "%d грошей" % c))
	for i in st.spells.size():
		var sp: Dictionary = st.spells[i]; var l := int(sp.lvl); var top := l >= 5; var c := st.price((70.0 + 55.0 * l) * k)
		cs.append(card("sp_" + String(sp.id), Data.SPELLS[sp.id].name, "ступень %d" % (l + 1), "Заговор выучен до конца." if top else "Сила заговора вырастет примерно на шестую часть.", Data.SPELLS[sp.id].color, func() -> void: if not top: buy.call(c, func() -> void: sp.lvl = l + 1), Vector2(250, 330), "" if top else "%d грошей" % c))
	var hc := st.price((45.0 + 32.0 * st.temper) * k)
	cs.append(card("it_chainmail", "Закалить тело", "закалок: %d" % st.temper, "Навсегда на этот поход: +8 к здоровью и +2 к броне.", Color("9dd0ff"), func() -> void: buy.call(hc, func() -> void: st.temper += 1), Vector2(250, 330), "%d грошей" % hc))
	v.add_child(_row(cs)); v.add_child(_center(Deco.btn("Готово", ui.close, 180))); ui.open(f[0], "shop")

## Загадки кота учёного: верный ответ идёт первым, на экране они перемешаны.
const RIDDLES := [["Без рук, без ног, а ворота отворяет", "Ветер", "Вода", "Сон"], ["Сидит дед, во сто шуб одет, кто его раздевает, тот слёзы проливает", "Лук", "Капуста", "Дед Мороз"], ["Не лает, не кусает, а в дом не пускает", "Замок", "Кот", "Порог"], ["Висит груша, нельзя скушать", "Лампа", "Яблоко", "Колокол"], ["Зимой и летом одним цветом", "Ель", "Мох", "Камень"], ["Два конца, два кольца, посередине гвоздик", "Ножницы", "Коромысло", "Цепь"], ["Красна девица сидит в темнице, а коса на улице", "Морковь", "Василиса", "Репа"], ["Что без огня горит, без крыльев летит, без ног бежит", "Солнце, туча и река", "Уголь, стрела и конь", "Месяц, снег и ручей"], ["Рассыпался горох на сто дорог, никто его не подберёт", "Град", "Звёзды", "Жемчуг"], ["Стоит бычок, проклёваны бочок", "Изба", "Улей", "Бочка"], ["Маленький, горбатенький, всё поле обскакал, домой прибежал, год пролежал", "Серп", "Заяц", "Коса"], ["Летит орлица по синему небу, крылья распластала, солнышко застлала", "Туча", "Жар-птица", "Ночь"], ["Утка в море, хвост на заборе", "Ковш", "Лодка", "Удочка"], ["Не огонь, а жжётся", "Крапива", "Мороз", "Слово"], ["Кланяется, кланяется, придёт домой, растянется", "Топор", "Сват", "Пёс"], ["Чёрный конь прыгает в огонь", "Кочерга", "Уголь", "Ворон"], ["Идёт, а с места не сходит", "Время", "Мельница", "Дорога"], ["Что в огне не горит и в воде не тонет", "Лёд", "Камень", "Правда"]]
static func riddle(ui: Ui, t: Thing) -> void:
	var st := Game.me; var f := _frame("Кот учёный"); var v: VBoxContainer = f[1]; var q: Array = RIDDLES[posmod(int(Game.world.desc.seed) + t.key.hash(), RIDDLES.size())]; v.add_child(Deco.wrap("«%s. Что это?»" % q[0], 27, Deco.CREAM, 720, 1)); var ix := [1, 2, 3]; var cs := []
	for i in range(2, 0, -1): var j := st.rng.randi() % (i + 1); var x: int = ix[i]; ix[i] = ix[j]; ix[j] = x
	for i: int in ix: cs.append(Deco.btn(q[i], func() -> void:
		ui.close(); t._ask(i == 1)
		if i == 1: Sfx.play("found"); ui.toast("«Верно, мур-р. Держи.»")
		else: Sfx.play("deny"); ui.toast("«Нет. Это %s. Зато гости к тебе идут.»" % String(q[1]).to_lower()); Net.req("use", ["ambush", t.global_position]), 230))
	v.add_child(_row(cs)); v.add_child(Deco.label("Ошибётесь, и кот позовёт нечисть", 18, Deco.DIM, null, 1)); ui.open(f[0], "choice", 0.5)

static func vote(ui: Ui, opts: Array) -> void:
	var f := _frame("Куда дальше?"); var v: VBoxContainer = f[1]; var cs := []; ui._vote_lab = []; var labs := []; var arena := String(Game.run.get("mode", "")) == "arena"
	for i in opts.size():
		var o: Dictionary = opts[i]; var c: Button
		var pick := func() -> void: Net.req("vote", [i]); Sfx.play("ui_click")
		if o.kind == "home":
			c = card("it_lapti", "На Заставу", "с победой" if o.get("won", false) else "уйти с добычей", "Кощей повержен. Можно вернуться домой, а можно идти за мост без конца: победа уже ваша." if o.get("won", false) else "Все найденные угли ваши. Если погаснете в пути, пропадёт треть.", Color("8fe0ff"), pick, Vector2(250, 420), "Угли: %d" % int(Game.run.get("embers", 0)))
		else:
			var b: Dictionary = Data.BIOMES[o.biome]; var ob: Dictionary = Data.goal(o.objective, o.biome); var boss: bool = o.kind == "boss"; var om: Dictionary = Data.OMENS.get(String(o.get("omen", "")), {})
			var who := ", ".join((o.get("bosses", [b.boss]) as Array).map(func(k: String) -> String: return Data.BOSSES[k].name)); var land := String(b.name) + ("" if boss or String(o.get("relief", "")) == "" else " · " + String(Level.RELIEF_NAME.get(o.relief, ""))); var wx := String(o.get("wx", "clear"))
			if wx != "clear": land += "\n" + Weather.title(wx, o.biome)
			c = card("it_needle" if boss else ob.icon, who if boss else ob.name, land, ("Вожак ждёт. Подготовьтесь." if (o.get("bosses", []) as Array).size() < 2 else "Они выйдут вместе.") if boss else ob.text + ".", Color("ff8a6a") if boss else Deco.GOLD, pick, Vector2(300, 420), "Добыча вожака" if boss else "Награда: " + String(Data.REWARDS[o.reward].name).to_lower())
			if not om.is_empty():
				var box := c.get_child(0) as VBoxContainer; var h := Deco.hbox(8); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(Deco.pic(om.icon, 40)); h.add_child(Deco.label(om.name, 20, om.col, Deco.bold())); box.add_child(h); box.move_child(h, 4); var tx := Deco.wrap(om.text, 17, om.col, 268, 1); box.add_child(tx); box.move_child(tx, 5)
				for x: Control in [h, h.get_child(0), h.get_child(1), tx]: x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var q := Deco.vbox(6); q.add_child(c); var l := Deco.label("", 19, Color("8fe0ff"), Deco.bold(), 1); q.add_child(l); labs.append(l); cs.append(q)
	v.add_child(_row(cs)); v.add_child(Deco.label("Выберите тропу. Идём, когда решат все." if Net.count() > 1 else ("Дальше ночь темнее" if arena else "Выберите тропу"), 20, Deco.DIM, null, 1)); ui.open(f[0], "vote"); ui._vote_lab = labs

static func info(ui: Ui) -> void:
	var st := Game.me; var f := _frame("Сводка похода" if Game.state == "stage" else "Ваш чур", 1080); var v: VBoxContainer = f[1]; var h := Deco.hbox(30); var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.add_child(h); sc.custom_minimum_size = Vector2(1090, 560); v.add_child(sc); var L := Deco.vbox(4); L.custom_minimum_size.x = 330; h.add_child(L); var c: Dictionary = st.c; L.add_child(Deco.label("%s · %s" % [c.name, c.role], 26, Deco.GOLD, Deco.bold())); L.add_child(Deco.wrap(c.text, 18, Deco.DIM, 330)); L.add_child(Deco.gap(4))
	for q: Array in [["Здоровье", "%d / %d" % [ceili(st.hp), roundi(st.max_hp())]], ["Броня", "%d" % (Game.world.me.armor() if Game.world and Game.world.me else st.s("armor"))], ["Бег", "%.1f м/с" % st.speed()], ["Урон", "+%d%%" % roundi(st.s("dmg") * 100)], ["Точный удар", "%d%% × %.2f" % [roundi(st.crit() * 100), st.crit_mult()]], ["Сила заговоров", "+%d%%" % roundi(st.s("spell") * 100)], ["Скорость заговоров", "+%d%%" % roundi(st.s("cdr") * 100)], ["Удача", "%.1f" % st.luck()], ["Убито", str(st.kills)], ["Нанесено урона", str(roundi(st.damage))]]: var r := Deco.hbox(8); var a := Deco.label(q[0], 19, Deco.CREAM); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(a); r.add_child(Deco.label(q[1], 19, Deco.GOLD, Deco.bold())); L.add_child(r)
	var M := Deco.vbox(8); h.add_child(M); var wr := Deco.hbox(12); M.add_child(wr)
	for w: Dictionary in st.weapons: var x := Deco.hbox(8); x.add_child(Deco.pic(Data.WEAPONS[w.id].model, 72)); var y := Deco.vbox(0); y.add_child(Deco.label(Data.weapon_title(w), 20, Data.RARITY_COL[int(w.r)], Deco.bold())); y.add_child(Deco.wrap(wtext(w), 16, Deco.DIM, 250)); x.add_child(y); wr.add_child(x)
	M.add_child(Deco.label("Обереги", 22, Deco.CREAM, Deco.bold())); var g := HFlowContainer.new(); g.custom_minimum_size = Vector2(700, 150); g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6)
	for id: String in st.items: g.add_child(_chip("it_" + id, int(st.items[id]), Data.RARITY_COL[int(Data.ITEMS[id].r)], Goods.tip(id, st.items[id], st)))
	if st.items.is_empty(): g.add_child(Deco.label("Пока пусто. Ищите сундуки и лавку Баюна.", 19, Deco.DIM))
	M.add_child(g); var sf := HFlowContainer.new(); sf.custom_minimum_size = Vector2(700, 0); sf.add_theme_constant_override("h_separation", 8); sf.add_theme_constant_override("v_separation", 6)
	var fs := st.fam.keys(); fs.sort_custom(func(a: String, b: String) -> bool: return int(st.fam[a]) > int(st.fam[b]))
	for q: String in fs: var k := int(st.fam[q]); var nx := 0; var up: Array = Goods.STEP.filter(func(x: int) -> bool: return x > k); nx = up[0] if up.size() > 0 else 0; var z := st.lv(q); sf.add_child(_tag("%s%s %d%s" % ["★".repeat(z) + (" " if z > 0 else ""), Goods.FAM[q].name, k, "/%d" % nx if nx > 0 else ""], Goods.FAM[q].col if z > 0 else Deco.DIM, Goods.fam_tip(q, k)))
	for q: String in st.syn: sf.add_child(_tag("«%s»" % Goods.SYN[q].name, Color("ffd98a"), "%s + %s\n%s" % [Data.ITEMS[Goods.SYN[q].a].name, Data.ITEMS[Goods.SYN[q].b].name, Goods.SYN[q].text]))
	if fs.size() > 0: M.add_child(Deco.label("Наборы и пары", 22, Deco.CREAM, Deco.bold())); M.add_child(sf)
	if st.act != "": var dv := Deco.hbox(10); dv.add_child(_chip("it_" + st.act, 1, Goods.DIVA_COL, Goods.DIVA[st.act].name)); dv.add_child(Deco.wrap("%s (%s). %s" % [Goods.DIVA[st.act].name, Controls.label("diva"), Goods.DIVA[st.act].text], 17, Deco.CREAM, 620)); M.add_child(dv)
	M.add_child(Deco.label("Дары", 22, Deco.CREAM, Deco.bold())); var g2 := HFlowContainer.new(); g2.custom_minimum_size = Vector2(700, 80); g2.add_theme_constant_override("h_separation", 6)
	for id: String in st.boons: var b: Dictionary = Data.BOONS[id]; g2.add_child(_chip(b.icon if b.icon != "" else "sp_" + String(st.spells[mini(int(b.get("spell", 0)), st.spells.size() - 1)].id), int(st.boons[id]), Deco.GOLD, "%s\n%s" % [b.name, Data.boon_text(id, st.spells)]))
	if st.boons.is_empty(): g2.add_child(Deco.label("Дары даёт опыт: выбирайте один из трёх на каждой ступени.", 19, Deco.DIM))
	M.add_child(g2)
	if Net.count() > 1: # кого слышно, а кого нет
		var pr := Deco.hbox(10); pr.add_child(Deco.label("Голоса артели:", 19, Deco.DIM))
		for id: int in Net.players:
			if id == Net.me(): continue
			var on := not Talk.is_muted(id); pr.add_child(Deco.btn("%s: %s" % [Net.players[id].name, "слышно" if on else "заглушён"], func() -> void: Talk.mute(id, on); info(ui), 0, 18))
		M.add_child(pr)
	v.add_child(_center(Deco.btn("Закрыть", ui.close, 180))); ui.open(f[0], "info")
	for i in 2: await ui.get_tree().process_frame
	if is_instance_valid(sc) and is_instance_valid(h): sc.custom_minimum_size.y = clampf(h.get_combined_minimum_size().y + 4.0, 420.0, 760.0)
static func _tag(s: String, col: Color, tip: String) -> Control:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Deco.box("slot", 14, Vector4(10, 3, 10, 4), col.lerp(Color.WHITE, 0.4))); p.tooltip_text = tip; p.add_child(Deco.label(s, 18, col, Deco.bold())); return p
## Котёл мены. pick: что кладём; three: варим три одинаковых ступени в одну получше.
static func mena(ui: Ui, t: Thing, three: bool = false, pick: Array = []) -> void:
	var st := Game.me; var f := _frame("Котёл мены", 860); var v: VBoxContainer = f[1]; var need := 3 if three else 1
	if pick.size() == need: _mena_out(ui, t, three, pick); return
	v.add_child(Deco.wrap("Киньте три вещи одной редкости: котёл сварит из них одну ступенью выше, на выбор из трёх." if three else "Киньте свою вещь: взамен одна из трёх той же редкости, на ваш выбор. Проклятая вещь очистится до редкой.", 20, Deco.CREAM, 840, 1))
	v.add_child(Deco.label("Осталось мен: %d" % (Thing.TRADES - t.trades) + ("   ·   в котле %d из 3" % pick.size() if three else ""), 21, Deco.GOLD, Deco.bold(), 1)); var rr := int(Data.ITEMS[pick[0]].r) if pick.size() > 0 else -1; var any := false; var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.follow_focus = true; var box := Deco.vbox(10); sc.add_child(box); v.add_child(sc); var rows := 0
	for r in [0, 1, 2, 3, 4, 5, 6]:
		var ids: Array = st.items.keys().filter(func(k: String) -> bool: return int(Data.ITEMS[k].r) == r and k != "phoenix"); if ids.is_empty(): continue
		var sum := 0; for k: String in ids: sum += int(st.items[k])
		var ok: bool = not three or (r < 5 and sum >= 3 and (rr < 0 or rr == r)); any = any or ok
		var h := Deco.hbox(10); var lb := Deco.label(Data.RARITY[r], 19, Data.RARITY_COL[r], Deco.bold()); lb.custom_minimum_size.x = 130; h.add_child(lb); var fl := HFlowContainer.new(); fl.custom_minimum_size.x = 700; fl.add_theme_constant_override("h_separation", 6); fl.add_theme_constant_override("v_separation", 6); h.add_child(fl); box.add_child(h); rows += ceili(ids.size() / 9.0)
		for id: String in ids:
			var left := int(st.items[id]) - pick.count(id); var b := Button.new(); b.custom_minimum_size = Vector2(66, 66); b.tooltip_text = Goods.tip(id, st.items[id], st); b.disabled = not ok or left <= 0
			for q: Array in [["normal", 1.0], ["hover", 1.5], ["pressed", 0.8], ["focus", 1.5], ["disabled", 0.45]]: b.add_theme_stylebox_override(q[0], Deco.box("slot", 14, Vector4(4, 4, 4, 4), Data.RARITY_COL[r].lerp(Color.WHITE, 0.3) * Color(q[1], q[1], q[1], 1.0)))
			var pc := Deco.pic("it_" + id, 54); pc.set_anchors_preset(Control.PRESET_FULL_RECT); pc.offset_left = 6; pc.offset_top = 6; pc.offset_right = -6; pc.offset_bottom = -6; pc.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(pc)
			if left > 1: var l := Deco.label("×%d" % left, 17, Color.WHITE, Deco.heavy(), 2); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; l.offset_right = -6; l.add_theme_constant_override("outline_size", 5); l.add_theme_color_override("font_outline_color", Color.BLACK); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l)
			if b.disabled: b.modulate = Color(1, 1, 1, 0.4)
			b.pressed.connect(func() -> void: Sfx.play("ui_click", -6.0); mena(ui, t, three, pick + [id])); fl.add_child(b)
	sc.custom_minimum_size = Vector2(860, minf(rows * 76.0, 560.0))
	if not any: v.add_child(Deco.label("Трёх вещей одной редкости пока нет" if three else "Менять нечего", 20, Deco.DIM, null, 1))
	var hb := Deco.hbox(12); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb); hb.add_child(Deco.btn("Менять одну на одну" if three else "Сварить три в одну", func() -> void: mena(ui, t, not three), 300))
	if pick.size() > 0: hb.add_child(Deco.btn("Вынуть", func() -> void: mena(ui, t, three), 140))
	hb.add_child(Deco.btn("Уйти", ui.close, 160)); ui.open(f[0], "mena")
static func _mena_out(ui: Ui, t: Thing, three: bool, pick: Array) -> void:
	var r := Thing.brew_to(int(Data.ITEMS[pick[0]].r), three); var os := t.offers(r, pick); var names := pick.map(func(q: String) -> String: return "«%s»" % Data.ITEMS[q].name)
	if os.is_empty(): Sfx.play("deny"); ui.toast("Котлу нечего предложить взамен"); mena(ui, t, three); return
	var f := _frame("Котёл мены"); var v: VBoxContainer = f[1]; v.add_child(Deco.wrap("Отдаёте: %s. Выберите, что взять." % ", ".join(names), 21, Deco.CREAM, 840, 1)); var cs := []
	for id: String in os: var it: Dictionary = Data.ITEMS[id]; cs.append(card("it_" + id, it.name, Data.RARITY[r] + (" · уже есть %d" % Game.me.items[id] if Game.me.items.has(id) else ""), itx(id), Data.RARITY_COL[r], func() -> void: ui.close(); t.brew(pick, id)))
	v.add_child(_row(cs)); var h := Deco.hbox(12); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h); h.add_child(Deco.btn("Передумать", func() -> void: mena(ui, t, three), 200)); ui.open(f[0], "mena")
static func _chip(ico: String, n: int, col: Color, tip: String) -> Control:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Deco.box("slot", 14, Vector4(4, 4, 4, 4), col.lerp(Color.WHITE, 0.3))); p.tooltip_text = tip; p.add_child(Deco.pic(ico, 50)); if n > 1: var l := Deco.label("×%d" % n, 17, Color.WHITE, Deco.heavy(), 2); l.size_flags_vertical = Control.SIZE_SHRINK_END; l.add_theme_constant_override("outline_size", 5); l.add_theme_color_override("font_outline_color", Color.BLACK); p.add_child(l)
	return p

static func results(ui: Ui, r: Dictionary) -> void:
	var st := Game.me; var how := String(r.how); var mode := String(Game.run.get("mode", "path")); var f := _frame({"win": "Живой Огонь горит!", "home": "Дома!", "lose": "Уголь погас"}[how], 680); var v: VBoxContainer = f[1]
	v.add_child(Deco.wrap({"win": "Кощей повержен, мост снова держат люди. На Заставе открылась следующая ступень Лиха." if mode == "path" else "Дело сделано. Застава помнит вас.", "home": "Чуры вернулись сами, и вся добыча при них.", "lose": "Чура вырежут заново, а угли сохранят память. Опыт пошёл в древо героя. Идите снова."}[how], 21, Deco.CREAM, 680, 1)); var tm := int(Game.run.get("t", 0.0)); var two := Deco.hbox(36); v.add_child(two)
	var col := func(rows: Array, c: Color) -> void:
		var b := Deco.vbox(6); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; two.add_child(b)
		for q: Array in rows: var h := Deco.hbox(8); var a := Deco.label(q[0], 20); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(a); h.add_child(Deco.label(str(q[1]), 20, c, Deco.bold())); b.add_child(h)
	col.call([["Поход", Data.MODES[mode].name], ["Время", "%d:%02d" % [tm / 60, tm % 60]], ["Убито вами", st.kills], ["Нанесено урона", roundi(st.damage)], ["Поднято друзей", st.revives], ["Ступень", st.level]], Deco.GOLD); col.call(r.rows + ([["Множитель", "×%.2f" % r.mult]] if absf(float(r.mult) - 1.0) > 0.01 else []), Color("ff9a4a"))
	v.add_child(Deco.label("Угли: +%d" % r.embers, 38, Color("ff9a4a"), Deco.heavy(), 1)); if int(r.get("case", -1)) >= 0: v.add_child(Deco.label("Награда: %s" % Skins.case_name(r.kind, int(r.case)), 25, Skins.CASES[int(r.case)].col, Deco.bold(), 1))
	var g := GridContainer.new(); g.columns = 11; g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for id: String in st.items: g.add_child(_chip("it_" + id, int(st.items[id]), Data.RARITY_COL[int(Data.ITEMS[id].r)], "%s\n%s" % [Data.ITEMS[id].name, Data.item_text(id, st.items[id])]))
	v.add_child(g)
	var solo: bool = Net.count() < 2; var note := Deco.label("", 20, Deco.DIM, null, 1); var go := Deco.btn("На Заставу", func() -> void: pass, 260, 25)
	go.pressed.connect(func() -> void:
		if solo: ui.close(); Net.req("to_hub"); return
		go.disabled = true; go.text = "Ждём остальных"; Net.req("home_ready"))
	v.add_child(_center(go))
	if not solo:
		v.add_child(note); var tick := Timer.new(); tick.wait_time = 0.25; tick.autostart = true; note.add_child(tick)
		tick.timeout.connect(func() -> void: note.text = "Готовы %d из %d · вернёмся вместе через %d с" % [Game.homers.size(), Net.count(), maxi(ceili(Game.home_t), 0)])
	ui.open(f[0], "results", 0.72)

# ---------- Застава ----------
static func _embers(v: VBoxContainer) -> void: v.add_child(Deco.label("Угли: %d" % int(Save.p.embers), 26, Color("ff9a4a"), Deco.heavy(), 1))
static func _renew() -> void: # на Заставе чур пересобирается сразу
	Save.save(); if Game.state == "lobby": Net.send_info()
	if Game.state == "hub": Net.send_info(); Game.me = RunState.new(); Game.me.setup(Save.p.cls); if Game.world and Game.world.me: Game.world.me.st = Game.me; Game.world.me.equip()
static func tree(ui: Ui) -> void:
	var cls: String = Save.p.cls if Game.me == null else Game.me.cls; var S := Drevo.state(cls); var c: Dictionary = Data.CLASSES[cls]; var f := _frame(""); var v: VBoxContainer = f[1]; var lv := int(S.lvl); var hd := Deco.hbox(18); v.add_child(hd)
	var pic := TextureRect.new(); pic.texture = Deco.icon("hero_" + cls); pic.custom_minimum_size = Vector2(84, 84); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; hd.add_child(pic)
	var q := Deco.vbox(2); hd.add_child(q); q.add_child(Deco.label("Древо: %s" % c.name, 36, Deco.CREAM, Deco.title())); q.add_child(Deco.label("Ступень %d из %d%s" % [lv, Drevo.CAP, "" if lv >= Drevo.CAP else " · до следующей %d опыта" % (Drevo.need(lv) - int(S.xp))], 19, Deco.DIM))
	var pt := Deco.label("Свободных очков: %d" % Drevo.left(cls), 30, Color("ffcf6a") if Drevo.left(cls) > 0 else Deco.DIM, Deco.heavy(), 1); pt.size_flags_horizontal = Control.SIZE_EXPAND_FILL; pt.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hd.add_child(pt)
	var again := func() -> void: _regrow(cls); tree(ui)
	for i in 3: var b := Deco.btn("Лад %d" % (i + 1), func() -> void: S.cur = i; Sfx.play("swap"); again.call(), 96, 19); b.disabled = i == int(S.cur); b.tooltip_text = "Три расклада очков: переключайте под задачу"; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hd.add_child(b)
	var rs := Deco.btn("Сбросить", func() -> void: Drevo.reset(cls); Sfx.play("curse", -6.0); again.call(), 130, 19); rs.disabled = Drevo.spent(cls) == 0; rs.tooltip_text = "Вернуть все очки этого расклада"; rs.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hd.add_child(rs)
	var ex := int(S.extra); var bx := Deco.btn("Очко за %d углей" % Drevo.extra_cost(ex) if ex < Drevo.EXTRA else "Угли вложены", func() -> void: if Save.spend(Drevo.extra_cost(ex)): S.extra = ex + 1; Sfx.play("deed"); again.call() else: Sfx.play("deny"), 210, 19); bx.disabled = ex >= Drevo.EXTRA; bx.tooltip_text = "У вас углей: %d. Так можно взять %d очков на героя." % [int(Save.p.embers), Drevo.EXTRA]; bx.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hd.add_child(bx)
	var t := TreeView.new(); t.cls = cls; t.custom_minimum_size = Vector2(1490, 640); v.add_child(t); var ft := Deco.hbox(20); v.add_child(ft); var tip := RichTextLabel.new(); tip.bbcode_enabled = true; tip.custom_minimum_size = Vector2(1270, 92); tip.scroll_active = false; tip.add_theme_font_override("normal_font", Deco.text()); tip.add_theme_font_override("bold_font", Deco.bold()); tip.add_theme_font_size_override("normal_font_size", 22); tip.add_theme_font_size_override("bold_font_size", 25); tip.mouse_filter = Control.MOUSE_FILTER_IGNORE; ft.add_child(tip); t.tip = tip
	var cl := Deco.btn("Закрыть", ui.close, 180); cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ft.add_child(cl); t.changed.connect(again); ui.open(f[0], "tree"); t.told.connect(func(id: String) -> void: tip.text = _node_text(cls, id)); tip.text = _node_text(cls, t.sel)
## Очки переложены: на Заставе герой собирается заново, в походе пересчитывается на ходу.
static func _regrow(cls: String) -> void:
	if Game.state == "hub" or Game.me == null: _renew(); return
	Save.save(); if Game.me.cls == cls: Game.me.retree(); if Game.world and Game.world.me: Game.world.me.refresh_orbs()
static func _node_text(cls: String, id: String) -> String:
	var n: Dictionary = Drevo.nodes(cls)[id]; var r := Drevo.rank(cls, id); var kind: String = {"s": "", "n": " · знатный узел", "t": " · особый узел", "a": " · новое умение", "k": " · завет ветви", "root": ""}[n.kind]; var s := "[b][color=#%s]%s[/color][/b][color=#b3a88f]%s%s[/color]\n%s" % [(n.col as Color).lightened(0.25).to_html(false), n.name, kind, " · вложено %d из %d" % [r, n.max] if int(n.max) > 1 else (" · взят" if r > 0 and id != "root" else ""), Drevo.text(cls, id)]
	var act := Drevo.active(cls); if id == "root": return s + "  [color=#8fa0b8]%s[/color]" % ("Родное умение в деле." if act == "" else "Нажмите, чтобы вернуть родное умение.")
	var K := Controls; var a := "Левая кнопка: вложить очко" if not K.pad else "A: вложить очко"; var b := "правая: вернуть" if not K.pad else "X: вернуть"; var h := ""
	if n.abil != "" and r > 0: h = ("Умение в деле, нажмите снова, чтобы вернуть родное" if id == act else "Нажмите, чтобы взять это умение в дело") + (", " + b if Drevo.can_remove(cls, id) else "")
	elif Drevo.can_add(cls, id): h = a + (", " + b if r > 0 else "")
	elif r > 0: h = b.capitalize().replace("Вернуть", "вернуть") if Drevo.can_remove(cls, id) else "Через этот узел растут другие: сначала верните их"
	elif not Drevo.open(cls, id): h = "Сначала дотянитесь до соседнего узла"
	else: h = "Не хватает очков: их даёт опыт героя в походах"
	return s + "  [color=#8fa0b8]%s.[/color]" % h
static func _take_weapon(ui: Ui, id: String) -> void:
	if id not in Save.p.weapons:
		if not Save.spend(Data.WEAPON_UNLOCK[id]): Sfx.play("deny"); return
		Save.p.weapons.append(id); Sfx.play("anvil")
	Save.p.weapon[Save.p.cls] = id; _renew(); forge(ui)
static func _master(ui: Ui, id: String, lv: int) -> void:
	if not Save.spend(Data.MASTERY_COST[lv]): Sfx.play("deny"); return
	Save.p.mastery[id] = lv + 1; Sfx.play("anvil"); _renew(); forge(ui)
static func forge(ui: Ui) -> void:
	var f := _frame("Кузница Михайло Потапыча"); var v: VBoxContainer = f[1]; _embers(v); v.add_child(Deco.label("Первое оружие для героя «%s». Открытое может встретиться и в походе." % Data.CLASSES[Save.p.cls].name, 19, Deco.DIM, null, 1)); var g := GridContainer.new(); g.columns = 5; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); var cur := Save.cls_weapon(Save.p.cls)
	for id: String in Data.WEAPONS:
		if id == "palka": continue
		var d: Dictionary = Data.WEAPONS[id]; var own: bool = id in Save.p.weapons; var lv := int((Save.p.mastery as Dictionary).get(id, 0)); var q := Deco.vbox(6); var c := card(d.model, d.name, "мастерство %d из 5" % lv if own else "не открыто", d.text, Deco.GOLD if id == cur else Deco.CREAM, func() -> void: _take_weapon(ui, id), Vector2(258, 250), "в руках" if id == cur else ("взять" if own else "%d углей" % Data.WEAPON_UNLOCK[id])); q.add_child(c)
		var b := Deco.btn("Ковать · %d" % Data.MASTERY_COST[lv] if own and lv < 5 else ("Выковано" if lv >= 5 else "—"), func() -> void: _master(ui, id, lv), 258, 18); b.disabled = not own or lv >= 5; b.tooltip_text = "Каждая ступень: +1,5% урона этим оружием"; q.add_child(b); g.add_child(q)
	v.add_child(_scroll(1390, 575, g)); v.add_child(_center(Deco.btn("Закрыть", ui.close, 180))); ui.open(f[0], "forge")
static func _take_spell(ui: Ui, id: String) -> void:
	if id not in Save.p.spells:
		if not Save.spend(Data.SPELL_UNLOCK[id]): Sfx.play("deny"); return
		Save.p.spells.append(id); Sfx.play("boon")
	Save.p.spell[Save.p.cls] = id
	if Save.p.spell2 == id: Save.p.spell2 = ""
	_renew(); yaga(ui)
static func yaga(ui: Ui) -> void:
	var f := _frame("Заговоры бабки Ёжки"); var v: VBoxContainer = f[1]; _embers(v); var two := bool(Drevo.sum(Save.p.cls).trig.has("spell2")); v.add_child(Deco.label("Первое слово для героя «%s».%s" % [Data.CLASSES[Save.p.cls].name, " Второе слово выбирается нижней кнопкой." if two else " Второе откроет узел «Второй заговор» в ветви Доля на Древе умений."], 19, Deco.DIM, null, 1)); var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); var cur := Save.cls_spell(Save.p.cls)
	for id: String in Data.SPELLS:
		var d: Dictionary = Data.SPELLS[id]; var own: bool = id in Save.p.spells; var q := Deco.vbox(6); q.add_child(card("sp_" + id, d.name, "готов за %d с" % int(d.cd), d.text, d.color if own else Deco.DIM, func() -> void: _take_spell(ui, id), Vector2(296, 272), "первое слово" if id == cur else ("выбрать" if own else "%d углей" % Data.SPELL_UNLOCK[id])))
		if two: var b := Deco.btn("второе слово" if Save.p.spell2 == id else "сделать вторым", func() -> void: Save.p.spell2 = id; _renew(); yaga(ui), 296, 18); b.disabled = not own or id == cur or Save.p.spell2 == id; q.add_child(b)
		g.add_child(q)
	v.add_child(_scroll(1280, 575, g)); v.add_child(_center(Deco.btn("Закрыть", ui.close, 180))); ui.open(f[0], "yaga")
static func fox(ui: Ui, look: String = "") -> void:
	if look == "": look = Save.p.cls
	var f := _frame("Герои и облик"); var v: VBoxContainer = f[1]; _embers(v); var g := GridContainer.new(); g.columns = 5; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12)
	for id: String in Data.CLASSES:
		var c: Dictionary = Data.CLASSES[id]; var on: bool = Save.p.cls == id; var own: bool = id in Save.p.classes
		g.add_child(card(c.model, c.name, "%s · здоровье %d · бег %.1f" % [c.role, c.hp, c.speed], "%s\n%s: %s" % [c.text, c.ability, Data.abil_text(c.ability_text)], Deco.GOLD if on else (Deco.CREAM if own else Deco.DIM), func() -> void: _take_hero(ui, id), Vector2(286, 440), "в строю" if on else ("выбрать" if own else "позвать · %d углей" % int(c.price))))
	v.add_child(_scroll(1500, 505, g)); var pq: Array = Save.p.paint.get(Save.p.cls, [0, 0])
	for part in 2:
		var h := Deco.hbox(8); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(Deco.label(["Ткань", "Отделка"][part], 20))
		for i in Data.PAINTS.size():
			var pa: Array = Data.PAINTS[i]; var own: bool = i == 0 or Save.p.paints.any(func(z: Variant) -> bool: return int(z) == i); var b := Button.new(); b.custom_minimum_size = Vector2(52, 44); var col: Color = pa[1] if pa[1] != null else (Data.CLASSES[Save.p.cls].a if part == 0 else Data.CLASSES[Save.p.cls].b)
			for s: String in ["normal", "hover", "pressed", "focus"]: var bx := StyleBoxFlat.new(); bx.bg_color = col if own else col.darkened(0.45); bx.set_corner_radius_all(6); bx.set_border_width_all(3 if int(pq[part]) == i else 1); bx.border_color = Deco.GOLD if int(pq[part]) == i or s != "normal" else Color(0, 0, 0, 0.6); b.add_theme_stylebox_override(s, bx)
			if not own: b.text = str(pa[2]); b.add_theme_font_size_override("font_size", 16)
			b.tooltip_text = pa[0] + ("" if own else " · %d углей" % pa[2]); b.pressed.connect(func() -> void:
				if not own:
					if not Save.spend(pa[2]): Sfx.play("deny"); return
					Save.p.paints.append(i)
				var np := [int(pq[0]), int(pq[1])]; np[part] = i; Save.p.paint[Save.p.cls] = np; Sfx.play("ui_click"); _renew(); fox(ui)); h.add_child(b)
		v.add_child(h)
	var fb := Deco.hbox(12); fb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(fb); fb.add_child(Deco.btn("Скины", func() -> void: Wardrobe._from_fox = true; Wardrobe.open(ui), 220)); fb.add_child(Deco.btn("Ларцы" + _new_cases(), func() -> void: Wardrobe._from_fox = true; Wardrobe.cases(ui), 220)); fb.add_child(Deco.btn("Закрыть", ui.close, 180)); ui.open(f[0], "fox")
## Новый герой приходит со своим оружием и заговором.
static func _take_hero(ui: Ui, id: String) -> void:
	var c: Dictionary = Data.CLASSES[id]
	if id not in Save.p.classes:
		if not Save.spend(int(c.price)): Sfx.play("deny"); ui.toast("Не хватает углей: нужно %d" % int(c.price)); return
		Save.p.classes.append(id); Sfx.play("boon")
		if c.weapon not in Save.p.weapons: Save.p.weapons.append(c.weapon)
		if c.spell not in Save.p.spells: Save.p.spells.append(c.spell)
	Save.p.cls = id; _renew(); Voice.sample(id); fox(ui)
static func board(ui: Ui) -> void:
	var f := _frame("Доска походов", 1180); var v: VBoxContainer = f[1]; var hm := int(Save.p.heat_max); var sel := [clampi(int(Save.p.get("heat", 0)), 0, hm)]; var cur := String(Save.p.get("mode", "path")); var cs := []
	for id: String in Data.MODES:
		var m: Dictionary = Data.MODES[id]; var sub := {"path": "рекорд: %d из 13" % int(Save.p.best), "endless": "рекорд: %d-я земля" % int(Save.p.get("best_far", 0)), "arena": "рекорд: %d натисков" % int(Save.p.get("best_night", 0)), "daily": "сегодня пройдена" if String(Save.p.get("daily", "")) == Time.get_date_string_from_system() else "сегодня ещё нет"}.get(id, "%d земли" % int(m.len)) as String
		cs.append(card(m.icon, m.name, sub, m.text, Deco.GOLD if id == cur else Deco.CREAM, func() -> void: Save.p.mode = id; Save.save(); board(ui), Vector2(234, 380), "выбрано" if id == cur else ""))
	v.add_child(_row(cs)); v.add_child(Deco.label("Ступень Лиха", 24, Deco.GOLD, Deco.bold(), 1)); var tx := Deco.wrap("", 20, Deco.DIM, 1000, 1); var h := Deco.hbox(8); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h); var bs := []; var upd := func() -> void:
		for i in bs.size(): bs[i].disabled = i == sel[0] or i > hm; bs[i].modulate = Color(1.9, 1.6, 1.0) if i == sel[0] else Color.WHITE
		var s := ""; for i in range(0 if sel[0] == 0 else 1, sel[0] + 1): s += Data.HEAT[i] + " "
		tx.text = s + ("Углей больше на %d%%." % (sel[0] * 25) if sel[0] > 0 else "")
	for i in 6: var b := Deco.btn(str(i), func() -> void: sel[0] = i; Save.p.heat = i; Save.save(); upd.call(), 70); bs.append(b); h.add_child(b)
	v.add_child(tx); upd.call()
	if hm == 0: v.add_child(Deco.label("Новые ступени откроет победа над Кощеем в полном походе.", 18, Deco.DIM, null, 1))
	if Net.count() > 1: v.add_child(Deco.label("В артели: %s. Врагов больше, они крепче, а углей на %d%% больше." % [", ".join(Net.players.values().map(func(p: Dictionary) -> String: return p.name)), 10 * (Net.count() - 1)], 20, Color("8fe0ff"), null, 1))
	var hb := Deco.hbox(12); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb)
	if Game.state == "lobby": hb.add_child(Deco.btn("Готово", func() -> void: Net.room.heat = sel[0]; Net.set_room("mode", cur); ui.close(), 260, 26))
	elif Net.is_host(): hb.add_child(Deco.btn("Выступаем!", func() -> void: ui.close(); Net.req("start_run", [sel[0], cur]), 260, 26))
	else: hb.add_child(Deco.label("Поход начинает хозяин игры.", 20, Deco.DIM))
	hb.add_child(Deco.btn("Позже", ui.close, 150)); ui.open(f[0], "board")
