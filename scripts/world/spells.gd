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

## Куда смотрит герой: враг под прицелом или точка на земле не дальше заданного.
static func _aim(w: World, h: Hero, dir: Vector3, mx: float) -> Vector3:
	var c := w.cast(h.eye(), dir, mx, 0.6); var q: Vector3 = (c.hits[0].e as Node3D).global_position if c.hits.size() > 0 else c.end
	q.y = w.level.height(q.x, q.z); return q
static func _falcon(w: World, h: Hero, dir: Vector3, pw: float, mine: bool) -> void:
	if not is_instance_valid(h): return
	var s := Shot.new(); s.side = 0 if mine else 1; s.pos = h.eye() + Vector3(0, 1.0, 0); s.vel = (dir + Vector3(randf_range(-0.7, 0.7), randf_range(0.2, 0.8), randf_range(-0.7, 0.7))).normalized() * 26.0; s.homing = 7.0; s.life = 3.0; s.r = 0.3; s.dmg = 75.0 * pw; s.col = Color("7fe0ff"); s.trail = "spark"; s.o = {"src": "item", "push": 5.0}; s.target = w.nearest(s.pos + dir * 12.0, 30.0); s.node = w.orb(Color("7fe0ff"), 0.5); w.shoot(s)
static func _ram(w: World, h: Hero, pw: float, mine: bool, i: int) -> void:
	if not is_instance_valid(h): return
	var q := h.global_position; Vfx.burst("dust", q, Color("9a8468"), 1.8); Vfx.ring(q, 3.4, Color("ffd98a"), 0.3, 0, 1.8); if mine: Net.req("area", [q + Vector3(0, 0.8, 0), 3.3 * w.me.st.area(), 150.0 * pw * (1.0 if i == 0 else 0.4), {"stun": 1.6}, 14.0])
static func _keg(w: World, q: Vector3, pw: float, mine: bool) -> void:
	q.y = w.level.height(q.x, q.z); Vfx.ring(q, 8.0, Color("ff7a26"), 1.5, 1, 1.4); Sfx.at("fuse", q, 4.0); var m := Models.inst("p_barrel_fire"); w.add_child(m); m.position = q; w.later(1.5, m.queue_free)
	w.later(1.5, func() -> void: Vfx.explosion(q + Vector3(0, 0.8, 0), 8.5, Color("ff7a26")); Sfx.at("boom", q, 6.0, 0.7); Game.shake_at(q, 0.9, 34.0); if mine: Net.req("area", [q + Vector3(0, 0.8, 0), 8.0 * w.me.st.area(), 330.0 * pw, {"fire": 60.0 * pw}, 18.0]))
## a: [герой или умение, место, направление, сила, номер]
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
		# ---- умения из древа ----
		"smith_2", "guslar_3", "moroz_2":
			var k: Array = {"smith_2": ["fire", 6.0, 24.0, "ignite"], "guslar_3": ["storm", 10.0, 17.0, "spell_storm"], "moroz_2": ["frost", 8.0, 15.0, "spell_frost"]}[a[0]]; var z := w.add_zone("aura", p, float(k[1]) * (w.me.st.area() if mine else 1.0), 7.0 if a[0] != "moroz_2" else 8.0, h.peer, float(k[2]) * pw, int(a[4])); z.hero = h; z.elem = k[0]; Vfx.ring(p, z.r, Data.ELEM[k[0]], 0.6, 0, 2.4); Sfx.at(k[3], p, 4.0, 0.8)
		"smith_3":
			var f := Vector3(dir.x, 0, dir.z).normalized(); Game.shake_at(p, 0.8, 20.0); Sfx.at("anvil", p, 4.0, 0.7)
			for i in 5: w.later(i * 0.12, func() -> void: var q := p + f * (3.0 + i * 3.4); q.y = w.level.height(q.x, q.z); Vfx.ring(q, 3.6, Color("ffb347"), 0.4, 0, 2.4); Vfx.burst("dust", q, Color("9a8468"), 2.0); Vfx.burst("chip", q, Color("ffcf6a"), 1.8); Sfx.at("slam", q, 0.0, 1.1); Game.shake_at(q, 0.3, 16.0); if mine: Net.req("area", [q + Vector3(0, 0.5, 0), 3.2 * w.me.st.area(), 130.0 * pw, {"stun": 1.2}, 12.0]))
		"witch_2":
			Vfx.burst("blood", p + Vector3(0, 1.2, 0), Color("ff3a4a"), 2.0); Vfx.ring(p, 5.0, Color("ff5a6a"), 0.6, 0, 2.2); Sfx.at("curse", p, 2.0, 1.3)
			if mine: w.me.st.hp = maxf(w.me.st.hp - w.me.st.max_hp() * 0.2, 1.0); w.me.brew = 8.0; w.me.st.scd = [0.0, 0.0]
		"witch_3":
			var c := p + Vector3(dir.x, 0, dir.z).normalized() * 9.0; Sfx.at("spell_bog", p, 4.0); Vfx.ring(c, 9.0, Color("9be24a"), 0.8, 0, 2.0); for i in 7: var an := i * TAU / 6.0; var q := c + (Vector3(cos(an), 0, sin(an)) * 5.5 if i < 6 else Vector3.ZERO); q.y = w.level.height(q.x, q.z); w.add_zone("bog", q, 3.2, 7.0, h.peer, 13.0 * pw, int(a[4]) + i)
		"ranger_2": var q := _aim(w, h, dir, 34.0); w.add_zone("arrows", q, 6.0 * (w.me.st.area() if mine else 1.0), 4.0, h.peer, 26.0 * pw, int(a[4])); Sfx.at("w_bow", p, 4.0, 0.7)
		"ranger_3":
			Sfx.at("falcon", p, 4.0)
			for i in 7: w.later(i * 0.1, _falcon.bind(w, h, dir, pw, mine))
		"jester_2":
			var z := w.add_zone("decoy", p, 6.0, 5.0, h.peer, 120.0 * pw, int(a[4])); z.dir = Vector3(dir.x, 0, dir.z).normalized(); h.unseen = true; w.later(4.0, func() -> void: if is_instance_valid(h): h.unseen = false); Vfx.burst("smoke", p + Vector3(0, 1, 0), Color("8a5aa0"), 2.4); Sfx.at("blink", p, 3.0); if mine: w.me.veil = 4.0
		"jester_3":
			var g := RandomNumberGenerator.new(); g.seed = int(a[4]); var n := g.randi() % 7; Sfx.at("pop", p, 3.0); Game.ui.hud.word(p + Vector3(0, 2.6, 0), ["Гром!", "Пламя!", "Лёд!", "Гроши!", "Лекарство!", "Петухи!", "Всё разом!"][n], Color("ffd94a"))
			for k in ([n] if n < 6 else [0, 1, 2, 3, 4]):
				match k:
					0: for i in 6: w.later(i * 0.15, func() -> void: var q := p + Vector3(g.randf_range(-9, 9), 0, g.randf_range(-9, 9)); q.y = w.level.height(q.x, q.z); strike(w, q); if mine: Net.req("area", [q + Vector3(0, 0.6, 0), 4.0, 85.0 * pw, {"storm": 60.0 * pw}, 5.0]))
					1: Vfx.explosion(p + Vector3(0, 0.8, 0), 8.0, Color("ff6a1e")); Sfx.at("boom", p, 2.0); if mine: Net.req("area", [p + Vector3(0, 0.8, 0), 8.0, 120.0 * pw, {"fire": 120.0 * pw}, 12.0])
					2: Vfx.burst("frost", p + Vector3(0, 0.8, 0), Color("c9f4ff"), 4.0); Vfx.ring(p, 9.0, Color("8fe0ff"), 0.6, 0, 2.6); if mine: Net.req("area", [p + Vector3(0, 0.8, 0), 9.0, 70.0 * pw, {"frost": 90.0 * pw, "cold": 6}, 4.0])
					3: if mine: w.me.gain(0, 14 + 5 * int(w.desc.depth), p + Vector3(0, 1, 0))
					4: Vfx.burst("rise", p, Color("7dff9a"), 3.0); if w.me.global_position.distance_to(p) < 12.0: w.me.heal(w.me.st.max_hp() * 0.35)
					5: for i in 5: w.later(i * 0.12, func() -> void: var q := p + dir * (4.0 + i * 3.0); q.y = w.level.height(q.x, q.z); Vfx.explosion(q + Vector3(0, 0.6, 0), 3.4, Color("ff8a3a"), false); Sfx.at("rooster", q, 0.0, 1.2); if mine: Net.req("area", [q + Vector3(0, 0.6, 0), 3.4, 90.0 * pw, {"fire": 50.0 * pw}, 8.0]))
		"bogatyr_2":
			var f := Vector3(dir.x, 0, dir.z).normalized(); Sfx.at("shield", p, 4.0, 0.7); if mine: w.me.velocity = f * 34.0 + Vector3(0, 2.0, 0); w.me.inv = 0.6
			for i in 6: w.later(i * 0.08, _ram.bind(w, h, pw, mine, i))
		"bogatyr_3":
			Vfx.ring(p, 16.0, Color("ffd98a"), 0.9, 0, 2.6); Vfx.burst("rise", p, Color("ffd98a"), 3.0); Sfx.at("roar", p, 4.0, 1.4)
			if w.me.ok() and w.me.global_position.distance_to(p) < 16.0: w.me.fury = 9.0; w.me.fury_n = 0.35; w.me.fury_run = 0.0; if mine: w.me.st.barrier += 40.0 * pw
		"pushkar_2":
			var s := Shot.new(); s.side = 1; s.pos = h.eye(); s.vel = dir * 13.0 + Vector3(0, 3.5, 0); s.grav = 18.0; s.life = 2.5; s.col = Color("ff7a26"); s.trail = "puff"; s.node = w.orb(Color("ff7a26"), 0.9)
			s.on_end = func(q: Vector3) -> void: _keg(w, q, pw, mine)
			w.shoot(s); Sfx.at("throw", p, 3.0)
		"pushkar_3":
			var c := _aim(w, h, dir, 46.0); var g := RandomNumberGenerator.new(); g.seed = int(a[4]); Sfx.at("w_mortar", p, 5.0, 0.7); Vfx.ring(c, 8.0, Color("ff9a4a"), 3.6, 2, 1.2)
			for i in 12: w.later(0.6 + i * 0.24, func() -> void: var q := c + Vector3(g.randf_range(-6.5, 6.5), 0, g.randf_range(-6.5, 6.5)); q.y = w.level.height(q.x, q.z); var s := w.foe_shot(q + Vector3(3, 22, 0), Vector3(-3, -22, 0) / 0.4, 0.0, Color("ff9a4a"), 1.2, {"life": 0.4, "ghost": 1, "trail": "fire"}); s.r = 0.0; s.on_end = func(_x: Vector3) -> void: Vfx.explosion(q + Vector3(0, 0.6, 0), 4.0, Color("ff9a4a"), i % 3 == 0); Sfx.at("boom", q, 0.0, 1.1); Game.shake_at(q, 0.3, 20.0); if mine: Net.req("area", [q + Vector3(0, 0.6, 0), 3.8 * w.me.st.area(), 80.0 * pw, {"fire": 25.0 * pw}, 8.0]))
		"guslar_2": var z := w.add_zone("dance", p, 12.0, 4.0, h.peer, pw, int(a[4])); z.hero = h; Sfx.at("song", p, 4.0, 1.4)
		"moroz_3":
			Sfx.at("spell_frost", p, 4.0, 1.2); var b := dir
			for i in 9: var s := Shot.new(); s.side = 0 if mine else 1; s.pos = h.eye() + b * 0.6; s.vel = b.rotated(Vector3.UP, (i - 4) * 0.1) * 48.0; s.life = 1.3; s.r = 0.3; s.dmg = 85.0 * pw; s.pierce = 8; s.col = Color("8fe0ff"); s.trail = "frost"; s.o = {"src": "item", "push": 4.0, "st": {"frost": 40.0 * pw, "cold": 3}}; s.node = w.orb(Color("8fe0ff"), 0.45); w.shoot(s)
		"volhv_2":
			Vfx.burst("magic", p + Vector3(0, 1, 0), Color("ff8a5a"), 2.8); Vfx.ring(p, 5.0, Color("ff8a5a"), 0.6, 0, 2.4); Sfx.at("howl", p, 5.0); if mine: w.me.fury = 10.0; w.me.fury_n = 0.35 * (0.7 + 0.3 * pw); w.me.fury_run = 0.25; w.me.wolf = 10.0
		"volhv_3":
			var r := 10.0 * (w.me.st.area() if mine else 1.0); Vfx.ring(p, r, Color("7dffb0"), 0.8, 0, 2.6); Sfx.at("root", p, 6.0, 0.7); Game.shake_at(p, 0.5, 20.0); for i in 16: var an := i * TAU / 8.0; var q := p + Vector3(cos(an), 0, sin(an)) * r * (0.45 if i < 8 else 0.85); q.y = w.level.height(q.x, q.z); Vfx.burst("dust", q, Color("6a5a48"), 1.3); Vfx.burst("rise", q, Color("7dffb0"), 0.8)
			if mine: Net.req("area", [p + Vector3(0, 0.6, 0), r, 60.0 * pw, {"stun": 3.0, "rot": 140.0 * pw}, 0.0])
		"jester":
			var s := Shot.new(); s.side = 1; s.pos = h.eye(); s.vel = dir * 15.0 + Vector3(0, 3, 0); s.grav = 17.0; s.life = 2.5; s.col = Color("ff7ad0"); s.trail = "puff"; s.node = w.orb(Color("ff7ad0"), 0.7); s.on_end = func(q: Vector3) -> void: q.y = w.level.height(q.x, q.z); w.add_zone("doll", q, 5.0, 5.0, h.peer, 160.0 * pw, int(a[4])); w.shoot(s); Sfx.at("bells", p, 2.0)
