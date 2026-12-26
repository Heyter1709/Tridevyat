class_name Zone
extends Node3D
## Круг на земле: вихорь, оберег, исцеление, гиблое место, кукла, вражеская лужа.
var w: World
var kind := ""
var pos: Vector3
var r := 3.0
var dur := 6.0
var t := 0.0
var by := 0
var power := 1.0
var key := 0
var elem := ""
var gone := false
var _tk := 0.0
var _fx := 0.0
var _mat: ShaderMaterial
var _n: Node3D
var _lit: OmniLight3D
const BRIGHT := {"feast": 0.7, "song": 0.6, "heal": 1.0, "wall": 1.2, "aura": 0.5, "dance": 0.7, "arrows": 0.8}
var dir := Vector3.FORWARD     ## куда смотрит помощник
var hero: Hero                 ## чей он
var tgt: Enemy
var rig: Rig
var seen := {}
var _cd := 0.0
var _hit := 0.0
var _j := {}
var _stp := 0.0
const COL := {"vortex": Color("5fc8ff"), "secha": Color("ff9a6a"), "mead": Color("ffc24a"), "goo": Color("ffb52e"), "net": Color("e2c890"), "pull": Color("5fc8ff"), "aura": Color("ffb050"), "arrows": Color("9fe8c0"), "dance": Color("ff9ae0"), "whirl": Color("d8e2cf"), "chur": Color("ffd98a"), "heal": Color("7dff9a"), "bog": Color("9be24a"), "doll": Color("ff7ad0"), "foe_rot": Color("9be24a"), "foe_fire": Color("ff6a1e"), "foe_wet": Color("5fc8ff"), "wall": Color("ffc86a"), "turret": Color("ffb35a"), "song": Color("ffd98a"), "horse": Color("ff9a3a"), "bear": Color("7dffb0"), "feast": Color("ff9f7a"), "decoy": Color("7ff0ff"), "ice": Color("8fe0ff")}

func col() -> Color: return Data.ELEM[elem] if elem != "" else COL[kind]
func build() -> void:
	global_position = pos; if kind not in ["horse", "bear", "turret", "song", "secha"]: Vfx.ring(pos, r, COL[kind], dur, 2, 0.7 if kind == "feast" else 1.5)
	_lit = OmniLight3D.new(); _lit.light_color = COL[kind]; _lit.light_energy = BRIGHT.get(kind, 1.8); _lit.omni_range = r * 2.4; _lit.position.y = 1.2; add_child(_lit)
	match kind:
		"whirl":
			_n = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r * 0.85; c.bottom_radius = r * 0.16; c.height = 7.5; c.radial_segments = 28; c.rings = 12; c.cap_top = false; c.cap_bottom = false; (_n as MeshInstance3D).mesh = c; _n.position.y = 3.6; add_child(_n); _swirl(_n, Color("eef4e6"), Color("6f8f86"), 1.1, 2.2, 1.6, Vector2(3, 1), 0.35)
		"chur": _dome(Color("ffd98a"))
		"vortex", "pull":
			_n = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r * 0.12; c.height = 1.5; c.radial_segments = 30; c.rings = 8; c.cap_top = false; c.cap_bottom = false; (_n as MeshInstance3D).mesh = c; _n.position.y = 0.55; add_child(_n); _swirl(_n, Color("d8f4ff"), Color("2f8fc0"), 1.0, 3.4, 2.4, Vector2(4, 1), 0.12)
		"net": _net()
		"heal": _dome(Color("5dff8a"), 0.45)
		"doll":
			_n = Models.inst("hero_jester"); _n.scale = Vector3.ONE * 0.62; add_child(_n)
			for m in Models.meshes(_n): m.set_instance_shader_parameter("paint_a", Color("d63aa0")); m.set_instance_shader_parameter("paint_b", Color("ffd23f"))
		"wall": _dome(Color("ffc86a"), 0.8)
		"feast": _n = Models.inst("fx_feast"); add_child(_n); _dome2(Color("ff9f7a"))
		"horse": _spirit("fx_horse", Color("ffa04a"), 1.25)
		"bear": _spirit("fx_bear", Color("7dffb0"), 1.35)
		"decoy": _spirit("", Color("7ff0ff"), 1.0)
		"turret":
			_n = Models.inst("fx_cannon"); add_child(_n); _n.scale = Vector3.ONE * 0.1
			for q in ["turn", "barrel", "muzzle"]: _j[q] = _n.find_child(q, true, false)
	if kind == "whirl": Sfx.at("whirl", pos, 2.0)
	if kind == "horse": Sfx.at("gallop", pos, 4.0)

## Сеть: круги и нити, раскрываются за миг.
func _net() -> void:
	_n = MeshInstance3D.new(); var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_LINES)
	for k in 14:
		var a := k * TAU / 14.0; var b := a + TAU / 14.0
		for i in 6: var q0 := i / 6.0; var q1 := (i + 1) / 6.0; im.surface_add_vertex(_np(a, q0)); im.surface_add_vertex(_np(a, q1)); im.surface_add_vertex(_np(a, q1)); im.surface_add_vertex(_np(b, q1))
	im.surface_end(); (_n as MeshInstance3D).mesh = im; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("ffe9b8"); (_n as MeshInstance3D).material_override = mt; (_n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_n); _n.scale = Vector3(0.1, 1, 0.1)
func _np(a: float, q: float) -> Vector3: var x := cos(a) * r * q; var z := sin(a) * r * q; return Vector3(x, w.level.height(pos.x + x, pos.z + z) - pos.y + 0.35 + 0.9 * (1.0 - q), z)
func _dome(c: Color, sq: float = 0.62) -> void:
	_n = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.is_hemisphere = false; (_n as MeshInstance3D).mesh = s; _n.scale.y = sq; add_child(_n); _mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/fx/dome.gdshader"); _mat.set_shader_parameter("noise_tex", Vfx.noise); _mat.set_shader_parameter("color", c); (_n as MeshInstance3D).material_override = _mat; (_n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _dome2(c: Color) -> void:
	var keep := _n; _dome(c, 0.3); _n = keep
## Дух: модель из света с походкой.
func _spirit(m: String, c: Color, sc: float) -> void:
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/fx/ghost.gdshader"); _mat.set_shader_parameter("noise_tex", Vfx.noise); _mat.set_shader_parameter("color", c)
	var h: Hero = w.heroes.get(by); _n = Models.inst(m if m != "" else String(Data.CLASSES[h.cls if h else "smith"].model), _mat); _n.scale = Vector3.ONE * sc; add_child(_n); rig = Rig.new(); rig.setup(_n, "quad" if m != "" else "biped")
	if m == "" and h and rig.has("weapon"): rig.n("weapon").add_child(Models.inst(Data.WEAPONS[h.gun].model, _mat))
	for q in Models.meshes(_n): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _swirl(n: Node3D, a: Color, b: Color, glow: float, speed: float, twist: float, tile: Vector2, wob: float) -> void:
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/fx/swirl.gdshader"); _mat.set_shader_parameter("noise_tex", Vfx.noise); _mat.set_shader_parameter("color", a); _mat.set_shader_parameter("color2", b); _mat.set_shader_parameter("glow", glow); _mat.set_shader_parameter("speed", speed); _mat.set_shader_parameter("twist", twist); _mat.set_shader_parameter("tile", tile); _mat.set_shader_parameter("wob", wob); (n as MeshInstance3D).material_override = _mat; (n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Вихорь впитывает чужую стихию и бьёт вдвое.
func set_elem(e: String) -> void:
	if elem == e or kind != "whirl": return
	elem = e; var c: Color = Data.ELEM[e]; _mat.set_shader_parameter("color", c.lightened(0.35)); _mat.set_shader_parameter("color2", c.darkened(0.25)); _mat.set_shader_parameter("glow", 2.4); _lit.light_color = c; _lit.light_energy = 4.0; Vfx.ring(pos, r * 1.6, c, 0.5); Vfx.burst("magic", pos + Vector3(0, 2, 0), c, 2.0); Sfx.at("combo", pos, 2.0); Game.ui.hud.word(pos + Vector3(0, 4.0, 0), "Вихорь: " + Data.ELEM_NAME[e], c)

func step(dt: float) -> void:
	t += dt; _tk -= dt; _fx -= dt
	if t >= dur: _finish(); return
	var f := minf(minf(t * 4.0, (dur - t) * 3.0), 1.0)
	if _mat: _mat.set_shader_parameter("fade", f)
	_lit.light_energy = lerpf(_lit.light_energy, (4.0 if elem != "" and kind != "aura" else float(BRIGHT.get(kind, 1.8))) * f, 0.2); var mine := by == Net.me(); var h := Net.is_host()
	match kind:
		"whirl":
			if h:
				for e in w.in_radius(pos + Vector3(0, 1, 0), r * 2.4):
					if e.is_boss() or e.def.ai == "static": continue
					var q := pos - e.global_position; q.y = 0; var l := maxf(q.length(), 0.3); e.knock += (q / l * 26.0 + q.cross(Vector3.UP) / l * 16.0) * dt * clampf(l, 0.3, 1.5) / (4.0 if e.def.ai in ["tank", "shield"] else 1.0)
			if mine and _tk <= 0.0: _tk = 0.4; Net.req("area", [pos + Vector3(0, 1.0, 0), r * 1.15, power * 0.8 * (2.0 if elem != "" else 1.0), {} if elem == "" else {elem: power * 1.4}, 0.0])
			if _fx <= 0.0: _fx = 0.12; Vfx.burst("puff" if elem == "fire" else "dust", pos + Vector3(randf_range(-1, 1), 0.3, randf_range(-1, 1)), col() if elem != "" else Color("8a8672"), 0.8)
		"vortex":
			if h:
				for e in w.in_radius(pos + Vector3(0, 1, 0), r * 2.0):
					if e.is_boss() or e.def.ai == "static": continue
					var q := pos - e.global_position; q.y = 0; var l := maxf(q.length(), 0.3); e.knock += (q / l * 30.0 + q.cross(Vector3.UP) / l * 14.0) * dt * clampf(l, 0.2, 1.5) / (4.0 if e.def.ai in ["tank", "shield", "golem"] else 1.0)
			if mine and _tk <= 0.0: _tk = 0.5; Net.req("area", [pos + Vector3(0, 0.6, 0), r, power, {"frost": power, "cold": 1}, 0.0])
			if _fx <= 0.0: _fx = 0.1; var a := randf() * TAU; Vfx.burst("splash", pos + Vector3(cos(a), 0.2, sin(a)) * r * 0.8, Color("cdeeff"), 0.8)
		"pull": # воронка вожака тащит героев
			if w.me.ok():
				var q := pos - w.me.global_position; q.y = 0; var l := q.length(); if l < r and l > 0.5: w.me.velocity += q / l * power * dt
			if _fx <= 0.0: _fx = 0.09; var a := randf() * TAU; Vfx.burst("splash", pos + Vector3(cos(a), 0.05, sin(a)) * r * sqrt(randf()), Color("cdeeff"), 0.9)
		"secha":
			if is_instance_valid(hero): pos = hero.global_position; global_position = pos
			if mine and _tk <= 0.0: _tk = 0.5; Net.req("area", [pos + Vector3(0, 0.9, 0), r, power, {}, 3.0])
			if _fx <= 0.0: _fx = 0.12; var a := t * 13.0; Vfx.slash(pos + Vector3(0, 1.0, 0), a, r * 0.95, COL.secha, 1.0, 0.1, 0.26); Vfx.slash(pos + Vector3(0, 0.8, 0), a + PI, r * 0.95, Color("ffe0b0"), 1.0, -0.1, 0.26); Sfx.at("swing", pos, -3.0, 1.2)
		"mead":
			if _tk <= 0.0:
				_tk = 0.5; Vfx.burst("rise", pos, COL.mead, r * 0.5)
				if w.me.ok() and inside(w.me.global_position): w.me.heal(2.2 * power, true); w.me.mead = 0.8
			if _fx <= 0.0: _fx = 0.18; Vfx.burst("puff", pos + Vector3(randf_range(-r, r) * 0.6, 0.15, randf_range(-r, r) * 0.6), Color("fff0c0"), 0.8)
		"goo": if _fx <= 0.0: _fx = 0.3; Vfx.burst("puff", pos + Vector3(randf_range(-1, 1), 0.1, randf_range(-1, 1)), COL.goo, 0.5)
		"net": _n.scale = _n.scale.lerp(Vector3.ONE, 1.0 - exp(-dt * 12.0))
		"chur":
			if h:
				for e in w.in_radius(pos, r):
					if not e.is_boss() and e.def.ai != "static": var q := e.global_position - pos; q.y = 0; e.knock += q.normalized() * 60.0 * dt
			if mine and _tk <= 0.0: _tk = 0.6; Net.req("area", [pos, r + 0.8, power, {}, 3.0])
		"heal":
			if _tk <= 0.0:
				_tk = 0.5; Vfx.burst("rise", pos, COL.heal, r * 0.7)
				if inside(w.me.global_position): w.me.heal(4.4 * power)
				if mine: for x: Hero in w.heroes.values(): if x.down and inside(x.global_position): Net.ev("revive", [x.peer])
		"aura": # стихия ходит за героем и бьёт всех вокруг
			_lit.light_color = Data.ELEM[elem]; if is_instance_valid(hero): pos = hero.global_position; global_position = pos
			if mine and _tk <= 0.0: _tk = 0.5; Net.req("area", [pos + Vector3(0, 0.8, 0), r, power, {elem: power * 1.5} if elem != "frost" else {"frost": power * 1.5, "cold": 2}, 1.5])
			if _fx <= 0.0:
				_fx = 0.07; var a := randf() * TAU; var q := pos + Vector3(cos(a), 0, sin(a)) * r * sqrt(randf()); q.y = w.level.height(q.x, q.z) + 0.2
				if elem == "storm":
					if randf() < 0.3: Vfx.bolt(pos + Vector3(0, 2.2, 0), q, Data.ELEM.storm, 0.16, 0.2, 0.05); Vfx.burst("spark", q, Color("d8ccff"), 1.0); Sfx.at("zap", q, -9.0, 1.3)
				else: Vfx.burst("fire" if elem == "fire" else "frost", q, Data.ELEM[elem], 1.1)
		"arrows":
			if mine and _tk <= 0.0: _tk = 0.35; Net.req("area", [pos + Vector3(0, 0.8, 0), r, power, {}, 1.0])
			if _fx <= 0.0: _fx = 0.045; var a := randf() * TAU; var q := pos + Vector3(cos(a), 0, sin(a)) * r * sqrt(randf()); var s := w.foe_shot(q + Vector3(2, 18, 0), Vector3(-2, -18, 0) / 0.35, 0.0, COL.arrows, 0.5, {"life": 0.35, "ghost": 1}); s.r = 0.0; Vfx.burst("chip", q, Color("d8c8a0"), 0.6); if randf() < 0.3: Sfx.at("arrow", q, -8.0)
		"dance":
			if is_instance_valid(hero): pos = hero.global_position; global_position = pos
			if h: for e in w.in_radius(pos, r): if e.def.ai != "static" and not e.is_boss() and e.stun < 0.3: e.stun = 0.45
			if _fx <= 0.0: _fx = 0.4; Vfx.ring(pos + Vector3(0, 0.1, 0), r, COL.dance, 0.8, 0, 0.8); Sfx.at("bells", pos, -4.0, randf_range(0.9, 1.2)); Vfx.burst("coin", pos + Vector3(0, 1.6, 0), COL.dance, 1.2)
		"bog":
			if mine and _tk <= 0.0: _tk = 0.7; Net.req("area", [pos, r, power, {"rot": power * 1.8, "cold": 0}, 0.0])
			if _fx <= 0.0: _fx = 0.15; Vfx.burst("puff", pos + Vector3(randf_range(-r, r) * 0.7, 0.15, randf_range(-r, r) * 0.7), COL.bog, 0.9)
			if h and w.in_radius(pos, r).any(func(e: Enemy) -> bool: return not e.burn.is_empty()): Net.ev("boom", [pos, r * 1.2, Color("ffa22e")]); w.area(by, pos, r * 1.2, power * 7.0, {"fire": power * 3.0}, 9.0); dur = t
		"doll":
			_n.rotation.y += dt * 9.0; _n.position.y = absf(sin(t * 7.0)) * 0.5
			if _fx <= 0.0: _fx = 0.3; Vfx.burst("coin", pos + Vector3(0, 1.4, 0), Color("ff9ae0"), 1.0); Sfx.at("bells", pos, -6.0)
			if h: for e in w.in_radius(pos, 5.0): if e.def.ai != "static" and not e.is_boss() and e.stun < 0.3: e.stun = 0.4
		"wall":
			if _fx <= 0.0: _fx = 0.5; Vfx.burst("rise", pos, COL.wall, r * 0.5)
			if h:
				for e in w.in_radius(pos, r):
					if not e.is_boss() and e.def.ai != "static": var q := e.global_position - pos; q.y = 0; e.knock += q.normalized() * 22.0 * dt
		"ice":
			if _fx <= 0.0: _fx = 0.1; Vfx.burst("frost", pos + Vector3(randf_range(-r, r) * 0.7, 0.1, randf_range(-r, r) * 0.7), COL.ice, 0.5)
		"song":
			if is_instance_valid(hero): pos = hero.global_position; global_position = pos
			if _tk <= 0.0:
				_tk = 0.5; if w.me.ok() and inside(w.me.global_position): w.me.song = 0.8; w.me.heal(1.5 * power, true)
			if _fx <= 0.0: _fx = 1.1; Vfx.ring(pos + Vector3(0, 0.1, 0), r, COL.song, 1.3, 0, 0.55); Vfx.burst("rise", pos + Vector3(0, 0.6, 0), COL.song, 1.6); Vfx.flare("p_star", pos + Vector3(randf_range(-2, 2), randf_range(1.5, 2.8), randf_range(-2, 2)), COL.song, 0.5, 0.5)
		"feast":
			if _tk <= 0.0:
				_tk = 0.5; Vfx.burst("rise", pos, COL.feast, r * 0.5)
				if w.me.ok() and inside(w.me.global_position):
					w.me.heal(2.0 * power)
					for i in w.me.st.weapons.size(): if w.me.st.mag(i) > 0 and not w.me.st.weapons[i].has("cool"): w.me.st.ammo[i] = w.me.st.mag(i)
		"decoy":
			_n.rotation.y = atan2(-dir.x, -dir.z); rig.tick(dt, 0.0, 1.7, false, "cheer")
			if _fx <= 0.0: _fx = 0.25; Vfx.burst("rise", pos, COL.decoy, 0.8)
		"horse": _horse(dt, mine)
		"bear": _bear(dt, mine)
		"turret": _turret(dt, mine)
		"foe_rot", "foe_fire", "foe_wet":
			if _tk <= 0.0:
				_tk = 0.5
				if w.me.ok() and inside(w.me.global_position) and w.me.global_position.y < pos.y + 0.9: w.me.hurt(power, pos, {"dot": 1, "slow": 0.6 if kind != "foe_fire" else 0.0})
			if _fx <= 0.0: _fx = 0.14; Vfx.burst("puff", pos + Vector3(randf_range(-r, r) * 0.7, 0.15, randf_range(-r, r) * 0.7), COL[kind], 1.1)
func _horse(dt: float, mine: bool) -> void:
	pos += dir * 23.0 * dt; pos.y = lerpf(pos.y, w.level.height(pos.x, pos.z), 0.35); global_position = pos; _n.rotation.y = atan2(-dir.x, -dir.z); rig.tick(dt, 15.0, 2.6, false)
	if _fx <= 0.0: _fx = 0.05; Vfx.burst("fire", pos - dir * 0.8 + Vector3(0, 0.3, 0), COL.horse, 0.9); Vfx.burst("dust", pos, Color("8a6a4a"), 0.7); if randf() < 0.35: Game.shake_at(pos, 0.12, 14.0)
	if not mine: return
	for e in w.elist:
		if e.dead or e.hidden or e.friend() or seen.has(e.id) or e.near(pos + Vector3(0, 1.0, 0)) > r * 0.75: continue
		seen[e.id] = true; w.me.hit(e, power, {"src": "spell", "st": {"fire": power * 0.6}, "pos": e.aim_point(), "dir": (dir + Vector3(0, 0.5, 0)).normalized(), "push": 14.0}); Sfx.at("slash_hit", e.center(), 0.0, 0.7)
## Медведь-дух: сам ищет врага, бьёт лапой, без дела держится у хозяина.
func _bear(dt: float, mine: bool) -> void:
	_cd -= dt; _hit = maxf(_hit - dt * 2.2, 0.0)
	if _tk <= 0.0: _tk = 0.4; tgt = w.nearest(pos + Vector3(0, 1, 0), 24.0)
	var live := is_instance_valid(tgt) and not tgt.dead and not tgt.hidden; var to := (tgt.global_position if live else (hero.global_position if is_instance_valid(hero) else pos)) - pos; to.y = 0; var l := to.length(); var stop := (tgt.rad + 1.7) if live else 4.5; var sp := 0.0
	if l > 0.1: dir = dir.slerp(to / l, 1.0 - exp(-dt * 9.0)).normalized()
	if l > stop: sp = minf(11.0, (l - stop) * 8.0 + 1.0); var n := pos + to / l * sp * dt; if w.level.walkable(Vector2(n.x, n.z)) or live: pos = n
	pos.y = lerpf(pos.y, w.level.height(pos.x, pos.z), 0.3); global_position = pos; _n.rotation.y = atan2(-dir.x, -dir.z); rig.tick(dt, sp, 2.1, false, "swipe" if _hit > 0.0 else "", 1.0 - _hit)
	if _fx <= 0.0: _fx = 0.16; Vfx.burst("rise", pos, COL.bear, 0.7)
	if live and l < stop + 0.7 and _cd <= 0.0:
		_cd = 0.95; _hit = 1.0; Sfx.at("growl", pos, 0.0, 0.7); var side := 1.0 if randf() < 0.5 else -1.0
		w.later(0.2, func() -> void:
			if gone: return
			var c := pos + dir * 1.7 + Vector3(0, 1.1, 0); Vfx.slash(pos + Vector3(0, 1.1, 0), atan2(-dir.x, -dir.z), 3.0, COL.bear, side, 0.3, 0.26); Sfx.at("slash_hit", c, 0.0, 0.8)
			if mine:
				for e in w.in_radius(c, 2.4): w.me.hit(e, power, {"src": "item", "pos": e.aim_point(), "dir": dir, "push": 6.0}))
func _turret(dt: float, mine: bool) -> void:
	_cd -= dt; _hit = maxf(_hit - dt * 5.0, 0.0); _n.scale = Vector3.ONE * lerpf(_n.scale.x, 1.0 if dur - t > 0.4 else 0.1, 1.0 - exp(-dt * 10.0)); var top := pos + Vector3(0, 0.8, 0)
	if _tk <= 0.0: _tk = 0.25; tgt = w.nearest(top, 26.0, true)
	if is_instance_valid(tgt) and not tgt.dead: dir = dir.slerp((tgt.aim_point() - top).normalized(), 1.0 - exp(-dt * 10.0)).normalized()
	_n.rotation.y = 0.0; (_j.turn as Node3D).rotation.y = atan2(-dir.x, -dir.z); (_j.barrel as Node3D).rotation.x = asin(clampf(dir.y, -0.9, 0.9)); (_j.barrel as Node3D).position.z = 0.22 * _hit
	if _cd <= 0.0 and is_instance_valid(tgt) and not tgt.dead and t > 0.6:
		_cd = 0.5; _hit = 1.0; var m := (_j.muzzle as Node3D).global_position; var s := Shot.new(); s.side = 0 if mine else 1; s.pos = m; s.vel = (tgt.aim_point() + tgt.vel * 0.2 - m).normalized() * 46.0; s.life = 1.2; s.r = 0.15; s.col = COL.turret; s.trail = "puff"; s.blast = 2.0; s.dmg = power; s.o = {"src": "item", "push": 5.0}; s.node = w.orb(COL.turret, 0.5); w.shoot(s)
		Vfx.flare("p_muzzle", m, COL.turret, 0.7, 0.07); Vfx.burst("smoke", m, Color("8a8a90"), 0.5); Vfx.light(m, COL.turret, 2.5, 8.0, 0.09); Sfx.at("w_mortar", m, -3.0, 1.5)
func inside(p: Vector3) -> bool: return Vector2(p.x - pos.x, p.z - pos.z).length() < r and absf(p.y - pos.y) < 4.0
func _finish() -> void:
	gone = true
	if kind == "vortex": Vfx.burst("splash", pos, Color("cdeeff"), 4.0); Vfx.burst("splash", pos + Vector3(0, 2.5, 0), Color("8fd8ff"), 3.4); Vfx.ring(pos, r * 1.2, COL.vortex, 0.4, 0, 2.4); Sfx.at("splash", pos, 6.0, 0.7); if by == Net.me(): Net.req("area", [pos + Vector3(0, 0.8, 0), r * 1.1, power * 8.0, {"frost": power * 3.0, "cold": 2}, 12.0])
	if kind == "decoy": Vfx.explosion(pos + Vector3(0, 0.8, 0), r, COL.decoy); Sfx.at("boom", pos, 1.0, 1.2); if by == Net.me(): Net.req("area", [pos + Vector3(0, 0.8, 0), r, power, {}, 10.0])
	if kind in ["bear", "turret", "horse"]: Vfx.burst("magic", pos + Vector3(0, 1, 0), COL[kind], 1.8)
	if kind == "doll": Vfx.explosion(pos + Vector3(0, 0.8, 0), 5.0, COL.doll); Sfx.at("boom", pos, 2.0); if by == Net.me(): Net.req("area", [pos + Vector3(0, 0.8, 0), 5.0, power, {}, 12.0])
	queue_free()
