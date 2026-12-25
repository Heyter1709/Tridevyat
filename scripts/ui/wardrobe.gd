class_name Wardrobe
extends RefCounted
## Сундук со скинами и ларцы: примерка, пошив за лоскуты, открытие.
const TABS := ["h", "g", "s", "p"]
static var tab := "h"
static var gun := ""
static var _from_fox := false
static func _where(k: String) -> String: return String(Save.p.cls) if k == "h" else (gun if k == "g" else "")
static func _border(col: Color, w: int, bg: Color) -> StyleBoxFlat: var b := StyleBoxFlat.new(); b.bg_color = bg; b.set_corner_radius_all(8); b.set_border_width_all(w); b.border_color = col; return b
## Плитка скина: картинка, имя, цвет редкости.
static func tile(id: String, sz: Vector2, on: bool = false, dim: bool = false, foot: String = "") -> Button:
	var b := Button.new(); b.custom_minimum_size = sz; var c: Color = Data.RARITY_COL[Skins.rar(id)]; var bg := Color("141a2b").lerp(c, 0.16)
	for s: String in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(s, _border(Deco.GOLD if on else (c if s != "normal" else c.darkened(0.25)), 4 if on else (3 if s != "normal" else 2), bg.lightened(0.08) if s == "hover" else bg))
	b.mouse_entered.connect(func() -> void: Sfx.play("ui_hover", -18.0)); var t := TextureRect.new(); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.offset_bottom = -34; t.offset_top = 4; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t); Thumbs.put(t, id); if dim: t.modulate = Color(0.42, 0.42, 0.5)
	var l := Deco.label(Skins.title(id), 16, c.lightened(0.25) if not dim else Deco.DIM, Deco.bold(), 1); l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); l.offset_top = -32; l.offset_bottom = -6; l.clip_text = true; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l)
	if foot != "": var q := Deco.label(foot, 16, Deco.GOLD, Deco.bold(), 2); q.set_anchors_preset(Control.PRESET_TOP_WIDE); q.offset_right = -8; q.offset_top = 4; q.mouse_filter = Control.MOUSE_FILTER_IGNORE; q.add_theme_constant_override("outline_size", 6); q.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07, 0.9)); b.add_child(q)
	return b

# ---------- Примерочная ----------
static func open(ui: Ui, t: String = "", sel: String = "") -> void:
	if t != "": tab = t
	if gun == "" or gun not in Save.p.weapons: gun = Save.cls_weapon(Save.p.cls)
	var k := tab; var wh := _where(k); var cur := Skins.worn(k, wh); if sel == "": sel = cur
	var f := Panels._frame("Скины", 1400); var v: VBoxContainer = f[1]; var top := Deco.hbox(10); top.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(top)
	for q: String in TABS:
		var all := Skins.all().filter(func(id: String) -> bool: return id[0] == q); var b := Deco.btn("%s · %d из %d" % [Skins.KIND[q], Skins.owned(q).size(), all.size()], func() -> void: open(ui, q), 250); b.disabled = q == k; top.add_child(b)
	var nc := Skins.cases(0) + Skins.cases(1) + Skins.cases(2); top.add_child(Deco.gap(14)); var cb := Deco.btn("Ларцы" + (" · %d" % nc if nc > 0 else ""), func() -> void: cases(ui), 190); cb.add_theme_color_override("font_color", Deco.GOLD); top.add_child(cb)
	var h := Deco.hbox(22); v.add_child(h); var left := Deco.vbox(6); left.custom_minimum_size.x = 400; h.add_child(left); var st := Stand.make(Vector2(400, 400)); left.add_child(st); st.show_it(k, sel, wh)
	var nm := {"h": Data.CLASSES[Save.p.cls].name, "g": Data.WEAPONS[gun].name, "s": "Летучая ступа", "p": "Никого рядом"}[k] as String
	left.add_child(Deco.label(Skins.title(sel) if sel != "" else "Без скина", 32, Data.RARITY_COL[Skins.rar(sel)] if sel != "" else Deco.CREAM, Deco.title(), 1)); left.add_child(Deco.label("%s · %s" % [Data.RARITY[Skins.rar(sel)], Skins.KIND[k].to_lower()] if sel != "" else nm, 19, Deco.DIM, null, 1)); var bt := Deco.vbox(6); left.add_child(bt)
	if sel != "" and not Skins.own(sel):
		var c: int = Skins.SEW[Skins.rar(sel)]; var b := Deco.btn("Сшить · %d лоскутов" % c, func() -> void:
			if Skins.sew(sel): Sfx.play("boon"); _wear(k, wh, sel); open(ui, "", sel)
			else: Sfx.play("deny"), 400); b.disabled = int(Save.p.shreds) < c; bt.add_child(b)
	elif sel != "":
		var on := sel == cur; bt.add_child(Deco.btn("Снять" if on else "Надеть", func() -> void: _wear(k, wh, "" if on else sel); Sfx.play("swap"); open(ui, "", "" if on else sel), 400))
		if k in ["h", "g"]: bt.add_child(Deco.btn("Надеть всем героям" if k == "h" else "На всё оружие", func() -> void:
			for q: String in (Data.CLASSES if k == "h" else Data.WEAPONS): Skins.wear(k, q, sel)
			Panels._renew(); Sfx.play("swap"); open(ui, "", sel), 400, 19))
	left.add_child(Deco.label("Лоскутов: %d" % int(Save.p.shreds), 22, Color("8fe0ff"), Deco.bold(), 1))
	var rt := Deco.vbox(8); h.add_child(rt)
	if k == "g":
		var gs := Deco.hbox(4); for w: String in Data.WEAPONS:
			if w not in Save.p.weapons: continue
			var b := Button.new(); b.custom_minimum_size = Vector2(76, 56); b.icon = Deco.icon(Data.WEAPONS[w].model); b.expand_icon = true; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.tooltip_text = Data.WEAPONS[w].name; b.pressed.connect(func() -> void: gun = w; Sfx.play("ui_click", -6.0); open(ui))
			for s: String in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(s, _border(Deco.GOLD if w == gun else Color("3a4258"), 3 if w == gun else 1, Color("141a2b")))
			gs.add_child(b)
		var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(960, 72); sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.add_child(gs); rt.add_child(sc)
	var g := GridContainer.new(); g.columns = 6; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); var fresh: Array = Save.p.fresh; var ids := Skins.all().filter(func(id: String) -> bool: return id[0] == k); ids.sort_custom(func(a: String, b: String) -> bool: return (Skins.own(a) and not Skins.own(b)) if Skins.own(a) != Skins.own(b) else (Skins.rar(a) > Skins.rar(b) if Skins.rar(a) != Skins.rar(b) else a < b))
	for id: String in ids:
		var own := Skins.own(id); var b := tile(id, Vector2(150, 150), id == sel, not own, "надет" if id == cur else ("новый" if id in fresh else "")); b.pressed.connect(func() -> void:
			Sfx.play("ui_click", -6.0)
			if own and id != cur: _wear(k, wh, id)
			open(ui, "", id)); g.add_child(b)
	var dirty := fresh.size(); Save.p.fresh = fresh.filter(func(id: String) -> bool: return id[0] != k); if dirty != (Save.p.fresh as Array).size(): Save.save()
	rt.add_child(Panels._scroll(960, 470 if k != "g" else 392, g)); rt.add_child(Deco.label("Скины не дают силы. Тёмные ещё не добыты: их можно найти в ларцах или сшить из лоскутов.", 17, Deco.DIM)); v.add_child(Panels._center(Deco.btn("Закрыть", func() -> void: _leave(ui), 180))); ui.open(f[0], "skins")
static func _leave(ui: Ui) -> void:
	if _from_fox and Game.state == "hub": _from_fox = false; Panels.fox(ui)
	else: ui.close()
static func _wear(k: String, wh: String, id: String) -> void: Skins.wear(k, wh, id); Panels._renew()

# ---------- Ларцы ----------
static func cases(ui: Ui) -> void:
	Thumbs.warm(); var f := Panels._frame("Ларцы", 1180); var v: VBoxContainer = f[1]; v.add_child(Deco.label("Угли: %d     Лоскуты: %d" % [int(Save.p.embers), int(Save.p.shreds)], 25, Color("ff9a4a"), Deco.heavy(), 1)); var row := Deco.hbox(18); row.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(row)
	for i in 3:
		var c: Dictionary = Skins.CASES[i]; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _border((c.col as Color).darkened(0.15), 2, Color("121829"))); p.custom_minimum_size = Vector2(376, 0); row.add_child(p); var m := MarginContainer.new(); for s: String in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + s, 16)
		p.add_child(m); var q := Deco.vbox(5); m.add_child(q); q.add_child(_box3d(c, Vector2(340, 190))); q.add_child(Deco.label(c.name, 28, c.col, Deco.title(), 1)); q.add_child(Deco.label("У вас: %d" % Skins.cases(i), 21, Deco.CREAM, Deco.bold(), 1))
		var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 40); g.add_theme_constant_override("v_separation", 0); q.add_child(Panels._center(g))
		for r in 5: if float(c.odds[r]) > 0.0: g.add_child(Deco.label(Data.RARITY[r], 18, Data.RARITY_COL[r], Deco.bold())); g.add_child(Deco.label(("%.1f%%" % float(c.odds[r])).replace(".", ",").replace(",0%", "%"), 18, Deco.CREAM, null, 2))
		q.add_child(Deco.wrap(c.from, 16, Deco.DIM, 340, 1)); var e := Control.new(); e.size_flags_vertical = Control.SIZE_EXPAND_FILL; q.add_child(e)
		var o := Deco.btn("Открыть", func() -> void: spin(ui, i), 340, 24); o.disabled = Skins.cases(i) <= 0; q.add_child(o); var b := Deco.btn("Взять за %d углей" % int(c.cost), func() -> void:
			if Save.spend(int(c.cost)): Skins.give_case(i); Sfx.play("buy"); cases(ui)
			else: Sfx.play("deny"), 340, 19); b.disabled = int(Save.p.embers) < int(c.cost); q.add_child(b)
	var pt: Array = Save.p.pity; v.add_child(Deco.label("Дивное или лучше точно выпадет не позже чем через %d, сказочное через %d. Повтор распускается на лоскуты." % [Skins.PITY[0] - int(pt[0]), Skins.PITY[1] - int(pt[1])], 18, Deco.DIM, null, 1)); v.add_child(Deco.label("Ларцы не продаются за настоящие деньги, только за угли из походов.", 17, Deco.DIM, null, 1))
	var hb := Deco.hbox(12); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb); hb.add_child(Deco.btn("К скинам", func() -> void: open(ui), 200)); hb.add_child(Deco.btn("Закрыть", func() -> void: _leave(ui), 180)); ui.open(f[0], "skins")
static func _box3d(c: Dictionary, sz: Vector2) -> Stand:
	var s := Stand.make(sz); s.mouse_filter = Control.MOUSE_FILTER_IGNORE; s.ready.connect(func() -> void: var n := Models.inst(c.model); Skins.dress(n, {"Берёзовый ларец": "g_beresta", "Расписной ларец": "g_gzhel", "Княжий ларец": "g_hohloma"}[c.name]); Stand.frame(s.cam, s.pivot, n, "s", sz.x / sz.y); s.pivot.rotation.y = 0.4); return s

## Лента ларца: бежит, замедляется и встаёт на том, что уже выпало.
const TW := 158.0
static func spin(ui: Ui, i: int) -> void:
	var res := Skins.open(i); if res.is_empty(): Sfx.play("deny"); return
	var win: String = res[0]; var f := Panels._frame(Skins.CASES[i].name, 1180); var v: VBoxContainer = f[1]; var clip := Control.new(); clip.custom_minimum_size = Vector2(1180, 176); clip.clip_contents = true; v.add_child(clip); var row := Control.new(); clip.add_child(row); var r := RandomNumberGenerator.new(); r.randomize(); var N := 46; var at := 40
	for k in N: var id := win if k == at else Skins.pick(Skins.roll_rar(i, r), r); var b := tile(id, Vector2(150, 168)); b.disabled = true; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.position = Vector2(k * TW, 4); b.size = Vector2(150, 168); row.add_child(b)
	var mark := ColorRect.new(); mark.color = Deco.GOLD; mark.position = Vector2(588, 0); mark.size = Vector2(4, 176); clip.add_child(mark); for x: float in [0.0, 1.0]: var g := TextureRect.new(); var gr := Gradient.new(); gr.set_color(0, Color(0.05, 0.07, 0.12, 1.0 - x)); gr.set_color(1, Color(0.05, 0.07, 0.12, x)); var gt := GradientTexture2D.new(); gt.gradient = gr; g.texture = gt; g.position = Vector2(x * 1000.0, 0); g.size = Vector2(180, 176); g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; clip.add_child(g)
	var foot := Deco.vbox(10); foot.custom_minimum_size = Vector2(1180, 420); foot.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(foot); foot.add_child(Deco.label("Щёлкните, чтобы не ждать", 19, Deco.DIM, null, 1)); ui.open(f[0], "spin"); Sfx.play("chest", 2.0)
	var stop := -(at * TW + 75.0 - 590.0) + r.randf_range(-58.0, 58.0); var last := [0]; var t := clip.create_tween(); var done := [false]
	var step := func(x: float) -> void: row.position.x = x; var n := int((590.0 - x) / TW); if n != last[0]: last[0] = n; Sfx.play("tick", -8.0, 1.0 + 0.012 * n)
	var fin := func() -> void:
		if done[0]: return
		done[0] = true; row.position.x = stop; _reveal(ui, i, res, foot)
	t.tween_method(step, 0.0, stop, 5.4).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT); t.tween_callback(fin)
	ui.win.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and not done[0]: t.kill(); fin.call()); (f[0] as Control).gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and not done[0]: t.kill(); fin.call())
static func _reveal(ui: Ui, i: int, res: Array, foot: VBoxContainer) -> void:
	var id: String = res[0]; var r := Skins.rar(id); var c: Color = Data.RARITY_COL[r]; for x in foot.get_children(): x.queue_free()
	Sfx.play(["item0", "item1", "item2", "item3", "win"][r], 0.0); if r >= 3: Sfx.play("firework", -4.0)
	var k := Skins.kind(id); var h := Deco.hbox(30); h.alignment = BoxContainer.ALIGNMENT_CENTER; foot.add_child(h); var st := Stand.make(Vector2(420, 350)); st.spin = 1.1; h.add_child(st); st.show_it(k, id, String(Save.p.cls) if k == "h" else (Save.cls_weapon(Save.p.cls) if k == "g" else "")); st.pivot_offset = Vector2(210, 175); st.scale = Vector2.ONE * 0.3; st.create_tween().tween_property(st, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var q := Deco.vbox(8); q.alignment = BoxContainer.ALIGNMENT_CENTER; q.custom_minimum_size.x = 480; h.add_child(q); q.add_child(Deco.label(Data.RARITY[r], 26, c, Deco.heavy(), 1)); q.add_child(Deco.label(Skins.title(id), 48, c.lightened(0.3), Deco.title(), 1)); q.add_child(Deco.label(Skins.KIND[k], 21, Deco.DIM, null, 1))
	if res[1]: q.add_child(Deco.label("Такой уже есть: +%d лоскутов" % int(res[2]), 23, Color("8fe0ff"), Deco.bold(), 1))
	else: q.add_child(Panels._center(Deco.btn("Надеть", func() -> void: _wear(k, _where(k) if k != "g" else Save.cls_weapon(Save.p.cls), id); Sfx.play("swap"); open(ui, k, id), 300, 24)))
	var n := Skins.cases(i); if n > 0: q.add_child(Panels._center(Deco.btn("Открыть ещё · %d" % n, func() -> void: spin(ui, i), 300)))
	q.add_child(Panels._center(Deco.btn("К ларцам", func() -> void: cases(ui), 300)))
	var fl := ColorRect.new(); fl.color = Color(c, 0.45); fl.set_anchors_preset(Control.PRESET_FULL_RECT); fl.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.win.add_child(fl); var tw := fl.create_tween(); tw.tween_property(fl, "color:a", 0.0, 0.7); tw.tween_callback(fl.queue_free)
