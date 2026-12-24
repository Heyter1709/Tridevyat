class_name Spells
extends RefCounted
## Заговоры и умения героев. Видят все; урон просит только тот, кто сказал слово.

## a: [имя, точка глаз, направление, точка на земле, сила, размах, номер]
static func cast(w: World, h: Hero, a: Array) -> void:
	var id := String(a[0]); var eye: Vector3 = a[1]; var dir: Vector3 = a[2]; var at: Vector3 = a[3]; var pw := float(a[4]); var ar := float(a[5]); var key := int(a[6]); var mine := h.peer == Net.me(); var sp: Dictionary = Data.SPELLS[id]; var dmg := float(sp.dmg) * pw; var col: Color = sp.color
	if not mine: h.gesture()
	h.speak("sp_" + id); Vfx.burst("magic", eye + dir * 0.9, col, 0.8); Sfx.at("spell_" + id, eye, 1.0 if mine else -3.0)
	match id:
		"rooster":
			var s := Shot.new(); s.side = 0 if mine else 1; s.pos = eye + dir * 0.6; s.vel = dir * 27.0; s.homing = 1.6; s.life = 2.2; s.r = 0.7; s.col = col; s.trail = "fire"; s.node = w.orb(col, 2.2, "") ; s.blast = 5.0 * ar; s.dmg = dmg; s.o = {"src": "spell", "st": {"fire": dmg * 0.6}, "push": 11.0}; w.shoot(s); Vfx.light(eye, col, 4.0, 12.0, 0.4)
		"storm":
			for i in 6: w.later(0.12 + i * 0.17, func() -> void: _bolt(w, at, key + i, 4.2 * ar, dmg, mine))
		"frost":
			var c := h.global_position + Vector3(0, 0.8, 0); var r := 7.5 * ar; Vfx.ring(c, r * 1.1, col, 0.6, 0, 2.4); Vfx.burst("frost", c, Color("c9f4ff"), 3.0); Vfx.light(c, col, 5.0, r * 2.0, 0.5); Game.shake_at(c, 0.4, 14.0)
			if mine: Net.req("area", [c, r, dmg, {"frost": dmg, "cold": 5}, 4.0])
		"whirl": var z := w.add_zone("whirl", at, 3.4 * ar, 6.0, h.peer, dmg, key); z.by = h.peer
		"chur": w.add_zone("chur", h.global_position, 5.0 * ar, 6.0, h.peer, dmg, key)
		"bog": w.add_zone("bog", at, 4.6 * ar, 7.0, h.peer, dmg, key)
		"bees":
			for i in 12: w.later(i * 0.06, func() -> void:
				var s := Shot.new(); s.side = 0 if mine else 1; var g := RandomNumberGenerator.new(); g.seed = key * 31 + i; s.pos = h.eye() + dir * 0.5; s.vel = (dir + Vector3(g.randf_range(-0.6, 0.6), g.randf_range(-0.1, 0.6), g.randf_range(-0.6, 0.6))).normalized() * 17.0; s.homing = 7.5; s.life = 3.2; s.r = 0.22; s.col = Color("ffd23f"); s.trail = "puff"; s.node = w.orb(Color("ffc62e"), 0.34); s.dmg = dmg; s.o = {"src": "spell", "st": {"rot": dmg}}; w.shoot(s))
		"sickle":
			var s := Shot.new(); s.side = 0 if mine else 1; s.pos = eye + dir * 0.8; s.vel = dir * 30.0; s.life = 3.2; s.r = 1.0 * ar; s.col = col; s.back = h; s.pierce = 99; s.dmg = dmg; s.o = {"src": "spell", "st": {"frost": dmg}, "turn": 0.65}; s.spin = Vector3(0, 22, 0); s.node = _sickle(col, 1.15 * ar); w.shoot(s)
		"sivka":
			var fl := Vector3(dir.x, 0, dir.z).normalized(); var z := w.add_zone("horse", h.global_position + fl * 1.6, 2.3 * ar, 1.5, h.peer, dmg, key); z.dir = fl; Vfx.burst("fire", z.pos + Vector3(0, 1, 0), col, 2.0); Vfx.light(eye, col, 5.0, 14.0, 0.5)
		"geese":
			for i in 8: w.later(0.2 + i * 0.14, _goose.bind(w, at, key + i, 2.5 * ar, dmg, mine))
		"dvoinik":
			var z := w.add_zone("decoy", h.global_position, 5.0 * ar, 7.0, h.peer, dmg, key); z.dir = Vector3(dir.x, 0, dir.z).normalized(); Vfx.burst("magic", h.global_position + Vector3(0, 1, 0), col, 2.0)
		"skatert":
			var q := h.global_position + Vector3(dir.x, 0, dir.z).normalized() * 2.2; q.y = w.level.height(q.x, q.z); var z := w.add_zone("feast", q, 5.0 * ar, 8.0, h.peer, pw, key); z.dir = Vector3(dir.x, 0, dir.z).normalized()
		"sapogi":
			var a0 := h.global_position + Vector3(0, 0.9, 0); var b0 := at + Vector3(0, 0.9, 0); Vfx.bolt(a0, b0, col, 0.2, 0.35, 0.05); Vfx.tracer(a0, b0, col, 0.35, 0.4); Vfx.burst("dust", a0 - Vector3(0, 0.8, 0), Color("a8b8c0"), 1.4); Vfx.ring(at, 3.0, col, 0.4)
			if mine:
				for e in w.elist:
					if e.dead or e.hidden or e.friend(): continue
					var c := Geometry3D.get_closest_point_to_segment(e.center(), a0, b0)
					if e.near(c) < 1.9 * ar: w.me.hit(e, dmg, {"src": "spell", "st": {"storm": dmg}, "pos": e.aim_point(), "dir": Vector3.UP, "push": 5.0})
				w.me.blink(at)

static func _sickle(col: Color, r: float) -> Node3D:
	var n := Node3D.new(); var m := MeshInstance3D.new(); var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 18:
		var a := -2.0 + i * 4.0 / 18.0; var b := a + 4.0 / 18.0; var f := func(q: float) -> float: return 0.42 * cos(q * 0.78) * r
		var p := Vector3(cos(a), 0, sin(a)) * r; var q := Vector3(cos(b), 0, sin(b)) * r; var p2: Vector3 = Vector3(cos(a), 0, sin(a)) * (r - f.call(a)); var q2: Vector3 = Vector3(cos(b), 0, sin(b)) * (r - f.call(b))
		for v: Vector3 in [p, q, p2, q, q2, p2]: im.surface_add_vertex(v)
	im.surface_end(); m.mesh = im; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(col.r * 2.6, col.g * 2.6, col.b * 2.6); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m); return n

static func _goose(w: World, at: Vector3, sd: int, r: float, dmg: float, mine: bool) -> void:
	var g := RandomNumberGenerator.new(); g.seed = sd * 5711; var a := g.randf() * TAU; var q := sqrt(g.randf()) * 5.0; var p := at + Vector3(cos(a) * q, 0, sin(a) * q); var e := w.nearest(p + Vector3(0, 1, 0), 7.0)
	if e and g.randf() < 0.8: p = e.global_position
	var from := p + Vector3(g.randf_range(-7, 7), 17.0, g.randf_range(-7, 7)); var s := Shot.new(); s.side = 0 if mine else 1; s.pos = from; s.vel = (p + Vector3(0, 0.4, 0) - from).normalized() * 34.0; s.life = 1.4; s.r = 0.5; s.col = Color("e8f2ff"); s.trail = "puff"; s.blast = r; s.dmg = dmg; s.o = {"src": "spell", "push": 7.0}
	s.node = Node3D.new(); var b := Models.inst("fx_goose"); b.scale = Vector3.ONE * 1.25; s.node.add_child(b)
	for q2: Array in [["wing_l", -0.75], ["wing_r", 0.75], ["wing2_l", 0.5], ["wing2_r", -0.5]]: var n := b.find_child(q2[0], true, false) as Node3D; if n: n.rotation.z = q2[1]
	w.shoot(s); if sd % 2 == 0: Sfx.at("goose", from, 2.0, g.randf_range(0.9, 1.15))
static func _bolt(w: World, at: Vector3, sd: int, r: float, dmg: float, mine: bool) -> void:
	var g := RandomNumberGenerator.new(); g.seed = sd * 7919; var a := g.randf() * TAU; var q := sqrt(g.randf()) * r; var p := at + Vector3(cos(a) * q, 0, sin(a) * q)
	if mine: var e := w.nearest(p, 5.0); if e: p = e.global_position
	p.y = w.level.height(p.x, p.z); strike(w, p); if mine: Net.req("area", [p + Vector3(0, 0.6, 0), 3.0, dmg, {"storm": dmg}, 5.0])

static func strike(_w: World, p: Vector3, sc: float = 1.0) -> void:
	Vfx.bolt(p + Vector3(randf_range(-4, 4), 22, randf_range(-4, 4)), p, Data.ELEM.storm, 0.34 * sc, 0.24, 0.05); Vfx.light(p + Vector3(0, 1.2, 0), Data.ELEM.storm, 7.0 * sc, 14.0, 0.25); Vfx.ring(p, 3.0 * sc, Data.ELEM.storm, 0.35); Vfx.burst("spark", p, Color("d8ccff"), 1.2 * sc); Sfx.at("zap", p, 1.0); Game.shake_at(p, 0.3 * sc, 14.0)

## a: [герой, место, направление, сила, номер]
static func ability(w: World, h: Hero, a: Array) -> void:
	var p: Vector3 = a[1]; var dir: Vector3 = a[2]; var pw := float(a[3]); var mine := h.peer == Net.me()
	if not mine: h.gesture()
	h.speak("abil")
	match String(a[0]):
		"smith":
			Vfx.ring(p, 7.0, Color("ffb347"), 0.5, 0, 2.6); Vfx.burst("dust", p, Color("9a8468"), 2.4); Vfx.burst("spark", p, Color("ffcf6a"), 2.4); Vfx.light(p + Vector3(0, 1, 0), Color("ffb347"), 6.0, 13.0, 0.4); Sfx.at("anvil", p, 3.0); Game.shake_at(p, 0.7, 16.0)
			if mine: Net.req("area", [p, 6.5 * h.w.me.st.area(), 90.0 * pw, {"stun": 2.0}, 10.0]); w.me.st.barrier += 45.0 * pw
		"witch": w.add_zone("heal", p, 5.0, 6.0, h.peer, pw, int(a[4])); Sfx.at("heal", p, 2.0)
		"ranger":
			Sfx.at("falcon", p, 2.0); Vfx.ring(p, 30.0, Color("7fe0ff"), 0.9)
			if mine: w.me.eagle = 7.0 * (1.0 + (pw - 1.0) * 0.5)
		"bogatyr":
			Vfx.ring(p, 7.0, Color("ffd98a"), 0.5, 0, 2.6); Vfx.burst("dust", p, Color("9a8468"), 2.4); Vfx.light(p + Vector3(0, 1, 0), Color("ffd98a"), 6.0, 14.0, 0.5); Sfx.at("shield", p, 3.0); Game.shake_at(p, 0.7, 16.0); w.add_zone("wall", p, 5.5, 6.0, h.peer, pw, int(a[4]))
			if mine: Net.req("area", [p, 6.0 * w.me.st.area(), 70.0 * pw, {"stun": 1.2}, 13.0])
		"pushkar":
			var q := p + Vector3(dir.x, 0, dir.z).normalized() * 1.8; q.y = w.level.height(q.x, q.z); Vfx.burst("dust", q, Color("9a8468"), 1.6); Sfx.at("anvil", q, 0.0, 1.3); var z := w.add_zone("turret", q, 1.2, 14.0, h.peer, 34.0 * pw, int(a[4])); z.dir = Vector3(dir.x, 0, dir.z).normalized()
		"guslar": var z := w.add_zone("song", p, 12.0, 9.0, h.peer, pw, int(a[4])); z.hero = h; Sfx.at("song", p, 3.0); Vfx.ring(p, 12.0, Color("ffd98a"), 0.8, 0, 0.8)
		"moroz":
			var c := p + Vector3(0, 0.8, 0); var r := 9.0 * (h.w.me.st.area() if mine else 1.0); Vfx.ring(c, r * 1.1, Color("8fe0ff"), 0.6, 0, 2.6); Vfx.burst("frost", c, Color("c9f4ff"), 4.0); Vfx.light(c, Color("8fe0ff"), 7.0, r * 2.0, 0.6); Game.shake_at(c, 0.6, 18.0); Sfx.at("spell_frost", p, 4.0, 0.75); w.add_zone("ice", p, r * 0.9, 5.0, h.peer, pw, int(a[4]))
			if mine: Net.req("area", [c, r, 85.0 * pw, {"frost": 85.0, "cold": 6}, 5.0])
		"volhv":
			var q := p + Vector3(dir.x, 0, dir.z).normalized() * 2.4; q.y = w.level.height(q.x, q.z); Vfx.burst("magic", q + Vector3(0, 1, 0), Color("7dffb0"), 2.6); Vfx.ring(q, 6.0, Color("7dffb0"), 0.6); Sfx.at("roar", q, 3.0); Game.shake_at(q, 0.4, 16.0); var z := w.add_zone("bear", q, 1.4, 13.0, h.peer, 55.0 * pw, int(a[4])); z.dir = Vector3(dir.x, 0, dir.z).normalized(); z.hero = h
			if mine: Net.req("area", [q, 6.0, 20.0 * pw, {"stun": 1.0}, 6.0])
		"jester":
			var s := Shot.new(); s.side = 1; s.pos = h.eye(); s.vel = dir * 15.0 + Vector3(0, 3, 0); s.grav = 17.0; s.life = 2.5; s.col = Color("ff7ad0"); s.trail = "puff"; s.node = w.orb(Color("ff7ad0"), 0.7); s.on_end = func(q: Vector3) -> void: q.y = w.level.height(q.x, q.z); w.add_zone("doll", q, 5.0, 5.0, h.peer, 160.0 * pw, int(a[4])); w.shoot(s); Sfx.at("bells", p, 2.0)
