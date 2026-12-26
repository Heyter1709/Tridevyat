class_name RunState
extends RefCounted
## Всё, что есть у игрока в походе: оружие, заговоры, обереги, дары, гроши. Живёт только у своего хозяина.
var cls := "smith"
var c: Dictionary
var weapons: Array = []       ## {id, r, aff}
var ammo: Array = []
var cur := 0
var spells: Array = []        ## {id, lvl}
var scd: Array = [0.0, 0.0]
var items := {}
var boons := {}
var gold := 0
var xp := 0
var level := 1
var dry := 0                  ## коробов подряд без оберега
var gifts := 0                ## сколько даров ещё не выбрано
var rerolls := 0
var potions := 1
var lives := 0
var hp := 100.0
var barrier := 0.0
var kills := 0
var damage := 0.0
var taken := 0.0
var revives := 0
var found: Array = []         ## порядок находок для сводки
var m := {}                   ## итог всех прибавок
var trig := {}                ## особые свойства: имя -> числа
var tree := {}
var tree_t := {}              ## особые свойства от древа
var abil := ""                ## умение из древа вместо родного
var rng := RandomNumberGenerator.new()

func setup(class_id: String) -> void:
	cls = class_id; c = Data.CLASSES[cls]; rng.randomize(); _tree()
	weapons = [{"id": Save.cls_weapon(cls), "r": 0, "aff": []}]; ammo = [0]
	spells = [{"id": Save.cls_spell(cls), "lvl": 0}]
	_second()
	recompute(); hp = max_hp(); ammo[0] = mag(0); gold = int(s("start_gold")) + 35; potions = mini(1 + int(s("potions")), POTIONS); lives = int(s("lives")) + (1 if Net.mode == "solo" else 0);
	rerolls = int(s("reroll"))
	for i in int(s("start_item")): add_item(Data.roll_item(0.0, rng))

var cur_offer: Array = [] ## уже показанные дары: закрыть окно и открыть заново — те же карты
func _tree() -> void: var q := Drevo.sum(cls); tree = q.mods; tree_t = q.trig; abil = q.abil
func _second() -> void:
	if tree_t.has("spell2") and spells.size() < 2:
		var s2: String = Save.p.spell2
		if s2 == spells[0].id: s2 = "storm" if spells[0].id != "storm" else "rooster"
		spells.append({"id": s2, "lvl": 0})
	elif not tree_t.has("spell2") and spells.size() > 1: spells.resize(1)
## Очки переложили посреди похода: всё пересчитать, а разовое (жизни, гроши, зелья) не выдавать снова.
func retree() -> void: _tree(); _second(); recompute(); hp = minf(hp, max_hp()); barrier = minf(barrier, maxf(max_barrier(), barrier))
func recompute() -> void:
	m = {}; trig = {}; var full := max_hp() if hp > 0.0 else 0.0
	for src: Dictionary in [c.mods, tree]: for k: String in src: m[k] = float(m.get(k, 0.0)) + float(src[k])
	for id: String in items:
		var it: Dictionary = Data.ITEMS[id]; var n: int = items[id]
		for k: String in it.mods: m[k] = float(m.get(k, 0.0)) + float(it.mods[k]) * n
		if it.has("t"):
			var v := []
			for i in (it.p as Array).size(): v.append(Data.trig_val(id, i, n))
			trig[it.t] = v
	for k: String in tree_t: trig[k] = Drevo.join(trig[k], tree_t[k], k) if trig.has(k) else (tree_t[k] as Array).duplicate()
	for id: String in boons:
		var b: Dictionary = Data.BOONS[id]
		if b.has("mods"): for k: String in b.mods: m[k] = float(m.get(k, 0.0)) + float(b.mods[k]) * int(boons[id])
	if temper > 0: m["max_hp"] = s("max_hp") + 8.0 * temper; m["armor"] = s("armor") + 2.0 * temper
	if full > 0.0 and max_hp() > full and hp > 0.0: hp += max_hp() - full
	hp = minf(hp, max_hp())

func s(k: String) -> float: return m.get(k, 0.0)
func t(k: String) -> bool: return trig.has(k)
func tv(k: String, i: int = 0) -> float: return trig[k][i] if trig.has(k) else 0.0
func max_hp() -> float: return maxf(float(c.hp) + s("max_hp"), 10.0)
func speed() -> float: return float(c.speed) * (1.0 + minf(s("speed"), 0.35))
func max_barrier() -> float: return s("barrier")
const POTIONS := 4             ## больше зелий не унести
var temper := 0               ## закалок на походной наковальне
var omen := {}                ## примета нынешней земли
func luck() -> float: return s("luck") + float(omen.get("luck", 0.0))
## Добыча за n земель, которые игрок не проходил: столько в среднем и выносят из них.
func grow(n: int) -> void:
	for i in n * 8: add_item(Data.roll_item(0.5, rng, 0, full()))
	var up := roundi(n * 1.3); level += up; gifts += up; gold += 25 * n; potions = mini(potions + 1 + n / 4, POTIONS)
## Снаряжение для похода, который начинается не с первой земли.
func prep(depth: int, extra: int) -> void:
	var n := depth + extra
	if n <= 0: return
	grow(n); weapons[0].r = clampi(n / 3, 0, 3)
	if n >= 3: set_weapon(1, Data.roll_weapon(1.0, depth, rng, [weapons[0].id]))
	hp = max_hp(); ammo[0] = mag(0)
func gold_of(n: int) -> int: return maxi(roundi(n * (1.0 + s("gold")) * float(omen.get("gold", 1.0))), 1)
## На большой глубине цены растут быстрее дохода, иначе грошей девать некуда.
func price(base: float) -> int: return maxi(roundi(base * (1.0 - minf(s("shop"), 0.6)) * pow(1.13, maxf(Game.ed() - 9.0, 0.0))), 1)

# ---------- Оружие ----------
func w() -> Dictionary: return Data.WEAPONS[weapons[cur].id]
func wmod(k: String, i: int = -1) -> float:
	var v := 0.0
	for a: String in weapons[cur if i < 0 else i].aff: v += float(Data.AFFIXES[a].mods.get(k, 0.0))
	return v
func mag(i: int) -> int:
	var d: Dictionary = Data.WEAPONS[weapons[i].id]; if d.has("one"): return 1
	return maxi(1, roundi(float(d.mag) * maxf(1.0 + s("mag") + wmod("w_mag", i), 0.3))) if int(d.mag) > 0 else 0
func rate(haste: float = 0.0) -> float: return float(w().rate) * maxf(1.0 + s("rate") + wmod("w_rate") + haste, 0.3)
func reload_time() -> float: return float(w().reload) / maxf(1.0 + s("reload") + wmod("w_reload"), 0.35)
func mastery(i: int = -1) -> int: return int((Save.p.mastery as Dictionary).get(weapons[cur if i < 0 else i].id, 0))
func w_mult(i: int = -1) -> float:
	var q := cur if i < 0 else i
	return Data.RARITY_MULT[int(weapons[q].r)] * (1.0 + wmod("w_dmg", q) + 0.015 * mastery(q))
func crit() -> float: return 0.05 + s("crit") + wmod("w_crit")
func crit_mult() -> float: return 1.75 + s("crit_dmg") + wmod("w_critd")
func steal() -> float: return minf(s("steal") + wmod("w_steal"), 0.02)
## Обереги, которых больше не взять.
func full() -> Array: return items.keys().filter(func(k: String) -> bool: return int(items[k]) >= Data.item_max(k))
func set_weapon(slot: int, wp: Dictionary) -> void:
	if slot >= weapons.size(): weapons.append(wp); ammo.append(0); slot = weapons.size() - 1
	else: weapons[slot] = wp
	ammo[slot] = mag(slot) if float(wp.get("cool", 0.0)) <= 0.0 else 0

# ---------- Заговоры ----------
func spell_cd(i: int) -> float: return float(Data.SPELLS[spells[i].id].cd) * pow(0.96, int(spells[i].lvl)) / maxf(1.0 + s("cdr"), 0.4)
func spell_power(i: int) -> float: return (1.0 + s("spell") + 0.03 * (level - 1)) * (1.0 + 0.08 * int(spells[i].lvl))
func area() -> float: return 1.0 + s("area")
func ability_cd() -> float: return float(Drevo.ability(cls, abil)[2]) / maxf(1.0 + s("cdr") * 0.5 + s("acd"), 0.4)
const ABIL_K := 0.42           ## сила умения у новичка; на неё же умножены числа в описаниях (Data.abil_text)
func ability_power() -> float: return ABIL_K * (1.0 + s("abil") + 0.03 * (level - 1))

# ---------- Рост ----------
func add_item(id: String) -> void:
	if int(items.get(id, 0)) >= Data.item_max(id): return
	items[id] = int(items.get(id, 0)) + 1; found.append(id)
	if id == "phoenix": lives += 1
	recompute()
func add_xp(n: int) -> int:
	xp += roundi(n * (1.0 + s("xp")) * float(omen.get("xp", 1.0))); var up := 0
	while xp >= Data.xp_need(level): xp -= Data.xp_need(level); level += 1; gifts += 1; up += 1
	return up
func offer(n: int = 0) -> Array:
	var pool := []
	for id: String in Data.BOONS:
		var b: Dictionary = Data.BOONS[id]
		if int(boons.get(id, 0)) >= int(b.max): continue
		if b.has("spell") and int(b.spell) >= spells.size(): continue
		pool.append(id)
	pool.shuffle(); return pool.slice(0, (3 + int(s("choices"))) if n == 0 else n)
func take_boon(id: String) -> void:
	boons[id] = int(boons.get(id, 0)) + 1; gifts = maxi(gifts - 1, 0); var b: Dictionary = Data.BOONS[id]
	if b.has("spell") and int(b.spell) < spells.size(): spells[int(b.spell)].lvl += 1
	recompute()
## Отдать один оберег из этой стопки.
func drop_item(id: String) -> void:
	if not items.has(id): return
	items[id] = int(items[id]) - 1; if int(items[id]) <= 0: items.erase(id)
	recompute(); hp = minf(hp, max_hp())
