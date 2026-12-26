class_name Duplo
extends RefCounted
## Игры у говорящего дуба: угадай число и «больше или меньше» на картах. На кону угли, настоящих денег тут нет.
const RANGES := [[3, 2.8], [5, 4.7], [10, 9.5], [20, 19.0], [50, 47.0]]   ## до какого числа загадывает и во сколько раз платит
const STAKES := [5, 10, 20, 50, 100]
const TOP := 1000              ## больше этого дуб за раз не платит
const RANKS := ["6", "7", "8", "9", "10", "В", "Д", "К", "Т"]
const SUITS := [Color("b8862c"), Color("3f8a3a"), Color("d2442f"), Color("2f6fb8")]  ## жёлуди, листья, угли, звёзды
static var game := "num"
static var ri := 1
static var stake := 10
static var pick := 0

# ---------- Правила ----------
static func ok(v: int) -> bool: return v <= int(Save.p.embers) and (v * float(RANGES[ri][1]) <= TOP if game == "num" else true)
static func fit() -> void: # ставка, которую можно сделать сейчас
	if ok(stake): return
	stake = STAKES[0]
	for v: int in STAKES: if ok(v): stake = v
## Все числа равновероятны. Ставка снимается и выигрыш платится сразу, закрыв окно, проигрыш не отменить.
static func play_num(i: int, guess: int, v: int) -> Dictionary:
	if not Save.spend(v): return {}
	var n := randi_range(1, int(RANGES[i][0])); var pay := roundi(v * float(RANGES[i][1])) if n == guess else 0; _settle(pay, v); return {"n": n, "pay": pay}
## Пока в дупле есть угли на такую ставку, дуб щедр и тянет одну карту. Дальше хитрит: тянет три и кладёт самую вредную.
static func sly(v: int) -> bool: return v > int(Save.p.oak.bank)
## Доля побед: сколько из оставшихся тридцати пяти карт годится и сколько раз дуб тянет.
static func odds(good: int, s: bool) -> float: var g := float(good); return g / 35.0 if not s else g * (g - 1.0) * (g - 2.0) / 39270.0
## Своя карта с колеса. Она запоминается: от плохой карты не уйти, закрыв окно.
static func pull(v: int) -> Dictionary:
	if not (Save.p.oak.card as Dictionary).is_empty() or not Save.spend(v): return {}
	var c := randi() % 36; Save.p.oak.card = {"c": c, "v": v, "s": sly(v)}; Save.save(); return Save.p.oak.card
## Дуб тянет из оставшихся тридцати пяти. Угли щедрой игры идут из дупла и в дупло, хитрая его не трогает.
static func guess(up: bool) -> Dictionary:
	var q: Dictionary = Save.p.oak.card; if q.is_empty(): return {}
	var a := int(q.c); var v := int(q.v); var rest: Array = range(36); rest.erase(a); rest.shuffle(); var sl: bool = q.get("s", false); var b := int(rest[0]); var m := 1 if up else -1
	if sl: for k in 2: if (rank(int(rest[k + 1])) - rank(b)) * m < 0: b = int(rest[k + 1])
	var d := (rank(b) - rank(a)) * m; var win := d > 0; Save.p.oak.card = {}
	Save.p.oak.bank = maxi(int(Save.p.oak.bank) + (0 if d == 0 or sl else (-v if win else v)), 0); _settle(v if d == 0 else (v * 2 if win else 0), v); return {"c": b, "tie": d == 0, "win": win, "pay": v if d == 0 else (v * 2 if win else 0)}
static func rank(c: int) -> int: return c % 9
static func _settle(pay: int, v: int) -> void:
	var o: Dictionary = Save.p.oak; o.played = int(o.played) + 1; Save.p.embers = int(Save.p.embers) + pay
	if pay > v: o.won = int(o.won) + 1; o.best = maxi(int(o.best), pay - v)
	Save.save()
## После похода жители несут дубу угли: четверть добытого.
static func refill(e: int) -> void: Save.p.oak.bank = mini(int(Save.p.oak.bank) + clampi(e / 4, 15, 80), maxi(int(Save.p.oak.bank), 240))

# ---------- Окно ----------
static func open(ui: Ui) -> void:
	var o: Dictionary = Save.p.oak; if not (o.card as Dictionary).is_empty(): game = "card"
	var f := Panels._frame("", 1130); var v: VBoxContainer = f[1]; var T := Table.new(); T.ui = ui; T.custom_minimum_size = Vector2(1130, 640); v.add_child(T); ui.open(f[0], "oak")

static func ev(k: String, sum: int = 0) -> void: Net.ev("oak", [k, sum])

## Стол: слева лицо дуба, справа игра.
class Table extends HBoxContainer:
	var ui: Ui
	var face: Face
	var bub: Label
	var purse: Label
	var bank: Label
	var body: VBoxContainer
	var res: Label
	var foot: VBoxContainer
	var busy := false
	var big: Label
	var wheel: CardWheel
	var mine: Card
	var his: Card
	var n := 0
	var was := 0                 ## сколько было в дупле до партии
	func _ready() -> void:
		add_theme_constant_override("separation", 26); var l := Deco.vbox(8); l.custom_minimum_size.x = 330; add_child(l); l.add_child(Deco.label(Oak.NAME, 40, Deco.CREAM, Deco.title(), 1)); face = Face.new(); face.custom_minimum_size = Vector2(330, 366); face.stretch = true; l.add_child(face)
		bub = Deco.wrap("", 21, Oak.COL, 330, 1); bub.custom_minimum_size.y = 80; bub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.add_child(bub); purse = Deco.label("", 27, Color("ff9a4a"), Deco.heavy(), 1); l.add_child(purse); bank = Deco.wrap("", 17, Deco.DIM, 330, 1); l.add_child(bank)
		var r := Deco.vbox(10); r.custom_minimum_size.x = 774; add_child(r); var top := Deco.hbox(10); top.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(top)
		for q: Array in [["num", "Угадай число"], ["card", "Больше или меньше"]]: var b := Deco.btn(q[1], func() -> void: if not busy and Duplo.game != q[0] and (Save.p.oak.card as Dictionary).is_empty(): Duplo.game = q[0]; build(); Duplo.ev(q[0]), 300, 24); b.set_meta("g", q[0]); top.add_child(b); tabs.append(b)
		body = Deco.vbox(10); body.custom_minimum_size.y = 392; body.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(body); res = Deco.label("", 28, Deco.CREAM, Deco.heavy(), 1); res.custom_minimum_size.y = 40; r.add_child(res); foot = Deco.vbox(10); foot.custom_minimum_size.y = 118; r.add_child(foot)
		var end := Deco.hbox(16); end.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(end); end.add_child(Deco.label("Только игровые угли, настоящих денег тут нет.", 16, Deco.DIM)); end.add_child(Deco.btn("Уйти", ui.close, 150, 20))
		var ok := _oak(); if ok: ok.spoke.connect(_said)
		tree_exiting.connect(func() -> void: if n > 0 and _oak(): _oak().say("bye")); build(); money()
		if int(Save.p.embers) < Duplo.STAKES[0] and (Save.p.oak.card as Dictionary).is_empty(): Duplo.ev("poor")
		else: Duplo.ev(Duplo.game)
	var tabs: Array[Button] = []
	func _oak() -> Oak: return Game.world.oak if Game.world and is_instance_valid(Game.world.oak) else null
	func _said(s: String, d: float) -> void: bub.text = "«%s»" % s; bub.modulate.a = 0.0; bub.create_tween().tween_property(bub, "modulate:a", 1.0, 0.2); face.oak.act("", d)
	func money(at: int = -1) -> void: purse.text = "Угли: %d" % (int(Save.p.embers) if at < 0 else at); bank.text = ("В дупле %d углей. Пока они есть, дуб щедр. После похода станет больше." % int(Save.p.oak.bank) if int(Save.p.oak.bank) >= Duplo.STAKES[0] else "Дупло пустое, дуб хитрит. После похода угли снова будут.") if Duplo.game == "card" else "Чем больше чисел, тем щедрее дуб. За раз не больше %d." % Duplo.TOP
	func build() -> void:
		Duplo.fit(); for c in body.get_children() + foot.get_children(): c.queue_free()
		for b in tabs: var on: bool = b.get_meta("g") == Duplo.game; b.disabled = on; b.add_theme_color_override("font_disabled_color", Deco.GOLD)
		res.text = ""; res.add_theme_font_size_override("font_size", 28); if Duplo.game == "num": _num()
		else: _card()
		money(); if Controls.pad: ui.focus_first(ui.win)
	func _stakes() -> HBoxContainer:
		var h := Deco.hbox(8); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(Deco.label("Ставка", 21, Deco.DIM))
		for v: int in Duplo.STAKES: var b := Deco.btn(str(v), func() -> void: if not busy: Duplo.stake = v; build(), 84, 21); b.disabled = v == Duplo.stake or not Duplo.ok(v); b.add_theme_color_override("font_disabled_color", Deco.GOLD if v == Duplo.stake else Color(1, 1, 1, 0.25)); h.add_child(b)
		return h
	# --- число ---
	func _num() -> void:
		var N := int(Duplo.RANGES[Duplo.ri][0]); if Duplo.pick > N: Duplo.pick = 0
		var h := Deco.hbox(8); h.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(h)
		for i in Duplo.RANGES.size(): var q: Array = Duplo.RANGES[i]; var b := Deco.btn("1–%d\n×%s" % [q[0], _x(q[1])], func() -> void: if not busy: Duplo.ri = i; build(), 140, 21); b.disabled = i == Duplo.ri; b.add_theme_color_override("font_disabled_color", Deco.GOLD); h.add_child(b)
		big = Deco.label("?", 76, Deco.GOLD, Deco.title(), 1); big.custom_minimum_size.y = 92; body.add_child(big); var g := GridContainer.new(); g.columns = 10 if N > 5 else N; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 5); body.add_child(Panels._center(g))
		for k in range(1, N + 1): var b := Deco.btn(str(k), func() -> void: if not busy: Duplo.pick = k; build(), 68 if N > 5 else 110, 18 if N > 20 else 22); b.disabled = k == Duplo.pick; b.add_theme_color_override("font_disabled_color", Color("ffd94a")); g.add_child(b)
		if N > 10:
			for b: Button in g.get_children():
				b.custom_minimum_size.y = 36
				for s: String in ["normal", "hover", "pressed", "disabled", "focus"]: b.add_theme_stylebox_override(s, _chip(s))
		foot.add_child(_stakes()); var go := Deco.btn("Моё число %d, ставлю %d" % [Duplo.pick, Duplo.stake] if Duplo.pick > 0 else "Выберите число", _roll, 420, 26); go.disabled = Duplo.pick == 0 or not Duplo.ok(Duplo.stake); foot.add_child(Panels._center(go))
	func _chip(s: String) -> StyleBoxFlat: var b := StyleBoxFlat.new(); b.bg_color = {"normal": Color("232c44"), "hover": Color("33405f"), "pressed": Color("3b2a1a"), "disabled": Color("5a3f1c"), "focus": Color(0, 0, 0, 0)}[s]; b.set_corner_radius_all(6); b.border_color = Deco.GOLD if s in ["disabled", "focus", "hover"] else Color("3a4666"); b.set_border_width_all(2 if s != "normal" else 1); return b
	func _x(v: float) -> String: return ("%.1f" % v).replace(".0", "").replace(".", ",")
	func _roll() -> void:
		if busy: return
		var e0 := int(Save.p.embers); var v := Duplo.stake; var p := Duplo.pick; var N := int(Duplo.RANGES[Duplo.ri][0]); var q := Duplo.play_num(Duplo.ri, p, v); if q.is_empty(): Sfx.play("deny"); return
		busy = true; n += 1; _lock(); money(e0 - v); res.text = ""; big.add_theme_color_override("font_color", Deco.CREAM); var last := [0]; var tw := create_tween()
		tw.tween_method(func(x: float) -> void: if int(x) != last[0]: last[0] = int(x); big.text = str(randi_range(1, N)); Sfx.play("tick", -8.0, 0.9 + 0.02 * x), 0.0, 24.0, 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void: big.text = str(q.n); big.add_theme_color_override("font_color", Color("ffd94a") if q.pay > 0 else Deco.RED); _over(int(q.pay), v, "Загадано %d. " % q.n))
	# --- карты ---
	func _card() -> void:
		var h := Deco.hbox(26); h.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(h); wheel = CardWheel.new(); wheel.custom_minimum_size = Vector2(372, 372); h.add_child(wheel); var q: Dictionary = Save.p.oak.card
		mine = _slot(h, "Ваша карта"); his = _slot(h, "Карта дуба")
		if q.is_empty(): _ask_pull()
		else: mine.c = int(q.c); mine.up = true; _ask_guess()
	func _slot(h: HBoxContainer, s: String) -> Card: var c := Deco.vbox(6); c.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(c); c.add_child(Deco.label(s, 20, Deco.DIM, null, 1)); var cd := Card.new(); cd.custom_minimum_size = Vector2(150, 214); c.add_child(cd); return cd
	func _ask_pull() -> void:
		foot.add_child(_stakes()); var go := Deco.btn("Вытянуть карту с колеса, ставлю %d" % Duplo.stake, _pull, 460, 26); go.disabled = not Duplo.ok(Duplo.stake); foot.add_child(Panels._center(go))
		if Duplo.sly(Duplo.stake): res.text = "Углей в дупле на такую ставку нет: дуб тянет три карты и кладёт самую вредную"; res.add_theme_font_size_override("font_size", 20); res.add_theme_color_override("font_color", Deco.DIM)
	func _pull() -> void:
		if busy: return
		var q := Duplo.pull(Duplo.stake); if q.is_empty(): Sfx.play("deny"); return
		busy = true; _lock(); money(); res.text = ""; mine.up = false; his.up = false; mine.queue_redraw(); his.queue_redraw(); res.text = ""; Duplo.ev("spin"); wheel.stop_at(int(q.c), func() -> void: mine.flip(int(q.c)); busy = false; _ask_guess())
	func _ask_guess() -> void:
		for c in foot.get_children(): c.queue_free()
		var r := Duplo.rank(mine.c); var s: bool = Save.p.oak.card.get("s", false); foot.add_child(Deco.label("Старше %d карт, младше %d, ровня 3. Победа платит ×2.%s" % [(8 - r) * 4, r * 4, " Дуб хитрит." if s else ""], 20, Deco.CREAM, null, 1)); var h := Deco.hbox(16); h.alignment = BoxContainer.ALIGNMENT_CENTER; foot.add_child(h)
		for up: bool in [true, false]: var b := Deco.btn("%s · %d%%" % ["Больше" if up else "Меньше", ceili(100.0 * Duplo.odds((8 - r) * 4 if up else r * 4, s) - 0.4)], func() -> void: _guess(up), 260, 28); b.disabled = r == (8 if up else 0); h.add_child(b)
		if Controls.pad: ui.focus_first(foot)
	func _guess(up: bool) -> void:
		if busy: return
		var v := int(Save.p.oak.card.v); var e0 := int(Save.p.embers); was = int(Save.p.oak.bank); var q := Duplo.guess(up); if q.is_empty(): return
		busy = true; n += 1; _lock(); money(e0); var tw := create_tween(); for i in 3: tw.tween_callback(func() -> void: Sfx.play("tick", -6.0, 0.8 + 0.1 * i)); tw.tween_interval(0.3)
		tw.tween_callback(func() -> void: his.flip(int(q.c))); tw.tween_interval(0.35); tw.tween_callback(func() -> void: _over(int(q.pay), v, "Ровня. " if q.tie else "", q.tie))
	# --- итог ---
	func _lock() -> void:
		for c: Node in [body, foot, tabs[0].get_parent()]: for b: Button in c.find_children("*", "Button", true, false): b.disabled = true
	func _over(pay: int, v: int, pre: String, tie: bool = false) -> void:
		var win := pay > v; money(); var me: Player = Game.world.me if Game.world else null
		if tie: res.text = pre + "Ставка вернулась"; Sfx.play("ui_open"); Duplo.ev("tie")
		elif win: res.text = pre + "Победа! +%d" % (pay - v); Sfx.play("coin", 2.0); Sfx.play("found" if pay < 100 else "firework", -2.0); Duplo.ev("jack" if pay >= 200 else ("empty" if Duplo.game == "card" and was > 0 and int(Save.p.oak.bank) < Duplo.STAKES[0] else "win"), pay - v); face.oak.act("win", 0.0)
		else: res.text = pre + "Мимо. −%d" % v; Sfx.play("creak", 0.0); Duplo.ev("lose"); face.oak.act("lose", 0.0)
		res.add_theme_color_override("font_color", Deco.CREAM if tie else (Color("ffd94a") if win else Color("ff7a5a"))); res.pivot_offset = res.size * 0.5; res.scale = Vector2.ONE * 0.7; create_tween().tween_property(res, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if win: purse.pivot_offset = purse.size * 0.5; purse.scale = Vector2.ONE * 1.35; create_tween().tween_property(purse, "scale", Vector2.ONE, 0.6)
		if me and not tie and randf() < (0.8 if win else 0.4): Game.world.later(4.2, func() -> void: me.talk("tree_win" if win else "tree_lose", 1.0))
		var tw := create_tween(); tw.tween_interval(0.7); tw.tween_callback(func() -> void: busy = false; var s := res.text; var c := res.get_theme_color("font_color"); var a := mine.c if Duplo.game == "card" else 0; var b := his.c if Duplo.game == "card" else 0; var g := big.text if Duplo.game == "num" else ""; build(); res.text = s; res.add_theme_color_override("font_color", c); _keep(a, b, g, c))
	func _keep(a: int, b: int, g: String, col: Color) -> void: # прошлые карты и число остаются на столе до новой ставки
		if Duplo.game == "num": big.text = g; big.add_theme_color_override("font_color", col)
		if Duplo.game == "card": mine.c = a; mine.up = true; his.c = b; his.up = true

## Лицо дуба крупно.
class Face extends SubViewportContainer:
	var oak: Oak
	func _ready() -> void:
		var vp := SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp); var c := Stand.room(vp); oak = Oak.new(); vp.add_child(oak); c.position = Vector3(-0.35, 2.75, -8.6); c.look_at(Vector3(0, 2.2, -1.2)); mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(_dt: float) -> void: var q := get_local_mouse_position() - size * 0.5; oak.look = Vector2(clampf(-q.x / 900.0, -0.5, 0.5), clampf(-q.y / 900.0, -0.35, 0.3))

## Карта нашей колоды: от шестёрки до туза, масти свои.
class Card extends Control:
	var c := 0
	var up := false
	func flip(to: int) -> void:
		c = to; pivot_offset = size * 0.5; Sfx.play("swap", -4.0); var tw := create_tween(); tw.tween_property(self, "scale:x", 0.02, 0.13); tw.tween_callback(func() -> void: up = true; queue_redraw()); tw.tween_property(self, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	func _draw() -> void: Duplo.paint(self, Rect2(Vector2.ZERO, size), c, up)
static func paint(o: CanvasItem, r: Rect2, c: int, up: bool) -> void:
	var b := StyleBoxFlat.new(); var s := r.size.x; b.set_corner_radius_all(int(s * 0.09)); b.bg_color = Color("f2e6cc") if up else Color("7a2a22"); b.border_color = Color("8a6a3a") if up else Deco.GOLD; b.set_border_width_all(maxi(int(s * 0.025), 1)); o.draw_style_box(b, r); var m := r.get_center()
	if not up:
		for i in 3: var k := s * (0.36 - 0.1 * i); o.draw_polyline([m + Vector2(0, -k * 1.4), m + Vector2(k, 0), m + Vector2(0, k * 1.4), m + Vector2(-k, 0), m + Vector2(0, -k * 1.4)], Deco.GOLD if i != 1 else Color("c8502f"), maxf(s * 0.02, 1.0), true)
		return
	var col: Color = SUITS[c / 9]; var t: String = RANKS[c % 9]; var f := Deco.heavy(); var z := int(s * 0.27); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
	o.draw_string(f, r.position + Vector2(s * 0.09, s * 0.29), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col.darkened(0.15)); suit(o, m + Vector2(0, s * 0.06), s * 0.27, c / 9); o.draw_string(f, r.end - Vector2(s * 0.09 + w, s * 0.1), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col.darkened(0.15))
static func suit(o: CanvasItem, p: Vector2, k: float, i: int) -> void:
	var c: Color = SUITS[i]; var P := PackedVector2Array()
	match i:
		0: # жёлудь
			for q in 17: var a := q * PI / 16.0; P.append(p + Vector2(cos(a) * 0.62, sin(a) * (0.98 + 0.25 * sin(a)) - 0.1) * k)
			o.draw_colored_polygon(P, c); var H := PackedVector2Array(); for q in 17: var a := PI + q * PI / 16.0; H.append(p + Vector2(cos(a) * 0.76, sin(a) * 0.62 - 0.1) * k)
			o.draw_colored_polygon(H, c.darkened(0.42)); o.draw_line(p + Vector2(0, -0.68) * k, p + Vector2(0.14, -1.1) * k, c.darkened(0.42), k * 0.16, true)
		1: # лист
			for q in 25: var a := q * TAU / 25.0; var u := absf(sin(a * 0.5)); P.append(p + Vector2(sin(a) * 0.82 * (0.75 + 0.25 * cos(a * 6.0)) , -cos(a) * 1.05 + 0.0 * u) * k)
			o.draw_colored_polygon(P, c); o.draw_line(p + Vector2(0, -0.8) * k, p + Vector2(0, 1.25) * k, c.darkened(0.4), k * 0.09, true)
			for q in 3: for s: float in [-1.0, 1.0]: o.draw_line(p + Vector2(0, 0.55 - 0.45 * q) * k, p + Vector2(s * 0.42, 0.2 - 0.45 * q) * k, c.darkened(0.4), k * 0.06, true)
		2: # уголь-пламя
			for q: Vector2 in [Vector2(0, -1.15), Vector2(0.22, -0.62), Vector2(0.55, -0.42), Vector2(0.78, 0.1), Vector2(0.72, 0.55), Vector2(0.4, 0.92), Vector2(0, 1.02), Vector2(-0.4, 0.92), Vector2(-0.72, 0.55), Vector2(-0.74, 0.05), Vector2(-0.46, -0.3), Vector2(-0.34, -0.06), Vector2(-0.16, -0.5)]: P.append(p + q * k)
			o.draw_colored_polygon(P, c); o.draw_circle(p + Vector2(0, 0.45) * k, k * 0.34, Color("ffb347"), true, -1.0, true)
		_: # звезда
			for q in 16: var a := q * TAU / 16.0 - PI * 0.5; P.append(p + Vector2.from_angle(a) * k * (1.08 if q % 2 == 0 else 0.55))
			o.draw_colored_polygon(P, c); o.draw_circle(p, k * 0.28, Color("f2e6cc"), true, -1.0, true)

## Колесо карт: крутится само, а по просьбе встаёт на вытянутой карте.
class CardWheel extends Control:
	const N := 12
	var a := 0.0
	var v := 0.5
	var cs: Array = []
	var _i := 0
	var _tw: Tween
	func _ready() -> void: cs = range(36); cs.shuffle(); cs = cs.slice(0, N)
	func _process(dt: float) -> void: if _tw == null or not _tw.is_running(): a = fposmod(a + v * dt, TAU); queue_redraw()
	func stop_at(c: int, f: Callable) -> void:
		var k := randi() % N; var o: Array = range(36); o.erase(c); o.shuffle(); cs = o.slice(0, N); cs[k] = c; var to := -k * TAU / N + randf_range(-0.09, 0.09); to = a + fposmod(to - a, TAU) + TAU * 3.0
		_tw = create_tween(); _tw.tween_method(_at, a, to, 2.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); _tw.tween_interval(0.25); _tw.tween_callback(func() -> void: v = 0.0; f.call())
	func _at(x: float) -> void:
		a = x; queue_redraw(); var i := int(x / (TAU / N)); if i != _i: _i = i; Sfx.play("tick", -9.0, 1.15)
	func _draw() -> void:
		var m := size * 0.5; var R := size.x * 0.47; draw_circle(m, R, Color("4c3324"), true, -1.0, true); draw_arc(m, R, 0, TAU, 96, Deco.GOLD, 6.0, true); draw_circle(m, R * 0.36, Color("38251b"), true, -1.0, true); draw_arc(m, R * 0.36, 0, TAU, 64, Color("8a6a3a"), 3.0, true)
		for i in N:
			var q := a + i * TAU / N; var d := Vector2(sin(q), -cos(q)); draw_set_transform(m + d * R * 0.68, q); Duplo.paint(self, Rect2(-27, -39, 54, 78), int(cs[i]), true); draw_set_transform(Vector2.ZERO); var e := q + PI / N; draw_circle(m + Vector2(sin(e), -cos(e)) * R, 6.0, Color("d2442f"), true, -1.0, true)
		Duplo.suit(self, m, R * 0.2, 0); draw_colored_polygon([m + Vector2(-15, -R - 9), m + Vector2(15, -R - 9), m + Vector2(0, -R + 20)], Color("ffd94a"))
