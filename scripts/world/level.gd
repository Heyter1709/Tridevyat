class_name Level
extends Node3D
## Земля для одной вылазки. Всё строится из зерна, поэтому у всех игроков она одинаковая.

var N := 193              ## вершин по стороне
var STEP := 1.0           ## шаг сетки рельефа, м
var HALF := 96.0
const CELL := 2.0         ## клетка сетки путей
var GN := 96

const LOOK := {
	"swamp": {"top": "070b20", "mid": "163a5c", "hor": "2f8a88", "ground": "0a1a20", "ca": "0d2436", "cb": "4a93a0", "clouds": 0.55, "stars": 0.8, "aurora": 0.0, "moon": 1.0, "mdir": Vector3(0.45, 0.42, -0.7), "mcol": "d9f4ff",
		"sun": "cfe2f6", "sun_e": 1.7, "amb": "6d8ea6", "amb_e": 1.2, "fog": "1c4c5c", "fog_d": 0.0072, "vfog": 0.012, "valb": "84b6c0", "rim": "4fd0d8", "exp": 1.05, "sat": 1.15,
		"base": ["12291f", "3c6a3a"], "path": ["2a211c", "6b5742"], "rock": ["232e36", "5b6c70"], "sec": ["0e2a2a", "2c6258"], "bch": 1, "pch": 0, "sch": 1, "wet": 0.7,
		"g_low": "0b2a22", "g_high": "3f8f63", "g_alt": "9fc04a", "g_n": 1.0, "g_h": 1.0, "top_c": "3f7a4a", "top_a": 0.55, "fire_c": "9dffcf"},
	"mines": {"top": "0c1030", "mid": "3a2a5e", "hor": "c8704a", "ground": "191428", "ca": "2a1f44", "cb": "d08a6a", "clouds": 0.5, "stars": 0.7, "aurora": 0.0, "moon": 0.0, "mdir": Vector3(-0.6, 0.2, -0.7), "mcol": "ffb98a",
		"sun": "ffd0a4", "sun_e": 2.0, "amb": "7c7ab0", "amb_e": 1.15, "fog": "54406a", "fog_d": 0.0065, "vfog": 0.009, "valb": "b08aa8", "rim": "5fe0b0", "exp": 1.05, "sat": 1.15,
		"base": ["5c4a4c", "a8806a"], "path": ["6a5244", "c29a70"], "rock": ["2f3f48", "6f8f86"], "sec": ["0c4a3a", "2fae82"], "bch": 0, "pch": 5, "sch": 2, "wet": 0.0,
		"g_low": "2a2a2e", "g_high": "7a7a4a", "g_alt": "c08a4a", "g_n": 0.28, "g_h": 0.7, "top_c": "9a7a62", "top_a": 0.35, "fire_c": "ffd49a"},
	"burnt": {"top": "1c0a1c", "mid": "8a2a1c", "hor": "ff9440", "ground": "2a100c", "ca": "3a1218", "cb": "ff7a3a", "clouds": 0.62, "stars": 0.0, "aurora": 0.0, "moon": 1.3, "mdir": Vector3(0.35, 0.16, -0.9), "mcol": "ffd08a",
		"sun": "ffbc84", "sun_e": 2.2, "amb": "7a6c9c", "amb_e": 1.1, "fog": "6e4a5a", "fog_d": 0.0058, "vfog": 0.008, "valb": "e8a890", "rim": "ff9a5a", "exp": 1.02, "sat": 0.94,
		"base": ["332b2e", "6e605c"], "path": ["40322e", "94705a"], "rock": ["3a2c30", "7e584a"], "sec": ["140c0c", "33221f"], "bch": 0, "pch": 0, "sch": 2, "wet": 0.0, "crack": "ff4a10",
		"g_low": "1a0f0e", "g_high": "6a3a24", "g_alt": "d8742a", "g_n": 0.45, "g_h": 0.8, "top_c": "6a5a58", "top_a": 0.5, "fire_c": "ff8a3a"},
	"koschei": {"top": "04050f", "mid": "15153f", "hor": "4a3a86", "ground": "0a0a1c", "ca": "12122e", "cb": "4a4488", "clouds": 0.35, "stars": 1.2, "aurora": 1.0, "moon": 0.8, "mdir": Vector3(-0.5, 0.5, -0.65), "mcol": "dfe6ff",
		"sun": "dce6ff", "sun_e": 1.45, "amb": "6a78a4", "amb_e": 0.85, "fog": "3c4a78", "fog_d": 0.0085, "vfog": 0.013, "valb": "a0b0dc", "rim": "8fb4ff", "exp": 1.05, "sat": 1.02,
		"base": ["7f90b8", "dfeaff"], "path": ["4a5272", "98a4c4"], "rock": ["181a2c", "474b6a"], "sec": ["2f5f8a", "9fdcf4"], "bch": 4, "pch": 0, "sch": 2, "wet": 0.0, "srough": 0.12, "sparkle": 1.0,
		"g_low": "3a4468", "g_high": "9fb0dc", "g_alt": "c8d8ff", "g_n": 0.12, "g_h": 0.8, "top_c": "dfe9ff", "top_a": 0.95, "fire_c": "c79aff"},
	"hub": {"top": "141c48", "mid": "6a4680", "hor": "ff9a5e", "ground": "2a2030", "ca": "4a3468", "cb": "ffa87a", "clouds": 0.55, "stars": 0.5, "aurora": 0.0, "moon": 0.9, "mdir": Vector3(-0.35, 0.3, -0.85), "mcol": "ffe8c8",
		"sun": "ffb070", "sun_e": 1.7, "amb": "6a6098", "amb_e": 0.85, "fog": "80587a", "fog_d": 0.0042, "vfog": 0.0065, "valb": "ffc09a", "rim": "ffa870", "exp": 1.05, "sat": 1.12,
		"base": ["2a3a24", "6f8a3e"], "path": ["4a3828", "9a7a54"], "rock": ["3a3a46", "7a7880"], "sec": ["5a4028", "a87838"], "bch": 1, "pch": 5, "sch": 0, "wet": 0.0,
		"g_low": "26361c", "g_high": "7a9a44", "g_alt": "e0a83a", "g_n": 0.8, "g_h": 0.75, "top_c": "7a9a4a", "top_a": 0.35, "fire_c": "ffb060"},
}
# модель, сколько, отступ, масштаб от и до, радиус препятствия, вид столкновения (c цилиндр, h оболочка, t сетка, - нет), место (o где угодно, e край, w вода)
const PROPS := {
	"swamp": [["p_tree_swamp_a", 26, 9.0, 0.8, 1.35, 0.8, "c", "o"], ["p_tree_swamp_b", 30, 8.0, 0.8, 1.3, 0.8, "c", "o"], ["p_tree_swamp_a", 40, 7.0, 1.2, 1.8, 1.0, "c", "e"], ["p_mush_big", 26, 6.0, 0.6, 1.7, 0.45, "c", "o"], ["p_rock_a", 26, 6.0, 0.6, 1.4, 1.5, "h", "o"], ["p_rock_b", 60, 3.0, 0.5, 1.3, 0.0, "-", "o"], ["p_mush_s", 90, 2.0, 0.8, 2.0, 0.0, "-", "o"], ["p_reed", 120, 1.6, 0.8, 1.3, 0.0, "-", "w"], ["p_fern_t", 170, 1.8, 0.8, 1.7, 0.0, "-", "o"], ["p_log", 14, 7.0, 0.8, 1.4, 0.0, "t", "o"], ["p_ruin", 3, 22.0, 0.9, 1.1, 4.0, "t", "o"], ["p_bush_t", 60, 3.0, 0.8, 1.7, 0.0, "-", "o"], ["p_bones", 12, 8.0, 0.9, 1.6, 0.0, "-", "o"], ["p_lily", 46, 2.4, 0.8, 1.7, 0.0, "-", "f"], ["p_stump_t", 26, 6.0, 0.8, 1.4, 0.55, "c", "o"], ["p_snag_t", 26, 6.0, 0.9, 1.6, 0.0, "t", "o"], ["p_skullpole", 13, 12.0, 0.9, 1.2, 0.0, "-", "p"], ["p_fence", 20, 7.0, 0.9, 1.2, 0.0, "-", "p"], ["p_totem_t", 9, 16.0, 0.9, 1.5, 0.45, "c", "p"]],
	"mines": [["p_cliff", 15, 15.0, 0.55, 0.95, 4.6, "h", "o"], ["p_cliff", 34, 9.0, 1.0, 1.9, 6.0, "h", "e"], ["p_crystal_a", 22, 8.0, 0.6, 1.5, 0.9, "h", "o"], ["p_crystal_b", 70, 3.5, 0.6, 1.7, 0.0, "-", "o"], ["p_rock_g", 30, 6.0, 0.5, 1.2, 1.8, "h", "o"], ["p_rock_b", 70, 3.0, 0.5, 1.5, 0.0, "-", "o"], ["p_frame", 9, 14.0, 0.9, 1.15, 0.0, "t", "o"], ["p_cart", 9, 10.0, 0.9, 1.1, 1.1, "h", "o"], ["p_rails", 26, 5.0, 1.0, 1.0, 0.0, "-", "o"], ["p_rock_c", 200, 1.6, 0.6, 1.8, 0.0, "-", "o"], ["p_barrel", 20, 5.0, 0.9, 1.1, 0.0, "-", "o"], ["p_gemrock", 40, 5.0, 0.6, 1.5, 0.7, "h", "o"], ["p_tools", 18, 8.0, 0.9, 1.1, 0.0, "t", "p"], ["p_fence", 12, 9.0, 0.9, 1.2, 0.0, "-", "p"], ["p_stump_g", 16, 7.0, 0.8, 1.2, 0.55, "c", "o"]],
	"burnt": [["p_tree_burnt_a", 46, 6.5, 0.8, 1.4, 0.55, "c", "o"], ["p_tree_burnt_b", 50, 5.5, 0.8, 1.4, 0.5, "c", "o"], ["p_tree_burnt_a", 50, 5.0, 1.2, 1.8, 0.6, "c", "e"], ["p_cliff_o", 26, 11.0, 0.9, 1.6, 6.0, "h", "e"], ["p_rock_o", 34, 6.0, 0.5, 1.5, 1.5, "h", "o"], ["p_log_c", 26, 6.0, 0.8, 1.4, 0.0, "t", "o"], ["p_ruin_c", 5, 20.0, 0.9, 1.1, 4.0, "t", "o"], ["p_fern_c", 130, 1.8, 0.7, 1.4, 0.0, "-", "o"], ["p_rock_c", 150, 1.8, 0.6, 1.8, 0.0, "-", "o"], ["p_bones", 16, 7.0, 0.9, 1.8, 0.0, "-", "o"], ["p_lavarock", 40, 5.0, 0.6, 1.7, 0.6, "h", "o"], ["p_stump_c", 34, 5.0, 0.8, 1.4, 0.55, "c", "o"], ["p_snag_c", 34, 5.5, 0.9, 1.7, 0.0, "t", "o"], ["p_skullpole", 13, 12.0, 0.9, 1.25, 0.0, "-", "p"], ["p_fence", 14, 8.0, 0.9, 1.2, 0.0, "-", "p"], ["p_totem_c", 9, 16.0, 0.9, 1.5, 0.45, "c", "p"]],
	"koschei": [["p_spire_a", 14, 14.0, 0.6, 1.1, 1.5, "h", "o"], ["p_spire_b", 24, 9.0, 0.7, 1.4, 1.5, "h", "o"], ["p_spire_a", 36, 8.0, 1.2, 2.3, 2.4, "h", "e"], ["p_ice_a", 22, 8.0, 0.6, 1.6, 0.7, "h", "o"], ["p_ice_b", 70, 3.0, 0.7, 1.8, 0.0, "-", "o"], ["p_ribs", 6, 18.0, 0.9, 1.7, 0.0, "t", "o"], ["p_wall", 12, 11.0, 0.9, 1.2, 0.0, "t", "o"], ["p_pine_b", 34, 6.0, 0.8, 1.5, 0.45, "c", "o"], ["p_rock_d", 26, 6.0, 0.5, 1.3, 1.5, "h", "o"], ["p_bones", 24, 6.0, 0.9, 1.9, 0.0, "-", "o"], ["p_pillar", 9, 13.0, 0.9, 1.2, 0.9, "h", "o"], ["p_rock_c", 90, 1.8, 0.6, 1.8, 0.0, "-", "o"], ["p_swords", 26, 7.0, 0.8, 1.3, 0.0, "-", "o"], ["p_icetree", 34, 6.0, 0.8, 1.6, 0.35, "c", "o"], ["p_skullpole", 13, 12.0, 0.9, 1.3, 0.0, "-", "p"], ["p_totem_k", 10, 16.0, 1.0, 1.7, 0.45, "c", "p"]],
	"hub": [["p_pine_a", 90, 4.2, 0.9, 1.5, 0.4, "c", "e"], ["p_pine_b", 60, 3.5, 0.8, 1.4, 0.35, "c", "e"], ["p_rock_a", 14, 8.0, 0.5, 1.2, 1.5, "h", "e"], ["p_rock_c", 60, 2.0, 0.6, 1.5, 0.0, "-", "o"], ["p_fern_g", 60, 2.0, 0.7, 1.2, 0.0, "-", "e"], ["p_bush_g", 26, 3.0, 0.7, 1.3, 0.0, "-", "e"]],
}

var desc: Dictionary
var biome := "swamp"
var kind := "stage"
var R := 78.0
var hs: PackedFloat32Array
var masks: PackedColorArray
var rng := RandomNumberGenerator.new()
var pois := {}
var flats: Array = []      ## [Vector2, радиус, мягкость]
var paths: Array = []      ## отрезки троп
var grid := AStarGrid2D.new()
var taken: Array = []      ## занятые места [Vector2, радиус]
var water_y := -100.0
var lava_y := -100.0
var look: Dictionary
var env: Environment
var sun: DirectionalLight3D
var ambient: GPUParticles3D
var n1 := FastNoiseLite.new()
var n2 := FastNoiseLite.new()
var n3 := FastNoiseLite.new()

var prop_mat: ShaderMaterial
var _shape_cache := {}

func setup(d: Dictionary) -> void:
	desc = d; biome = d.biome; kind = d.kind; look = LOOK[biome]
	rng.seed = int(d.seed); R = {"stage": 146.0, "boss": 54.0, "hub": 34.0}[kind]
	match kind:
		"stage": STEP = 1.5; N = 241
		"boss": N = 193
		"hub": N = 161
	HALF = (N - 1) * STEP * 0.5; GN = int(HALF * 2.0 / CELL)
	for i in 3:
		var n: FastNoiseLite = [n1, n2, n3][i]; n.seed = int(d.seed) % 100000 + i * 77; n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.frequency = [0.014, 0.045, 0.02][i]; n.fractal_octaves = [3, 3, 2][i]

func build(progress: Callable) -> void:
	_place_pois(); progress.call(0.08); await get_tree().process_frame
	await _heights(); progress.call(0.35); await get_tree().process_frame
	_terrain(); progress.call(0.5); await get_tree().process_frame
	_atmosphere()
	prop_mat = Models.prop_mat("prop_" + biome, {"top_tint": Color(Color(look.top_c), look.top_a)})
	if kind == "hub": _hub()
	if kind == "stage": _dress_sites(); progress.call(0.6); await get_tree().process_frame
	_props(); progress.call(0.78); await get_tree().process_frame
	await _grass(); progress.call(0.9); await get_tree().process_frame
	_grid(); if kind == "stage": await _map()
	progress.call(1.0)
## Разложить тяжёлый расчёт по ядрам. f(i) не должна трогать дерево сцены.
## Землю могут убрать, не достроив: сперва дождаться рабочих, они читают её высоты.
var _task := -1
func _exit_tree() -> void: if _task >= 0: WorkerThreadPool.wait_for_group_task_completion(_task); _task = -1
func _parallel(n: int, f: Callable) -> void:
	var id := WorkerThreadPool.add_group_task(f, n, -1, true); _task = id
	while not WorkerThreadPool.is_group_task_completed(id): await get_tree().process_frame
	_task = -1; WorkerThreadPool.wait_for_group_task_completion(id)

# ---------- Разметка ----------
func _free_spot(rmin: float, rmax: float, gap: float, tries: int = 60) -> Vector2:
	var best := Vector2.ZERO; var bd := -1e9
	for i in tries:
		var a := rng.randf() * TAU; var r := sqrt(rng.randf_range(rmin * rmin, rmax * rmax)); var p := Vector2(cos(a), sin(a)) * r; var d := 1e9
		for f: Array in flats: d = minf(d, p.distance_to(f[0]) - gap)
		if d > 0.0: return p
		if d > bd: bd = d; best = p
	return best

func _poi(key: String, p: Vector2, r: float, many: bool = false) -> void:
	flats.append([p, r, 6.0])
	if many: (pois.get_or_add(key, []) as Array).append(p)
	else: pois[key] = p

func _place_pois() -> void:
	if kind == "hub":
		_poi("spawn", Vector2(0, 9), 30.0); pois["portal"] = Vector2(0, -21); return
	if kind == "boss":
		_poi("center", Vector2.ZERO, 44.0); pois["spawn"] = Vector2(0, 37); pois["portal"] = Vector2(0, -37); return
	var a := rng.randf() * TAU
	_poi("spawn", Vector2(cos(a), sin(a)) * R * 0.84, 8.0)
	var b := a + PI + rng.randf_range(-0.6, 0.6)
	_poi("portal", Vector2(cos(b), sin(b)) * R * 0.74, 13.0)
	# места: крупные поляны, на которых потом случается всё важное
	var kinds := ["camp", "camp", "camp", "village", "graves", "stones", "ruins", "ruins", "work", "graves", "camp", "stones", "ruins", "work", "village", "camp", "graves", "stones", "camp", "ruins"]
	pois["site"] = []
	for i in SITES:
		var r: float = 10.5 if kinds[i] in ["village", "camp"] else 9.0; var p := _free_spot(10.0, R * 0.86, 21.0, 160); flats.append([p, r, 7.0]); (pois.site as Array).append({"p": p, "r": r, "k": kinds[i]})
	# дороги: связать все места кратчайшей сетью и добавить пару лишних
	var pts: Array = [pois.spawn, pois.portal]; for q: Dictionary in pois.site: pts.append(q.p)
	var got := [0]; var left := range(1, pts.size()); var ed := {}
	while left.size() > 0:
		var bi := -1; var bj := -1; var bd := 1e9
		for i: int in got: for j: int in left: var d: float = (pts[i] as Vector2).distance_to(pts[j]); if d < bd: bd = d; bi = i; bj = j
		got.append(bj); left.erase(bj); _road(pts[bi], pts[bj]); ed[Vector2i(mini(bi, bj), maxi(bi, bj))] = true
	var extra := 0
	for i in pts.size():
		for j in range(i + 1, pts.size()):
			if extra < 6 and not ed.has(Vector2i(i, j)) and (pts[i] as Vector2).distance_to(pts[j]) < 62.0: extra += 1; _road(pts[i], pts[j])
	# мелочь вдоль дорог и в стороне: сундуки, горшки, бочки с порохом
	for i in 9: (pois.get_or_add("chest", []) as Array).append(_free_spot(12.0, R * 0.92, 4.0))
	for i in 34: (pois.get_or_add("urn", []) as Array).append(_free_spot(10.0, R * 0.94, 2.5))
	
const SITES := 20
func _road(p0: Vector2, p1: Vector2) -> void:
	var m := (p0 + p1) * 0.5 + (p1 - p0).orthogonal() * rng.randf_range(-0.2, 0.2); paths.append([p0, m]); paths.append([m, p1])

# ---------- Рельеф ----------
func _raw(x: float, z: float) -> float:
	var h := 0.0
	match biome:
		"swamp":
			h = n1.get_noise_2d(x, z) * 5.0 + n2.get_noise_2d(x, z) * 1.1
			if h < 0.1: h = maxf(0.1 + (h - 0.1) * 0.55, -1.25)
		"mines":
			var t := n1.get_noise_2d(x, z) * 8.0; h = t + n2.get_noise_2d(x, z) * 1.3; h = lerpf(h, roundf(h / 2.6) * 2.6, 0.45)
		"burnt":
			h = n1.get_noise_2d(x, z) * 6.5 + n2.get_noise_2d(x, z) * 1.6
			if kind != "hub":
				var v := absf(n3.get_noise_2d(x, z)); var gap := smoothstep(-0.12, 0.1, n2.get_noise_2d(x * 0.55 + 300.0, z * 0.55)); var w := smoothstep(0.075, 0.03, v) * gap
				h = lerpf(h, -3.4, w)
		"koschei":
			h = n1.get_noise_2d(x, z) * 6.0 + n2.get_noise_2d(x * 0.6, z * 1.5) * 1.5
			var ice := smoothstep(0.1, 0.22, n3.get_noise_2d(x * 0.7, z * 0.7)); h = lerpf(h, -0.6, ice)
		"hub": h = n1.get_noise_2d(x, z) * 3.0 + n2.get_noise_2d(x, z) * 0.6
	return h

func _heights() -> void:
	hs.resize(N * N); masks.resize(N * N)
	if biome == "swamp": water_y = -0.38
	if biome == "burnt" and kind == "stage": lava_y = -2.35
	var rows := []; rows.resize(N); var mx := Mutex.new(); var ew := 9.0 if biome == "hub" else 21.0
	await _parallel(N, func(j: int) -> void:
		var z := j * STEP - HALF; var row := PackedFloat32Array(); row.resize(N)
		for i in N:
			var x := i * STEP - HALF; var h := _raw(x, z); var r := sqrt(x * x + z * z); var edge := R + 5.0 + n2.get_noise_2d(x * 0.7, z * 0.7) * 5.0
			if r > edge: h += pow(minf((r - edge) / 16.0, 1.6), 1.3) * ew * (1.0 + 0.5 * n2.get_noise_2d(x, z))
			row[i] = h
		mx.lock(); rows[j] = row; mx.unlock())
	for j in N: var row: PackedFloat32Array = rows[j]; for i in N: hs[j * N + i] = row[i]
	for f: Array in flats:
		var c: Vector2 = f[0]; var fh := _raw(c.x, c.y); var lim: float = f[1] + f[2]
		if biome == "swamp": fh = maxf(fh, 0.25)
		if biome == "burnt": fh = maxf(fh, -1.0)
		if kind != "stage": fh = 0.0
		var i0 := maxi(int((c.x - lim + HALF) / STEP), 0); var i1 := mini(int((c.x + lim + HALF) / STEP) + 1, N - 1); var j0 := maxi(int((c.y - lim + HALF) / STEP), 0); var j1 := mini(int((c.y + lim + HALF) / STEP) + 1, N - 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				var d := Vector2(i * STEP - HALF - c.x, j * STEP - HALF - c.y).length(); if d < lim: hs[j * N + i] = lerpf(fh, hs[j * N + i], smoothstep(f[1], lim, d))
	var pm := PackedFloat32Array(); pm.resize(N * N)
	for s: Array in paths:
		var a: Vector2 = s[0]; var b: Vector2 = s[1]; var ab := b - a; var l2 := maxf(ab.length_squared(), 0.01); var W := 4.2
		for j in range(maxi(int((minf(a.y, b.y) - W + HALF) / STEP), 0), mini(int((maxf(a.y, b.y) + W + HALF) / STEP) + 1, N - 1) + 1):
			for i in range(maxi(int((minf(a.x, b.x) - W + HALF) / STEP), 0), mini(int((maxf(a.x, b.x) + W + HALF) / STEP) + 1, N - 1) + 1):
				var q := Vector2(i * STEP - HALF, j * STEP - HALF); var t := clampf((q - a).dot(ab) / l2, 0.0, 1.0); var v := 1.0 - q.distance_to(a + ab * t) / W; if v > pm[j * N + i]: pm[j * N + i] = v
	var stage := kind == "stage"
	await _parallel(N, func(j: int) -> void:
		var z := j * STEP - HALF; var hr := PackedFloat32Array(); var mr := PackedColorArray(); hr.resize(N); mr.resize(N)
		for i in N:
			var x := i * STEP - HALF; var h := hs[j * N + i]; var p := pm[j * N + i]; var r := sqrt(x * x + z * z); var sec := 0.0
			if p > 0.0 and biome in ["swamp", "burnt"]: h = lerpf(h, maxf(h, 0.12 if biome == "swamp" else -1.2), minf(p * 3.0, 1.0))
			if r < R + 4.0:
				match biome:
					"swamp": sec = smoothstep(0.4, -0.3, h)
					"mines": sec = smoothstep(0.12, 0.35, n3.get_noise_2d(x, z))
					"burnt": sec = smoothstep(-0.6, -2.0, h) if stage else smoothstep(0.05, 0.3, n3.get_noise_2d(x * 2.0, z * 2.0))
					"koschei": sec = smoothstep(0.12, 0.22, n3.get_noise_2d(x * 0.7, z * 0.7)) * (1.0 if stage else 0.4)
					"hub": sec = smoothstep(0.2, 0.45, n3.get_noise_2d(x * 2.0, z * 2.0)) * 0.7
			if kind == "hub": p = maxf(p, maxf(smoothstep(9.5, 6.0, r), maxf(smoothstep(3.6, 2.0, absf(x)) * smoothstep(26.0, 20.0, absf(z + 4.0)), smoothstep(3.0, 1.6, absf(z - 1.0)) * smoothstep(20.0, 15.0, absf(x)))))
			if kind == "boss": p = maxf(p, smoothstep(0.3, 0.0, absf(r - 30.0) - 1.5) * 0.9 + smoothstep(9.0, 6.0, r) * 0.8)
			hr[i] = h; mr[i] = Color(clampf(p * 1.4, 0, 1), sec, 0, 1)
		mx.lock(); rows[j] = [hr, mr]; mx.unlock())
	for j in N:
		var hr: PackedFloat32Array = rows[j][0]; var mr: PackedColorArray = rows[j][1]
		for i in N: hs[j * N + i] = hr[i]; masks[j * N + i] = mr[i]
	for q: Dictionary in pois.get("site", []): _stain(q.p, q.r * 0.75)
	if stage: _stain(pois.portal, 11.0); _stain(pois.spawn, 6.0)
## Утоптанная земля посреди места.
func _stain(c: Vector2, r: float) -> void:
	for j in range(maxi(int((c.y - r + HALF) / STEP), 0), mini(int((c.y + r + HALF) / STEP) + 1, N - 1) + 1):
		for i in range(maxi(int((c.x - r + HALF) / STEP), 0), mini(int((c.x + r + HALF) / STEP) + 1, N - 1) + 1):
			var x := i * STEP - HALF; var z := j * STEP - HALF; var v := smoothstep(r, r * 0.55, Vector2(x - c.x, z - c.y).length() + n2.get_noise_2d(x * 2.0, z * 2.0) * 2.5) * 0.8; var m := masks[j * N + i]; if v > m.r: m.r = v; m.g *= 1.0 - v; masks[j * N + i] = m
## Схема земли сверху: для карты и круга в углу экрана.
var map_tex: ImageTexture
const MAPN := 256
func map_r() -> float: return R + 14.0
func _map() -> void:
	var rows := []; rows.resize(MAPN); var mx := Mutex.new(); var mr := map_r(); var c0 := Color(look.base[0]).lerp(Color(look.base[1]), 0.45); var c1 := Color(look.path[1]); var c2 := Color(look.sec[1]).lerp(Color(look.sec[0]), 0.3); var cw := Color("1f5a6a"); var cl := Color("ff6a1e")
	await _parallel(MAPN, func(j: int) -> void:
		var b := PackedByteArray(); b.resize(MAPN * 4); var z := (float(j) / MAPN * 2.0 - 1.0) * mr
		for i in MAPN:
			var x := (float(i) / MAPN * 2.0 - 1.0) * mr; var m := mask(x, z); var h := height(x, z); var sh := clampf(0.72 + (h - height(x + 2.5, z + 2.5)) * 0.22, 0.35, 1.25); var c := c0.lerp(c2, m.g * 0.7).lerp(c1, m.r * 0.85) * sh; var r := sqrt(x * x + z * z)
			if h < water_y: c = cw.darkened(clampf((water_y - h) * 0.4, 0.0, 0.5))
			if h < lava_y: c = cl
			if r > R + 2.0: c = c.lerp(Color(0.05, 0.06, 0.1), clampf((r - R - 2.0) / 8.0, 0.0, 1.0))
			b[i * 4] = int(clampf(c.r, 0, 1) * 255.0); b[i * 4 + 1] = int(clampf(c.g, 0, 1) * 255.0); b[i * 4 + 2] = int(clampf(c.b, 0, 1) * 255.0); b[i * 4 + 3] = int(clampf((mr - r) / 3.0, 0.0, 1.0) * 255.0)
		mx.lock(); rows[j] = b; mx.unlock())
	var all := PackedByteArray(); for b: PackedByteArray in rows: all.append_array(b)
	map_tex = ImageTexture.create_from_image(Image.create_from_data(MAPN, MAPN, false, Image.FORMAT_RGBA8, all))

func height(x: float, z: float) -> float:
	var fx := clampf((x + HALF) / STEP, 0.0, N - 1.001); var fz := clampf((z + HALF) / STEP, 0.0, N - 1.001); var i := int(fx); var j := int(fz); fx -= i; fz -= j; var k := j * N + i
	return lerpf(lerpf(hs[k], hs[k + 1], fx), lerpf(hs[k + N], hs[k + N + 1], fx), fz)

func normal(x: float, z: float) -> Vector3:
	return Vector3(height(x - 0.8, z) - height(x + 0.8, z), 1.6, height(x, z - 0.8) - height(x, z + 0.8)).normalized()

func at(p: Vector2, up: float = 0.0) -> Vector3:
	return Vector3(p.x, height(p.x, p.y) + up, p.y)
## Место подальше от точек и ещё не занятое.
func pick_site(from: Array, near: float, far: float, busy: Dictionary, g: RandomNumberGenerator, kinds: Array = []) -> int:
	var best := -1; var bs := -1e9
	for i in (pois.site as Array).size():
		if busy.has(i): continue
		var p: Vector2 = pois.site[i].p; var d := 1e9
		for q: Vector2 in from: d = minf(d, p.distance_to(q))
		var sc := -absf(d - clampf(d, near, far)) + g.randf() * 14.0 + (18.0 if pois.site[i].k in kinds else 0.0); if sc > bs: bs = sc; best = i
	return best

func mask(x: float, z: float) -> Color:
	return masks[clampi(roundi((z + HALF) / STEP), 0, N - 1) * N + clampi(roundi((x + HALF) / STEP), 0, N - 1)]

func _terrain() -> void:
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var idx := PackedInt32Array(); v.resize(N * N); nn.resize(N * N); idx.resize((N - 1) * (N - 1) * 6); var w := 0
	for j in N:
		for i in N:
			var k := j * N + i; v[k] = Vector3(i * STEP - HALF, hs[k], j * STEP - HALF)
			var l := hs[k - 1] if i > 0 else hs[k]; var r := hs[k + 1] if i < N - 1 else hs[k]; var u := hs[k - N] if j > 0 else hs[k]; var d := hs[k + N] if j < N - 1 else hs[k]
			nn[k] = Vector3(l - r, 2.0 * STEP, u - d).normalized()
			if i < N - 1 and j < N - 1:
				idx[w] = k; idx[w + 1] = k + 1; idx[w + 2] = k + N; idx[w + 3] = k + 1; idx[w + 4] = k + N + 1; idx[w + 5] = k + N; w += 6
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_COLOR] = masks; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/terrain.gdshader"); mat.set_shader_parameter("ga", load("res://assets/textures/ground_a.png")); mat.set_shader_parameter("gb", load("res://assets/textures/ground_b.png"))
	for q: Array in [["base", "base_a", "base_b"], ["path", "path_a", "path_b"], ["rock", "rock_a", "rock_b"], ["sec", "sec_a", "sec_b"]]:
		mat.set_shader_parameter(q[1], Color(look[q[0]][0])); mat.set_shader_parameter(q[2], Color(look[q[0]][1]))
	mat.set_shader_parameter("base_ch", look.bch); mat.set_shader_parameter("path_ch", look.pch); mat.set_shader_parameter("sec_ch", look.sch); mat.set_shader_parameter("wet", look.wet); mat.set_shader_parameter("water_y", water_y)
	if look.has("crack"): mat.set_shader_parameter("crack_glow", Color(look.crack))
	if look.has("srough"): mat.set_shader_parameter("sec_rough", look.srough)
	mat.set_shader_parameter("sparkle", look.get("sparkle", 0.0))
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = mat; add_child(mi)
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; b.set_meta("ground", true); var cs := CollisionShape3D.new(); var hm := HeightMapShape3D.new();  hm.map_width = N; hm.map_depth = N; var hd := hs.duplicate(); if STEP != 1.0: for i in hd.size(): hd[i] /= STEP
	hm.map_data = hd; cs.shape = hm; cs.scale = Vector3.ONE * STEP;  b.add_child(cs); add_child(b)
	for liq: Array in [[water_y, "water"], [lava_y, "lava"]]:
		if liq[0] > -50.0:
			var p := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(HALF * 2.0 - 2.0, HALF * 2.0 - 2.0); pm.subdivide_width = 24; pm.subdivide_depth = 24; p.mesh = pm; p.position.y = liq[0]; var lm := ShaderMaterial.new(); lm.shader = load("res://shaders/%s.gdshader" % liq[1]); lm.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png")); p.material_override = lm; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p)

# ---------- Воздух, свет, небо ----------
func _atmosphere() -> void:
	var q: int = int(Save.opt("quality"))
	env = Environment.new(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/sky.gdshader")
	for k: Array in [["top", "top"], ["mid", "mid"], ["hor", "hor"], ["ground", "ground"], ["cloud_a", "ca"], ["cloud_b", "cb"], ["moon_col", "mcol"]]: sm.set_shader_parameter(k[0], Color(look[k[1]]))
	for k: String in ["clouds", "stars", "aurora", "moon"]: sm.set_shader_parameter(k, look[k])
	sm.set_shader_parameter("moon_dir", look.mdir); sm.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png"))
	var sky := Sky.new(); sky.sky_material = sm; sky.process_mode = Sky.PROCESS_MODE_QUALITY; sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY; env.sky = sky; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(look.amb); env.ambient_light_energy = look.amb_e; env.ambient_light_sky_contribution = 0.35
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = float(look.exp) * float(Save.opt("bright")); env.tonemap_white = 7.0
	env.adjustment_enabled = true; env.adjustment_saturation = look.sat; env.adjustment_contrast = 1.04
	env.fog_enabled = true; var thick := 5.5 if String(desc.get("omen", "")) == "fog" else 1.0; env.fog_light_color = Color(look.fog); env.fog_density = float(look.fog_d) * thick; env.fog_light_energy = 1.0; env.fog_sky_affect = 0.12; env.fog_aerial_perspective = 0.25; env.fog_height = -1.0; env.fog_height_density = 0.05
	env.glow_enabled = true; env.glow_intensity = 0.75; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN; env.set_glow_level(1, 0.6); env.set_glow_level(3, 1.0); env.set_glow_level(5, 0.7)
	env.ssao_enabled = q >= 1; env.ssao_radius = 1.4; env.ssao_intensity = 2.2; env.ssao_light_affect = 0.15
	env.ssil_enabled = q >= 3
	env.volumetric_fog_enabled = q >= 1; env.volumetric_fog_density = look.vfog; env.volumetric_fog_albedo = Color(look.valb); env.volumetric_fog_emission = Color(look.fog) * 0.16; env.volumetric_fog_length = 72.0; env.volumetric_fog_anisotropy = 0.45; env.volumetric_fog_ambient_inject = 0.4; env.volumetric_fog_sky_affect = 0.0
	env.sdfgi_enabled = q >= 3; env.sdfgi_use_occlusion = true; env.sdfgi_energy = 0.8
	env.ssr_enabled = q >= 3 and biome in ["swamp", "koschei"]
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.light_color = Color(look.sun); sun.light_energy = look.sun_e; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 95.0 if q >= 2 else 60.0; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if q >= 1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.shadow_blur = 1.4; sun.light_volumetric_fog_energy = 1.6; sun.directional_shadow_blend_splits = q >= 2
	var md: Vector3 = (look.mdir as Vector3).normalized(); md.y = maxf(md.y, 0.42); add_child(sun); sun.look_at_from_position(md * 50.0, Vector3.ZERO)
	RenderingServer.global_shader_parameter_set("rim_color", Color(look.rim)); RenderingServer.global_shader_parameter_set("wind", Vector4(0.8, 0.45, {"swamp": 0.7, "mines": 0.5, "burnt": 1.3, "koschei": 1.7, "hub": 0.8}[biome], 0))
	_ambient_fx()
## Кровавый месяц: небо, туман и свет краснеют.
var _red := -1.0
func set_moon(v: float) -> void:
	if absf(v - _red) < 0.01: return
	_red = v; var c := Color("ff4a3a"); sun.light_color = Color(look.sun).lerp(c, v * 0.8); env.fog_light_color = Color(look.fog).lerp(Color("5a1418"), v * 0.75); env.ambient_light_color = Color(look.amb).lerp(Color("a03a3a"), v * 0.6); (env.sky.sky_material as ShaderMaterial).set_shader_parameter("moon_col", Color(look.mcol).lerp(Color("ff2a1a"), v)); (env.sky.sky_material as ShaderMaterial).set_shader_parameter("hor", Color(look.hor).lerp(Color("7a1c1c"), v * 0.7))

func _ambient_fx() -> void:
	var t := {"swamp": ["p_soft", "8dffb0", 260, 0.09, Vector3(0.3, 0.15, 0.2), 0.8, 3.2], "mines": ["p_soft", "ffd9a0", 200, 0.045, Vector3(0.4, -0.05, 0.1), 0.4, 1.2], "burnt": ["p_soft", "ff8a30", 420, 0.07, Vector3(1.3, 1.4, 0.4), 1.2, 4.0], "koschei": ["p_snow", "eaf2ff", 1100, 0.075, Vector3(2.4, -2.4, 0.9), 0.8, 1.1], "hub": ["p_leaf", "ff9a3a", 90, 0.13, Vector3(1.1, -0.7, 0.4), 0.9, 1.0]}
	var a: Array = t[biome]; ambient = GPUParticles3D.new(); ambient.amount = a[2]; ambient.lifetime = 7.0; ambient.preprocess = 7.0; ambient.visibility_aabb = AABB(Vector3(-30, -15, -30), Vector3(60, 30, 60)); ambient.local_coords = false
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(24, 9, 24); pm.gravity = Vector3.ZERO; pm.direction = (a[4] as Vector3).normalized(); pm.initial_velocity_min = (a[4] as Vector3).length() * 0.6; pm.initial_velocity_max = (a[4] as Vector3).length() * 1.3; pm.spread = 25.0; pm.turbulence_enabled = true; pm.turbulence_noise_strength = a[5]; pm.turbulence_noise_scale = 3.0; pm.scale_min = 0.5; pm.scale_max = 1.5; pm.color = Color(a[1]); pm.angle_max = 360.0; pm.angular_velocity_max = 90.0
	var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.add_point(0.2, Color.WHITE); g.add_point(0.8, Color.WHITE); g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0)); var gt := GradientTexture1D.new(); gt.gradient = g; pm.color_ramp = gt; ambient.process_material = pm
	ambient.draw_pass_1 = Vfx.quad(a[3], a[0], Color.WHITE, a[6], biome != "koschei" and biome != "hub"); add_child(ambient)

func _process(_d: float) -> void:
	var c := get_viewport().get_camera_3d()
	if c and ambient: ambient.global_position = c.global_position

func lamp(p: Vector3, col: Color, e: float, rad: float, shadow: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = col; l.light_energy = e; l.omni_range = rad; l.omni_attenuation = 1.3; l.shadow_enabled = shadow and int(Save.opt("quality")) >= 2; l.distance_fade_enabled = true; l.distance_fade_begin = 42.0; l.distance_fade_length = 14.0; l.light_volumetric_fog_energy = 1.5; add_child(l); return l

# ---------- Окружение ----------
func _shape(model: String, how: String) -> Shape3D:
	var k := model + how
	if not _shape_cache.has(k):
		var m := Models.mesh_of(model)
		_shape_cache[k] = m.create_convex_shape(true, true) if how == "h" else m.create_trimesh_shape()
	return _shape_cache[k]

func solid(model: String, how: String, t: Transform3D, r: float = 0.5) -> void:
	var cs := CollisionShape3D.new()
	if how == "c":
		var c := CylinderShape3D.new(); c.radius = r * t.basis.get_scale().x; c.height = 9.0; cs.shape = c; cs.position = t.origin + Vector3(0, 4.0, 0)
	else: cs.shape = _shape(model, how); cs.transform = t
	var k := Vector2i(int((t.origin.x + 300.0) / 40.0), int((t.origin.z + 300.0) / 40.0))  # тела по клеткам: одно тело на сотни форм собирается слишком долго
	if not _bodies.has(k): _bodies[k] = []
	(_bodies[k] as Array).append(cs)
var _bodies := {}
## Собрать накопленные формы в неподвижные тела.
func _flush_bodies() -> void:
	for k: Vector2i in _bodies:
		var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0
		for cs: CollisionShape3D in _bodies[k]: b.add_child(cs)
		add_child(b)
	_bodies.clear()

func place(model: String, p: Vector3, yaw: float, s: float = 1.0, how: String = "h", r: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = Models.mesh_of(model); mi.material_override = prop_mat; mi.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p); add_child(mi)
	if kind == "stage": mi.visibility_range_end = 210.0; mi.visibility_range_end_margin = 14.0
	if how != "-": solid(model, how, mi.transform, 0.5)
	if r > 0.0: taken.append([Vector2(p.x, p.z), r])
	return mi
func _off_road(p: Vector2, w: float) -> bool:
	for s: Array in paths: if Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < w: return false
	return true
## Расставить по краю места: сколько, модель, доля радиуса, масштаб, столкновение, радиус препятствия. Лицом к середине.
func _around(c: Vector2, rr: float, n: int, model: String, sc: float, how: String, r: float, turn: float = 0.0, clear: float = 2.4) -> Array:
	var out := []; var a0 := rng.randf() * TAU
	if not Models.has(model): return out
	for i in n:
		for k in 5:
			var a := a0 + TAU * (i + k * 0.17 + rng.randf_range(-0.12, 0.12)) / n; var p := c + Vector2(cos(a), sin(a)) * rr * rng.randf_range(0.94, 1.08); var ok := _off_road(p, r + clear)
			for t: Array in taken: if ok and p.distance_to(t[0]) < r + t[1] + 0.3: ok = false; break
			if not ok: continue
			place(model, at(p, -0.06), atan2(c.x - p.x, c.y - p.y) + PI + turn + rng.randf_range(-0.18, 0.18), sc * rng.randf_range(0.93, 1.07), how, r); out.append(p); break
	return out
func _dress_sites() -> void:
	var fire := Color(look.fire_c); var ruin: String = "p_ruin_c" if biome == "burnt" else "p_ruin"; var wonder := true
	for s: Dictionary in pois.site:
		var c: Vector2 = s.p; var r: float = s.r
		match String(s.k):
			"camp":
				_around(c, r * 0.98, 3, "p_tent", 1.0, "t", 2.1); _around(c, r * 0.72, 3, "p_barrel", 1.0, "h", 0.5); _around(c, r * 0.95, 2, "p_banner", 1.0, "c", 0.3)
				var f := _around(c, r * 0.52, 1, "p_campfire", 1.0, "-", 0.9); for p: Vector2 in f: lamp(at(p, 1.0), fire, 4.2, 13.0, true); var fn := Vfx.fire_node(0.7, fire.lerp(Color("ff8a30"), 0.5)); add_child(fn); fn.position = at(p, 0.2)
			"village":
				_around(c, r * 1.12, 2, "h_izba_b", 0.95, "t", 4.2, PI); _around(c, r * 1.12, 1, "h_izba_a", 0.9, "t", 4.6, PI); _around(c, r * 0.8, 2, "p_cart", 1.0, "h", 1.1, 1.2); _around(c, r * 0.7, 3, "p_barrel", 1.0, "h", 0.5)
				for p: Vector2 in _around(c, r * 0.75, 2, "p_lamp", 1.05, "c", 0.3): lamp(at(p, 2.3), fire, 2.8, 11.0)
			"graves":
				_around(c, r * 0.92, 8, "p_grave_a", 1.0, "h", 0.5, 0.0, 1.2); _around(c, r * 0.68, 5, "p_grave_b", 1.0, "h", 0.5, 0.0, 1.2); lamp(at(c, 0.8), Color("6dffb4"), 1.6, 12.0)
			"stones":
				_around(c, r * 0.8, 7, "p_menhir", 1.0, "h", 0.8, 0.0, 1.0); lamp(at(c, 1.4), Color(look.rim), 2.4, 12.0)
			"ruins":
				_around(c, r * 1.0, 2, ruin, 1.0, "t", 3.2, 0.0, 1.5); _around(c, r * 0.85, 3, "p_pillar" if biome == "koschei" else "p_menhir", 0.9, "h", 0.8)
				if wonder: wonder = false; _around(c, r * 1.35, 1, "p_giant", 1.0, "t", 4.5, 0.0, 1.0)
			"work":
				match biome:
					"mines": _around(c, r * 0.95, 2, "p_frame", 1.0, "t", 1.6, PI * 0.5); _around(c, r * 0.7, 3, "p_cart", 1.0, "h", 1.1); _around(c, r * 1.1, 1, "p_mill", 1.0, "t", 3.4)
					"koschei": _around(c, r * 0.95, 2, "p_wall", 1.0, "t", 2.2); _around(c, r * 0.95, 1, "p_ribs", 1.2, "t", 2.4)
					_: _around(c, r * 1.15, 1, "p_mill", 1.0, "t", 3.6); _around(c, r * 0.75, 3, "p_barrel", 1.0, "h", 0.5); _around(c, r * 0.85, 2, "p_cart", 1.0, "h", 1.1)

func _props() -> void:
	var hash := {}
	for t: Array in taken: _occupy(hash, t[0], t[1])
	for row: Array in PROPS[biome]:
		var model: String = row[0]; var cnt: int = row[1]; var gap: float = row[2]; var where: String = row[7]
		if kind == "boss":
			if where == "o": cnt = int(cnt * (0.3 if row[5] > 0.0 else 0.45))
		elif kind == "stage": cnt = int(cnt * (2.5 if where != "e" else 1.9))
		var xs: Array[Transform3D] = []; var tries := cnt * 9
		while xs.size() < cnt and tries > 0:
			tries -= 1
			var a := rng.randf() * TAU; var rr := sqrt(rng.randf()) * (R + 3.0) if where != "e" else rng.randf_range(R + 4.0, R + 15.0); var p := Vector2(cos(a), sin(a)) * rr; var sc := rng.randf_range(row[3], row[4]); var rad: float = maxf(row[5] * sc, 0.25)
			var m := mask(p.x, p.y); var h := height(p.x, p.y)
			if where == "o" and (m.r > 0.35 and row[5] > 0.0 or h < water_y + 0.1 or h < lava_y + 0.6): continue
			if where == "p" and (m.r < 0.02 or m.r > 0.3 or h < water_y + 0.15 or h < lava_y + 0.6): continue # у самой тропы
			if where == "f" and (h > water_y - 0.25 or h < water_y - 1.6): continue # на воде
			if where == "w" and (h > water_y + 0.35 or h < water_y - 0.55): continue
			if kind == "boss" and where != "e" and rr < (41.0 if row[5] > 0.0 else 9.0): continue
			if kind == "hub" and where != "e" and rr < 11.0: continue
			var ok := true
			if where != "e":
				for f: Array in flats:
					if kind == "stage" and p.distance_to(f[0]) < float(f[1]) + rad * 0.8 and (row[5] > 0.0 or f[1] > 5.0): ok = false; break
				if ok and where != "f" and normal(p.x, p.y).y < 0.78: ok = false
			if not ok or _blocked(hash, p, gap * 0.5 + rad * 0.5): continue
			_occupy(hash, p, gap * 0.5)
			var b := Basis(Vector3.UP, rng.randf() * TAU)
			if row[5] == 0.0 or row[6] == "h": var nn := normal(p.x, p.y).lerp(Vector3.UP, 0.4).normalized(); b = Basis(Quaternion(Vector3.UP, nn)) * b
			if where == "f": h = water_y + 0.02 + 0.06 * sc; b = Basis(Vector3.UP, a * 7.0)
			var t := Transform3D(b.scaled(Vector3.ONE * sc), Vector3(p.x, h - 0.06 * sc, p.y)); xs.append(t)
			if row[6] != "-":
				solid(model, row[6], t, row[5])
			if row[5] > 0.0 and where != "e": taken.append([p, rad])
			if model == "p_crystal_a" and xs.size() <= 9: lamp(t.origin + Vector3(0, 2.0 * sc, 0), Color("3dffb0"), 1.6, 9.0 * sc)
			if model == "p_mush_big" and xs.size() <= 12: lamp(t.origin + Vector3(0, 2.6 * sc, 0), Color("3fd6c8"), 1.5, 7.0 * sc)
			if model == "p_lavarock" and xs.size() <= 12: lamp(t.origin + Vector3(0, 0.9 * sc, 0), Color("ff7a26"), 1.3, 6.5 * sc)
			if model.begins_with("p_totem"): lamp(t.origin + Vector3(0, 1.9 * sc, 0), Color(look.fire_c), 1.1, 6.0 * sc)
			if model == "p_ice_a" and xs.size() <= 7: lamp(t.origin + Vector3(0, 1.8 * sc, 0), Color("6fb8ff"), 1.3, 8.0 * sc)
			if model == "p_pillar": lamp(t.origin + Vector3(0, 5.0 * sc, 0), Color("b26bff"), 2.2, 11.0)
		_multi(model, xs, prop_mat, row[5] == 0.0)
	if kind == "stage":
		var li := 0
		for s: Array in paths: # фонари вдоль тропы
			li += 1; if li % 2 == 0: continue
			var p: Vector2 = (s[0] as Vector2).lerp(s[1], 0.5) + ((s[1] as Vector2) - (s[0] as Vector2)).orthogonal().normalized() * 3.4
			if height(p.x, p.y) > maxf(water_y, lava_y) + 0.2:
				var yaw := rng.randf() * TAU; place("p_lamp", at(p, -0.05), yaw, 1.05, "c"); lamp(at(p) + Basis(Vector3.UP, yaw) * Vector3(0.68, 2.15, 0), Color(look.fire_c), 2.4, 10.0)
	_flush_bodies()

func _blocked(h: Dictionary, p: Vector2, r: float) -> bool:
	var c := Vector2i((p / 6.0).floor())
	for y in range(-1, 2):
		for x in range(-1, 2):
			for q: Array in h.get(c + Vector2i(x, y), []):
				if p.distance_to(q[0]) < r + q[1]: return true
	return false
func _occupy(h: Dictionary, p: Vector2, r: float) -> void:
	(h.get_or_add(Vector2i((p / 6.0).floor()), []) as Array).append([p, r])

func _multi(model: String, xs: Array[Transform3D], mat: Material, small: bool) -> void:
	var cells := {}; var q: int = int(Save.opt("quality")); var cs := 48.0 if small else 64.0
	for t in xs: (cells.get_or_add(Vector2i(int((t.origin.x + 300.0) / cs), int((t.origin.z + 300.0) / cs)), []) as Array).append(t)
	for c: Vector2i in cells:
		var a: Array = cells[c]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Models.mesh_of(model); mm.instance_count = a.size()
		for i in a.size(): mm.set_instance_transform(i, a[i])
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat
		if small: mi.visibility_range_end = [55.0, 70.0, 85.0, 105.0][q]; mi.visibility_range_end_margin = 8.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif kind == "stage": mi.visibility_range_end = [150.0, 190.0, 240.0, 320.0][q]; mi.visibility_range_end_margin = 14.0
		add_child(mi)

# ---------- Трава ----------
func _tuft(flower: bool) -> ArrayMesh:
	var r := RandomNumberGenerator.new(); r.seed = 5; var v := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var nn := PackedVector3Array()
	for b in 9:
		var a := b * 2.4 + r.randf() * 0.5; var o := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.02, 0.24); var h := r.randf_range(0.28, 0.62); var w := r.randf_range(0.022, 0.036); var s := Vector3(-sin(a), 0, cos(a)) * w; var l := Vector3(cos(a), 0, sin(a)) * h * r.randf_range(0.2, 0.55)
		var p := [o - s, o + s, o + l * 0.4 + Vector3(0, h * 0.55, 0) - s * 0.75, o + l * 0.4 + Vector3(0, h * 0.55, 0) + s * 0.75, o + l + Vector3(0, h, 0)]
		for k: int in [0, 1, 2, 1, 3, 2, 2, 3, 4]: v.append(p[k]); u.append(Vector2(0, [0.0, 0.0, 0.55, 0.55, 1.0][k])); c.append(Color.WHITE); nn.append(Vector3(0, 1, 0))
	if flower:
		var col := Color({"swamp": "7affe0", "mines": "3dffb0", "burnt": "ff7a2a", "koschei": "a8d8ff", "hub": "ffd23f"}[biome])
		for f in 3:
			var o2 := Vector3(r.randf_range(-0.22, 0.22), r.randf_range(0.42, 0.66), r.randf_range(-0.22, 0.22))
			for k in 5: var a2 := k * TAU / 5.0; var d := Vector3(cos(a2), 0.25, sin(a2)) * 0.075; var e := Vector3(-sin(a2), 0, cos(a2)) * 0.032; for q: Vector3 in [o2, o2 + d - e, o2 + d + e]: v.append(q); u.append(Vector2(2, 0.8)); c.append(col); nn.append(Vector3(0, 1, 0))
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

func _grass() -> void:
	var q: int = int(Save.opt("quality")); var dens: float = look.g_n * [0.3, 0.6, 0.9, 1.3][q]
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/grass.gdshader"); mat.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png")); mat.set_shader_parameter("col_low", Color(look.g_low)); mat.set_shader_parameter("col_high", Color(look.g_high)); mat.set_shader_parameter("col_alt", Color(look.g_alt)); mat.set_shader_parameter("fade_end", [36.0, 46.0, 58.0, 78.0][q])
	var ms := [_tuft(false), _tuft(true)]; var step := 16; var lim := int(R + 14.0); var cells: Array[Vector2i] = []
	for cz in range(-lim, lim, step): for cx in range(-lim, lim, step): if Vector2(cx + 8, cz + 8).length() <= lim + 6: cells.append(Vector2i(cx, cz))
	var out := []; out.resize(cells.size()); var mx := Mutex.new(); var sd := int(desc.seed) + 9
	await _parallel(cells.size(), func(ci: int) -> void:
		var g := RandomNumberGenerator.new(); g.seed = sd + ci * 131; var cx := cells[ci].x; var cz := cells[ci].y; var b0 := PackedFloat32Array(); var b1 := PackedFloat32Array(); var cnt := int(step * step * 1.9 * dens)
		for i in cnt:
			var x := cx + g.randf() * step; var z := cz + g.randf() * step; var r1 := g.randf(); var yw := g.randf() * TAU; var fl := g.randf(); var m := mask(x, z); var h := height(x, z)
			if m.r > 0.3 + r1 * 0.35 or h < maxf(water_y - 0.05, lava_y + 0.9): continue
			if biome in ["mines", "koschei"] and m.g > 0.4: continue
			if n2.get_noise_2d(x * 1.4, z * 1.4) < -0.12 + (r1 - 0.5) * 0.3: continue
			var s: float = (0.75 + r1 * 0.75) * look.g_h * 1.25; var co := cos(yw) * s; var si := sin(yw) * s; var row := PackedFloat32Array([co, 0, si, x, 0, s, 0, h - 0.03, -si, 0, co, z])
			if fl < 0.09: b1.append_array(row)
			else: b0.append_array(row)
		mx.lock(); out[ci] = [b0, b1]; mx.unlock())
	for bufs: Array in out:
		for k in 2:
			var buf: PackedFloat32Array = bufs[k]
			if buf.is_empty(): continue
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = ms[k]; mm.instance_count = buf.size() / 12; mm.buffer = buf
			var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = [44.0, 54.0, 68.0, 88.0][q]; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(mi)

# ---------- Сетка путей ----------
func _grid() -> void:
	grid.region = Rect2i(0, 0, GN, GN); grid.cell_size = Vector2(CELL, CELL); grid.offset = Vector2(-HALF + CELL * 0.5, -HALF + CELL * 0.5); grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grid.update()
	for j in GN:
		for i in GN:
			var x := -HALF + (i + 0.5) * CELL; var z := -HALF + (j + 0.5) * CELL
			if x * x + z * z > (R + 5.0) * (R + 5.0) or height(x, z) < lava_y + 0.35 or normal(x, z).y < 0.62: grid.set_point_solid(Vector2i(i, j))
	for t: Array in taken:
		var p: Vector2 = t[0]; var r: float = t[1] + 0.35; var c0 := cell(p - Vector2(r, r)); var c1 := cell(p + Vector2(r, r))
		for j in range(c0.y, c1.y + 1):
			for i in range(c0.x, c1.x + 1):
				if grid.is_in_bounds(i, j) and grid.get_point_position(Vector2i(i, j)).distance_to(p) < r + 0.5: grid.set_point_solid(Vector2i(i, j))

## Закрывает клетки, где по физике не поместится игрок: камни бывают шире своей отметки.
func refine(sp: PhysicsDirectSpaceState3D) -> void:
	var q := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.42; c.height = 1.5; q.shape = c; q.collision_mask = 1
	for j in GN:
		for i in GN:
			var k := Vector2i(i, j); if grid.is_point_solid(k): continue
			var p := grid.get_point_position(k); q.transform = Transform3D(Basis(), Vector3(p.x, height(p.x, p.y) + 1.5, p.y))
			for hit in sp.intersect_shape(q, 2): if not (hit.collider as Node).has_meta("ground"): grid.set_point_solid(k); break
	_flood()
## Закрытые карманы не в счёт: пути и враги держатся земли, куда можно дойти от начала.
var pockets := 0
func _flood() -> void:
	var seen := PackedByteArray(); seen.resize(GN * GN); var s := _near(cell(pois.spawn)); if s.x < 0: return
	var q: Array[Vector2i] = [s]; seen[s.y * GN + s.x] = 1; var h := 0
	while h < q.size():
		var c := q[h]; h += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n := c + d
			if n.x < 0 or n.y < 0 or n.x >= GN or n.y >= GN or seen[n.y * GN + n.x] == 1 or grid.is_point_solid(n): continue
			seen[n.y * GN + n.x] = 1; q.append(n)
	pockets = 0
	for y in GN: for x in GN: if seen[y * GN + x] == 0 and not grid.is_point_solid(Vector2i(x, y)): grid.set_point_solid(Vector2i(x, y)); pockets += 1

func cell(p: Vector2) -> Vector2i: return Vector2i(int((p.x + HALF) / CELL), int((p.y + HALF) / CELL))
func walkable(p: Vector2) -> bool:
	var c := cell(p); return grid.is_in_boundsv(c) and not grid.is_point_solid(c)
func line_clear(a: Vector2, b: Vector2) -> bool:
	var d := a.distance_to(b); var n := int(d / 1.4) + 1
	for i in range(1, n):
		if not walkable(a.lerp(b, float(i) / n)): return false
	return true
func path(a: Vector2, b: Vector2) -> PackedVector2Array:
	var ca := _near(cell(a)); var cb := _near(cell(b))
	if ca.x < 0 or cb.x < 0: return PackedVector2Array()
	return grid.get_point_path(ca, cb, true)
func _near(c: Vector2i) -> Vector2i:
	for r in 6:
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) == r and grid.is_in_bounds(c.x + x, c.y + y) and not grid.is_point_solid(c + Vector2i(x, y)): return c + Vector2i(x, y)
	return Vector2i(-1, -1)
## Случайная точка для появления врага на кольце вокруг центра.
func spawn_point(c: Vector3, rmin: float, rmax: float, g: RandomNumberGenerator) -> Vector3:
	for i in 24:
		var a := g.randf() * TAU; var r := g.randf_range(rmin, rmax); var p := Vector2(c.x + cos(a) * r, c.z + sin(a) * r)
		if p.length() < R and walkable(p): return at(p)
	return at(pois.get("portal", Vector2.ZERO))

# ---------- Застава ----------
func _hub() -> void:
	var c := func(x: float, z: float, r: float) -> void: taken.append([Vector2(x, z), r])
	place("h_tree", at(Vector2(0, 0.5)), 0.0, 1.0, "-"); solid("", "c", Transform3D(Basis(), at(Vector2(0, 0.5))), 1.5); c.call(0, 0.5, 2.2)
	lamp(at(Vector2(0, 0.5), 5.0), Color("ffb050"), 5.0, 17.0, true); lamp(at(Vector2(0, -1.2), 2.0), Color("ff8a30"), 2.5, 7.0)
	place("h_izba_a", at(Vector2(-19, -9)), PI * 0.5 + PI + 0.25, 1.0, "t", 5.0); place("h_izba_b", at(Vector2(18.5, -10)), PI * 0.5 - 0.3, 1.0, "t", 4.5); place("h_izba_b", at(Vector2(-17, 13)), PI * 1.5 - 0.35, 1.05, "t", 4.5); place("h_izba_a", at(Vector2(17, 15)), PI * 0.5 + 0.4, 0.95, "t", 5.0)
	place("h_forge", at(Vector2(-13.5, 1.5)), -PI * 0.5, 1.1, "t", 2.4); lamp(at(Vector2(-14.5, 1.5), 1.8), Color("ff7a26"), 4.0, 9.0, true)
	place("p_wagon", at(Vector2(12.5, 0.5)), PI * 0.5, 1.05, "t", 2.6); lamp(at(Vector2(11.0, 0.5), 2.6), Color("ffc05a"), 3.0, 8.0)
	place("h_board", at(Vector2(6.5, -12.0)), PI - 0.35, 1.0, "t", 1.8); lamp(at(Vector2(6.5, -12.0), 3.0) + Vector3(0, 0, 1), Color("ffc05a"), 2.0, 7.0)
	place("p_portal", at(pois.portal), PI, 1.15, "t", 0.0); lamp(at(pois.portal, 2.6), Color("4ff2e2"), 4.0, 13.0)
	place("h_tower", at(Vector2(-9.5, -23)), 0.2, 1.0, "t", 2.4); place("h_tower", at(Vector2(9.5, -23.5)), -0.2, 1.0, "t", 2.4)
	place("p_well", at(Vector2(-6.5, 11.5)), 0.4, 1.0, "h", 1.4); place("p_campfire", at(Vector2(6.5, 9.5)), 0.0, 1.1, "-", 1.2); lamp(at(Vector2(6.5, 9.5), 1.0), Color("ff8a30"), 4.0, 11.0, true); pois["campfire"] = Vector2(6.5, 9.5)
	for q: Array in [[8.6, 11.2, 0.9], [4.4, 11.0, -0.9], [6.6, 6.9, 0.05]]: place("p_log", at(Vector2(q[0], q[1])), q[2], 0.7, "t")
	for q: Array in [[-10, 6], [-9.2, 6.7], [15.5, -3.6], [14.8, 4.4], [-16.5, 5.4]]: place("p_barrel", at(Vector2(q[0], q[1])), rng.randf() * 6.0, 1.0, "h", 0.5)
	for q: Array in [[-5, -8], [5, -6.5], [-10.5, 13.5], [11.5, 11.5], [0.0, 17.0], [-11, -7.5]]: place("p_lamp", at(Vector2(q[0], q[1])), rng.randf() * TAU, 1.05, "c"); lamp(at(Vector2(q[0], q[1]), 2.3), Color("ffb860"), 2.6, 9.5)
	for i in 46: # частокол с проёмом под врата
		var a := TAU * i / 46.0; var p := Vector2(sin(a), -cos(a)) * 29.5
		if absf(angle_difference(a, 0.0)) < 0.3: continue
		place("h_palisade", at(p, -0.1), -a, 1.0, "h", 1.5)
	pois["npc_bear"] = Vector2(-11.0, 2.8); pois["npc_bayun"] = Vector2(10.2, 0.4); pois["npc_yaga"] = Vector2(-8.8, -9.0); pois["npc_fox"] = Vector2(8.2, 13.6); pois["tree"] = Vector2(0, -2.0); pois["board"] = Vector2(6.1, -11.0)
	pois["dummy"] = [Vector2(20.5, 1.2), Vector2(22.5, 4.6), Vector2(20.8, 8.0)]; pois["range"] = Vector2(14.6, 7.0)
	for q: Array in [["p_pumpkins", -13.0, -5.6, 0.3], ["p_pumpkins", 15.6, 3.0, 2.2], ["p_pumpkins", 9.4, -13.2, 1.1], ["p_pumpkins", -13.4, 10.0, 4.0], ["p_stump_g", -4.6, 14.2, 0.5], ["p_stump_g", 12.8, 17.4, 2.0], ["p_tools", -11.6, -0.6, 1.4], ["p_fence", 16.4, 11.6, 0.8], ["p_fence", -20.6, 6.6, 1.6]]: place(q[0], at(Vector2(q[1], q[2])), q[3], 1.0, "-")
	for q: Vector2 in pois.dummy: c.call(q.x, q.y, 0.9)
	place("p_lamp", at(Vector2(18.6, -1.6)), 0.0, 1.05, "c"); lamp(at(Vector2(18.6, -1.6), 2.3), Color("ffb860"), 2.6, 9.5)
	for q: Vector2 in [pois.npc_bear, pois.npc_bayun, pois.npc_yaga, pois.npc_fox]: c.call(q.x, q.y, 1.0)
