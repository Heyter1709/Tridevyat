extends Node
## Голоса героев: реплика звучит из уст чура и показывается строкой внизу экрана.
var _p: Array[AudioStreamPlayer3D] = []
var _me: AudioStreamPlayer
var _i := 0
var _last := {}
signal said(who: String, text: String, col: Color)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 4: var p := AudioStreamPlayer3D.new(); p.bus = "Voice"; p.unit_size = 12.0; p.max_distance = 60.0; p.attenuation_filter_cutoff_hz = 12000.0; add_child(p); _p.append(p)
	_me = AudioStreamPlayer.new(); _me.bus = "Voice"; add_child(_me)
func lines(cls: String, k: String) -> Array:
	if k.begins_with("sp_"): return Lines.SPELL.get(k.substr(3), [])
	return (Lines.HERO.get(cls, {}) as Dictionary).get(k, [])
func file(cls: String, k: String, i: int) -> String: return "res://assets/voice/%s_%s_%d.wav" % [cls, k, i]
func say(h: Hero, k: String) -> bool:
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
## Проба голоса в окне героев.
func sample(cls: String) -> void:
	var path := file(cls, "abil", randi() % lines(cls, "abil").size())
	if ResourceLoader.exists(path): _me.stream = load(path); _me.play()
