class_name Oak
extends Node3D
## Дуб Дубыч: говорящее дерево на Заставе. Глядит на гостей, шевелит усами и говорит из дупла. На кону только угли.
const NAME := "Дуб Дубыч"
const COL := Color("a8d06a")
signal spoke(text: String, dur: float)
var w: World                   ## на Заставе есть мир, а в окне игры одно лицо
var m: Node3D
var j := {}
var rest := {}
var t := randf() * 9.0
var talk := 0.0                ## сколько ещё говорить
var mood := 0.0                ## 1 радуется, -1 огорчён
var look := Vector2.ZERO
var wheel := 0.0               ## скорость колеса
var _wa := 0.0
var _open := 0.0
var _near := 0.0
var _hi := false
var _tip := 40.0
var _lamp: OmniLight3D
var _snd: AudioStreamPlayer3D
var _axis := Vector3(-sin(deg_to_rad(20.0)), 0.0, -cos(deg_to_rad(20.0)))

func _ready() -> void:
	m = Models.inst("h_oak"); add_child(m); _walk(m)
	_lamp = OmniLight3D.new(); _lamp.light_color = Color("ff9a4a"); _lamp.light_energy = 2.0; _lamp.omni_range = 7.0; _lamp.position = Vector3(0, 1.75, -2.3); add_child(_lamp)
	if w: _snd = AudioStreamPlayer3D.new(); _snd.bus = "Voice"; _snd.unit_size = 11.0; _snd.max_distance = 60.0; _snd.volume_db = 3.0; _snd.position = Vector3(0, 1.8, -1.6); add_child(_snd)
func _walk(n: Node) -> void:
	for c in n.get_children():
		if c is Node3D: j[String(c.name)] = c; rest[String(c.name)] = (c as Node3D).position
		_walk(c)

## Сказать вслух. Возвращает, вышло ли: дуб не перебивает сам себя и героев, если не просили.
func say(k: String, force: bool = false) -> bool:
	if not force and (talk > 0.0 or Voice.now() < Voice._busy): return false
	var key := "oak_" + k; var l: Array = Rus.T.get(key, []); if l.is_empty(): return false
	var i := Voice._pick(key, l.size()); var path := "res://assets/voice/rus_%s_%d.ogg" % [key, i]; var d := 2.5
	if _snd and ResourceLoader.exists(path): _snd.stream = load(path); d = _snd.stream.get_length(); _snd.play(); Voice._busy = Voice.now() + d + 0.3
	act(k, d); spoke.emit(String(l[i]), d)
	if w and Game.ui.win_kind != "oak" and _near < 22.0: Voice.said.emit(NAME, String(l[i]), COL)
	return true
## Лицо и руки под слова.
func act(k: String, d: float) -> void:
	talk = d
	match k:
		"lose": mood = 1.0         # гость проиграл: дубу радость
		"win": mood = -0.8
		"jack": mood = -1.0
		"empty", "poor": mood = -0.5
		"hi": mood = 0.7
## Игру затеял кто-то из артели: видно и слышно всем рядом.
func hear(who: Hero, k: String, sum: int) -> void:
	if k in ["card", "spin"]: wheel = 9.0
	say(k, true)
	if sum >= 100 and who and who.peer != Net.me(): Game.ui.toast("%s выигрывает у дуба %d углей" % [who.hname, sum])

func _process(dt: float) -> void:
	t += dt; talk = maxf(talk - dt, 0.0); mood = move_toward(mood, 0.0, dt * 0.16)
	if w: _greet(dt)
	var sp := talk > 0.0; var aim := (0.25 + 0.75 * absf(sin(t * 10.7) * sin(t * 4.1 + 1.0))) if sp else 0.04 + 0.04 * sin(t * 1.2)
	_open = lerpf(_open, aim, 1.0 - exp(-dt * 20.0)); var k := 1.0 - exp(-dt * 6.0)
	_rot("jaw", Vector3(-0.2 * _open, 0, 0.03 * sin(t * 5.0) * _open)); _pos("jaw", Vector3(0, -0.17 * _open, 0)); if j.has("mouth"): j.mouth.scale = Vector3(1.0, 1.0 + 0.3 * _open, 1.0)
	var bl := smoothstep(0.93, 1.0, sin(t * 0.9 + sin(t * 0.37) * 2.0)); var wide := clampf(absf(mood) * 0.9 + (0.25 if sp else 0.0), 0.0, 1.0)
	for s: String in ["l", "r"]:
		var q := -1.0 if s == "l" else 1.0
		_rot("lid_" + s, Vector3(lerpf(0.26 + 0.5 * wide, -0.95, bl), 0, 0), 1.0 if bl > 0.05 else k); _rot("eye_" + s, Vector3(look.y, look.x, 0), k)
		_pos("brow_" + s, Vector3(0, 0.1 * wide + 0.03 * sin(t * 7.0) * (1.0 if sp else 0.0), 0), k); _rot("brow_" + s, Vector3(0, 0, q * (0.22 * minf(mood, 0.0) + 0.1 * maxf(mood, 0.0))), k)
		_rot("arm_" + s, Vector3(0.04 * sin(t * 0.8 + q), 0.1 * sin(t * 0.6 + q) + (0.14 * sin(t * 4.0 + q) if sp else 0.0), q * (0.06 * sin(t * 0.9 + q * 0.7) + 0.55 * absf(mood) + (0.12 if sp else 0.0))), k); _rot("hand_" + s, Vector3(0.2 * sin(t * 1.7 + q) + (0.4 * sin(t * 6.0 + q) if sp else 0.0), 0, 0), k)
	_rot("crown", Vector3(0.012 * sin(t * 0.7) - 0.03 * mood * sin(t * 13.0), 0, 0.014 * sin(t * 0.55))); wheel = move_toward(wheel, 0.12, dt * 2.6); _wa += wheel * dt; if j.has("wheel"): (j.wheel as Node3D).basis = Basis(_axis, _wa)
	_lamp.light_energy = 1.7 + 0.4 * sin(t * 9.0) * sin(t * 3.7) + 2.2 * _open
func _rot(n: String, r: Vector3, k: float = 1.0) -> void: if j.has(n): var o: Node3D = j[n]; o.rotation = o.rotation.lerp(r, k)
func _pos(n: String, p: Vector3, k: float = 1.0) -> void: if j.has(n): var o: Node3D = j[n]; o.position = o.position.lerp((rest[n] as Vector3) + p, k)
## Взгляд за ближним гостем, привет при встрече и прибаутка, если долго стоять рядом.
func _greet(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if c == null: return
	var l := to_local(c.global_position) - Vector3(0, 2.98, -1.23); _near = l.length(); var a := atan2(-l.x, -l.z); look = Vector2(clampf(a, -0.5, 0.5), clampf(atan2(l.y, Vector2(l.x, l.z).length()), -0.35, 0.3)) if absf(a) < 1.7 else Vector2(0.4 * sin(t * 0.3), 0.0)
	if w.me == null or not w.ready_go or Game.ui.win != null: return
	if not _hi and _near < 13.0 and w.time > 1.6: _hi = say("hi")
	elif _near < 8.0:
		_tip -= dt
		if _tip <= 0.0 and say("tip"): _tip = 75.0
