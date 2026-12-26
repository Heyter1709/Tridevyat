class_name Goods
## Как вещи складываются: наборы по стихиям и ремёслам, именные пары, рой пчёл и диковины, которые пускают в ход сами.
const STEP := [3, 7, 12]       ## столько вещей набора нужно на первую, вторую и третью ступень
## m: прибавки каждой ступени, g: особое свойство третьей ступени
const FAM := {
	"fire": {"name": "Огонь", "col": Color("ff8a3a"), "icon": "it_ember", "t": ["Урон огнём больше на 20%, поджигаете чаще на 6%.", "Горение копится: до трёх раз сильнее.", "Горящий враг, погибая, взрывается."], "m": [{"el_fire": 0.2, "fire": 0.06}, {}, {}]},
	"frost": {"name": "Стужа", "col": Color("8fe0ff"), "icon": "it_icicle", "t": ["Урон стужей больше на 20%, студите чаще на 6%.", "По студёным и замёрзшим урон больше на 20%.", "Студёный враг, погибая, лопается льдом."], "m": [{"el_frost": 0.2, "frost": 0.06}, {}, {}]},
	"storm": {"name": "Гроза", "col": Color("b9a4ff"), "icon": "it_thunderstone", "t": ["Урон грозой больше на 20%.", "Разряд перескакивает на второго врага.", "Враг под током, погибая, бьёт молнией троих соседей."], "m": [{"el_storm": 0.2}, {}, {}]},
	"rot": {"name": "Яд", "col": Color("a6e05a"), "icon": "it_toadstool", "t": ["Урон ядом больше на 20%, травите чаще на 6%.", "Яд копится до девяти раз вместо шести.", "Отравленный враг, погибая, лопается ядом."], "m": [{"el_rot": 0.2, "rot": 0.06}, {}, {}]},
	"bee": {"name": "Рой", "col": Color("ffd23f"), "icon": "it_hive", "t": ["Ещё две пчелы в рое.", "Пчёлы жалят на 30% сильнее.", "Пчёлы жалят вдвое чаще."], "m": [{"bees": 2.0}, {"bee_dmg": 0.3}, {}]},
	"blood": {"name": "Кровь", "col": Color("ff6a6a"), "icon": "it_fang", "t": ["0,3% урона лечит.", "При здоровье ниже половины урон больше на 12%.", "Убийство ускоряет бег и стрельбу ещё на 10% на 3 с."], "m": [{"steal": 0.003}, {}, {}], "g": ["kill_haste", [10.0]]},
	"steel": {"name": "Сталь", "col": Color("c8d4e4"), "icon": "it_whetstone", "t": ["Урон больше на 5%.", "Точный удар чаще на 5%.", "Каждый десятый выстрел бьёт в полтора раза сильнее."], "m": [{"dmg": 0.05}, {"crit": 0.05}, {}], "g": ["tenth", [50.0]]},
	"ward": {"name": "Оберег", "col": Color("ffe6a8"), "icon": "it_bast", "t": ["Заслон больше на 15.", "Брони больше на 12.", "Заслон начинает расти вдвое раньше."], "m": [{"barrier": 15.0}, {"armor": 12.0}, {}]},
	"luck": {"name": "Удача", "col": Color("7fe08a"), "icon": "it_horseshoe", "t": ["Удачи больше на 1.", "Грошей больше на 20%.", "В сундуке чаще лежит вторая вещь."], "m": [{"luck": 1.0}, {"gold": 0.2}, {}]},
	"word": {"name": "Слово", "col": Color("ff9ad8"), "icon": "it_book", "t": ["Урон заговоров больше на 10%.", "Заговоры готовы быстрее на 8%.", "Заговор на 12% чаще срабатывает дважды."], "m": [{"spell": 0.1}, {"cdr": 0.08}, {}], "g": ["spell_echo", [12.0]]},
}
## Именные пары: обе вещи в суме дают третье свойство.
const SYN := {
	"venom": {"a": "hive", "b": "toadstool", "name": "Злые пчёлы", "text": "Пчёлы травят ядом.", "m": {}},
	"blaze": {"a": "hive", "b": "ember", "name": "Огненный рой", "text": "Пчёлы поджигают.", "m": {}},
	"rime": {"a": "hive", "b": "icicle", "name": "Зимний улей", "text": "Пчёлы студят.", "m": {}},
	"apiary": {"a": "hive", "b": "honey", "name": "Пасека", "text": "Ещё три пчелы, а каждый десятый укус вас лечит.", "m": {"bees": 3.0}},
	"steam": {"a": "flint", "b": "icicle", "name": "Пар коромыслом", "text": "Урон огнём и стужей больше на 12%.", "m": {"el_fire": 0.12, "el_frost": 0.12}},
	"plague": {"a": "toadstool", "b": "thunderstone", "name": "Чёрная туча", "text": "Урон ядом и грозой больше на 12%.", "m": {"el_rot": 0.12, "el_storm": 0.12}},
	"tempest": {"a": "perun", "b": "thunderstone", "name": "Перунов гнев", "text": "Молния Топорика бьёт вдвое шире и на четверть сильнее.", "m": {}},
	"dance": {"a": "wisp", "b": "firebird", "name": "Хоровод огней", "text": "Блуждающий огонёк стреляет вдвое чаще и поджигает.", "m": {}},
	"gift": {"a": "matryoshka", "b": "satchel", "name": "Матрёшка с приданым", "text": "Выстрел делится на 8% чаще.", "m": {}, "g": ["split", [8.0]]},
	"firedoll": {"a": "doll", "b": "ember", "name": "Жар-кукла", "text": "Взрыв куколки шире и поджигает.", "m": {}},
	"steelhog": {"a": "hedgehog", "b": "belt", "name": "Стальной ёж", "text": "Шипы бьют вдвое сильнее и достают всех вокруг.", "m": {}},
	"wolfblood": {"a": "fang", "b": "wolfpaw", "name": "Волчья кровь", "text": "Убийство ещё и лечит на 2.", "m": {}, "g": ["kill_heal", [2.0]]},
	"wordfor": {"a": "book", "b": "echo", "name": "Слово в слово", "text": "Урон заговоров больше на 12%, эхо чаще на 6%.", "m": {"spell": 0.12}, "g": ["spell_echo", [6.0]]},
	"merchant": {"a": "abacus", "b": "horseshoe", "name": "Купеческая удача", "text": "Гроши прибавляют до 20% урона вместо 10%.", "m": {}},
	"icestep": {"a": "mitten", "b": "frostring", "name": "Ледяная поступь", "text": "Рывок замораживает врагов сразу.", "m": {}},
	"chips": {"a": "axe", "b": "egg", "name": "Щепки летят", "text": "Особый выстрел выходит каждый седьмой раз, а не десятый.", "m": {}},
}
## Диковина: одна в руках, пускают её клавишей, потом cd секунд отдыхают руки, а не вещь: смена диковины отдых не обрывает. cd 0: одноразовая.
const DIVA := {
	"dv_tonic": {"name": "Перцовая настойка", "cd": 60.0, "text": "15 секунд урон больше на 40%, стрельба на 30%, бег на 25%, броня на 20. После с вероятностью 20% придёт похмелье: до конца похода урон и здоровье меньше на 4%."},
	"dv_rog": {"name": "Рог Вольги", "cd": 45.0, "text": "Рёв глушит всех врагов в 14 шагах на две с половиной секунды."},
	"dv_apple": {"name": "Молодильное яблоко", "cd": 70.0, "text": "Лечит половину здоровья и сразу возвращает весь заслон."},
	"dv_nest": {"name": "Гневный улей", "cd": 50.0, "text": "На 12 секунд вокруг вас вьются ещё двенадцать пчёл."},
	"dv_keg": {"name": "Пороховой бочонок", "cd": 30.0, "text": "Летит туда, куда смотрите, и рвётся огнём: 90 урона всем в пяти шагах."},
	"dv_dice": {"name": "Кости судьбы", "cd": 0.0, "text": "Один раз меняют случайную вещь из сумы на другую той же редкости и рассыпаются."},
}
const DIVA_COL := Color("ffb347")
const HIVE_N := 10             ## столько убийств на новую пчелу
const BEE_MAX := 24
const BEE_DMG := 2.2
static func rest_text(id: String) -> String: return "одноразовая" if float(DIVA[id].cd) <= 0.0 else "отдыхает %d с" % int(DIVA[id].cd)
static func tier(n: int) -> int: return int(n >= STEP[0]) + int(n >= STEP[1]) + int(n >= STEP[2])
static func roll_diva(rng: RandomNumberGenerator, no: String = "") -> String: var l := DIVA.keys().filter(func(k: String) -> bool: return k != no); return l[rng.randi() % l.size()]
## Строка под описанием: какой набор и с чем складывается.
static func note(id: String, st: RunState) -> String:
	var o := []
	for f: String in Data.ITEMS[id].get("f", []):
		var n := int(st.fam.get(f, 0)) if st else 0; var nx := 0
		for s: int in STEP: if nx == 0 and n < s: nx = s
		o.append("%s %s" % [FAM[f].name, "%d из %d" % [n, nx] if nx > 0 else "собран"])
	for k: String in SYN:
		var s: Dictionary = SYN[k]; if id != s.a and id != s.b: continue
		var other: String = s.b if id == s.a else s.a
		if st and st.items.has(other): o.append("★ с «%s»: %s" % [Data.ITEMS[other].name, s.name])
	return "  ·  ".join(o)
## С чем вещь складывается в пару, если пары ещё нет.
static func pairs(id: String, st: RunState) -> String:
	var o := []
	for k: String in SYN:
		var s: Dictionary = SYN[k]; if id != s.a and id != s.b: continue
		var other: String = s.b if id == s.a else s.a; if not (st and st.items.has(other)): o.append("«%s»" % Data.ITEMS[other].name)
	return "Пара: " + ", ".join(o) if o.size() > 0 else ""
static func tip(id: String, n: int, st: RunState) -> String:
	var it: Dictionary = Data.ITEMS[id]; var s := "%s · %s\n%s" % [it.name, Data.RARITY[int(it.r)], Data.item_text(id, n)]
	for q: String in [note(id, st), pairs(id, st)]: if q != "": s += "\n" + q
	return s
static func fam_tip(f: String, n: int) -> String:
	var s := "Набор «%s»: %d" % [FAM[f].name, n]; for i in 3: s += "\n%s %d: %s" % ["★" if n >= STEP[i] else "○", STEP[i], FAM[f].t[i]]
	return s
