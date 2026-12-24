class_name TreeView
extends Control
## Древо героя на весь стол: тянется мышью, колесо приближает. Левая кнопка вкладывает очко, правая возвращает.
signal changed
signal told(id: String)
var cls := "smith"
var sel := "root":
	set(x): sel = x; told.emit(x)
var hov := ""
var zoom := 0.58
var off := Vector2.ZERO
var tip: RichTextLabel
var _drag := false
var _moved := 0.0
var _t := 0.0
var _fl := {}
static var mem := {}           ## где остановились: окно пересобирается после каждой правки
func _ready() -> void:
	clip_contents = true; focus_mode = Control.FOCUS_ALL; mouse_default_cursor_shape = Control.CURSOR_ARROW; if mem.has(cls): zoom = mem[cls][0]; off = mem[cls][1]; sel = mem[cls][2]
	grab_focus.call_deferred()
func _process(dt: float) -> void: _t += dt; queue_redraw()
func keep() -> void: mem[cls] = [zoom, off, sel]
func _at(p: Vector2) -> Vector2: return size * 0.5 + off + p * zoom
func _r(n: Dictionary) -> float: return {"s": 23.0, "n": 33.0, "t": 30.0, "a": 40.0, "k": 46.0, "root": 48.0}[n.kind]
func _pick(m: Vector2) -> String:
	var N := Drevo.nodes(cls)
	for id: String in N: if _at(N[id].p).distance_to(m) < _r(N[id]) * maxf(zoom, 0.55) + 4.0: return id
	return ""
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if _drag: off += e.relative; _moved += e.relative.length(); _limit()
		else: var h := _pick(e.position); if h != hov: hov = h; if h != "": sel = h; Sfx.play("ui_hover", -18.0)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hov != "" else Control.CURSOR_DRAG if _drag else Control.CURSOR_ARROW
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: _drag = true; _moved = 0.0
			else: _drag = false; if _moved < 6.0: var h := _pick(e.position); if h != "": sel = h; put(h)
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed: var h := _pick(e.position); if h != "": sel = h; take(h)
		elif e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and e.pressed: var z := clampf(zoom * (1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.893), 0.44, 1.35); var c: Vector2 = e.position - size * 0.5 - off; off -= c * (z / zoom - 1.0); zoom = z; _limit()
		accept_event()
	elif e.is_action_pressed("ui_accept"): put(sel); accept_event()
	elif e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_X: take(sel); accept_event()
	else:
		for q: Array in [["ui_left", Vector2.LEFT], ["ui_right", Vector2.RIGHT], ["ui_up", Vector2.UP], ["ui_down", Vector2.DOWN]]: if e.is_action_pressed(q[0], true): _go(q[1]); accept_event()
func _limit() -> void: var m := 820.0 * zoom; off = off.clamp(Vector2(-m, -m), Vector2(m, m))
## Стрелками и крестовиной: к ближайшему узлу в эту сторону.
func _go(d: Vector2) -> void:
	var N := Drevo.nodes(cls); var o: Vector2 = N[sel].p; var best := ""; var bd := 1e9
	for id: String in N:
		var v: Vector2 = (N[id].p as Vector2) - o; if id == sel or v.normalized().dot(d) < 0.5: continue
		var s := v.length() * (2.0 - v.normalized().dot(d)); if s < bd: bd = s; best = id
	if best != "": sel = best; Sfx.play("ui_hover", -16.0); var p := _at(N[sel].p); var m := size * 0.36; var c := size * 0.5; off -= Vector2(maxf(absf(p.x - c.x) - m.x, 0.0) * signf(p.x - c.x), maxf(absf(p.y - c.y) - m.y, 0.0) * signf(p.y - c.y))
func put(id: String) -> void:
	if Drevo.rank(cls, id) > 0 and (id == "root" or Drevo.nodes(cls)[id].abil != ""): # выбор умения
		if id == "root" and Drevo.active(cls) == "": return
		Drevo.wield(cls, id); Sfx.play("swap", -2.0); _fl[id] = _t; keep(); changed.emit()
	elif Drevo.add(cls, id): Sfx.play("boon", -4.0); _fl[id] = _t; keep(); changed.emit()
	else: Sfx.play("deny", -8.0)
func take(id: String) -> void:
	if Drevo.remove(cls, id): Sfx.play("swap", -4.0); keep(); changed.emit()
	else: Sfx.play("deny", -8.0)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0a0d17")); var N := Drevo.nodes(cls); var fr := Drevo.left(cls); var act := Drevo.active(cls)
	for i in 6: # отсвет ветви и её имя
		var an := (i - 1) * TAU / 6.0; var o := Vector2(cos(an), sin(an)); var c := Drevo.arm_col(cls, i)
		for q in 5: draw_circle(_at(o * (150.0 + q * 130.0)), (150.0 - q * 6.0) * zoom, Color(c, 0.022))
	for id: String in N: # корни между узлами
		for l: String in N[id].links:
			if l > id: continue
			var a := Drevo.rank(cls, id) > 0; var b := Drevo.rank(cls, l) > 0; var p := _at(N[id].p); var q := _at(N[l].p); var m := (q - p).orthogonal() * 0.07; var pts := PackedVector2Array()
			for i in 9: var u := i / 8.0; pts.append(p.lerp(q, u) + m * sin(u * PI))
			draw_polyline(pts, Color(0.02, 0.03, 0.05), (13.0 if a and b else 9.0) * zoom, true); draw_polyline(pts, Color("ffb84a") if a and b else (Color("8a6a3c") if a or b else Color("2f3342")), (7.0 if a and b else 4.0) * zoom, true)
	for id: String in N:
		var n: Dictionary = N[id]; var p := _at(n.p); if not Rect2(-60, -60, size.x + 120, size.y + 120).has_point(p): continue
		var rk := Drevo.rank(cls, id); var on := rk > 0; var can := not on and Drevo.open(cls, id); var c: Color = n.col; var r := _r(n) * zoom; var fl := clampf(1.0 - (_t - float(_fl.get(id, -9.0))) * 2.0, 0.0, 1.0)
		if on or fl > 0.0: draw_circle(p, r * (1.45 + fl), Color(c, 0.12 + 0.4 * fl))
		_shape(n.kind, p, r + 5.0 * zoom, Color(0.02, 0.03, 0.05)); _shape(n.kind, p, r, c if on else (c.darkened(0.45) if can else Color("333849"))); _shape(n.kind, p, r - 4.5 * zoom, c.darkened(0.6) if on else Color("121624"))
		var ic: Texture2D = Deco.icon(n.icon if id != "root" else "hero_" + cls); var g := r * (1.5 if n.kind != "root" else 1.75); if ic: draw_texture_rect(ic, Rect2(p - Vector2(g, g) * 0.5, Vector2(g, g)), false, Color.WHITE if on else (Color(0.82, 0.82, 0.88, 0.95) if can and fr > 0 else Color(0.62, 0.65, 0.76, 0.72)))
		if n.kind == "t": draw_circle(p + Vector2(r * 0.62, -r * 0.62), 7.5 * zoom, Color("1a0a0c")); draw_circle(p + Vector2(r * 0.62, -r * 0.62), 5.5 * zoom, Color("ff4a5a"))
		if int(n.max) > 1: for i in int(n.max): var q := p + Vector2((i - 1) * 12.0, _r(n) + 9.0) * zoom; draw_circle(q, 5.0 * zoom, Color(0.02, 0.03, 0.05)); draw_circle(q, 3.6 * zoom, Color("ffcf6a") if i < rk else Color("454b5e"))
		if can and fr > 0: draw_arc(p, r * 1.32, 0, TAU, 30, Color(c, 0.35 + 0.25 * sin(_t * 3.0)), 2.0, true)
		if id != "root" and id == act or id == "root" and act == "": draw_arc(p, r * 1.22, 0, TAU, 40, Color("ffcf6a"), 5.0 * zoom, true)
		if id == sel: draw_arc(p, r * 1.5 + 2.0 * sin(_t * 4.0), 0, TAU, 40, Color("fff0c8"), 3.0, true)
	for i in 6: # имена ветвей держатся у края, даже если сама ветвь ушла за рамку
		var an := (i - 1) * TAU / 6.0; var o := Vector2(cos(an), sin(an)); var c := Drevo.arm_col(cls, i); var rt := o.x > 0.0; var s := int(clampf(46.0 * zoom, 24.0, 40.0)); var nm := Drevo.arm_name(cls, i); var wd := Deco.title().get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		var p := _at(o * 700.0) + Vector2(62.0 * zoom if rt else -62.0 * zoom - wd, s * 0.35); p = p.clamp(Vector2(14, s + 8), Vector2(size.x - wd - 14.0, size.y - 14.0))
		draw_string_outline(Deco.title(), p, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 9, Color(0, 0, 0, 0.85)); draw_string(Deco.title(), p, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c.lightened(0.25))
	draw_rect(Rect2(Vector2.ZERO, size), Color("5a4630"), false, 2.0)
func _shape(k: String, p: Vector2, r: float, c: Color) -> void:
	if r <= 0.0: return
	var n: int = {"s": 24, "root": 32, "n": 6, "t": 4, "a": 8, "k": 5}[k]; var a0: float = {"n": PI / 6.0, "t": -PI * 0.5, "a": PI / 8.0, "k": -PI * 0.5}.get(k, 0.0); var pts := PackedVector2Array(); for i in n: pts.append(p + Vector2.from_angle(a0 + i * TAU / n) * r)
	draw_colored_polygon(pts, c)
