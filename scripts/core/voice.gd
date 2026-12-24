extends Node
## Голоса героев: реплика звучит из уст чура и показывается строкой внизу экрана.
var _p: Array[AudioStreamPlayer3D] = []
var _me: AudioStreamPlayer
var _me2: AudioStreamPlayer
var _bp: AudioStreamPlayer3D
var _i := 0
var _last := {}
signal said(who: String, text: String, col: Color)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 4: var p := AudioStreamPlayer3D.new(); p.bus = "Voice"; p.unit_size = 12.0; p.max_distance = 60.0; p.attenuation_filter_cutoff_hz = 12000.0; add_child(p); _p.append(p)
	_me = AudioStreamPlayer.new(); _me.bus = "Voice"; add_child(_me); _me2 = AudioStreamPlayer.new(); _me2.bus = "Voice"; add_child(_me2)
	_bp = AudioStreamPlayer3D.new(); _bp.bus = "Voice"; _bp.unit_size = 34.0; _bp.max_distance = 220.0; _bp.volume_db = 5.0; _bp.attenuation_filter_cutoff_hz = 14000.0; add_child(_bp)
func lines(cls: String, k: String) -> Array:
	return (Lines.HERO.get(cls, {}) as Dictionary).get(k, [])
func file(cls: String, k: String, i: int) -> String: return "res://assets/voice/%s_%s_%d.wav" % [cls, k, i]
func say(h: Hero, k: String) -> bool:
	if k.begins_with("sp_"): k = "cast" # заговоры у каждого героя звучат его собственными словами
	var l := lines(h.cls, k)
	if l.is_empty(): return false
	var key := h.cls + k; var i := randi() % l.size()
	if l.size() > 1 and i == int(_last.get(key, -1)): i = (i + 1) % l.size()
	_last[key] = i; var path := file(h.cls, k, i); var mine := h.peer == Net.me(); var c := get_viewport().get_camera_3d()
	if not mine and c and c.global_position.distance_to(h.global_position) > 55.0: return false
	if ResourceLoader.exists(path):
		var s: AudioStream = load(path)
		if mine: _me.stream = s; _me.volume_db = 1.0; _me.play()
		else: var p := _p[_i]; _i = (_i + 1) % _p.size(); p.stream = s; p.global_position = h.eye(); p.volume_db = 3.0; p.play()
	said.emit(h.hname, String(l[i]), Data.CLASSES[h.cls].b); return true
## Вздох или стон героя: настоящие записи, мужские и женские.
func grunt(h: Hero, k: String, vol: float = 0.0) -> void:
	var s := Sfx.stream("%s_%s%d" % [k, "f" if h.cls in ["witch", "ranger"] else "m", randi() % (4 if k == "ow" else 3)]); if s == null: return
	if h.peer == Net.me(): _me2.stream = s; _me2.volume_db = vol; _me2.pitch_scale = randf_range(0.95, 1.05); _me2.play()
	else: var p := _p[_i]; _i = (_i + 1) % _p.size(); p.stream = s; p.global_position = h.eye(); p.volume_db = vol + 2.0; p.play()
var _bl := -99.0
var _bi := {}
## Речь вожака: слышна по всему полю боя, с подписью.
func boss(b: Enemy, i: int = -1) -> void:
	var l: Array = Lines.BOSS.get(b.type, []); var now := Time.get_ticks_msec() / 1000.0; if l.is_empty() or now - _bl < 6.0: return
	if i < 0: i = (int(_bi.get(b.type, -1)) + 1) % l.size()
	_bl = now; _bi[b.type] = i; var path := "res://assets/voice/boss_%s_%d.wav" % [b.type, i]
	if ResourceLoader.exists(path): _bp.stream = load(path); _bp.global_position = b.center(); _bp.play()
	said.emit(String(b.def.name), String(l[i]), (b.def.blood as Color).lightened(0.35))
## Проба голоса в окне героев.
func sample(cls: String) -> void:
	var path := file(cls, "abil", randi() % lines(cls, "abil").size())
	if ResourceLoader.exists(path): _me.stream = load(path); _me.play()
