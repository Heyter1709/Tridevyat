extends Node
## Звук: короткие звуки из пула и музыка с плавной сменой.
var _s := {}
var _p2: Array[AudioStreamPlayer] = []
var _p3: Array[AudioStreamPlayer3D] = []
var _i2 := 0
var _i3 := 0
var _last := {}
var mus: Array[AudioStreamPlayer] = []
var drum: AudioStreamPlayer
var cur := ""
var heat := 0.0        ## 0 тишина, 1 бой: громкость боевых барабанов
var _heat := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14: var p := AudioStreamPlayer.new(); p.bus = "SFX"; add_child(p); _p2.append(p)
	for i in 30: var p := AudioStreamPlayer3D.new(); p.bus = "SFX"; p.unit_size = 9.0; p.max_distance = 75.0; p.attenuation_filter_cutoff_hz = 9000.0; p.attenuation_filter_db = -14.0; add_child(p); _p3.append(p)
	for i in 2: var p := AudioStreamPlayer.new(); p.bus = "Music"; p.volume_db = -60.0; add_child(p); mus.append(p)
	drum = AudioStreamPlayer.new(); drum.bus = "Music"; drum.volume_db = -60.0; add_child(drum)
	amb = AudioStreamPlayer.new(); amb.bus = "SFX"; amb.volume_db = -60.0; add_child(amb)
	apply_volumes()

func apply_volumes() -> void:
	for q: Array in [["Master", "master"], ["Music", "music"], ["SFX", "sfx"], ["Voice", "voice"]]:
		var i := AudioServer.get_bus_index(q[0]); var v := float(Save.opt(q[1])); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001))); AudioServer.set_bus_mute(i, v < 0.005)
	if is_instance_valid(Talk) and Talk.is_node_ready(): Talk.volume()

## У частых звуков несколько вариантов: имя, имя_1, имя_2. Берём любой, кроме прошлого.
var _var := {}
func pick(n: String) -> AudioStream:
	if not _var.has(n):
		var l := [n]; for i in range(1, 4): if ResourceLoader.exists("res://assets/audio/%s_%d.wav" % [n, i]): l.append("%s_%d" % [n, i])
		_var[n] = [l, 0]
	var q: Array = _var[n]; var k: int = (q[0] as Array).size()
	if k > 1: q[1] = (int(q[1]) + 1 + randi() % (k - 1)) % k
	return stream(q[0][q[1]])
func stream(n: String) -> AudioStream:
	if not _s.has(n):
		var p := "res://assets/audio/%s.%s" % [n, "ogg" if n.begins_with("mus_") or n.begins_with("amb_") else "wav"]; _s[n] = load(p) if ResourceLoader.exists(p) else null
	return _s[n]

func play(n: String, vol: float = 0.0, pitch: float = 1.0, vary: float = 0.05) -> void:
	var s := pick(n); if s == null: return
	var p := _p2[_i2]; _i2 = (_i2 + 1) % _p2.size(); p.stream = s; p.volume_db = vol; p.pitch_scale = maxf(pitch * randf_range(1.0 - vary, 1.0 + vary), 0.05); p.play()

func at(n: String, pos: Vector3, vol: float = 0.0, pitch: float = 1.0, vary: float = 0.08) -> void:
	var s := pick(n); if s == null: return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(n, -1000)) < 35: return  # толпа не должна сливаться в гул
	var c := get_viewport().get_camera_3d()
	if c and c.global_position.distance_squared_to(pos) > 5600.0: return
	_last[n] = now; var p := _p3[_i3]; _i3 = (_i3 + 1) % _p3.size(); p.stream = s; p.global_position = pos; p.volume_db = vol; p.pitch_scale = maxf(pitch * randf_range(1.0 - vary, 1.0 + vary), 0.05); p.play()

## У каждой земли две темы: своя и родственная, они сменяют друг друга.
const KIN := {"swamp": "dno", "mines": "kapishche", "burnt": "rifei", "koschei": "nav", "steppe": "iriy", "rifei": "steppe", "luko": "prival", "nav": "swamp", "dno": "luko", "iriy": "luko", "kapishche": "burnt", "hub": "prival", "prival": "hub"}
## Фонк вожаков.
const PHONK := {"izbushka": "ph_drift", "solovey": "ph_drift", "poloz": "ph_podzem", "liho": "ph_podzem", "morskoy": "ph_podzem", "gorynych": "ph_montag", "zhar": "ph_montag", "chudo": "ph_montag", "yasher": "ph_drift", "viy": "ph_idol", "idolishe": "ph_idol", "koschei": "ph_koschei"}
const FIGHT := ["bat1", "bat2", "bat3", "boss"]   ## врата и Арена
var land := ""                 ## тема этой земли
var _age := 0.0
func theme(n: String) -> void: land = n; music(n)
func boss_music(type: String) -> void:
	if not cur.begins_with("ph_"): music(PHONK.get(type, "ph_drift")); mus[0].volume_db = -8.0 # бьёт сразу, без разгона
## Что сейчас должно играть: бой у врат и волны Арены перебивают тему земли.
func _choose(dt: float) -> void:
	_age += dt
	if land == "" or cur.begins_with("ph_") or Game.world == null or not Game.world.ready_go: return
	var w := Game.world; var o: Dictionary = w.obj; var war := false; var k := int(w.desc.get("seed", 0)) % 97
	if w.desc.kind == "stage": war = int(o.get("act", 0)) == 3 and not w.portal_open or o.get("k", "") == "arena" and int(o.get("act", 0)) == 1 and float(o.get("rest", 0.0)) <= 0.0
	if war: music(FIGHT[(k + int(o.get("n", 0)) if o.get("k", "") == "arena" else k) % FIGHT.size()])
	elif cur in FIGHT: music(land)
	elif _age > 150.0 and _heat < 0.4: music(KIN.get(land, land) if cur == land else land)
func music(n: String) -> void:
	if n == cur: return
	_age = 0.0; if n == "": land = ""
	cur = n; mus.reverse(); var s := stream("mus_" + n) if n != "" else null
	drum.stop(); _heat = 0.0
	if s:
		mus[0].stream = s; mus[0].volume_db = -50.0; mus[0].play()
		var d := stream("mus_%s_d" % n)
		if d: drum.stream = d; drum.play()  # тот же темп и та же длина: слой не расходится с темой

## Земля: её фоновый шум и её эхо.
var amb: AudioStreamPlayer
## Голос погоды: дождь и ветер звучат поверх фона земли. r от 0 до 1.
var _air := {}
func air(k: String, r: float) -> void:
	if not _air.has(k):
		if r <= 0.0: return
		var s := stream("amb_" + k); if s == null: return
		var p := AudioStreamPlayer.new(); p.stream = s; p.bus = amb.bus; p.volume_db = -60.0; add_child(p); p.play(randf() * s.get_length()); _air[k] = [p, 0.0]
	_air[k][1] = r
var _amb := ""
const ECHO := {"mines": [0.75, 0.26, 0.35], "koschei": [0.85, 0.17, 0.5], "swamp": [0.45, 0.06, 0.7], "burnt": [0.4, 0.05, 0.6], "hub": [0.35, 0.04, 0.7], "steppe": [0.3, 0.03, 0.6], "rifei": [0.8, 0.2, 0.4], "luko": [0.4, 0.05, 0.6], "baikal": [0.55, 0.08, 0.55], "nav": [0.9, 0.24, 0.45], "dno": [0.85, 0.2, 0.75], "iriy": [0.4, 0.06, 0.5], "kapishche": [0.7, 0.16, 0.55]}
func place(biome: String) -> void:
	if _amb == biome: return
	_amb = biome; var s := stream("amb_" + biome) if biome != "" else null; amb.stop(); amb.volume_db = -50.0
	if s: amb.stream = s; amb.play()
	var i := AudioServer.get_bus_index("SFX")
	if AudioServer.get_bus_effect_count(i) > 0: var r := AudioServer.get_bus_effect(i, 0) as AudioEffectReverb; var e: Array = ECHO.get(biome, [0.3, 0.0, 0.7]); r.room_size = e[0]; r.wet = e[1]; r.damping = e[2]
func _process(dt: float) -> void:
	if _amb != "": amb.volume_db = move_toward(amb.volume_db, -9.0 - 6.0 * _heat, dt * 20.0)
	for k: String in _air:
		var p: AudioStreamPlayer = _air[k][0]; var g: float = _air[k][1]; p.volume_db = move_toward(p.volume_db, linear_to_db(maxf(g, 0.001)) - 7.0 - 4.0 * _heat, dt * 22.0)
		if g <= 0.0 and p.volume_db < -55.0: p.stop()
		elif g > 0.0 and not p.playing: p.play()
	_choose(dt); mus[0].volume_db = move_toward(mus[0].volume_db, (-1.5 if cur.begins_with("ph_") else -3.0) if cur != "" else -60.0, dt * 28.0); mus[1].volume_db = move_toward(mus[1].volume_db, -60.0, dt * 24.0)
	if mus[1].volume_db <= -58.0 and mus[1].playing: mus[1].stop()
	_heat = move_toward(_heat, heat, dt * 0.35); drum.volume_db = linear_to_db(maxf(_heat * 0.75, 0.001))
