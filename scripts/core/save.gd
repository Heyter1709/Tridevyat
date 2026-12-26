extends Node
## Профиль и настройки. Запись через временный файл, чтобы сбой не испортил сохранение.
## Файл зашифрован и подписан: правленый руками игра не примет и возьмёт прошлую целую запись.
const PATH := "user://profile.sav"
const OLD := "user://profile.json"   ## открытое сохранение до 6.2: читается один раз
const KEPT := "user://profile_61.sav" ## его запечатанная копия, она же отметка, что перенос уже был
const MAGIC := "TRI2"
var broken := 0                ## 1: взята прошлая запись, 2: целой не нашлось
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
	elif OS.has_feature("editor") and not "--sealed" in a: hold = true; p.name = "Чур-0"; return # проверки из движка настоящее сохранение не читают и не пишут
	load_profile()

func path() -> String:
	return PATH if dir_override == "" else "user://profile_%s.%s" % [dir_override, "sav" if sealed() else "json"]
## Открытым остаётся только проверочный профиль внутри движка.
func sealed() -> bool: return dir_override == "" or not OS.has_feature("editor") or "--sealed" in OS.get_cmdline_user_args()
func _key(s: String) -> PackedByteArray:
	var k := (s + "|Тридевять|" + str(MAGIC.hash())).sha256_buffer()
	for i in 64: var c := HashingContext.new(); c.start(HashingContext.HASH_SHA256); c.update(k); c.update((s + str(i * 7919)).to_utf8_buffer()); k = c.finish()
	return k
func seal(d: Dictionary) -> PackedByteArray:
	var raw := JSON.stringify(d).to_utf8_buffer(); var n := 16 - raw.size() % 16
	for i in n: raw.append(n)
	var cr := Crypto.new(); var iv := cr.generate_random_bytes(16); var a := AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT, _key("ларец"), iv)
	var out := MAGIC.to_utf8_buffer(); out.append_array(iv); out.append_array(a.update(raw)); a.finish()
	out.append_array(cr.hmac_digest(HashingContext.HASH_SHA256, _key("печать"), out)); return out
## Содержимое целого файла или null, если он тронут.
func unseal(b: PackedByteArray) -> Variant:
	var n := b.size() - 32; if n < 36 or (n - 20) % 16 != 0 or b.slice(0, 4) != MAGIC.to_utf8_buffer(): return null
	var cr := Crypto.new(); if not cr.constant_time_compare(cr.hmac_digest(HashingContext.HASH_SHA256, _key("печать"), b.slice(0, n)), b.slice(n)): return null
	var a := AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT, _key("ларец"), b.slice(4, 20)); var raw := a.update(b.slice(20, n)); a.finish()
	var d: Variant = JSON.parse_string(raw.slice(0, raw.size() - raw[raw.size() - 1]).get_string_from_utf8()); return d if d is Dictionary else null
func _read(f: String) -> Variant: return unseal(FileAccess.get_file_as_bytes(f)) if f.ends_with(".sav") or f.ends_with(".sav.bak") else JSON.parse_string(FileAccess.get_file_as_string(f))
## Открытое сохранение прежних версий переезжает в запечатанное. Числа, которых не бывает, урезаются.
func _import() -> bool:
	if dir_override != "": return false
	for f: String in [PATH, PATH + ".bak", KEPT]: if FileAccess.file_exists(f): return false
	for f: String in [OLD, OLD + ".bak"]:
		if not FileAccess.file_exists(f): continue
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f)); if not d is Dictionary: continue
		var k := FileAccess.open(KEPT, FileAccess.WRITE); if k == null: return false
		k.store_buffer(seal(d)); k.close(); _merge(p, d)
		p.embers_total = clampi(int(p.embers_total), 0, 300 + 500 * int(p.runs)); p.embers = clampi(int(p.embers), 0, int(p.embers_total) + 300); p.shreds = clampi(int(p.shreds), 0, 3000); return true
	return false

func load_profile() -> void:
	var moved := _import() if sealed() else false; var seen := 0; var got := false
	if not moved:
		for f: String in [path(), path() + ".bak"] + ([path().replace(".sav", "_start.sav"), KEPT] if sealed() else []):
			if not FileAccess.file_exists(f): continue
			seen += 1; var d: Variant = _read(f)
			if d is Dictionary: _merge(p, d); got = true; break
			if sealed(): DirAccess.open("user://").copy(f, "user://profile_bad.sav") # тронутый файл остаётся рядом, вдруг это сбой диска
		broken = 0 if got and seen < 2 or seen == 0 else (1 if got else 2)
		if sealed():
			var u := DirAccess.open("user://"); var n := path().get_file()
			if broken > 0 and u.file_exists(n): u.remove(n) # иначе тронутый файл вытеснит целую запасную запись
			elif got: u.copy("user://" + n, "user://" + n.replace(".sav", "_start.sav")) # каким сохранение было при запуске
	_boxes(); _migrate(); p.tree = Array(p.tree); p.heat_max = int(p.heat_max); p.embers = int(p.embers)
	if String(p.name) == "": p.name = "Чур-%d" % (randi() % 900 + 100)
	if moved:
		save(); var back: Variant = _read(PATH) if FileAccess.file_exists(PATH) else null
		if back is Dictionary and int(back.embers_total) == int(p.embers_total) and _read(KEPT) is Dictionary: # открытые файлы уходят, только когда новый прочитан назад
			var u := DirAccess.open("user://"); for f: String in [OLD, OLD + ".bak"]: if FileAccess.file_exists(f): u.remove(f.get_file())
	elif broken > 0: save()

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
	if sealed(): f.store_buffer(seal(p))
	else: f.store_string(JSON.stringify(p, "\t"))
	f.close()
	var d := DirAccess.open("user://")
	if d.file_exists(path().get_file()): d.rename(path().get_file(), path().get_file() + ".bak")
	d.rename(t.get_file(), path().get_file())

## Общее древо сменилось древами героев: угли за него возвращаются, а память рода даёт каждому герою очки сразу.
func _migrate() -> void:
	if int(p.v) >= 3: return
	var u := DirAccess.open("user://"); var n := path().get_file(); if u and u.file_exists(n): u.copy("user://" + n, "user://" + n.replace(".", "_v%d." % int(p.v))) # старое сохранение остаётся рядом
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
