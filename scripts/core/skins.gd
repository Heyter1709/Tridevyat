class_name Skins
extends RefCounted
## Скины: облик героя, раскраска оружия, роспись ступы и спутники. На бой не влияют.
## Добываются в ларцах за угли и за дела похода, за повтор дают угли и лоскуты, а за лоскуты можно сшить любой скин. Настоящих денег тут нет.
## Номер скина: вид (h герой, g оружие, s ступа, p спутник), черта, имя узора или зверя. Узоры ложатся на любую вещь, а именные скины сделаны под одно оружие.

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
## Спутник: имя, редкость, модель, рост в метрах, высота полёта. Все живые: с лапами, крыльями или плавниками.
const PETS := {
	"grib": ["Ёжик-грибник", 0, "pet_grib", 0.44, 0.0], "kolobok": ["Колобок", 0, "pet_kolobok", 0.46, 0.0], "tykva": ["Бельчонок", 0, "pet_tykva", 0.55, 0.0], "lyagushka": ["Лягушонок-царевич", 0, "pet_lyagushka", 0.4, 0.0],
	"sova": ["Совёнок", 1, "pet_sova", 0.52, 1.3], "matr": ["Зайчонок", 1, "pet_matr", 0.62, 0.0], "ogonek": ["Светлячок", 1, "pet_ogonek", 0.4, 1.35], "lisa": ["Лисёнок", 1, "pet_lisa", 0.62, 0.0],
	"petuh": ["Золотой петушок", 2, "pet_petuh", 0.7, 0.0], "domovoy": ["Домовёнок", 2, "pet_domovoy", 0.66, 0.0], "meduza": ["Медуза", 2, "pet_meduza", 0.6, 1.2], "zlyden": ["Ручной злыдень", 2, "en_zlyden", 0.6, 0.0], "volk": ["Волчонок", 2, "pet_volk", 0.68, 0.0],
	"mishka": ["Медвежонок", 3, "pet_mishka", 0.7, 0.0], "zmeenysh": ["Змеёныш", 3, "en_zmeenysh", 0.6, 1.1], "izbushka": ["Конёк-Горбунок", 3, "pet_konek", 0.8, 0.0], "nerpa": ["Байкальская нерпа", 3, "pet_nerpa", 0.6, 0.0], "yascher": ["Ящерёнок", 3, "pet_yascher", 0.6, 0.0],
	"bayun": ["Котёнок Баюна", 4, "pet_bayun", 0.66, 0.0], "gorynchik": ["Горынчик", 4, "boss_gorynych", 0.85, 1.1], "zharptenec": ["Птенец Жар-птицы", 4, "boss_zhar", 0.75, 1.3],
}
## Именные скины, по два на каждое оружие: g_<оружие>_1 и g_<оружие>_2. Поля те же, что у узоров.
const NAMED := {
	"pishal_1": ["Медведко", 1, 1, 6.0, 0.0, 0, "3a2214", "8a5a30", "d8a868"], "pishal_2": ["Жар-пушка", 3, 4, 5.0, 0.0, 0, "120c0c", "4a1a10", "ff7a1a"],
	"samopal_1": ["Скоморох", 1, 10, 6.0, 0.0, 0, "d8282e", "2a6ac8", "f2c02e"], "samopal_2": ["Гроза ухажёров", 3, 3, 6.0, 0.0, 0, "3a0a2a", "ff6ab0", "ffe06a"],
	"samostrel_1": ["Осиное гнездо", 1, 6, 9.0, 0.0, 0, "f2b81e", "17130f", "202000"], "samostrel_2": ["Змеиный язык", 2, 7, 9.0, 0.3, 0, "123a14", "4ac83a", "e8ff7a"],
	"gromoboy_1": ["Синие купола", 2, 3, 5.0, 0.0, 0, "12307a", "f2c23a", "fff2c0"], "gromoboy_2": ["Перунов гнев", 4, 15, 5.0, 0.5, 1, "1a2aff", "8ae8ff", "fff27a"],
	"zharpero_1": ["Зимородок", 2, 7, 8.0, 0.2, 0, "0a4a6a", "18b8c8", "ff9a3a"], "zharpero_2": ["Синее пламя", 3, 9, 4.0, 0.0, 0, "0a1450", "2a7aff", "c8f4ff"],
	"gusli_1": ["Садко", 2, 12, 3.0, 0.0, 0, "0a3a5a", "1a8aa8", "c8fff4"], "gusli_2": ["Золотой перезвон", 4, 2, 4.0, 1.0, 1, "7a3a08", "ffbe3a", "fff6c8"],
	"samovarka_1": ["Тульский пряник", 1, 3, 5.0, 0.0, 0, "7a3e16", "f6ead2", "c8803a"], "samovarka_2": ["Крутой кипяток", 3, 4, 6.0, 0.5, 0, "4a4e58", "9aa2ae", "8af0ff"],
	"fuzeya_1": ["Вьюга", 2, 13, 5.0, 0.0, 0, "7ab0dc", "e4f4ff", "ffffff"], "fuzeya_2": ["Полярная ночь", 3, 15, 3.4, 0.3, 0, "0a1a4a", "2ac8c0", "8a6aff"],
	"kladenets_1": ["Узорный булат", 2, 12, 6.0, 0.9, 0, "3a4048", "9aa4b0", "f4f8ff"], "kladenets_2": ["Зарница", 4, 9, 4.0, 0.0, 1, "c81a5a", "ff8a2a", "fff4a0"],
	"kolovrat_1": ["Ярило", 2, 2, 5.0, 1.0, 0, "8a2a08", "ff9a2a", "ffe89a"], "kolovrat_2": ["Полнолуние", 3, 5, 3.0, 0.0, 0, "0a1030", "3a5a9a", "f0f4ff"],
	"obrez_1": ["Дедов подарок", 1, 1, 5.0, 0.0, 0, "4a2814", "a86a34", "e8c088"], "obrez_2": ["Лихой ямщик", 3, 3, 6.0, 0.0, 0, "6a0a10", "ffc83a", "fff0d0"],
	"luk_1": ["Куница", 1, 1, 8.0, 0.0, 0, "2a1a10", "7a4a24", "f0d8a0"], "luk_2": ["Тетива Тугарина", 3, 7, 9.0, 0.4, 0, "3a0818", "c81a3a", "ffb87a"],
	"sulica_1": ["Осетровая", 2, 7, 7.0, 0.5, 0, "2a3a48", "7a92a4", "e8f4fa"], "sulica_2": ["Степная молния", 3, 11, 6.0, 0.0, 0, "141a1a", "3a4440", "ffe83a"],
	"sekira_1": ["Дровосек", 1, 10, 7.0, 0.0, 0, "a81e1e", "2a1414", "c83a2a"], "sekira_2": ["Багровая луна", 3, 4, 4.0, 0.2, 0, "14080c", "4a0a18", "ff2a3a"],
	"repomet_1": ["Репка", 1, 3, 5.0, 0.0, 0, "f2c84a", "8a3a9a", "4aa83a"], "repomet_2": ["Царский огород", 3, 3, 4.6, 0.0, 0, "0e1a10", "6ad84a", "ffc02e"],
	"stuzhemet_1": ["Снегирь", 2, 3, 5.0, 0.0, 0, "eef4fa", "e0342a", "2a3040"], "stuzhemet_2": ["Морозко", 4, 13, 4.0, 0.3, 1, "2a5ae0", "a8f0ff", "ffffff"],
	"posoh_1": ["Мухомор", 1, 10, 5.0, 0.0, 0, "d8241e", "c41c18", "e83428"], "posoh_2": ["Велесов след", 3, 11, 5.0, 0.0, 0, "1a2410", "3a4a1e", "9aff4a"],
	"kosa_1": ["Лунная жатва", 2, 12, 3.0, 0.3, 0, "4a5078", "aab4d8", "fdfcf0"], "kosa_2": ["Поцелуй Мары", 4, 14, 3.0, 0.0, 1, "10040e", "4a0e3a", "ff5ac8"],
	"kartech_1": ["Пчелиный рой", 1, 7, 9.0, 0.0, 0, "2a1c0a", "e8a01e", "fff0a0"], "kartech_2": ["Чёртова кухня", 3, 9, 4.0, 0.0, 0, "3a0404", "e82a0a", "ffd04a"],
	"perunnica_1": ["Синяя сталь", 2, 2, 5.0, 1.0, 0, "0e1e4a", "3a7ae0", "c8e4ff"], "perunnica_2": ["Грозовая туча", 3, 5, 3.0, 0.0, 0, "10141e", "3a4a6a", "e0d0ff"],
	"shashka_1": ["Казачья", 1, 8, 3.0, 0.0, 0, "f3ecdc", "1a3a9a", "c21f26"], "shashka_2": ["Чёрный дамаск", 3, 12, 6.0, 0.8, 0, "0a0a0e", "2a2a34", "ffc83a"],
	"medomet_1": ["Пасека", 1, 7, 7.0, 0.0, 0, "b86a10", "ffc83a", "fff6c0"], "medomet_2": ["Липовый цвет", 3, 3, 5.0, 0.0, 0, "2a4a1a", "f8f0b0", "ffd23a"],
	"ostroga_1": ["Омуль", 2, 7, 8.0, 0.6, 0, "2a4a6a", "a8c4d8", "ffffff"], "ostroga_2": ["Глубина Байкала", 4, 15, 3.6, 0.4, 1, "04204a", "0a8ab0", "7affe8"],
}
const KIND := {"h": "Облик", "g": "Оружие", "s": "Ступа", "p": "Спутник"}
const SCRAP := [4, 10, 30, 90, 260]          ## лоскутов за повтор
const BACK := [10, 20, 50, 130, 320]         ## углей за повтор: всегда меньше цены ларца, даже когда собрано всё
const KNOT := 5                              ## за столько повторов дают расписной ларец того же рода
const SEW := [16, 40, 120, 380, 1100]        ## лоскутов за пошив
## Ларцы бывают трёх родов, и чужого в них не попадается
const BOXES := {"h": ["Наряды и ступы", "для героя и ступы", ["h", "s"]], "g": ["Оружие", "для оружия", ["g"]], "p": ["Спутники", "со спутниками", ["p"]]}
## и трёх достоинств: имя, цена в углях, доли редкостей в процентах, откуда берутся
const CASES := [
	{"name": "Берёзовый ларец", "model": "p_chest", "col": Color("d8c9a4"), "cost": 60, "odds": [56.0, 30.0, 11.0, 2.7, 0.3], "from": "Падает с вожаков и изредка из сундуков."},
	{"name": "Расписной ларец", "model": "p_chest", "col": Color("5aa7ee"), "cost": 170, "odds": [0.0, 56.0, 32.0, 10.0, 2.0], "from": "Дают за короткий поход, охоту на вожаков, поход дня и за пять повторов."},
	{"name": "Княжий ларец", "model": "p_chest_c", "col": Color("ffb13d"), "cost": 440, "odds": [0.0, 0.0, 60.0, 32.0, 8.0], "from": "Дают за победу над Кощеем в полном походе."},
]
const PITY := [10, 40]                       ## на таком по счёту ларце без удачи точно выпадет дивное и сказочное

static var _all := []
static func all() -> Array:
	if _all.is_empty():
		for r in 5:
			for k: String in ["h", "g", "s"]: for id: String in PATS: if int(PATS[id][1]) == r: _all.append(k + "_" + id)
			for id: String in NAMED: if int(NAMED[id][1]) == r: _all.append("g_" + id)
			for id: String in PETS: if int(PETS[id][1]) == r: _all.append("p_" + id)
	return _all
static func ok(id: String) -> bool: return id.length() > 2 and id[1] == "_" and ((id[0] in ["h", "g", "s"] and PATS.has(id.substr(2))) or (id[0] == "g" and NAMED.has(id.substr(2))) or (id[0] == "p" and PETS.has(id.substr(2))))
static func kind(id: String) -> String: return id.left(1)
static func row(id: String) -> Array: var q := id.substr(2); return PETS[q] if id[0] == "p" else (NAMED[q] if NAMED.has(q) else PATS[q])
## Для какого оружия скин сделан; пусто, если ложится на любое.
static func gun_of(id: String) -> String: return id.substr(2).get_slice("_", 0) if id[0] == "g" and NAMED.has(id.substr(2)) else ""
static func fits(id: String, w: String) -> bool: return id[0] != "g" or gun_of(id) in ["", w]
static func title(id: String) -> String: return row(id)[0]
static func rar(id: String) -> int: return int(row(id)[1])
static func own(id: String) -> bool: return id in Save.p.skins
static func owned(k: String) -> Array: return all().filter(func(id: String) -> bool: return id[0] == k and own(id))

# ---------- Надеть ----------
## where: герой для облика, оружие для раскраски; у ступы и спутника пусто
static func worn(k: String, where: String = "") -> String:
	var v: Variant = Save.p.wear[k]; var id := String((v as Dictionary).get(where, "")) if v is Dictionary else String(v); return id if ok(id) and own(id) and fits(id, where) else ""
static func wear(k: String, where: String, id: String) -> void:
	if id != "" and not fits(id, where): return
	var v: Variant = Save.p.wear[k]
	if not v is Dictionary: Save.p.wear[k] = id
	elif id == "": (v as Dictionary).erase(where)
	else: v[where] = id
	Save.save()
## Раскрасить сетки модели. Пустой номер снимает скин.
static func paint(ms: Array, id: String) -> void:
	var q: Array = row(id) if ok(id) and id[0] != "p" else []; var gun := id.begins_with("g") or id.begins_with("s"); var v := Vector4.ZERO; var c := [Color.WHITE, Color.WHITE, Color.WHITE]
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
	if g is Dictionary: for w: Variant in g: if w is String and Data.WEAPONS.has(w): var id := String(g[w]).left(24); if ok(id) and id[0] == "g" and fits(id, w): o.g[w] = id
	return o
static func of(peer: int, k: String, where: String = "") -> String:
	var s: Dictionary = (Net.players.get(peer, {}) as Dictionary).get("sk", {}); return String((s.get("g", {}) as Dictionary).get(where, "")) if k == "g" else String(s.get(k, ""))

# ---------- Ларцы ----------
static func cases(k: String, i: int) -> int: return int(Save.p.cases[k][i])
static func count(k: String = "") -> int:
	var n := 0; for q: String in BOXES: if k in ["", q]: for i in 3: n += cases(q, i)
	return n
static func case_name(k: String, i: int) -> String: return "%s %s" % [CASES[i].name, BOXES[k][1]]
## Подарить ларец. Род не назван: выпадет любой. Возвращает род.
static func give_case(i: int, n: int = 1, why: String = "", k: String = "") -> String:
	if k == "": var x := randf(); k = "h" if x < 0.38 else ("g" if x < 0.74 else "p")
	Save.p.cases[k][i] = cases(k, i) + n; Save.save(); if why != "" and Game.ui: Game.ui.toast("%s: %s%s" % [why, case_name(k, i), " ×%d" % n if n > 1 else ""])
	Sfx.play("item%d" % mini(i + 1, 3), -4.0); return k
static func roll_rar(i: int, r: RandomNumberGenerator) -> int:
	var o: Array = CASES[i].odds; var x := r.randf() * 100.0; var k := 4
	for q in 5: x -= float(o[q]); if x < 0.0: k = q; break
	while float(o[k]) <= 0.0: k = clampi(k + 1, 0, 4)
	return k
static func pick(k: int, r: RandomNumberGenerator, box: String) -> String:
	var l := all().filter(func(id: String) -> bool: return rar(id) == k and id[0] in BOXES[box][2]); var id: String = l[r.randi() % l.size()]
	if own(id): id = l[r.randi() % l.size()] # повтор перебрасывается один раз
	return id
## Открыть: [номер, повтор ли, лоскутов, углей, узелок после, подарен ли ларец]. Ларец уже списан, скин уже в сундуке: показ ничего не решает.
static func open(box: String, i: int) -> Array:
	if cases(box, i) <= 0: return []
	var r := RandomNumberGenerator.new(); r.randomize(); var k := roll_rar(i, r); var pt: Array = Save.p.pity[box]; pt[0] = int(pt[0]) + 1; pt[1] = int(pt[1]) + 1
	if int(pt[1]) >= PITY[1]: k = 4
	elif int(pt[0]) >= PITY[0]: k = maxi(k, 3)
	if k >= 3: pt[0] = 0
	if k >= 4: pt[1] = 0
	var id := pick(k, r, box); var dup := own(id); var s: int = SCRAP[k] if dup else 0; var e: int = BACK[k] if dup else 0; var gift := false; Save.p.cases[box][i] = cases(box, i) - 1; Save.p.opened = int(Save.p.opened) + 1
	if dup:
		Save.p.shreds = int(Save.p.shreds) + s; Save.p.embers = int(Save.p.embers) + e; Save.p.knot = int(Save.p.knot) + 1
		if int(Save.p.knot) >= KNOT: Save.p.knot = 0; gift = true; Save.p.cases[box][1] = cases(box, 1) + 1
	else: (Save.p.skins as Array).append(id); (Save.p.fresh as Array).append(id)
	Save.save(); return [id, dup, s, e, KNOT if gift else int(Save.p.knot), gift]
static func sew(id: String) -> bool:
	if own(id) or int(Save.p.shreds) < SEW[rar(id)]: return false
	Save.p.shreds = int(Save.p.shreds) - SEW[rar(id)]; (Save.p.skins as Array).append(id); Save.save(); return true
