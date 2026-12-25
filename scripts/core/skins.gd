class_name Skins
extends RefCounted
## Скины: облик героя, раскраска оружия, роспись ступы и спутники. На бой не влияют.
## Добываются в ларцах за угли и за дела похода, лишние распускаются на лоскуты, а за лоскуты можно сшить любой скин. Настоящих денег тут нет.
## Номер скина: вид (h герой, g оружие, s ступа, p спутник), черта, имя узора или зверя.

## Узор: имя, редкость, вид узора в skins.gdshaderinc, узоров на метр, металл, на всю вещь, три краски
const PATS := {
	"beresta": ["Берёста", 0, 6, 5.0, 0.0, 0, "efe9dc", "3a3532", "40e000"], "moh": ["Мох", 0, 1, 3.0, 0.0, 0, "1f3a22", "5a8a3c", "b9cf6a"], "sazha": ["Сажа", 0, 1, 3.0, 0.0, 0, "15161b", "3a3d47", "8a8f9c"],
	"glina": ["Обожжённая глина", 0, 1, 3.0, 0.0, 0, "5a2416", "b8562f", "eab083"], "vasilki": ["Васильки", 0, 3, 5.0, 0.0, 0, "e6dcb8", "4a68c8", "f0c94a"], "rogozha": ["Рогожа", 0, 10, 7.0, 0.0, 0, "a88a5a", "8a6c40", "c2a878"], "telnyashka": ["Тельняшка", 0, 6, 11.0, 0.0, 0, "f2f4f6", "24489a", "000000"],
	"loskut": ["Лоскутное одеяло", 1, 10, 5.5, 0.0, 0, "b8392c", "2f6d8a", "d9a441"], "ryabina": ["Рябина", 1, 3, 5.0, 0.0, 0, "20382a", "5f9a4a", "e0341f"], "tigr": ["Амурский тигр", 1, 6, 6.0, 0.0, 0, "ee8a22", "1c1512", "80a000"], "med": ["Красная медь", 1, 2, 4.0, 1.0, 0, "5a2010", "c8693a", "ffc49a"],
	"vyshivka": ["Вышиванка", 1, 8, 2.6, 0.0, 0, "f3ecdc", "c21f26", "1d1d22"], "zebra": ["Навья зебра", 1, 6, 6.0, 0.0, 0, "d8d2ea", "2a1c4a", "70a000"], "med_soty": ["Медовые соты", 1, 7, 6.0, 0.0, 0, "d8861a", "f7c44a", "fff0a8"],
	"gzhel": ["Гжель", 2, 3, 5.0, 0.0, 0, "f4f7fb", "1f4fc4", "0f2f86"], "hohloma": ["Хохлома", 2, 3, 5.0, 0.0, 0, "17120f", "f0b52e", "e0301c"], "poloz": ["Чешуя Полоза", 2, 7, 8.0, 0.4, 0, "0d4a38", "1fae7a", "a8ffd8"], "serebro": ["Чернёное серебро", 2, 2, 4.0, 1.0, 0, "33363f", "a3acb8", "f6fbff"],
	"malahit": ["Малахит", 2, 12, 2.4, 0.0, 0, "06382c", "12a071", "9af2cc"], "led": ["Студёный лёд", 2, 13, 5.5, 0.0, 0, "5fa6d8", "c9efff", "ffffff"], "drakon": ["Чешуя Горыныча", 2, 7, 7.0, 0.4, 0, "4a0d0d", "c8321f", "ffb04a"],
	"kalinov": ["Калинов мост", 3, 4, 4.5, 0.0, 0, "15100f", "3a2420", "ff5a14"], "spolohi": ["Северные сполохи", 3, 15, 3.0, 0.4, 0, "0f2a4a", "2ee6a8", "b45cff"], "runy": ["Черты и резы", 3, 11, 6.0, 0.0, 0, "12161f", "2a3444", "4ff2e2"], "zharpero": ["Перо Жар-птицы", 3, 9, 3.4, 0.0, 0, "8a1408", "ff7a1a", "ffe06a"],
	"yantar": ["Янтарь", 3, 13, 4.0, 0.1, 0, "a84a08", "ffa528", "fff0b0"], "ametist": ["Аметист", 3, 13, 5.0, 0.2, 0, "3a1470", "a04cf0", "f2d8ff"],
	"zvezdy": ["Звёздный покров", 4, 5, 3.0, 0.0, 0, "080a22", "4a2a9a", "ff7ac8"], "zoloto": ["Чистое золото", 4, 2, 4.0, 1.0, 1, "8a4a08", "ffb92e", "fff2b8"], "nav": ["Навья тень", 4, 14, 3.0, 0.0, 1, "05060c", "1c1440", "8a5cff"], "zhivoy": ["Живой Огонь", 4, 9, 3.0, 0.0, 1, "10246a", "22b8ff", "f2ffff"], "samocvet": ["Царь-самоцвет", 4, 15, 4.5, 0.5, 1, "e0186a", "12a8e0", "f0a012"],
}
## Спутник: имя, редкость, модель, рост в метрах, высота полёта
const PETS := {
	"grib": ["Мухоморчик", 0, "it_toadstool", 0.34, 0.2], "kolobok": ["Колобок", 0, "it_loaf", 0.34, 0.0], "tykva": ["Тыковка", 0, "p_pumpkins", 0.4, 0.15], "sova": ["Совиное перо", 1, "it_owl", 0.4, 1.3],
	"matr": ["Матрёшка", 1, "it_matryoshka", 0.42, 0.2], "ogonek": ["Блуждающий огонёк", 1, "it_wisp", 0.34, 1.4], "petuh": ["Золотой петушок", 2, "it_rooster_i", 0.5, 1.1], "domovoy": ["Домовёнок", 2, "p_domovoy", 0.62, 0.0], "meduza": ["Медуза", 2, "p_jelly", 0.5, 1.4],
	"zlyden": ["Ручной злыдень", 2, "en_zlyden", 0.6, 0.0], "mishka": ["Медвежонок", 3, "npc_bear", 0.75, 0.0], "zmeenysh": ["Змеёныш", 3, "en_zmeenysh", 0.6, 1.1], "izbushka": ["Избушка-малютка", 3, "boss_izbushka", 0.85, 0.0],
	"bayun": ["Котёнок Баюна", 4, "npc_bayun", 0.72, 0.0], "gorynchik": ["Горынчик", 4, "boss_gorynych", 0.85, 1.1], "zharptenec": ["Птенец Жар-птицы", 4, "boss_zhar", 0.75, 1.3],
}
const KIND := {"h": "Облик", "g": "Оружие", "s": "Ступа", "p": "Спутник"}
const SCRAP := [4, 10, 30, 90, 260]          ## лоскутов за повтор
const SEW := [16, 40, 120, 380, 1100]        ## лоскутов за пошив
## Ларцы: имя, цена в углях, доли редкостей в процентах, откуда берутся
const CASES := [
	{"name": "Берёзовый ларец", "model": "p_chest", "col": Color("d8c9a4"), "cost": 60, "odds": [56.0, 30.0, 11.0, 2.7, 0.3], "from": "Падает с вожаков, изредка из сундуков и за медали на Полосе."},
	{"name": "Расписной ларец", "model": "p_chest", "col": Color("5aa7ee"), "cost": 170, "odds": [0.0, 56.0, 32.0, 10.0, 2.0], "from": "Дают за короткий поход, охоту на вожаков, первую победу дня и золото на Полосе."},
	{"name": "Княжий ларец", "model": "p_chest_c", "col": Color("ffb13d"), "cost": 440, "odds": [0.0, 0.0, 60.0, 32.0, 8.0], "from": "Дают за победу над Кощеем в полном походе."},
]
const PITY := [10, 40]                       ## на таком по счёту ларце без удачи точно выпадет дивное и сказочное

static var _all := []
static func all() -> Array:
	if _all.is_empty():
		for r in 5:
			for k: String in ["h", "g", "s"]: for id: String in PATS: if int(PATS[id][1]) == r: _all.append(k + "_" + id)
			for id: String in PETS: if int(PETS[id][1]) == r: _all.append("p_" + id)
	return _all
static func ok(id: String) -> bool: return id.length() > 2 and id[1] == "_" and ((id[0] in ["h", "g", "s"] and PATS.has(id.substr(2))) or (id[0] == "p" and PETS.has(id.substr(2))))
static func kind(id: String) -> String: return id.left(1)
static func row(id: String) -> Array: return PETS[id.substr(2)] if id[0] == "p" else PATS[id.substr(2)]
static func title(id: String) -> String: return row(id)[0]
static func rar(id: String) -> int: return int(row(id)[1])
static func own(id: String) -> bool: return id in Save.p.skins
static func owned(k: String) -> Array: return all().filter(func(id: String) -> bool: return id[0] == k and own(id))

# ---------- Надеть ----------
## where: герой для облика, оружие для раскраски; у ступы и спутника пусто
static func worn(k: String, where: String = "") -> String:
	var v: Variant = Save.p.wear[k]; var id := String((v as Dictionary).get(where, "")) if v is Dictionary else String(v); return id if ok(id) and own(id) else ""
static func wear(k: String, where: String, id: String) -> void:
	var v: Variant = Save.p.wear[k]
	if not v is Dictionary: Save.p.wear[k] = id
	elif id == "": (v as Dictionary).erase(where)
	else: v[where] = id
	Save.save()
## Раскрасить сетки модели. Пустой номер снимает скин.
static func paint(ms: Array, id: String) -> void:
	var q: Array = PATS.get(id.substr(2), []) if ok(id) else []; var gun := id.begins_with("g") or id.begins_with("s"); var v := Vector4.ZERO; var c := [Color.WHITE, Color.WHITE, Color.WHITE]
	if not q.is_empty(): v = Vector4(float(q[2]), float(q[3]) * {"h": 1.0, "g": 1.7, "s": 0.9}[id[0]], float(q[4]), 1.0 if gun or int(q[5]) == 1 else 0.0); c = [Color(q[6]), Color(q[7]), Color(q[8])]
	for m: MeshInstance3D in ms:
		var z := v
		if id.begins_with("h") and not q.is_empty() and int(q[5]) == 0 and not _head(m): z.w = 1.0 # тело в узоре целиком, а лицо остаётся своим
		m.set_instance_shader_parameter("skin_p", z); m.set_instance_shader_parameter("skin_a", c[0]); m.set_instance_shader_parameter("skin_b", c[1]); m.set_instance_shader_parameter("skin_c", c[2])
static func _head(m: Node) -> bool:
	for i in 6:
		if m == null: return false
		if String(m.name).begins_with("head") or String(m.name).begins_with("jaw"): return true
		m = m.get_parent()
	return false
static func dress(n: Node, id: String) -> void: paint(Models.meshes(n), id)

# ---------- Для сети ----------
static func mine() -> Dictionary:
	var g := {}; for w: String in Save.p.wear.g: if Data.WEAPONS.has(w) and worn("g", w) != "": g[w] = worn("g", w)
	return {"h": worn("h", Save.p.cls), "s": worn("s"), "p": worn("p"), "g": g}
static func clean(v: Variant) -> Dictionary:
	var o := {"h": "", "s": "", "p": "", "g": {}}
	if not v is Dictionary: return o
	for k: String in ["h", "s", "p"]: var id := String((v as Dictionary).get(k, "")).left(24); if ok(id) and id[0] == k: o[k] = id
	var g: Variant = (v as Dictionary).get("g", {})
	if g is Dictionary: for w: Variant in g: if w is String and Data.WEAPONS.has(w): var id := String(g[w]).left(24); if ok(id) and id[0] == "g": o.g[w] = id
	return o
static func of(peer: int, k: String, where: String = "") -> String:
	var s: Dictionary = (Net.players.get(peer, {}) as Dictionary).get("sk", {}); return String((s.get("g", {}) as Dictionary).get(where, "")) if k == "g" else String(s.get(k, ""))

# ---------- Ларцы ----------
static func cases(i: int) -> int: return int(Save.p.cases[i])
static func give_case(i: int, n: int = 1, why: String = "") -> void:
	Save.p.cases[i] = cases(i) + n; Save.save(); if why != "" and Game.ui: Game.ui.toast("%s: %s%s" % [why, CASES[i].name, " ×%d" % n if n > 1 else ""]); Sfx.play("item%d" % mini(i + 1, 3), -4.0)
static func roll_rar(i: int, r: RandomNumberGenerator) -> int:
	var o: Array = CASES[i].odds; var x := r.randf() * 100.0; var k := 4
	for q in 5: x -= float(o[q]); if x < 0.0: k = q; break
	while float(o[k]) <= 0.0: k = clampi(k + 1, 0, 4)
	return k
static func pick(k: int, r: RandomNumberGenerator) -> String:
	var l := all().filter(func(id: String) -> bool: return rar(id) == k); var id: String = l[r.randi() % l.size()]
	if own(id): id = l[r.randi() % l.size()] # повтор перебрасывается один раз
	return id
## Открыть: [номер, повтор ли, лоскутов]. Ларец уже списан, скин уже в сундуке: показ ничего не решает.
static func open(i: int) -> Array:
	if cases(i) <= 0: return []
	var r := RandomNumberGenerator.new(); r.randomize(); var k := roll_rar(i, r); var pt: Array = Save.p.pity; pt[0] = int(pt[0]) + 1; pt[1] = int(pt[1]) + 1
	if int(pt[1]) >= PITY[1]: k = 4
	elif int(pt[0]) >= PITY[0]: k = maxi(k, 3)
	if k >= 3: pt[0] = 0
	if k >= 4: pt[1] = 0
	var id := pick(k, r); var dup := own(id); var s: int = SCRAP[k] if dup else 0
	if dup: Save.p.shreds = int(Save.p.shreds) + s
	else: (Save.p.skins as Array).append(id); (Save.p.fresh as Array).append(id)
	Save.p.cases[i] = cases(i) - 1; Save.p.opened = int(Save.p.opened) + 1; Save.save(); return [id, dup, s]
static func sew(id: String) -> bool:
	if own(id) or int(Save.p.shreds) < SEW[rar(id)]: return false
	Save.p.shreds = int(Save.p.shreds) - SEW[rar(id)]; (Save.p.skins as Array).append(id); Save.save(); return true
