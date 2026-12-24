class_name Ward
extends Node3D
## Круг на земле: тихое место Чура или круг врат. Черта лежит по склону, над ней едва заметный купол.
var r := 11.0
var col := Color("ffd98a")
var _ring: ShaderMaterial
var _dome: ShaderMaterial
var _t := 0.0
var _v := 0.0
var show_v := 1.0            ## насколько виден
var fill := -1.0             ## от 0 до 1: заполнение круга врат; меньше нуля: просто черта
static func make(par: Node, p: Vector3, rad: float, c: Color, f: float = -1.0) -> Ward:
	var q := Ward.new(); q.r = rad; q.col = c; q.fill = f; par.add_child(q); q.global_position = p; return q
func _ready() -> void:
	var box := BoxMesh.new(); box.size = Vector3(r * 2.12, 26.0, r * 2.12); var unit := BoxMesh.new(); var mi := MeshInstance3D.new(); mi.mesh = unit; mi.scale = box.size; _ring = ShaderMaterial.new(); _ring.shader = load("res://shaders/fx/ring.gdshader"); _ring.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png")); mi.material_override = _ring; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	_ring.set_shader_parameter("mode", 2 if fill < 0.0 else 1); _ring.set_shader_parameter("t", 0.5)
	var d := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; d.mesh = s; d.scale.y = 0.42; _dome = ShaderMaterial.new(); _dome.shader = load("res://shaders/fx/dome.gdshader"); _dome.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png")); d.material_override = _dome; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(d)
func _process(dt: float) -> void:
	_t += dt; _v = move_toward(_v, show_v, dt * 1.5); visible = _v > 0.01
	if not visible: return
	_ring.set_shader_parameter("color", Color(col, 0.6 * _v)); _ring.set_shader_parameter("power", 1.2 + 0.2 * sin(_t * 2.0)); _dome.set_shader_parameter("color", col); _dome.set_shader_parameter("fade", (0.3 if fill < 0.0 else 0.22) * _v)
	if fill >= 0.0: _ring.set_shader_parameter("t", clampf(fill, 0.0, 1.0))
