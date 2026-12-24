extends SceneTree
## Снимает значки с моделей: godot --path . --script res://tools/render_icons.gd -- [начало имени]
func _initialize() -> void: _run()
func _run() -> void:
	await process_frame
	var out := ProjectSettings.globalize_path("res://assets/icons/raw/"); DirAccess.make_dir_recursive_absolute(out); var pre := OS.get_cmdline_user_args()
	var vp := SubViewport.new(); vp.size = Vector2i(384, 384); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var we := WorldEnvironment.new(); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0, 0, 0, 0); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("9aa4d0"); env.ambient_light_energy = 0.75; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = 1.15; env.tonemap_white = 6.0; var sky := Sky.new(); var sm := ProceduralSkyMaterial.new(); sm.sky_top_color = Color("5a6cc0"); sm.sky_horizon_color = Color("ffe0b0"); sm.ground_bottom_color = Color("40283a"); sm.ground_horizon_color = Color("ffc890"); sky.sky_material = sm; env.sky = sky; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; we.environment = env; vp.add_child(we)
	for q: Array in [[Vector3(-42, 148, 0), Color("fff0d8"), 2.3], [Vector3(-18, -60, 0), Color("8ab4ff"), 1.5], [Vector3(20, 40, 0), Color("ff9a5a"), 1.1]]:
		var l := DirectionalLight3D.new(); l.rotation_degrees = q[0]; l.light_color = q[1]; l.light_energy = q[2]; l.shadow_enabled = q[2] > 2.0; vp.add_child(l)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.fov = 22.0; vp.add_child(cam); cam.current = true
	RenderingServer.global_shader_parameter_set("rim_color", Color("a8c0ff"))
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/char.gdshader"); mat.set_shader_parameter("detail_tex", load("res://assets/textures/detail.png")); mat.set_shader_parameter("detail_scale", 1.1); var nt := NoiseTexture2D.new(); nt.noise = FastNoiseLite.new(); nt.width = 128; nt.height = 128; mat.set_shader_parameter("noise_tex", nt)
	var list := []; for f in DirAccess.get_files_at("res://tools/icon_models"): if f.ends_with(".glb"): list.append([f.get_basename(), "res://tools/icon_models/" + f])
	for f in DirAccess.get_files_at("res://assets/models"): if f.ends_with(".glb") and (f.begins_with("w_") or f.begins_with("hero_") or f == "p_coin.glb"): list.append([f.get_basename(), "res://assets/models/" + f])
	var n := 0
	for q: Array in list:
		if pre.size() > 0 and not Array(pre).any(func(p: String) -> bool: return String(q[0]).begins_with(p)): continue
		var doc := GLTFDocument.new(); var st := GLTFState.new(); if doc.append_from_file(ProjectSettings.globalize_path(q[1]), st) != OK: print("BAD ", q[0]); continue
		var m: Node3D = doc.generate_scene(st); vp.add_child(m); var w := String(q[0]).begins_with("w_"); var hero := String(q[0]).begins_with("hero_"); var bb := AABB(); var first := true
		for c: MeshInstance3D in _mi(m):
			c.material_override = mat; c.set_instance_shader_parameter("glow_mul", 0.42); c.set_instance_shader_parameter("paint_a", Color("b8372a") if not hero else {"hero_smith": Color("c4502e"), "hero_witch": Color("3f7a4a"), "hero_ranger": Color("3a6a9a"), "hero_jester": Color("c43a4a")}.get(q[0], Color("b8372a"))); c.set_instance_shader_parameter("paint_b", Color("e8b25a")); var b := m.global_transform.affine_inverse() * c.global_transform * c.get_aabb(); bb = b if first else bb.merge(b); first = false
		var dir := Vector3(0.42, 0.34, -1.0) if not w else Vector3(-1.0, 0.28, -0.42)
		if hero: dir = Vector3(0.35, 0.1, -1.0); var hh := bb.size.y; bb = AABB(Vector3(-hh * 0.3, bb.position.y + hh * 0.42, -hh * 0.25), Vector3(hh * 0.6, hh * 0.56, hh * 0.5))
		env.ambient_light_energy = 2.4 if q[0] == "p_coin" else 0.75
		if q[0] == "p_coin": dir = Vector3(0.45, 0.35, -1.0)
		var c := bb.get_center(); var d := 6.0; cam.fov = 20.0; cam.near = 0.05; dir = dir.normalized(); var up := Vector3.UP; var ex := 0.0; var right := up.cross(dir).normalized(); var u2 := dir.cross(right); var lo := Vector2(9, 9); var hi := Vector2(-9, -9)
		for i in 8: var p := bb.get_endpoint(i) - c; var a := Vector2(p.dot(right), p.dot(u2)); lo = lo.min(a); hi = hi.max(a)
		ex = maxf(hi.x - lo.x, hi.y - lo.y); if w: ex *= 1.06
		cam.position = c + dir * (ex * 0.5 / tan(deg_to_rad(10.0)) * (1.02 if not hero else 0.95)); cam.look_at(c, up); 
		if w: m.rotation_degrees.z = 0.0; cam.rotate_object_local(Vector3(0, 0, 1), deg_to_rad(-28.0))
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(out + String(q[0]) + ".png"); m.queue_free(); n += 1; await process_frame
	print("ICONS ", n); quit()
func _mi(n: Node) -> Array:
	var o := []; if n is MeshInstance3D: o.append(n)
	for c in n.get_children(): o.append_array(_mi(c))
	return o
