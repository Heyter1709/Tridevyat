class_name Weather
extends Node3D
## Погода земли: небо, туман, дождь, снег, пепел, листья, гроза, мокрая и заснеженная земля.
## Что за погода, решает хозяин (событие h_sky), а рисует каждый у себя вокруг своей камеры.
const KINDS := {
	"clear": {"name": "Ясно", "text": ""},
	"rain": {"name": "Дождь", "text": "огонь слабее на 20%, молнии сильнее на 15%", "st": {"fire": 0.8, "storm": 1.15}, "say": "rain", "new": "Пошёл дождь"},
	"sun": {"name": "Слепой дождь", "text": "молнии сильнее на 10%, радуга к удаче", "st": {"storm": 1.1}, "say": "rain", "new": "Дождь при солнце"},
	"storm": {"name": "Гроза", "text": "молнии сильнее на 25% и бьют куда попало", "st": {"fire": 0.8, "storm": 1.25}, "say": "thunder", "new": "Началась гроза"},
	"dry": {"name": "Сухая гроза", "text": "молнии сильнее на 15%", "st": {"storm": 1.15}, "say": "thunder", "new": "Гремит сухая гроза"},
	"fog": {"name": "Туман", "text": "нечисть замечает вас позже", "sight": 0.6, "say": "fog", "new": "Лёг туман"},
	"snow": {"name": "Снегопад", "text": "холод сильнее на 15%", "st": {"frost": 1.15}, "say": "snow", "new": "Пошёл снег"},
	"blizzard": {"name": "Метель", "text": "холод сильнее на 25%, огонь слабее, нечисть видит хуже", "st": {"frost": 1.25, "fire": 0.85}, "sight": 0.75, "say": "snow", "new": "Замела метель"},
	"wind": {"name": "Ветер", "text": "бег быстрее на 5%", "run": 1.05, "say": "", "new": "Поднялся ветер"},
	"ash": {"name": "Пеплопад", "text": "огонь сильнее на 15%", "st": {"fire": 1.15}, "say": "", "new": "Посыпался пепел"},
}
const TABLE := {
	"hub": {"clear": 5, "rain": 2, "fog": 1.5, "snow": 2.5, "wind": 2, "storm": 0.6},
	"swamp": {"rain": 3, "fog": 3, "storm": 2, "clear": 2}, "mines": {"wind": 2.5, "dry": 1.5, "fog": 1, "clear": 3}, "burnt": {"ash": 3.5, "dry": 1.5, "rain": 1, "clear": 2},
	"koschei": {"blizzard": 3, "snow": 3.5, "fog": 1, "clear": 1.5}, "steppe": {"wind": 3, "rain": 2, "storm": 2.5, "clear": 3}, "rifei": {"snow": 3, "blizzard": 2.5, "fog": 1.5, "clear": 2.5},
	"luko": {"rain": 2.5, "storm": 2, "fog": 1.5, "sun": 1.5, "clear": 3}, "nav": {"fog": 4, "rain": 2, "dry": 1.5, "clear": 1.5}, "dno": {"rain": 2, "fog": 2, "clear": 3},
	"baikal": {"wind": 2.5, "rain": 2, "storm": 1.5, "fog": 1.5, "sun": 1.5, "clear": 3},
	"iriy": {"sun": 3.5, "wind": 2.5, "clear": 3}, "kapishche": {"ash": 3, "dry": 2, "fog": 1.5, "clear": 1.5},
}
## Из чего сложена погода. Чего нет в строке, того ноль: wet мокро, snow снег на земле, gloom серость неба, dim солнце слабее, fog прибавка тумана, veil туман и на небе, wind прибавка ветра.
const MIX := {
	"clear": {},
	"rain": {"wet": 0.9, "gloom": 0.55, "dim": 0.35, "fog": 0.004, "veil": 0.25, "wind": 0.4, "rain": 0.65},
	"sun": {"wet": 0.7, "gloom": 0.0, "dim": 0.0, "fog": 0.001, "wind": 0.1, "rain": 0.4, "bow": 1.0},
	"storm": {"wet": 1.0, "gloom": 0.85, "dim": 0.6, "fog": 0.006, "veil": 0.35, "wind": 1.2, "rain": 1.0, "bolt": 1.0},
	"dry": {"gloom": 0.7, "dim": 0.4, "fog": 0.002, "veil": 0.15, "wind": 0.7, "bolt": 0.8},
	"fog": {"wet": 0.35, "gloom": 0.45, "dim": 0.45, "fog": 0.026, "veil": 0.85, "wind": -0.4, "mist": 1.0},
	"snow": {"snow": 0.75, "gloom": 0.3, "dim": 0.2, "fog": 0.004, "veil": 0.3, "wind": 0.0, "flake": 0.5},
	"blizzard": {"snow": 1.0, "gloom": 0.6, "dim": 0.45, "fog": 0.016, "veil": 0.75, "wind": 1.6, "flake": 1.0},
	"wind": {"gloom": 0.1, "fog": 0.001, "wind": 1.7, "leaf": 1.0},
	"ash": {"gloom": 0.4, "dim": 0.25, "fog": 0.005, "veil": 0.35, "wind": 0.2, "ash": 1.0},
}
const KEYS := ["wet", "snow", "gloom", "dim", "fog", "veil", "wind", "rain", "bow", "bolt", "mist", "flake", "leaf", "ash"]
var lv: Level
var kind := "clear"
var v := {}                    ## как сейчас
var boss := false              ## на бою с вожаком всё должно быть видно: туман и осадки жиже
var flash := 0.0
var _fl: Array = []            ## вспышки: [когда, сила]
var _next := 6.0
var _left := 130.0             ## до перемены, считает хозяин
var _p := {}                   ## частицы по видам
var _now := 0.0
var _sp: MultiMeshInstance3D   ## брызги на земле
var _si := 0
var _sm: ShaderMaterial
var _snd := {}

## Какая погода ждёт в земле. Одинаково у всех: зависит только от земли и числа.
static func first(biome: String, sd: int, omen: String = "") -> String:
	if omen == "fog": return "fog"
	if omen == "storm": return "dry"
	var r := RandomNumberGenerator.new(); r.seed = sd * 31 + 7; return roll(biome, r, "")
static func roll(biome: String, r: RandomNumberGenerator, skip: String) -> String:
	var t: Dictionary = TABLE.get(biome, {"clear": 1}); var s := 0.0
	for k: String in t: if k != skip: s += float(t[k])
	var x := r.randf() * s
	for k: String in t:
		if k == skip: continue
		x -= float(t[k]); if x <= 0.0: return k
	return "clear"
static func title(k: String, biome: String) -> String:
	if biome == "dno": return {"rain": "Капель", "fog": "Муть"}.get(k, KINDS[k].name)
	if biome == "steppe" and k == "wind" or biome == "mines" and k == "wind": return "Пыльный ветер"
	return KINDS[k].name
## Стихии в такую погоду слушаются по-разному.
func bend(st: Dictionary) -> Dictionary:
	var m: Dictionary = KINDS[kind].get("st", {}); if m.is_empty(): return st
	var o := st
	for e: String in m: if st.has(e): if o == st: o = st.duplicate()
	for e: String in m: if st.has(e): o[e] = float(st[e]) * float(m[e])
	return o
func sight() -> float: return float(KINDS[kind].get("sight", 1.0))
func run() -> float: return float(KINDS[kind].get("run", 1.0))

func _init(l: Level) -> void: lv = l
func _ready() -> void:
	boss = lv.desc.get("kind", "") == "boss"; kind = String(lv.desc.get("wx", "clear")); if not KINDS.has(kind): kind = "clear"
	var t: Dictionary = MIX[kind]; for k: String in KEYS: v[k] = float(t.get(k, 0.0))
	_left = randf_range(100.0, 170.0); _tone(); _step(0.0)
func turn(k: String) -> void:
	if KINDS.has(k): kind = k
func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("weather", Vector4()); for k: String in _snd: Sfx.air(k, 0.0)

## Хозяин меняет погоду время от времени. На бою с вожаком и на Заставе она держится.
func host(dt: float) -> String:
	if boss or lv.desc.get("kind", "") != "stage" or String(lv.desc.get("omen", "")) in ["fog", "storm"]: return ""
	_left -= dt; if _left > 0.0: return ""
	_left = randf_range(110.0, 190.0); var r := RandomNumberGenerator.new(); r.randomize(); return roll(lv.biome, r, kind)

func _process(dt: float) -> void:
	dt = minf(dt, 0.1); _now += dt; var t: Dictionary = MIX[kind]; var moved := false
	for k: String in KEYS:
		var g := float(t.get(k, 0.0)); if v[k] == g: continue
		moved = true; var sp := 0.22 if k not in ["wet", "snow"] else (0.09 if g > v[k] else 0.035) # земля мокнет не сразу и сохнет долго
		v[k] = move_toward(v[k], g, dt * sp * (1.0 if k != "fog" else 0.03))
	_bolts(dt); if moved or flash > 0.0 or lv.tint_dirty: _tone()
	_step(dt)

## Свет, небо и туман из земли, погоды, кровавого месяца и вспышки.
func _tone() -> void:
	lv.tint_dirty = false; var l: Dictionary = lv.look; var e := lv.env; var red := maxf(lv._red, 0.0); var q := 0.45 if boss else 1.0; var g: float = v.gloom; var rc := Color("ff4a3a")
	var fc := Color(l.fog); var pale := Color(l.valb); fc = fc.lerp(Color(fc.get_luminance(), fc.get_luminance(), fc.get_luminance() * 1.08), g * 0.55).lerp(pale * 0.62, clampf(v.fog / 0.026, 0.0, 1.0) * 0.45)
	e.fog_light_color = fc.lerp(Color("5a1418"), red * 0.75); e.fog_density = float(l.fog_d) * (3.2 if String(lv.desc.get("omen", "")) == "fog" else 1.0) + v.fog * q; e.fog_sky_affect = lerpf(0.12, 1.0, v.veil * q); e.fog_light_energy = 1.0 + flash * 0.9
	e.volumetric_fog_density = float(l.vfog) * (1.0 + v.fog * q * 40.0)
	lv.sun.light_color = Color(l.sun).lerp(Color("c4d0e4"), g * 0.5).lerp(rc, red * 0.8); lv.sun.light_energy = float(l.sun_e) * (1.0 - v.dim * 0.8) + flash * 1.6
	e.ambient_light_color = Color(l.amb).lerp(Color("a03a3a"), red * 0.6).lerp(Color("c8d4ff"), flash * 0.6); e.ambient_light_energy = float(l.amb_e) * (1.0 - v.dim * 0.12) + flash * 1.1
	var s := e.sky.sky_material as ShaderMaterial; s.set_shader_parameter("gloom", g); s.set_shader_parameter("flash", flash); s.set_shader_parameter("bow", v.bow); s.set_shader_parameter("clouds", minf(float(l.clouds) + g * 0.35, 0.96))
	s.set_shader_parameter("moon_col", Color(l.mcol).lerp(Color("ff2a1a"), red)); s.set_shader_parameter("hor", Color(l.hor).lerp(Color("7a1c1c"), red * 0.7))
	RenderingServer.global_shader_parameter_set("wind", Vector4(0.8, 0.45, maxf(float(l.wind) + v.wind, 0.2), 0)); RenderingServer.global_shader_parameter_set("weather", Vector4(v.wet, v.snow, v.rain, flash))

func _step(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if c == null: return
	var p := c.global_position; var q := 0.55 if boss else 1.0
	_air("rain", v.rain * (0.8 if boss else 1.0), p + Vector3(0, 11, 0)); _air("flake", v.flake * q, p + Vector3(0, 5, 0)); _air("ash", v.ash * q, p + Vector3(0, 4, 0)); _air("leaf", v.leaf, p + Vector3(0, 2, 0)); _air("mist", v.mist * q, Vector3(p.x, lv.height(p.x, p.z) + 0.9, p.z))
	if v.rain > 0.02: _splash(dt, p, -c.global_basis.z)
	elif _sp: _sp.visible = false
	for k: Array in [["rain", clampf(v.rain * 1.3, 0.0, 1.0)], ["wind", clampf(maxf(v.wind * 0.55, v.flake * 0.5), 0.0, 1.0)]]:
		if k[1] > 0.0 or _snd.get(k[0], 0.0) > 0.0: _snd[k[0]] = k[1]; Sfx.air(k[0], k[1])

# ---------- Частицы ----------
func _air(k: String, r: float, at: Vector3) -> void:
	if r <= 0.01:
		if _p.has(k): (_p[k] as GPUParticles3D).emitting = false
		return
	if not _p.has(k): _p[k] = _make(k)
	var g: GPUParticles3D = _p[k]; g.global_position = at; g.emitting = true; g.amount_ratio = clampf(r, 0.05, 1.0)
func _make(k: String) -> GPUParticles3D:
	var q := int(Save.opt("quality")); var g := GPUParticles3D.new(); var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.gravity = Vector3.ZERO; pm.spread = 3.0; pm.scale_min = 0.7; pm.scale_max = 1.3
	g.local_coords = false; g.visibility_aabb = AABB(Vector3(-34, -24, -34), Vector3(68, 48, 68)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var wd := Vector3(0.8, 0, 0.45).normalized(); var dir := Vector3.DOWN; var sp := 1.0; var many := 100; var col := Color.WHITE; var fade := true
	match k:
		"rain":
			many = [900, 1700, 2800, 3600][q]; g.lifetime = 0.75; pm.emission_box_extents = Vector3(17, 2.5, 17); dir = Vector3(wd.x * 0.16, -1, wd.z * 0.16); sp = 27.0; pm.spread = 1.5; fade = false; col = Color("cfe2f6").lerp(Color(lv.look.valb), 0.25); col.a = 0.62
			var m := QuadMesh.new(); m.size = Vector2(0.018, 0.85); var rm := ShaderMaterial.new(); rm.shader = load("res://shaders/rain.gdshader"); m.material = rm; g.draw_pass_1 = m; g.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
		"flake":
			many = [700, 1400, 2400, 3200][q]; g.lifetime = 3.6; pm.emission_box_extents = Vector3(18, 7, 18); var big := kind == "blizzard"; dir = (wd * (9.0 if big else 1.2) + Vector3(0, -3.4 if big else -1.7, 0)); sp = dir.length(); pm.spread = 14.0; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 1.6 if big else 0.7; pm.turbulence_noise_scale = 3.0; g.draw_pass_1 = _q(0.115, "p_snow"); col = Color("f4f8ff"); col.a = 0.95
		"ash":
			many = [300, 600, 1000, 1400][q]; g.lifetime = 6.0; pm.emission_box_extents = Vector3(18, 7, 18); dir = wd * 0.7 + Vector3(0, -0.9, 0); sp = 1.15; pm.spread = 30.0; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 0.8; pm.turbulence_noise_scale = 3.0; pm.angle_max = 360.0; pm.angular_velocity_max = 120.0; g.draw_pass_1 = _q(0.07, "p_snow"); col = Color("a39c9c"); col.a = 0.85
		"leaf":
			many = [40, 80, 130, 180][q]; g.lifetime = 3.4; pm.emission_box_extents = Vector3(18, 3.5, 18); dir = wd * 8.0 + Vector3(0, -0.5, 0); sp = 8.5; pm.spread = 16.0; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 3.0; pm.turbulence_noise_scale = 2.0; pm.angle_max = 360.0; pm.angular_velocity_max = 420.0; g.draw_pass_1 = _q(0.17, "p_leaf"); col = {"iriy": Color("ffc0e0"), "hub": Color("ff9a3a"), "mines": Color("c8a070")}.get(lv.biome, Color(lv.look.g_alt))
		"mist":
			many = [14, 24, 34, 44][q]; g.lifetime = 11.0; pm.emission_box_extents = Vector3(24, 0.7, 24); dir = wd; sp = 0.5; pm.spread = 40.0; pm.angle_max = 360.0; pm.angular_velocity_max = 5.0; g.draw_pass_1 = _q(8.5, "p_smoke", 3.0); col = Color(lv.look.valb).lerp(Color.WHITE, 0.25); col.a = 0.13
	pm.direction = dir.normalized(); pm.initial_velocity_min = sp * 0.85; pm.initial_velocity_max = sp * 1.15; pm.color = col; g.amount = many; g.preprocess = g.lifetime
	if fade:
		var gr := Gradient.new(); gr.set_color(0, Color(1, 1, 1, 0)); gr.add_point(0.15, Color.WHITE); gr.add_point(0.8, Color.WHITE); gr.set_color(gr.get_point_count() - 1, Color(1, 1, 1, 0)); var gt := GradientTexture1D.new(); gt.gradient = gr; pm.color_ramp = gt
	g.process_material = pm; add_child(g); return g
func _q(sz: float, t: String, soft: float = 0.0) -> QuadMesh:
	var m := QuadMesh.new(); m.size = Vector2(sz, sz); var a := _mat(t, soft); a.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; a.billboard_keep_scale = true; m.material = a; return m
func _mat(t: String, soft: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = Vfx.tex(t); m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.disable_receive_shadows = true
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.distance_fade_min_distance = 0.5 if soft < 2.0 else 2.5; m.distance_fade_max_distance = 2.2 if soft < 2.0 else 9.0
	if soft >= 2.0: m.proximity_fade_enabled = true; m.proximity_fade_distance = soft
	return m

## Круги и брызги там, куда падают капли: место берётся по высоте земли, лучи не нужны.
func _splash(dt: float, p: Vector3, f: Vector3) -> void:
	var q := int(Save.opt("quality"))
	if _sp == null:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var pl := PlaneMesh.new(); pl.size = Vector2.ONE; _sm = ShaderMaterial.new(); _sm.shader = load("res://shaders/splash.gdshader"); pl.material = _sm; mm.mesh = pl; mm.instance_count = [40, 80, 150, 200][q]
		for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(0, -500, 0))); mm.set_instance_custom_data(i, Color(-9, 0, 0, 0))
		_sp = MultiMeshInstance3D.new(); _sp.multimesh = mm; _sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _sp.custom_aabb = AABB(Vector3(-2000, -600, -2000), Vector3(4000, 1200, 4000)); add_child(_sp)
	_sp.visible = true; _sm.set_shader_parameter("now", _now); var m := _sp.multimesh; var n := ceili(m.instance_count * dt / 0.45 * clampf(v.rain * 1.2, 0.1, 1.0)); f.y = 0.0; f = f.normalized() if f.length() > 0.1 else Vector3.FORWARD
	for i in mini(n, 24):
		var r := 1.2 + 13.0 * randf(); var a := randf_range(-1.05, 1.05); var d := f.rotated(Vector3.UP, a) * r; var x := p.x + d.x; var z := p.z + d.z; var y := maxf(lv.height(x, z), lv.water_y) + 0.035; var s := randf_range(0.08, 0.2)
		_si = (_si + 1) % m.instance_count; m.set_instance_transform(_si, Transform3D(Basis().scaled(Vector3(s, 1, s)), Vector3(x, y, z))); m.set_instance_custom_data(_si, Color(_now, randf(), 0, 0))

# ---------- Гроза ----------
func _bolts(dt: float) -> void:
	flash = maxf(flash - dt * 4.5, 0.0)
	for q: Array in _fl.duplicate():
		q[0] -= dt; if q[0] <= 0.0: _fl.erase(q); flash = maxf(flash, q[1])
	if v.bolt < 0.4: return
	_next -= dt; if _next > 0.0: return
	_next = randf_range(5.0, 12.0) / maxf(v.bolt, 0.5); var c := get_viewport().get_camera_3d(); if c == null: return
	var far := randf_range(80.0, 150.0); var k := 1.0 if Save.opt("flash") else 0.25; _fl.append([0.0, 0.75 * k]); if Save.opt("flash"): _fl.append([0.16, 0.5 * k])
	var a := atan2(-c.global_basis.z.x, -c.global_basis.z.z) + randf_range(-1.1, 1.1); var g := c.global_position + Vector3(sin(a), 0, cos(a)) * far; g.y = 0.0; Vfx.bolt(g + Vector3(randf_range(-18, 18), 85, 0), g, Color("cdd6ff"), 1.5, 0.3, 0.07)
	get_tree().create_timer(far / 90.0, false).timeout.connect(func() -> void: Sfx.play("thunder", -3.0 - far * 0.05, randf_range(0.85, 1.1)))
