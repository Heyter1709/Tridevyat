class_name Loot
extends Node3D
## Добыча на земле: вылетает из сундука, скачет, ложится и ждёт хозяина. Почти вся она своя у каждого (lid 0); общее только то, что выпало из горшков и что положили друзья.
var w: World
var kind := ""                 ## coin, heart, potion, ember, item, weapon, spell
var id := ""
var n := 1
var wp := {}
var vel := Vector3.ZERO
var rest := false
var used := false
var lid := 0                   ## номер общей вещи; 0: лежит только у меня
var _ask := -9.0
var age := 0.0
var delay := 0.35              ## раньше этого срока не подобрать: вещь должна успеть вылететь
var reach := 0.4
var mesh: Node3D
var _spin := Vector3.ZERO
var _hop := 0
var _s := 1.0
var _home := false
var _beam: MeshInstance3D
static var _bm := {}

func col() -> Color:
	match kind:
		"item": return Data.RARITY_COL[int(Data.ITEMS[id].r)]
		"weapon": return Data.RARITY_COL[int(wp.r)]
		"spell": return Data.SPELLS[id].color
		"diva": return Goods.DIVA_COL
		"potion": return Color("ff7a8a")
		"heart": return Color("7dff9a")
		"ember": return Color("ff8a3a")
	return Color("ffd23f")
func big() -> bool: return kind in ["item", "weapon", "spell", "diva"]
func rar() -> int: return int(Data.ITEMS[id].r) if kind == "item" else (int(wp.r) if kind == "weapon" else (3 if kind == "diva" else 2))
func cursed() -> bool: return kind == "item" and rar() == 6

func build() -> void:
	var m := {"coin": "p_coin", "heart": "p_heartfruit", "potion": "it_livingwater", "ember": "p_ember", "item": "it_" + id, "diva": "it_" + id, "spell": "it_book"}.get(kind, "") as String
	if kind == "weapon": m = Data.WEAPONS[wp.id].model
	if not Models.has(m): m = "p_coin"
	mesh = Models.inst(m); add_child(mesh); var bx := _box(mesh); var sz := maxf(bx.size.x, maxf(bx.size.y, bx.size.z)); var want := {"coin": 0.3, "heart": 0.42, "potion": 0.5, "ember": 0.34, "item": 0.62, "diva": 0.72, "spell": 0.62, "weapon": 1.15}[kind] as float; _s = want / maxf(sz, 0.05); mesh.scale = Vector3.ONE * _s; mesh.position = -bx.get_center() * _s + Vector3(0, want * 0.5, 0); delay = 0.55 if big() else 0.4
	_spin = Vector3(randf_range(-9, 9), randf_range(-9, 9), 0)
	if big():
		var c := col(); var rr := rar() if not cursed() else 3; _beam = MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.02; cy.bottom_radius = 0.17 + 0.05 * mini(rr, 4); cy.height = 2.2 + 1.4 * rr; cy.radial_segments = 10; cy.rings = 1; cy.cap_top = false; cy.cap_bottom = false; _beam.mesh = cy; _beam.position.y = cy.height * 0.5; _beam.material_override = _beam_mat(c); _beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _beam.visible = false; add_child(_beam)
		if rar() >= 1: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = 1.0 + 0.5 * rr; l.omni_range = 3.5 + rr; l.position.y = 0.9; l.distance_fade_enabled = true; l.distance_fade_begin = 30.0; add_child(l)
static func _beam_mat(c: Color) -> StandardMaterial3D:
	var k := c.to_html()
	if not _bm.has(k): var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.distance_fade_min_distance = 1.6; m.distance_fade_max_distance = 6.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_color = Color(c.r * 0.9, c.g * 0.9, c.b * 0.9, 0.55); var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color(1, 1, 1, 1)); var t := GradientTexture2D.new(); t.gradient = g; t.fill_from = Vector2(0, 0); t.fill_to = Vector2(0, 1); t.width = 4; t.height = 64; m.albedo_texture = t; m.disable_fog = true; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; _bm[k] = m
	return _bm[k]
static func _box(nd: Node3D) -> AABB:
	var out := AABB(); var first := true
	for m in Models.meshes(nd):
		var t := Transform3D(); var q: Node = m
		while q != nd and q is Node3D: t = (q as Node3D).transform * t; q = q.get_parent()
		var b := t * m.get_aabb(); out = b if first else out.merge(b); first = false
	return out

var _free := false
func step(dt: float) -> void:
	age += dt; var me := w.me; var p := global_position
	if _home:
		var to := me.global_position + Vector3(0, 0.9, 0) - p; var l := to.length(); vel = vel.lerp(to / maxf(l, 0.01) * minf(10.0 + age * 14.0, 34.0), 1.0 - exp(-dt * 11.0)); global_position += vel * dt
		if l < 0.75 or age > 6.0: take(); if not used and age > 3.0: _home = false; age = 0.0; rest = false; _hop = 0
		return
	if not rest:
		vel.y -= 19.0 * dt; p += vel * dt; var g := maxf(w.level.height(p.x, p.z), w.level.water_y); var v := Vector2(p.x, p.z)
		if p.y <= g + 0.02:
			p.y = g + 0.02
			if _hop < (3 if kind == "coin" else 1) and vel.y < -2.0:
				_hop += 1; vel = Vector3(vel.x * 0.55, -vel.y * 0.42, vel.z * 0.55)
				if kind == "coin" and _hop == 1 and randf() < 0.3: Sfx.at("coin", p, -14.0, randf_range(0.9, 1.3))
			else: rest = true; vel = Vector3.ZERO; _land()
		if w.level.walkable(v): _free = true
		elif _free: vel.x *= 0.2; vel.z *= 0.2 # из самого сундука вылетает свободно, а дальше стен не проходит
		global_position = p; mesh.rotation += _spin * dt
	else:
		if _roll != Vector2.INF:
			var v := Vector2(p.x, p.z).move_toward(_roll, dt * 7.0); global_position = Vector3(v.x, maxf(w.level.height(v.x, v.y), w.level.water_y) + 0.02, v.y); if v.is_equal_approx(_roll): _roll = Vector2.INF
		if big(): mesh.rotation = Vector3(0.0 if kind != "weapon" else 0.12, mesh.rotation.y + dt * 1.5, 0); mesh.position.y = lerpf(mesh.position.y, 0.95 + sin(age * 2.2) * 0.1, 0.12)
		elif kind != "coin": mesh.rotation = Vector3(0, mesh.rotation.y + dt * 2.0, 0); mesh.position.y = lerpf(mesh.position.y, 0.4 + sin(age * 2.6) * 0.07, 0.15)
	if kind == "item" and not cursed() and lid == 0 and rest and age > delay and me.ok() and me.global_position.distance_to(p) < 2.1 and id not in me.st.full(): take(); if used: return # своя вещь сама прыгает в суму
	if age > delay and me.ok() and not big():
		var d := me.global_position.distance_to(global_position); var need := kind == "coin" or kind == "ember" or (kind == "heart" and me.st.hp < me.st.max_hp() * 0.92) or (kind == "potion" and me.st.potions < RunState.POTIONS)
		if need and d < (5.0 if kind != "heart" else 3.4) or auto_home and age > 0.55: _home = true; age = 0.0
var auto_home := false
var _roll := Vector2.INF       ## вещь на круче скатывается туда, куда можно дойти
func _land() -> void:
	var v := Vector2(global_position.x, global_position.z)
	if big() and w.desc.kind == "stage" and not w.level.walkable(v): var c := w.level._near(w.level.cell(v), 24); if c.x >= 0: _roll = w.level.grid.get_point_position(c)
	mesh.rotation = Vector3(0, randf() * TAU, 0) if kind != "coin" else Vector3(PI * 0.5 * float(randi() % 2) + randf_range(-0.2, 0.2), randf() * TAU, 0)
	if _beam: _beam.visible = true; Vfx.ring(global_position, 1.3 + 0.4 * mini(rar(), 4), col(), 0.45); Sfx.at("item%d" % clampi(rar(), 0, 3), global_position, -10.0, 1.3)

func usable() -> bool: return big() and not used and age > delay
func hold_time() -> float: return 0.0
func prompt() -> String:
	match kind:
		"item": return Data.ITEMS[id].name
		"diva": return Goods.DIVA[id].name
		"weapon": return Data.weapon_title(wp)
		"spell": return Data.SPELLS[id].name
	return ""
## Подробности для карточки у прицела: [строка, цвет]
func lines() -> Array:
	match kind:
		"diva":
			var o: Array = [["Диковина · отдыхает %d с" % int(Goods.DIVA[id].cd), col()], [Goods.DIVA[id].text, Color("f4e8cf")], ["в ход: %s" % Controls.label("diva"), Color("8fe08a")]]
			if w.me.st.act != "": o.append(["вместо «%s»" % Goods.DIVA[w.me.st.act].name, Color("ffb08a")])
			return o
		"item":
			var o: Array = [[Data.RARITY[rar()] + (" · есть %d из %d" % [int(w.me.st.items.get(id, 0)), Data.item_max(id)] if int(w.me.st.items.get(id, 0)) > 0 or Data.item_max(id) < 4 else ""), col()], [Data.item_text(id, 1), Color("f4e8cf")]]; var nt := Goods.note(id, w.me.st)
			if nt != "": o.append([nt, Color("ffd98a")])
			if cursed(): o.append(["сила за плату: сама в суму не прыгнет", Color("ff8ab0")])
			return o
		"weapon":
			if wp.id == "palka": return [[Data.RARITY[rar()] + " · урон в секунду: да", col()], ["Палка. Вроде бы.", Color("f4e8cf")]]
			var o: Array = [[Data.RARITY[rar()] + " · урон в секунду %d" % roundi(Data.dps(wp)), col()]]; var cur: Dictionary = w.me.st.weapons[w.me.st.cur]; var d := Data.dps(wp) - Data.dps(cur); var aff: Array = (wp.aff as Array).map(func(a: String) -> String: return Data.describe(Data.AFFIXES[a].mods)); if aff.size() > 0: o.append([", ".join(aff), Color("f4e8cf")])
			if w.me.st.weapons.size() > 1 and cur.id == "palka": o.append(["вместо палки. Точно?", Color("ff8a6a")])
			elif w.me.st.weapons.size() > 1: o.append(["вместо «%s»: %s%d урона в секунду" % [Data.WEAPONS[cur.id].name, "+" if d >= 0 else "−", absi(roundi(d))], Color("8fe08a") if d >= 0 else Color("ff8a6a")])
			else: o.append(["во вторую руку", Color("8fe08a")])
			return o
		"spell": return [["Заговор", col()], [Data.SPELLS[id].text, Color("f4e8cf")]]
	return []
func use() -> void: take()
func take() -> void:
	if used or w.time < _ask: return
	if kind == "item" and id in w.me.st.full(): Game.ui.toast("«%s»: больше %d в одни руки не взять" % [Data.ITEMS[id].name, Data.item_max(id)]); Sfx.play("deny"); _ask = w.time + 0.5; Voice.note("limit", w.me, 0.6); return
	if lid > 0: _ask = w.time + 0.8; Net.req("take", [lid])
	else: got()
## Вещь досталась другому.
func lost(h: Hero) -> void:
	used = true; if big(): Vfx.burst("magic", global_position + Vector3(0, 0.8, 0), col(), 0.6)
	if h and big(): Game.ui.toast("%s: %s" % [h.hname, prompt()])
	if kind == "ember": Game.run.embers = int(Game.run.get("embers", 0)) + n
func got() -> void:
	if used: return
	var me := w.me; var st := me.st; var ui := Game.ui; var p := global_position + Vector3(0, 0.8, 0)
	match kind:
		"coin": st.gold += n; ui.hud.gold_pop(n); Sfx.play("coin", -12.0, 1.0 + randf() * 0.25)
		"ember": Game.run.embers = int(Game.run.get("embers", 0)) + n; ui.toast("Угли для Древа: +%d" % n); Sfx.play("coin", -6.0, 0.7)
		"heart": me.heal(8.0 + st.max_hp() * 0.06); Sfx.play("potion", -8.0, 1.3)
		"potion": st.potions += 1; ui.toast("Зелье: %d" % st.potions); Sfx.play("potion", -4.0)
		"item":
			Voice.item(id, rar(), me)
			st.add_item(id); me.refresh_orbs(); ui.item_card(id); Sfx.play("item%d" % mini(rar(), 3)); Vfx.burst("magic", p, col(), 0.8)
		"diva":
			if st.act != "": w.drop("diva", p, {"id": st.act}, me.look() * 2.5 + Vector3(0, 3.0, 0))
			st.act = id; st.act_cd = 0.0; ui.toast("%s: %s" % [Goods.DIVA[id].name, Controls.label("diva")]); Sfx.play("item3"); Vfx.burst("magic", p, col(), 1.0)
		"weapon":
			var old := {}
			if st.weapons.size() > 1: old = st.weapons[st.cur]; st.set_weapon(st.cur, wp)
			else: st.set_weapon(1, wp); st.cur = 1
			me.equip(); ui.toast(Data.weapon_title(wp)); Sfx.play("item%d" % clampi(rar(), 0, 3)); if not old.is_empty(): Net.req("drop", [p, old, me.look() * 2.5 + Vector3(0, 3.0, 0)])
			if wp.id == "palka": me._said = -9.0; me.talk("stick_get")
			else: Voice.note("weapon", me, 0.6)
		"spell":
			if st.spells.size() < 2: st.spells.append({"id": id, "lvl": 0}); ui.toast("Новый заговор: %s" % Data.SPELLS[id].name)
			else: Panels.spell(ui, id)
			Sfx.play("item2")
	used = true
func gone() -> bool: return used
