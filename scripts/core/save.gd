extends Node
## Профиль и настройки. Запись через временный файл, чтобы сбой не испортил сохранение.
const PATH := "user://profile.json"
var p := {}
const DEFAULT := {
	"v": 1, "name": "", "embers": 0, "embers_total": 0, "tree": ["root"], "hero": {}, "legacy": 0, "weapons": ["pishal", "samopal", "samostrel", "zharpero"], "spells": ["rooster", "storm", "whirl", "chur"], "mastery": {},
	"cls": "smith", "classes": ["smith", "witch", "ranger", "jester"], "weapon": {}, "spell": {}, "spell2": "storm", "paint": {}, "paints": [0], "runs": 0, "wins": 0, "best": 0, "kills": 0, "heat_max": 0, "bosses": [], "skins": [], "fresh": [], "wear": {"h": {}, "g": {}, "s": "", "p": ""}, "cases": {"h": [1, 1, 0], "g": [1, 0, 0], "p": [1, 0, 0]}, "shreds": 0, "knot": 0, "pity": {"h": [0, 0], "g": [0, 0], "p": [0, 0]}, "opened": 0, "oak": {"bank": 60, "card": {}, "played": 0, "won": 0, "best": 0}, "rooms": [], "room": {"name": "", "max": 4, "pw": "", "port": 27015, "upnp": false}, "seen_help": false, "hints": [], "last_ip": "127.0.0.1",
	"set": {"master": 0.9, "music": 0.65, "sfx": 0.9, "voice": 1.0, "talk": 1.0, "vmode": 1, "mic": "", "mic_vol": 1.0, "subs": true, "sens": 1.0, "fov": 90.0, "shake": 1.0, "flash": true, "invert": false, "quality": 2, "scale": 1.0, "vsync": true, "full": true, "fps": 0, "bright": 1.0, "dmgnum": true, "keys": {}},
}
var dir_override := ""

func _init() -> void:
	p = DEFAULT.duplicate(true)

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var i := a.find("--profile")
	if i >= 0: dir_override = a[i + 1]
	load_profile()

func path() -> String:
	return PATH if dir_override == "" else "user://profile_%s.json" % dir_override

func load_profile() -> void:
	for f: String in [path(), path() + ".bak"]:
		if FileAccess.file_exists(f):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
			if d is Dictionary:
				_merge(p, d); break
	_boxes(); _migrate(); p.tree = Array(p.tree); p.heat_max = int(p.heat_max); p.embers = int(p.embers)
	if String(p.name) == "": p.name = "Чур-%d" % (randi() % 900 + 100)

## Прежде ларцы были общие. Теперь они трёх родов: старые делятся между ними поровну.
func _boxes() -> void:
	if p.cases is Array:
		var o: Array = p.cases; p.cases = {"h": [0, 0, 0], "g": [0, 0, 0], "p": [0, 0, 0]}
		for i in mini(o.size(), 3): for n in int(o[i]): p.cases[["h", "g", "p"][n % 3]][i] += 1
	if p.pity is Array: p.pity = {"h": p.pity, "g": [0, 0], "p": [0, 0]}
func _merge(dst: Dictionary, src: Dictionary) -> void:
	for k: String in src:
		if dst.has(k) and dst[k] is Dictionary and src[k] is Dictionary: _merge(dst[k], src[k])
		else: dst[k] = src[k]

var hold := false              ## проверкам: не трогать диск
func save() -> void:
	if hold: return
	var t := path() + ".tmp"
	var f := FileAccess.open(t, FileAccess.WRITE)
	if f == null: push_warning("Не удалось сохранить: %s" % error_string(FileAccess.get_open_error())); return
	f.store_string(JSON.stringify(p, "\t")); f.close()
	var d := DirAccess.open("user://")
	if d.file_exists(path().get_file()): d.rename(path().get_file(), path().get_file() + ".bak")
	d.rename(t.get_file(), path().get_file())

## Общее древо сменилось древами героев: угли за него возвращаются, а память рода даёт каждому герою очки сразу.
func _migrate() -> void:
	if int(p.v) >= 3: return
	var u := DirAccess.open("user://"); var n := path().get_file(); if u and u.file_exists(n): u.copy("user://" + n, "user://" + n.replace(".json", "_v%d.json" % int(p.v))) # старое сохранение остаётся рядом
	# древа героев выросли, и тропы в них другие: ступени остаются, все очки снова свободны
	for c: String in p.hero: var h: Dictionary = p.hero[c]; if (h.get("sets", []) as Array).any(func(q: Variant) -> bool: return q is Dictionary and not (q as Dictionary).is_empty()): p.regrow = true
	for c: String in p.hero: p.hero[c].sets = [{}, {}, {}]; p.hero[c].ab = ["", "", ""]
	if int(p.v) >= 2: p.v = 3; return
	var back := 0; for id: String in p.tree: back += int(Data.OLD_TREE.get(id, 0))
	p.embers = int(p.embers) + back; p.legacy = clampi((p.tree as Array).size() / 3, 0, 8); p.back = back; p.tree = ["root"]; p.v = 3
func spend(n: int) -> bool:
	if int(p.embers) < n: return false
	p.embers = int(p.embers) - n; save(); return true
func opt(k: String) -> Variant: return p.set[k]
func cls_weapon(c: String) -> String: return p.weapon.get(c, Data.CLASSES[c].weapon)
func cls_spell(c: String) -> String: return p.spell.get(c, Data.CLASSES[c].spell)
func paint_of(c: String) -> Array:
	var q: Array = p.paint.get(c, [0, 0]); var a: Color = Data.CLASSES[c].a; var b: Color = Data.CLASSES[c].b
	if int(q[0]) > 0: a = Data.PAINTS[int(q[0])][1]
	if int(q[1]) > 0: b = Data.PAINTS[int(q[1])][1]
	return [a, b]
