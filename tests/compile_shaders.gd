extends SceneTree
func _initialize() -> void:
	var n := 0
	for path in _find("res://shaders"):
		print("compiling ", path); (load(path) as Shader).get_shader_uniform_list(); n += 1
	print("Compiled %d shaders" % n); quit(0)
func _find(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(dir): if f.get_extension() == "gdshader": out.append(dir.path_join(f))
	for s in DirAccess.get_directories_at(dir): out.append_array(_find(dir.path_join(s)))
	return out
