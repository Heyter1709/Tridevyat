class_name Hud
extends Control
## Всё, что видно в бою поверх мира. Рисуется одним узлом.
var nums: Array = []
var words: Array = []
var subs: Array = []           ## реплики героев строкой
var pops: Array = []
var pings: Array = []
var hurts: Array = []
var mark := 0.0
var mark_crit := false
var mark_block := false
var kmark := 0.0
var kbig := false
var heal_a := 0.0
var red := 0.0
var lvl_a := 0.0
var goldv := 0.0
var gold_a := 0.0
var gold_add := 0
var hp_lag := 1.0
var boss_e: Enemy
var boss_a := 0.0
var boss_lag := 1.0
var spectate := ""
var t := 0.0
var cam: Camera3D
var T: Font
var B: Font
var H: Font
var R: Font
var obj_pulse := 0.0
var _on := 0
var big_map := false
var map_a := 0.0
var _miss := {}

var cv: CanvasItem = self   ## на чём рисуем сейчас
var lo: Control
var ldt := 0.03
var _lt := 0.0
func _ready() -> void:
	lo = Control.new(); lo.set_anchors_preset(Control.PRESET_FULL_RECT); lo.mouse_filter = Control.MOUSE_FILTER_IGNORE; lo.show_behind_parent = true; add_child(lo); lo.draw.connect(_slow); mland.show_behind_parent = true; mland.mouse_filter = Control.MOUSE_FILTER_IGNORE; lo.add_child(mland); sheet.hud = self; add_child(sheet)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; T = Deco.title(); B = Deco.bold(); H = Deco.heavy(); R = Deco.text()
	Voice.said.connect(func(who: String, s: String, col: Color) -> void: subs.append({"who": who, "s": s, "col": col, "t": 0.0}); subs = subs.slice(-3))
func reset() -> void:
	nums.clear(); words.clear(); subs.clear(); pops.clear(); pings.clear(); hurts.clear(); boss_e = null; spectate = ""; red = 0.0; mark = 0.0; big_map = false; _miss.clear(); goldv = 0.0

func number(pos: Vector3, v: float, crit: bool, col: Color = Color.WHITE) -> void:
	for n: Dictionary in nums: if n.t < 0.12 and n.c == crit and n.col == col and (n.p as Vector3).distance_squared_to(pos) < 1.2: n.v += v; n.t = 0.0; return
	if nums.size() > 60: nums.pop_front()
	nums.append({"p": pos, "v": v, "c": crit, "t": 0.0, "x": randf_range(-26, 26), "col": col})
func word(pos: Vector3, s: String, col: Color) -> void: words.append({"p": pos, "s": s, "col": col, "t": 0.0})
func hitmark(crit: bool, block: bool) -> void: mark = 1.0; mark_crit = crit; mark_block = block
func killmark(b: bool) -> void: kmark = 1.0; kbig = b
func hurt_from(from: Vector3, d: float) -> void: hurts.append({"p": from, "t": 0.0}); red = minf(red + 0.25 + d * 0.012, 1.0)
func heal_flash() -> void: heal_a = 1.0
func gold_pop(n: int) -> void: gold_add += n; gold_a = 1.6
func level_up() -> void: lvl_a = 3.0
func set_boss(e: Enemy) -> void: boss_e = e; boss_a = 0.0; boss_lag = 1.0
func add_ping(p: Vector3, who: String, what: String) -> void: pings.append({"p": p, "w": who if what == "" else "%s: %s" % [who, what], "t": 0.0}); Sfx.play("ping", -4.0); Vfx.ring(p, 1.6, Color("ffd98a"), 0.8)

var _cd := []
var _cd_t := 0.0
func _codes(s: Vector2) -> void:
	if Game.time > _cd_t: _cd_t = Game.time + 3.0; _cd = Rooms.codes().slice(0, 3)
	tx(Vector2(36, s.y * 0.42), "Код комнаты для друзей", 18, Deco.DIM, B)
	for k in _cd.size(): tx(Vector2(36, s.y * 0.42 + 24 + k * 22), "%s · %s" % [_cd[k][1], _cd[k][0]], 19, Deco.CREAM, B)
func _process(dt: float) -> void:
	t += dt; mark = maxf(mark - dt * 6.0, 0.0); kmark = maxf(kmark - dt * 2.6, 0.0); heal_a = maxf(heal_a - dt * 2.0, 0.0); red = maxf(red - dt * 1.3, 0.0); lvl_a = maxf(lvl_a - dt, 0.0); gold_a = maxf(gold_a - dt, 0.0); obj_pulse = maxf(obj_pulse - dt, 0.0)
	if gold_a <= 0.0: gold_add = 0
	for a: Array in [[nums, 0.8], [words, 1.3], [subs, 3.4], [pings, 7.0], [hurts, 1.1]]:
		for n: Dictionary in a[0]: n.t += dt
		while (a[0] as Array).size() > 0 and a[0][0].t > a[1]: (a[0] as Array).pop_front()
	map_a = move_toward(map_a, 1.0 if big_map else 0.0, dt * 6.0)
	if Input.is_action_just_pressed("map") and not Game.ui.blocking() and Game.world:
		if Game.world.level.map_h: big_map = not big_map; Sfx.play("ui", -6.0)
		else: Game.ui.toast("Здесь карта не нужна: всё поле на виду")
	mland.visible = Game.world != null and Game.world.level != null and Game.world.level.map_h != null and Game.world.desc.get("kind", "") != "hub"; queue_redraw(); _lt += dt
	if _lt >= 0.027: ldt = _lt; _lt = 0.0; lo.queue_redraw()

func tx(p: Vector2, s: String, size: int, col: Color, f: Font = null, al: int = 0, out: int = 5) -> void:
	if f == null: f = B
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x; if al == 1: p.x -= w * 0.5
	elif al == 2: p.x -= w
	if out > 0: cv.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, out, Color(0.03, 0.04, 0.07, col.a * 0.9))
	cv.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
func proj(p: Vector3) -> Vector2:
	return cam.unproject_position(p) if not cam.is_position_behind(p) else Vector2(-9999, -9999)
func rhomb(p: Vector2, r: float, c: Color, fill: bool = true) -> void:
	if not Rect2(Vector2(-50, -50), size + Vector2(100, 100)).has_point(p): return
	var q := PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)])
	if fill: cv.draw_colored_polygon(q, c)
	else: q.append(q[0]); cv.draw_polyline(q, c, 2.0, true)
## Полоса со скосами: подложка, запаздывающая часть, заполнение.
func bar(r: Rect2, v: float, lag: float, c1: Color, c2: Color, back: Color = Color(0.03, 0.04, 0.07, 0.8), sk: float = 8.0) -> void:
	var f := func(x0: float, x1: float, y0: float, y1: float) -> PackedVector2Array: var k0 := sk * (1.0 - (y0 - r.position.y) / r.size.y); var k1 := sk * (1.0 - (y1 - r.position.y) / r.size.y); return PackedVector2Array([Vector2(x0 + k0, y0), Vector2(x1 + k0, y0), Vector2(x1 + k1, y1), Vector2(x0 + k1, y1)])
	var a := r.position; var e := r.end; cv.draw_colored_polygon(f.call(a.x - 3, e.x + 3, a.y - 3, e.y + 3), back)
	if lag > v + 0.002: cv.draw_colored_polygon(f.call(a.x + r.size.x * v, a.x + r.size.x * lag, a.y, e.y), Color(1, 0.92, 0.75, 0.75))
	if v > 0.004: cv.draw_polygon(f.call(a.x, a.x + r.size.x * v, a.y, e.y), PackedColorArray([c1, c1, c2, c2])); cv.draw_colored_polygon(f.call(a.x, a.x + r.size.x * v, a.y, a.y + r.size.y * 0.32), Color(1, 1, 1, 0.16))
	var o: PackedVector2Array = f.call(a.x - 3, e.x + 3, a.y - 3, e.y + 3); o.append(o[0]); cv.draw_polyline(o, Color("a8834a"), 1.5, true)
func ic(n: String, r: Rect2, m: Color = Color.WHITE) -> void: var x := Deco.icon(n); if x: cv.draw_texture_rect(x, r, false, m)

func _draw() -> void:
	var w := _ready_world(); if w == null: return
	cv = self; var me := w.me; var st := me.st; var s := size; var c := s * 0.5
	if w.park: _park(w.park, me, s); _voices(w, s); return
	_markers(w, me, s, c); _enemy_bars(w)
	for n: Dictionary in nums:
		var p := proj(n.p); if p.x < -999: continue
		var u: float = n.t / 0.8; var z := int((22 + minf(n.v * 0.045, 12.0)) * (1.35 if n.c else 1.0) * (1.0 + 0.5 * maxf(0.12 - n.t, 0.0) * 8.0)); var col: Color = Color("ffcf4a") if n.c else n.col; tx(p + Vector2(n.x * u, -46.0 * (1.0 - pow(1.0 - u, 3.0)) - 8), str(maxi(roundi(n.v), 1)), z, Color(col, 1.0 - pow(u, 4.0)), H, 1, 6)
	for n: Dictionary in words: var p := proj(n.p); var u: float = n.t / 1.3; if p.x > -999: tx(p + Vector2(0, -30.0 * u), n.s, 27, Color(n.col, 1.0 - pow(u, 3.0)), T, 1, 7)
	if not me.dead:
		if me.emo == "": _cross(me, st, c)
	else: tx(Vector2(c.x, s.y - 150), "Вы пали. Смотрите глазами: %s" % spectate, 26, Deco.CREAM, B, 1); tx(Vector2(c.x, s.y - 118), "Артель поднимет вас, когда закончит дело", 20, Deco.DIM, R, 1)
	for h: Dictionary in hurts:
		var l := cam.global_transform.affine_inverse() * (h.p as Vector3); var a := atan2(l.x, -l.z) - PI * 0.5; var al: float = 1.0 - h.t / 1.1; cv.draw_arc(c, 128.0, a - 0.26, a + 0.26, 14, Color(1.0, 0.25, 0.16, al * 0.85), 9.0, true)
	_prompt(me, s, c); _voices(w, s)
	if me.down: tx(Vector2(c.x, c.y - 90), "Вы пали", 58, Color("ff6a4a"), T, 1, 9); tx(Vector2(c.x, c.y - 52), "Друзья могут вас поднять: %d с" % int(maxf(me.bleed, 0.0)), 24, Deco.CREAM, B, 1)
	if st.gifts > 0 and w.desc.kind != "hub" and not Game.ui.modal(): var pu := 0.6 + 0.4 * sin(t * 5.0); tx(Vector2(c.x, s.y - 176), "Новый дар ждёт · %s" % Controls.label("gift"), 25, Color(Deco.GOLD, 0.55 + 0.45 * pu), B, 1, 7)

func _ready_world() -> World:
	var w := Game.world; if w == null or w.me == null or not w.ready_go: return null
	cam = get_viewport().get_camera_3d(); return w if cam else null
## Спокойная часть (полосы, оружие, дело, малая карта) перерисовывается реже: глаз не заметит, а кадр дешевле.
func _slow() -> void:
	var w := _ready_world(); if w == null: return
	cv = lo; var me := w.me; var st := me.st; var s := size; var c := s * 0.5; var fight: bool = w.desc.kind != "hub"
	if w.park: _team(w, s); return
	if me.gun == "fuzeya" and me.ads > 0.92: _scope(s, c)
	cv.draw_texture_rect(Deco.tex("vig_dark"), Rect2(Vector2.ZERO, s), false, Color(1, 1, 1, 0.28)); var hp := clampf(st.hp / st.max_hp(), 0.0, 1.0); var low := clampf((0.35 - hp) / 0.35, 0.0, 1.0) * (0.55 + 0.25 * sin(t * 5.0)) if fight else 0.0
	if maxf(red, low) > 0.01: cv.draw_texture_rect(Deco.tex("vig_hurt"), Rect2(Vector2.ZERO, s), false, Color(1, 1, 1, clampf(maxf(red, low), 0, 1)))
	if me.slow_t > 0.0: cv.draw_texture_rect(Deco.tex("vig_frost"), Rect2(Vector2.ZERO, s), false, Color(1, 1, 1, minf(me.slow_t, 0.55)))
	if heal_a > 0.0: cv.draw_texture_rect(Deco.tex("vig_hurt"), Rect2(Vector2.ZERO, s), false, Color(0.2, 3.0, 1.2, heal_a * 0.35))
	_status(me, st, s); _guns(me, st, s); _skills(me, st, s); _top(w, me, st, s); _team(w, s)
	if boss_e and is_instance_valid(boss_e): _boss(s); _bosses(s)
	else: boss_e = null
	if fight and w.level.map_h: _minimap(w, me, s)
	if Save.opt("subs"):
		for i in subs.size():
			var q: Dictionary = subs[i]; var al := clampf(minf(q.t * 8.0, (3.4 - q.t) * 2.0), 0.0, 1.0); var y := s.y - 158.0 - (subs.size() - 1 - i) * 30.0; var ln: String = "%s:  %s" % [q.who, q.s]; var wd := B.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
			cv.draw_rect(Rect2(c.x - wd * 0.5 - 14, y - 23, wd + 28, 31), Color(0.02, 0.03, 0.06, 0.42 * al)); tx(Vector2(c.x, y), ln, 23, Color((q.col as Color).lerp(Color.WHITE, 0.45), al), B, 1, 6)
	_hints(w, me, st, s, fight)

## Полоса: часы, застава, запас парения, рывок, времена артели.
func _park(P: Park, me: Player, s: Vector2) -> void:
	var c := s * 0.5; if P.flash > 0.0: draw_rect(Rect2(Vector2.ZERO, s), Color(0.75, 0.92, 1.0, P.flash * 0.35))
	var dk := Color(0.03, 0.04, 0.08, 0.46); draw_rect(Rect2(s.x - 330, 18, 306, 122 + (56 + 26 * Net.count() if Net.count() > 1 else 0)), dk); draw_rect(Rect2(c.x - 250, 14, 500, 118), Color(dk, 0.3)) # тень под числами: небо бывает ярким
	tx(Vector2(c.x, 66), Park.clock(P.run_t), 50, Deco.CREAM if P.running or P.done else Color(Deco.CREAM, 0.6), H, 1, 9); tx(Vector2(c.x, 96), "%s  ·  застава %d из %d" % [P.cfg.name, P.cp, P.cps.size() - 1], 20, Deco.GOLD, B, 1)
	var n := P.cps.size(); var wd := minf(46.0 * n, 460.0)
	for i in n: var x := c.x - wd * 0.5 + wd * i / (n - 1.0); rhomb(Vector2(x, 116), 7.0, Color("ffcf4a") if i <= P.cp else Color(0.5, 0.55, 0.65, 0.7), i <= P.cp)
	if float(P.split[1]) > 0.0: var d := float(P.split[0]); tx(Vector2(c.x, 166), "%s%.2f" % ["+" if d > 0.0 else "−", absf(d)], 30, Color(Color("ff8a6a") if d > 0.0 else Color("8fe07a"), minf(P.split[1], 1.0)), H, 1)
	var tt := P.times(); var y := 48.0; var bt := float(P.best.get("t", 0.0)); tx(Vector2(s.x - 40, y), "Лучшее: %s" % (Park.clock(bt) if bt > 0.0 else "ещё нет"), 23, Deco.CREAM, H, 2)
	for i in 3: y += 27.0; var got := int(P.best.get("m", 0)) >= 3 - i; tx(Vector2(s.x - 40, y), "%s  %s%s" % [Park.MEDAL[3 - i], Park.clock(tt[i]) if i < 2 else "дойти до конца", "  ✓" if got else ""], 19, Color(Park.MCOL[3 - i], 1.0 if got else 0.88), B, 2)
	if Net.count() > 1:
		y += 44.0; tx(Vector2(s.x - 40, y), "Артель", 20, Deco.GOLD, B, 2); var l := []
		for id: int in Net.players: var q: Array = P.table.get(id, [0, 0, 0]); l.append([int(q[0]) if int(q[0]) > 0 else 999999999, Net.players[id].name, q])
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for q: Array in l: y += 26.0; tx(Vector2(s.x - 40, y), "%s   %s" % [q[1], Park.clock(q[0] / 1000.0) if q[0] < 999999999 else "застава %d" % int(q[2][1])], 19, Park.MCOL[int(q[2][2])] if int(q[2][2]) > 0 else Deco.CREAM, B, 2)
	bar(Rect2(c.x - 110, s.y - 74, 220, 12), clampf(me.fuel, 0.0, 1.0), 0.0, Color("bff0ff"), Color("4fb8e8")); tx(Vector2(c.x - 122, s.y - 62), "парение", 17, Deco.DIM, B, 2); rhomb(Vector2(c.x + 138, s.y - 68), 10.0, Color("ffcf4a") if me.pdash else Color(0.4, 0.42, 0.5), me.pdash); tx(Vector2(c.x + 156, s.y - 62), "рывок", 17, Deco.CREAM if me.pdash else Deco.DIM, B)
	var K := Controls.label
	if P.done:
		var f := P.fin; tx(Vector2(c.x, c.y - 120), Park.clock(f.t), 84, Park.MCOL[int(f.m)], T, 1, 12); tx(Vector2(c.x, c.y - 76), "%s%s" % ["%s! " % String(Park.MEDAL[int(f.m)]).capitalize() if int(f.m) > 0 else "Финиш. ", "Новый рекорд" if f.rec else "До лучшего %.2f с" % float(f.d)], 30, Deco.CREAM, B, 1)
		var gift := "Угли: +%d" % int(f.em); for k: int in f.cs: gift += "  ·  " + String(Skins.CASES[k].name)
		tx(Vector2(c.x, c.y - 42), gift, 24, Color("ff9a4a"), B, 1); tx(Vector2(c.x, s.y - 128), "%s: ещё раз   ·   %s: другая полоса или Застава" % [K.call("reload"), "Esc" if not Controls.pad else "Start"], 23, Deco.CREAM, B, 1)
	elif not P.running or w_time() < 14.0: tx(Vector2(c.x, s.y - 128), "%s: прыжок, держать: парить   ·   %s: рывок   ·   %s: к заставе, держать: сначала   ·   колесо: камера" % [K.call("jump"), K.call("dash"), K.call("reload")], 21, Deco.CREAM, B, 1)
func w_time() -> float: return Game.world.time if Game.world else 0.0
## Подсказки новичку: каждая показывается один раз, когда она к месту.
var hint := ""
var hint_end := 0.0
func _hints(w: World, me: Player, st: RunState, s: Vector2, fight: bool) -> void:
	if Game.ui.modal() or w.time < 1.5: return
	if hint == "":
		var L := Controls.label
		var all := [
			["hub", not fight, "Идите к метке: у Доски походов нажмите %s и выступайте" % L.call("use")],
			["fire", fight, "%s: огонь, %s: прицел. %s: рывок, он спасает от удара" % [L.call("fire"), L.call("aim"), L.call("dash")]],
			["spell", fight and w.elist.size() > 3, "%s и %s: заговоры, %s: умение героя. Они готовы снова через несколько секунд" % [L.call("spell1"), L.call("spell2"), L.call("ability")]],
			["potion", fight and st.hp < st.max_hp() * 0.5 and st.potions > 0, "Здоровья мало. %s: выпить зелье" % L.call("potion")],
			["loot", fight and w.loots.size() > 0, "Гроши сами летят к вам вблизи. Обереги и оружие берут клавишей %s" % L.call("use")],
			["map", fight and w.time > 14.0, "%s: карта земли. На ней видны найденные места" % L.call("map")],
			["rest", w.desc.kind == "rest", "Привал: нечисти хода нет. Залечите раны у ключа, гляньте, чем богат перекрёсток, и идите во Врата"],
			["portal", fight and w.portal_open and w.desc.kind != "rest", "Дело сделано. Откройте сундуки и идите во Врата"]]
		for q: Array in all:
			if q[1] and q[0] not in Save.p.hints: hint = q[2]; hint_end = t + 8.0; (Save.p.hints as Array).append(q[0]); break
	elif t > hint_end: hint = ""
	if hint != "": tx(Vector2(s.x * 0.5, s.y - 214), hint, 23, Color(Deco.CREAM, clampf(hint_end - t, 0.0, 1.0)), B, 1, 7)

var _ft := 0.0
var _far := false
func _cross(me: Player, st: RunState, c: Vector2) -> void:
	var d := st.w(); var col := Color(1, 0.97, 0.9, 0.92); if Game.ui.modal() or me.mounted or me.down: return
	if t > _ft: # враг под прицелом дальше предела оружия: прицел тускнеет
		_ft = t + 0.12; var e := Game.world.nearest(me.cam.global_position, 95.0, false, me.look(), 0.9975); _far = e != null and d.mode != "melee" and e.near(me.cam.global_position) > float(d.range)
	if _far: col = Color(0.72, 0.76, 0.82, 0.42); tx(c + Vector2(0, 54), "далеко", 18, Color(0.85, 0.88, 0.93, 0.75), B, 1, 5)
	var a := me.ads; var mode := String(d.mode); var sp := float(d.spread) * (1.0 - 0.5 * a) * 5.0 + me.rec.x * 6.0
	if mode == "pellet": cv.draw_arc(c, 26.0 + sp, 0, TAU, 40, Color(col, 0.7), 2.0, true); cv.draw_circle(c, 2.0, col)
	elif mode == "melee": cv.draw_arc(c, 15.0, -2.6, -0.5, 14, col, 2.5, true); cv.draw_circle(c, 2.0, col)
	elif mode in ["stream", "chain"]: cv.draw_arc(c, 22.0, 0.6, 2.5, 14, Color(col, 0.75), 2.0, true); cv.draw_arc(c, 22.0, 3.75, 5.65, 14, Color(col, 0.75), 2.0, true); cv.draw_circle(c, 2.0, col)
	else:
		var g := 6.0 + sp; for q: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: cv.draw_line(c + q * g, c + q * (g + 8.0), Color(0, 0, 0, 0.5), 4.0); cv.draw_line(c + q * g, c + q * (g + 8.0), col, 2.0)
		cv.draw_circle(c, 1.6, col)
	if me.rel >= 0.0: cv.draw_arc(c, 40.0, -PI * 0.5, -PI * 0.5 + TAU * me.rel / me.rel_t, 48, Deco.GOLD, 4.0, true)
	if mark > 0.0:
		var g := 10.0 + 7.0 * (1.0 - mark); var mc := (Color("ffc53d") if mark_crit else Color.WHITE) if not mark_block else Color(0.6, 0.65, 0.7); for q: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: cv.draw_line(c + q * g, c + q * (g + 8.0), Color(mc, mark), 3.0, true)
	if kmark > 0.0: rhomb(c, 24.0 + 16.0 * (1.0 - kmark), Color(Color("ff5a3a") if not kbig else Color("ffc53d"), kmark), false)
	if me.eagle > 0.0: cv.draw_arc(c, 52.0, -PI * 0.5, -PI * 0.5 + TAU * me.eagle / 7.0, 48, Color(0.5, 0.88, 1, 0.7), 2.5, true)

## Морозный прицел фузеи.
func _scope(s: Vector2, c: Vector2) -> void:
	var r := s.y * 0.44; var k := Color(0.01, 0.015, 0.03); var pts := PackedVector2Array(); cv.draw_rect(Rect2(0, 0, c.x - r, s.y), k); cv.draw_rect(Rect2(c.x + r, 0, s.x - c.x - r, s.y), k)
	for q in 4:
		pts.clear(); var a0 := q * PI * 0.5; var cn := c + Vector2(cos(a0) - sin(a0), sin(a0) + cos(a0)) * r; pts.append(cn)
		for i in 25: var a := a0 + i / 24.0 * PI * 0.5; pts.append(c + Vector2(cos(a), sin(a)) * r)
		cv.draw_colored_polygon(pts, k)
	cv.draw_rect(Rect2(c.x - r, 0, r * 2.0, c.y - r), k); cv.draw_rect(Rect2(c.x - r, c.y + r, r * 2.0, s.y - c.y - r), k)
	cv.draw_arc(c, r, 0, TAU, 96, Color("a8834a"), 6.0, true); cv.draw_arc(c, r - 7.0, 0, TAU, 96, Color(0.6, 0.9, 1, 0.35), 3.0, true)
	for q: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]: cv.draw_line(c + q * 26.0, c + q * (r - 10.0), Color(0.6, 0.9, 1, 0.45), 1.5, true)
	for i in range(1, 5): cv.draw_line(c + Vector2(-9, i * 34), c + Vector2(9, i * 34), Color(0.6, 0.9, 1, 0.5), 1.5, true)

func _status(me: Player, st: RunState, s: Vector2) -> void:
	var x := 40.0; var y := s.y - 66.0; var hp := clampf(st.hp / st.max_hp(), 0.0, 1.0); hp_lag = maxf(move_toward(hp_lag, hp, ldt * 0.5), hp); var W := 300.0
	bar(Rect2(x, y, W, 24), hp, hp_lag, Color("ff6a48") if hp > 0.35 else Color("ff3a2a"), Color("a8281e"))
	if st.barrier > 0.5: var b := clampf(st.barrier / maxf(st.max_barrier(), 60.0), 0.0, 1.0); bar(Rect2(x + 5, y - 13, W * 0.8 * b, 7), 1.0, 1.0, Color("ffe6a8"), Color("d8a43a"), Color(0, 0, 0, 0.5), 3.0)
	tx(Vector2(x + 16, y + 19), "%d" % ceili(st.hp), 22, Color.WHITE, H, 0, 5); tx(Vector2(x + W, y + 18), "%d" % roundi(st.max_hp()), 16, Color(1, 1, 1, 0.7), B, 2, 4)
	ic("it_honey", Rect2(x + W + 22, y - 12, 44, 44), Color.WHITE if st.potions > 0 else Color(0.35, 0.35, 0.4)); tx(Vector2(x + W + 62, y + 30), str(st.potions), 20, Deco.CREAM, H, 1); tx(Vector2(x + W + 44, y - 14), Controls.label("potion"), 14, Deco.DIM, B, 1, 3)
	for i in st.lives: ic("it_phoenix", Rect2(x + W + 76 + i * 28, y - 6, 32, 32))
	for i in me.max_dash(): var p := Vector2(x + 14 + i * 21, y + 41); rhomb(p, 7.0, Color(0.03, 0.04, 0.07, 0.8)); rhomb(p, 5.5, Color("8fe0ff") if i < me.dashes else (Color(0.3, 0.45, 0.5, 0.6 * me.dash_cd) if i == me.dashes else Color(0.2, 0.24, 0.3, 0.6)))
	tx(Vector2(x + 14 + me.max_dash() * 21 + 2, y + 47), Controls.label("dash"), 14, Deco.DIM, B, 0, 3)
	# опыт — тонкая нить внизу
	var need := float(Data.xp_need(st.level)); cv.draw_rect(Rect2(0, s.y - 6, s.x, 6), Color(0.03, 0.04, 0.07, 0.75)); cv.draw_rect(Rect2(0, s.y - 6, s.x * clampf(st.xp / need, 0, 1), 6), Color("e8b25a").lerp(Color.WHITE, clampf(lvl_a - 2.0, 0, 1))); tx(Vector2(x, y - 24), "%s · ступень %d" % [me.hname, st.level], 19, Deco.CREAM if lvl_a <= 0.0 else Deco.GOLD, B)

func _guns(me: Player, st: RunState, s: Vector2) -> void:
	var x := s.x - 40.0; var y := s.y - 40.0; var d := st.w(); var m := st.mag(st.cur)
	if m > 0: tx(Vector2(x - 58, y), str(st.ammo[st.cur]), 58, Color("ff7a5a") if st.ammo[st.cur] <= maxi(m / 5, 1) else Color.WHITE, H, 2, 8); tx(Vector2(x, y), "/ %d" % m, 26, Deco.DIM, B, 2)
	else: tx(Vector2(x, y), "стрелы" if String(Data.WEAPONS[me.gun].get("mode", "")) == "bow" else "клинок", 34, Deco.CREAM, T, 2, 7)
	var cw: Dictionary = st.weapons[st.cur]; tx(Vector2(x, y - 60), Data.weapon_title(cw), 23, Data.RARITY_COL[int(cw.r)], B, 2)
	for i in st.weapons.size():
		var r := Rect2(x - 84 - (st.weapons.size() - 1 - i) * 92, y - 156, 84, 60); var wp: Dictionary = st.weapons[i]; var on := i == st.cur; cv.draw_style_box(_slot(), r); ic(Data.WEAPONS[wp.id].model, Rect2(r.position + Vector2(8, -4), Vector2(68, 68)), Color.WHITE if on else Color(0.55, 0.55, 0.6, 0.8)); cv.draw_rect(Rect2(r.position.x + 8, r.end.y - 7, 68, 3), Color(Data.RARITY_COL[int(wp.r)], 1.0 if on else 0.4)); tx(r.position + Vector2(9, 19), str(i + 1), 14, Deco.DIM, B, 0, 3)
var _sl: StyleBox
func _slot() -> StyleBox:
	if _sl == null: _sl = Deco.box("slot", 14, Vector4.ZERO)
	return _sl

func _skills(me: Player, st: RunState, s: Vector2) -> void:
	var list := []
	for i in 2: list.append(["sp_" + String(st.spells[i].id), st.scd[i], st.spell_cd(i), "spell%d" % (i + 1), Data.SPELLS[st.spells[i].id].color, int(st.spells[i].lvl)] if i < st.spells.size() else ["", 0.0, 1.0, "spell2", Color.GRAY, 0])
	list.append([Drevo.ability(st.cls, st.abil)[3], me.acd, st.ability_cd(), "ability", Color("ffd98a"), 0]); var x := s.x * 0.5 - 124.0
	for i in 3:
		var q: Array = list[i]; var z := 72.0; var r := Rect2(x + i * 88, s.y - 108, z, z); cv.draw_style_box(_slot(), r); var cdv: float = q[1]; var rd := cdv <= 0.0
		if q[0] == "": tx(r.get_center() + Vector2(0, 8), "—", 24, Deco.DIM, B, 1); continue
		ic(q[0], r.grow(-5), Color.WHITE if rd else Color(0.42, 0.44, 0.52)); if rd: cv.draw_arc(r.get_center(), z * 0.56, 0, TAU, 40, Color(q[4], 0.25 + 0.2 * sin(t * 3.0 + i)), 2.5, true)
		else: cv.draw_arc(r.get_center(), z * 0.5, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - cdv / maxf(q[2], 0.1)), 40, q[4], 4.0, true); tx(r.get_center() + Vector2(0, 11), str(ceili(cdv)), 32, Color.WHITE, H, 1, 7)
		tx(Vector2(r.get_center().x, r.end.y + 17), Controls.label(q[3]), 16, Deco.CREAM, B, 1, 4)
		for k in int(q[5]): rhomb(Vector2(r.position.x + 12 + k * 11, r.position.y + 2), 4.5, Deco.GOLD)
	if me.cls == "witch" and me.spell_row == 2: tx(Vector2(s.x * 0.5 - 36, s.y - 122), "следующее слово двойное", 17, Color("9dffb0"), B, 1)

func _top(w: World, me: Player, st: RunState, s: Vector2) -> void:
	goldv = lerpf(goldv, st.gold, 0.18); if absf(goldv - st.gold) < 1.0: goldv = st.gold
	if w.desc.kind == "hub": tx(Vector2(s.x - 40, 52), "Угли: %d" % int(Save.p.embers), 26, Color("ff9a4a"), H, 2); tx(Vector2(s.x - 40, 80), "Застава", 20, Deco.DIM, B, 2); return
	var y := 258.0 if w.level.map_h else 54.0
	ic("p_coin", Rect2(s.x - 74, y - 30, 40, 40)); tx(Vector2(s.x - 82, y), str(roundi(goldv)), 30, Color("ffd65a"), H, 2); if gold_a > 0.0: tx(Vector2(s.x - 82, y + 26), "+%d" % gold_add, 20, Color(1, 0.86, 0.4, minf(gold_a, 1.0)), B, 2)
	var tm := int(Game.run.get("t", 0.0)); tx(Vector2(s.x - 36, y + 48), "%s · %s · %d:%02d" % [Data.BIOMES[w.desc.biome].name, Game.stage_label(), tm / 60, tm % 60], 17, Deco.DIM, B, 2, 4)
	_menace(Vector2(s.x - 36, y + 62))
	var ob := w.obj; if ob.is_empty() or w.desc.kind == "boss" and not ob.get("done", false): return
	var c := s.x * 0.5; var o: Dictionary = Data.OBJECTIVES[ob.k]; var act := int(ob.get("act", 1)); var name: String = o.name; var sub := ""; var v := float(ob.n) / maxf(ob.max, 1.0); var col := Deco.CREAM
	match act:
		0: name = "Сторожевой огонь"; sub = "Найдите и разожгите: он откроет, что здесь творится"; v = -1.0
		2: name = "К вратам"; sub = "Дойдите до врат и разбудите их"; v = -1.0; col = Color("6ff2e2")
		3:
			name = "Врата просыпаются"; v = float(ob.g) / maxf(float(ob.gm), 1.0); col = Color("6ff2e2"); var pp: Vector2 = w.level.pois.portal; var inn := Vector2(me.global_position.x - pp.x, me.global_position.z - pp.y).length() < Director.GATE_R
			sub = "Врата разбужены. Добейте стража" if v >= 1.0 else (("%d%% · нечисть лезет, пока круг не замкнётся" % int(v * 100.0) if not me.mounted else "Слезьте со ступы: верхом круг не держат") if inn else "Вернитесь в круг у врат: без вас он гаснет")
		4: name = "Врата открыты"; sub = "Идите дальше или обойдите оставшиеся места. Лихо растёт с каждой минутой"; v = -1.0; col = Color("6ff2e2")
		_: sub = _obj_sub(w, ob)
	tx(Vector2(c, 50), name, 30, col, T, 1, 8)
	if v >= 0.0: bar(Rect2(c - 140, 64, 280, 10), v, v, Color("ffd27a"), Color("c8842a"), Color(0.03, 0.04, 0.07, 0.75), 4.0)
	tx(Vector2(c, 96 if v >= 0.0 else 78), sub, 18, Deco.CREAM if act == 1 else Deco.DIM, B, 1)
	if w.deeds: var d: Dictionary = w.deeds.active(); if not d.is_empty(): _deed_line(w, d, c, 126.0 if v >= 0.0 else 108.0)
	if w.moon > 0.0: tx(Vector2(c, 150), "Кровавый месяц · %d с" % ceili(w.moon), 18, Color("ff7a6a"), B, 1)
func _obj_sub(w: World, ob: Dictionary) -> String:
	match String(ob.k):
		"slay": return "Станов разорено: %d из %d · живых рядом: %d" % [ob.n, ob.max, int(ob.get("left", 0))] if int(ob.get("left", 0)) > 0 else "Станов разорено: %d из %d" % [ob.n, ob.max]
		"defend": return "%d из %d с" % [ob.n, ob.max] if ob.get("on", false) else "Дойдите до идола и пробудите его"
		"hunt": return "Лихо близко: убейте зверя" if ob.get("hunt", false) else "Следов найдено: %d из %d" % [ob.n, ob.max]
		"seals": return "Печатей снято: %d из %d" % [ob.n, ob.max]
		"coals": return "Углей в жаровне: %d из %d" % [ob.n, ob.max] + (" · несите к жаровне" if w.me.carry != "" else "")
		"escort": return "Пройдено %d%% пути" % int(ob.n)
		"arena":
			var k := int(ob.n) + int(Game.run.get("waves", 0))
			return "Передышка: %d с" % int(ob.get("rest", 0)) if float(ob.get("rest", 0.0)) > 0.0 else "Натиск %d · осталось врагов: %d" % [k, int(ob.get("left", 0))]
	return "%d из %d" % [ob.n, ob.max]
func _deed_line(w: World, d: Dictionary, c: float, y: float) -> void:
	var i: Array = Deeds.INFO[d.k]; var s := String(i[0])
	if int(d.max) > 1: s += " · %d из %d" % [int(d.n), int(d.max)]
	if float(d.t) > 0.0: s += " · %d с" % ceili(float(d.t))
	tx(Vector2(c, y), s, 20, Color("8fe8ff"), B, 1)
	if d.k == "choir" and int(d.st) == 2: # напев цветными кружками: спетое закрашено
		var ex: Array = d.ex; var show: bool = w.deeds.showing(int(d.id)); var x0 := c - (ex.size() - 1) * 17.0
		for j in ex.size(): var q := Vector2(x0 + j * 34.0, y + 26.0); var cl: Color = Deeds.STONE_COL[int(ex[j])]; cv.draw_circle(q, 12.0, Color(0.03, 0.04, 0.07, 0.75)); cv.draw_circle(q, 9.0, cl if j < int(d.get("pos", 0)) else Color(cl, 0.28)); cv.draw_arc(q, 11.0, 0, TAU, 24, cl, 2.0, true)
		tx(Vector2(c, y + 58.0), "Слушайте: камни поют по порядку" if show else "Коснитесь камней слева направо", 17, Deco.CREAM, B, 1)
	elif d.k in ["repka", "banya"]: bar(Rect2(c - 110, y + 10, 220, 8), float(d.n) / 100.0, float(d.n) / 100.0, Color("8fe8ff"), Color("3a8ac8"), Color(0.03, 0.04, 0.07, 0.75), 4.0)

## Важные места: [точка, имя, цвет, значок, главное ли]
func _spots(w: World) -> Array:
	var out := []; var ob := w.obj; if ob.is_empty() or w.deeds == null: return out
	var act := int(ob.get("act", 1)); var m: Dictionary = w.deeds.main; var G := Color("ffd98a"); var ic0: String = Data.OBJECTIVES[ob.k].icon
	if act == 0 and w.desc.objective != "arena": out.append([m.beacon, "Сторожевой огонь", Color("ffa03a"), "it_flint", true])
	elif act == 1:
		match String(ob.k):
			"slay", "hearts", "seals", "feathers": for i in (m.pts as Array).size(): if not ob.st[i]: out.append([m.pts[i], "", G if ob.k != "hearts" else Color("ff5a6a"), ic0, true])
			"hunt":
				if not ob.get("hunt", false) and int(ob.n) < (m.pts as Array).size(): out.append([m.pts[int(ob.n)], "следы", Color("ff7a6a"), ic0, true])
				else: for e in w.elist: if not e.dead and e.big > 2.0: out.append([Vector2(e.global_position.x, e.global_position.z), "Лихо", Color("ff5a4a"), ic0, true])
			"coals": if w.me.carry == "": out.append([m.pts[1], "угли", Color("ff8a3a"), ic0, true])
			"defend", "escort": pass
		if ob.k == "coals": out.append([m.pts[0], "жаровня", G, "it_hearth", true])
		if ob.k == "defend": out.append([m.pts[0], "Идол", G, ic0, true])
		if ob.k == "escort": for e in w.elist: if e.type == "pech" and not e.dead: out.append([Vector2(e.global_position.x, e.global_position.z), "Печь", G, ic0, true])
	elif act >= 2: out.append([w.level.pois.portal, "Врата", Color("6ff2e2"), "", true])
	for d: Dictionary in w.deeds.list:
		var st := int(d.st); if st == 0 or st >= 3 and d.k not in ["shop", "well"]: continue
		var p: Vector2 = d.p; if d.k == "race" and st == 2 and int(d.n) < (d.ex as Array).size(): var q: Vector3 = w.deeds.ring_at(d, int(d.n)); p = Vector2(q.x, q.z)
		out.append([p, Deeds.INFO[d.k][0], Color("8fe8ff") if st == 2 else Color("cfd8e0"), Deeds.INFO[d.k][1], st == 2])
	for i in w.havens.size(): out.append([Vector2(w.havens[i].x, w.havens[i].z), "Тихое место", Color("ffd98a"), "it_loaf", false])
	for th in w.things: if th.seen and not th.used and NOOK.has(th.kind): out.append([Vector2(th.global_position.x, th.global_position.z), NOOK[th.kind][0], Color("d8c8ff"), NOOK[th.kind][1], false])
	return out
const NOOK := {"luck": ["Кость удачи", "it_horseshoe"], "mount": ["Камень Горыни", "it_thunderstone"], "brand": ["Бранный камень", "it_axe"], "stall": ["Короб офени", "it_abacus"], "mena": ["Котёл мены", "it_mirror"], "spirit": ["Дух в клети", "it_wolfpaw"], "riddle": ["Кот учёный", "it_book"], "timed": ["Торопливый ларец", "it_hourglass"], "torg": ["Торг с Лихом", "it_snakecrown"], "spring": ["Живой ключ", "it_livingwater"], "anvil": ["Походная наковальня", "it_whetstone"], "lore": ["Камень умений", "it_book"]}
## Круглая карта у края: крутится вместе со взглядом.
var wide := 160.0              ## сколько метров от середины до края листа
var mland := ColorRect.new()
var sheet := MapView.new()
func _minimap(w: World, me: Player, s: Vector2) -> void:
	var c := Vector2(s.x - 124, 122); var r := 92.0; var see := 62.0; var mp := Vector2(me.global_position.x, me.global_position.z); var ang := me.yaw; var k := see / r; wide = w.level.map_r()
	if not (mland.material is ShaderMaterial) or (mland.material as ShaderMaterial).get_shader_parameter("hmap") != w.level.map_h: mland.material = MapView.paint(w.level); mland.material.set_shader_parameter("disc", 1.0); mland.material.set_shader_parameter("span", see)
	mland.position = c - Vector2(r, r); mland.size = Vector2(r, r) * 2.0; mland.material.set_shader_parameter("center", mp); mland.material.set_shader_parameter("rot", -ang)
	var at := func(p: Vector2) -> Vector2: return (p - mp).rotated(ang) / k
	for th in w.things:
		if th.used or th.kind not in ["chest", "trophy"] or not th.awake: continue
		var q: Vector2 = at.call(Vector2(th.global_position.x, th.global_position.z)); if q.length() < r - 8.0 and q.length() * k < 34.0: rhomb(c + q, 4.0, Color("ffc861"))
	for l in w.loots: if l.big(): var q: Vector2 = at.call(Vector2(l.global_position.x, l.global_position.z)); if q.length() < r - 6.0: cv.draw_circle(c + q, 3.5, l.col())
	for e in w.elist:
		if e.dead or e.hidden or e.friend() or e.def.ai == "static" or (e.asleep and w.me.eagle <= 0.0): continue
		var q: Vector2 = at.call(Vector2(e.global_position.x, e.global_position.z)); if q.length() < r - 5.0: cv.draw_circle(c + q, 2.6 if e.big < 1.3 else 5.0, Color(1, 0.32, 0.22, 0.95))
	cv.draw_arc(c, r + 3.0, 0, TAU, 64, Color("a8834a"), 3.0, true)
	for sp: Array in _spots(w):
		var q: Vector2 = at.call(sp[0]); var far := q.length() > r - 12.0; if far and not sp[4]: continue
		if far: q = q.normalized() * (r + 2.0)
		if sp[3] != "" and Deco.icon(sp[3]): cv.draw_circle(c + q, 12.0 if sp[4] else 10.0, Color(0.03, 0.04, 0.07, 0.85)); cv.draw_arc(c + q, 12.0 if sp[4] else 10.0, 0, TAU, 20, sp[2], 1.6, true); var z := 22.0 if sp[4] else 18.0; ic(sp[3], Rect2(c + q - Vector2(z, z) * 0.5, Vector2(z, z)))
		else: rhomb(c + q, 8.0, sp[2])
	for h: Hero in w.heroes.values(): if h != me and not h.dead: var q: Vector2 = at.call(Vector2(h.global_position.x, h.global_position.z)); q = q.limit_length(r - 4.0); cv.draw_circle(c + q, 5.5, Color(0, 0, 0, 0.7)); cv.draw_circle(c + q, 4.0, Color("7dff9a") if h.ok() else Color("ff6a5a"))
	var tri := PackedVector2Array([c + Vector2(0, -9), c + Vector2(6.5, 7), c + Vector2(0, 3.5), c + Vector2(-6.5, 7)]); cv.draw_colored_polygon(tri, Color.WHITE)
	var n := Vector2(0, -1).rotated(ang) * (r + 3.0); tx(c + n + Vector2(0, 6), "С", 17, Deco.GOLD, H, 1, 5); tx(Vector2(c.x - r - 2, c.y + r + 6), Controls.label("map"), 14, Deco.DIM, B, 1, 3)
## Вся земля на листе: тропы, места и всё, что артель уже нашла.
const SITE_NAME := {"camp": "Стан", "village": "Деревня", "graves": "Погост", "stones": "Камни", "ruins": "Руины", "fort": "Городок", "work": "Промысел"}
func _bigmap(w: World, me: Player, mv: MapView) -> void:
	var a := map_a; var b := mv.box; var see := b.grow(-6.0); var k := b.size.x * 0.5 / mv._span(); var used: Array[Rect2] = []
	for q: Dictionary in w.level.pois.get("site", []):
		var p := mv.at(q.p); if see.grow(-20.0).has_point(p): _place(p, String(q.k), clampf(k * 3.0, 8.5, 15.0), a); if mv.zoom > 1.7: tx(p + Vector2(0, clampf(k * 5.0, 14.0, 30.0) + 12.0), SITE_NAME.get(q.k, ""), 16, Color(Color("e8dcc0"), a), R, 1, 5)
	var ch := 0; var op := 0
	for th in w.things:
		if th.kind != "chest": continue
		ch += 1; if th.used: op += 1
		var p := mv.at(Vector2(th.global_position.x, th.global_position.z)); if th.seen and see.has_point(p): rhomb(p, 7.0 if not th.used else 4.0, Color(0.05, 0.04, 0.05, a)); rhomb(p, 5.0 if not th.used else 2.5, Color(Color("ffc861") if not th.used else Color("8a8070"), a))
	for l in w.loots: if l.big(): var p := mv.at(Vector2(l.global_position.x, l.global_position.z)); if see.has_point(p): cv.draw_circle(p, 6.0, Color(0.05, 0.04, 0.05, a)); cv.draw_circle(p, 4.2, Color(l.col(), a))
	var spots := _spots(w); spots.sort_custom(func(x: Array, y: Array) -> bool: return x[4] and not y[4])
	for sp: Array in spots:
		var q := mv.at(sp[0]); var z := 40.0 if sp[4] else 30.0
		if not see.has_point(q):
			if not sp[4]: continue
			q = q.clamp(see.position + Vector2(24, 24), see.end - Vector2(24, 24))
		cv.draw_circle(q, z * 0.56, Color(0.03, 0.04, 0.07, 0.92 * a)); cv.draw_arc(q, z * 0.56, 0, TAU, 32, Color(sp[2], a), 2.4, true)
		if sp[3] != "" and Deco.icon(sp[3]): ic(sp[3], Rect2(q - Vector2(z, z) * 0.5, Vector2(z, z)), Color(1, 1, 1, a))
		else: rhomb(q, 11.0, Color(sp[2], a))
		if sp[1] == "": continue
		var fs := 19 if sp[4] else 17; var tw := B.get_string_size(sp[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x # подпись ищет место, где не ляжет на чужую
		for o: Vector2 in [Vector2(0, z * 0.56 + 18), Vector2(0, -z * 0.56 - 8), Vector2(tw * 0.5 + z * 0.56 + 6, 6), Vector2(-tw * 0.5 - z * 0.56 - 6, 6)]:
			var rc := Rect2(q + o - Vector2(tw * 0.5, fs * 0.8), Vector2(tw, fs)); if not b.encloses(rc) or used.any(func(u: Rect2) -> bool: return u.intersects(rc)): continue
			used.append(rc); tx(q + o, sp[1], fs, Color(sp[2], a), B, 1, 6); break
		used.append(Rect2(q - Vector2(z, z) * 0.5, Vector2(z, z)))
	for h: Hero in w.heroes.values():
		if h == me: continue
		var q := mv.at(Vector2(h.global_position.x, h.global_position.z)).clamp(see.position, see.end); cv.draw_circle(q, 9.0, Color(0.03, 0.04, 0.07, a)); cv.draw_circle(q, 6.5, Color(Color("7dff9a") if h.ok() else Color("ff6a5a"), a)); tx(q + Vector2(0, 26), h.hname, 17, Color(Deco.CREAM, a), B, 1, 6)
	var m := mv.at(Vector2(me.global_position.x, me.global_position.z))
	for g: Array in [[1.45, Color(0.03, 0.04, 0.07, a)], [1.0, Color(1, 1, 1, a)]]:
		var tri := PackedVector2Array(); for o: Vector2 in [Vector2(0, -15), Vector2(10.5, 11), Vector2(0, 5), Vector2(-10.5, 11)]: tri.append(m + ((o - Vector2(0, 1)) * float(g[0])).rotated(-me.yaw))
		cv.draw_colored_polygon(tri, g[1])
	# слева: что за земля, что делать, что осталось
	var x := maxf(b.position.x - 372.0, 26.0); var y := b.position.y + 34.0; var ob: Dictionary = Data.OBJECTIVES.get(w.obj.get("k", ""), {}); tx(Vector2(x, y), Data.BIOMES[w.desc.biome].name, 36, Color(Deco.CREAM, a), T, 0, 8); tx(Vector2(x, y + 30), "%s · %s" % [Level.RELIEF_NAME.get(w.level.relief, ""), Game.stage_label()], 19, Color(Deco.DIM, a), B, 0, 4)
	y += 76.0; if int(w.obj.get("act", 0)) > 0 and not ob.is_empty(): tx(Vector2(x, y), ob.name, 24, Color(Deco.GOLD, a), B, 0, 5); y += 34.0
	for q: Array in [["Сундуки", "%d из %d" % [op, ch], Color("ffc861")], ["Гроши", str(me.st.gold), Color("ffd65a")]]: if ch > 0: rhomb(Vector2(x + 8, y - 6), 6.0, Color(q[2], a)); tx(Vector2(x + 24, y), "%s: %s" % [q[0], q[1]], 21, Color(Deco.CREAM, a), B, 0, 5); y += 29.0
	y += 14.0
	for q: Array in [["тропа", Color(w.level.look.path[1]).lightened(0.14)], ["обрыв, не взойти", Color(w.level.look.rock[1])]] + ([["вода", Color("3a9ab2")]] if w.level.water_y > -50.0 else []) + ([["лава", Color("ff8a24")]] if w.level.lava_y > -50.0 else []): cv.draw_rect(Rect2(x, y - 14, 16, 16), Color(q[1], a)); cv.draw_rect(Rect2(x, y - 14, 16, 16), Color(0.03, 0.04, 0.07, a), false, 2.0); tx(Vector2(x + 24, y), q[0], 18, Color(Deco.DIM, a), R, 0, 4); y += 25.0
	y += 16.0; if not Controls.pad: tx(Vector2(x, y), "Колесо мыши: ближе и дальше", 18, Color(Deco.DIM, a), B, 0, 4); y += 25.0
	tx(Vector2(x, y), "%s: закрыть карту" % Controls.label("map"), 18, Color(Deco.DIM, a), B, 0, 4)
	tx(Vector2(b.get_center().x, b.position.y + 24), "С", 24, Color(Deco.GOLD, a), H, 1, 7); var mt := 50.0 if mv.zoom < 2.0 else 20.0; var e := b.end - Vector2(22, 20); cv.draw_line(e, e - Vector2(mt * k, 0), Color(0.03, 0.04, 0.07, a), 7.0); cv.draw_line(e, e - Vector2(mt * k, 0), Color(Deco.CREAM, a), 3.0); tx(e - Vector2(mt * k * 0.5, 9), "%d м" % int(mt), 16, Color(Deco.CREAM, a), B, 1, 5)
## Значок места: чем занята поляна.
func _place(p: Vector2, k: String, z: float, a: float) -> void:
	var f := Color(Color("e8dcc0"), 0.92 * a); var d := Color(0.075, 0.06, 0.055, a)
	var poly := func(l: Array) -> void:
		var v := PackedVector2Array(); for q: Vector2 in l: v.append(p + q * z)
		cv.draw_colored_polygon(v, f); v.append(v[0]); cv.draw_polyline(v, d, 1.6, true)
	match k:
		"village": for o: Vector2 in [Vector2(-0.8, 0.2), Vector2(0.75, 0.5), Vector2(0.1, -0.7)]: poly.call([o + Vector2(-0.45, 0.35), o + Vector2(-0.45, -0.1), o + Vector2(0, -0.55), o + Vector2(0.45, -0.1), o + Vector2(0.45, 0.35)])
		"camp": for o: Vector2 in [Vector2(-0.55, 0.1), Vector2(0.6, 0.25)]: poly.call([o + Vector2(-0.6, 0.45), o + Vector2(0, -0.65), o + Vector2(0.6, 0.45)])
		"fort": poly.call([Vector2(-0.9, 0.7), Vector2(-0.9, -0.7), Vector2(-0.45, -0.7), Vector2(-0.45, -0.35), Vector2(-0.2, -0.35), Vector2(-0.2, -0.7), Vector2(0.2, -0.7), Vector2(0.2, -0.35), Vector2(0.45, -0.35), Vector2(0.45, -0.7), Vector2(0.9, -0.7), Vector2(0.9, 0.7)])
		"graves": for o: Vector2 in [Vector2(-0.7, 0.2), Vector2(0.7, 0.3), Vector2(0, -0.4)]: for g: Array in [[d, 4.5], [f, 2.0]]: cv.draw_line(p + (o + Vector2(0, -0.5)) * z, p + (o + Vector2(0, 0.5)) * z, g[0], g[1]); cv.draw_line(p + (o + Vector2(-0.3, -0.2)) * z, p + (o + Vector2(0.3, -0.2)) * z, g[0], g[1])
		"stones": for i in 6: var o := p + Vector2.from_angle(i * TAU / 6.0) * z * 0.85; cv.draw_circle(o, z * 0.26 + 1.5, d); cv.draw_circle(o, z * 0.26, f)
		"ruins": poly.call([Vector2(-0.9, 0.6), Vector2(-0.9, -0.6), Vector2(-0.5, -0.2), Vector2(-0.1, -0.5), Vector2(0.25, 0.05), Vector2(0.9, 0.1), Vector2(0.9, 0.6)])
		"work": poly.call([Vector2(-0.7, 0.7), Vector2(-0.15, -0.8), Vector2(0.15, -0.8), Vector2(0.7, 0.7)])

## Кто сейчас говорит вживую: волны у головы друга, свой огонёк микрофона слева внизу.
func _voices(w: World, s: Vector2) -> void:
	if Net.count() < 2: return
	for h: Hero in w.heroes.values():
		if h == w.me: continue
		var l := Talk.talking(h.peer); if l <= 0.0: continue
		var p := proj(h.eye() + Vector3(0, 1.0, 0)); if p.x > -999: _waves(p, l, 1.0)
	var y := 40.0
	for h: Hero in w.heroes.values():
		if h == w.me: continue
		var l := Talk.talking(h.peer); if l > 0.0: _waves(Vector2(52 + B.get_string_size(h.hname, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x, y - 6), l, 0.8)
		y += 46.0
	var m := Vector2(46, s.y - 176)
	if Talk.live: _mic_icon(m, Color("8dff9a")); _waves(m + Vector2(14, 0), Talk.level, 1.0); tx(m + Vector2(44, 6), "Вас слышат", 19, Color("b8ffc0"), B)
	elif Talk.denied or Talk.dead_mic(): _mic_icon(m, Color("ff8a7a")); tx(m + Vector2(22, 6), "Микрофон молчит", 19, Color("ff9a8a"), B)
	elif int(Save.opt("vmode")) == 1 and (w.desc.kind in ["hub", "rest"] or w.time < 14.0): _mic_icon(m, Deco.DIM); tx(m + Vector2(22, 6), "%s: говорить · %s: эмоции" % [Controls.label("voice"), Controls.label("emote")], 19, Deco.DIM, B)
func _mic_icon(p: Vector2, c: Color) -> void:
	cv.draw_circle(p + Vector2(0, -6), 5.0, c); cv.draw_rect(Rect2(p.x - 5, p.y - 6, 10, 7), c); cv.draw_circle(p + Vector2(0, 1), 5.0, c); cv.draw_arc(p + Vector2(0, 0), 9.0, 0.1, PI - 0.1, 12, c, 2.0); cv.draw_line(p + Vector2(0, 9), p + Vector2(0, 13), c, 2.0)
func _waves(p: Vector2, l: float, k: float) -> void:
	for i in 3: var r := (6.0 + i * 5.5) * k; cv.draw_arc(p, r, -0.75, 0.75, 9, Color("8dff9a", clampf(l * 3.2 - i * 0.55, 0.12, 1.0)), 2.6 * k, true)
func _team(w: World, s: Vector2) -> void:
	var y := 40.0
	for h: Hero in w.heroes.values():
		if h == w.me: continue
		tx(Vector2(36, y), h.hname, 19, Color("ff7a6a") if h.down or h.dead else Deco.CREAM, B); var v := 0.0 if h.down or h.dead else h.hpr; bar(Rect2(38, y + 8, 150, 9), v, v, Color("ff7a58"), Color("b0342a"), Color(0.03, 0.04, 0.07, 0.75), 3.0)
		if h.down: tx(Vector2(200, y + 17), "пал", 17, Color("ff7a6a"), B)
		elif h.dead: tx(Vector2(200, y + 17), "ждёт", 17, Deco.DIM, B)
		y += 46.0
	if Net.mode == "host" and w.desc.kind in ["hub", "park"]: _codes(s)
## Лихо похода: полоса ступеней ползёт влево, как стрелка часов.
func _menace(p: Vector2) -> void:
	var e := Game.ed(); var k := Data.menace_tier(e); var W := 200.0; var r := Rect2(p.x - W, p.y, W, 15); var px := 34.0 # точек на единицу лиха
	cv.draw_rect(r.grow(3), Color(0.03, 0.04, 0.07, 0.8)); var mid := r.position.x + 46.0
	for i in Data.MENACE.size():
		var a: float = mid + (float(Data.MENACE[i][1]) - e) * px; var b: float = mid + ((float(Data.MENACE[i + 1][1]) if i + 1 < Data.MENACE.size() else e + 9.0) - e) * px; if i == 0: a = r.position.x
		a = clampf(a, r.position.x, r.end.x); b = clampf(b, r.position.x, r.end.x)
		if b - a > 0.5: cv.draw_rect(Rect2(a, r.position.y, b - a - 1.0, r.size.y), Color(Data.MENACE[i][2], 0.95 if i == k else 0.42))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(mid - 6, r.position.y - 6), Vector2(mid + 6, r.position.y - 6), Vector2(mid, r.position.y + 5)]), Color.WHITE); cv.draw_line(Vector2(mid, r.position.y), Vector2(mid, r.end.y), Color.WHITE, 2.0)
	tx(Vector2(p.x, p.y + 35), String(Data.MENACE[k][0]) + (" · отдых" if Game.run.get("ease", false) else ""), 19, (Data.MENACE[k][2] as Color).lightened(0.2), T, 2, 5)

func _boss(s: Vector2) -> void:
	boss_a = minf(boss_a + ldt * 0.8, 1.0); var c := s.x * 0.5; var W := 720.0; var v := clampf(boss_e.hp / boss_e.max_hp, 0, 1); boss_lag = maxf(move_toward(boss_lag, v, ldt * 0.18), v); var im := boss_e.immune
	var gd := boss_e.guard(); var nm: String = boss_e.def.name if not gd else "%s · %s" % ["Страж врат" if int(Game.world.obj.get("act", 0)) == 3 else "Лихо", Data.elite_name(boss_e.elite, boss_e.type) if boss_e.elite != "" else String(boss_e.def.name).to_lower()]
	if gd: W = 520.0
	var by := 0.0 if not gd else 82.0
	tx(Vector2(c, 52 + by), nm, 34 if not gd else 25, Color(Deco.CREAM, boss_a), T, 1, 9)
	if gd: bar(Rect2(c - W * 0.5 * boss_a, 62 + by, W * boss_a, 12), v, boss_lag, Color("ff5a3a"), Color("8a1a18")); return
	bar(Rect2(c - W * 0.5 * boss_a, 66, W * boss_a, 18), v, boss_lag, Color("ff5a3a") if not im else Color("b99aff"), Color("8a1a18") if not im else Color("5a3aa8")); for q: float in [0.33, 0.66]: cv.draw_line(Vector2(c + W * (q - 0.5), 63), Vector2(c + W * (q - 0.5), 87), Color("ffe0a0"), 2.0)
	var nt: String = (boss_e as Boss).hud_note() if boss_e is Boss else ""; if nt != "": tx(Vector2(c, 112), nt, 20, Color("d8b8ff"), B, 1)

## Остальные вожаки, когда их несколько: полосы поменьше, одна под другой.
var _bl := {}
func _bosses(s: Vector2) -> void:
	var y := 128.0; var c := s.x * 0.5; var W := 440.0
	for e in Game.world.elist:
		if e == boss_e or e.dead or not e.is_boss(): continue
		var v := clampf(e.hp / e.max_hp, 0, 1); var g := maxf(move_toward(float(_bl.get(e.id, 1.0)), v, ldt * 0.18), v); _bl[e.id] = g; tx(Vector2(c, y), e.def.name, 22, Deco.CREAM, T, 1, 7); bar(Rect2(c - W * 0.5, y + 8, W, 11), v, g, Color("ff5a3a") if not e.immune else Color("b99aff"), Color("8a1a18")); y += 46.0
func _enemy_bars(w: World) -> void:
	for e in w.elist:
		if e.dead or e.is_boss() or e.asleep: continue
		var see := w.me.eagle > 0.0; var rec := w.time - e.last_hit < 4.0 or e.big > 1.3 or e.type in ["idol", "heart", "egg", "pech", "star"]
		if not (rec or see): continue
		var top := e.global_position + Vector3(0, e.hgt + 0.35, 0); var d := cam.global_position.distance_to(top); if d > (55.0 if not see else 90.0): continue
		var p := proj(top); if p.x < -999: continue
		if see: rhomb(proj(e.aim_point()), clampf(120.0 / d, 5.0, 16.0), Color(1, 0.4, 0.25, 0.75), false)
		if not rec: continue
		var W := clampf(620.0 / maxf(d, 4.0), 26.0, 92.0) * (1.7 if e.big > 1.3 or e.type in ["idol", "heart"] else 1.0); var v := clampf(e.hp / e.max_hp, 0, 1); var r := Rect2(p.x - W * 0.5, p.y, W, 6); cv.draw_rect(r.grow(2), Color(0.02, 0.03, 0.05, 0.8)); cv.draw_rect(Rect2(r.position, Vector2(W * e.shown_hp, 6)), Color(1, 0.9, 0.7, 0.8)); cv.draw_rect(Rect2(r.position, Vector2(W * v, 6)), Color("ff5a3a") if not e.friend() else Color("ffd27a"))
		if e.elite != "" and d < 30.0: tx(p + Vector2(0, -7), ("Лихо · " if e.big > 1.3 else "") + Data.elite_name(e.elite, e.type), 16, Data.ELITES[e.elite].col, B, 1, 4)

func _mark(w: World, p: Vector3, s: Vector2, name: String, col: Color, icon: String = "") -> void:
	var d := w.me.global_position.distance_to(p); if d < 5.0: return
	var l := cam.global_transform.affine_inverse() * p; var q := cam.unproject_position(p); var m := 70.0; var off := l.z > 0.0 or not Rect2(Vector2(m, m), s - Vector2(m * 2, m * 2.4)).has_point(q)
	if off: var a := Vector2(l.x, -l.y * (1.0 if l.z < 0.0 else 0.3)); if a.length() < 0.01: a = Vector2.DOWN
	if off: var a2 := Vector2(l.x, -l.y * 0.4).normalized(); var h := s * 0.5 - Vector2(m, m * 1.25); var k := minf(h.x / maxf(absf(a2.x), 0.001), h.y / maxf(absf(a2.y), 0.001)); q = s * 0.5 + a2 * k
	var al := 0.9 if q.distance_to(s * 0.5) > 90.0 else 0.35
	if icon != "" and Deco.icon(icon): cv.draw_circle(q, 19.0, Color(0.03, 0.04, 0.07, 0.6 * al)); ic(icon, Rect2(q - Vector2(18, 18), Vector2(36, 36)), Color(1, 1, 1, al))
	else: rhomb(q, 9.0, Color(col, al)); rhomb(q, 13.0, Color(col, al * 0.7), false)
	tx(q + Vector2(0, 34), "%s %d м" % [name, int(d)] if name != "" else "%d м" % int(d), 16, Color(col, al), B, 1, 4)
func _markers(w: World, me: Player, s: Vector2, _c: Vector2) -> void:
	if w.desc.kind == "hub":
		if int(Save.p.runs) == 0:
			for th in w.things:
				if th.kind == "board": _mark(w, th.global_position + Vector3(0, 2.6, 0), s, "Доска походов", Deco.GOLD)
		return
	var gone := int(w.obj.get("act", 1)) == 0
	for sp: Array in _spots(w):
		if not sp[4] or (gone and w.time < 25.0 and me.global_position.distance_to(w.level.at(sp[0])) > 34.0): continue
		_mark(w, w.level.at(sp[0], 2.3), s, sp[1], sp[2], sp[3])
	if w.desc.kind == "boss":
		if w.portal_open: _mark(w, w.level.at(w.level.pois.portal, 2.2), s, "Врата", Color("6ff2e2"))
		for e in w.elist: if e.type == "egg" and not e.dead: _mark(w, e.center(), s, "яйцо", Color("c79aff"))
	for e in w.elist: if e.type in ["goblin", "star"] and not e.dead: _mark(w, e.center() + Vector3(0, 0.8, 0), s, e.def.name, Color("ffd23f"))
	for h: Hero in w.heroes.values(): if h != me and h.down: _mark(w, h.global_position + Vector3(0, 1.2, 0), s, h.hname, Color("ff6a5a"))
	for p: Dictionary in pings: _mark(w, p.p + Vector3(0, 0.6, 0), s, p.w, Color("ffe08a"))
	for th in w.things: if th.kind in ["shop", "altar", "cursed", "bell", "well", "chest", "trophy", "cage", "kurgan", "race", "tir", "luck", "mount", "brand", "stall", "mena", "spirit", "riddle", "timed", "torg", "spring", "anvil", "lore"] and not th.used and th.awake and th.global_position.distance_to(me.global_position) < 26.0 and me.use_t != th: var q := proj(th.global_position + Vector3(0, 2.6 if th.kind not in ["chest", "trophy"] else 1.4, 0)); if q.x > -999: rhomb(q, 4.0, Color("ffd98a", 0.55))

func _prompt(me: Player, s: Vector2, c: Vector2) -> void:
	var tt := ""; if Game.ui.modal() or big_map: return
	if me.use_t is Loot and is_instance_valid(me.use_t): _loot_card(me.use_t as Loot, c); return
	if me.use_h: tt = "Держите %s: поднять друга %s" % [Controls.label("use"), me.use_h.hname]
	elif me.use_t and is_instance_valid(me.use_t): tt = ("%s · %s" if me.use_t.hold_time() <= 0.0 else "Держите %s · %s") % [Controls.label("use"), me.use_t.prompt()]
	elif me.carry != "": tt = "Несёте живой уголь · %s: бросить" % Controls.label("fire")
	if tt == "": return
	var w := B.get_string_size(tt, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x; cv.draw_texture_rect(Deco.tex("shade"), Rect2(c.x - w * 0.75, c.y + 66, w * 1.5, 80), false); tx(Vector2(c.x, c.y + 114), tt, 23, Deco.CREAM, B, 1, 5); if me.hold > 0.0: cv.draw_arc(c, 34.0, -PI * 0.5, -PI * 0.5 + TAU * me.hold, 40, Deco.GOLD, 6.0, true)
## Карточка вещи, на которую смотрит герой.
func _loot_card(l: Loot, c: Vector2) -> void:
	var L := l.lines(); var W := 380.0; var rows := []
	for q: Array in L: for part: String in _wrap(q[0], 17, W - 34.0): rows.append([part, q[1]])
	var hh := 74.0 + rows.size() * 22.0; var r := Rect2(c.x + 70, c.y - 30, W, hh); cv.draw_rect(r, Color(0.04, 0.05, 0.08, 0.88)); cv.draw_rect(Rect2(r.position, Vector2(4, hh)), l.col()); cv.draw_rect(r, Color(l.col(), 0.35), false, 1.5)
	tx(r.position + Vector2(18, 31), l.prompt(), 24, l.col(), T, 0, 5)
	for i in rows.size(): tx(r.position + Vector2(18, 56 + i * 22), rows[i][0], 17, rows[i][1], B if i == 0 else R, 0, 3)
	tx(r.position + Vector2(18, hh - 12), "%s: взять" % Controls.label("use"), 17, Deco.GOLD, B, 0, 3)
func _wrap(s: String, z: int, w: float) -> Array:
	var out := []; var cur := ""
	for word_s: String in s.split(" "):
		var n := word_s if cur == "" else cur + " " + word_s
		if B.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w and cur != "": out.append(cur); cur = word_s
		else: cur = n
	if cur != "": out.append(cur)
	return out
