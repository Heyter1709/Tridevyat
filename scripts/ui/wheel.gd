class_name Wheel
extends Control
## Колесо эмоций: держать кнопку, повести мышью или стиком к нужной доле, отпустить.
const SET := [["em_cheer", "Ура!", "it_sun"], ["em_dance", "Пляска", "it_lapti"], ["em_come", "Ко мне!", "it_horn"], ["em_thanks", "Спасибо", "it_loaf"], ["em_bow", "Поклон", "it_cap"], ["em_help", "На помощь!", "it_bell"], ["em_laugh", "Хохот", "it_matryoshka"], ["em_angry", "Ух я вас!", "it_mitten"]]
const R0 := 74.0
const R1 := 206.0
var on := false
var v := Vector2.ZERO
var sel := -1
var a := 0.0
var _was := false
var F: Font
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; F = Deco.bold(); visible = false
func push(d: Vector2) -> void: v = (v + d * 0.8).limit_length(130.0)
func _process(dt: float) -> void:
	var w := Game.world; var can: bool = w != null and w.me != null and not w.me.dead and Game.state in ["hub", "stage"] and not Game.ui.blocking()
	var hold := Input.is_action_pressed("emote")
	if not on and can and hold and not _was: on = true; v = Vector2.ZERO; sel = -1
	_was = hold
	if on:
		var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); if j.length() > 0.4: v = j * 130.0
		if v.length() > 34.0: sel = posmod(roundi((v.angle() + PI * 0.5) / (TAU / SET.size())), SET.size())
		if not can: on = false
		elif not hold:
			on = false
			if sel >= 0: w.me.start_emote(SET[sel][0])
	a = move_toward(a, 1.0 if on else 0.0, dt * 7.0); visible = a > 0.01
	if visible: queue_redraw()
func _draw() -> void:
	var c := size * 0.5; var n := SET.size(); var st := TAU / n; var k := smoothstep(0.0, 1.0, a); var z := lerpf(0.86, 1.0, k)
	for i in n:
		var m := i * st - PI * 0.5; var hot := i == sel; var pts := PackedVector2Array(); var r1 := (R1 + (12.0 if hot else 0.0)) * z; var r0 := R0 * z; var g := 0.022
		for q in 13: pts.append(c + Vector2.from_angle(m - st * 0.5 + g + (st - g * 2.0) * q / 12.0) * r1)
		for q in 13: pts.append(c + Vector2.from_angle(m + st * 0.5 - g * 2.4 - (st - g * 4.8) * q / 12.0) * r0)
		draw_colored_polygon(pts, Color(0.62, 0.2, 0.12, 0.92 * k) if hot else Color(0.05, 0.07, 0.13, 0.84 * k)); pts.append(pts[0]); draw_polyline(pts, Color(1.0, 0.85, 0.55, (0.95 if hot else 0.4) * k), 2.4 if hot else 1.4, true)
		var p := c + Vector2.from_angle(m) * (r0 + r1) * 0.5; var s := 62.0 if hot else 52.0; draw_texture_rect(Deco.icon(SET[i][2]), Rect2(p - Vector2(s, s) * 0.5 - Vector2(0, 13), Vector2(s, s)), false, Color(1, 1, 1, k))
		var fs := 18; var tw := F.get_string_size(SET[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; draw_string_outline(F, p + Vector2(-tw * 0.5, 34), SET[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.02, 0.03, 0.06, 0.8 * k)); draw_string(F, p + Vector2(-tw * 0.5, 34), SET[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.95, 0.82, k))
	draw_circle(c, 5.0, Color(1, 0.9, 0.7, 0.8 * k)); if v.length() > 8.0: draw_line(c, c + v.limit_length(R0 - 14.0), Color(1, 0.85, 0.55, 0.7 * k), 3.0, true)
