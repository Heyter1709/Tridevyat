class_name Drevo
extends RefCounted
## Древо умений: у каждого героя своё. Три его ветви, три общие, между ними тропки. Каждый узел только помогает, но понемногу.
## Очки даёт рост героя. Вложенное можно вернуть в любом безопасном месте.
const CAP := 60                ## последняя ступень героя
const EXTRA := 10              ## столько очков можно докупить за угли
static func need(lvl: int) -> int: return 650 + 210 * lvl
static func extra_cost(n: int) -> int: return 60 + 40 * n

# свойство: [прибавка за очко, имя, значок]
const STEP := {
	"dmg": [0.007, "Сила удара", "whetstone"], "rate": [0.006, "Скорый огонь", "flint"], "reload": [0.015, "Скорый взвод", "pouch"], "mag": [0.02, "Подсумок", "pouch"], "crit": [0.005, "Меткость", "eagle"], "crit_dmg": [0.02, "Лютость", "fang"],
	"head": [0.017, "Бить в голову", "poppy"], "boss": [0.014, "Гроза вожаков", "tooth"], "elite": [0.016, "Гроза лихих", "nail"], "melee": [0.01, "Рубака", "axe"], "area": [0.012, "Широкий размах", "ring"], "near": [0.01, "Вплотную", "hedgehog"], "far": [0.01, "Издалека", "eagle"], "move": [0.008, "На ходу", "boots"],
	"max_hp": [2.5, "Крепость", "belt"], "armor": [1.2, "Дублёная кожа", "chainmail"], "regen": [0.1, "Живица", "onion"], "barrier": [2.0, "Заслон", "mirror"], "revive": [0.05, "Братский долг", "matryoshka"], "healx": [0.02, "Впрок", "honey"], "steal": [0.001, "Кровопийца", "fang"], "speed": [0.005, "Лёгкие ноги", "lapti"],
	"spell": [0.011, "Крепкое слово", "book"], "cdr": [0.01, "Быстрое слово", "hourglass"], "elem": [0.012, "Стихийник", "sun"], "fire": [0.005, "Искра", "flint"], "frost": [0.005, "Стужа", "icicle"], "storm": [0.005, "Разряд", "thunderstone"], "rot": [0.005, "Гниль", "toadstool"], "abil": [0.012, "Дар крови", "wolfpaw"], "acd": [0.01, "Скорый дар", "hourglass"],
	"luck": [0.08, "Везение", "horseshoe"], "gold": [0.015, "Лёгкая рука", "abacus"], "xp": [0.015, "Ученик", "owl"], "embers": [0.02, "Жар рода", "firebird"], "shop": [0.012, "Торговая хватка", "abacus"],
}
# умения сверх родного: имя, что делает, перезарядка, значок
const ABIL := {
	"smith_2": ["Походный горн", "Горн раскалён 7 с: вокруг вас горит всё, что подойдёт на 6 шагов.", 20.0, "it_flint"], "smith_3": ["Раскол земли", "Молотом о землю: вперёд бегут пять разломов, 130 урона каждый, врагов подбрасывает.", 13.0, "it_axe"],
	"witch_2": ["Кипучее слово", "Заговоры готовы сразу, а 8 с после зреют вдвое быстрее.", 26.0, "it_fang"], "witch_3": ["Ведьмин круг", "Кольцо из шести гиблых кочек: всё внутри гниёт 7 с.", 19.0, "it_toadstool"],
	"ranger_2": ["Ливень стрел", "Туча стрел на 4 с накрывает место, куда вы смотрите.", 17.0, "it_nail"], "ranger_3": ["Соколиная стая", "Семь соколов сами находят врагов: по 45 урона.", 16.0, "it_eagle"],
	"jester_2": ["Отвод глаз", "Вместо вас остаётся обманка, а вы 4 с неуязвимы и бежите быстрее.", 20.0, "it_cap"], "jester_3": ["Колесо доли", "Что выпадет: гром, пламя, лёд, гроши, лекарство или всё разом.", 14.0, "p_coin"],
	"bogatyr_2": ["Таран", "Рывок щитом на 16 шагов: 150 урона и оглушение всем на пути.", 14.0, "it_belt"], "bogatyr_3": ["Богатырский клич", "Артель рядом 9 с бьёт на 20% сильнее, а вы получаете заслон.", 24.0, "it_whistle"],
	"pushkar_2": ["Пороховая бочка", "Бросаете бочку. Через полторы секунды 170 урона на 8 шагов вокруг.", 15.0, "it_thunderstone"], "pushkar_3": ["Огневой вал", "Двенадцать ядер падают туда, куда вы смотрите.", 20.0, "it_sun"],
	"guslar_2": ["Плясовая", "Враги вокруг пляшут 4 с и ничего не могут. Вожаков не берёт.", 23.0, "it_bell"], "guslar_3": ["Плач", "7 с молнии бьют всех врагов в 10 шагах.", 21.0, "it_echo"],
	"moroz_2": ["Метель", "8 с метель идёт за вами: студит и ранит всех в 8 шагах.", 21.0, "it_icicle"], "moroz_3": ["Ледяные копья", "Девять копий веером: по 85 урона, насквозь.", 12.0, "it_frostring"],
	"polyanica_2": ["Стая клинков", "Пять сабель летят веером и возвращаются: 55 урона каждая.", 15.0, "w_shashka"], "polyanica_3": ["Наскок", "Прыжок к цели до 18 шагов: 130 урона и оглушение вокруг.", 14.0, "it_boots"],
	"medovar_2": ["Пенный вал", "Волна пены катится вперёд: 110 урона, сбивает с ног и вяжет.", 16.0, "it_kvas"], "medovar_3": ["Хмельной дух", "5 с враги в 9 шагах шатаются: бьют вдвое слабее и через раз промахиваются.", 22.0, "it_mask"],
	"gost_2": ["Водяной столб", "Три столба воды у цели: по 75 урона, подбрасывают.", 15.0, "sp_vodovorot"], "gost_3": ["Косяк", "Двенадцать рыбин сами находят врага: по 28 урона.", 19.0, "it_pearl"],
	"volhv_2": ["Волчья шкура", "10 с урон больше на 20%, бег быстрее, удары лечат.", 24.0, "it_wolfpaw"], "volhv_3": ["Хватка корней", "Корни держат врагов в 10 шагах 3 с и травят: 140 урона.", 18.0, "it_thread"],
}
# ветвь: [имя, цвет, семь малых узлов, три знатных, два боковых, умение ("" — усилить родное), завет]
# знатный: [имя, значок, прибавки, особые свойства]
const ARMS := {
	"smith": [
		["Наковальня", "e8a25a", "armor max_hp barrier armor abil regen max_hp", [["Каменная спина", "chainmail", {"armor": 5.0, "barrier": 7.0}], ["Ответный удар", "hedgehog", {}, {"thorns": [27]}], ["Горн в груди", "sun", {"regen": 0.6, "healx": 0.065}]], [["Тяжёлая поступь", "boots", {"armor": 11.0, "max_hp": 9.0}], ["Закалка болью", "nail", {"low": 0.17}]], "", ["Живой утёс", "belt", {"armor": 18.0, "max_hp": 20.0, "hurt": -0.04}]],
		["Жар", "ff6a2e", "fire elem area dmg fire reload elem", [["Угли в стволе", "flint", {"fire": 0.035}], ["Пожарище", "doll", {}, {"kill_blast": [13, 36]}], ["Сухой порох", "pouch", {"area": 0.065, "mag": 0.065}]], [["Открытое пламя", "sun", {"elem": 0.125}], ["Перекал", "cricket", {"rate": 0.085}]], "smith_2", ["Сердце горна", "firebird", {"fire": 0.075, "elem": 0.17}]],
		["Молот", "d8d0c0", "melee near dmg crit_dmg speed near melee", [["Тяжёлая рука", "axe", {"melee": 0.085, "near": 0.035}], ["Кузнечный мех", "wolfpaw", {}, {"kill_haste": [8]}], ["Раззудись, плечо", "fang", {"crit": 0.025, "crit_dmg": 0.085}]], [["Лицом к лицу", "hedgehog", {"near": 0.105}], ["Сплеча", "axe", {"melee": 0.145}]], "smith_3", ["Кулачный боец", "tooth", {"near": 0.17, "melee": 0.125, "armor": 7.0}]]],
	"witch": [
		["Живая вода", "7dffb0", "regen abil healx max_hp cdr acd regen", [["Травница", "onion", {"regen": 0.5, "healx": 0.085}], ["Сестринский долг", "matryoshka", {"revive": 0.21, "potions": 1.0}], ["Роса", "mirror", {"barrier": 11.0}]], [["Отдать своё", "honey", {"healx": 0.21}], ["Настой полыни", "toadstool", {"regen": 1.0}]], "", ["Хозяйка воды", "livingwater", {"healx": 0.25, "regen": 0.8, "abil": 0.21}]],
		["Слово", "a58bff", "spell cdr area spell elem cdr spell", [["Скороговорка", "hourglass", {"cdr": 0.05}], ["Эхо", "echo", {}, {"spell_echo": [11]}], ["Вещее слово", "book", {"spell": 0.085}]], [["Слово силы", "perun", {"spell": 0.145}], ["Шёпот", "bell", {"cdr": 0.125}]], "witch_2", ["Ведающая", "owl", {"spell": 0.21, "cdr": 0.085}]],
		["Порча", "9be24a", "rot elem crit rot spell steal elem", [["Гнилая игла", "needle", {"rot": 0.035}], ["Мор", "doll", {}, {"kill_blast": [15, 33]}], ["Сглаз", "ring", {"elite": 0.105, "boss": 0.05}]], [["Чёрный глаз", "eagle", {"elem": 0.145}], ["Сделка", "snakecrown", {"dmg": 0.075}]], "witch_3", ["Чёрная ведунья", "toadstool", {"rot": 0.075, "elem": 0.21, "steal": 0.01}]]],
	"ranger": [
		["Верный глаз", "7fe0ff", "crit head crit_dmg far crit head crit_dmg", [["Между глаз", "poppy", {"head": 0.085}], ["Молния вслед", "perun", {}, {"crit_bolt": [33]}], ["Твёрдая рука", "eagle", {"crit": 0.035}]], [["Затаить дыхание", "cricket", {"still": 0.145}], ["Стрелок с утёса", "eagle", {"far": 0.125}]], "", ["Один выстрел", "fang", {"crit_dmg": 0.335, "head": 0.125}]],
		["Лесная тропа", "8fd07a", "speed move reload rate speed mag move", [["Лёгкая нога", "boots", {"dash": 1.0}], ["С ветки на ветку", "carpet", {"air": 0.105}], ["Нахожу на ходу", "lapti", {"move": 0.065}]], [["Налегке", "lapti", {"speed": 0.05}], ["Не стой", "wisp", {"move": 0.125}]], "ranger_2", ["Ветер", "goosefat", {"speed": 0.065, "dash": 1.0, "move": 0.085}, {"dodge": [5]}]],
		["Охота", "ffb050", "elite boss dmg elite mag boss dmg", [["Зверобой", "tooth", {"elite": 0.105}], ["Добить", "needle", {}, {"execute": [5]}], ["Трофеи", "abacus", {"gold": 0.085, "luck": 0.2}]], [["Крупный зверь", "tooth", {"boss": 0.145}], ["Голодный охотник", "wolfpaw", {"low": 0.17}]], "ranger_3", ["Царь охоты", "snakecrown", {"boss": 0.17, "elite": 0.17}]]],
	"jester": [
		["Балаган", "ffd94a", "luck gold abil luck shop gold xp", [["Фартовый", "horseshoe", {"luck": 0.4}], ["Звонкая монета", "abacus", {}, {"gold_dmg": [2]}], ["Торг", "pouch", {"shop": 0.065}]], [["Всё на кон", "horseshoe", {"luck": 0.8}], ["Жадность", "abacus", {"gold": 0.21}]], "", ["Любимец судьбы", "snakecrown", {"luck": 1.2, "choices": 1.0}]],
		["Кувырок", "7fe0ff", "speed rate crit speed move rate reload", [["Лишний кувырок", "boots", {"dash": 1.0}], ["Увёртка", "cap", {}, {"dodge": [5]}], ["Рикошет", "mirror", {}, {"reflect": [8]}]], [["Без кольчуги", "bast", {"speed": 0.04, "rate": 0.05}], ["На цыпочках", "cricket", {"crit": 0.065}]], "jester_2", ["Неуловимый", "cap", {"speed": 0.04}, {"dodge": [10]}]],
		["Шутиха", "ff7ad0", "area rate mag area dmg fire mag", [["Двойной заряд", "matryoshka", {}, {"split": [7]}], ["Хлопушка", "doll", {}, {"kill_blast": [15, 30]}], ["Бездонные карманы", "pouch", {"mag": 0.125}]], [["Сыплю без счёта", "flint", {"rate": 0.105}], ["Кривое ружьё", "nail", {"dmg": 0.09}]], "jester_3", ["Безумный смех", "whistle", {"rate": 0.145, "mag": 0.125}]]],
	"bogatyr": [
		["Щит", "ffd98a", "armor barrier max_hp armor abil barrier revive", [["Червлёный щит", "mirror", {"barrier": 14.0}], ["За други своя", "phoenix", {"revive": 0.25, "max_hp": 8.0}], ["Отбить", "mirror", {}, {"reflect": [10]}]], [["Стою насмерть", "chainmail", {"armor": 16.0}], ["Щит вместо меча", "belt", {"barrier": 20.0}]], "", ["Китеж-стена", "ring", {"armor": 22.0, "barrier": 18.0}]],
		["Удаль", "ff5a3a", "melee near speed melee crit steal dmg", [["Размах", "axe", {"melee": 0.105}], ["Разгон", "wolfpaw", {}, {"kill_haste": [9]}], ["Живая сила", "spoon", {}, {"kill_heal": [3]}]], [["Щит за спину", "bast", {"dmg": 0.085}], ["Последняя сила", "whistle", {"low": 0.21}]], "bogatyr_2", ["Бешеная сеча", "fang", {"melee": 0.17, "near": 0.105, "steal": 0.01}]],
		["Дружина", "8fb8ff", "max_hp regen dmg xp elite max_hp boss", [["Воевода", "snakecrown", {"dmg": 0.035, "max_hp": 7.0}], ["Сытый обоз", "loaf", {"potions": 1.0}], ["Старая школа", "tooth", {"boss": 0.085}]], [["На вожака", "tooth", {"boss": 0.125}], ["Широкая кость", "loaf", {"max_hp": 20.0}]], "bogatyr_3", ["Святогорова сила", "axe", {"dmg": 0.105, "max_hp": 27.0}]]],
	"pushkar": [
		["Лафет", "c9d86a", "abil acd area abil mag acd area", [["Второй расчёт", "hourglass", {"acd": 0.085}], ["Чугунные ядра", "thunderstone", {"abil": 0.125}], ["Осколки", "ring", {"area": 0.065}]], [["Станок", "belt", {"abil": 0.21}], ["Береги порох", "pouch", {"mag": 0.17}]], "", ["Батарея", "perun", {"abil": 0.335, "acd": 0.105}]],
		["Порох", "ff7a26", "area dmg fire area reload dmg area", [["Густой дым", "ring", {"area": 0.085}], ["Цепной подрыв", "doll", {}, {"kill_blast": [17, 42]}], ["Готовые картузы", "pouch", {"reload": 0.105}]], [["Двойной навес", "thunderstone", {"dmg": 0.105}], ["Рассыпной", "nail", {"area": 0.145}]], "pushkar_2", ["Царь-пушка", "sun", {"dmg": 0.17, "area": 0.125}]],
		["Прицел", "8fe8ff", "far crit boss far crit_dmg boss reload", [["Дальний бой", "eagle", {"far": 0.065}], ["Первый залп", "cricket", {}, {"first_shot": [30]}], ["Осадный навык", "tooth", {"boss": 0.085}]], [["С дальнего холма", "eagle", {"far": 0.125}], ["С упора", "belt", {"still": 0.145}]], "pushkar_3", ["Осада", "snakecrown", {"boss": 0.21, "still": 0.125}]]],
	"guslar": [
		["Былина", "ffd98a", "abil acd regen abil xp healx speed", [["Запев", "hourglass", {"acd": 0.065}], ["Колыбельная", "honey", {"healx": 0.125, "regen": 0.4}], ["Слава", "owl", {"xp": 0.085, "embers": 0.085}]], [["Долгий запев", "book", {"abil": 0.21}], ["Тихий голос", "bell", {"regen": 0.8}]], "", ["Вещий Боян", "echo", {"abil": 0.295, "xp": 0.105, "max_hp": 9.0}]],
		["Струны", "a58bff", "storm elem rate storm crit elem rate", [["Медная струна", "thunderstone", {"storm": 0.035}], ["Гром в перстах", "perun", {}, {"crit_bolt": [36]}], ["Перебор", "cricket", {"rate": 0.05}]], [["Натянутая струна", "thread", {"rate": 0.09}], ["Гроза", "perun", {"elem": 0.145}]], "guslar_2", ["Перуновы гусли", "thunderstone", {"storm": 0.075, "elem": 0.19}]],
		["Сказка", "ff9ae0", "spell cdr luck spell cdr luck area", [["Присказка", "hourglass", {"cdr": 0.05}], ["Повтор", "echo", {}, {"spell_echo": [10]}], ["Сказочный выбор", "rooster_i", {"choices": 1.0}]], [["Слово вместо струн", "book", {"spell": 0.125}], ["Небылица", "horseshoe", {"luck": 0.6}]], "guslar_3", ["Сказитель", "owl", {"spell": 0.17, "cdr": 0.105}]]],
	"moroz": [
		["Трескун", "8fe0ff", "abil frost acd area abil elem frost", [["Ледяное дыхание", "icicle", {"frost": 0.035}], ["Скользкий след", "frostring", {}, {"dash_frost": [30]}], ["Широкая стужа", "ring", {"area": 0.085}]], [["Лютый холод", "icicle", {"abil": 0.19}], ["Ледяная кровь", "frostring", {"frost": 0.05}]], "", ["Вечная стужа", "icicle", {"frost": 0.085, "abil": 0.17}]],
		["Лёд", "c9e8ff", "armor barrier max_hp armor barrier regen max_hp", [["Ледяной щит", "mirror", {"barrier": 14.0}], ["Иней на плечах", "hedgehog", {}, {"thorns": [30]}], ["Наст", "chainmail", {"armor": 7.0}]], [["Промёрзший доспех", "chainmail", {"armor": 16.0}], ["Тонкий лёд", "mirror", {"barrier": 22.0}]], "moroz_2", ["Ледник", "belt", {"armor": 20.0, "barrier": 20.0}]],
		["Копьё", "7f9aff", "dmg crit_dmg far crit dmg boss crit_dmg", [["Острый скол", "fang", {"crit_dmg": 0.125}], ["Разбить лёд", "needle", {}, {"execute": [5]}], ["Литой наконечник", "whetstone", {"dmg": 0.04}]], [["Хрупкость", "needle", {"crit": 0.06}], ["Сосулька", "icicle", {"far": 0.125}]], "moroz_3", ["Морозный суд", "snakecrown", {"crit_dmg": 0.295, "boss": 0.125}]]],
	"volhv": [
		["Медведь", "c99a5a", "abil acd max_hp abil armor acd max_hp", [["Когти бурого", "wolfpaw", {"abil": 0.105}], ["Лёгкий на подъём", "hourglass", {"acd": 0.085}], ["Медвежья шкура", "bast", {"max_hp": 11.0, "armor": 4.0}]], [["Кормить зверя", "honey", {"abil": 0.21}], ["Зимняя спячка", "loaf", {"regen": 1.0}]], "", ["Хозяин леса", "snakecrown", {"abil": 0.38, "max_hp": 14.0}]],
		["Зверь", "ff8a5a", "steal speed melee crit steal near move", [["Вкус крови", "fang", {"steal": 0.005}], ["Гон", "wolfpaw", {}, {"kill_haste": [10]}], ["Чутьё", "eagle", {"crit": 0.035}]], [["Волчий голод", "spoon", {"steal": 0.015}], ["Звериный нрав", "tooth", {"near": 0.125}]], "volhv_2", ["Волколак", "fang", {"steal": 0.015, "speed": 0.05, "near": 0.105}]],
		["Корни", "8fd07a", "rot spell elem rot regen area spell", [["Грибница", "toadstool", {"rot": 0.035}], ["Перегной", "spoon", {}, {"kill_heal": [2]}], ["Лесной наговор", "book", {"spell": 0.075}]], [["Топкое место", "toadstool", {"elem": 0.125}], ["Старый завет", "book", {"spell": 0.125}]], "volhv_3", ["Чаща", "thread", {"rot": 0.075, "elem": 0.145, "regen": 0.8}]]],
	"polyanica": [
		["Сеча", "ff8a5a", "abil acd melee abil speed acd melee", [["Крылатый взмах", "axe", {"abil": 0.12}], ["Второе дыхание", "hourglass", {"acd": 0.08}], ["Острая грань", "whetstone", {"melee": 0.1}]], [["Без оглядки", "boots", {"speed": 0.03, "abil": 0.06}], ["Широкий круг", "ring", {"area": 0.08}]], "", ["Дочь ветра", "snakecrown", {"abil": 0.25, "acd": 0.08, "speed": 0.03}]],
		["Удаль", "ffd94a", "crit rate near crit_dmg steal crit rate", [["Искусный выпад", "needle", {"crit": 0.03, "crit_dmg": 0.08}], ["Кураж", "wolfpaw", {}, {"kill_haste": [9]}], ["Добивающий", "fang", {}, {"execute": [5]}]], [["Лихая", "cricket", {"rate": 0.06}], ["Лицом к врагу", "hedgehog", {"near": 0.08}]], "polyanica_2", ["Царь-девица", "firebird", {"crit": 0.05, "melee": 0.12, "steal": 0.003}]],
		["Наездница", "8fd07a", "speed move max_hp barrier dmg speed armor", [["Лишний рывок", "boots", {"dash": 1.0}], ["Уклон", "cap", {}, {"dodge": [5]}], ["Соколиный взлёт", "carpet", {"air": 0.1}]], [["Чешуя", "chainmail", {"armor": 7.0}], ["Рубаха-заговор", "bast", {"barrier": 10.0}]], "polyanica_3", ["Удалая голова", "whistle", {"speed": 0.04, "move": 0.08, "barrier": 12.0}]]],
	"medovar": [
		["Братина", "ffc24a", "abil healx regen abil acd max_hp healx", [["Крепкий настой", "honey", {"abil": 0.12}], ["Полная чаша", "loaf", {"potions": 1.0}], ["Душа нараспашку", "matryoshka", {"revive": 0.2, "healx": 0.06}]], [["Долгий пир", "hourglass", {"acd": 0.08}], ["Тёплый дух", "onion", {"regen": 0.4}]], "", ["Хозяин застолья", "snakecrown", {"abil": 0.22, "healx": 0.12, "regen": 0.5}]],
		["Брага", "ff9a3a", "area dmg mag area reload elem dmg", [["Ядрёная", "ring", {"area": 0.09}], ["Взболтать", "doll", {}, {"kill_blast": [15, 40]}], ["Бездонный бочонок", "pouch", {"mag": 0.14}]], [["Скорый розлив", "pouch", {"reload": 0.1}], ["Первак", "flint", {"fire": 0.03}]], "medovar_2", ["Царь-бочка", "sun", {"area": 0.12, "dmg": 0.06}]],
		["Закалка", "c99a5a", "max_hp armor barrier max_hp armor boss regen", [["Широкая спина", "belt", {"max_hp": 14.0}], ["Обручи", "chainmail", {"armor": 8.0}], ["Море по колено", "spoon", {}, {"kill_heal": [2]}]], [["Не буянь", "mirror", {"barrier": 12.0}], ["Стойкий", "hedgehog", {}, {"thorns": [24]}]], "medovar_3", ["Дубовая кость", "livingwater", {"max_hp": 22.0, "armor": 8.0}]]],
	"gost": [
		["Невод", "5fc8ff", "abil acd frost abil area acd elem", [["Мелкая ячея", "ring", {"area": 0.08}], ["Крепкий узел", "thread", {"abil": 0.12}], ["Холодное море", "icicle", {"frost": 0.03}]], [["Скорый заброс", "hourglass", {"acd": 0.08}], ["Солёная вода", "echo", {"elem": 0.09}]], "", ["Морская доля", "snakecrown", {"abil": 0.24, "frost": 0.03, "acd": 0.06}]],
		["Острога", "d8d0c0", "head crit far dmg crit_dmg reload boss", [["Меткий глаз", "eagle", {"head": 0.1}], ["Китобой", "tooth", {"boss": 0.09}], ["Первый бросок", "cricket", {}, {"first_shot": [28]}]], [["Дальний заплыв", "eagle", {"far": 0.09}], ["Смоляной канат", "thread", {"reload": 0.1}]], "gost_2", ["Гроза глубин", "fang", {"crit_dmg": 0.2, "head": 0.1}]],
		["Барыш", "ffc53d", "gold luck shop xp luck gold speed", [["Купеческое слово", "abacus", {"shop": 0.06}], ["Звонкий довод", "horseshoe", {}, {"gold_dmg": [3]}], ["Щедрый торг", "rooster_i", {"choices": 1.0}]], [["Попутный ветер", "goosefat", {"speed": 0.03}], ["Счастливый якорь", "ring", {"luck": 0.6}]], "gost_3", ["Тридцать кораблей", "snakecrown", {"gold": 0.12, "luck": 0.8, "dmg": 0.05}]]],
}
const COMMON := [
	["Сила", "ff6a4a", "dmg reload crit rate mag dmg crit_dmg", [["Рука деда", "axe", {"dmg": 0.03}], ["Полный подсумок", "pouch", {"mag": 0.105, "reload": 0.04}], ["Убийца вожаков", "tooth", {"boss": 0.065, "elite": 0.065}]], [["Горячий ствол", "flint", {"rate": 0.075}], ["Тяжёлая пуля", "nail", {"dmg": 0.085}]], ["Точный расчёт", "eagle", {"crit": 0.025, "head": 0.04}], ["Рука Святогора", "sun", {"dmg": 0.085, "rate": 0.04}]],
	["Тело", "6fce5a", "max_hp armor regen max_hp speed barrier armor", [["Древесный сок", "onion", {"regen": 0.4, "healx": 0.04}], ["Вторая весна", "phoenix", {"max_hp": 8.0}], ["Долгий рывок", "boots", {"dash": 1.0}]], [["Толстая кость", "belt", {"max_hp": 16.0}], ["Жилистый", "lapti", {"speed": 0.04}]], ["Летун", "carpet", {"jumps": 1.0}], ["Тысячелетний дуб", "livingwater", {"max_hp": 29.0, "armor": 8.0}]],
	["Доля", "ffc53d", "spell gold luck cdr xp embers luck", [["Второй заговор", "echo", {}, {"spell2": [1]}], ["Бабкин подарок", "spoon", {"start_item": 1.0}], ["Щедрый выбор", "rooster_i", {"choices": 1.0}]], [["Должник Лиха", "horseshoe", {"luck": 0.8}], ["Скупой", "abacus", {"gold": 0.19}]], ["Заначка", "pouch", {"start_gold": 30.0, "potions": 1.0, "reroll": 1.0}], ["Живой Огонь", "firebird", {"dmg": 0.04, "spell": 0.065, "max_hp": 9.0, "embers": 0.125}]],
]
const INNER := [["Быстрые руки", "pouch", {"reload": 0.065}], ["Бычья шея", "loaf", {"max_hp": 7.0}], ["Кровь с молоком", "onion", {"regen": 0.3}], ["Лисий шаг", "goosefat", {"speed": 0.015}], ["Сорочий глаз", "ring", {"luck": 0.2}], ["Тихий наговор", "bell", {"cdr": 0.035}]]
const OUTER := [["Стеклянная сабля", "needle", {"dmg": 0.125}], ["Долг крови", "fang", {"steal": 0.01}], ["Мёртвая хватка", "chainmail", {"hurt": -0.065}], ["Порожний короб", "owl", {"xp": 0.125}], ["Пан или пропал", "horseshoe", {"crit": 0.085}], ["Чужое слово", "book", {"spell": 0.125}]]
const FAR := [["Стеклянный глаз", "ring", {"crit": 0.02, "head": 0.05}], ["Крепкий узелок", "thread", {"barrier": 8.0, "armor": 4.0}], ["Горячее сердце", "ember", {"elem": 0.06, "area": 0.04}], ["Лёгкий посох", "book", {"spell": 0.05, "cdr": 0.03}], ["Верный товарищ", "chain", {"revive": 0.15, "healx": 0.05}], ["Дорожная сума", "satchel", {"mag": 0.06, "gold": 0.05}]]
const RING := 88.0
# узел ветви: [ключ, кольцо, вбок, вид, номер в списке, соседи]
const SKEL := [["a", 1.05, 0.0, "s", 0, []], ["b1", 2.0, -0.62, "s", 1, ["a"]], ["b2", 2.0, 0.62, "s", 2, ["a"]], ["n1", 3.05, 0.0, "n", 0, ["b1", "b2"]], ["c1", 4.0, -0.75, "s", 3, ["n1"]], ["c2", 4.0, 0.75, "s", 4, ["n1"]], ["t1", 5.0, -1.45, "t", 0, ["c1"]], ["t2", 5.0, 1.45, "t", 1, ["c2"]], ["u", 5.1, 0.0, "a", 0, ["c1", "c2"]],
	["d1", 6.05, -0.75, "s", 5, ["u", "t1"]], ["d2", 6.05, 0.75, "s", 6, ["u", "t2"]], ["n2", 7.05, -1.1, "n", 1, ["d1"]], ["n3", 7.05, 1.1, "n", 2, ["d2"]], ["k", 7.95, 0.0, "k", 0, ["n2", "n3"]],
	["w1", 6.35, -2.35, "s", 0, ["t1"]], ["w2", 6.35, 2.35, "s", 4, ["t2"]], ["v1", 7.85, -2.55, "g", 0, ["w1"]], ["v2", 7.85, 2.55, "g", 1, ["w2"]], ["e1", 8.95, -0.95, "s", 1, ["k"]], ["e2", 8.95, 0.95, "s", 2, ["k"]], ["g1", 9.95, -1.75, "g", 2, ["e1"]], ["g2", 9.95, 1.75, "g", 3, ["e2"]], ["z", 10.4, 0.0, "z", 0, ["e1", "e2"]]]
## Имена дальних узлов: по свойству, которое они растят.
const BIG := {"dmg": "Богатырская рука", "rate": "Без передышки", "reload": "Ловкие пальцы", "mag": "Глубокий карман", "crit": "Зоркое око", "crit_dmg": "Лютый удар", "head": "Прямо в лоб", "boss": "Гроза царей", "elite": "Лихо на лихо", "melee": "Хозяин клинка", "area": "Раздолье", "near": "Плечом к плечу", "far": "За версту", "move": "Лёгок на помине", "air": "Не касаясь земли", "max_hp": "Кровь с молоком", "armor": "Бычья кожа", "regen": "Живая жила", "barrier": "Второй щит", "revive": "Братство", "healx": "Впрок и вдоволь", "steal": "Злая кровь", "speed": "Семимильный шаг", "spell": "Вещие уста", "cdr": "Скорая молва", "elem": "Хозяин стихий", "fire": "Негасимый", "frost": "Студёная рука", "storm": "Гневный гром", "rot": "Чёрная хворь", "abil": "Родовой дар", "acd": "Нетерпеливый", "luck": "Баловень", "gold": "Полная мошна", "xp": "Дедова наука", "embers": "Хранитель огня", "shop": "Свой человек"}
static var _c := {}
## Дальний узел растит сразу два свойства своей ветви.
static func _grand(n: Dictionary, sm: PackedStringArray, i: int) -> void:
	var u := []
	for k in sm: if k not in u: u.append(k)
	var a: String = u[i % u.size()]; var b: String = u[(i + 1) % u.size()]; n.kind = "n"; n.name = BIG[a]; n.icon = "it_" + String(STEP[a][2]); n.mods = {a: float(STEP[a][0]) * 2.0}; if b != a: n.mods[b] = float(STEP[b][0])
## Верхушка ветви: понемногу всего, чем она живёт.
static func _crown(n: Dictionary, sm: PackedStringArray, nm: String) -> void:
	n.kind = "k"; n.name = "Крона: " + nm.to_lower(); n.icon = "it_oak"; n.mods = {}; for k in sm: n.mods[k] = float(STEP[k][0]) * 1.5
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
				"g": _grand(n, sm, int(q[4]))
				"z": _crown(n, sm, B[0])
				"a":
					if not own: n.kind = "n"; _fill(n, B[5])
					elif String(B[5]) == "": n.kind = "n"; n.name = "%s: мастер" % Data.CLASSES[cls].ability; n.icon = "ab_" + cls; n.mods = {"abil": 0.06, "acd": 0.03}
					else: n.abil = B[5]; n.name = ABIL[B[5]][0]; n.icon = ABIL[B[5]][3]; n.mods = {}
			N[id] = n; for l: String in q[5]: _link(N, id, "%d%s" % [i, l])
			if q[0] == "a": _link(N, id, "root")
	for i in 6: # тропки между ветвями
		var an := (i - 0.5) * TAU / 6.0; var o := Vector2(cos(an), sin(an))
		for w: Array in [["x", INNER, 2.95, "b2", "b1", "t"], ["y", OUTER, 5.0, "t2", "t1", "t"], ["o", FAR, 7.55, "w2", "w1", "t"]]:
			var id := "%d%s" % [i, w[0]]; var n := {"p": o * float(w[2]) * RING, "kind": w[5], "max": 1, "trig": {}, "links": [], "col": {"x": Color("c8b8a0"), "y": Color("e8a05a"), "o": Color("9fb8e8")}[w[0]], "abil": "", "arm": -1}; _fill(n, (w[1] as Array)[i]); N[id] = n; _link(N, id, "%d%s" % [i, w[3]]); _link(N, id, "%d%s" % [(i + 1) % 6, w[4]])
	_c[cls] = N; return N
## Знатные узлы записаны в полную силу, а дают долю от неё: так всё древо можно подтянуть одной строкой.
const WHOLE := ["dash", "jumps", "lives", "potions", "start_item", "start_gold", "choices", "reroll"]   ## штуки, их не дробим
const BODY := ["max_hp", "armor", "barrier", "regen", "healx", "revive", "speed", "hurt", "luck", "gold", "xp", "embers", "shop", "steal"]
static func _fill(n: Dictionary, q: Array) -> void:
	n.name = q[0]; n.icon = "it_" + String(q[1]); n.mods = {}; n.trig = {}
	for k: String in q[2]: n.mods[k] = float(q[2][k]) if k in WHOLE else snappedf(float(q[2][k]) * (0.55 if k in BODY else 0.4), 1.0 if k in ["max_hp", "armor", "barrier"] else (0.05 if k in ["regen", "luck"] else 0.005))
	if q.size() > 3: for k: String in q[3]: n.trig[k] = (q[3][k] as Array).map(func(x: float) -> float: return maxf(roundf(x * 0.55), 1.0))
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
	if n.abil != "": return "%s Готово раз в %d с." % [Data.abil_text(ABIL[n.abil][1]), int(ABIL[n.abil][2])]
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
	if ABIL.has(ab): var q: Array = ABIL[ab]; return [q[0], Data.abil_text(q[1]), q[2], q[3], ab]
	var c: Dictionary = Data.CLASSES[cls]; return [c.ability, Data.abil_text(c.ability_text), c.ability_cd, "ab_" + cls, cls]
