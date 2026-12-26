class_name Stand
extends SubViewportContainer
## Поворотный круг: живая модель со скином. Можно крутить мышью.
var vp: SubViewport
var cam: Camera3D
var pivot: Node3D
var spin := 0.5
var sway := 0.0                ## не крутится, а покачивается на столько
var _t := 0.0
var _drag := false
static func make(sz: Vector2) -> Stand: var s := Stand.new(); s.custom_minimum_size = sz; s.stretch = true; s.mouse_filter = Control.MOUSE_FILTER_STOP; return s
static func room(v: SubViewport) -> Camera3D:
	v.own_world_3d = true; v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_4X; var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("8f9ac8"); e.ambient_light_energy = 0.75; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; var we := WorldEnvironment.new(); we.environment = e; v.add_child(we)
	for q: Array in [[Vector3(-38, 35, 0), Color("ffe9cc"), 1.7], [Vector3(-15, -140, 0), Color("7fb0ff"), 1.1], [Vector3(-5, 120, 0), Color("ff9a5a"), 0.55]]: var l := DirectionalLight3D.new(); l.rotation_degrees = q[0]; l.light_color = q[1]; l.light_energy = q[2]; v.add_child(l)
	var c := Camera3D.new(); c.fov = 26.0; v.add_child(c); return c
## Поставить на круг: вид скина, номер, герой или оружие.
static func model(k: String, id: String, where: String) -> Node3D:
	var n: Node3D
	match k:
		"h":
			n = Models.inst(Data.CLASSES[where].model); var pa := Save.paint_of(where)
			for m in Models.meshes(n): m.set_instance_shader_parameter("paint_a", pa[0]); m.set_instance_shader_parameter("paint_b", pa[1])
			var rg := Rig.new(); rg.setup(n); for a: Array in [["arm_l", 0.12, 0.0, 0.16], ["arm_r", 0.12, 0.0, -0.16]]: if rg.has(a[0]): rg.n(a[0]).rotation += Vector3(a[1], a[2], a[3])
		"g": n = Models.inst(Data.WEAPONS[where].model)
		"s": n = Models.inst("p_stupa", Models.prop_mat("stupa") if id == "" else null)
		_: return Pet.make(id) if id != "" else Node3D.new()
	if id != "" or k != "s": Skins.dress(n, id)
	return n
static func frame(c: Camera3D, p: Node3D, n: Node3D, k: String, asp: float) -> void:
	for o in p.get_children(): p.remove_child(o); o.queue_free()
	p.rotation = Vector3.ZERO; p.add_child(n); var b := Loot._box(n); n.position -= b.get_center(); var hw := maxf(b.size.x, b.size.z) * (0.52 if k != "h" else 0.4); var hh := b.size.y * 0.52; var t := tan(deg_to_rad(c.fov * 0.5)); var d := maxf(hh / t, hw / (t * asp)) * (1.06 if k != "h" else 0.98) + (b.size.z * 0.3 if k != "g" else 0.0); c.position = Vector3(0, d * 0.1, -d); c.look_at(Vector3.ZERO); c.near = 0.02; c.far = d * 4.0
## Герой другого игрока: по тому, что он о себе прислал.
static func hero_of(P: Dictionary) -> Node3D:
	var n := Models.inst(Data.CLASSES[P.cls].model); var sk: Dictionary = P.get("sk", {})
	for m in Models.meshes(n): m.set_instance_shader_parameter("paint_a", Color(P.pa)); m.set_instance_shader_parameter("paint_b", Color(P.pb))
	Skins.paint(Models.meshes(n), String(sk.get("h", ""))); var rg := Rig.new(); rg.setup(n)
	if rg.has("weapon") and P.has("w"): var g := Models.inst(Data.WEAPONS[P.w].model); Skins.dress(g, String((sk.get("g", {}) as Dictionary).get(P.w, ""))); rg.n("weapon").add_child(g); rg.n("arm_r").rotation.x += 0.5; rg.n("fore_r").rotation.x += 0.7 if rg.has("fore_r") else 0.0
	return n
func show_node(n: Node3D, k: String) -> void:
	if vp == null: _n = [n, k]; return
	frame(cam, pivot, n, k, custom_minimum_size.x / custom_minimum_size.y); pivot.rotation.y = 0.35
var _n := []
func _ready() -> void:
	vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp); cam = room(vp); pivot = Node3D.new(); vp.add_child(pivot)
	if _q.size() > 0: show_it(_q[0], _q[1], _q[2])
	if _n.size() > 0: show_node(_n[0], _n[1])
var _q := []
func show_it(k: String, id: String, where: String) -> void:
	_q = [k, id, where]; if vp == null: return
	var n := model(k, id, where); _pb = Pet.beast(id, n) if k == "p" and id != "" else null; _pf = _pb != null and float(Skins.row(id)[4]) > 0.3
	var r := pivot.rotation.y; frame(cam, pivot, n, k, custom_minimum_size.x / custom_minimum_size.y); pivot.rotation.y = r if r != 0.0 else (0.35 if k != "g" else 1.3)
var _pb: Beast                 ## спутник на круге живой: дышит, глядит, перебирает лапами
var _pf := false
func _process(dt: float) -> void:
	_t += dt
	if pivot and sway > 0.0: pivot.rotation.y = 0.4 + sin(_t * 0.9) * sway
	elif pivot and not _drag: pivot.rotation.y += dt * spin
	if _pb and is_instance_valid(_pb.root): _pb.look = Vector2(sin(_pb.t * 0.8) * 0.5, 0.05); _pb.tick(dt, 1.7 if fmod(_pb.t, 9.0) < 4.5 else 0.0, _pf, 0.0)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _drag = e.pressed
	elif e is InputEventMouseMotion and _drag: pivot.rotation.y += e.relative.x * 0.012
