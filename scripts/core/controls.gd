extends Node
## Управление: действия создаются кодом, клавиши можно переназначить. Геймпад работает сразу.
const ACTIONS := {
	"move_f": ["Вперёд", "k:87"], "move_b": ["Назад", "k:83"], "move_l": ["Влево", "k:65"], "move_r": ["Вправо", "k:68"], "jump": ["Прыжок", "k:32"], "dash": ["Рывок", "k:4194325"],
	"fire": ["Огонь", "m:1"], "aim": ["Прицел / защита мечом", "m:2"], "reload": ["Перезарядка", "k:82"], "w1": ["Первое оружие", "k:49"], "w2": ["Второе оружие", "k:50"],
	"spell1": ["Первый заговор", "k:81"], "spell2": ["Второй заговор", "k:69"], "ability": ["Умение героя", "k:67"], "use": ["Действие / поднять друга", "k:70"], "mount": ["Летучая ступа", "k:88"], "potion": ["Выпить зелье", "k:51"], "diva": ["Пустить диковину", "k:90"],
	"info": ["Сводка похода", "k:4194306"], "map": ["Карта земли", "k:77"], "ping": ["Метка артели", "k:84"], "voice": ["Говорить голосом (держать)", "k:86"], "emote": ["Колесо эмоций (держать)", "k:66"], "chat": ["Чат", "k:4194309"], "gift": ["Выбрать дар", "k:71"],
}
const PAD := {"jump": JOY_BUTTON_A, "dash": JOY_BUTTON_B, "reload": JOY_BUTTON_X, "use": JOY_BUTTON_X, "swap": JOY_BUTTON_Y, "spell1": JOY_BUTTON_LEFT_SHOULDER, "spell2": JOY_BUTTON_RIGHT_SHOULDER, "ability": JOY_BUTTON_RIGHT_STICK, "mount": JOY_BUTTON_LEFT_STICK, "potion": JOY_BUTTON_DPAD_UP, "gift": JOY_BUTTON_DPAD_DOWN, "info": JOY_BUTTON_BACK, "ping": JOY_BUTTON_DPAD_LEFT, "emote": JOY_BUTTON_DPAD_RIGHT, "diva": JOY_BUTTON_MISC1, "pause": JOY_BUTTON_START}
var pad := false   ## последним трогали геймпад
signal device_changed

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; rebuild()

func rebuild() -> void:
	var keys: Dictionary = Save.opt("keys")
	for a: String in ACTIONS: _assign(a, keys.get(a, ACTIONS[a][1]))
	for a: String in PAD:
		if not InputMap.has_action(a): InputMap.add_action(a, 0.4)
		var e := InputEventJoypadButton.new(); e.button_index = PAD[a]; e.device = -1; InputMap.action_add_event(a, e)
	for q: Array in [["fire", JOY_AXIS_TRIGGER_RIGHT, 1.0], ["aim", JOY_AXIS_TRIGGER_LEFT, 1.0], ["move_l", JOY_AXIS_LEFT_X, -1.0], ["move_r", JOY_AXIS_LEFT_X, 1.0], ["move_f", JOY_AXIS_LEFT_Y, -1.0], ["move_b", JOY_AXIS_LEFT_Y, 1.0]]:
		var e := InputEventJoypadMotion.new(); e.axis = q[1]; e.axis_value = q[2]; e.device = -1; InputMap.action_add_event(q[0], e)
	if not InputMap.action_has_event("pause", _ev("k:4194305")): InputMap.action_add_event("pause", _ev("k:4194305"))

func _assign(a: String, code: String) -> void:
	if not InputMap.has_action(a): InputMap.add_action(a, 0.25)
	InputMap.action_erase_events(a); InputMap.action_add_event(a, _ev(code))

func _ev(code: String) -> InputEvent:
	if code.begins_with("m:"): var m := InputEventMouseButton.new(); m.button_index = int(code.substr(2)) as MouseButton; m.device = -1; return m
	var k := InputEventKey.new(); k.physical_keycode = int(code.substr(2)) as Key; k.device = -1; return k

func code_of(e: InputEvent) -> String:
	if e is InputEventMouseButton: return "m:%d" % e.button_index
	if e is InputEventKey: return "k:%d" % (e.physical_keycode if e.physical_keycode != 0 else e.keycode)
	return ""

## Назначает клавишу. Если она занята, прежнее действие получает старую клавишу этого: обмен без потерь.
func bind(a: String, code: String) -> void:
	var keys: Dictionary = Save.opt("keys"); var old: String = keys.get(a, ACTIONS[a][1])
	for b: String in ACTIONS:
		if b != a and keys.get(b, ACTIONS[b][1]) == code: keys[b] = old
	keys[a] = code; Save.save(); rebuild()
func reset() -> void:
	(Save.opt("keys") as Dictionary).clear(); Save.save(); rebuild()

func label(a: String) -> String:
	if pad and PAD.has(a): return {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_DPAD_UP: "↑", JOY_BUTTON_DPAD_DOWN: "↓", JOY_BUTTON_DPAD_LEFT: "←", JOY_BUTTON_BACK: "Back", JOY_BUTTON_START: "Start"}.get(PAD[a], "?")
	if not ACTIONS.has(a): return "Esc"
	return code_name((Save.opt("keys") as Dictionary).get(a, ACTIONS[a][1]))
func code_name(c: String) -> String:
	var n := int(c.substr(2))
	if c.begins_with("m:"): return {1: "ЛКМ", 2: "ПКМ", 3: "СКМ"}.get(n, "М%d" % n)
	var s := {32: "Пробел", 4194325: "Shift", 4194326: "Ctrl", 4194328: "Alt", 4194306: "Tab", 4194309: "Enter", 4194305: "Esc"}
	if s.has(n): return s[n]
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(n as Key) if DisplayServer.get_name() != "headless" else n as Key)

func _input(e: InputEvent) -> void:
	var p := pad
	if e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 3.0): p = false
	elif e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5): p = true
	if p != pad: pad = p; device_changed.emit()
