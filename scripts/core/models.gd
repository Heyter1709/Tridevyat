extends Node
## Загрузка моделей и общих материалов.
var _cache := {}
var char_mat: ShaderMaterial
var prop_mats := {}

func _ready() -> void:
	char_mat = ShaderMaterial.new()
	char_mat.shader = load("res://shaders/char.gdshader")
	char_mat.set_shader_parameter("detail_tex", load("res://assets/textures/detail.png"))
	char_mat.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png"))

func scene(model: String) -> PackedScene:
	if not _cache.has(model):
		_cache[model] = load("res://assets/models/%s.glb" % model)
	return _cache[model]

func has(model: String) -> bool:
	return ResourceLoader.exists("res://assets/models/%s.glb" % model)

## Экземпляр модели с материалом персонажа.
func inst(model: String, mat: Material = null) -> Node3D:
	var n: Node3D = scene(model).instantiate()
	for m: MeshInstance3D in meshes(n):
		m.material_override = mat if mat else char_mat
	return n

func meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D: out.append(n)
	for c in n.get_children(): out.append_array(meshes(c))
	return out

func prop_mat(key: String, params: Dictionary = {}) -> ShaderMaterial:
	if not prop_mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/prop.gdshader")
		m.set_shader_parameter("detail_tex", load("res://assets/textures/detail.png"))
		for k: String in params: m.set_shader_parameter(k, params[k])
		prop_mats[key] = m
	return prop_mats[key]

func clear_prop_mats() -> void:
	prop_mats.clear()

## Единая сетка модели для MultiMesh: берётся первая сетка файла (модели окружения состоят из одного узла).
func mesh_of(model: String) -> Mesh:
	var key := "#" + model
	if not _cache.has(key):
		var n: Node = scene(model).instantiate()
		var ms := meshes(n)
		_cache[key] = ms[0].mesh if ms.size() > 0 else null
		n.free()
	return _cache[key]
