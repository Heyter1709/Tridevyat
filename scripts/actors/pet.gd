class_name Pet
extends Node3D
## Спутник: живой зверёк, который бежит или летит рядом с хозяином. Дорогу выбирает сам: обходит камни, деревья, утварь, людей и других зверят.
## Ни в бою, ни в добыче не участвует.
var h: Hero
var id := ""
var m: Node3D
var b: Beast
var rad := 0.25                ## полуширина тела: этим шаром он щупает дорогу
var _v := Vector3.ZERO
var _yaw := 0.0
var _fly := 0.0
var _t := randf() * 9.0
var _goal := Vector2.INF
var _seat := Vector2.INF       ## где стоял хозяин, когда место было выбрано
var _way: PackedVector2Array = []
var _think := 0.0
var _side := 1.0
var _bend := 0.0               ## на сколько повёрнут от прямой дороги
var _lost := 0.0
var _still := 0.0
var _roam := 5.0
var _size := 0.5
static var all: Array[Pet] = []
## Модель спутника нужного роста, стоит на нуле.
static func make(pid: String) -> Node3D:
	var q: Array = Skins.row(pid); var o := Node3D.new(); var n := Models.inst(q[2]); o.add_child(n); var bx := Loot._box(n); var k := float(q[3]) / maxf(bx.size.y, maxf(bx.size.x, bx.size.z) * 0.7); n.scale = Vector3.ONE * k; n.position = Vector3(-bx.get_center().x, -bx.position.y, -bx.get_center().z) * k; o.set_meta("h", bx.size.y); o.set_meta("k", k); o.set_meta("w", minf(bx.size.x, bx.size.z) * k * 0.5); return o
static func beast(pid: String, n: Node3D) -> Beast: var x := Beast.new(); x.setup(n, String(Skins.row(pid)[2]), float(n.get_meta("h"))); return x
func _ready() -> void:
	m = make(id); add_child(m); b = beast(id, m); _fly = float(Skins.row(id)[4]); rad = clampf(float(m.get_meta("w")), 0.16, 0.34); _size = float(Skins.row(id)[3]); all.append(self)
	for q in Models.meshes(m): q.visibility_range_end = 45.0
	if h: _jump(false)
func _exit_tree() -> void: all.erase(self)

func _process(dt: float) -> void:
	if not is_instance_valid(h): queue_free(); return
	dt = minf(dt, 0.06); _t += dt; visible = not h.dead and h.is_visible_in_tree(); if h.w.level == null: return
	var L := h.w.level; var pos := Vector2(global_position.x, global_position.z); var hp := Vector2(h.global_position.x, h.global_position.z); var hv := Vector2(h.velocity.x, h.velocity.z).length()
	if h is not Player: hv = maxf(hv, (hp - _hp).length() / dt); 
	_hp = hp; _hv = lerpf(_hv, hv, 1.0 - exp(-dt * 6.0)); _think -= dt
	if pos.distance_to(hp) > (17.0 if _hv < 9.0 else 24.0) or absf(h.global_position.y - global_position.y) > 12.0: _jump(); return
	if _think <= 0.0: _think = 0.11; _plan(pos, hp)
	var to := _way[0] if _way.size() > 0 else pos
	while _way.size() > 1 and pos.distance_to(to) < 0.7: _way.remove_at(0); to = _way[0]
	var d := to - pos; var far := pos.distance_to(_goal) if _goal != Vector2.INF else 0.0; var top := maxf(4.6, _hv * 1.12 + 1.2 + maxf(far - 2.0, 0.0) * 1.3); var want := Vector2.ZERO
	if far > 0.16: want = d.normalized().rotated(_bend) * clampf(far * 3.2, 0.5, top)
	want += _apart(pos)
	var v2 := Vector2(_v.x, _v.z).lerp(want, 1.0 - exp(-dt * 8.0)); var was := global_position; _go(v2 * dt)
	var real := Vector2(global_position.x - was.x, global_position.z - was.z) / dt; v2 = v2.lerp(real, 0.5) if real.length() < v2.length() * 0.7 else v2
	var fy := _floor() + _fly + (sin(_t * 2.1) * 0.08 if _fly > 0.3 else 0.0); var ny := lerpf(global_position.y, fy, 1.0 - exp(-dt * (5.0 if _fly > 0.3 else 16.0))); _v = Vector3(v2.x, 0, v2.y); global_position.y = ny
	if far > 1.4 and real.length() < 0.5: _lost += dt
	else: _lost = maxf(_lost - dt * 2.0, 0.0)
	if _lost > 2.6: _lost = 0.0; _jump(); return
	_pose(dt, real.length())
var _hp := Vector2.ZERO
var _hv := 0.0

func _pose(dt: float, sp: float) -> void:
	_still = _still + dt if sp < 0.35 else 0.0; var e := h.global_position + Vector3(0, 1.5, 0) - global_position; var want := atan2(-_v.x, -_v.z) if sp > 0.6 else _yaw
	if sp <= 0.6 and _still > 0.5 and absf(angle_difference(_yaw, atan2(-e.x, -e.z))) > 1.2: want = atan2(-e.x, -e.z)
	_yaw = lerp_angle(_yaw, want, 1.0 - exp(-dt * (9.0 if sp > 0.6 else 3.5))); m.rotation.y = _yaw
	var back := angle_difference(_yaw, atan2(-e.x, -e.z)); var see := _still > 0.4 and fmod(_t, 8.0) < 5.0
	b.look = Vector2(back, atan2(e.y - _size * 0.6, Vector2(e.x, e.z).length()) * 0.8) if see else Vector2(sin(_t * 0.5) * 0.5 * float(_still > 0.4), 0.0)
	if h._gest > 0.9 or (h.w.time - h._said < 0.1 and _still > 0.5): b.joy = 1.6
	b.tick(dt, sp / maxf(_size, 0.3), _fly > 0.3, _still)
	if _fly > 0.3: m.rotation.z = lerpf(m.rotation.z, clampf(-_v.dot(Vector3(cos(_yaw), 0, -sin(_yaw))) * 0.06, -0.5, 0.5), 0.1)

# ---------- Дорога ----------
func _probe(p: Vector3) -> PhysicsShapeQueryParameters3D:
	if _q == null: _q = PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = rad; _q.shape = s; _q.collision_mask = 1; _q.exclude = [h.w.level.ground]
	_q.transform = Transform3D(Basis(), p); _q.motion = Vector3.ZERO; return _q
var _q: PhysicsShapeQueryParameters3D
func _mid(p: Vector2) -> Vector3: return Vector3(p.x, h.w.level.height(p.x, p.y) + maxf(_fly, 0.0) + rad + 0.12, p.y)
## Свободно ли место: ни стены, ни куста, ни костра, ни воды глубже лапы.
func free_at(p: Vector2) -> bool:
	var L := h.w.level; if L._blocked(L.soft, p, rad * 0.8): return false
	if _fly <= 0.3 and (L.height(p.x, p.y) < L.water_y - 0.35 or L.height(p.x, p.y) < L.lava_y + 0.3): return false
	return h.w.space().intersect_shape(_probe(_mid(p)), 1).is_empty()
## Какую часть пути можно пройти по прямой.
func _open(a: Vector2, c: Vector2) -> bool:
	var q := _probe(_mid(a)); q.motion = _mid(c) - _mid(a); if h.w.space().cast_motion(q)[0] < 0.999: return false
	var L := h.w.level; var n := int(a.distance_to(c) / 0.6) + 1
	for i in range(1, n + 1): if L._blocked(L.soft, a.lerp(c, float(i) / n), rad * 0.8): return false
	return true
func _plan(pos: Vector2, hp: Vector2) -> void:
	_roam -= 0.11; var f := Vector2(-sin(h.yaw), -cos(h.yaw)); var r := Vector2(-f.y, f.x); var own := h is Player; var calm := _hv < 0.6
	if _goal == Vector2.INF or hp.distance_to(_seat) > 1.3 or not free_at(_goal) or (calm and _roam < 0.0):
		var base := (r * 1.7 + f * 2.7) if own else (r * 1.15 - f * 0.7); if _roam < 0.0 and calm: base = Vector2.from_angle(randf() * TAU) * randf_range(1.6, 3.4)
		if _roam < 0.0: _roam = randf_range(5.0, 11.0)
		_seat = hp; var got := false
		for k: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]:
			for s: float in [1.0, 0.65]:
				var p := hp + base.rotated(k) * s
				if free_at(p) and _open(p, hp): _goal = p; got = true; break
			if got: break
		if not got: _goal = hp + (pos - hp).limit_length(1.2)
	if _open(pos, _goal): _way = [_goal]
	else:
		var w := h.w.level.path(pos, _goal); var o := PackedVector2Array(); var i := 0
		if w.size() > 1: # срезать лишние углы: идти к самой дальней точке, которую видно
			for k in mini(w.size(), 12): if _open(pos, w[k]): i = k
			o = w.slice(i)
		o.append(_goal); _way = o
	var d := (_way[0] - pos); var n := d.normalized(); var best := 0.0; var ahead := clampf(0.7 + _hv * 0.12, 0.7, 1.8); if d.length() < ahead: ahead = maxf(d.length(), 0.3)
	if not _open(pos, pos + n * ahead): # впереди помеха: обойти с той стороны, с какой уже начал
		best = 9.0
		for a: float in [0.45, 0.85, 1.25, 1.7, 2.2]:
			for s: float in [_side, -_side]:
				if _open(pos, pos + n.rotated(a * s) * ahead): best = a * s; _side = s; break
			if best < 9.0: break
		if best >= 9.0: best = 0.0
	_bend = best
## Не лезть под ноги хозяину, другим героям, зверятам и нечисти.
func _apart(pos: Vector2) -> Vector2:
	var o := Vector2.ZERO
	for q: Hero in h.w.heroes.values(): if is_instance_valid(q): o += _push(pos, q.global_position, 0.75 + rad)
	for q: Pet in all: if q != self and q.visible: o += _push(pos, q.global_position, rad + q.rad + 0.25)
	var S := h.w.level.soft; var c := Vector2i((pos / 6.0).floor())
	for y in range(-1, 2):
		for x in range(-1, 2):
			for q: Array in S.get(c + Vector2i(x, y), []): var u: Vector2 = q[0]; o += _push(pos, Vector3(u.x, global_position.y, u.y), float(q[1]) + rad * 0.9)
	for e: Enemy in h.w.elist: if is_instance_valid(e) and not e.dead: o += _push(pos, e.global_position, float(e.def.r) * e.big + rad + 0.5)
	return o
func _push(pos: Vector2, q: Vector3, r: float) -> Vector2:
	var d := pos - Vector2(q.x, q.z); var l := d.length(); if l > r or absf(q.y - global_position.y) > 2.0 + _fly: return Vector2.ZERO
	return (d / l if l > 0.02 else Vector2.RIGHT.rotated(_t)) * (r - l) / r * 7.0
## Шаг с упором в стены: сквозь предметы не проходит, скользит вдоль них.
func _go(mv: Vector2) -> void:
	for i in 2:
		if mv.length() < 0.0005: return
		var c := global_position + Vector3(0, rad + 0.12, 0); var q := _probe(c); q.motion = Vector3(mv.x, 0, mv.y); var sp := h.w.space(); var k := sp.cast_motion(q); var s: float = k[0]
		if s >= 1.0: global_position += Vector3(mv.x, 0, mv.y); return
		global_position += Vector3(mv.x, 0, mv.y) * maxf(s - 0.02, 0.0); q = _probe(c + Vector3(mv.x, 0, mv.y) * k[1]); q.motion = Vector3.ZERO; var hit := sp.get_rest_info(q)
		if hit.is_empty(): return
		var n := Vector2(hit.normal.x, hit.normal.z); if n.length() < 0.05: return
		n = n.normalized(); mv = (mv * (1.0 - s)).slide(n) + n * 0.004
func _floor() -> float:
	var L := h.w.level; var p := global_position; var y := L.height(p.x, p.z); var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.45, 0), Vector3(p.x, y - 0.5, p.z), 1); var hit := h.w.space().intersect_ray(q); if hit and hit.position.y > y: y = hit.position.y
	return maxf(y, L.water_y + 0.02 if _fly > 0.3 or h.global_position.y < L.water_y + 0.4 else -99.0)
## Отстал или застрял: появиться рядом с хозяином, на свободном месте.
func _jump(show: bool = true) -> void:
	var hp := Vector2(h.global_position.x, h.global_position.z); _goal = Vector2.INF; _way = []; _v = Vector3.ZERO; _think = 0.0; _lost = 0.0; var at := hp
	if h.w.level and h.w.is_inside_tree():
		var f := Vector2(-sin(h.yaw), -cos(h.yaw))
		for k: float in [0.9, -0.9, 2.2, -2.2, PI, 0.0]:
			var p := hp + f.rotated(k) * 1.7
			if free_at(p) and _open(p, hp): at = p; break
		global_position = _mid(at) - Vector3(0, rad + 0.12, 0)
	else: global_position = h.global_position
	if show: Vfx.burst("magic", global_position + Vector3(0, 0.3, 0), Data.RARITY_COL[Skins.rar(id)], 0.7)
