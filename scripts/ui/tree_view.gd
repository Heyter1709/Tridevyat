class_name TreeView
extends Control
## Древо рода: ветви, узлы и подсказка. Узел открывается, если открыт его корень.
signal changed
const K := Vector2(92, 58)
var tip: Label
var hov := ""
const ICON := {"root": "doll", "s1": "whetstone", "s2": "axe", "s3": "pouch", "s4": "eagle", "s5": "fang", "s6": "nail", "s7": "tooth", "s8": "sun",
	"h1": "belt", "h2": "loaf", "h3": "chainmail", "h4": "onion", "h5": "mirror", "h6": "matryoshka", "h7": "phoenix", "h8": "livingwater",
	"m1": "book", "m2": "hourglass", "m3": "toadstool", "m4": "ring", "m5": "wolfpaw", "m6": "flint", "m7": "echo", "m8": "perun",
	"l1": "goosefat", "l2": "bell", "l3": "abacus", "l4": "horseshoe", "l5": "honey", "l6": "spoon", "l7": "rooster_i", "l8": "thread",
	"c1": "lapti", "c2": "boots", "c3": "carpet", "c4": "owl", "c5": "wisp", "c6": "firebird"}
var ico := {}
func _ready() -> void:
	for id: String in ICON: ico[id] = load("res://assets/icons/it_%s.png" % ICON[id])
	custom_minimum_size = Vector2(1080, 610); tip = Deco.wrap("", 21, Deco.CREAM, 1040, 1); tip.position = Vector2(20, 560); tip.size.x = 1040; add_child(tip); _say("root")
	for id: String in Data.TREE:
		var n: Dictionary = Data.TREE[id]; var b := Button.new(); var big: bool = float(n.cost) >= 300 or id == "root"; var s := 58.0 if big else 46.0; b.size = Vector2(s, s); b.position = _pos(id) - b.size * 0.5; b.tooltip_text = ""; for q: String in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(q, StyleBoxEmpty.new())
		b.mouse_entered.connect(func() -> void: _say(id)); b.focus_entered.connect(func() -> void: _say(id)); b.pressed.connect(func() -> void: _buy(id)); add_child(b)
func _pos(id: String) -> Vector2: return Vector2(540, 276) + (Data.TREE[id].pos as Vector2) * K
func _can(id: String) -> bool: return not Save.has_node_t(id) and Save.has_node_t(Data.TREE[id].need)
func _text(id: String) -> String:
	var n: Dictionary = Data.TREE[id]
	if n.has("text"): return n.text
	var d := Data.describe(n.mods); return d.substr(0, 1).to_upper() + d.substr(1) + "."
func _say(id: String) -> void:
	hov = id; var n: Dictionary = Data.TREE[id]; tip.text = "%s. %s%s" % [n.name, _text(id), "" if Save.has_node_t(id) else ("  Цена: %d углей." % n.cost + ("" if _can(id) else " Сначала откройте «%s»." % Data.TREE[n.need].name))]; queue_redraw()
func _buy(id: String) -> void:
	if _can(id) and Save.spend(int(Data.TREE[id].cost)): Save.p.tree.append(id); Sfx.play("boon"); changed.emit()
	else: Sfx.play("deny", -6.0)
func _draw() -> void:
	for q: Array in [["Сила", Vector2(196, 34), Color("ff6a4a")], ["Заговоры", Vector2(694, 34), Color("a58bff")], ["Жизнь", Vector2(40, 536), Color("6fce5a")], ["Удача", Vector2(824, 536), Color("ffc53d")]]: draw_string(Deco.title(), q[1], q[0], HORIZONTAL_ALIGNMENT_LEFT if q[1].x < 500 else HORIZONTAL_ALIGNMENT_RIGHT, 216, 30, Color(q[2], 0.75))
	for id: String in Data.TREE:
		var n: Dictionary = Data.TREE[id]; if n.need == "": continue
		var a := _pos(n.need); var b := _pos(id); var on := Save.has_node_t(id); var c := Color("e8a040") if on else (Color("8a6a3c") if _can(id) else Color("3a3a48")); var p := PackedVector2Array(); var m := (b - a).orthogonal() * 0.12
		for i in 13: var u := i / 12.0; p.append(a.lerp(b, u) + m * sin(u * PI))
		draw_polyline(p, Color(0.02, 0.03, 0.05), 11.0 if on else 8.0, true); draw_polyline(p, c, 6.0 if on else 3.5, true)
	for id: String in Data.TREE:
		var n: Dictionary = Data.TREE[id]; var p := _pos(id); var r := 31.0 if float(n.cost) >= 300 or id == "root" else 24.0; var on := Save.has_node_t(id); var can := _can(id); var ok: bool = int(Save.p.embers) >= int(n.cost); var col: Color = {"s": Color("ff6a4a"), "h": Color("6fce5a"), "m": Color("a58bff"), "l": Color("ffc53d"), "c": Color("6fd8e8"), "r": Color("ffb050")}[id[0]]
		_rh(p, r + 4.0, Color(0.02, 0.03, 0.05)); _rh(p, r, col if on else (col.darkened(0.55) if can else Color("2a2d3a"))); _rh(p, r - 5.0, col.darkened(0.35) if on else Color("141826")); var g := r * 1.36; draw_texture_rect(ico[id], Rect2(p - Vector2(g, g) * 0.5, Vector2(g, g)), false, Color.WHITE if on else (Color(0.8, 0.8, 0.85, 0.95) if can else Color(0.42, 0.46, 0.6, 0.55)))
		if can: draw_string_outline(Deco.heavy(), p + Vector2(-30, r + 11), str(n.cost), HORIZONTAL_ALIGNMENT_CENTER, 60, 18, 7, Color(0.02, 0.03, 0.05)); draw_string(Deco.heavy(), p + Vector2(-30, r + 11), str(n.cost), HORIZONTAL_ALIGNMENT_CENTER, 60, 18, Color("ffd98a") if ok else Color("9a8a76"))
		if id == hov: var q := PackedVector2Array([p + Vector2(0, -r - 7), p + Vector2(r + 7, 0), p + Vector2(0, r + 7), p + Vector2(-r - 7, 0), p + Vector2(0, -r - 7)]); draw_polyline(q, Color("fff0c8"), 2.5, true)
func _rh(p: Vector2, r: float, c: Color) -> void: draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), c)
