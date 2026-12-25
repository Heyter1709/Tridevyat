class_name Pet
extends Node3D
## Спутник: семенит или летит рядом с хозяином. Ни в бою, ни в добыче не участвует.
var h: Hero
var id := ""
var m: Node3D
var _t := randf() * 9.0
var _v := Vector3.ZERO
var _yaw := 0.0
var _fly := 0.0
var _spin := 0.0
## Модель спутника нужного роста, стоит на нуле.
static func make(id: String) -> Node3D:
	var q: Array = Skins.row(id); var o := Node3D.new(); var n := Models.inst(q[2] if Models.has(q[2]) else "it_matryoshka"); o.add_child(n); var b := Loot._box(n); var k := float(q[3]) / maxf(b.size.y, maxf(b.size.x, b.size.z) * 0.9); n.scale = Vector3.ONE * k; n.position = Vector3(-b.get_center().x, -b.position.y, -b.get_center().z) * k; return o
func _ready() -> void:
	m = make(id); add_child(m); _fly = float(Skins.row(id)[4]); for q in Models.meshes(m): q.visibility_range_end = 45.0
	if h: global_position = h.global_position + Vector3(0.8, _fly, 0.8)
func _process(dt: float) -> void:
	if not is_instance_valid(h): queue_free(); return
	dt = minf(dt, 0.06); _t += dt; visible = not h.dead and h.is_visible_in_tree(); var f := Vector3(-sin(h.yaw), 0, -cos(h.yaw)); var r := Vector3(-f.z, 0, f.x); var own := h is Player
	var to := h.global_position + (r * 1.9 + f * 2.8 if own else r * 0.95 - f * 0.55); var L := h.w.level
	if L: to.y = maxf(L.height(to.x, to.z), L.water_y) + _fly if h.velocity.y < 3.0 and absf(h.global_position.y - L.height(h.global_position.x, h.global_position.z)) < 3.0 else h.global_position.y + _fly
	var d := to - global_position
	if d.length() > 16.0: global_position = to; Vfx.burst("magic", to + Vector3(0, 0.3, 0), Data.RARITY_COL[Skins.rar(id)], 0.7); _v = Vector3.ZERO; return
	_v = _v.lerp(d * 3.4, 1.0 - exp(-dt * 6.0)); global_position += _v * dt; var sp := Vector2(_v.x, _v.z).length(); var want := atan2(-_v.x, -_v.z) if sp > 0.7 else (atan2(global_position.x - h.global_position.x, global_position.z - h.global_position.z) if not own else h.yaw + 0.5 * sin(_t * 0.6)); _yaw = lerp_angle(_yaw, want, 1.0 - exp(-dt * 7.0)); m.rotation.y = _yaw
	if _fly > 0.4: m.position.y = sin(_t * 2.3) * 0.09; m.rotation.z = -_v.dot(Vector3(cos(_yaw), 0, -sin(_yaw))) * 0.05; m.rotation.x = -clampf(sp * 0.05, 0.0, 0.4)
	else: # скачет: чем быстрее хозяин, тем чаще прыжки
		var hop := absf(sin(_t * lerpf(1.6, 9.0, clampf(sp / 5.0, 0.0, 1.0)))); var k := clampf(sp / 2.0, 0.0, 1.0); m.position.y = hop * 0.22 * k; m.scale = Vector3(1.0 + 0.05 * (1.0 - hop) * k, 1.0 + 0.03 * sin(_t * 2.6) - 0.07 * (1.0 - hop) * k, 1.0 + 0.05 * (1.0 - hop) * k); m.rotation.z = sin(_t * 9.0) * 0.07 * k
