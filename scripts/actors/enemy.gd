class_name Enemy
extends Node3D
## Нечисть. Думает только у хозяина; остальные видят сглаженные снимки и сами разыгрывают удары.
const EXTRA := {
	"pech": {"name": "Самоходная печь", "model": "p_pech", "hp": 1500.0, "dmg": 0.0, "speed": 0.0, "r": 1.5, "h": 2.6, "ai": "static", "xp": 0, "gold": 0, "cost": 0.0, "blood": Color("ffb050")},
	"star": {"name": "Упавшая звезда", "model": "p_star", "hp": 900.0, "dmg": 14.0, "speed": 0.0, "r": 1.5, "h": 2.6, "ai": "static", "xp": 60, "gold": 30, "cost": 0.0, "blood": Color("ffe9a0")},
	"target": {"name": "Мишень", "model": "p_target", "hp": 1.0, "flat": 1, "dmg": 0.0, "speed": 0.0, "r": 0.6, "h": 1.5, "ai": "static", "xp": 0, "gold": 0, "cost": 0.0, "blood": Color("ffd98a")},
	"keg": {"name": "Пороховая бочка", "model": "p_barrel_fire", "hp": 14.0, "flat": 1, "dmg": 26.0, "speed": 0.0, "r": 0.45, "h": 1.1, "ai": "static", "xp": 0, "gold": 0, "cost": 0.0, "blood": Color("ff8a2a")},
	"dummy": {"name": "Чучело", "model": "h_dummy", "hp": 1e7, "flat": 1, "dmg": 0.0, "speed": 0.0, "r": 0.6, "h": 2.0, "ai": "static", "xp": 0, "gold": 0, "cost": 0.0, "blood": Color("d8b36a")},
	"goblin": {"name": "Золотой злыдень", "model": "en_zlyden", "hp": 210.0, "dmg": 6.0, "speed": 8.3, "r": 0.5, "h": 1.25, "ai": "flee", "xp": 40, "gold": 60, "cost": 0.0, "blood": Color("ffc53d")},
	"heart": {"name": "Чёрное сердце", "model": "p_heart", "hp": 520.0, "dmg": 12.0, "speed": 0.0, "r": 1.0, "h": 2.4, "ai": "static", "xp": 60, "gold": 25, "cost": 0.0, "blood": Color("c81e4a")},
	"pump": {"name": "Водосос", "model": "p_pump", "hp": 520.0, "dmg": 12.0, "speed": 0.0, "r": 1.3, "h": 4.0, "ai": "static", "xp": 60, "gold": 25, "cost": 0.0, "blood": Color("3fb4ff")},
	"idol": {"name": "Идол", "model": "p_idol", "hp": 900.0, "dmg": 0.0, "speed": 0.0, "r": 1.0, "h": 3.4, "ai": "static", "xp": 0, "gold": 0, "cost": 0.0, "blood": Color("ffd98a")},
	"egg": {"name": "Кощеево яйцо", "model": "boss_egg", "hp": 420.0, "dmg": 0.0, "speed": 0.0, "r": 0.8, "h": 1.9, "ai": "static", "xp": 20, "gold": 10, "cost": 0.0, "blood": Color("b26bff")},
}
var w: World
var id := 0
var type := ""
var def: Dictionary
var elite := ""
var big := 1.0
var hp := 1.0
var max_hp := 1.0
var dmg_mult := 1.0
var dead := false
var hidden := false
var gone := false
var yaw := 0.0
var bound := 1.5
var rad := 0.4
var hgt := 1.8
var rig: Rig
var model: Node3D
var vel := Vector3.ZERO
var knock := Vector3.ZERO
var air := 0.0                ## высота над землёй
var vy := 0.0
var state := "spawn"
var st_t := 0.9
var cd := 1.0
var target: Node3D
var goal := Vector3.ZERO
var atk := ""
var wind := 0.0
var wind_t := 1.0
var hitk := 0.0
var strike := Callable()
var speed_now := 0.0
var fl := 0.0
var dis := 0.0
var bits := 0
var ex := 0
var burn := {}
var rot_ := {}
var chill := 0.0
var chill_n := 0
var frozen := 0.0
var shock := 0.0
var stun := 0.0
var weak_t := 0.0
var last_hit := -9.0           ## когда по нему попадали: для полоски здоровья
var shown_hp := 1.0
var _np := Vector3.ZERO
var _nv := Vector3.ZERO
var _ny := 0.0
var _nt := 0.0
var _path := PackedVector2Array()
var _pi := 0
var _pt := randf() * 0.3
var _tt := 0.0
var _dot := 0.5
var _sep := Vector3.ZERO
var _fr := randi() % 4
var _fx := randf()
var _strafe := 1.0 if randf() < 0.5 else -1.0
var _hist := Vector3.ZERO
var _lt := 0.0
var _side_t := 0.0
var immune := false
var flags := 0                  ## 1 спит на месте, 2 цель главного дела
var asleep := false
var pack := -1                  ## чья стая (у хозяина)
var rec := 0.55                 ## сколько длится провод удара
var ward := 0.0                 ## защита знахарки
var drunk := 0.0                ## хмелён: бьёт вполсилы и еле бредёт
var rage_t := 0.0
var home := Vector3.ZERO
var _wk := randf() * 0.5
var _wake_u := -1.0
var _dclip := "die_b"
var _trot := 0.0

func build() -> void:
	def = Data.ENEMIES.get(type, Data.BOSSES.get(type, EXTRA.get(type if type != "heart" or w.desc.biome != "baikal" else "pump", {}))); home = global_position; asleep = flags & 1 != 0; rad = float(def.r) * big; hgt = float(def.h) * big; bound = hgt * 0.5 + rad + 0.35; _np = global_position; _hist = global_position
	if not def.has("ai"): def = def.duplicate(); def.ai = "boss"
	make_model(); st_t = 0.8; yaw = randf() * TAU
	if elite != "": var l := OmniLight3D.new(); l.light_color = Data.ELITES[elite].col; l.light_energy = 1.6; l.omni_range = 5.0; l.position.y = hgt * 0.6; add_child(l); rig.inst("status", Color(Data.ELITES[elite].col, 0.38))
	if asleep: state = "move"; _wk = randf() * 0.5
	elif def.ai != "static": st_t = 1.0; Vfx.ring(global_position, rad * 3.2, def.blood, 0.6); Vfx.burst("dust", global_position, Color("7a6a58"), 1.0 * big); Vfx.burst("rise", global_position, def.blood, 1.0); Sfx.at("spawn", global_position, -7.0)
	elif type == "goblin": pass
	if type == "goblin": rig.inst("status", Color(1.0, 0.75, 0.2, 0.6)); var gl := OmniLight3D.new(); gl.light_color = Color("ffc53d"); gl.light_energy = 2.4; gl.omni_range = 7.0; gl.position.y = 1.0; add_child(gl)
	if def.ai in ["ghost", "caster", "healer"] and not asleep: rig.inst("dissolve", 1.0)

func make_model() -> void:
	model = Models.inst(def.model if Models.has(def.model) else "en_upyr"); add_child(model); model.scale = Vector3.ONE * big * (1.5 if type == "goblin" else (1.35 if type == "target" else 1.0)); _base = model.scale; rig = Rig.new(); rig.setup(model, {"flyer": "imp", "drake": "imp", "swarm": "hop", "flee": "hop", "bomber": "hop", "tank": "brute", "golem": "brute", "spitter": "brute", "caster": "float", "ghost": "float", "healer": "float", "static": "none"}.get(def.ai, "biped") if not lizard() else "biped")
	rig.gait = {"upyr": "shamble", "volkolak": "beast", "rudokop": "guard", "strelec": "archer", "voevoda": "march", "zmeenysh": "big", "yashka": "lizard", "yakop": "lizard", "yaplev": "lizard", "yapan": "lizard"}.get(type, "")
var _base := Vector3.ONE
func lizard() -> bool: return type in ["yashka", "yakop", "yaplev", "yapan"]
func friend() -> bool: return type == "idol" or type == "pech"
## Проснуться. all: поднять всю стаю (решает хозяин).
func rouse(all: bool) -> void:
	if all:
		if not Net.is_host() or not asleep: return
		var ids := [id]
		if pack >= 0:
			for e in w.elist: if e.pack == pack and e.asleep and e != self: ids.append(e.id)
		Net.ev("h_wake", [ids]); return
	if not asleep: return
	if lizard() and not w.liz and w.me.global_position.distance_to(global_position) < 40.0: w.liz = true; w.me.talk("liz", 1.0 / Net.count())
	elif lizard(): Voice.liz(self, "see", 0.6)
	asleep = false; _wake_u = 0.0; cd = randf_range(0.7, 1.6); state = "move"; st_t = 0.0
	if w.me.global_position.distance_to(global_position) < 40.0: Vfx.flare("p_star", head_pos() + Vector3(0, 0.5, 0), Color("ff5a3a"), 0.7, 0.35); if randf() < 0.5: Sfx.at("a_" + type if Sfx.stream("a_" + type) else "growl", center(), -1.0, randf_range(0.9, 1.5))
## Исчезнуть без награды.
func vanish() -> void:
	dead = true; gone = true; Vfx.burst("smoke", center(), Color("3a3448"), 1.2); queue_free()

func _give(_j: String, _m: String) -> void: pass

# ---------- Форма ----------
func center() -> Vector3: return global_position + Vector3(0, hgt * 0.5, 0)
func aim_point() -> Vector3: return global_position + Vector3(0, hgt * 0.62, 0)
## Куда придётся клинок или струя: у вожаков это ближайшая часть тела.
func near_point(_from: Vector3, _dir: Vector3) -> Vector3: return aim_point()
func head_pos() -> Vector3:
	var o: Vector3 = def.get("head", Vector3(0, hgt * 0.9, 0)); return global_position + Basis(Vector3.UP, yaw) * o * big
func near(p: Vector3) -> float:
	var y := clampf(p.y, global_position.y + rad * 0.5, global_position.y + hgt - rad * 0.5); return maxf(p.distance_to(Vector3(global_position.x, y, global_position.z)) - rad, 0.0)
## [расстояние, голова, часть] или пусто
func test(a: Vector3, b: Vector3, extra: float) -> Array:
	if friend(): return []
	if def.has("hr"):
		var hpp := head_pos(); var c := Geometry3D.get_closest_point_to_segment(hpp, a, b); var hr: float = float(def.hr) * big * 1.12 + extra; var d := c.distance_to(hpp)
		if d < hr: return [maxf(a.distance_to(c) - sqrt(hr * hr - d * d), 0.0), true, 0]
	var q := Geometry3D.get_closest_points_between_segments(a, b, global_position + Vector3(0, rad, 0), global_position + Vector3(0, maxf(hgt - rad, rad + 0.05), 0)); var dd := q[0].distance_to(q[1]); var rr := rad + extra
	if dd < rr: return [maxf(a.distance_to(q[0]) - sqrt(rr * rr - dd * dd), 0.0), false, 1 if _shielded((b - a).normalized()) else 0]
	return []
func _shielded(dir: Vector3) -> bool: return type == "yapan" and not (bits & 36) and not (status_bits() & 36) and dir.dot(fwd()) > 0.3 or (type == "rudokop" or type == "voevoda" and atk == "") and not (bits & 36) and not (status_bits() & 36) and not asleep and dir.dot(fwd()) < -0.45
func part_mul(p: int) -> float: return 0.18 if p == 1 else 1.0
func fwd() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
var fl_t := 0.0
func flash() -> void:
	last_hit = w.time; rig.flinch(0.35 if not this_boss() else 0.0)
	if hp > 0.0 and lizard() and randf() < 0.02: Voice.liz(self, "hurt", 1.0)
	if w.time - fl_t > (0.35 if this_boss() else 0.13): fl = 1.0; fl_t = w.time  # частые попадания не держат тело белым
func this_boss() -> bool: return self is Boss

# ---------- Кадр ----------
func step(dt: float) -> void:
	if dead: _dying(dt); return
	if asleep:
		_sleep(dt); return
	if drunk > 0.0: drunk -= dt; if randf() < dt * 3.0: Vfx.burst("puff", head_pos(), Color("ffd98a"), 0.4)
	if Net.is_host(): _statuses(dt); _brain(dt)
	else: _follow(dt)
	_run_attack(dt); _look(dt)
## Стая у костра: дремлет, пока её не увидят, не услышат и не тронут.
func _sleep(dt: float) -> void:
	_wk -= dt; _lt += dt
	if _wk > 0.0 and _lt < 0.05: return
	var d := w.me.global_position.distance_to(global_position); if d < 24.0 and d > 7.0 and lizard() and randf() < _lt * 0.035: Voice.liz(self, "idle", 1.0) # пока не заметили, ворчат о своём
	if d < 55.0 and rig.style != "none": rotation.y = yaw; global_position.y = w.level.height(global_position.x, global_position.z) + (2.3 if def.ai in ["flyer", "drake"] else 0.0); rig.tick(_lt, 0.0, 1.0, false, ("sleep" if id % 3 == 0 else "watch") if rig.style == "biped" else ""); _pose()
	_lt = 0.0
	if not Net.is_host() or _wk > 0.0: return
	_wk = 0.35
	for h: Hero in w.heroes.values():
		if not h.ok(): continue
		var to := h.global_position - global_position; var l := to.length(); var r := 11.0 if id % 3 == 0 else 15.0
		if h.mounted: r += 4.0
		var fg := w.level.sky.sight(); r *= fg
		if w.time - h.loud_t < 0.8: r = 34.0
		if l < r or (l < 23.0 * fg and id % 3 != 0 and to.normalized().dot(fwd()) > 0.6 and w.sees(head_pos(), h.eye())): rouse(true); return

func _follow(dt: float) -> void:
	_nt += dt; var k := 1.0 - exp(-dt * 13.0); global_position = global_position.lerp(_np + _nv * minf(_nt, 0.16), k); yaw = lerp_angle(yaw, _ny, k); var mv := (global_position - _hist); mv.y = 0; speed_now = lerpf(speed_now, mv.length() / maxf(dt, 0.001), 0.2); _hist = global_position
	if state == "spawn": st_t -= dt; if st_t <= 0.0: state = "move"
func net_state(p: Vector3, y: float, h: float, b: int, e: int) -> void:
	_nv = (p - _np) / 0.066 if _np.distance_to(p) < 4.0 else Vector3.ZERO
	if _np.distance_to(p) > 7.0: global_position = p; _hist = p
	_np = p; _ny = y; _nt = 0.0; hp = h * max_hp; bits = b; ex = e; immune = b & 64 != 0
func status_bits() -> int: return (1 if burn else 0) | (2 if chill > 0 else 0) | (4 if frozen > 0 else 0) | (8 if shock > 0 else 0) | (16 if rot_ else 0) | (32 if stun > 0 else 0) | (64 if immune else 0)
func extra_byte() -> int: return ex

func _look(dt: float) -> void:
	rotation.y = yaw; shown_hp = move_toward(shown_hp, hp / max_hp, dt * 0.8); var b := bits if not Net.is_host() else status_bits(); var fz := b & 4 != 0; hitk = move_toward(hitk, 0.0, dt * 3.2)
	var d2 := w.me.global_position.distance_squared_to(global_position) if w.me else 0.0; var far := d2 > 1600.0; var each := 1 if d2 < 200.0 or w.elist.size() < 14 and not far else (2 if d2 < 900.0 else (3 if d2 < 5000.0 else 7))
	if d2 > 25.0 and w.me and (global_position - w.me.global_position).dot(w.me.look()) < 0.0: each = maxi(each, 4) # за спиной
	elif d2 > 60.0 and w.elist.size() > 80: each += 1 # в большой толпе подробности не видны
	if far != _far: _far = far; for m: MeshInstance3D in rig.mis: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if far else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_af += 1; _ad += dt
	if fz: _ad = 0.0
	elif _af >= each: _animate(_ad); _ad = 0.0; _af = 0
	if state == "spawn":
		if rig.style == "float": rig.inst("dissolve", clampf(st_t, 0.0, 1.0)); _solid = false
		elif rig.style in ["biped", "brute", "hop"]: _sink = -hgt * 1.05 * clampf(st_t / 0.85, 0.0, 1.0)
	elif _sink < 0.0 or not _solid: _sink = 0.0; _solid = true; rig.inst("dissolve", 0.0)
	if fl > 0.0: fl = maxf(fl - dt * 9.0, 0.0); rig.inst("flash", Color(1, 0.95, 0.85, fl * (0.32 if this_boss() else 0.7)))
	var col := Color(0, 0, 0, 0)
	if b & 64 and this_boss(): col = Color(0.75, 0.55, 1.0, 0.6)
	elif b & 4: col = Color(0.55, 0.85, 1.0, 1.0)
	elif b & 1: col = Color(1.0, 0.42, 0.08, 0.7)
	elif b & 8: col = Color(0.62, 0.5, 1.0, 0.65)
	elif b & 16: col = Color(0.55, 0.9, 0.2, 0.65)
	elif b & 2: col = Color(0.45, 0.8, 1.0, 0.5)
	elif elite != "": col = Color(Data.ELITES[elite].col, 0.38)
	if col != _scol: _scol = col; rig.inst("status", col)
	_fx -= dt
	if _fx <= 0.0 and not far:
		_fx = 0.22; var c := center() + Vector3(randf_range(-rad, rad), randf_range(-0.3, 0.5) * hgt * 0.6, randf_range(-rad, rad))
		if b & 1: Vfx.burst("puff", c, Color("ff7a26"), 1.0)
		elif b & 16: Vfx.burst("puff", c, Color("8fe03a"), 0.7)
		elif b & 8 and randf() < 0.5: Vfx.bolt(c, center() + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)), Data.ELEM.storm, 0.03, 0.09, 0.2)
		elif elite in ["fire", "storm", "rot"] and randf() < 0.4: Vfx.burst("puff", c, Data.ELITES[elite].col, 0.8)
var _scol := Color(0, 0, 0, 0)
var _far := false
var _af := randi() % 3
var _ad := 0.0
var _solid := true

func _animate(dt: float) -> void:
	if def.ai == "static": _pulse(dt); return
	var a := atk; var u := atk_u(); var air2: bool = air > 0.15 and def.ai not in ["flyer", "drake"]; var b := bits if not Net.is_host() else status_bits()
	if state == "spawn": a = "emerge" if rig.style == "biped" else ""; u = clampf(1.0 - st_t, 0.0, 1.0) * 1.7
	elif b & 32 and rig.style == "biped": a = "stagger"; u = minf(rig.t * 0.0 + _stag, 1.3)
	elif _wake_u >= 0.0: _wake_u += dt * 1.7; a = "wake" if rig.style == "biped" and atk == "" else atk; u = _wake_u if atk == "" else u; if _wake_u >= 2.0: _wake_u = -1.0
	_stag = _stag + dt if b & 32 else 0.0
	rig.tick(dt, speed_now, {"swarm": 0.9, "flee": 1.2, "tank": 2.3, "golem": 2.5, "spitter": 2.0, "pounce": 3.1, "bomber": 1.0, "shield": 1.7, "knight": 1.9, "spear": 2.1, "mace": 2.4, "acid": 1.8}.get(def.ai, 1.5) * big, air2, a, u)
	if atk != "" and u < 1.0: rig.inst("glow_mul", 1.0 + 2.2 * u); _glow = true
	elif _glow: _glow = false; rig.inst("glow_mul", 1.0 + (1.0 if rage_t > 0.0 else 0.0))
	_pose()
var _stag := 0.0
var _glow := false
func atk_u() -> float: return 0.0 if atk == "" else (clampf(wind / maxf(wind_t, 0.01), 0.0, 1.0) if not _struck else 1.0 + clampf((wind - wind_t) / rec, 0.0, 1.0))
func _pose() -> void:
	var q := rig.rsq; model.scale = _base * Vector3(1.0 + q * 0.6, 1.0 - q, 1.0 + q * 0.6); var rr := rig.rrot
	if def.ai in ["flyer", "drake"]: _trot = lerpf(_trot, clampf(-vel.dot(global_transform.basis.x) * 0.06, -0.5, 0.5), 0.1); rr.z += _trot
	model.rotation = rr; model.position = Vector3(rig.rpos.x, rig.rpos.y, rig.rpos.z) * big + Vector3(0, _sink, 0)
var _sink := 0.0
func _pulse(dt: float) -> void:
	_lt += dt
	if type == "heart": var q := 1.0 + 0.06 * pow(maxf(sin(_lt * 4.2), 0.0), 3.0) + 0.05 * fl; model.scale = Vector3(q, 2.0 - q, q) * big; rig.inst("glow_mul", 0.8 + 1.6 * pow(maxf(sin(_lt * 4.2), 0.0), 3.0))
	elif type == "egg": model.rotation.y += dt * 0.8; model.position.y = 0.5 + sin(_lt * 1.6) * 0.18
	elif type == "idol": rig.inst("glow_mul", 1.0 + 0.7 * sin(_lt * 2.0))
	elif type == "dummy":
		_sway = lerpf(_sway, 0.0, 1.0 - exp(-dt * 3.0)); model.rotation.x = -_sway * cos(_lt * 14.0) * 0.35
		if hp < max_hp:
			_acc += max_hp - hp; hp = max_hp; _sway = minf(_sway + 0.35, 1.0)
			if _acc_t <= 0.0: _acc_t = 3.0
		if _acc_t > 0.0:
			_acc_t -= dt
			if _acc_t <= 0.0: Game.ui.hud.word(head_pos() + Vector3(0, 0.7, 0), "%d урона в секунду" % roundi(_acc / 3.0), Color("ffd98a")); _acc = 0.0
var _sway := 0.0
var _acc := 0.0
var _acc_t := 0.0

func _dying(dt: float) -> void:
	dis += dt / 1.35; vy -= 22.0 * dt; global_position += (knock + Vector3(0, vy, 0)) * dt; knock *= exp(-dt * 2.5); var g := w.level.height(global_position.x, global_position.z)
	if global_position.y < g:
		if vy < -5.0 and _thud == false: _thud = true; Vfx.burst("dust", global_position, Color("7a6a58"), 0.7 * big)
		global_position.y = g; vy = 0.0; knock *= 0.8
	if def.ai != "static": rig.tick(dt, 0.0, 1.0, false, _dclip, minf(dis * 1.5, 1.98)); _pose()
	rig.inst("dissolve", clampf((dis - 0.42) * 1.85, 0.0, 1.0) if def.ai != "static" else clampf(dis * 2.2, 0.0, 1.0))
	if dis >= 1.0: gone = true; queue_free()
var _thud := false

func die(dir: Vector3) -> void:
	dead = true; strike = Callable(); knock = dir * 0.9; vy = 2.0 + dir.length() * 0.25; rig.inst("flash", Color(1, 1, 1, 0)); rig.inst("glow_mul", 0.6); var c := center(); _sink = 0.0
	_dclip = {"biped": "die_b" if dir.dot(fwd()) < 0.0 or dir.length() < 0.1 and randf() < 0.5 else "die_f", "float": "die_s", "brute": "die_t", "hop": "die_p", "imp": "die_w"}.get(rig.style, "die_b"); if lizard(): Voice.liz(self, "die", 0.4)
	Vfx.burst("blood", c, def.blood, 1.6 * big); Vfx.burst("smoke", c, (def.blood as Color).darkened(0.65), 0.9 * big); Vfx.burst("soul", c, (def.blood as Color).lightened(0.4)); Sfx.at("die_" + type if Sfx.stream("die_" + type) else "die", c, -2.0, 1.0 / maxf(big, 0.5))
	if type in ["heart", "egg", "star"]: Vfx.explosion(c, 5.0, def.blood); Sfx.at("boom", c)
	if type == "target": Vfx.burst("chip", c, Color("e8c070"), 2.0); Sfx.play("target", -2.0, randf_range(0.95, 1.1)); dis = 0.5
	if type == "keg": var kp := global_position; Vfx.explosion(c, 5.4, Color("ff7a1e")); Vfx.burst("bigsmoke", c, Color("4a4448"), 0.8); Sfx.at("boom", c, 4.0, 0.85); Game.shake_at(c, 0.7, 26.0); w.foe_blast(kp, 4.4, 26.0 * dmg_mult, {"burn": 1.0, "push": 11.0}); dis = 0.6
	match elite:
		"fire": var p := global_position; Vfx.warn(p, 4.2, 1.0, Color("ff6a1e")); w.later(1.0, func() -> void: Vfx.explosion(p, 4.2, Color("ff6a1e")); Sfx.at("boom", p); w.foe_blast(p, 4.2, 22.0 * dmg_mult, {"burn": 1.0}))
		"rot": w.add_zone("foe_rot", global_position, 3.4, 6.0, 0, 9.0 * dmg_mult, 0)
		"frost": Vfx.burst("frost", c, Color("a8ecff"), 2.0)
		"gold": Vfx.burst("coin", c, Color("ffd23f"), 2.0)

# ---------- Урон (только у хозяина) ----------
func damage(d: float, from: int, st: Dictionary, push: Vector3, _part: int = 0) -> float:
	if dead or hidden or state == "gone": return 0.0
	if immune and (is_boss() or not st.has("slay")): return 0.0
	if friend() and from != 0: return 0.0
	if asleep: d *= 1.5; rouse(true)
	if ward > 0.0: d *= 0.35
	if shock > 0.0: d *= 1.1
	if frozen > 0.0: d *= 1.15
	d += _apply(st, from, d); hp -= d; last_hit = w.time
	if st.has("slay") and not is_boss(): hp = 0.0 # палка выстрелила
	if type == "pech": hp = maxf(hp, 1.0) # печь глохнет, но не гибнет: иначе дело не закончить
	if float(st.get("exec", 0.0)) > 0.0 and hp / max_hp < float(st.exec) and not is_boss() and def.ai != "static": hp = 0.0
	if def.ai != "static" and not is_boss():
		var mass := {"tank": 5.0, "golem": 7.0, "spitter": 4.0, "knight": 4.0, "shield": 3.2, "swarm": 0.6}.get(def.ai, 1.0) * big * big * (1.6 if elite != "" else 1.0) as float; knock += push / mass
		if push.length() / mass > 5.5 and air <= 0.05: vy = minf(push.length() / mass * 0.55, 7.0); air = 0.06
		if push.length() / mass > 9.0 and atk != "" and wind < wind_t: cancel()
	on_hurt(d, from, _part)
	if hp <= 0.0 and not dead: _kill(from, push)
	return d
func on_hurt(_d: float, _from: int, _p: int) -> void: pass
## Страж врат или зверь: у него полоса здоровья во весь экран.
func guard() -> bool: return flags & 4 != 0
func is_boss() -> bool: return Data.BOSSES.has(type)
func _kill(from: int, push: Vector3) -> void:
	var crew := 1.0 / (1.0 + 0.5 * (Net.count() - 1)) # врагов в артели больше, а гроши и опыт получает каждый
	if rot_ and int(rot_.n) >= 1:
		for e in w.in_radius(center(), 4.5): if e != self: e._apply({"rot": float(rot_.dps) * 2.5}, int(rot_.by), 0.0)
	var g := w.director.purse(self) if w.director else 0.0; var x := float(def.xp) * (2.5 if elite != "" else 1.0) * (3.0 if big > 1.3 else 1.0) * (1.0 + 0.1 * Game.ed())
	if flags & 8: g = 0.0; x = 0.0 # лишняя нечисть у врат: ни грошей, ни опыта
	Net.ev("h_die", [id, from, push.limit_length(9.0), roundi(x * crew), int(g + (randf() if g > 0.0 else 0.0))])
	if type == "keg": var kp := center(); w.later(0.1, func() -> void: w.area(from, kp, 5.4, 95.0 * (1.0 + 0.28 * int(w.desc.depth)), {"fire": 40.0}, 12.0))
	if w.director: w.director.on_death(self)

## Стихии и их сочетания. Возвращает прибавку к урону.
func _apply(st: Dictionary, from: int, d: float) -> float:
	var add := 0.0; var bs: bool = is_boss() or def.ai == "static"; st = w.level.sky.bend(st)
	if st.has("stun") and not bs: _stun(float(st.stun))
	if st.has("fire"):
		if rot_: var q := float(st.fire) * 0.8 + float(rot_.dps) * 2.5; rot_ = {}; Net.ev("h_react", [id, "flare", center()]); _boom.call_deferred(center(), 3.6, q, from)
		elif chill > 0.0 or frozen > 0.0:
			chill = 0.0; chill_n = 0; frozen = 0.0; add += float(st.fire) * 0.8; Net.ev("h_react", [id, "steam", center()]); if not bs: _stun(1.2)
		else:
			var bd := float(st.fire) * 0.33; var was := float(burn.get("dps", 0.0)); burn = {"t": 4.0 if st.has("long") else 3.0, "dps": clampf(was + bd * 0.6, bd, maxf(bd * 3.0, was)) if st.has("long") else maxf(bd, was), "by": from}
	if st.has("frost"):
		if shock > 0.0: shock = 0.0; add += float(st.frost) * 0.9 + _crack(bs); Net.ev("h_react", [id, "shatter", center()])
		else:
			if burn: burn = {}
			chill = 3.0; chill_n += int(st.get("cold", 1))
			if chill_n >= 5 and not bs: chill_n = 0; frozen = 1.8; cancel(); Net.ev("h_react", [id, "freeze", center()])
	if st.has("storm"):
		if frozen > 0.0 or chill > 0.0: chill = 0.0; chill_n = 0; frozen = 0.0; add += float(st.storm) * 0.9 + _crack(bs); Net.ev("h_react", [id, "shatter", center()])
		elif rot_ and float(st.get("noplague", 0.0)) == 0.0:
			Net.ev("h_react", [id, "plague", center()]); var rd := rot_.duplicate(); rot_ = {}
			for e in w.in_radius(center(), 7.0): if e != self and not e.friend(): e.rot_ = {"t": 5.0, "dps": maxf(float(e.rot_.get("dps", 0.0)), float(rd.dps) * 0.8), "by": from, "n": int(rd.get("n", 1))}; e.shock = 4.0 # не складывать: в толпе зараза росла бы без предела
		else: shock = 4.0
	if st.has("rot"): var cap := 9 if st.has("deep") else 6; var rk := 0.2 if st.has("deep") else 0.16; var n := mini(int(rot_.get("n", 0)) + 1, cap); rot_ = {"t": 5.0, "dps": minf(float(rot_.get("dps", 0.0)) + float(st.rot) * rk, float(st.rot) * rk * cap + float(rot_.get("dps", 0.0)) * 0.5), "by": from, "n": n}
	return add
## Доля от здоровья при расколе. С передышкой, иначе дробь двух стихий снимает вожака за секунды.
var _crack_t := -9.0
func _crack(bs: bool) -> float:
	if w.time - _crack_t < (2.0 if bs else 1.2): return 0.0
	_crack_t = w.time; return max_hp * (0.004 if bs else 0.04)
func _boom(p: Vector3, r: float, q: float, from: int) -> void: w.area(from, p, r, q, {}, 7.0)
func _stun(t: float) -> void:
	if t > stun: stun = t
	cancel()
func cancel() -> void:
	if atk != "" and not is_boss(): Net.ev("h_atk", [id, "cancel", []])

func _statuses(dt: float) -> void:
	chill = maxf(chill - dt, 0.0); frozen = maxf(frozen - dt, 0.0); shock = maxf(shock - dt, 0.0); stun = maxf(stun - dt, 0.0); ward = maxf(ward - dt, 0.0); rage_t = maxf(rage_t - dt, 0.0); if chill <= 0.0: chill_n = 0
	_dot -= dt
	if _dot <= 0.0:
		_dot = 0.5
		for q: Array in [[burn, "fire"], [rot_, "rot"]]:
			var o: Dictionary = q[0]
			if o.is_empty(): continue
			o.t -= 0.5; var d := float(o.dps) * 0.5
			if immune or hidden: d = 0.0
			hp -= d; if d > 0.5: Net.to(int(o.by), "h_nums", [[[id, d, q[1]]]])
			if o.t <= 0.0 and q[1] == "fire": burn = {}
			elif o.t <= 0.0: rot_ = {}
			if hp <= 0.0 and not dead: _kill(int(o.by), Vector3.ZERO); return

# ---------- Разум (только у хозяина) ----------
func _pick_target() -> void:
	var best: Node3D = null; var bd := 1e9; var p := global_position
	for z in w.zones:
		if z.kind in ["doll", "decoy"] and z.pos.distance_to(p) < 22.0 or z.kind == "bear" and z.pos.distance_to(p) < 9.0 and id % 3 > 0: target = z; return
	for h: Hero in w.heroes.values():
		if h.ok() and not h.unseen and not w.haven(h.global_position): var d := h.global_position.distance_to(p) * h.threat(); if d < bd: bd = d; best = h
	if w.director and w.director.idol and is_instance_valid(w.director.idol) and not w.director.idol.dead and w.director.idol_on and id % 3 != 0 and bd > 7.0: best = w.director.idol
	target = best
func tpos() -> Vector3: return target.global_position if is_instance_valid(target) else global_position
func dmg() -> float: return float(def.dmg) * dmg_mult * (1.0 if drunk <= 0.0 else (0.8 if is_boss() else 0.5))
func slow() -> float:
	var v := 0.6 if chill > 0.0 and not is_boss() else 1.0
	if drunk > 0.0 and not is_boss(): v *= 0.6
	for z in w.zones: if z.kind in ["bog", "ice", "mead", "goo"] and z.pos.distance_to(global_position) < z.r: v *= 0.55; break
	return v * (1.3 if rage_t > 0.0 else 1.0)

func _brain(dt: float) -> void:
	if not is_instance_valid(target): target = null # цель могла исчезнуть: вышла из игры или погибла
	if state == "spawn": st_t -= dt; if st_t <= 0.0: state = "move"; cd = randf_range(0.3, 1.0)
	if def.ai == "static": _static(dt); return
	_tt -= dt; if _tt <= 0.0: _tt = 0.5; _pick_target()
	if frozen > 0.0 or stun > 0.0 or state == "spawn": vel = Vector3.ZERO; _move(dt, Vector3.ZERO); return
	cd -= dt * (1.0 if chill <= 0.0 else 0.7) * (1.0 + 0.025 * int(w.desc.depth)) * (1.35 if rage_t > 0.0 else 1.0)
	if target == null: _move(dt, Vector3.ZERO); return
	var to := tpos() - global_position; var d: float = Vector2(to.x, to.z).length() - (target.rad if target is Enemy else 0.0)
	if atk != "": _move(dt, Vector3.ZERO); _face(to, dt, 4.5 if atk_u() < 0.75 else 0.0); return
	var sp: float = float(def.speed) * slow() * w.om("speed") * (1.15 if elite == "gold" else 1.0) * (0.92 if big > 1.3 else 1.0) * (1.0 + minf(maxf(d - 22.0, 0.0) * 0.03, 0.6)); var want := Vector3.ZERO; var dirn := to.normalized()
	match String(def.ai):
		"melee", "swarm", "tank", "shield", "pounce", "bomber", "knight", "golem", "spear", "mace":
			if d > float(def.reach) * 0.72 * maxf(big, 1.0): want = _toward(tpos(), dt)
			_face(to if d < 6.0 or want == Vector3.ZERO else want, dt, 7.0)
			if def.ai in ["swarm", "pounce"] and d > 6.0: want = want.rotated(Vector3.UP, sin(w.time * 1.7 + id) * 0.5)
			elif d > 5.0 and d < 24.0: want = want.rotated(Vector3.UP, sin(float(id) * 2.4) * 0.38)   # обходят с боков, а не идут цепочкой
			if cd <= 0.0: _melee_choice(d)
		"ranged", "caster", "spitter", "healer", "acid":
			_side_t -= dt; if _side_t <= 0.0: _side_t = randf_range(1.5, 3.5); _strafe = [-1.0, 0.0, 1.0][randi() % 3]
			var ideal: float = {"ranged": 14.0, "caster": 11.0, "spitter": 9.0, "healer": 17.0, "acid": 12.0}[def.ai]
			if d > ideal + 5.0 or not _sight(): want = _toward(tpos(), dt)
			elif d < ideal - 5.0 and def.ai != "spitter": want = -dirn
			else: want = dirn.cross(Vector3.UP) * _strafe * 0.6
			_face(to, dt, 8.0)
			if cd <= 0.0 and d < float(def.reach): _far_choice(d)
		"flyer", "ghost", "drake":
			_side_t -= dt; if _side_t <= 0.0: _side_t = randf_range(1.2, 2.6); _strafe = -_strafe
			var id2 := 9.0 if def.ai == "flyer" else (12.0 if def.ai == "drake" else 10.0)
			want = (dirn * clampf((d - id2) * 0.35, -1.0, 1.0) + dirn.cross(Vector3.UP) * _strafe * 0.7); _face(to, dt, 8.0); _sight()
			if cd <= 0.0 and d < float(def.reach) and _see: _far_choice(d)
		"flee": want = _flee(dt); _face(want, dt, 9.0)
	want.y = 0; _move(dt, want.limit_length(1.0) * sp)
	if elite in ["storm", "rot"]:
		_lt -= dt; if _lt <= 0.0 and d < 18.0: _lt = 5.0; Net.ev("h_atk", [id, "e_" + elite, _args()])
var _fg := Vector3.ZERO
func _flee(dt: float) -> Vector3:
	_side_t -= dt
	if _side_t <= 0.0 or global_position.distance_to(_fg) < 4.0:
		_side_t = 4.0; var bs := -1e9
		for s: Dictionary in w.level.pois.site:
			var q := w.level.at(s.p); var m := 1e9; for h: Hero in w.heroes.values(): m = minf(m, h.global_position.distance_to(q))
			var sc := m - q.distance_to(global_position) * 0.6 + randf() * 14.0; if sc > bs: bs = sc; _fg = q
	return _toward(_fg, dt)
func act(k: String) -> void: Net.ev("h_atk", [id, k, _args()])
func _far_choice(d: float) -> void:
	match String(def.ai):
		"ranged":
			if _see: act("volley" if d > 13.0 and randf() < 0.35 else "shot")
			else: cd = 0.4
		"caster":
			if _see: act(["lob", "lob", "hex"][randi() % 3] if type != "rusalka" else ("song" if d < 12.0 and randf() < 0.45 else ["lob", "bubbles"][randi() % 2]))
			else: cd = 0.4
		"flyer": act("dive" if randf() < 0.4 and d < 14.0 else "fireball")
		"drake": act("breathe" if randf() < 0.5 and d < 17.0 else "fan3")
		"ghost": act(["shards", "shards", "wail", "blink"][randi() % 4] if type != "polud" else ["reap", "reap", "heat", "blink"][randi() % 4])
		"spitter":
			if d < 4.6: act("belly")
			elif d > 5.0 and d < 13.0 and _see and randf() < 0.4: act("tongue")
			else: act("glob")
		"acid":
			if d < 4.2: act("tail")
			elif not _see: cd = 0.4
			else: act("spray" if d < 13.0 and randf() < 0.42 else "acid")
		"healer":
			var hurt := 0
			for e in w.in_radius(global_position, 16.0): if e != self and e.def.ai != "static" and not e.is_boss() and (e.hp < e.max_hp * 0.8 or e.ward <= 0.0): hurt += 1
			if hurt > 0: act("mend")
			elif _see: act("wisp")
			else: cd = 0.6
var _see := false
var _sst := 0.0
func _sight() -> bool:
	if w.time > _sst: _sst = w.time + 0.35; _see = w.sees(head_pos(), tpos() + Vector3(0, 1.3, 0))
	return _see
func _args() -> Array: return [tpos(), target.peer if target is Hero else (0 if target is Enemy else -1), randi() % 100000]
func _melee_choice(d: float) -> void:
	var rch := float(def.reach) * maxf(big, 1.0); var r := randf()
	match String(def.ai):
		"melee":
			if d < rch: act("swipe_r" if r < 0.36 else ("swipe_l" if r < 0.62 else ("smash" if r < 0.8 else "flurry")))
			elif d < 5.5 and r < 0.012: act("grab")
		"swarm": if d < 3.6: act("bite")
		"tank", "golem":
			var side := fwd().dot((tpos() - global_position).normalized())
			if d < rch + 0.6: act("slam" if r < 0.6 and side > 0.4 else "backhand")
			elif type == "istukan" and d < 21.0 and r < 0.4: act("gaze")
			elif d < 19.0 and r < 0.6: act("roots" if def.ai == "tank" and r < 0.32 else ("spikes" if def.ai == "golem" and r < 0.32 else "toss"))
			else: cd = 0.6
		"shield":
			if d < rch: act("chop" if r < 0.6 else "bash")
			elif d < 10.0 and d > 4.5 and r < 0.5: act("charge")
			else: cd = 0.4
		"pounce":
			if d < rch: act("flurry" if r < 0.45 else ("swipe_r" if r < 0.75 else "swipe_l"))
			elif d > 4.0 and d < 12.0: act("howl" if r < 0.12 and rage_t <= 0.0 else "leap")
			else: cd = 0.25
		"knight":
			if d < rch: act("cleave" if r < 0.5 else ("chop" if r < 0.8 else "bash"))
			elif d < 9.5: act("thrust" if r < 0.7 else "quake")
			elif r < 0.25 and d < 20.0: act("command")
			else: cd = 0.7
		"spear":
			if d < rch: act("jab" if r < 0.62 else "tail")
			elif d < 9.5: act("thrust")
			elif r < 0.3 and d < 25.0 and _sight(): act("javelin")
			else: cd = 0.7
		"mace":
			if d < rch + 0.8: act("tail" if r < 0.6 else "slam")
			elif d < 18.0 and r < 0.45: act("charge")
			else: cd = 0.7
		"bomber": if d < rch: act("fuse")

func _toward(t: Vector3, dt: float) -> Vector3:
	_pt -= dt; var a := Vector2(global_position.x, global_position.z); var b := Vector2(t.x, t.z)
	if _pt <= 0.0:
		_pt = randf_range(0.35, 0.7)
		if w.level.line_clear(a, b): _path = PackedVector2Array()
		else: _path = w.level.path(a, b); _pi = 1
	if _path.size() > _pi:
		if a.distance_to(_path[_pi]) < 1.2: _pi += 1
		if _path.size() > _pi: b = _path[_pi]
	var q := b - a; return Vector3(q.x, 0, q.y).normalized()
func _face(d: Vector3, dt: float, s: float) -> void: if Vector2(d.x, d.z).length() > 0.1: yaw = lerp_angle(yaw, atan2(-d.x, -d.z), 1.0 - exp(-dt * s))

func _move(dt: float, want: Vector3) -> void:
	vel = vel.lerp(want, 1.0 - exp(-dt * (7.0 if air <= 0.05 else 1.0))); _fr += 1
	if _fr % 4 == 0:
		_sep = Vector3.ZERO; var cc := Vector2i(floori(global_position.x * 0.4), floori(global_position.z * 0.4))
		for cy in range(-1, 2):
			for cx in range(-1, 2):
				for e: Variant in w.near_cells.get(cc + Vector2i(cx, cy), []):
					if not is_instance_valid(e) or e == self or (e as Enemy).dead: continue
					var q := global_position - (e as Enemy).global_position; q.y = 0; var m := (rad + (e as Enemy).rad) * 1.15; var l := q.length_squared()
					if l < m * m and l > 0.0001: _sep += q / sqrt(l) * (m - sqrt(l)) * 3.5
	var mv := vel + knock + (_sep if def.ai != "static" else Vector3.ZERO); mv.y = 0; knock *= exp(-dt * 5.0); var p := global_position; var n := p + mv * dt
	if target is Hero and def.ai != "static": # не лезть лицом в камеру: держать длину руки
		var h := target as Hero; var q := Vector2(n.x - h.global_position.x, n.z - h.global_position.z); var gap := rad + absf((def.head as Vector3).z if def.has("head") else 0.0) * maxf(big, 1.0) * 0.7 + (0.95 if atk == "" else 0.6); var l := q.length()
		if l < gap and l > 0.01 and absf(h.global_position.y - n.y) < hgt: q *= (gap - l) / l * minf(dt * 14.0, 1.0); n += Vector3(q.x, 0, q.y)
	var fly: bool = def.ai in ["flyer", "ghost", "drake"]
	if fly:
		if Vector2(n.x, n.z).length() > w.level.R + 3.0: n = p.move_toward(Vector3(0, p.y, 0), 3.0 * dt)
	elif not w.level.walkable(Vector2(n.x, n.z)):
		if w.level.walkable(Vector2(n.x, p.z)): n.z = p.z
		elif w.level.walkable(Vector2(p.x, n.z)): n.x = p.x
		elif w.level.walkable(Vector2(p.x, p.z)): n = Vector3(p.x, p.y, p.z)
		else: n = p.move_toward(Vector3(0, p.y, 0), 3.0 * dt)
	for q in w.havens: # черта Чура: дальше ни шагу
		var v := Vector2(n.x - q.x, n.z - q.z); if v.length() < World.HAVEN_R + 0.8: v = v.normalized() * (World.HAVEN_R + 0.8) if v.length() > 0.1 else Vector2(World.HAVEN_R + 0.8, 0); n.x = q.x + v.x; n.z = q.z + v.y
	var g := maxf(w.level.height(n.x, n.z), w.level.water_y - 0.25)
	if def.ai in ["flyer", "drake"]: _low = maxf(_low - dt, 0.0); g = maxf(g, w.level.water_y) + (0.7 if _low > 0.0 else (2.3 if def.ai == "flyer" else 4.2) + sin(w.time * 1.7 + id) * 0.4); n.y = lerpf(p.y, g, 1.0 - exp(-dt * (9.0 if _low > 0.0 else 3.0)))
	else:
		if air > 0.0 or vy > 0.0: vy -= 20.0 * dt; air += vy * dt; if air <= 0.0: air = 0.0; vy = 0.0
		n.y = lerpf(p.y - air, g, 1.0 - exp(-dt * 14.0)) + air if air <= 0.0 else g + air
	global_position = n; speed_now = Vector2(vel.x, vel.z).length()
var _low := 0.0

func _static(dt: float) -> void:
	if type == "pech": return
	if type == "target": _lt += dt * 0.0; _side_t += dt; global_position = home + Vector3(cos(yaw), 0, -sin(yaw)) * sin(_side_t * (0.9 + 0.12 * (id % 5)) + id) * 2.6 + Vector3(0, sin(_side_t * 1.7 + id) * 0.4, 0); return
	global_position.y = w.level.height(global_position.x, global_position.z); cd -= dt
	match type:
		"heart":
			_pick_target(); if cd <= 0.0 and target and tpos().distance_to(global_position) < 24.0: cd = 3.2; _beat = (_beat + 1) % 5; _brood += int(_beat == 0); act("pulse" if _beat != 0 or _brood > 3 else "brood")
		"star": _pick_target(); if cd <= 0.0 and target and tpos().distance_to(global_position) < 26.0: cd = 4.6; act("nova")
var _beat := 0
var _brood := 0                 ## сердце родит не больше трёх выводков

# ---------- Удары: разыгрываются у каждого ----------
func begin(a: String, t: float, f: Callable, sound: String = "wind", rc: float = 0.55) -> void:
	atk = a; wind = 0.0; wind_t = t; hitk = 0.0; strike = f; rec = rc; _struck = false; _wake_u = -1.0; if sound != "": Sfx.at(sound, center(), -7.0, 1.0 / maxf(big, 0.6))
	if def.ai != "static": Sfx.at("a_" + type, center(), -1.0 if big > 1.3 else -3.0, 1.0 / clampf(big, 0.8, 1.7), 0.06)
	if lizard(): Voice.liz(self, "atk", 0.3)
var _struck := false
func _run_attack(dt: float) -> void:
	if atk == "": return
	if not _struck:
		wind += dt * (0.7 if (bits | status_bits()) & 2 and not is_boss() else 1.0)
		if wind >= wind_t: hitk = 1.0; _struck = true; var f := strike; strike = Callable(); wind_t = wind; if f.is_valid(): f.call()
	else: wind += dt; if wind > wind_t + rec: atk = ""; _struck = false; cd = float(def.get("cd", 1.5)) * randf_range(0.8, 1.2)
## Рывок тела: двигает врага только хозяин.
func _lunge(v: Vector3, up: float = 0.0) -> void:
	if not Net.is_host(): return
	knock += v
	if up > 0.0: vy = up; air = maxf(air, 0.06)
func hero_at(p: int) -> Vector3:
	if w.heroes.has(p): return (w.heroes[p] as Hero).global_position
	if p == 0:
		for e in w.elist: if e.friend(): return e.global_position
	return global_position + fwd() * 8.0
func _opts() -> Dictionary: return {"e": id, "burn": 1.0} if elite == "fire" else ({"e": id, "slow": 2.0} if elite == "frost" else {"e": id})
## Удар дугой перед собой.
func arc(reach: float, dot: float, d: float, o: Dictionary = {}) -> void:
	var p := w.me.global_position - global_position; var dy := absf(p.y); p.y = 0; var l := p.length(); o.merge(_opts())
	if w.me.ok() and l < reach + 0.35 and dy < hgt * 0.8 + 0.6 and (l < 0.8 or p.normalized().dot(fwd()) > dot): w.me.hurt(d, global_position, o)
	_idol(reach, d)
func _idol(reach: float, d: float) -> void:
	if Net.is_host() and w.director and w.director.idol_on and is_instance_valid(w.director.idol) and w.director.idol.near(global_position) < reach + 0.8: w.director.idol.damage(d, 0, {}, Vector3.ZERO)

func attack(k: String, a: Array) -> void:
	var tp: Vector3 = a[0] if a.size() > 0 else Vector3.ZERO; var who: int = a[1] if a.size() > 1 else 0; var sd: int = a[2] if a.size() > 2 else 0; var d := dmg(); var bl := maxf(big, 1.0); var wn := float(def.get("wind", 0.6)); var sc: Color = (def.blood as Color).lightened(0.25) if elite == "" else Data.ELITES[elite].col; var rc := float(def.get("reach", 2.0)) * bl
	var sw := func(side: float, tilt: float, r: float) -> void: if not dead: Vfx.slash(global_position + Vector3(0, hgt * 0.55, 0), yaw, r, sc, side, tilt); Sfx.at("swing", center(), 0.0, randf_range(0.9, 1.15) / bl)
	match k:
		"cancel": atk = ""; strike = Callable(); _struck = false; cd = 1.0
		"swipe_r", "swipe_l": begin(k, wn, func() -> void: sw.call(1.0 if k == "swipe_r" else -1.0, 0.3, rc); _lunge(fwd() * 6.0); arc(rc, 0.2, d))
		"smash":
			Vfx.warn(global_position + fwd() * rc * 0.6, 1.7 * bl, wn * 1.35); begin("smash", wn * 1.35, func() -> void: var p := global_position + fwd() * rc * 0.6; sw.call(1.0, 1.5, rc); Vfx.burst("dust", p, Color("8a7a66"), 1.0); Vfx.ring(p, 2.0 * bl, sc, 0.3); Sfx.at("slam", p, -5.0, 1.4); w.foe_blast(p, 1.7 * bl, d * 1.4, _opts().merged({"tall": 2.0, "push": 4.0})); _idol(rc, d * 1.4), "wind", 0.7)
		"flurry":
			begin("flurry", wn * 1.1, func() -> void: sw.call(1.0, 0.25, rc); _lunge(fwd() * 6.0); arc(rc, 0.1, d * 0.6), "growl", 1.0); w.later(wn * 1.1 + 0.36, func() -> void: if not dead and atk == "flurry": sw.call(-1.0, 0.25, rc); _lunge(fwd() * 6.5); arc(rc, 0.1, d * 0.6)); w.later(wn * 1.1 + 0.66, func() -> void: if not dead and atk == "flurry": sw.call(1.0, 1.4, rc); _lunge(fwd() * 6.5); arc(rc, 0.2, d * 0.8))
		"grab":
			begin("leap", 0.5, func() -> void: _lunge((tp - global_position).limit_length(5.0) * 4.2, 3.2); w.later(0.3, func() -> void: if not dead: arc(1.7 * bl, 0.0, d * 0.9, {"slow": 1.2})), "growl", 0.7)
		"bite":
			begin("bite", 0.36, func() -> void: _lunge((tp - global_position).limit_length(4.0) * 2.5, 4.2); w.later(0.22, func() -> void: _bite(d, bl)), "", 0.6)
		"slam":
			Vfx.warn(global_position + fwd() * 1.6 * bl, 3.6 * bl, wn); begin("slam", wn, func() -> void: var p := global_position + fwd() * 1.6 * bl; Vfx.ring(p, 4.4 * bl, def.blood, 0.5); Vfx.burst("dust", p, Color("8a7a66"), 2.0); Vfx.burst("chip", p, def.blood, 1.6); Sfx.at("slam", p, 2.0); Game.shake_at(p, 0.6, 16.0); w.foe_blast(p, 3.6 * bl, d, _opts().merged({"tall": 1.8, "push": 9.0})); _idol(3.8 * bl, d), "wind", 0.8)
		"backhand": begin("backhand", wn * 0.65, func() -> void: sw.call(-1.0, 0.1, rc * 1.05); arc(rc * 1.05, -0.2, d * 0.7, {"push": 11.0}), "wind", 0.7)
		"roots":
			begin("root_call", 0.7, Callable(), "wind", 1.3); Sfx.at("rumble", global_position, -4.0, 1.4)
			for i in 4: w.later(0.25 + i * 0.4, func() -> void: if not dead: var p := hero_at(who); p.y = w.level.height(p.x, p.z); Vfx.warn(p, 2.0, 0.75, Color("ffb02e")); w.later(0.75, func() -> void: _root(p, d * 0.7)))
		"spikes":
			var dir := (tp - global_position); dir.y = 0; dir = dir.normalized(); var f0 := global_position; Vfx.warn_line(f0, dir, 17.0, 2.6, wn, sc); begin("slam", wn, func() -> void: Sfx.at("slam", f0, 1.0); Game.shake_at(f0, 0.4, 16.0); for i in 8: var p := f0 + dir * (2.4 + i * 1.9); p.y = w.level.height(p.x, p.z); w.later(i * 0.06, func() -> void: _shard(p, d * 0.8, sc)), "wind", 0.8)
		"toss":
			begin("toss", 0.85, func() -> void: _toss(tp, who, d, bl, sc), "wind", 0.7)
		"chop":
			begin("chop", wn, func() -> void: var p := global_position + fwd() * 1.7; sw.call(1.0, 1.45, rc); Sfx.at("slam", p, -3.0, 1.3); Vfx.burst("chip", p, def.blood, 1.4); arc(rc, 0.35, d), "wind", 0.7)
		"bash": begin("bash", wn * 0.7, func() -> void: _lunge(fwd() * 9.0); Sfx.at("shield", center()); Vfx.burst("spark", center() + fwd() * 1.0, sc, 1.2); arc(rc * 0.9, 0.2, d * 0.6, {"push": 14.0, "slow": 0.8}), "wind", 0.6)
		"charge":
			Vfx.warn_line(global_position, tp - global_position, 10.0, 1.9, 0.75); var dir := (tp - global_position); dir.y = 0; dir = dir.normalized()
			begin("charge", 0.75, func() -> void: _lunge(dir * 44.0); Sfx.at("growl", center(), 0.0, 0.7); for i in 7: w.later(i * 0.07, func() -> void: if not dead: Vfx.burst("dust", global_position, Color("8a7a66"), 0.8); if not dead and w.me.ok() and w.me.global_position.distance_to(global_position) < 1.9: w.me.hurt(d, global_position, {"push": 13.0, "once": id})), "wind", 0.75)
		"thrust":
			Vfx.warn_line(global_position, tp - global_position, 8.5 * bl, 2.0 * bl, wn); var dir := (tp - global_position); dir.y = 0; dir = dir.normalized()
			begin("thrust", wn, func() -> void: _lunge(dir * 30.0 * bl); Sfx.at("w_sword", center(), 0.0, 0.7); for i in 5: w.later(i * 0.06, func() -> void: if not dead: Vfx.slash(center(), yaw, 2.2 * bl, sc, 1.0, 1.57, 0.18); if not dead and w.me.ok() and w.me.global_position.distance_to(global_position + dir * 1.4 * bl) < 1.9 * bl: w.me.hurt(d * 1.1, global_position, {"push": 9.0, "once": id})), "wind", 0.8)
		"cleave": Vfx.warn(global_position, rc * 1.05, wn * 1.1, sc); begin("cleave", wn * 1.1, func() -> void: Vfx.slash(center(), yaw, rc * 1.1, sc, 1.0, 0.12, 0.34); Vfx.slash(center(), yaw + 1.6, rc * 1.1, sc, 1.0, 0.12, 0.4); Sfx.at("w_sword", center(), 2.0, 0.6); arc(rc * 1.05, -0.5, d, {"push": 8.0}), "wind", 0.75)
		"quake": begin("smash", wn * 1.2, func() -> void: var p := global_position + fwd() * 1.6; Sfx.at("slam", p, 3.0, 0.8); Game.shake_at(p, 0.6, 20.0); Vfx.burst("dust", p, Color("8a7a66"), 1.6); w.wave(p, 15.0, 10.0, d * 0.7, sc), "wind", 0.8)
		"jab": # два быстрых укола
			begin("thrust", wn, func() -> void: for i in 2: w.later(i * 0.34, func() -> void: if not dead and atk == "thrust": _lunge(fwd() * 7.0); Sfx.at("w_sword", center(), -2.0, 1.2); Vfx.slash(center() + fwd() * 1.2, yaw, 2.0 * bl, sc, 1.0, 1.57, 0.15); arc(rc, 0.72, d * 0.75)), "wind", 0.95)
		"tail": # оборот с хвостом: бьёт кругом и низко, можно перепрыгнуть
			var r := (4.9 if type == "yapan" else 3.1) * bl; Vfx.warn(global_position, r, wn * 1.2); begin("tail", wn * 1.2, func() -> void: var p := global_position; Vfx.ring(p, r + 0.4, sc, 0.3); Vfx.burst("dust", p, Color("8a7a66"), 1.4); Sfx.at("swing", center(), 3.0, 0.6 if type == "yapan" else 0.9); w.foe_blast(p, r, d, _opts().merged({"tall": 1.6, "push": 13.0 if type == "yapan" else 8.0})); if type == "yapan": Sfx.at("slam", p, -1.0, 1.1); Game.shake_at(p, 0.4, 14.0), "growl", 0.8); w.later(wn * 1.2, func() -> void: if not dead: _idol(r, d))
		"javelin": # бросок копья: полоса показывает, куда
			Vfx.warn_line(global_position, tp - global_position, minf(global_position.distance_to(tp) + 5.0, 26.0), 0.9, 0.85); begin("hurl", 0.85, func() -> void: var f := _muzzle(); var t := tp + Vector3(0, 0.95, 0); Sfx.at("w_harpoon" if Sfx.stream("w_harpoon") else "swing", f, 0.0, 1.1); w.foe_shot(f, (t - f).normalized() * 34.0, d * 1.1, Color("ffd27a"), 0.5, _opts().merged({"life": 1.1, "push": 6.0})), "wind", 0.7)
		"acid": # три плевка навесом, лужи жгут
			var g := RandomNumberGenerator.new(); g.seed = sd; begin("spew", 0.75, func() -> void: for i in 3: var p := tp + Vector3(g.randf_range(-3.5, 3.5), 0, g.randf_range(-3.5, 3.5)) * (0.0 if i == 0 else 1.0); p.y = w.level.height(p.x, p.z); Vfx.warn(p, 2.0, 0.9 + i * 0.14, Color("a8ff4a")); _glob(p, 0.9 + i * 0.14, d * 0.8, 2.0, "foe_rot", Color("a8ff4a")), "inhale", 0.7)
		"spray": # веер ядовитых брызг в упор
			begin("spew", 0.7, func() -> void: var f := head_pos() + fwd() * 0.5; var b := (hero_at(who) + Vector3(0, 0.8, 0) - f).normalized(); Sfx.at("splat", f, 1.0, 1.2); for i in 7: w.foe_shot(f, b.rotated(Vector3.UP, (i - 3) * 0.12) * 17.0, d * 0.55, Color("a8ff4a"), 0.5, _opts().merged({"life": 0.95, "trail": "puff"})), "growl", 0.7)
		"command":
			begin("command", 0.9, func() -> void: _command(sc), "growl", 0.9)
		"howl":
			begin("howl", 0.7, func() -> void: _howl(), "growl", 0.7)
		"leap":
			var p1 := tp + (tp - global_position).normalized() * 0.8; Vfx.warn(tp, 1.9 * bl, 0.8); begin("leap", 0.45, func() -> void: Sfx.at("growl", center(), 0.0, 1.0 / bl); var q := p1 - global_position; _lunge(Vector3(q.x, 0, q.z).limit_length(12.0) * 4.6, 5.2); w.later(0.36, func() -> void: if not dead: Vfx.burst("dust", global_position, Color("8a7a66"), 1.0); sw.call(1.0, 1.3, 2.2 * bl); w.foe_blast(global_position, 1.9 * bl, d, _opts())), "", 0.7)
		"fuse":
			begin("fuse", wn, func() -> void: _explode(d), "fuse"); Vfx.warn(global_position, 3.6 * bl, wn, Color("ff6a1e"))
		"shot":
			var col := Color("ffd27a"); begin("shoot", wn, func() -> void: var f := _muzzle(); var t := hero_at(who) + Vector3(0, 1.05, 0); Sfx.at("bow", f); Vfx.flare("p_star", f, col, 0.4, 0.07); w.foe_shot(f, (t - f).normalized() * 38.0, d, col, 0.42, _opts().merged({"trail": "spark" if false else ""})))
			for i in 5: w.later(i * wn / 5.0, func() -> void: if not dead and atk == "shoot": Vfx.tracer(_muzzle(), hero_at(who) + Vector3(0, 0.9, 0), Color(1, 0.35, 0.2, 0.55), 0.03, 0.17))
		"volley":
			var g := RandomNumberGenerator.new(); g.seed = sd; begin("volley", 0.95, func() -> void: Sfx.at("bow", _muzzle(), 0.0, 0.8); for i in 5: var p := tp + Vector3(g.randf_range(-3, 3), 0, g.randf_range(-3, 3)) * (0.0 if i == 0 else 1.0); p.y = w.level.height(p.x, p.z); Vfx.warn(p, 1.5, 0.95 + i * 0.08); w.later(0.35 + i * 0.08, func() -> void: w.foe_shot(p + Vector3(0, 21, 0), Vector3(0, -35, 0), 0.0, Color("ffd27a"), 0.5, {"life": 0.6, "ghost": 1})); w.later(0.95 + i * 0.08, func() -> void: Vfx.burst("spark", p, Color("ffd27a"), 1.0); Sfx.at("arrow", p, -4.0); w.foe_blast(p, 1.5, d * 0.8, _opts())), "bow_draw", 0.6)
		"fireball": begin("spit", wn, func() -> void: var f := center() + fwd() * 0.5; var t := hero_at(who) + Vector3(0, 0.9, 0); Sfx.at("cast_foe", f); w.foe_shot(f, (t - f).normalized() * 18.0, d, Color("d06bff"), 0.7, _opts().merged({"trail": "puff"})))
		"fan3": begin("spit", wn, func() -> void: var f := center() + fwd() * 0.8; var t := hero_at(who) + Vector3(0, 0.7, 0); Sfx.at("cast_foe", f, 1.0, 0.8); for i in 3: w.foe_shot(f, ((t - f).normalized().rotated(Vector3.UP, (i - 1) * 0.17)) * 19.0, d * 0.8, Color("ff7a26"), 0.9, _opts().merged({"trail": "puff", "burn": 1.0, "blast": 1.8})))
		"dive":
			var dir := (tp - global_position); dir.y = 0; Vfx.warn_line(Vector3(global_position.x, w.level.height(global_position.x, global_position.z), global_position.z), dir, minf(dir.length() + 4.0, 16.0), 1.7, 0.75); dir = dir.normalized()
			begin("dive", 0.75, func() -> void: _low = 0.6; _lunge(dir * 62.0); Sfx.at("growl", center(), -2.0, 1.8); for i in 8: w.later(i * 0.06, func() -> void: if not dead and w.me.ok() and w.me.global_position.distance_to(global_position) < 1.7: w.me.hurt(d * 1.2, global_position, {"push": 6.0, "once": id})), "", 0.7)
		"breathe":
			var dir := (tp - global_position); dir.y = 0; var l := minf(dir.length() + 6.0, 18.0); dir = dir.normalized(); var f0 := Vector3(global_position.x, w.level.height(global_position.x, global_position.z), global_position.z); Vfx.warn_line(f0, dir, l, 3.0, 0.9, Color("ff7a26"))
			begin("dive", 0.9, func() -> void: _lunge(dir * l * 4.4); Sfx.at("breath", center(), -3.0, 1.3); for i in 6: var p := f0 + dir * (l * (i + 0.6) / 6.0); p.y = w.level.height(p.x, p.z); w.later(i * 0.09, func() -> void: Vfx.burst("fire", p + Vector3(0, 0.6, 0), Color("ff7a26"), 1.2); w.foe_blast(p, 1.7, d * 0.8, {"burn": 1.0, "once": id}); if i % 2 == 0: w.add_zone("foe_fire", p, 1.5, 3.0, 0, d * 0.25, 0)), "inhale", 0.9)
		"lob":
			var p := Vector3(tp.x, w.level.height(tp.x, tp.z), tp.z); var wet := type == "rusalka"; Vfx.warn(p, 2.8, 1.45, Color("6fd8ff") if wet else Color("a8e03a"))
			begin("hurl", 0.55, func() -> void: _glob(p, 0.9, d, 2.8, "foe_wet" if wet else "foe_rot", Color("6fd8ff") if wet else Color("9be24a")))
		"song": # зовёт к себе: ноги сами идут
			begin("chant", 0.8, func() -> void:
				Sfx.at("song", center(), 2.0, 1.5); for i in 8: w.later(i * 0.18, func() -> void:
					if dead or atk != "chant": return
					Vfx.ring(global_position, 13.0, Color("7fe8ff"), 0.5, 0, 0.9); var q := global_position - w.me.global_position; q.y = 0.0
					if w.me.ok() and q.length() < 13.0 and q.length() > 1.6: w.me.velocity += q.normalized() * 4.2; w.me.slow_t = maxf(w.me.slow_t, 0.3)), "wind", 1.7)
			w.later(2.35, func() -> void: if not dead: Vfx.burst("splash", global_position, Color("cdeeff"), 2.4); Vfx.ring(global_position, 4.4, Color("7fe8ff"), 0.4); Sfx.at("splash", global_position, 3.0); w.foe_blast(global_position, 4.0, d * 1.2, {"push": 9.0, "e": id}))
		"bubbles":
			begin("chant", 0.7, func() -> void: Sfx.at("splash", center(), 0.0, 1.5); var f := head_pos(); var b := (hero_at(who) - global_position).normalized(); for i in 4: var s := w.foe_shot(f, b.rotated(Vector3.UP, (i - 1.5) * 0.35) * 7.0, d * 0.7, Color("8fe8ff"), 0.95, _opts().merged({"homing": 0.9, "life": 4.0, "slow": 1.5})); s.target = w.heroes.get(who), "wind", 0.7)
		"reap": # шаг из марева и взмах косой
			var p := Vector3(tp.x, w.level.height(tp.x, tp.z), tp.z); Vfx.warn(p, 3.1 * bl, 0.8, Color("ffd23f")); Vfx.burst("fire", center(), Color("ffe08a"), 0.8)
			begin("slam", 0.8, func() -> void:
				Vfx.burst("fire", center(), Color("ffe08a"), 1.2); if Net.is_host() and w.level.walkable(Vector2(p.x, p.z)): global_position = p + (global_position - p).limit_length(1.6)
				Vfx.slash(p + Vector3(0, 1.1, 0), yaw, 3.3 * bl, Color("ffe08a"), 1.0, 0.1, 0.32); Vfx.slash(p + Vector3(0, 1.1, 0), yaw + PI, 3.3 * bl, Color("ffe08a"), 1.0, 0.1, 0.32); Sfx.at("w_sword", p, 1.0, 0.75); w.foe_blast(p, 3.1 * bl, d, _opts().merged({"burn": 1.0, "push": 5.0})), "wind", 0.7)
		"heat":
			begin("chant", 0.6, Callable(), "wind", 1.4)
			for i in 3: w.later(0.15 + i * 0.45, func() -> void: if not dead: var p := hero_at(who); p.y = w.level.height(p.x, p.z); Vfx.warn(p, 2.2, 0.85, Color("ffd23f")); w.later(0.85, func() -> void: Vfx.burst("fire", p + Vector3(0, 0.6, 0), Color("ffe08a"), 1.8); Vfx.tracer(p + Vector3(0, 18, 0), p, Color("ffe9a0"), 0.6, 0.25); Sfx.at("ignite", p, 0.0, 1.2); w.foe_blast(p, 2.2, d * 0.75, {"burn": 1.0, "e": id})))
		"gaze": # истукан жжёт взглядом по прямой
			var dir := (tp - global_position); dir.y = 0; dir = dir.normalized(); var f0 := global_position; Vfx.warn_line(f0, dir, 22.0, 2.2, 1.05, sc)
			begin("smash", 1.05, func() -> void:
				var e := f0 + dir * 22.0; Vfx.tracer(head_pos(), e + Vector3(0, 0.6, 0), Color("ff5a3a"), 0.5, 0.35); Sfx.at("zap", center(), 3.0, 0.6); Game.shake_at(f0, 0.3, 20.0); for i in 7: Vfx.burst("fire", f0 + dir * (2.0 + i * 3.0) + Vector3(0, 0.5, 0), Color("ff6a3a"), 1.2)
				var q := w.me.global_position - f0; q.y = 0.0; var al := q.dot(dir); if w.me.ok() and al > 0.0 and al < 22.0 and absf(q.cross(dir).y) < 1.35: w.me.hurt(d, global_position, {"burn": 1.0, "e": id}), "wind", 0.8)
		"glob":
			var g := RandomNumberGenerator.new(); g.seed = sd; begin("toss" if rig.style == "brute" else "hurl", 0.8, func() -> void: for i in 3: var p := tp + Vector3(g.randf_range(-4, 4), 0, g.randf_range(-4, 4)) * (0.0 if i == 0 else 1.0); p.y = w.level.height(p.x, p.z); Vfx.warn(p, 2.4, 1.0 + i * 0.15, Color("6fd8ff")); _glob(p, 1.0 + i * 0.15, d * 0.8, 2.4, "foe_wet", Color("6fd8ff")), "inhale", 0.8)
		"belly":
			Vfx.warn(global_position, 4.6 * bl, 0.95, Color("6fd8ff")); begin("slam", 0.95, func() -> void: var p := global_position; Vfx.ring(p, 5.6 * bl, Color("6fd8ff"), 0.5); Vfx.burst("dust", p, Color("7ab0b8"), 2.2); Sfx.at("splash", p, 3.0, 0.7); Sfx.at("slam", p, 1.0, 0.8); Game.shake_at(p, 0.7, 18.0); w.foe_blast(p, 4.6 * bl, d * 1.2, {"tall": 1.6, "push": 10.0}); _idol(4.6, d), "growl", 0.9); w.later(0.6, func() -> void: if not dead: _lunge(Vector3.ZERO, 5.0))
		"tongue":
			var dir := (tp - global_position); dir.y = 0; dir = dir.normalized(); Vfx.warn_line(global_position, dir, 13.0, 1.5, 0.8, Color("ff7ab0"))
			begin("toss", 0.8, func() -> void: var f := head_pos(); var e := global_position + dir * 13.0 + Vector3(0, 1.0, 0); Sfx.at("splat", f, 1.0, 1.3); Vfx.tracer(f, e, Color("ff7ab0"), 0.22, 0.3); var c := Geometry3D.get_closest_point_to_segment(w.me.global_position + Vector3(0, 0.9, 0), f, e); if w.me.ok() and c.distance_to(w.me.global_position + Vector3(0, 0.9, 0)) < 1.1: w.me.hurt(d * 0.7, global_position, {"pull": 17.0, "slow": 1.0}), "", 0.8)
		"hex":
			begin("chant", 0.8, func() -> void:
				for i in 3: var f := head_pos() + Vector3(0, 0.5, 0); var t := hero_at(who) + Vector3(0, 1.0, 0); var s := w.foe_shot(f, ((t - f).normalized() + Vector3(randf_range(-0.5, 0.5), 0.35, randf_range(-0.5, 0.5))).normalized() * 9.0, d * 0.6, Color("9be24a"), 0.6, _opts().merged({"homing": 1.7, "life": 4.5, "trail": "puff"})); s.target = w.heroes.get(who), "wind", 0.8)
		"wisp": begin("hurl", 0.7, func() -> void: var f := head_pos(); var t := hero_at(who) + Vector3(0, 1.0, 0); Sfx.at("cast_foe", f, 0.0, 1.4); var s := w.foe_shot(f, (t - f).normalized() * 12.0, d, Color("ffd98a"), 0.6, _opts().merged({"homing": 1.4, "life": 4.0, "trail": "puff"})); s.target = w.heroes.get(who))
		"mend":
			begin("chant", 1.0, func() -> void: Sfx.at("heal", center(), -2.0, 1.3); Vfx.ring(global_position, 15.0, Color("8affc0"), 0.7); for e in w.in_radius(global_position, 15.0): if e != self and e.def.ai != "static" and not e.is_boss(): Vfx.bolt(head_pos(), e.center(), Color("8affc0"), 0.07, 0.5, 0.12); Vfx.burst("rise", e.global_position, Color("8affc0"), 0.8); if Net.is_host(): e.hp = minf(e.hp + e.max_hp * 0.3, e.max_hp); e.ward = 5.0, "wind", 0.9)
		"shards":
			begin("fan", wn, func() -> void: Sfx.at("ice_foe", center()); var f := head_pos() - Vector3(0, 0.3, 0); var t := hero_at(who) + Vector3(0, 0.95, 0); var b := (t - f).normalized(); for i in 5: w.foe_shot(f, b.rotated(Vector3.UP, (i - 2) * 0.13) * 20.0, d * 0.75, Color("9fe6ff"), 0.45, _opts().merged({"slow": 1.5})))
		"wail": begin("chant", 0.9, func() -> void: var p := Vector3(global_position.x, w.level.height(global_position.x, global_position.z), global_position.z); Sfx.at("wail", center(), 0.0); w.wave(p, 17.0, 9.0, d, Color("9fe6ff"), {"slow": 1.5}), "wind", 0.8)
		"blink":
			Vfx.burst("frost", center(), Color("a8ecff"), 1.2); Sfx.at("blink", center()); atk = ""; cd = 0.7
			if Net.is_host(): var an := randf() * TAU; for i in 8: var q := tp + Vector3(cos(an + i), 0, sin(an + i)) * 8.0; if w.level.walkable(Vector2(q.x, q.z)): global_position = Vector3(q.x, w.level.height(q.x, q.z), q.z); break
		"pulse":
			begin("pulse", 0.9, func() -> void: Sfx.at("heart", center()); for i in 12: w.foe_shot(center(), Vector3(cos(i * TAU / 12 + float(sd)), 0, sin(i * TAU / 12 + float(sd))) * 9.0, d, (def.blood as Color).lightened(0.15), 0.65, {"life": 2.6}), "heart")
		"brood": begin("pulse", 0.9, func() -> void: Sfx.at("heart", center(), 3.0, 0.7); Vfx.burst("blood", center(), def.blood, 2.0); if Net.is_host() and w.elist.size() < 80: for i in 3 + Net.count(): w.spawn("zlyden" if w.desc.biome != "baikal" else "yashka", w.level.spawn_point(global_position, 3.0, 6.0, w.rng)), "heart")
		"nova": begin("pulse", 1.0, func() -> void: Sfx.at("heart", center(), 0.0, 1.6); w.wave(global_position, 20.0, 10.0, d, Color("ffe9a0")); for i in 8: w.foe_shot(center() + Vector3(0, 1, 0), Vector3(cos(i * TAU / 8 + float(sd)), 0.12, sin(i * TAU / 8 + float(sd))) * 11.0, d, Color("ffe9a0"), 0.7, {"life": 2.4}), "heart")
		"e_storm": for i in 3: w.later(i * 0.35, func() -> void: var p := hero_at(who); p.y = w.level.height(p.x, p.z); Vfx.warn(p, 2.0, 0.9, Color("a58bff")); w.later(0.9, func() -> void: Vfx.bolt(p + Vector3(randf_range(-3, 3), 18, 0), p, Data.ELEM.storm, 0.3, 0.22, 0.05); Vfx.light(p + Vector3(0, 1, 0), Data.ELEM.storm, 5.0, 9.0, 0.25); Vfx.ring(p, 2.2, Data.ELEM.storm, 0.3); Sfx.at("zap", p); w.foe_blast(p, 2.0, d)))
		"e_rot": w.add_zone("foe_rot", global_position, 2.6, 5.0, 0, d * 0.4, 0)
func _glob(p: Vector3, t: float, d: float, r: float, zone: String, col: Color) -> void:
	var f := head_pos() + Vector3(0, 0.4, 0); var v := (p - f) / t; v.y += 0.5 * 16.0 * t; var s := w.foe_shot(f, v, 0.0, col, 0.8, {"grav": 16.0, "life": t, "ghost": 1, "trail": "puff"}); Sfx.at("cast_foe", f, 0.0, 0.8); s.on_end = func(_q: Vector3) -> void: Vfx.ring(p, r, col, 0.4); Vfx.burst("blood", p, col, 2.0); Sfx.at("splat", p); w.foe_blast(p, r, d, _opts()); w.add_zone(zone, p, r, 4.0, 0, d * 0.35, 0)
func _shard(p: Vector3, d: float, col: Color) -> void:
	Vfx.burst("chip", p, col, 1.5); Vfx.ring(p, 1.8, col, 0.3); Sfx.at("shatter", p, -6.0); w.foe_blast(p, 1.6, d, {"tall": 1.8, "once": id}); var m := MeshInstance3D.new(); m.mesh = Models.mesh_of("p_crystal_b"); m.material_override = w.level.prop_mat; w.add_child(m); m.global_position = p - Vector3(0, 1.8, 0); m.scale = Vector3.ONE * 1.4; var t := m.create_tween(); t.tween_property(m, "global_position:y", p.y, 0.08); t.tween_interval(0.6); t.tween_property(m, "global_position:y", p.y - 3.0, 0.4); t.tween_callback(m.queue_free)
func _muzzle() -> Vector3: return global_position + Basis(Vector3.UP, yaw) * Vector3(0.12, 1.42, -0.85) * big
func _root(p: Vector3, d: float) -> void:
	Vfx.burst("dust", p, Color("6a5238"), 1.4); Vfx.burst("leaf", p, Color("7fae4a"), 1.4); Vfx.ring(p, 2.2, Color("ffb02e"), 0.35); Sfx.at("root", p); w.foe_blast(p, 2.0, d, {"tall": 1.6, "slow": 1.2})
func _explode(d: float) -> void:
	var p := center(); Vfx.explosion(p, 3.8 * big, Color("ff6a1e")); Sfx.at("boom", p); w.foe_blast(global_position, 3.6 * big, d, {"burn": 1.0, "push": 10.0})
	if Net.is_host(): _idol(3.6, d); w.area(0, p, 3.6 * big, d * 1.6, {"fire": d}, 8.0); if not dead: hp = 0.0; _kill(0, Vector3(0, 3, 0))
func _bite(d: float, bl: float) -> void:
	if dead: return
	if w.me.ok() and w.me.global_position.distance_to(global_position) < 1.5 * bl + 0.3:
		w.me.hurt(d, global_position, _opts())
		if type == "zlyden": w.me.drop_gold(2 + int(w.desc.depth))
	_idol(1.5 * bl, d)
func _toss(tp: Vector3, who: int, d: float, bl: float, sc: Color) -> void:
	var t := 1.05; var p := tp
	if w.heroes.has(who): p = hero_at(who) + (w.heroes[who] as Hero).velocity * 0.35
	p.y = w.level.height(p.x, p.z); Vfx.warn(p, 2.7 * bl, t); var f := global_position + Vector3(0, hgt * 1.05, 0) + fwd() * 0.6; var v := (p - f) / t; v.y += 0.5 * 18.0 * t; Sfx.at("swing", f, 2.0, 0.6); var s := w.foe_shot(f, v, 0.0, sc, 0.4, {"grav": 18.0, "life": t, "ghost": 1, "model": "p_rock_a" if type != "penek" else "p_log"}); s.spin = Vector3(7, 3, 0); (s.node.get_child(0) as Node3D).scale = Vector3.ONE * (0.42 if type != "penek" else 0.5) * bl
	s.on_end = func(_q: Vector3) -> void: Vfx.burst("dust", p, Color("8a7a66"), 2.0); Vfx.burst("chip", p, sc, 2.0); Vfx.ring(p, 3.0 * bl, sc, 0.4); Sfx.at("slam", p, 1.0, 1.1); Game.shake_at(p, 0.5, 16.0); w.foe_blast(p, 2.7 * bl, d, {"push": 8.0})
func _command(sc: Color) -> void:
	Sfx.at("roar", center(), 0.0, 1.4); Vfx.ring(global_position, 12.0, sc, 0.7)
	if not Net.is_host(): return
	for e in w.in_radius(global_position, 14.0):
		if e != self and not e.is_boss(): e.rage_t = 7.0
	if w.elist.size() < 80:
		for i in 2 + Net.count(): w.spawn("upyr" if i % 3 != 2 else "strelec", w.level.spawn_point(global_position, 3.0, 7.0, w.rng))
func _howl() -> void:
	Sfx.at("howl", center(), 2.0); Vfx.ring(global_position, 14.0, Color("ff4a3a"), 0.8)
	if not Net.is_host(): return
	for e in w.in_radius(global_position, 14.0):
		if not e.is_boss(): e.rage_t = 6.0
