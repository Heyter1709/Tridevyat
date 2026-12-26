class_name Thing
extends Node3D
## То, с чем можно что-то сделать: сундук, алтарь, колодец, жаровня, лавка, врата, клетка, жители Заставы.
var w: World
var kind := ""
var key := ""
var info := {}
var used := false
var seen := false               ## рядом уже кто-то проходил: место есть на карте
var is_open := false
var reach := 0.0
var mesh: Node3D
var lit: OmniLight3D
var fx: Node3D
var uses := 0
var deed := -1                  ## номер побочного дела, если вещь его часть
var main := false               ## часть главного дела: спит, пока оно не началось
var awake := true
var stock: Array = []           ## товар лавки, свой у каждого
var rerolls := 0                ## сколько раз кот уже раскладывал заново
const ROLLS := 3
var glow := 0.0                 ## вспышка поющего камня
var fill := 0.0                 ## заполнение печати
var _t := 0.0
var _lid: Node3D
var _lidv := 0.0
var _shake := 0.0
var _extra: Node3D
var _mt: ShaderMaterial
const MODEL := {"chest": "p_chest", "cases": "p_chest_c", "trophy": "p_chest", "cursed": "p_chest_c", "altar": "p_altar", "well": "p_well", "bell": "p_bell", "shop": "p_wagon", "urn": "p_urn", "feather": "p_feather", "beacon": "p_brazier", "cage": "p_cage", "kurgan": "p_kurgan", "race": "p_banner", "tir": "p_target", "stone": "p_menhir", "coal": "p_coal", "furnace": "p_brazier", "seal": "p_seal", "portal": "p_portal", "dummy": "h_dummy", "luck": "p_luck", "mount": "p_mount", "brand": "p_brand", "stall": "p_stall", "mena": "p_mena", "spirit": "p_spiritcage", "timed": "p_chest", "torg": "p_hand", "spring": "p_well", "anvil": "p_anvil", "lore": "p_lore", "churok": "p_churok", "riddle": "p_stump_g", "repka": "p_repka", "plyas": "p_plyas", "ryba": "p_ryba", "banya": "p_banya", "pot": "p_pot"}
const SOLID := {"chest": "h", "cases": "h", "trophy": "h", "cursed": "h", "altar": "h", "well": "h", "bell": "h", "shop": "t", "beacon": "h", "cage": "h", "kurgan": "t", "tir": "h", "stone": "h", "furnace": "h", "portal": "t", "luck": "h", "mount": "h", "brand": "h", "stall": "t", "mena": "h", "spirit": "h", "timed": "h", "torg": "h", "spring": "h", "anvil": "h", "lore": "h", "churok": "h", "riddle": "h", "repka": "h", "plyas": "h", "banya": "t", "pot": "h"}
const BLOCK := {"shop": 2.4, "bell": 1.2, "well": 1.3, "kurgan": 3.6, "cage": 1.5, "beacon": 1.1, "furnace": 1.3, "stall": 1.7, "mount": 1.4, "mena": 1.2, "spring": 1.3, "repka": 2.4, "plyas": 1.0, "banya": 3.0}

func build() -> void:
	var r := RandomNumberGenerator.new(); r.seed = int(w.desc.seed) + key.hash(); rotation.y = atan2(global_position.x, global_position.z) + (r.randf() - 0.5) if kind not in ["portal", "shop"] else atan2(global_position.x, global_position.z); var hub: bool = w.desc.kind == "hub"
	match kind:
		"chest": _model(); _light(Color("ffc861"), 1.3, 5.0)
		"trophy": _model(); mesh.scale = Vector3.ONE * 1.15; _light(Color("7dffb0"), 1.6, 6.0)
		"cursed": _model(); _light(Color("ff3a5a"), 2.4, 7.0)
		"altar": _model(); _light(Color("ff5a3a"), 2.0, 7.0); reach = 0.7
		"well": _model(); _light(Color("5fd8ff"), 1.8, 7.0); reach = 0.9
		"bell": _model(); _light(Color("ffd98a"), 2.0, 9.0); reach = 1.0
		"shop": _model(); _light(Color("ffc05a"), 3.4, 11.0); reach = 1.6; var c := Models.inst("npc_bayun"); add_child(c); c.position = Vector3(1.9, 0, 1.5); c.rotation.y = PI * 0.85; var n := Npc.new(); n.m = c; add_child(n)
		"urn": _model(); mesh.scale = Vector3.ONE * r.randf_range(0.85, 1.25)
		"feather": _model(); _light(Color("ff8a2a"), 3.4, 11.0); mesh.position.y = 1.1
		"beacon": _model(); mesh.scale = Vector3.ONE * 1.7; reach = 1.1; _light(Color("ff9a3a"), 0.4, 16.0); lit.position.y = 2.6
		"furnace": _model(); mesh.scale = Vector3.ONE * 2.0; reach = 1.4; _light(Color("ff9a3a"), 0.6, 13.0); lit.position.y = 2.8
		"coal": _model(); mesh.scale = Vector3.ONE * 1.5; _light(Color("ff6a1e"), 1.8, 6.0); reach = 0.3
		"cage": _model(); mesh.scale = Vector3.ONE * 1.25; reach = 1.1; _captive(r)
		"kurgan": _model(); reach = 3.2; _light(Color("9dffb0"), 1.8, 10.0); lit.position = Vector3(0, 1.6, -4.2)
		"race": _model(); mesh.scale = Vector3.ONE * 1.1; reach = 0.6; _light(Color("7fe0ff"), 1.6, 8.0)
		"tir": _model(); mesh.scale = Vector3.ONE * 1.2; reach = 0.7; _light(Color("ffd98a"), 1.4, 7.0)
		"stone": _model(true); reach = 0.7; _light(info.get("col", Color("4ff2e2")), 0.0, 9.0); lit.position.y = 1.8
		"seal": _model(true); mesh.scale = Vector3.ONE * 1.5; reach = -9.0; _light(Color("ffd98a"), 1.4, 12.0); lit.position.y = 2.4
		"track": _light(Color("ff5a6a"), 2.0, 8.0); reach = 0.4; _tracks(r)
		"portal":
			reach = 1.4
			if not hub: _model(); fx = Vfx.portal_node(1.6); add_child(fx); fx.position.y = 2.1; fx.visible = false; _light(Color("4ff2e2"), 0.0, 14.0)
		"luck": _model(); _light(Color("ffd94a"), 1.8, 7.0); reach = 0.7
		"mount": _model(); _light(Color("ff8a3a"), 2.0, 8.0); reach = 1.0
		"brand": _model(); _light(Color("ff4a3a"), 2.0, 8.0); reach = 0.9
		"stall": _model(); _light(Color("ffc05a"), 2.6, 9.0); reach = 0.9
		"mena": _model(); _light(Color("b26bff"), 2.0, 8.0); reach = 0.8; lit.position.y = 1.8
		"spirit": _model(); _light(Color("6fb8ff"), 2.2, 8.0); reach = 0.7
		"timed": _model(); mesh.scale = Vector3.ONE * 1.1; _light(Color("7fe0ff"), 2.0, 7.0); _extra = Models.inst("it_hourglass"); add_child(_extra); _extra.position.y = 1.5
		"torg": _model(); mesh.scale = Vector3.ONE * 0.85; _light(Color("9dff8a"), 2.2, 9.0); reach = 0.9; lit.position.y = 3.2
		"spring": _model(); _light(Color("7dffb0"), 2.2, 8.0); reach = 0.9
		"anvil": _model(); mesh.scale = Vector3.ONE * 1.25; _light(Color("ff9a4a"), 2.2, 8.0); reach = 0.6
		"lore": _model(); _light(Color("4ff2e2"), 2.2, 8.0); reach = 0.7
		"churok": _model(); _light(Color("ffd98a"), 3.0, 13.0); reach = -9.0; lit.position.y = 2.4
		"riddle": _model(); mesh.scale = Vector3.ONE * 1.3; _light(Color("ffd94a"), 1.8, 8.0); reach = 0.7; var c := Models.inst("npc_bayun"); add_child(c); c.position.y = 0.72; c.scale = Vector3.ONE * 0.8; var n := Npc.new(); n.m = c; add_child(n)
		"repka": _model(); _light(Color("ffe06a"), 2.0, 9.0); reach = 1.9; lit.position.y = 2.6
		"plyas": _model(); _light(Color("ff9ae0"), 2.2, 10.0); reach = 0.8; lit.position.y = 2.0; _pads()
		"ryba": _model(); _light(Color("5fd8ff"), 2.0, 9.0); reach = 2.2; _extra = mesh.find_child("float", true, false)
		"banya": _model(); _light(Color("ff9a4a"), 2.6, 10.0); reach = 2.7; lit.position.y = 1.6
		"pot": _model(); _light(Color("ffd98a"), 0.8, 4.0); reach = 0.4
		"idol": reach = 1.6
		"tree", "oak": reach = 1.2
		"cases": _model(); mesh.scale = Vector3.ONE * 1.25; _light(Color("ffb13d"), 2.6, 8.0); reach = 0.6
		"dummy": _model(); reach = -9.0
	if SOLID.has(kind) and mesh and not (kind == "portal" and hub):
		var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var cs := CollisionShape3D.new(); cs.shape = w.level._shape(MODEL[kind], SOLID[kind]); cs.scale = mesh.scale; b.add_child(cs); add_child(b)
		if kind != "portal": _block(BLOCK.get(kind, 0.9))
	elif kind not in ["feather", "seal", "idol"]: w.level._occupy(w.level.soft, Vector2(global_position.x, global_position.z), 0.75 if kind != "tree" else 1.7)
	if main: awake = false; visible = false; process_mode = Node.PROCESS_MODE_DISABLED
## Главное дело началось: вещь появляется на земле.
func wake() -> void:
	if awake: return
	awake = true; visible = true; process_mode = Node.PROCESS_MODE_INHERIT
	if used: return
	Vfx.ring(global_position, 5.0, Color("ffd98a"), 0.8); Vfx.burst("rise", global_position, Color("ffd98a"), 1.4)
func _block(r: float) -> void:
	var p := Vector2(global_position.x, global_position.z); var g := w.level.grid; var c := w.level.cell(p); var n := int(r / Level.CELL) + 2
	for y in range(-n, n + 1): for x in range(-n, n + 1): var q := c + Vector2i(x, y); if g.is_in_boundsv(q) and g.get_point_position(q).distance_to(p) < r + 0.6: g.set_point_solid(q)
func _model(own: bool = false) -> void:
	mesh = Models.inst(MODEL[kind], Models.prop_mat("thing")); add_child(mesh); _lid = mesh.find_child("lid", true, false)
	if own: _mt = (Models.prop_mat("thing") as ShaderMaterial).duplicate(); for m in Models.meshes(mesh): m.material_override = _mt
func _light(c: Color, e: float, r: float) -> void:
	lit = OmniLight3D.new(); lit.light_color = c; lit.light_energy = e; lit.omni_range = r; lit.position = Vector3(0, 1.4, 0.4); lit.distance_fade_enabled = true; lit.distance_fade_begin = 45.0; add_child(lit)
## Восемь плит плясового круга лежат на земле вокруг бубна.
func _pads() -> void:
	for i in 8:
		var q := Vector2(global_position.x, global_position.z) + Vector2.from_angle(i * TAU / 8.0) * 5.2; var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 1.45; c.bottom_radius = 1.6; c.height = 0.12; c.radial_segments = 20; c.rings = 1; m.mesh = c; var mt := StandardMaterial3D.new(); var cl: Color = Deeds.STONE_COL[i % 4]; mt.albedo_color = cl.darkened(0.55); mt.roughness = 0.85; mt.emission_enabled = true; mt.emission = cl; mt.emission_energy_multiplier = 0.12; m.material_override = mt; w.add_child(m); m.global_position = w.level.at(q, 0.03)
## Репка сидит в земле, растёт из неё, пока тянут, а вытянутая подпрыгивает и ложится на бок. Земляной вал остаётся на месте.
var _rp: Node3D
var _fall := -1.0
func _pull(dt: float) -> void:
	if _rp == null: _rp = mesh.find_child("body", true, false); _rp.position.y = -1.35
	if st_deed() < 3:
		_rp.position.y = lerpf(_rp.position.y, -1.35 + 1.25 * float(w.deeds.list[deed].n) / 100.0, 1.0 - exp(-dt * 6.0)); _rp.rotation.z = sin(_t * 22.0) * 0.05 * _shake; return
	if _fall >= 1.0: return
	if _fall < 0.0: _fall = 0.0; Vfx.burst("dust", global_position, Color("8a6a48"), 2.6); Sfx.at("root", global_position, 3.0, 0.8)
	_fall = minf(_fall + dt / 0.75, 1.0); var u := _fall; _rp.rotation.z = -1.25 * smoothstep(0.15, 1.0, u); _rp.position = Vector3(-1.2 * u, lerpf(-0.1, 1.28, smoothstep(0.0, 1.0, u)) + 1.5 * sin(u * PI), 0.0)
	if _fall >= 1.0: Vfx.burst("dust", global_position, Color("8a7a68"), 3.0); Sfx.at("slam", global_position, 2.0, 0.8); Game.shake_at(global_position, 0.5, 22.0)
## Поплавок: 1 клюёт, 2 вытащили, 0 тишина.
var _bite := 0
func nibble(v: int) -> void:
	_bite = v; var p := global_position + Vector3(0, 0.3, 0)
	if v == 1: Sfx.at("splash", p, 5.0, 1.3); Vfx.ring(p, 2.2, Color("7fe0ff"), 0.4); Vfx.burst("rise", p, Color("7fe0ff"), 1.0); Voice.note("ryba_bite", null, 0.5)
	elif v == 2: Sfx.at("splash", p, 5.0, 0.8); Vfx.burst("rise", p, Color("cfe8ff"), 2.0); _shake = 0.0
## Пленник в клетке: сидит, а на воле машет руками.
var _rig: Rig
func _captive(r: RandomNumberGenerator) -> void:
	_extra = Models.inst(["hero_smith", "hero_witch", "hero_ranger", "hero_jester"][r.randi() % 4]); add_child(_extra); _extra.scale = Vector3.ONE * 0.86; _extra.position.y = 0.14; _rig = Rig.new(); _rig.setup(_extra); _rig.inst("paint_a", Color.from_hsv(r.randf(), 0.45, 0.55)); _rig.inst("paint_b", Color("cbb890"))
func _tracks(r: RandomNumberGenerator) -> void:
	mesh = Node3D.new(); add_child(mesh)
	for i in 7:
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.7, 0.9); q.orientation = PlaneMesh.FACE_Y; m.mesh = q; m.material_override = Vfx.mat("p_soft", Color("ff4a5a"), 1.5, true, BaseMaterial3D.BILLBOARD_DISABLED); mesh.add_child(m); m.position = Vector3((0.34 if i % 2 == 0 else -0.34) + r.randf_range(-0.08, 0.08), 0.12, 2.4 - i * 0.8); m.global_position.y = w.level.height(m.global_position.x, m.global_position.z) + 0.1

func _process(dt: float) -> void:
	_t += dt; var far := w.me and w.me.global_position.distance_squared_to(global_position) > 4900.0
	if _lid: _lidv = move_toward(_lidv, 1.0 if used else 0.0, dt * 2.6); _lid.rotation.x = 1.9 * sin(_lidv * PI * 0.5) if kind != "cage" else 0.0; if kind == "cage": _lid.position.y = _lidv * 2.4
	if _shake > 0.0 and mesh: _shake = maxf(_shake - dt * 2.2, 0.0); mesh.rotation.z = sin(_t * 46.0) * 0.07 * _shake; mesh.position.y = absf(sin(_t * 30.0)) * 0.1 * _shake
	if far: return
	if not seen and w.me and w.me.global_position.distance_squared_to(global_position) < 900.0 and not key.contains("_h"): seen = true
	var beat := func(f: float) -> bool: return int(_t * f) != int((_t - dt) * f)
	match kind:
		"feather": if mesh and not used: mesh.rotation.y = _t * 1.3; mesh.position.y = 1.1 + sin(_t * 2.0) * 0.15; if beat.call(4.0): Vfx.burst("puff", global_position + Vector3(0, 1.0, 0), Color("ff9a2e"), 0.9)
		"altar": if not used and beat.call(3.0): Vfx.burst("puff", global_position + Vector3(0, 1.3, 0), Color("ff4a2a"), 0.7)
		"portal": if fx and fx.visible: fx.scale = Vector3.ONE * minf(_t * (1.4 if is_open else 0.25), 1.0 if is_open else 0.45 + 0.05 * sin(_t * 9.0)); if not is_open and beat.call(5.0): Vfx.burst("magic", global_position + Vector3(0, 2.0, 0), Color("4ff2e2"), 0.8)
		"stone": glow = move_toward(glow, 0.0, dt * 1.7); _mt.set_shader_parameter("glow_mul", 1.0 + glow * 7.0); lit.light_energy = glow * 6.0
		"seal": _mt.set_shader_parameter("glow_mul", 0.5 + fill * 2.5 + (0.4 * sin(_t * 6.0) if fill > 0.0 and fill < 1.0 else 0.0)); lit.light_energy = 1.0 + fill * 4.0; if fill > 0.0 and not used and beat.call(3.0): Vfx.burst("rise", global_position, Color("ffd98a"), 1.6)
		"track": mesh.visible = usable(); lit.visible = mesh.visible; if mesh.visible and beat.call(1.5): Vfx.burst("rise", global_position, Color("ff5a6a"), 0.7)
		"cage": if _rig: _free(dt)
		"timed": if _extra: _extra.rotation.y = _t * 1.5; _extra.visible = not used and left() > 0.0; if not used and left() <= 0.0: used = true; Sfx.at("deny", global_position, 0.0); lit.light_energy = 0.0
		"spirit": if mesh and not used and beat.call(2.0): Vfx.burst("rise", global_position + Vector3(0, 0.8, 0), Color("7fc8ff"), 0.6)
		"mena", "torg": if usable() and beat.call(2.5): Vfx.burst("puff", global_position + Vector3(0, 1.4 if kind == "mena" else 2.0, 0), Color("b26bff") if kind == "mena" else Color("9dff8a"), 0.6)
		"coal": if mesh and not used and beat.call(3.0): Vfx.burst("puff", global_position + Vector3(0, 0.6, 0), Color("ff7a26"), 0.6)
		"ryba": if _extra: _extra.position.y = lerpf(_extra.position.y, (-0.35 if _bite == 1 else 0.0) + 0.04 * sin(_t * 2.2), 1.0 - exp(-dt * 12.0))
		"repka": if mesh: _pull(dt)
		"banya": if st_deed() == 2: _steam(dt, beat.call(5.0))
func _free(dt: float) -> void:
	if not used: _rig.tick(dt, 0, 1, false, "down"); return
	if _lidv < 1.0: return
	_rig.tick(dt, 0, 1, false, "cheer"); _out += dt; _extra.position.y = 0.14 + absf(sin(_out * 7.0)) * 0.35
	if _out > 3.4: Vfx.burst("smoke", _extra.global_position + Vector3(0, 0.9, 0), Color("ffe9c0"), 1.0); Vfx.burst("magic", _extra.global_position + Vector3(0, 0.9, 0), Color("ffd98a"), 1.4); _extra.queue_free(); _rig = null
var _out := 0.0
var _hot := 0.0
## В пару жарко: кто внутри круга, того печёт понемногу. Выйдешь остыть, баня остынет тоже.
func _steam(dt: float, puff: bool) -> void:
	if puff: var a := randf() * TAU; var r := sqrt(randf()) * 6.0; Vfx.burst("smoke", global_position + Vector3(cos(a) * r, 0.5, sin(a) * r), Color("e8e4dc"), 1.0)
	if _ward == null: _ward = Ward.make(w, w.level.at(Vector2(global_position.x, global_position.z)), 6.0, Color("ff9a5a"), 0.0)
	_ward.show_v = 1.0; _ward.fill = float(w.deeds.list[deed].n) / 100.0; _hot += dt
	if _hot > 1.0: _hot = 0.0; if w.me.ok() and Vector2(w.me.global_position.x - global_position.x, w.me.global_position.z - global_position.z).length() < 6.0: w.me.hurt(w.me.st.max_hp() * 0.016, global_position, {"dot": 1})
var _ward: Ward

## Цена сундука зависит только от земли: пока вы на ней, она не растёт. По ней же считаются гроши с нечисти (Director.purse).
static func chest_price(d: int) -> float: return 34.0 * (1.0 + 0.3 * d)
func prompt_name() -> String: return {"chest": "Сундук", "trophy": "Сундук нечисти", "cursed": "Проклятый сундук", "timed": "Торопливый ларец", "torg": "Торг с Лихом", "riddle": "Загадка кота", "spring": "Живой ключ"}.get(kind, "Находка")
func cost() -> int:
	var d := int(w.desc.depth); var st := w.me.st
	match kind:
		"chest": return maxi(roundi(chest_price(int(w.desc.depth)) * (1.0 - minf(st.s("shop"), 0.6))), 1)
		"luck": return st.price(20.0 * (1.0 + Game.ed() * 0.34) * pow(1.3, uses))
		"stall": return st.price(55.0 * (1.0 + Game.ed() * 0.36))
		"spirit": return st.price(45.0 * (1.0 + Game.ed() * 0.34))
		"well": return st.price(16.0 * (1.0 + Game.ed() * 0.34) * (1.0 + uses * 0.5))
	return 0
func hold_time() -> float: return {"bell": 1.0, "idol": 1.0, "cursed": 0.8, "altar": 0.8, "beacon": 1.2, "cage": 1.4, "kurgan": 1.2, "track": 0.7, "trophy": 0.5, "mount": 1.0, "brand": 1.0, "torg": 1.0, "luck": 0.35, "spring": 0.6, "repka": 0.25, "plyas": 0.6, "banya": 0.8, "pot": 0.35}.get(kind, 0.0) if kind != "portal" else (1.2 if w.desc.kind == "stage" and int(w.obj.get("act", 9)) == 2 else 0.0)
func st_deed() -> int: return int(w.deeds.list[deed].st) if deed >= 0 and w.deeds else 1
func usable() -> bool:
	if not awake: return false
	match kind:
		"portal": return is_open or w.desc.kind == "hub" or int(w.obj.get("act", 0)) == 2
		"idol": return not used and w.obj.get("k", "") == "defend" and int(w.obj.get("act", 0)) == 1 and not w.obj.get("on", false)
		"well": return uses < 5
		"luck": return not used and wins < _luck_max()
		"mena": return not used and trades < TRADES
		"churok": return false
		"timed": return not used and left() > 0.0
		"shop", "anvil", "lore", "tree", "board", "forge", "bayun", "yaga", "fox", "cases", "oak": return true
		"dummy", "seal": return false
		"beacon": return not used and int(w.obj.get("act", 0)) == 0
		"race", "tir", "kurgan", "plyas", "banya": return st_deed() < 2
		"repka", "ryba": return st_deed() < 3
		"pot": return not used and st_deed() < 3
		"cage": return not used
		"track": return not used and int(info.get("i", 0)) <= int(w.obj.get("n", 0))
		"stone": return st_deed() < 3 and not w.deeds.showing(deed)
		"coal": return not used and w.me.carry == ""
		"furnace": return w.me.carry != ""
	return not used
func prompt() -> String:
	match kind:
		"chest": return "Сундук · %d грошей" % cost()
		"trophy": return "Сундук нечисти · %s" % ("открыть" if _clear() else "сперва перебейте стражу")
		"cursed": return "Проклятый сундук · даром, но не к добру"
		"luck": return "Кость удачи · поставить %d грошей" % cost()
		"mount": return "Камень Горыни · у врат выйдет ещё один страж, добычи будет больше"
		"brand": return "Бранный камень · принять бой ради оберега"
		"stall": return "Короб офени · %d грошей, один оберег из трёх" % cost()
		"mena": return "Котёл мены · свою вещь на одну из трёх (осталось %d)" % (TRADES - trades)
		"spirit": return "Дух в клети · %d грошей, и медведь пойдёт с вами" % cost()
		"timed": return "Торопливый ларец · закроется через %d:%02d" % [int(left()) / 60, int(left()) % 60]
		"torg": return "Торг с Лихом · редкий оберег, но лихо похода подскочит на две минуты"
		"spring": return "Живой ключ · залечить раны"
		"anvil": return "Походная наковальня · усилить снаряжение за гроши"
		"lore": return "Камень умений · древо героя"
		"riddle": return "Кот учёный · отгадать загадку"
		"altar": return "Кровавый алтарь · отдать четверть здоровья за выбор из трёх"
		"well": return "Колодец желаний · бросить %d грошей" % cost()
		"bell": return "Вечевой колокол · созвать нечисть ради редкой награды"
		"shop": return "Лавка кота Баюна"
		"urn": return "Разбить кувшин"
		"feather": return "Взять перо Жар-птицы"
		"idol": return "Пробудить идола · нечисть услышит"
		"beacon": return "Зажечь сторожевой огонь"
		"cage": return "Освободить пленника" if _clear() else "Клетка · сперва перебейте стражу"
		"kurgan": return "Вскрыть курган · князь проснётся"
		"race": return "Гонка на ступах · десять колец от земли до облаков"
		"tir": return "Скоморошье стрельбище · двенадцать мишеней за 32 секунды"
		"stone": return "%s камень · %s" % [["Алый", "Жёлтый", "Зелёный", "Синий"][int(info.get("i", 0))], "коснуться" if st_deed() >= 2 else "послушать напев"]
		"repka": return "Репка-великанша · держите и тяните" if st_deed() < 2 else "Тяните!"
		"plyas": return "Бубен · начать пляску: десять верных шагов"
		"ryba": return "Щучья заводь · закинуть удочку" if st_deed() < 2 else ("Подсекайте!" if _bite == 1 else "Ждите поплавка")
		"banya": return "Баня по-чёрному · затопить. Пропаритесь и станете крепче"
		"pot": return "Горшок · поискать домового"
		"coal": return "Взять живой уголь · руки заняты: ни ступы, ни рывка"
		"furnace": return "Положить уголь в жаровню"
		"track": return "Осмотреть следы Лиха"
		"portal": return "Врата · начать поход" if w.desc.kind == "hub" else (("Врата · завершить поход" if Game.last_land() else "Врата · дальше в путь") if is_open else "Разбудить врата · нечисть кинется на вас")
		"forge": return "Михайло Потапыч · кузница"
		"bayun": return "Кот Баюн · как играть"
		"yaga": return "Бабка Ёжка · заговоры"
		"fox": return "Лиса Патрикеевна · герои и облик"
		"cases": var nc := Skins.count(); return "Сундук скинов" + (" · ларцов %d" % nc if nc > 0 else "")
		"tree": return "Древо умений" if Game.me == null or Drevo.left(Game.me.cls) <= 0 else "Древо умений · свободных очков %d" % Drevo.left(Game.me.cls)
		"board": return "Доска походов"
		"oak": return "Дуб Дубыч · сыграть на угли"
	return ""
func _clear() -> bool: return bool(info.get("clear", false))

## Всё на земле общее: своё слово даёт хозяин, и достаётся тому, кто успел первым.
var _asked := -9.0
func _ask(x: Variant = 0) -> void:
	if w.time < _asked: return
	var st := w.me.st; _asked = w.time + 0.7; Net.req("open", [key, {"l": st.luck(), "no": st.full(), "wp": st.weapons.map(func(q: Dictionary) -> String: return q.id)}, x])
func use() -> void:
	var me := w.me; var st := me.st; var ui := Game.ui
	match kind:
		"chest", "luck", "well", "stall", "spirit": if _can(cost()): _ask()
		"trophy":
			if _clear(): _ask()
			else: _no("Стража ещё жива")
		"altar":
			if st.hp > st.max_hp() * 0.26: _ask()
			else: _no("Крови не хватит")
		"cursed", "timed", "torg", "spring", "urn": _ask()
		"mena":
			if w.me.st.items.is_empty(): _no("Котлу нужны вещи, а сума пуста")
			else: ui.open_mena(self)
		"mount", "brand": Net.req("use", [key, global_position])
		"anvil": ui.open_anvil(self)
		"lore": ui.open_panel("tree")
		"riddle": ui.open_riddle(self)
		"shop": ui.open_shop(self)
		"cage":
			if not _clear(): _no("Стража ещё жива"); return
			Net.req("use", [key, global_position])
		"bell", "idol", "beacon", "track", "race", "tir", "kurgan", "stone", "feather", "coal", "furnace", "repka", "plyas", "ryba", "banya", "pot": Net.req("use", [key, global_position])
		"portal":
			if w.desc.kind == "hub": ui.open_panel("board")
			elif not is_open: Net.req("use", ["gate", global_position])
			else: Net.req("use", ["portal", global_position])
		_: ui.open_panel(kind)
func smash() -> void: if not used: _ask()

## Хозяин решает, открылось ли. Что внутри, каждый узнаёт сам: доля своя у каждого, и поделить её нечем.
func serve(from: int, a: Dictionary, x: Variant) -> void:
	if used or not w.heroes.has(from): return
	var r := w.rng; var l := float(a.get("l", 0.0)); var n := Net.count(); var res := {}
	match kind:
		"well":
			if uses >= 5: return
			var q := r.randf() - l * 0.02; res.k = "item" if q < 0.22 else ("heal" if q < 0.45 else ("potion" if q < 0.65 else ""))
		"luck":
			if wins >= _luck_max(): return
			res.win = r.randf() < 0.32 + l * 0.02 + 0.1 * _miss
		"mena": pass
		"riddle": res.ok = bool(x)
	Net.ev("h_open", [key, from, res])
	if w.director and kind in ["cursed", "torg"]: w.director.used(from, kind, global_position)
	if kind != "urn": return
	var pr := {}; var u := r.randf()
	if u < 0.34: pr.heart = 1
	elif u < 0.42: pr.potion = 1
	elif u > 0.98 and w.director: w.director.used(from, "ambush", global_position)
	if not pr.is_empty(): w.give(global_position + Vector3(0, 0.5, 0), pr, Vector3.ZERO)
## Моя доля из этой вещи.
func _share(mine: bool, res: Dictionary) -> Dictionary:
	var st := w.me.st; var r := st.rng; var l := st.luck(); var d := int(w.desc.depth); var no := st.full(); var pr := {}; var wp := func(add: float) -> Array: return [Data.roll_weapon(l + add, d, r, st.weapons.map(func(q: Dictionary) -> String: return q.id))]
	match kind:
		"chest":
			pr.item = [Data.roll_item(l, r, 0, no)]; if r.randf() < 0.03: Skins.give_case(0, 1, "На дне сундука")
			if r.randf() < 0.2: pr.weapon = wp.call(0.0)
			elif r.randf() < (0.4 if st.lv("luck") > 2 else 0.18): pr.item.append(Data.roll_item(l, r, 0, no))
			if r.randf() < 0.02: pr.item.append(Data.roll_cursed(r, no))
			if r.randf() < (0.05 if st.act != "" else 0.1): pr.diva = [Goods.roll_diva(r, st.act)]
		"trophy":
			if r.randf() < 0.65 + 0.2 * w.dry: w.dry = 0; pr.item = [Data.roll_item(l + 0.4, r, 0, no)]
			else: w.dry += 1; pr.potion = 1
			if r.randf() < 0.25: pr.weapon = wp.call(1.0)
		"timed": pr.item = [Data.roll_item(l + 0.8, r, 1, no), Data.roll_item(l, r, 0, no)]
		"cursed":
			pr.item = [Data.roll_item(l + 0.8, r, 1, no), Data.roll_cursed(r, no) if r.randf() < 0.5 else Data.roll_item(l, r, 0, no)]
			if r.randf() < 0.12: pr.diva = [Goods.roll_diva(r, st.act)]
		"torg": pr.item = [Data.roll_item(l + 1.5, r, 2, no)]
		"spring": pr.potion = 1
		"riddle": if res.ok: pr.item = [Data.roll_item(l + 1.0, r, 1, no)]
		"well": if mine and res.k == "item": pr.item = [Data.roll_item(l + 1.5, r, 0, no)]
		"luck": if mine and res.win: pr.item = [Data.roll_item(l + 0.5, r, 0, no)]
	if mine and kind == "well" and res.k == "potion": pr.potion = 1
	if kind in ["chest", "trophy", "cursed", "timed"]: var q := Data.stick(9.0); if not q.is_empty(): pr.weapon = pr.get("weapon", []) + q
	return pr
func _luck_max() -> int: return 1 + (Net.count() + 1) / 2
## Вещь открыли: видят все, платит и выбирает тот, кто открывал.
func opened(from: int, res: Dictionary) -> void:
	var me := w.me; var st := me.st; var ui := Game.ui; var mine := from == Net.me(); var p := global_position + Vector3(0, 1.0, 0); var h: Hero = w.heroes.get(from); var pay := cost() if mine else 0; st.gold = maxi(st.gold - pay, 0); var pr := _share(mine, res)
	if not pr.is_empty(): var up := Vector3(0, 0.75, 0) * (mesh.scale.y if mesh else 1.0); w.later(0.35 if kind in ["spring", "well"] else 0.55, func() -> void: w.mine(global_position + up, pr, prompt_name()))
	match kind:
		"chest", "trophy", "timed": _used(); Sfx.at("chest", global_position, 3.0); _pop_open(); Voice.note("chest", h, 0.45)
		"cursed": _used(); Sfx.at("curse", global_position, 3.0); Vfx.explosion(p, 3.0, Color("ff2a4a"), false); _pop_open(); Voice.note("cursed", h)
		"torg": _used(); Sfx.at("curse", global_position, 3.0); Vfx.explosion(p + Vector3(0, 1, 0), 4.0, Color("9dff8a"), false); _pop_open(); Voice.note("torg", h)
		"altar":
			_used(); Sfx.at("curse", global_position, 0.0, 1.2); Vfx.burst("blood", p, Color("ff2a2a"), 2.0); Voice.note("altar", h)
			if mine: st.hp -= st.max_hp() * 0.25; ui.pick_items(0, 3, 1, "Алтарь ждёт выбора")
		"stall":
			_used(); Sfx.at("coin", global_position); Voice.note("shop", h)
			if mine: ui.pick_items(0, 3, 0, "Короб офени: берите одно")
		"spirit":
			_used(); mesh.visible = false; Sfx.at("chest", global_position, 3.0); Vfx.burst("magic", p, Color("7fc8ff"), 2.6); Voice.note("spirit", h)
			if mine: Net.ev("ally", [w.level.at(Vector2(global_position.x, global_position.z) + Vector2(me.global_position.x - global_position.x, me.global_position.z - global_position.z).normalized() * 2.0)])
		"spring": _used(); Sfx.at("splash", global_position, 3.0); Vfx.burst("rise", p, Color("7dffb0"), 2.0); me.heal(st.max_hp() * 0.5); Voice.note("spring", h); if not mine: ui.toast("Живой ключ залечил раны всей артели")
		"well":
			uses += 1; Sfx.at("splash", global_position, 2.0); Vfx.burst("rise", p, Color("7fe0ff"), 1.2)
			if res.k == "heal": me.heal(st.max_hp() * 0.25)
			if mine: ui.toast({"heal": "Вода живая: рана затянулась", "": "Только круги по воде"}.get(res.k, "Колодец ответил")); Voice.note("well", h, 0.5)
		"luck":
			uses += 1; Sfx.at("coin", global_position); _shake = 1.0; Vfx.burst("coin", p, Color("ffd94a"), 1.0)
			if res.win:
				_miss = 0; wins += 1; if wins >= _luck_max(): _used()
			else: _miss += 1; Sfx.at("deny", global_position, -4.0)
			if mine and not res.win: ui.toast(["Мимо. Кость смеётся", "Пусто. Но кости уже теплее", "Не повезло. Ещё разок?"][randi() % 3])
			Voice.note("luck_win" if res.win else "luck_bad", h, 1.0 if res.win else 0.5)
		"mena":
			Sfx.at("splash", global_position, 0.0, 0.8); Vfx.burst("magic", p, Color("b26bff"), 1.6); _shake = 1.0; Voice.note("mena", h)
		"riddle": _used(); if res.ok: _pop_open(); Voice.note("riddle", h)
		"urn": used = true; mesh.visible = false; Vfx.burst("chip", p - Vector3(0, 0.5, 0), Color("b8704a"), 2.0); Vfx.burst("dust", p - Vector3(0, 0.5, 0), Color("8a6a50"), 0.8); Sfx.at("urn", p, 2.0)
## Сундук вздрагивает, крышка откидывается, и добыча летит наружу.
func _pop_open() -> void: _shake = 1.0; Vfx.burst("coin", global_position + Vector3(0, 0.8, 0), Color("ffd23f"), 1.2); Vfx.light(global_position + Vector3(0, 1.2, 0), Color("ffd98a"), 4.0, 8.0, 0.8); Vfx.ring(global_position, 2.4, Color("ffd98a"), 0.4)

var wins := 0
var _miss := 0
## Сколько секунд ларец ещё открыт.
func left() -> float: return float(info.get("t", 0.0)) - w.time
## Котёл мены: у каждого игрока свои три мены. Отдал вещь, выбрал одну из трёх той же редкости; три вещи одной редкости варятся в одну из трёх получше.
const TRADES := 3
var trades := 0
func offers(r: int, give: Array) -> Array:
	var g := RandomNumberGenerator.new(); g.seed = hash([int(w.desc.seed), key, trades, r, Net.me()]); var no: Array = w.me.st.full() + give + ["phoenix"]; var l := Data.pool_of(r, no); var o := []
	while o.size() < 3 and l.size() > 0: var i := g.randi() % l.size(); o.append(l[i]); l.remove_at(i)
	return o
## Во что превращается вещь: проклятая очищается до редкой, три одинаковых ступени дают следующую.
static func brew_to(r: int, three: bool) -> int: return 2 if r == 6 else (mini(r + 1, 5) if three else r)
func brew(give: Array, id: String) -> void:
	var me := w.me; for q: String in give: me.st.drop_item(q)
	me.st.add_item(id); me.refresh_orbs(); Game.ui.item_card(id); Sfx.play("item%d" % mini(int(Data.ITEMS[id].r), 3)); trades += 1; Net.req("use", [key, global_position])
	if trades >= TRADES: _used()
func _no(s: String) -> void: Game.ui.toast(s); Sfx.play("deny")
func _can(n: int) -> bool:
	if w.me.st.gold < n: _no("Не хватает грошей: нужно %d" % n); return false
	return true
func _used() -> void:
	used = true
	if lit: create_tween().tween_property(lit, "light_energy", 0.0, 1.6)
func _fire(sc: float, h: float) -> void:
	var f := Vfx.fire_node(sc); add_child(f); f.position.y = h; Vfx.burst("fire", global_position + Vector3(0, h, 0), Color("ff9a3a"), 2.0); Sfx.at("ignite", global_position, 3.0); if lit: create_tween().tween_property(lit, "light_energy", 6.0, 0.5)
## Общее для всех изменение.
func remote(a: Variant) -> void:
	match kind:
		"feather": mesh.visible = false; _used(); Vfx.explosion(global_position + Vector3(0, 1.2, 0), 3.0, Color("ff9a2e"), false); Sfx.at("feather_get", global_position, 3.0)
		"bell": _used(); Sfx.at("bigbell", global_position, 6.0); Vfx.ring(global_position, 22.0, Color("ffd98a"), 1.4)
		"idol": used = bool(a); Vfx.ring(global_position, 9.0, Color("ffd98a"), 1.0); Sfx.at("bigbell", global_position, 5.0, 0.7)
		"beacon":
			used = true; _fire(1.7, 1.9); Vfx.ring(global_position, 26.0, Color("ffb050"), 1.6)
			for i in 3: w.later(0.3 + i * 0.5, func() -> void: var p := global_position + Vector3(0, 3.0, 0); w.foe_shot(p, Vector3(randf_range(-2, 2), 26, randf_range(-2, 2)), 0.0, Color("ffb050"), 0.9, {"life": 1.7, "ghost": 1, "trail": "puff", "calm": 1}).on_end = func(q: Vector3) -> void: Vfx.explosion(q, 5.0, [Color("ffd23f"), Color("ff6a4a"), Color("7fe0ff")][i], false); Sfx.play("firework", -4.0, 0.9 + 0.1 * i); Sfx.at("cast_foe", p, 2.0, 0.7))
		"track": used = true; Vfx.burst("magic", global_position + Vector3(0, 0.6, 0), Color("ff5a6a"), 1.4); Sfx.at("growl", global_position, 0.0, 0.7); if lit: lit.light_energy = 0.0
		"cage": used = true; Sfx.at("chest", global_position, 3.0); Vfx.burst("spark", global_position + Vector3(0, 1.2, 0), Color("ffe0a0"), 1.4); if w.me.global_position.distance_to(global_position) < 30.0: w.me.heal(w.me.st.max_hp() * 0.4)
		"kurgan": used = true; _shake = 1.0; Vfx.burst("dust", global_position, Color("6a7a5a"), 3.0); Vfx.burst("bigsmoke", global_position + fwd() * 3.6, Color("4a6a52"), 1.2); Sfx.at("rumble", global_position, 5.0); Game.shake_at(global_position, 0.7, 40.0)
		"coal":
			var id := 0
			if a is Vector3: global_position = a
			else: id = int(a)
			used = id != 0; visible = not used; if not used: Vfx.burst("fire", global_position + Vector3(0, 0.5, 0), Color("ff7a26"), 0.8)
			if w.heroes.has(id): (w.heroes[id] as Hero).set_carry("coal")
		"furnace":
			uses += 1; Vfx.burst("fire", global_position + Vector3(0, 2.2, 0), Color("ff9a3a"), 2.0); Sfx.at("ignite", global_position, 3.0); if uses == 1: _fire(1.3, 2.2)
			if w.heroes.has(int(a)): (w.heroes[int(a)] as Hero).set_carry("")
			if lit: lit.light_energy = 1.5 + uses * 1.4
		"stone": sing(float(a))
		"seal": if a is bool: used = true; fill = 1.0; Vfx.ring(global_position, 14.0, Color("ffd98a"), 1.0); Vfx.explosion(global_position + Vector3(0, 1.0, 0), 4.0, Color("ffd98a"), false); Sfx.at("bigbell", global_position, 4.0, 1.4)
		"mount": _used(); _shake = 1.0; Sfx.at("rumble", global_position, 5.0); Vfx.ring(global_position, 16.0, Color("ff8a3a"), 1.2); Vfx.burst("fire", global_position + Vector3(0, 1.6, 0), Color("ff8a3a"), 2.4)
		"brand": _used(); _shake = 1.0; Sfx.at("bigbell", global_position, 3.0, 0.6); Vfx.ring(global_position, 18.0, Color("ff3a2a"), 1.2); Vfx.burst("magic", global_position + Vector3(0, 1.2, 0), Color("ff4a3a"), 2.4)
		"repka": _shake = 1.0; Sfx.at("creak" if randf() < 0.3 else "tick", global_position, 0.0, 0.6)
		"pot":
			_used(); mesh.visible = false; Vfx.burst("chip", global_position + Vector3(0, 0.5, 0), Color("b8704a"), 2.0); Sfx.at("urn", global_position, 3.0)
			if int(a) == 1: var dm := Models.inst("p_domovoy"); add_child(dm); create_tween().tween_property(dm, "rotation:y", TAU * 3.0, 3.0); Vfx.burst("magic", global_position + Vector3(0, 0.8, 0), Color("ffd98a"), 2.0); Vfx.ring(global_position, 4.0, Color("ffd98a"), 0.6)
		"trophy", "race", "tir": pass
func fwd() -> Vector3: return -global_transform.basis.z
func sing(v: float = 1.0) -> void:
	glow = 1.0; var i := int(info.get("i", 0)); Sfx.at("stone%d" % i, global_position, 4.0 if v > 0.0 else -2.0, 1.0 if v > 0.0 else 0.6); Vfx.ring(global_position, 2.6, info.get("col", Color.WHITE) if v > 0.0 else Color("ff3a2a"), 0.5)
## Врата: проснулись, но ещё закрыты.
func stir() -> void: if fx: _t = 0.0; fx.visible = true; lit.light_energy = 2.5; Sfx.at("portal", global_position, 4.0, 0.6)
func open() -> void:
	is_open = true; _t = 0.4
	if fx: fx.visible = true; lit.light_energy = 5.0; Vfx.ring(global_position, 12.0, Color("4ff2e2"), 1.0)

## Товар лавки складывается один раз за землю, у каждого игрока свой.
func fill_stock(again: bool = false) -> void:
	if stock.size() > 0 and not again: return
	var st := w.me.st; var d := int(w.desc.depth); stock = []
	for i in 3: var id: String = Data.roll_item(st.luck() + 0.4, st.rng, 1 if i == 2 else 0, st.full() + stock.map(func(q: Dictionary) -> String: return q.id)); stock.append({"k": "item", "id": id, "cost": st.price(float(Data.ITEM_COST[int(Data.ITEMS[id].r)]) * (1.0 + d * 0.22)), "sold": false})
	var wp := Data.roll_weapon(st.luck() + 1.0, d + 1, st.rng, st.weapons.map(func(x: Dictionary) -> String: return x.id)); stock.append({"k": "weapon", "wp": wp, "cost": st.price((40.0 + 30.0 * int(wp.r)) * (1.0 + d * 0.16)), "sold": false})
	var sp: Array = Data.SPELLS.keys().filter(func(s: String) -> bool: return not st.spells.any(func(x: Dictionary) -> bool: return x.id == s)); stock.append({"k": "spell", "id": sp[st.rng.randi() % sp.size()], "cost": st.price(60.0 * (1.0 + d * 0.16)), "sold": false})
	stock.append({"k": "potion", "cost": st.price(24.0 * (1.0 + d * 0.18)), "sold": false}); stock.append({"k": "heal", "cost": st.price(14.0 * (1.0 + d * 0.18)), "sold": false})
	if st.rng.randf() < 0.12: var cu := Data.roll_cursed(st.rng, st.full()); stock[2] = {"k": "item", "id": cu, "cost": st.price(float(Data.ITEM_COST[int(Data.ITEMS[cu].r)]) * (1.0 + d * 0.22)), "sold": false}
	if st.rng.randf() < 0.3: stock.append({"k": "diva", "id": Goods.roll_diva(st.rng, st.act), "cost": st.price(110.0 * (1.0 + d * 0.2)), "sold": false})
func reroll_cost() -> int: return w.me.st.price((10.0 + 10.0 * rerolls) * (1.0 + int(w.desc.depth) * 0.18))
