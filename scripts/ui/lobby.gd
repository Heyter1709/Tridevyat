class_name Lobby
extends Control
## Комната перед походом: кто пришёл, кто готов, болтовня, код для друзей, уклад от хозяина.
var ui: Ui
var slots: HBoxContainer
var side: VBoxContainer
var bar: HBoxContainer
var log_box: RichTextLabel
var inp: LineEdit
var head: Label
var sub: Label
var _sig := ""
static func make(u: Ui) -> Lobby: var l := Lobby.new(); l.ui = u; return l
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var bg := ColorRect.new(); bg.color = Color(0.03, 0.035, 0.07, 0.72); bg.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(bg); var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(cc); var v := Deco.vbox(10); cc.add_child(v)
	head = Deco.label("", 54, Deco.CREAM, Deco.title(), 1); v.add_child(head); sub = Deco.label("", 21, Deco.GOLD, null, 1); v.add_child(sub); slots = Deco.hbox(14); slots.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(slots); var h := Deco.hbox(16); v.add_child(h)
	var cp := PanelContainer.new(); cp.add_theme_stylebox_override("panel", Wardrobe._border(Color("3a4258"), 1, Color(0.05, 0.065, 0.11, 0.92))); cp.custom_minimum_size = Vector2(520, 232); h.add_child(cp); var cm := MarginContainer.new(); for s: String in ["left", "right", "top", "bottom"]: cm.add_theme_constant_override("margin_" + s, 12)
	cp.add_child(cm); var cv := Deco.vbox(6); cm.add_child(cv); log_box = RichTextLabel.new(); log_box.custom_minimum_size = Vector2(496, 160); log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL; log_box.scroll_following = true; log_box.add_theme_font_size_override("normal_font_size", 18); log_box.focus_mode = Control.FOCUS_NONE; cv.add_child(log_box)
	inp = LineEdit.new(); inp.placeholder_text = "Написать в комнату…"; inp.max_length = 140; inp.text_submitted.connect(func(s: String) -> void: if s.strip_edges() != "": Net.ev("chat", [s.strip_edges()]); inp.text = ""; inp.grab_focus.call_deferred()); cv.add_child(inp)
	var sp := PanelContainer.new(); sp.add_theme_stylebox_override("panel", Wardrobe._border(Color("3a4258"), 1, Color(0.05, 0.065, 0.11, 0.92))); sp.custom_minimum_size = Vector2(740, 232); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(sp); var sm := MarginContainer.new(); for s: String in ["left", "right", "top", "bottom"]: sm.add_theme_constant_override("margin_" + s, 14)
	sp.add_child(sm); side = Deco.vbox(8); sm.add_child(side); bar = Deco.hbox(10); bar.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(bar)
	Net.roster_changed.connect(refresh); refresh(); say("", "Комната открыта. Скажите друзьям код." if Net.is_host() else "Вы в комнате. Выберите героя и нажмите «Готов».")
func say(who: String, s: String) -> void:
	if log_box.get_paragraph_count() > 60: log_box.remove_paragraph(0)
	log_box.push_color(Deco.DIM if who == "" else Deco.GOLD); log_box.add_text(s if who == "" else who + ": "); log_box.pop() # чужой текст только словами, без разметки
	if who != "": log_box.push_color(Deco.CREAM); log_box.add_text(s); log_box.pop(); Sfx.play("ping", -10.0, 1.3)
	log_box.newline()
func refresh() -> void:
	if not is_inside_tree() or Game.state != "lobby": return
	var R := Net.room; head.text = String(R.get("name", "Комната")); var mx := int(R.get("max", 4)); var rd := 0; var ids := Net.players.keys(); ids.sort(); for id: int in ids: rd += 1 if id == 1 or bool(Net.players[id].get("ready", false)) else 0
	var m: Dictionary = Data.MODES.get(String(R.get("mode", "path")), Data.MODES.path); sub.text = "%d из %d%s  ·  %s%s" % [ids.size(), mx, "  ·  по паролю" if R.get("lock", false) else "", m.name, "  ·  Лихо %d" % int(R.get("heat", 0)) if int(R.get("heat", 0)) > 0 else ""]
	var sg := JSON.stringify([Net.players, mx]); if sg != _sig: _sig = sg; _slots(ids, mx)
	_side(m); for x in bar.get_children(): bar.remove_child(x); x.queue_free()
	for q: Array in [["Герой", "fox"], ["Оружие", "forge"], ["Заговор", "yaga"], ["Древо", "tree"]]: bar.add_child(Deco.btn(q[0], func() -> void: ui.open_panel(q[1]), 124, 20))
	if Net.is_host(): bar.add_child(Deco.btn("Полоса", func() -> void: ui.open_panel("strip"), 124, 20))
	bar.add_child(Deco.btn("Скины" + Panels._new_cases(), func() -> void: ui.open_panel("cases"), 150, 20)); bar.add_child(Deco.gap(8))
	if Net.is_host():
		var all := rd >= ids.size(); var go := Deco.btn("В поход!" if all else "Готовы %d из %d" % [rd, ids.size()], func() -> void: Net.req("start_run", [int(Net.room.get("heat", 0)), String(Net.room.get("mode", "path"))]), 230, 25); go.disabled = not all; bar.add_child(go); bar.add_child(Deco.btn("Всем на Заставу", func() -> void: Net.req("to_hub"), 190, 20))
	else: var b := Deco.btn("Не готов" if Net.ready_me else "Готов!", func() -> void: Net.ready_me = not Net.ready_me; Net.send_info(); Sfx.play("ui_click"), 230, 25); bar.add_child(b)
	bar.add_child(Deco.btn("Выйти", func() -> void: Game.to_menu(), 120, 20))
func _slots(ids: Array, mx: int) -> void:
	for x in slots.get_children(): slots.remove_child(x); x.queue_free()
	for i in 4:
		var on := i < ids.size(); var p := PanelContainer.new(); var P: Dictionary = Net.players[ids[i]] if on else {}; var rdy: bool = on and (int(ids[i]) == 1 or bool(P.get("ready", false))); p.add_theme_stylebox_override("panel", Wardrobe._border(Color("8fd07a") if rdy else (Deco.GOLD if on else Color("30384e")), 2, Color(0.05, 0.065, 0.11, 0.92 if on else 0.6))); p.custom_minimum_size = Vector2(306, 372); slots.add_child(p); var v := Deco.vbox(3); v.alignment = BoxContainer.ALIGNMENT_CENTER; p.add_child(v)
		if not on:
			v.add_child(Deco.label("Место свободно" if i < mx else "Закрыто", 23, Deco.DIM, Deco.bold(), 1))
			if i < mx: v.add_child(Deco.wrap("Друг войдёт по коду комнаты", 17, Color("77705f"), 260, 1))
			continue
		var st := Stand.make(Vector2(300, 262)); st.spin = 0.35; v.add_child(st); st.show_node(Stand.hero_of(P), "h"); v.add_child(Deco.label(P.name + ("  (вы)" if int(ids[i]) == Net.me() else ""), 24, Deco.CREAM, Deco.bold(), 1)); v.add_child(Deco.label("%s · %s" % [Data.CLASSES[P.cls].name, Data.WEAPONS[P.w].name], 18, Deco.DIM, null, 1)); var h := Deco.hbox(10); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h); h.add_child(Deco.label("Хозяин комнаты" if int(ids[i]) == 1 else ("Готов" if rdy else "Собирается"), 19, Color("8fd07a") if rdy else Deco.GOLD, Deco.bold()))
		if Net.is_host() and int(ids[i]) != 1: h.add_child(Deco.btn("Выгнать", func() -> void: Net.kick(int(ids[i])), 0, 16))
func _side(m: Dictionary) -> void:
	for x in side.get_children(): side.remove_child(x); x.queue_free()
	var a := Deco.hbox(24); side.add_child(a); var l := Deco.vbox(4); l.custom_minimum_size.x = 380; a.add_child(l); codes(l); var r := Deco.vbox(5); r.custom_minimum_size.x = 300; a.add_child(r); r.add_child(Deco.label("Поход", 21, Deco.GOLD, Deco.bold())); r.add_child(Deco.label(m.name, 23, Deco.CREAM, Deco.bold())); r.add_child(Deco.wrap(m.text, 16, Deco.DIM, 300))
	if Net.is_host(): r.add_child(Deco.btn("Сменить поход", func() -> void: Panels.board(ui), 300, 18)); rules(r)
## Коды для друзей: нажатие кладёт код в буфер обмена.
static func codes(l: VBoxContainer) -> void:
	if not Net.is_host(): l.add_child(Deco.label("Хозяин: %s" % String((Net.players.get(1, {}) as Dictionary).get("name", "")), 21, Deco.GOLD, Deco.bold())); l.add_child(Deco.wrap("Поход начнёт хозяин, когда все нажмут «Готов». Голосовая связь уже работает: %s." % ("говорите кнопкой " + Controls.label("voice") if int(Save.opt("vmode")) == 1 else "микрофон в настройках"), 17, Deco.DIM, 360)); return
	l.add_child(Deco.label("Код комнаты", 21, Deco.GOLD, Deco.bold())); var cs := Rooms.codes()
	for q: Array in cs.slice(0, 3): var h := Deco.hbox(8); var b := Deco.btn(q[1], func() -> void: DisplayServer.clipboard_set(q[1]); Sfx.play("coin", -8.0); Game.ui.toast("Код скопирован"), 190, 23); h.add_child(b); var t := Deco.label(q[0], 17, Deco.CREAM); h.add_child(t); l.add_child(h)
	if cs.is_empty(): l.add_child(Deco.label("Сеть не найдена", 19, Color("ff8a6a")))
	var u := Net.upnp_state; l.add_child(Deco.wrap("Просим роутер открыть порт…" if u == "wait" else ("Роутер открыл порт: код «Через интернет» подойдёт любому." if u.begins_with("ok") else ("Роутер порт не открыл. Друзьям издалека поможет общая VPN-сеть (Radmin, Hamachi) или порт UDP %d, открытый вручную." % Net.port if u == "fail" else "Код подойдёт тем, кто с вами в одной сети. В одной сети комнату видно и без кода.")), 15, Deco.DIM, 370))
static func rules(r: VBoxContainer) -> void:
	for q: Array in [["Общая пауза при выборе", "pause"], ["Пускать посреди похода", "late"]]: var c := CheckButton.new(); c.text = q[0]; c.add_theme_font_size_override("font_size", 17); c.button_pressed = bool(Net.room.get(q[1], true)); c.toggled.connect(func(on: bool) -> void: Net.set_room(q[1], on)); r.add_child(c)

# ---------- Окна ----------
## Комната посреди игры: коды, состав, уклад.
static func window(u: Ui) -> void:
	var f := Panels._frame(String(Net.room.get("name", "Комната")), 620); var v: VBoxContainer = f[1]; codes(v)
	for id: int in Net.players:
		var h := Deco.hbox(12); var l := Deco.label("%s · %s" % [Net.players[id].name, Data.CLASSES[Net.players[id].cls].name], 21); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l); v.add_child(h)
		if Net.is_host() and id != 1: h.add_child(Deco.btn("Выгнать", func() -> void: Net.kick(id); u.close(), 0, 17))
	if Net.is_host(): rules(v)
	v.add_child(Panels._center(Deco.btn("Назад", func() -> void: Panels.pause(u), 180))); u.open(f[0], "room")
static func create(u: Ui) -> void:
	var S: Dictionary = Save.p.room; var f := Panels._frame("Новая комната", 640); var v: VBoxContainer = f[1]; var row := func(n: String, c: Control) -> void: var h := Deco.hbox(14); var l := Deco.label(n, 21); l.custom_minimum_size.x = 190; h.add_child(l); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c); v.add_child(h)
	var nm := LineEdit.new(); nm.max_length = 28; nm.text = String(S.name) if String(S.name) != "" else "Артель: %s" % Save.p.name; row.call("Имя", nm); var mx := [clampi(int(S.max), 2, 4)]; var mb := Deco.hbox(6); var bs := []
	for i: int in [2, 3, 4]: var b := Deco.btn(str(i), func() -> void: mx[0] = i; for q: Button in bs: q.disabled = int(q.text) == i, 0, 20); b.disabled = i == mx[0]; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bs.append(b); mb.add_child(b)
	row.call("Мест", mb); var pw := LineEdit.new(); pw.max_length = 24; pw.placeholder_text = "без пароля"; pw.text = String(S.pw); row.call("Пароль", pw); var po := LineEdit.new(); po.text = str(int(S.port)); row.call("Порт UDP", po)
	var cb := CheckButton.new(); cb.text = "  Друзья далеко: попросить роутер открыть порт (UPnP)"; cb.button_pressed = bool(S.upnp); v.add_child(Panels._center(cb)); v.add_child(Deco.wrap("В одной сети, домашней или Radmin и Hamachi, комнату видно в списке сразу.", 17, Deco.DIM, 600, 1)); var er := Deco.label("", 19, Color("ff8a6a"), null, 1); v.add_child(er); var hb := Deco.hbox(12); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb)
	hb.add_child(Deco.btn("Открыть комнату", func() -> void:
		Save.p.room = {"name": nm.text.strip_edges(), "max": mx[0], "pw": pw.text.strip_edges(), "port": clampi(int(po.text), 1024, 65535), "upnp": cb.button_pressed}; Save.save(); er.text = Game.open_room(Save.p.room), 260, 24)); hb.add_child(Deco.btn("Назад", func() -> void: browse(u), 140)); u.open(f[0], "host")
## Список комнат рядом, недавние и вход по коду.
static func browse(u: Ui) -> void:
	Net.scan(true); var f := Panels._frame("Комнаты", 860); var v: VBoxContainer = f[1]; var l := Deco.vbox(6); v.add_child(Panels._scroll(860, 300, l)); var seen := [""]; var tm := Timer.new(); tm.wait_time = 0.4; tm.autostart = true; v.add_child(tm); var er := Deco.label("", 19, Deco.GOLD, null, 1)
	var go := func(ip: String, p: int, lock: bool) -> void:
		if lock: ask(u, ip, p); return
		er.text = "Стучимся…"; if Net.join(ip, p) != OK: er.text = "Адрес не подходит"
	var line := func(a: String, b: String, c: String, dis: bool, cb: Callable) -> void:
		var bt := Button.new(); bt.custom_minimum_size = Vector2(840, 58); bt.disabled = dis; bt.pressed.connect(func() -> void: Sfx.play("ui_click", -6.0); cb.call()); var h := Deco.hbox(14); h.set_anchors_preset(Control.PRESET_FULL_RECT); h.offset_left = 20; h.offset_right = -20; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; bt.add_child(h); var vb := Deco.vbox(-2); vb.alignment = BoxContainer.ALIGNMENT_CENTER; vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; vb.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(vb); vb.add_child(Deco.label(a, 22, Deco.DIM if dis else Deco.CREAM, Deco.bold())); vb.add_child(Deco.label(b, 16, Deco.DIM)); h.add_child(Deco.label(c, 21, Deco.GOLD, Deco.bold())); l.add_child(bt)
	var fill := func() -> void:
		var k := JSON.stringify(Net.lan.values().map(func(g: Dictionary) -> Array: return [g.ip, g.port, g.count, g.st, g.name, g.room, g.max, g.lock, g.mode])); if k == seen[0]: return
		seen[0] = k; for x in l.get_children(): l.remove_child(x); x.queue_free()
		l.add_child(Deco.label("Рядом", 21, Deco.GOLD, Deco.bold())); if Net.lan.is_empty(): l.add_child(Deco.label("Пока никого. Комнаты в вашей сети появятся здесь сами.", 19, Deco.DIM))
		for g: Dictionary in Net.lan.values():
			var old: bool = int(g.v) != Net.PROTO; var full: bool = int(g.count) >= int(g.max); var why := "другая версия игры" if old else ("мест нет" if full else ({"run": "в походе, войдёте на следующей земле", "shut": "в походе, посреди пути не пускают", "hub": "на Заставе"}.get(g.st, "собирается") as String)); line.call(g.room, "Хозяин %s · %s · %s%s" % [g.name, Data.MODES.get(g.mode, Data.MODES.path).name, why, " · нужен пароль" if g.lock else ""], "%d / %d" % [g.count, g.max], old or full or g.st == "shut", func() -> void: go.call(g.ip, g.port, g.lock))
		if (Save.p.rooms as Array).size() > 0: l.add_child(Deco.label("Недавние", 21, Deco.GOLD, Deco.bold()))
		for q: Dictionary in Save.p.rooms: line.call(q.n, "код %s" % Rooms.code(q.ip, int(q.port)), "Войти", false, func() -> void: go.call(q.ip, int(q.port), false))
	tm.timeout.connect(fill); fill.call(); var h := Deco.hbox(10); v.add_child(h); h.add_child(Deco.label("Код или адрес", 21)); var e := LineEdit.new(); e.placeholder_text = "ABCD-EFGH"; e.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(e); var ent := func(t: String) -> void:
		var q := Rooms.parse(t); if q.is_empty(): er.text = "Такого кода нет. Проверьте буквы."; Sfx.play("deny"); return
		go.call(q[0], q[1], false)
	e.text_submitted.connect(ent); h.add_child(Deco.btn("Войти", func() -> void: ent.call(e.text), 130)); v.add_child(er); var hb := Deco.hbox(12); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb); hb.add_child(Deco.btn("Создать комнату", func() -> void: Net.scan(false); create(u), 260, 24)); hb.add_child(Deco.btn("Назад", func() -> void: Net.scan(false); u.close(), 140)); u.open(f[0], "join")
static func ask(u: Ui, ip: String, p: int, bad: bool = false) -> void:
	var f := Panels._frame("Нужен пароль", 460); var v: VBoxContainer = f[1]; if bad: v.add_child(Deco.label("Пароль не подошёл", 19, Color("ff8a6a"), null, 1))
	var e := LineEdit.new(); e.max_length = 24; e.custom_minimum_size.x = 420; v.add_child(e); var er := Deco.label("", 19, Deco.GOLD, null, 1); v.add_child(er); var go := func(s: String) -> void: er.text = "Стучимся…"; Net.join(ip, p, s.strip_edges())
	e.text_submitted.connect(go); var hb := Deco.hbox(12); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb); hb.add_child(Deco.btn("Войти", func() -> void: go.call(e.text), 180)); hb.add_child(Deco.btn("Назад", func() -> void: browse(u), 140)); u.open(f[0], "ask"); e.grab_focus.call_deferred()
