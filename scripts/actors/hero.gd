class_name Hero
extends CharacterBody3D
## Чур артели глазами остальных: модель, походка, оружие в руках, имя над головой.
const GUNS := ["pishal", "samopal", "samostrel", "gromoboy", "zharpero", "gusli", "samovarka", "fuzeya", "kladenets", "kolovrat", "obrez", "luk", "sulica", "sekira", "repomet", "stuzhemet", "posoh", "kosa", "kartech", "perunnica", "shashka", "medomet", "ostroga", "palka"]
var peer := 1
var w: World
var yaw := 0.0
var pitch := 0.0
var cls := "smith"
var hname := ""
var hpr := 1.0               ## доля здоровья
var bar := 0.0
var lvl := 1
var down := false
var dead := false
var bleed := 0.0
var mounted := false
var gun := "pishal"
var rig: Rig
var model: Node3D
var gun_n: Node3D
var stupa: Node3D
var tag: Label3D
var ground := true
var aiming := false
var carry := ""               ## что несёт в руках
var loud_t := -9.0            ## когда последний раз стрелял: шум будит стаи
var _cn: Node3D
var _kick := 0.0
var _swing := 0.0
var _gest := 0.0
var _np := Vector3.ZERO
var _nv := Vector3.ZERO
var _nt := 0.0
var _ny := 0.0
var _npi := 0.0

var unseen := false             ## отвод глаз: нечисть не замечает
var _hid := 0
func veil_on(t: float) -> void:
	_hid += 1; var k := _hid; unseen = true; Vfx.burst("smoke", eye(), Color("b48bff"), 1.0); if rig: rig.inst("dissolve", 0.45)
	w.later(t, func() -> void: if is_instance_valid(self) and _hid == k: unseen = false; if rig: rig.inst("dissolve", 0.0))
func ok() -> bool: return not down and not dead
func eye() -> Vector3: return global_position + Vector3(0, 1.55, 0)
func threat() -> float: return 0.7 if cls in ["smith", "bogatyr"] else 1.0

func build() -> void:
	collision_layer = 0; collision_mask = 0; _np = global_position; _ny = yaw; refresh_info(); _body()
func refresh_info() -> void:
	var i: Dictionary = Net.players.get(peer, {})
	if i.is_empty(): return
	hname = i.name
	if cls != i.cls or model == null: cls = i.cls; if self is not Player: _body()
	if tag: tag.text = hname
	if rig: rig.inst("paint_a", Color(i.pa)); rig.inst("paint_b", Color(i.pb)); Skins.paint(rig.mis, Skins.of(peer, "h"))
	_reskin()
	if w.desc.kind == "hub" and self is not Player: set_gun(i.w)
func _body() -> void:
	if model: model.queue_free()
	var i: Dictionary = Net.players[peer]; cls = i.cls; model = Models.inst(Data.CLASSES[cls].model); add_child(model); rig = Rig.new(); rig.setup(model); rig.inst("paint_a", Color(i.pa)); rig.inst("paint_b", Color(i.pb)); Skins.paint(rig.mis, Skins.of(peer, "h")); var g := gun; gun = ""; set_gun(g if g != "" else String(i.w))
	if tag == null and self is not Player: tag = Label3D.new(); tag.font = load("res://assets/fonts/AlegreyaSans-Bold.ttf"); tag.font_size = 44; tag.pixel_size = 0.0045; tag.outline_size = 12; tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED; tag.position.y = 2.25; tag.modulate = Color("ffe9c0"); tag.text = hname; tag.fixed_size = false; add_child(tag)
func set_gun(g: String) -> void:
	if g == gun or not Data.WEAPONS.has(g): return
	gun = g
	if gun_n: gun_n.queue_free(); gun_n = null
	if rig and rig.has("weapon"): gun_n = Models.inst(Data.WEAPONS[g].model); rig.n("weapon").add_child(gun_n); Skins.dress(gun_n, Skins.of(peer, "g", gun))
## Роспись ступы, раскраска оружия и спутник: меняются на ходу, когда игрок переоделся на Заставе.
var pet: Pet
func _reskin() -> void:
	if gun_n: Skins.dress(gun_n, Skins.of(peer, "g", gun))
	if stupa: stupa.queue_free(); stupa = null; if mounted: _stupa()
	var id := Skins.of(peer, "p")
	if pet and pet.id != id: pet.queue_free(); pet = null
	if pet == null and id != "" and w and not w.backdrop: pet = Pet.new(); pet.h = self; pet.id = id; w.add_child(pet)
func _stupa() -> void:
	var id := Skins.of(peer, "s"); stupa = Models.inst("p_stupa", Models.prop_mat("stupa") if id == "" else null); add_child(stupa); if id != "": Skins.dress(stupa, id)
	stupa.scale = Vector3.ONE * 1.12
## Ступа и седок качаются как одно целое: висят над землёй, клонятся по ходу и в поворот.
var _lean := Vector2.ZERO       ## крен по ходу и вбок
var _rise := 0.0                ## 0 на земле, 1 в воздухе верхом
static func hover(t: float) -> float: return 0.16 + sin(t * 3.0) * 0.045
func ride(p: Vector3, dt: float) -> Transform3D:
	var f := Vector3(-sin(yaw), 0, -cos(yaw)); var r := Vector3(-f.z, 0, f.x); _rise = move_toward(_rise, 1.0 if mounted else 0.0, dt * 3.4)
	_lean = _lean.lerp(Vector2(clampf(-velocity.dot(f) * 0.011, -0.16, 0.16), clampf(-velocity.dot(r) * 0.013, -0.16, 0.16)), 1.0 - exp(-dt * 7.0))
	return Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, _lean.x) * Basis(Vector3.BACK, _lean.y), p + Vector3(0, hover(w.time) * smoothstep(0.0, 1.0, _rise), 0))

func pack() -> PackedByteArray:
	var b := PackedByteArray(); b.resize(28); var p := global_position; b.encode_float(0, p.x); b.encode_float(4, p.y); b.encode_float(8, p.z); b.encode_half(12, velocity.x); b.encode_half(14, velocity.y); b.encode_half(16, velocity.z); b.encode_half(18, fposmod(yaw, TAU)); b.encode_half(20, pitch)
	b[22] = (1 if ground else 0) | (2 if aiming else 0) | (4 if down else 0) | (8 if dead else 0) | (16 if mounted else 0); b[23] = int(clampf(hpr, 0, 1) * 255.0); b[24] = GUNS.find(gun); b[25] = clampi(int(bar), 0, 255); b[26] = clampi(lvl, 0, 255); return b
func unpack(b: PackedByteArray) -> void:
	var p := Vector3(b.decode_float(0), b.decode_float(4), b.decode_float(8))
	if not p.is_finite(): return
	if _np.distance_to(p) > 8.0: global_position = p
	_np = p; _nv = Vector3(b.decode_half(12), b.decode_half(14), b.decode_half(16)).limit_length(60.0); _ny = b.decode_half(18); _npi = clampf(b.decode_half(20), -1.6, 1.6); _nt = 0.0; var f := b[22]; ground = f & 1; aiming = f & 2; down = f & 4; dead = f & 8; set_mount(f & 16 != 0); hpr = b[23] / 255.0; set_gun(GUNS[clampi(b[24], 0, GUNS.size() - 1)]); bar = b[25]; lvl = b[26]

func set_mount(on: bool) -> void:
	if on == mounted: return
	mounted = on
	if on and stupa == null: _stupa()
	if stupa: stupa.visible = on
	Vfx.burst("smoke", global_position, Color("b8c8d8"), 0.8); Sfx.at("mount", global_position, -2.0)

func _process(dt: float) -> void:
	dt = minf(dt, 0.06); _nt += dt; var k := 1.0 - exp(-dt * 14.0); global_position = global_position.lerp(_np + _nv * minf(_nt, 0.15), k); velocity = _nv; yaw = lerp_angle(yaw, _ny, k); pitch = lerpf(pitch, _npi, k); pose(dt)
	if model: model.visible = not dead
	if tag: tag.visible = not dead; tag.modulate = Color("ff6a5a") if down else Color("ffe9c0"); tag.text = hname + (" — поднимите!" if down else "")

## Эмоция: слово и телодвижение. Любой шаг, удар или рана её прерывают.
const EMO := {"em_bow": 2.0, "em_dance": 9.0, "em_cheer": 2.4, "em_help": 2.6, "em_come": 2.2, "em_thanks": 2.2, "em_laugh": 2.6, "em_angry": 2.4}
var emo := ""
var emo_t := 0.0
var emo_freeze := -1.0          ## проверкам: застыть на этой секунде
func emote(k: String) -> void:
	if not EMO.has(k) or dead: return
	speak(k); if down or mounted or carry != "": return
	emo = k; emo_t = 0.0; if gun_n: gun_n.visible = false
func emo_stop() -> void:
	emo = ""; if gun_n: gun_n.visible = true
func pose(dt: float) -> void:
	if emo != "": emo_t = emo_t + dt if emo_freeze < 0.0 else emo_freeze; if emo_t > float(EMO[emo]) or Vector2(velocity.x, velocity.z).length() > 1.6 or down or mounted or _kick > 0.5: emo_stop(); if model == null: return
	_kick = move_toward(_kick, 0.0, dt * 7.0); _swing = move_toward(_swing, 0.0, dt * 3.4); _gest = move_toward(_gest, 0.0, dt * 2.6)
	if mounted or _rise > 0.0:
		var q := ride(Vector3.ZERO, dt); var u := smoothstep(0.0, 1.0, _rise); model.transform = q * Transform3D(Basis(), Vector3(0, 0.36 * u, 0)) # стоит на дне ступы и клонится вместе с ней
		if stupa and stupa.visible: stupa.transform = q.scaled_local(Vector3.ONE * 1.12)
		if tag: tag.position.y = 2.25 + 0.62 * u
	else: model.rotation = Vector3(0, yaw, 0); model.position = Vector3.ZERO
	var v := Vector2(velocity.x, velocity.z).length()
	if down: rig.tick(dt, 0, 1, false, "down")
	elif emo != "": rig.tick(dt, 0.0, 1.7, not ground, emo, emo_t)
	elif carry != "": rig.tick(dt, v, 1.7, not ground, "carry")
	elif _gest > 0.0: rig.tick(dt, v, 1.7, not ground, "cast", 0.0, _gest)
	elif Data.WEAPONS[gun].mode == "melee": rig.tick(dt, v, 1.7, not ground, "sword", 1.0 if _swing > 0.7 else 0.0, _swing if _swing <= 0.7 else 0.0)
	elif w.desc.kind == "hub" and v > 2.0: rig.tick(dt, v, 1.7, not ground)
	else: rig.tick(dt, 0.0 if mounted else v, 1.7, not ground, "gun", 0.0, _kick, pitch)

func gesture() -> void: _gest = 1.0
var _said := -99.0
## Сказать вслух. Умения звучат всегда, прочее не чаще раза в несколько секунд.
func speak(k: String, chance: float = 1.0) -> void:
	var must := k == "abil" or k.begins_with("sp_"); var gap := 9.0 if must else (0.5 if k.begins_with("em_") else 4.0); if must: chance *= 0.45
	if w == null or w.time - _said < gap or randf() > chance: return
	if Voice.say(self, k, k.begins_with("em_") or k.begins_with("stick") or k == "down"): _said = w.time
func set_carry(k: String) -> void:
	carry = k
	if _cn: _cn.queue_free(); _cn = null
	if k == "": Vfx.burst("puff", global_position + Vector3(0, 1.1, 0), Color("ff7a26"), 0.8); return
	_cn = Models.inst("p_coal", Models.prop_mat("thing")); _cn.scale = Vector3.ONE * 1.3; var l := OmniLight3D.new(); l.light_color = Color("ff7a26"); l.light_energy = 2.0; l.omni_range = 6.0; _cn.add_child(l)
	if self is Player: (self as Player).cam.add_child(_cn); _cn.position = Vector3(0, -0.42, -0.85)
	else: add_child(_cn); _cn.position = Vector3(0, 1.1, 0)
	Sfx.at("ignite", global_position, -4.0, 1.4)
## Чужой выстрел: только вид и звук.
func see_shot(a: Array) -> void:
	var g := String(a[0]); if not Data.WEAPONS.has(g): return
	var d: Dictionary = Data.WEAPONS[g]; var from := global_position + Vector3(0, 1.3, 0) + Basis(Vector3.UP, yaw) * Vector3(0.22, 0, -0.75); _kick = 1.0; loud_t = w.time; Sfx.at("w_" + String(d.sfx), from, 0.0); var col := gun_col(g); Vfx.light(from, col, 1.8, 6.0, 0.08)
	match String(d.mode):
		"hitscan", "pellet", "chain":
			for e: Vector3 in a[1]:
				if d.mode == "chain": Vfx.bolt(from, e, col, 0.07)
				elif d.has("arcs"): Vfx.bolt(from, e, col, 0.12, 0.22, 0.03)
				else: Vfx.tracer(from, e, col, 0.05 if d.mode == "pellet" else 0.09, 0.12)
		"stream": Vfx.burst("jet", from + (a[1][0] - from).normalized() * 0.3, col, 1.0, (a[1][0] - from).normalized())
		_: ghost(g, from, a[1][0])
	if d.mode != "stream": Vfx.flare("p_muzzle", from, col, 0.7, 0.06)
func gun_col(g: String) -> Color: return {"palka": Color("ffd27a"), "samostrel": Color("ffe2a0"), "zharpero": Color("ff9a3a"), "gusli": Color("b9a2ff"), "samovarka": Color("ff8a2a"), "fuzeya": Color("9fe6ff"), "kolovrat": Color("ffc23a"), "gromoboy": Color("ffa04a"), "luk": Color("ffe2a0"), "stuzhemet": Color("8fe0ff"), "posoh": Color("9dff7a"), "perunnica": Color("a58bff"), "repomet": Color("e29cff"), "kartech": Color("ffc87a"), "medomet": Color("ffb52e"), "ostroga": Color("bfe8f4"), "shashka": Color("ffd0b0"), "obrez": Color("ffb86a")}.get(g, Color("ffd79a"))
func ghost(g: String, from: Vector3, v: Vector3) -> void:
	var s := make_shot(g, from, v); s.side = 1; w.shoot(s)
func make_shot(g: String, from: Vector3, v: Vector3) -> Shot:
	var d: Dictionary = Data.WEAPONS[g]; var s := Shot.new(); s.pos = from; s.vel = v; s.col = gun_col(g); s.life = 4.0; s.far = float(d.range); s.homing = d.get("homing", 0.0)
	match String(d.mode):
		"lob" when g == "medomet": s.node = _thrown("fx_honeypot", 1.0); s.grav = 17.0; s.blast = float(d.blast); s.spin = Vector3(9, 2, 0); s.trail = "puff"; s.r = 0.18; s.on_end = func(p: Vector3) -> void: p.y = w.level.height(p.x, p.z); Vfx.burst("splash", p, Color("ffc24a"), 1.0); w.add_zone("goo", p, 2.3, 2.6, peer, 1.0, 0)
		"lob": s.node = Node3D.new(); var b := Models.inst("p_barrel_fire" if g != "repomet" else "fx_turnip"); b.scale = Vector3.ONE * (0.26 if g != "repomet" else 1.0); s.node.add_child(b); s.grav = 17.0; s.bounce = 2 if g != "repomet" else 3; s.o = {"pop": 1, "damp": 0.72} if g == "repomet" else {}; s.blast = float(d.blast); s.life = 2.4; s.spin = Vector3(9, 2, 0); s.trail = "puff"; s.r = 0.18
		"bow": s.node = _thrown("fx_arrow", 1.0); s.grav = 5.0; s.r = 0.1; s.trail = "puff" if v.length() > 80.0 else ""
		"disc": s.node = _disc(); s.spin = Vector3(0, 30, 0); s.r = 0.35; s.bounce = 3; s.o = {"damp": 0.95}
		_ when g == "ostroga": s.node = _thrown("fx_harpoon", 0.85); s.grav = 3.0; s.r = 0.16
		_ when g == "sulica": s.node = _thrown("fx_spear", 0.85); s.grav = float(d.grav); s.r = 0.18
		_: s.node = w.orb(s.col, 0.42 if g == "zharpero" else (0.55 if g == "posoh" else 0.2)); s.r = 0.1; s.trail = "puff" if g in ["zharpero", "posoh"] else ""
	return s
func _thrown(m: String, sc: float) -> Node3D:
	var n := Node3D.new(); var b := Models.inst(m); b.scale = Vector3.ONE * sc; n.add_child(b); return n
func _disc() -> Node3D:
	var n := Node3D.new(); var m := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = 0.2; t.outer_radius = 0.34; t.rings = 16; t.ring_segments = 6; m.mesh = t; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(3.4, 1.9, 0.5); m.material_override = mt; n.add_child(m); n.add_child(w.orb(Color("ffb02e"), 0.9)); return n
func see_swing(_a: Array) -> void: _swing = 1.0; Sfx.at("w_sword", eye()); Vfx.slash(eye() - Vector3(0, 0.4, 0), yaw, 2.6, gun_col(gun), 1.0 if randf() < 0.5 else -1.0, 0.25, 0.24)

var swarm: Swarm             ## пчёлы вокруг героя
func _bees(k: int) -> void:
	if swarm == null or not is_instance_valid(swarm):
		if k <= 0: return
		swarm = Swarm.make(self)
	swarm.size(k)
## Героя свалили: ближний ящер хвалится.
func _gloat() -> void:
	for e in w.elist: if e.lizard() and not e.dead and not e.asleep and e.global_position.distance_to(global_position) < 16.0: w.later(1.8, func() -> void: if is_instance_valid(e) and not e.dead: Voice.liz(e, "win", 1.0)); return
## Победная речь вожака над упавшим.
func _boast(t: float) -> void: w.later(t, func() -> void: if w.boss and not w.boss.dead: Voice.boss(w.boss, -1, "_kill"))
func on_hero(k: String, a: Array) -> void:
	if Game.dev and k in ["down", "up", "dead"]: print("ГЕРОЙ %s: %s t=%d" % [hname, k, int(w.time)])
	match k:
		"down": speak("down"); down = true; _gloat(); _boast(1.6); Vfx.burst("smoke", eye(), Color("5a6a7a"), 1.0); Game.ui.toast("%s пал. Поднимите его!" % hname) if peer != Net.me() else null
		"dead":
			Voice.grunt(self, "die"); dead = true; down = false
			if Net.count() < 2: _boast(0.5) # один в поле: упавшего поднять некому, вожак говорит сразу
		"up": down = false; dead = false; speak("up"); Vfx.ring(global_position, 3.0, Color("7dff9a"), 0.6); Vfx.burst("rise", global_position, Color("7dff9a"), 1.4); Sfx.at("revive", global_position, 2.0)
		"uncarry": set_carry("")
		"swarm": _bees(int(a[0]))
		"veil": veil_on(float(a[0]) if a.size() > 0 else 1.5)
func come_back() -> void: down = false; dead = false
