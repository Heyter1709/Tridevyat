extends Node3D
## Эффекты: всё лежит в пулах и живёт недолго. Ничего игрового здесь не решается.
const T := "res://assets/textures/%s.png"
# tex, частиц, жизнь, скорость от/до, разлёт, тяжесть, размер, рост масштаба от/до, сложение, яркость, торможение, вдоль полёта, пул
const KIND := {
	"spark": ["p_spark", 14, 0.38, 5.0, 13.0, 55.0, -14.0, 0.09, 1.0, 0.1, true, 4.0, 3.0, true, 14],
	"blood": ["p_soft", 12, 0.5, 2.5, 7.0, 60.0, -13.0, 0.13, 1.0, 0.2, true, 1.6, 2.0, false, 16],
	"chip": ["p_star", 9, 0.6, 2.0, 6.0, 65.0, -15.0, 0.08, 1.0, 0.5, false, 1.0, 1.0, false, 8],
	"smoke": ["p_smoke", 10, 1.1, 0.6, 2.6, 180.0, 0.7, 0.8, 0.5, 1.7, false, 0.8, 2.0, false, 10],
	"dust": ["p_smoke", 12, 0.9, 1.6, 4.2, 88.0, 0.2, 0.7, 0.4, 1.5, false, 0.7, 4.0, false, 10],
	"fire": ["p_flame", 16, 0.6, 1.5, 7.5, 180.0, 3.0, 0.7, 1.0, 0.1, true, 1.4, 4.0, false, 10],
	"puff": ["p_flame", 4, 0.36, 0.5, 2.0, 180.0, 2.4, 0.3, 1.0, 0.1, true, 1.1, 2.0, false, 18],
	"jet": ["p_flame", 7, 0.5, 13.0, 19.0, 7.0, 3.5, 0.55, 0.25, 1.7, true, 1.0, 5.0, false, 16],
	"splash": ["p_smoke", 14, 0.75, 3.0, 9.0, 42.0, -13.0, 0.42, 0.7, 1.3, false, 1.25, 1.2, false, 14],
	"frost": ["p_star", 22, 0.7, 2.0, 8.0, 180.0, -3.0, 0.2, 1.0, 0.1, true, 2.4, 4.0, false, 8],
	"magic": ["p_star", 20, 0.9, 1.0, 5.0, 180.0, 1.5, 0.16, 1.0, 0.1, true, 2.4, 3.0, false, 10],
	"rise": ["p_soft", 18, 1.2, 1.5, 4.5, 14.0, 2.0, 0.1, 1.0, 0.2, true, 2.2, 1.0, false, 8],
	"leaf": ["p_leaf", 12, 1.3, 1.5, 4.5, 120.0, -4.0, 0.18, 1.0, 0.6, false, 1.0, 2.0, false, 6],
	"coin": ["p_star", 6, 0.55, 2.5, 5.0, 40.0, -11.0, 0.11, 1.0, 0.4, true, 2.2, 0.5, false, 10],
	"soul": ["p_soft", 10, 1.0, 0.6, 2.0, 50.0, 3.4, 0.2, 1.0, 0.0, true, 1.5, 1.0, false, 14],
	"big": ["p_flame", 26, 0.9, 4.0, 15.0, 180.0, 1.0, 1.5, 1.0, 0.1, true, 1.15, 5.0, false, 5],
	"bigsmoke": ["p_smoke", 18, 2.0, 1.5, 6.0, 180.0, 0.9, 2.2, 0.4, 1.6, false, 0.55, 3.0, false, 5],
}
var _tex := {}
var _pool := {}
var _pm := {}
var rings: Array[Dictionary] = []
var tracers: Array[Dictionary] = []
var lights: Array[Dictionary] = []
var flares: Array[Dictionary] = []
var bolts: Array[Dictionary] = []
var _ri := 0
var _ti := 0
var _li := 0
var _fi := 0
var _bi := 0
var slashes: Array[Dictionary] = []
var _si := 0
var noise: Texture2D

func _ready() -> void:
	noise = tex("fx_noise")
	for k: String in KIND:
		var a: Array = KIND[k]; var list: Array[GPUParticles3D] = []; var m := quad(a[7], a[0], Color.WHITE, a[11], a[10], a[13])
		for i in int(a[14]):
			var p := GPUParticles3D.new(); p.one_shot = true; p.emitting = false; p.explosiveness = 0.92; p.amount = a[1]; p.lifetime = a[2]; p.draw_pass_1 = m; p.visibility_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if a[13]: p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY
			add_child(p); list.append(p)
		_pool[k] = {"l": list, "i": 0}
	var box := BoxMesh.new()
	for i in 46:
		var mi := MeshInstance3D.new(); mi.mesh = box; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/fx/ring.gdshader"); sm.set_shader_parameter("noise_tex", noise); mi.material_override = sm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visible = false; add_child(mi)
		rings.append({"n": mi, "m": sm, "t": 1.0, "d": 1.0})
	var sl := _fan()
	for i in 22:
		var mi := MeshInstance3D.new(); mi.mesh = sl; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/fx/slash.gdshader"); sm.set_shader_parameter("noise_tex", noise); mi.material_override = sm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visible = false; add_child(mi); slashes.append({"n": mi, "m": sm, "t": 1.0, "d": 1.0})
	var tm := _cross()
	for i in 56:
		var mi := MeshInstance3D.new(); mi.mesh = tm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visible = false; add_child(mi); tracers.append({"n": mi, "t": 0.0, "d": 1.0, "w": 0.05})
	for i in 14:
		var l := OmniLight3D.new(); l.visible = false; l.light_cull_mask = ~(1 << 10) & 0xFFFFF; l.omni_attenuation = 1.4; l.light_volumetric_fog_energy = 0.6; add_child(l); lights.append({"n": l, "t": 0.0, "d": 1.0, "e": 1.0})
	for i in 24:
		var mi := MeshInstance3D.new(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visible = false; add_child(mi); flares.append({"n": mi, "t": 0.0, "d": 1.0, "s": 1.0})
	for i in 26:
		var mi := MeshInstance3D.new(); mi.mesh = ImmediateMesh.new(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visible = false; add_child(mi); bolts.append({"n": mi, "t": 0.0, "d": 1.0})

func tex(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load(T % n)
	return _tex[n]

func mat(tname: String, col: Color, energy: float, add: bool, billboard: int = BaseMaterial3D.BILLBOARD_PARTICLES) -> StandardMaterial3D:
	var k := "%s%s%.2f%s%d" % [tname, col.to_html(), energy, add, billboard]
	if not _pm.has(k):
		var m := StandardMaterial3D.new(); m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.distance_fade_min_distance = 0.7; m.distance_fade_max_distance = 3.2; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add else BaseMaterial3D.BLEND_MODE_MIX
		m.albedo_texture = tex(tname) if tname != "" else null; m.albedo_color = Color(col.r * energy, col.g * energy, col.b * energy, col.a); m.vertex_color_use_as_albedo = true; m.billboard_mode = billboard as BaseMaterial3D.BillboardMode; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_receive_shadows = true; m.billboard_keep_scale = true
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.disable_fog = add
		if not add: m.proximity_fade_enabled = true; m.proximity_fade_distance = 0.7; m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		_pm[k] = m
	return _pm[k]

func quad(size: float, tname: String, col: Color, energy: float, add: bool = true, stretch: bool = false) -> QuadMesh:
	var q := QuadMesh.new(); q.size = Vector2(size, size) if not stretch else Vector2(size * 0.45, size * 3.2)
	q.material = mat(tname, col, energy, add, BaseMaterial3D.BILLBOARD_PARTICLES if not stretch else BaseMaterial3D.BILLBOARD_DISABLED); return q

func _cross() -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array()
	for s: Vector3 in [Vector3(0.5, 0, 0), Vector3(0, 0.5, 0)]:
		for q: Array in [[-1, 0], [1, 0], [-1, 1], [1, 0], [1, 1], [-1, 1]]: v.append(s * q[0] + Vector3(0, 0, -q[1])); u.append(Vector2(q[0] * 0.5 + 0.5, 0.5))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

func _proc(k: String, col: Color, sc: float) -> ParticleProcessMaterial:
	sc = snappedf(sc, 0.25); var key := "%s%s%.2f" % [k, col.to_html(false), sc]
	if _pm.has(key): return _pm[key]
	var a: Array = KIND[k]; var m := ParticleProcessMaterial.new(); m.direction = Vector3(0, 1, 0); m.spread = a[5]; m.initial_velocity_min = a[3] * sqrt(sc); m.initial_velocity_max = a[4] * sqrt(sc); m.gravity = Vector3(0, a[6], 0); m.damping_min = a[12]; m.damping_max = a[12] * 1.5; m.scale_min = 0.55 * sc; m.scale_max = 1.25 * sc
	m.angle_max = 360.0 if not a[13] else 0.0; m.angular_velocity_min = -120.0; m.angular_velocity_max = 120.0; m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.12 * sc if k != "rise" else 1.1 * sc; m.color = col
	var c := Curve.new(); c.add_point(Vector2(0, a[8])); c.add_point(Vector2(1, a[9])); c.max_value = 2.0; var ct := CurveTexture.new(); ct.curve = c; m.scale_curve = ct
	var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.45, Color(1, 1, 1, 0.85)); var gt := GradientTexture1D.new(); gt.gradient = g; m.color_ramp = gt; _pm[key] = m; return m

func _near(p: Vector3, d: float) -> bool:
	var c := get_viewport().get_camera_3d(); return c == null or c.global_position.distance_squared_to(p) < d * d

func burst(k: String, pos: Vector3, col: Color = Color.WHITE, sc: float = 1.0, dir: Vector3 = Vector3.UP) -> void:
	if not _near(pos, 80.0): return
	var o: Dictionary = _pool[k]; var l: Array = o.l; var p: GPUParticles3D = l[o.i]; o.i = (int(o.i) + 1) % l.size()
	p.process_material = _proc(k, col, sc); p.global_transform = Transform3D(_basis_y(dir), pos); p.restart()

func _basis_y(d: Vector3) -> Basis:
	if d.length_squared() < 0.001: return Basis()
	d = d.normalized(); var x := d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.RIGHT).normalized(); return Basis(x, d, x.cross(d))

## mode 0 — волна, 1 — предупреждение об ударе, 2 — зона. Возвращает номер, чтобы погасить раньше срока.
## Во сколько раз медленнее идёт время у того, кто сейчас действует: у вожаков больше единицы, у всех остальных 1.
var slow := 1.0
func ring(pos: Vector3, r: float, col: Color, time: float, mode: int = 0, power: float = 1.6) -> Dictionary:
	if mode in [1, 2, 3, 5]: time *= slow # предупреждения; волну (4) уже замедлил World.wave
	var o := rings[_ri]; _ri = (_ri + 1) % rings.size(); var n: MeshInstance3D = o.n; var m: ShaderMaterial = o.m; o.t = 0.0; o.d = maxf(time, 0.05); o.id = randi(); o.erase("follow")
	n.transform = Transform3D(Basis().scaled(Vector3(r * 2, 7.0, r * 2)), pos); n.visible = true; m.set_shader_parameter("color", col); m.set_shader_parameter("mode", mode); m.set_shader_parameter("power", power); m.set_shader_parameter("t", 0.0); return o
func warn(pos: Vector3, r: float, time: float, col: Color = Color("ff3b26")) -> Dictionary: return ring(pos, r, col, time, 1, 1.7)
## Бьёт всё вокруг, кроме середины.
func warn_hole(pos: Vector3, r0: float, r: float, time: float, col: Color = Color("ff3b26")) -> Dictionary: var o := ring(pos, r, col, time, 5, 1.7); (o.m as ShaderMaterial).set_shader_parameter("hole", r0 / r); return o
func warn_line(from: Vector3, dir: Vector3, length: float, width: float, time: float, col: Color = Color("ff3b26")) -> Dictionary:
	var o := ring(from, 1.0, col, time, 3, 1.5); dir.y = 0; dir = dir.normalized(); var b := Basis.looking_at(dir, Vector3.UP); (o.n as Node3D).transform = Transform3D(b.scaled_local(Vector3(width, 7.0, length)), from + dir * length * 0.5); return o

func tracer(a: Vector3, b: Vector3, col: Color, w: float = 0.05, time: float = 0.09) -> void:
	var l := a.distance_to(b)
	if l < 0.4: return
	var o := tracers[_ti]; _ti = (_ti + 1) % tracers.size(); var n: MeshInstance3D = o.n; o.t = 0.0; o.d = time; o.w = w; o.l = l; n.material_override = mat("p_soft", col, 3.2, true, BaseMaterial3D.BILLBOARD_DISABLED); n.global_transform = _look(a, b); n.scale = Vector3(w, w, l); n.visible = true
func _look(a: Vector3, b: Vector3) -> Transform3D:
	var d := (b - a).normalized(); return Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.99 else Vector3.RIGHT), a)

func light(pos: Vector3, col: Color, e: float, r: float, time: float) -> void:
	if not _near(pos, 60.0): return
	var o := lights[_li]; _li = (_li + 1) % lights.size(); var n: OmniLight3D = o.n; o.t = 0.0; o.d = time; o.e = e; n.position = pos; n.light_color = col; n.omni_range = r; n.light_energy = e; n.visible = true

func flare(tname: String, pos: Vector3, col: Color, size: float, time: float, energy: float = 2.6) -> void:
	var o := flares[_fi]; _fi = (_fi + 1) % flares.size(); var n: MeshInstance3D = o.n; o.t = 0.0; o.d = time; o.s = size; if n.mesh == null: n.mesh = QuadMesh.new()
	n.material_override = mat(tname, col, energy, true, BaseMaterial3D.BILLBOARD_ENABLED); n.position = pos; n.scale = Vector3.ONE * size * 0.5; n.visible = true

## Ломаная молния.
func bolt(a: Vector3, b: Vector3, col: Color, w: float = 0.09, time: float = 0.16, jag: float = 0.09) -> void:
	var o := bolts[_bi]; _bi = (_bi + 1) % bolts.size(); var n: MeshInstance3D = o.n; o.t = 0.0; o.d = time; var im: ImmediateMesh = n.mesh; im.clear_surfaces(); n.material_override = mat("p_soft", col, 3.4, true, BaseMaterial3D.BILLBOARD_DISABLED); n.transform = Transform3D(); n.visible = true
	var l := a.distance_to(b)
	if l < 0.2: return
	var k := clampi(int(l * 1.4), 4, 18); var pts: Array[Vector3] = []; var d := (b - a) / l; var x := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized(); var y := d.cross(x)
	for i in k + 1:
		var f := float(i) / k; var amp := l * jag * sin(f * PI); pts.append(a.lerp(b, f) + (x * randf_range(-1, 1) + y * randf_range(-1, 1)) * amp)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in k:
		for s: Vector3 in [x, y]:
			var p := pts[i]; var q := pts[i + 1]; s = s * w
			for c: Array in [[p - s, 0.0], [p + s, 1.0], [q - s, 0.0], [p + s, 1.0], [q + s, 1.0], [q - s, 0.0]]: im.surface_set_uv(Vector2(c[1], 0.5)); im.surface_add_vertex(c[0])
	im.surface_end()

func explosion(pos: Vector3, r: float, col: Color, smoke: bool = true) -> void:
	var s := r / 4.0; var c := get_viewport().get_camera_3d(); var k := clampf(c.global_position.distance_to(pos) / (r * 1.6 + 2.0), 0.2, 1.0) if c else 1.0 # вплотную взрыв не должен слепить
	burst("big", pos, col, s * lerpf(0.5, 1.0, k)); burst("spark", pos, col.lightened(0.4), 1.6 * s); ring(pos, r * 1.15, col, 0.45, 0, 2.2 * lerpf(0.5, 1.0, k)); light(pos + Vector3(0, 0.6, 0), col, 3.2 * k, r * 3.0, 0.3); flare("p_soft", pos, col.lightened(0.2), r * 1.4 * k, 0.13, 1.1 * k)
	if smoke: burst("bigsmoke", pos, col.darkened(0.6).lerp(Color("3a3438"), 0.6), s)
	Game.shake_at(pos, 0.5 * s + 0.15, r * 5.0)

## Живой огонь: постоянный источник частиц.
func fire_node(sc: float, col: Color = Color("ff8a30")) -> Node3D:
	var n := Node3D.new()
	for q: Array in [["p_flame", 22, 0.8, 0.85, col, 2.4, 2.6, true], ["p_soft", 10, 1.8, 0.09, col.lightened(0.2), 3.2, 3.4, true]]:
		var p := GPUParticles3D.new(); p.amount = q[1]; p.lifetime = q[2]; p.preprocess = 2.0; var m := ParticleProcessMaterial.new(); m.direction = Vector3.UP; m.spread = 12.0; m.initial_velocity_min = q[5] * 0.4 * sc; m.initial_velocity_max = q[5] * sc; m.gravity = Vector3(0, 0.8, 0); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.22 * sc; m.angle_max = 40.0; m.angle_min = -40.0; m.scale_min = 0.6 * sc; m.scale_max = 1.2 * sc
		var c := Curve.new(); c.add_point(Vector2(0, 0.5)); c.add_point(Vector2(0.25, 1.0)); c.add_point(Vector2(1, 0.05)); var ct := CurveTexture.new(); ct.curve = c; m.scale_curve = ct; var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color(1, 0.5, 0.4, 0)); g.add_point(0.2, Color(1, 1, 1, 0.9)); var gt := GradientTexture1D.new(); gt.gradient = g; m.color_ramp = gt; m.color = q[4]
		p.process_material = m; p.draw_pass_1 = quad(q[3], q[0], Color.WHITE, q[6]); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(p)
	return n

func portal_node(r: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(r * 2, r * 2); m.mesh = q; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/fx/portal.gdshader"); sm.set_shader_parameter("noise_tex", noise); m.material_override = sm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m

func clear() -> void:
	for o in rings: o.t = o.d; (o.n as Node3D).visible = false
	for o in slashes: o.t = o.d; (o.n as Node3D).visible = false
	for a: Array in [tracers, lights, flares, bolts]:
		for o: Dictionary in a: o.t = o.d; (o.n as Node3D).visible = false

func _process(dt: float) -> void:
	for o in slashes:
		if o.t < o.d: o.t += dt; (o.n as Node3D).visible = o.t < o.d; (o.m as ShaderMaterial).set_shader_parameter("t", minf(o.t / o.d, 1.0))
	for o in rings:
		var n: Node3D = o.n
		if n.visible:
			o.t += dt
			if o.t >= o.d: n.visible = false; continue
			(o.m as ShaderMaterial).set_shader_parameter("t", o.t / o.d)
			if o.has("follow") and is_instance_valid(o.follow): n.position = (o.follow as Node3D).global_position
	for o in tracers:
		var n: Node3D = o.n
		if n.visible:
			o.t += dt
			if o.t >= o.d: n.visible = false; continue
			var f: float = 1.0 - o.t / o.d; n.scale = Vector3(o.w * f, o.w * f, o.l)
	for o in lights:
		var n: OmniLight3D = o.n
		if n.visible:
			o.t += dt
			if o.t >= o.d: n.visible = false; continue
			n.light_energy = o.e * pow(1.0 - o.t / o.d, 2.0)
	for o in flares:
		var n: Node3D = o.n
		if n.visible:
			o.t += dt
			if o.t >= o.d: n.visible = false; continue
			var f: float = o.t / o.d; n.scale = Vector3.ONE * o.s * (0.6 + 0.5 * f) * (1.0 - f * f)
	for o in bolts:
		var n: Node3D = o.n
		if n.visible:
			o.t += dt
			if o.t >= o.d: n.visible = false

## Плоский веер 200 градусов: по нему бежит росчерк.
func _fan() -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array(); var n := 26
	for i in n + 1:
		var f := float(i) / n; var a := lerpf(-1.75, 1.75, f)
		for q: float in [0.42, 1.0]: v.append(Vector3(sin(a) * q, 0, -cos(a) * q)); u.append(Vector2(f, 0.0 if q < 0.9 else 1.0))
		if i < n: ix.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
## Росчерк перед бьющим. side: 1 справа налево, -1 слева направо; tilt наклоняет плоскость, 1.57 рубит сверху.
func slash(pos: Vector3, yaw: float, r: float, col: Color, side: float = 1.0, tilt: float = 0.25, time: float = 0.26) -> void:
	var o := slashes[_si]; _si = (_si + 1) % slashes.size(); o.t = 0.0; o.d = time; var n: MeshInstance3D = o.n; n.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3(0, 0, -1), tilt * side) * Basis.from_scale(Vector3(-side * r, r, r)), pos); n.visible = true; (o.m as ShaderMaterial).set_shader_parameter("color", col); (o.m as ShaderMaterial).set_shader_parameter("t", 0.0)
