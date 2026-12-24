class_name Drevo
extends RefCounted
## Древо умений: у каждого героя своё. Три его ветви, три общие, между ними тропки, где выгода идёт с расплатой.
## Очки даёт рост героя. Вложенное можно вернуть в любом безопасном месте.
const CAP := 60                ## последняя ступень героя
const EXTRA := 10              ## столько очков можно докупить за угли
static func need(lvl: int) -> int: return 500 + 160 * lvl
static func extra_cost(n: int) -> int: return 60 + 40 * n

# свойство: [прибавка за очко, имя, значок]
const STEP := {
	"dmg": [0.03, "Сила удара", "whetstone"], "rate": [0.03, "Скорый огонь", "flint"], "reload": [0.06, "Скорый взвод", "pouch"], "mag": [0.07, "Подсумок", "pouch"], "crit": [0.025, "Меткость", "eagle"], "crit_dmg": [0.1, "Лютость", "fang"],
	"head": [0.08, "Бить в голову", "poppy"], "boss": [0.06, "Гроза вожаков", "tooth"], "elite": [0.07, "Гроза лихих", "nail"], "melee": [0.07, "Рубака", "axe"], "area": [0.05, "Широкий размах", "ring"], "near": [0.05, "Вплотную", "hedgehog"], "far": [0.05, "Издалека", "eagle"], "move": [0.04, "На ходу", "boots"],
	"max_hp": [8.0, "Крепость", "belt"], "armor": [4.0, "Дублёная кожа", "chainmail"], "regen": [0.35, "Живица", "onion"], "barrier": [7.0, "Заслон", "mirror"], "revive": [0.15, "Братский долг", "matryoshka"], "healx": [0.07, "Впрок", "honey"], "steal": [0.004, "Кровопийца", "fang"], "speed": [0.015, "Лёгкие ноги", "lapti"],
	"spell": [0.05, "Крепкое слово", "book"], "cdr": [0.04, "Быстрое слово", "hourglass"], "elem": [0.06, "Стихийник", "sun"], "fire": [0.02, "Искра", "flint"], "frost": [0.02, "Стужа", "icicle"], "storm": [0.02, "Разряд", "thunderstone"], "rot": [0.02, "Гниль", "toadstool"], "abil": [0.08, "Дар крови", "wolfpaw"], "acd": [0.05, "Скорый дар", "hourglass"],
	"luck": [0.25, "Везение", "horseshoe"], "gold": [0.05, "Лёгкая рука", "abacus"], "xp": [0.04, "Ученик", "owl"], "embers": [0.06, "Жар рода", "firebird"], "shop": [0.04, "Торговая хватка", "abacus"],
}
# умения сверх родного: имя, что делает, перезарядка, значок
const ABIL := {
	"smith_2": ["Походный горн", "Горн раскалён 7 с: вокруг вас горит всё, что подойдёт на 6 шагов.", 20.0, "it_flint"], "smith_3": ["Раскол земли", "Молотом о землю: вперёд бегут пять разломов, 130 урона каждый, врагов подбрасывает.", 13.0, "it_axe"],
	"witch_2": ["Кровь за слово", "Отдаёте пятую часть здоровья. 8 с заговоры готовятся втрое быстрее.", 26.0, "it_fang"], "witch_3": ["Ведьмин круг", "Кольцо из шести гиблых кочек: всё внутри гниёт 7 с.", 19.0, "it_toadstool"],
	"ranger_2": ["Ливень стрел", "Туча стрел на 4 с накрывает место, куда вы смотрите.", 17.0, "it_nail"], "ranger_3": ["Соколиная стая", "Семь соколов сами находят врагов: по 75 урона.", 16.0, "it_eagle"],
	"jester_2": ["Отвод глаз", "Вместо вас остаётся обманка, а вы 4 с неуязвимы и бежите быстрее.", 20.0, "it_cap"], "jester_3": ["Колесо доли", "Что выпадет: гром, пламя, лёд, гроши, лекарство или всё разом.", 14.0, "p_coin"],
	"bogatyr_2": ["Таран", "Рывок щитом на 16 шагов: 150 урона и оглушение всем на пути.", 14.0, "it_belt"], "bogatyr_3": ["Богатырский клич", "Артель рядом 9 с бьёт на 35% сильнее, а вы получаете заслон.", 24.0, "it_whistle"],
	"pushkar_2": ["Пороховая бочка", "Бросаете бочку. Через полторы секунды 330 урона на 8 шагов вокруг.", 15.0, "it_thunderstone"], "pushkar_3": ["Огневой вал", "Двенадцать ядер падают туда, куда вы смотрите.", 20.0, "it_sun"],
	"guslar_2": ["Плясовая", "Враги вокруг пляшут 4 с и ничего не могут. Вожаков не берёт.", 23.0, "it_bell"], "guslar_3": ["Плач", "7 с молнии бьют всех врагов в 10 шагах.", 21.0, "it_echo"],
	"moroz_2": ["Метель", "8 с метель идёт за вами: студит и ранит всех в 8 шагах.", 21.0, "it_icicle"], "moroz_3": ["Ледяные копья", "Девять копий веером: по 85 урона, насквозь.", 12.0, "it_frostring"],
	"volhv_2": ["Волчья шкура", "10 с урон больше на 35%, бег быстрее, удары лечат.", 24.0, "it_wolfpaw"], "volhv_3": ["Хватка корней", "Корни держат врагов в 10 шагах 3 с и травят: 140 урона.", 18.0, "it_thread"],
}
# ветвь: [имя, цвет, семь малых узлов, три знатных, два с расплатой, умение ("" — усилить родное), завет]
# знатный: [имя, значок, прибавки, особые свойства]
const ARMS := {
	"smith": [
		["Наковальня", "e8a25a", "armor max_hp barrier armor abil regen max_hp", [["Каменная спина", "chainmail", {"armor": 12.0, "barrier": 15.0}], ["Ответный удар", "hedgehog", {}, {"thorns": [45]}], ["Горн в груди", "sun", {"regen": 1.5, "healx": 0.15}]], [["Тяжёлая поступь", "boots", {"armor": 25.0, "max_hp": 20.0, "speed": -0.08}], ["Закалка болью", "nail", {"low": 0.4, "max_hp": -15.0}]], "", ["Живой утёс", "belt", {"armor": 40.0, "max_hp": 45.0, "hurt": -0.1, "speed": -0.15}]],
		["Жар", "ff6a2e", "fire elem area dmg fire reload elem", [["Угли в стволе", "flint", {"fire": 0.08}], ["Пожарище", "doll", {}, {"kill_blast": [22, 60]}], ["Сухой порох", "pouch", {"area": 0.15, "mag": 0.15}]], [["Открытое пламя", "sun", {"elem": 0.3, "armor": -15.0}], ["Перекал", "cricket", {"rate": 0.2, "reload": -0.25}]], "smith_2", ["Сердце горна", "firebird", {"fire": 0.18, "elem": 0.4, "max_hp": -25.0}]],
		["Молот", "d8d0c0", "melee near dmg crit_dmg speed near melee", [["Тяжёлая рука", "axe", {"melee": 0.2, "near": 0.08}], ["Кузнечный мех", "wolfpaw", {}, {"kill_haste": [16]}], ["Раззудись, плечо", "fang", {"crit": 0.06, "crit_dmg": 0.2}]], [["Лицом к лицу", "hedgehog", {"near": 0.25, "far": -0.25}], ["Сплеча", "axe", {"melee": 0.35, "rate": -0.12}]], "smith_3", ["Кулачный боец", "tooth", {"near": 0.4, "melee": 0.3, "armor": 15.0, "far": -0.5}]]],
	"witch": [
		["Живая вода", "7dffb0", "regen abil healx max_hp cdr acd regen", [["Травница", "onion", {"regen": 1.2, "healx": 0.2}], ["Сестринский долг", "matryoshka", {"revive": 0.5, "potions": 1.0}], ["Роса", "mirror", {"barrier": 25.0}]], [["Отдать своё", "honey", {"healx": 0.5, "dmg": -0.1}], ["Настой полыни", "toadstool", {"regen": 2.5, "max_hp": -15.0}]], "", ["Хозяйка воды", "livingwater", {"healx": 0.6, "regen": 2.0, "abil": 0.5, "dmg": -0.15}]],
		["Слово", "a58bff", "spell cdr area spell elem cdr spell", [["Скороговорка", "hourglass", {"cdr": 0.12}], ["Эхо", "echo", {}, {"spell_echo": [22]}], ["Вещее слово", "book", {"spell": 0.2}]], [["Слово силы", "perun", {"spell": 0.35, "cdr": -0.2}], ["Шёпот", "bell", {"cdr": 0.3, "spell": -0.15}]], "witch_2", ["Ведающая", "owl", {"spell": 0.5, "cdr": 0.2, "dmg": -0.35}]],
		["Порча", "9be24a", "rot elem crit rot spell steal elem", [["Гнилая игла", "needle", {"rot": 0.08}], ["Мор", "doll", {}, {"kill_blast": [25, 55]}], ["Сглаз", "ring", {"elite": 0.25, "boss": 0.12}]], [["Чёрный глаз", "eagle", {"elem": 0.35, "healx": -0.3}], ["Сделка", "snakecrown", {"dmg": 0.18, "max_hp": -18.0}]], "witch_3", ["Чёрная ведунья", "toadstool", {"rot": 0.18, "elem": 0.5, "steal": 0.02, "regen": -1.5}]]],
	"ranger": [
		["Верный глаз", "7fe0ff", "crit head crit_dmg far crit head crit_dmg", [["Между глаз", "poppy", {"head": 0.2}], ["Молния вслед", "perun", {}, {"crit_bolt": [55]}], ["Твёрдая рука", "eagle", {"crit": 0.08}]], [["Затаить дыхание", "cricket", {"still": 0.35, "move": -0.1}], ["Стрелок с утёса", "eagle", {"far": 0.3, "near": -0.2}]], "", ["Один выстрел", "fang", {"crit_dmg": 0.8, "head": 0.3, "rate": -0.25}]],
		["Лесная тропа", "8fd07a", "speed move reload rate speed mag move", [["Лёгкая нога", "boots", {"dash": 1.0}], ["С ветки на ветку", "carpet", {"air": 0.25}], ["Нахожу на ходу", "lapti", {"move": 0.15}]], [["Налегке", "lapti", {"speed": 0.12, "armor": -20.0}], ["Не стой", "wisp", {"move": 0.3, "still": -0.3}]], "ranger_2", ["Ветер", "goosefat", {"speed": 0.15, "dash": 1.0, "move": 0.2, "max_hp": -30.0}, {"dodge": [12]}]],
		["Охота", "ffb050", "elite boss dmg elite mag boss dmg", [["Зверобой", "tooth", {"elite": 0.25}], ["Добить", "needle", {}, {"execute": [10]}], ["Трофеи", "abacus", {"gold": 0.2, "luck": 0.5}]], [["Крупный зверь", "tooth", {"boss": 0.35, "crit": -0.06}], ["Голодный охотник", "wolfpaw", {"low": 0.4, "regen": -1.0}]], "ranger_3", ["Царь охоты", "snakecrown", {"boss": 0.4, "elite": 0.4, "gold": -0.4}]]],
	"jester": [
		["Балаган", "ffd94a", "luck gold abil luck shop gold xp", [["Фартовый", "horseshoe", {"luck": 1.0}], ["Звонкая монета", "abacus", {}, {"gold_dmg": [5]}], ["Торг", "pouch", {"shop": 0.15}]], [["Всё на кон", "horseshoe", {"luck": 2.0, "max_hp": -20.0}], ["Жадность", "abacus", {"gold": 0.5, "healx": -0.3}]], "", ["Любимец судьбы", "snakecrown", {"luck": 3.0, "choices": 1.0, "hurt": 0.15}]],
		["Кувырок", "7fe0ff", "speed rate crit speed move rate reload", [["Лишний кувырок", "boots", {"dash": 1.0}], ["Увёртка", "cap", {}, {"dodge": [12]}], ["Рикошет", "mirror", {}, {"reflect": [16]}]], [["Без кольчуги", "bast", {"speed": 0.1, "rate": 0.12, "armor": -25.0}], ["На цыпочках", "cricket", {"crit": 0.15, "dmg": -0.08}]], "jester_2", ["Неуловимый", "cap", {"speed": 0.1, "max_hp": -30.0}, {"dodge": [22]}]],
		["Шутиха", "ff7ad0", "area rate mag area dmg fire mag", [["Двойной заряд", "matryoshka", {}, {"split": [14]}], ["Хлопушка", "doll", {}, {"kill_blast": [25, 50]}], ["Бездонные карманы", "pouch", {"mag": 0.3}]], [["Сыплю без счёта", "flint", {"rate": 0.25, "dmg": -0.1}], ["Кривое ружьё", "nail", {"dmg": 0.22, "crit": -0.1}]], "jester_3", ["Безумный смех", "whistle", {"rate": 0.35, "mag": 0.3, "reload": -0.3, "hurt": 0.1}]]],
	"bogatyr": [
		["Щит", "ffd98a", "armor barrier max_hp armor abil barrier revive", [["Червлёный щит", "mirror", {"barrier": 30.0}], ["За други своя", "phoenix", {"revive": 0.6, "lives": 1.0}], ["Отбить", "mirror", {}, {"reflect": [20]}]], [["Стою насмерть", "chainmail", {"armor": 35.0, "speed": -0.1}], ["Щит вместо меча", "belt", {"barrier": 45.0, "dmg": -0.12}]], "", ["Китеж-стена", "ring", {"armor": 50.0, "barrier": 40.0, "rate": -0.2}]],
		["Удаль", "ff5a3a", "melee near speed melee crit steal dmg", [["Размах", "axe", {"melee": 0.25}], ["Разгон", "wolfpaw", {}, {"kill_haste": [18]}], ["Живая сила", "spoon", {}, {"kill_heal": [6]}]], [["Щит за спину", "bast", {"dmg": 0.2, "armor": -25.0}], ["Последняя сила", "whistle", {"low": 0.5, "full": -0.15}]], "bogatyr_2", ["Бешеная сеча", "fang", {"melee": 0.4, "near": 0.25, "steal": 0.02, "hurt": 0.15}]],
		["Дружина", "8fb8ff", "max_hp regen dmg xp elite max_hp boss", [["Воевода", "snakecrown", {"dmg": 0.08, "max_hp": 15.0}], ["Сытый обоз", "loaf", {"potions": 2.0}], ["Старая школа", "tooth", {"boss": 0.2}]], [["На вожака", "tooth", {"boss": 0.3, "elite": -0.15}], ["Широкая кость", "loaf", {"max_hp": 45.0, "regen": -1.0}]], "bogatyr_3", ["Святогорова сила", "axe", {"dmg": 0.25, "max_hp": 60.0, "speed": -0.15}]]],
	"pushkar": [
		["Лафет", "c9d86a", "abil acd area abil mag acd area", [["Второй расчёт", "hourglass", {"acd": 0.2}], ["Чугунные ядра", "thunderstone", {"abil": 0.3}], ["Осколки", "ring", {"area": 0.15}]], [["Станок", "belt", {"abil": 0.5, "speed": -0.06}], ["Береги порох", "pouch", {"mag": 0.4, "rate": -0.1}]], "", ["Батарея", "perun", {"abil": 0.8, "acd": 0.25, "dmg": -0.2}]],
		["Порох", "ff7a26", "area dmg fire area reload dmg area", [["Густой дым", "ring", {"area": 0.2}], ["Цепной подрыв", "doll", {}, {"kill_blast": [28, 70]}], ["Готовые картузы", "pouch", {"reload": 0.25}]], [["Двойной навес", "thunderstone", {"dmg": 0.25, "reload": -0.3}], ["Рассыпной", "nail", {"area": 0.35, "dmg": -0.1}]], "pushkar_2", ["Царь-пушка", "sun", {"dmg": 0.4, "area": 0.3, "rate": -0.35}]],
		["Прицел", "8fe8ff", "far crit boss far crit_dmg boss reload", [["Дальний бой", "eagle", {"far": 0.15}], ["Первый залп", "cricket", {}, {"first_shot": [60]}], ["Осадный навык", "tooth", {"boss": 0.2}]], [["С дальнего холма", "eagle", {"far": 0.3, "near": -0.25}], ["С упора", "belt", {"still": 0.35, "speed": -0.06}]], "pushkar_3", ["Осада", "snakecrown", {"boss": 0.5, "still": 0.3, "move": -0.25}]]],
	"guslar": [
		["Былина", "ffd98a", "abil acd regen abil xp healx speed", [["Запев", "hourglass", {"acd": 0.15}], ["Колыбельная", "honey", {"healx": 0.3, "regen": 1.0}], ["Слава", "owl", {"xp": 0.2, "embers": 0.2}]], [["Долгий запев", "book", {"abil": 0.5, "acd": -0.15}], ["Тихий голос", "bell", {"regen": 2.0, "dmg": -0.1}]], "", ["Вещий Боян", "echo", {"abil": 0.7, "xp": 0.25, "max_hp": 20.0, "dmg": -0.2}]],
		["Струны", "a58bff", "storm elem rate storm crit elem rate", [["Медная струна", "thunderstone", {"storm": 0.08}], ["Гром в перстах", "perun", {}, {"crit_bolt": [60]}], ["Перебор", "cricket", {"rate": 0.12}]], [["Натянутая струна", "thread", {"rate": 0.22, "crit": -0.08}], ["Гроза", "perun", {"elem": 0.35, "armor": -15.0}]], "guslar_2", ["Перуновы гусли", "thunderstone", {"storm": 0.18, "elem": 0.45, "max_hp": -20.0}]],
		["Сказка", "ff9ae0", "spell cdr luck spell cdr luck area", [["Присказка", "hourglass", {"cdr": 0.12}], ["Повтор", "echo", {}, {"spell_echo": [20]}], ["Сказочный выбор", "rooster_i", {"choices": 1.0}]], [["Слово вместо струн", "book", {"spell": 0.3, "rate": -0.12}], ["Небылица", "horseshoe", {"luck": 1.5, "armor": -15.0}]], "guslar_3", ["Сказитель", "owl", {"spell": 0.4, "cdr": 0.25, "mag": -0.3}]]],
	"moroz": [
		["Трескун", "8fe0ff", "abil frost acd area abil elem frost", [["Ледяное дыхание", "icicle", {"frost": 0.08}], ["Скользкий след", "frostring", {}, {"dash_frost": [50]}], ["Широкая стужа", "ring", {"area": 0.2}]], [["Лютый холод", "icicle", {"abil": 0.45, "speed": -0.06}], ["Ледяная кровь", "frostring", {"frost": 0.12, "regen": -1.0}]], "", ["Вечная стужа", "icicle", {"frost": 0.2, "abil": 0.4, "rate": -0.12}]],
		["Лёд", "c9e8ff", "armor barrier max_hp armor barrier regen max_hp", [["Ледяной щит", "mirror", {"barrier": 30.0}], ["Иней на плечах", "hedgehog", {}, {"thorns": [50]}], ["Наст", "chainmail", {"armor": 15.0}]], [["Промёрзший доспех", "chainmail", {"armor": 35.0, "rate": -0.1}], ["Тонкий лёд", "mirror", {"barrier": 50.0, "max_hp": -20.0}]], "moroz_2", ["Ледник", "belt", {"armor": 45.0, "barrier": 45.0, "speed": -0.18}]],
		["Копьё", "7f9aff", "dmg crit_dmg far crit dmg boss crit_dmg", [["Острый скол", "fang", {"crit_dmg": 0.3}], ["Разбить лёд", "needle", {}, {"execute": [10]}], ["Литой наконечник", "whetstone", {"dmg": 0.1}]], [["Хрупкость", "needle", {"crit": 0.14, "hurt": 0.1}], ["Сосулька", "icicle", {"far": 0.3, "mag": -0.25}]], "moroz_3", ["Морозный суд", "snakecrown", {"crit_dmg": 0.7, "boss": 0.3, "reload": -0.3}]]],
	"volhv": [
		["Медведь", "c99a5a", "abil acd max_hp abil armor acd max_hp", [["Когти бурого", "wolfpaw", {"abil": 0.25}], ["Лёгкий на подъём", "hourglass", {"acd": 0.2}], ["Медвежья шкура", "bast", {"max_hp": 25.0, "armor": 8.0}]], [["Кормить зверя", "honey", {"abil": 0.5, "dmg": -0.1}], ["Зимняя спячка", "loaf", {"regen": 2.5, "rate": -0.1}]], "", ["Хозяин леса", "snakecrown", {"abil": 0.9, "max_hp": 30.0, "dmg": -0.2}]],
		["Зверь", "ff8a5a", "steal speed melee crit steal near move", [["Вкус крови", "fang", {"steal": 0.012}], ["Гон", "wolfpaw", {}, {"kill_haste": [20]}], ["Чутьё", "eagle", {"crit": 0.08}]], [["Волчий голод", "spoon", {"steal": 0.03, "regen": -2.0}], ["Звериный нрав", "tooth", {"near": 0.3, "far": -0.3}]], "volhv_2", ["Волколак", "fang", {"steal": 0.03, "speed": 0.12, "near": 0.25, "armor": -25.0}]],
		["Корни", "8fd07a", "rot spell elem rot regen area spell", [["Грибница", "toadstool", {"rot": 0.08}], ["Перегной", "spoon", {}, {"kill_heal": [5]}], ["Лесной наговор", "book", {"spell": 0.18}]], [["Топкое место", "toadstool", {"elem": 0.3, "speed": -0.05}], ["Старый завет", "book", {"spell": 0.3, "healx": -0.25}]], "volhv_3", ["Чаща", "thread", {"rot": 0.18, "elem": 0.35, "regen": 2.0, "speed": -0.12}]]],
}
const COMMON := [
	["Сила", "ff6a4a", "dmg reload crit rate mag dmg crit_dmg", [["Рука деда", "axe", {"dmg": 0.07}], ["Полный подсумок", "pouch", {"mag": 0.25, "reload": 0.1}], ["Убийца вожаков", "tooth", {"boss": 0.15, "elite": 0.15}]], [["Горячий ствол", "flint", {"rate": 0.18, "mag": -0.2}], ["Тяжёлая пуля", "nail", {"dmg": 0.2, "rate": -0.12}]], ["Точный расчёт", "eagle", {"crit": 0.06, "head": 0.1}], ["Рука Святогора", "sun", {"dmg": 0.2, "rate": 0.1, "hurt": 0.12}]],
	["Тело", "6fce5a", "max_hp armor regen max_hp speed barrier armor", [["Древесный сок", "onion", {"regen": 1.0, "healx": 0.1}], ["Вторая весна", "phoenix", {"lives": 1.0}], ["Долгий рывок", "boots", {"dash": 1.0}]], [["Толстая кость", "belt", {"max_hp": 35.0, "speed": -0.05}], ["Жилистый", "lapti", {"speed": 0.1, "max_hp": -15.0}]], ["Летун", "carpet", {"jumps": 1.0}], ["Тысячелетний дуб", "livingwater", {"max_hp": 65.0, "armor": 18.0, "dmg": -0.05}]],
	["Доля", "ffc53d", "spell gold luck cdr xp embers luck", [["Второй заговор", "echo", {}, {"spell2": [1]}], ["Бабкин подарок", "spoon", {"start_item": 1.0}], ["Щедрый выбор", "rooster_i", {"choices": 1.0}]], [["Должник Лиха", "horseshoe", {"luck": 2.0, "hurt": 0.1}], ["Скупой", "abacus", {"gold": 0.45, "luck": -0.5}]], ["Заначка", "pouch", {"start_gold": 80.0, "potions": 1.0, "reroll": 2.0}], ["Живой Огонь", "firebird", {"dmg": 0.1, "spell": 0.15, "max_hp": 20.0, "embers": 0.3}]],
]
const INNER := [["Быстрые руки", "pouch", {"reload": 0.15, "armor": -6.0}], ["Бычья шея", "loaf", {"max_hp": 16.0, "speed": -0.02}], ["Кровь с молоком", "onion", {"regen": 0.8, "crit": -0.02}], ["Лисий шаг", "goosefat", {"speed": 0.04, "max_hp": -6.0}], ["Сорочий глаз", "ring", {"luck": 0.6, "dmg": -0.02}], ["Тихий наговор", "bell", {"cdr": 0.08, "mag": -0.06}]]
const OUTER := [["Стеклянная сабля", "needle", {"dmg": 0.3, "hurt": 0.25}], ["Долг крови", "fang", {"steal": 0.025, "regen": -1.5}], ["Мёртвая хватка", "chainmail", {"hurt": -0.15, "speed": -0.08}], ["Порожний короб", "owl", {"xp": 0.3, "gold": -0.3}], ["Пан или пропал", "horseshoe", {"crit": 0.2, "dmg": -0.12}], ["Чужое слово", "book", {"spell": 0.3, "abil": -0.25}]]
const RING := 88.0
# узел ветви: [ключ, кольцо, вбок, вид, номер в списке, соседи]
const SKEL := [["a", 1.05, 0.0, "s", 0, []], ["b1", 2.0, -0.62, "s", 1, ["a"]], ["b2", 2.0, 0.62, "s", 2, ["a"]], ["n1", 3.05, 0.0, "n", 0, ["b1", "b2"]], ["c1", 4.0, -0.75, "s", 3, ["n1"]], ["c2", 4.0, 0.75, "s", 4, ["n1"]], ["t1", 5.0, -1.45, "t", 0, ["c1"]], ["t2", 5.0, 1.45, "t", 1, ["c2"]], ["u", 5.1, 0.0, "a", 0, ["c1", "c2"]],
	["d1", 6.05, -0.75, "s", 5, ["u", "t1"]], ["d2", 6.05, 0.75, "s", 6, ["u", "t2"]], ["n2", 7.05, -1.1, "n", 1, ["d1"]], ["n3", 7.05, 1.1, "n", 2, ["d2"]], ["k", 7.95, 0.0, "k", 0, ["n2", "n3"]]]
static var _c := {}
## Все узлы древа героя: где стоит, что даёт, с кем связан.
static func nodes(cls: String) -> Dictionary:
	if _c.has(cls): return _c[cls]
	var N := {"root": {"p": Vector2.ZERO, "kind": "root", "name": "Корень", "icon": "hero", "max": 0, "mods": {}, "trig": {}, "links": [], "col": Color("ffb050"), "abil": ""}}
	for i in 6:
		var own := i % 2 == 0; var B: Array = ARMS[cls][i / 2] if own else COMMON[i / 2]; var an := (i - 1) * TAU / 6.0; var o := Vector2(cos(an), sin(an)); var sd := o.orthogonal() * -1.0; var col := Color(B[1]); var sm: PackedStringArray = String(B[2]).split(" ")
		for q: Array in SKEL:
			var id := "%d%s" % [i, q[0]]; var n := {"p": (o * float(q[1]) + sd * float(q[2])) * RING, "kind": q[3], "max": 1, "trig": {}, "links": [], "col": col, "abil": "", "arm": i}
			match String(q[3]):
				"s": var k := sm[int(q[4])]; n.max = 3; n.name = STEP[k][1]; n.icon = "it_" + String(STEP[k][2]); n.mods = {k: STEP[k][0]}
				"n": _fill(n, B[3][int(q[4])])
				"t": _fill(n, B[4][int(q[4])])
				"k": _fill(n, B[6])
				"a":
					if not own: n.kind = "n"; _fill(n, B[5])
					elif String(B[5]) == "": n.kind = "n"; n.name = "%s: мастер" % Data.CLASSES[cls].ability; n.icon = "ab_" + cls; n.mods = {"abil": 0.4, "acd": 0.15}
					else: n.abil = B[5]; n.name = ABIL[B[5]][0]; n.icon = ABIL[B[5]][3]; n.mods = {}
			N[id] = n; for l: String in q[5]: _link(N, id, "%d%s" % [i, l])
			if q[0] == "a": _link(N, id, "root")
	for i in 6: # тропки между ветвями
		var an := (i - 0.5) * TAU / 6.0; var o := Vector2(cos(an), sin(an))
		for w: Array in [["x", INNER, 2.95, "b2", "b1", "t"], ["y", OUTER, 5.0, "t2", "t1", "t"]]:
			var id := "%d%s" % [i, w[0]]; var n := {"p": o * float(w[2]) * RING, "kind": w[5], "max": 1, "trig": {}, "links": [], "col": Color("c8b8a0") if w[0] == "x" else Color("ff4a5a"), "abil": "", "arm": -1}; _fill(n, (w[1] as Array)[i]); N[id] = n; _link(N, id, "%d%s" % [i, w[3]]); _link(N, id, "%d%s" % [(i + 1) % 6, w[4]])
	_c[cls] = N; return N
static func _fill(n: Dictionary, q: Array) -> void: n.name = q[0]; n.icon = "it_" + String(q[1]); n.mods = q[2]; n.trig = q[3] if q.size() > 3 else {}
static func _link(N: Dictionary, a: String, b: String) -> void: (N[a].links as Array).append(b); (N[b].links as Array).append(a)
static func arm_name(cls: String, i: int) -> String: return ARMS[cls][i / 2][0] if i % 2 == 0 else COMMON[i / 2][0]
static func arm_col(cls: String, i: int) -> Color: return Color(ARMS[cls][i / 2][1] if i % 2 == 0 else COMMON[i / 2][1])

# ---------- Что вложено ----------
static func state(cls: String) -> Dictionary:
	var H: Dictionary = Save.p.hero
	if not H.has(cls): H[cls] = {"lvl": 0, "xp": 0, "extra": 0, "cur": 0, "sets": [{}, {}, {}], "ab": ["", "", ""]}
	return H[cls]
static func taken(cls: String) -> Dictionary: var s := state(cls); return s.sets[int(s.cur)]
static func rank(cls: String, id: String) -> int: return 1 if id == "root" else int(taken(cls).get(id, 0))
static func total(cls: String) -> int: var s := state(cls); return int(s.lvl) + int(s.extra) + int(Save.p.legacy)
static func spent(cls: String) -> int:
	var n := 0; var t := taken(cls)
	for k: String in t: n += int(t[k])
	return n
static func left(cls: String) -> int: return total(cls) - spent(cls)
static func open(cls: String, id: String) -> bool: return rank(cls, id) > 0 or (nodes(cls)[id].links as Array).any(func(l: String) -> bool: return rank(cls, l) > 0)
static func can_add(cls: String, id: String) -> bool: return id != "root" and rank(cls, id) < int(nodes(cls)[id].max) and left(cls) > 0 and open(cls, id)
static func add(cls: String, id: String) -> bool:
	if not can_add(cls, id): return false
	var N := nodes(cls); var t := taken(cls)
	if N[id].abil != "": wield(cls, id)
	t[id] = rank(cls, id) + 1; return true
## Открытых умений может быть несколько, в деле одно. Повторный выбор возвращает родное.
static func wield(cls: String, id: String) -> void: var s := state(cls); s.ab[int(s.cur)] = "" if id == "root" or s.ab[int(s.cur)] == id else id
static func active(cls: String) -> String: var s := state(cls); var id: String = s.ab[int(s.cur)]; return id if id != "" and rank(cls, id) > 0 else ""
## Вернуть очко можно, если от корня по-прежнему дотянешься до всего вложенного.
static func can_remove(cls: String, id: String) -> bool:
	var r := rank(cls, id)
	if id == "root" or r <= 0: return false
	if r > 1: return true
	var N := nodes(cls); var seen := {"root": true}; var q := ["root"]
	while not q.is_empty():
		for l: String in N[q.pop_back()].links: if l != id and not seen.has(l) and rank(cls, l) > 0: seen[l] = true; q.append(l)
	return seen.size() == taken(cls).size()
static func remove(cls: String, id: String) -> bool:
	if not can_remove(cls, id): return false
	var t := taken(cls); t[id] = int(t[id]) - 1; if int(t[id]) <= 0: t.erase(id)
	return true
static func reset(cls: String) -> void: taken(cls).clear()
## Итог: прибавки, особые свойства, умение.
static func sum(cls: String) -> Dictionary:
	var m := {}; var tr := {}; var N := nodes(cls); var t := taken(cls); var act := active(cls); var ab: String = N[act].abil if act != "" and N.has(act) else ""
	for id: String in t:
		if not N.has(id): continue
		var n: Dictionary = N[id]; var r := int(t[id])
		for k: String in n.mods: m[k] = float(m.get(k, 0.0)) + float(n.mods[k]) * r
		for k: String in n.trig: tr[k] = join(tr[k], n.trig[k], k) if tr.has(k) else (n.trig[k] as Array).duplicate()
	return {"mods": m, "trig": tr, "abil": ab}
static func join(a: Array, b: Array, _k: String) -> Array:
	var o := []
	for i in a.size(): o.append(float(a[i]) + float(b[i]))
	return o
static func text(cls: String, id: String) -> String:
	var n: Dictionary = nodes(cls)[id]; var out := []
	if id == "root": return "Отсюда растут все ветви. Очки даёт рост героя: он учится на каждом поверженном враге."
	if n.abil != "": return "%s Готово раз в %d с." % [ABIL[n.abil][1], int(ABIL[n.abil][2])]
	if not (n.mods as Dictionary).is_empty(): var d := Data.describe(n.mods); out.append(d.substr(0, 1).to_upper() + d.substr(1) + ".")
	for k: String in n.trig:
		if k == "spell2": out.append("В поход можно взять второй заговор."); continue
		for it: String in Data.ITEMS: if Data.ITEMS[it].get("t", "") == k: out.append(String(Data.ITEMS[it].text).replace("Лишний прыжок. ", "").format(n.trig[k])); break
	return " ".join(out)
## Опыт героя. Возвращает, на сколько ступеней он вырос.
static func learn(cls: String, n: int) -> int:
	var s := state(cls); var up := 0; if int(s.lvl) >= CAP: return 0
	s.xp = int(s.xp) + n
	while int(s.lvl) < CAP and int(s.xp) >= need(int(s.lvl)): s.xp = int(s.xp) - need(int(s.lvl)); s.lvl = int(s.lvl) + 1; up += 1
	return up
## Умение героя с учётом древа: [имя, описание, перезарядка, значок, ключ].
static func ability(cls: String, ab: String) -> Array:
	if ab != "": var q: Array = ABIL[ab]; return [q[0], q[1], q[2], q[3], ab]
	var c: Dictionary = Data.CLASSES[cls]; return [c.ability, c.ability_text, c.ability_cd, "ab_" + cls, cls]
