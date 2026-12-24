class_name Deco
extends RefCounted
## Вид интерфейса: шрифты, рамки, кнопки, подписи.
const GOLD := Color("e8b25a")
const RED := Color("d2442f")
const CREAM := Color("f4e8cf")
const DIM := Color("b3a88f")
const INK := Color("0c101b")
static var _f := {}
static var _t := {}
static var _th: Theme

static func title() -> Font: return _font("RuslanDisplay-Regular")
static func text() -> Font: return _font("AlegreyaSans-Medium")
static func bold() -> Font: return _font("AlegreyaSans-Bold")
static func heavy() -> Font: return _font("AlegreyaSans-ExtraBold")
static func _font(n: String) -> Font:
	if not _f.has(n): _f[n] = load("res://assets/fonts/%s.ttf" % n)
	return _f[n]
static func tex(n: String) -> Texture2D:
	if not _t.has(n): var p := "res://assets/ui/%s.png" % n; _t[n] = load(p) if ResourceLoader.exists(p) else null
	return _t[n]
static func icon(n: String) -> Texture2D:
	var k := "i/" + n
	if not _t.has(k): var p := "res://assets/icons/%s.png" % n; _t[k] = load(p) if ResourceLoader.exists(p) else null
	return _t[k]

static func box(n: String, m: float, pad: Vector4 = Vector4(18, 12, 18, 12), mod: Color = Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new(); s.texture = tex(n); s.set_texture_margin_all(m); s.content_margin_left = pad.x; s.content_margin_top = pad.y; s.content_margin_right = pad.z; s.content_margin_bottom = pad.w; s.modulate_color = mod; return s

static func theme() -> Theme:
	if _th: return _th
	var t := Theme.new(); _th = t; t.default_font = text(); t.default_font_size = 21
	for q: Array in [["normal", "btn"], ["hover", "btn_h"], ["pressed", "btn_p"], ["disabled", "btn_d"], ["focus", "btn_h"]]:
		for c: String in ["Button", "OptionButton"]: t.set_stylebox(q[0], c, box(q[1], 14, Vector4(22, 9, 22, 11)))
	for c: String in ["Button", "OptionButton"]:
		t.set_font("font", c, bold()); t.set_font_size("font_size", c, 22); t.set_color("font_color", c, CREAM); t.set_color("font_hover_color", c, Color("fff3d6")); t.set_color("font_focus_color", c, Color("fff3d6")); t.set_color("font_pressed_color", c, GOLD); t.set_color("font_disabled_color", c, Color("77705f"))
	t.set_stylebox("panel", "PanelContainer", box("panel", 44, Vector4(34, 28, 34, 28))); t.set_color("font_color", "Label", CREAM)
	t.set_stylebox("normal", "LineEdit", box("field", 14, Vector4(16, 8, 16, 10))); t.set_stylebox("focus", "LineEdit", box("field", 14, Vector4(16, 8, 16, 10), Color(1.5, 1.35, 1.1))); t.set_color("font_color", "LineEdit", CREAM); t.set_color("caret_color", "LineEdit", GOLD); t.set_color("font_placeholder_color", "LineEdit", Color("6f6858")); t.set_font_size("font_size", "LineEdit", 22)
	var g := StyleBoxFlat.new(); g.bg_color = Color("0a0e18"); g.set_corner_radius_all(4); g.content_margin_top = 5; g.content_margin_bottom = 5; g.border_color = Color("5a4c34"); g.set_border_width_all(1); t.set_stylebox("slider", "HSlider", g); var ga := g.duplicate(); ga.bg_color = Color("a8422e"); t.set_stylebox("grabber_area", "HSlider", ga); var gh := ga.duplicate(); gh.bg_color = Color("d2542f"); t.set_stylebox("grabber_area_highlight", "HSlider", gh)
	for n: String in ["grabber", "grabber_highlight"]: t.set_icon(n, "HSlider", _knob(GOLD if n == "grabber" else Color("fff0c8")))
	t.set_icon("checked", "CheckButton", _switch(true)); t.set_icon("unchecked", "CheckButton", _switch(false)); for s: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]: t.set_stylebox(s, "CheckButton", StyleBoxEmpty.new())
	t.set_color("font_color", "CheckButton", CREAM); t.set_color("font_hover_color", "CheckButton", GOLD); t.set_color("font_focus_color", "CheckButton", GOLD); t.set_color("font_pressed_color", "CheckButton", CREAM)
	var sb := StyleBoxFlat.new(); sb.bg_color = Color("6a5636"); sb.set_corner_radius_all(4); t.set_stylebox("grabber", "VScrollBar", sb); t.set_stylebox("grabber_highlight", "VScrollBar", sb); t.set_stylebox("grabber_pressed", "VScrollBar", sb); var sc := StyleBoxFlat.new(); sc.bg_color = Color(0, 0, 0, 0.3); sc.set_corner_radius_all(4); sc.content_margin_left = 4; sc.content_margin_right = 4; t.set_stylebox("scroll", "VScrollBar", sc)
	t.set_stylebox("panel", "PopupMenu", box("card", 12, Vector4(12, 10, 12, 10))); t.set_font_size("font_size", "PopupMenu", 20); t.set_stylebox("panel", "TooltipPanel", box("card", 12, Vector4(14, 8, 14, 10))); t.set_font_size("font_size", "TooltipLabel", 19)
	return t
static func _knob(c: Color) -> Texture2D:
	var im := Image.create(22, 22, false, Image.FORMAT_RGBA8)
	for y in 22: for x in 22: var d := absf(x - 10.5) + absf(y - 10.5); im.set_pixel(x, y, Color(c, clampf(10.5 - d, 0, 1)) if d > 6.0 else Color(RED, 1) if d < 4.0 else Color(INK, 1))
	return ImageTexture.create_from_image(im)
static func _switch(on: bool) -> Texture2D:
	var im := Image.create(48, 24, false, Image.FORMAT_RGBA8); var bg := Color("a8422e") if on else Color("2a2f3d"); var cx := 35.5 if on else 11.5
	for y in 24: for x in 48:
		var q := Vector2(clampf(x, 11.5, 35.5) - x, 11.5 - y).length(); var c := Color(bg, clampf(11.5 - q, 0, 1)); var d := absf(x - cx) + absf(y - 11.5); if d < 9.0: c = GOLD if on else DIM
		im.set_pixel(x, y, c)
	return ImageTexture.create_from_image(im)

static func label(s: String, size: int = 21, col: Color = CREAM, f: Font = null, align: int = 0) -> Label:
	var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col); l.horizontal_alignment = align as HorizontalAlignment
	if f: l.add_theme_font_override("font", f)
	return l
static func wrap(s: String, size: int, col: Color, w: float, align: int = 0) -> Label:
	var l := label(s, size, col, null, align); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = w; return l
static func btn(s: String, f: Callable, w: float = 0.0, size: int = 22) -> Button:
	var b := Button.new(); b.text = s; b.custom_minimum_size = Vector2(w, 0); b.add_theme_font_size_override("font_size", size); b.pressed.connect(func() -> void: Sfx.play("ui_click", -6.0); f.call()); b.mouse_entered.connect(func() -> void: if not b.disabled: Sfx.play("ui_hover", -16.0)); b.focus_entered.connect(func() -> void: if Controls.pad: Sfx.play("ui_hover", -16.0)); return b
static func vbox(gap: int = 10) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", gap); return v
static func hbox(gap: int = 10) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", gap); return v
static func pic(n: String, s: float) -> TextureRect:
	var t := TextureRect.new(); t.texture = icon(n); t.custom_minimum_size = Vector2(s, s); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t
static func strip(w: float = 0.0, gold: bool = false) -> TextureRect:
	var t := TextureRect.new(); t.texture = tex("stitch_g" if gold else "stitch"); t.stretch_mode = TextureRect.STRETCH_TILE; t.custom_minimum_size = Vector2(w, 40 if gold else 50); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t
static func gap(h: float) -> Control: var c := Control.new(); c.custom_minimum_size = Vector2(h, h); return c
