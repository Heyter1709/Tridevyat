extends Node3D
## Галерея моделей для разработки: godot scenes/gallery.tscn -- --models a,b --out file.png [--prop] [--dist 4] [--yaw 25]
func arg(k: String, d: String) -> String:
	var a := OS.get_cmdline_user_args(); var i := a.find(k)
	return a[i + 1] if i >= 0 and i + 1 < a.size() else d
func _ready() -> void:
	var names := arg("--models", "hero_smith").split(",")
	var gap := float(arg("--gap", "1.5")); var dist := float(arg("--dist", "4")); var yaw := float(arg("--yaw", "25"))
	var h := float(arg("--h", "1.0"))
	var we := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color("22304a")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("7f98c8"); e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_white = 6.0; e.adjustment_enabled = true; e.adjustment_saturation = 1.12; e.glow_enabled = true; e.ssao_enabled = true
	we.environment = e; add_child(we)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 150, 0); s.light_color = Color("ffe0b0"); s.light_energy = 1.7; s.shadow_enabled = true; add_child(s)
	var s2 := DirectionalLight3D.new(); s2.rotation_degrees = Vector3(-15, -40, 0); s2.light_color = Color("5fa0ff"); s2.light_energy = 0.8; add_child(s2)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(200, 200); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color("39455c"); fl.material_override = fm; add_child(fl)
	for i in names.size():
		var n: Node3D
		if "--prop" in OS.get_cmdline_user_args(): n = Models.inst(names[i], Models.prop_mat("g"))
		else: n = Models.inst(names[i])
		n.position.x = (i - (names.size() - 1) / 2.0) * gap
		n.rotation_degrees.y = 180.0 + yaw; add_child(n)
	var c := Camera3D.new(); add_child(c); c.fov = 40
	c.look_at_from_position(Vector3(0, h + dist * 0.18, dist), Vector3(0, h, 0)); c.make_current()
	for i in 12: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(arg("--out", "user://gallery.png"))
	get_tree().quit()
