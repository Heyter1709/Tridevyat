extends Node
## Всё содержимое игры: герои, оружие, заговоры, обереги, дары, враги, земли, Древо рода.

const RARITY := ["Простое", "Доброе", "Редкое", "Дивное", "Сказочное", "Легендарное", "Проклятое"] # шестая ступень только у оберегов
const RARITY_COL := [Color("c9c2b2"), Color("7fc36a"), Color("5aa7ee"), Color("c07bf0"), Color("ffb13d"), Color("ff5a3c"), Color("ff4d8d")]
const RARITY_MULT := [1.0, 1.07, 1.14, 1.22, 1.3, 1.3]
const ELEM := {"fire": Color("ff7a26"), "frost": Color("7fdcff"), "storm": Color("a58bff"), "rot": Color("9be24a"), "": Color("ffe9c0")}
const ELEM_NAME := {"fire": "огонь", "frost": "мороз", "storm": "гроза", "rot": "гниль"}

# ---------- Герои ----------
const CLASSES := {
	"smith": {"name": "Кремень", "role": "Кузнец", "model": "hero_smith", "hp": 140.0, "speed": 6.9, "weapon": "pishal", "spell": "chur",
		"text": "Стоит насмерть. Каждый враг в пяти шагах прибавляет ему 2 брони, но не больше 16.", "mods": {"armor": 20.0, "melee": 0.12},
		"ability": "Наковальня", "ability_text": "Удар о землю: урон 90, оглушение на 2 с вокруг. Вы получаете заслон в 27 здоровья.", "ability_cd": 16.0,
		"a": Color("b5392c"), "b": Color("d9a441")},
	"witch": {"name": "Полынь", "role": "Ведунья", "model": "hero_witch", "hp": 95.0, "speed": 7.2, "weapon": "zharpero", "spell": "rooster",
		"text": "Сильна словом. Третий заговор подряд бьёт на треть сильнее.", "mods": {"spell": 0.15, "cdr": 0.1},
		"ability": "Живая вода", "ability_text": "Круг исцеления на 6 с: 4 здоровья в секунду артели. Поднимает павших рядом.", "ability_cd": 24.0,
		"a": Color("3f7f4c"), "b": Color("e2cf9a")},
	"ranger": {"name": "Сокол", "role": "Лучница", "model": "hero_ranger", "hp": 100.0, "speed": 7.7, "weapon": "samostrel", "spell": "storm",
		"text": "Бьёт в голову. Урон в голову выше на 12%, есть второй прыжок.", "mods": {"head": 0.12, "crit": 0.05, "jumps": 1.0},
		"ability": "Соколиный глаз", "ability_text": "На 7 с видны все враги, шанс точного удара выше на 18%.", "ability_cd": 20.0,
		"a": Color("2f6d8a"), "b": Color("d8b24a")},
	"jester": {"name": "Бубен", "role": "Скоморох", "model": "hero_jester", "hp": 105.0, "speed": 7.4, "weapon": "samopal", "spell": "whirl",
		"text": "Любимец удачи. Больше грошей, лучше находки, лишний рывок.", "mods": {"luck": 1.0, "gold": 0.25, "dash": 1.0},
		"ability": "Петрушка", "ability_text": "Бросает куклу: 5 с враги бегут к ней и пляшут, затем взрыв на 160 урона.", "ability_cd": 18.0,
		"a": Color("8a3f9c"), "b": Color("e8b53c")},
	"bogatyr": {"name": "Святогор", "role": "Богатырь", "model": "hero_bogatyr", "hp": 170.0, "speed": 6.6, "weapon": "sekira", "spell": "chur", "price": 150,
		"text": "Стена артели. Чем меньше здоровья, тем крепче броня: до 40 сверху.", "mods": {"armor": 25.0, "melee": 0.1},
		"ability": "Ни шагу назад", "ability_text": "Купол на 6 с: вражеские снаряды гаснут, урон внутри вдвое ниже. Удар щитом: 70 урона вокруг.", "ability_cd": 22.0,
		"a": Color("8c2f2a"), "b": Color("d9a441")},
	"pushkar": {"name": "Фитиль", "role": "Пушкарь", "model": "hero_pushkar", "hp": 110.0, "speed": 7.1, "weapon": "gromoboy", "spell": "rooster", "price": 220,
		"text": "Порох любит счёт. Взрывы шире на 12%, запас больше на пятую часть.", "mods": {"area": 0.12, "mag": 0.2},
		"ability": "Пушка-хлопушка", "ability_text": "Ставит на землю пушку: 14 с сама бьёт ближних врагов ядрами по 19 урона.", "ability_cd": 24.0,
		"a": Color("3f5a3a"), "b": Color("c9713c")},
	"guslar": {"name": "Боян", "role": "Сказитель", "model": "hero_guslar", "hp": 100.0, "speed": 7.2, "weapon": "gusli", "spell": "bees", "price": 260,
		"text": "Голос артели. Опыт идёт на 15% быстрее, стихии бьют на 10% злее.", "mods": {"xp": 0.15, "elem": 0.1},
		"ability": "Былина", "ability_text": "Песня идёт за вами 9 с: артель рядом стреляет на 10% чаще, бежит быстрее и понемногу лечится.", "ability_cd": 25.0,
		"a": Color("6a3f8c"), "b": Color("e2cf9a")},
	"moroz": {"name": "Студенец", "role": "Воевода зимы", "model": "hero_moroz", "hp": 130.0, "speed": 6.9, "weapon": "stuzhemet", "spell": "frost", "price": 320,
		"text": "Стынь в крови. По скованным стужей врагам бьёт на 10% больнее.", "mods": {"frost": 0.06, "max_hp": 10.0},
		"ability": "Трескун", "ability_text": "Стужа на 9 шагов: 85 урона, лёд сковывает врагов, а земля 5 с держит их за ноги.", "ability_cd": 20.0,
		"a": Color("2f6fc0"), "b": Color("e6eaf0")},
	"volhv": {"name": "Бурый", "role": "Волхв", "model": "hero_volhv", "hp": 120.0, "speed": 7.3, "weapon": "posoh", "spell": "bog", "price": 400,
		"text": "Лес за него. Каждое убийство возвращает каплю здоровья, гниль ложится чаще.", "mods": {"rot": 0.06, "spell": 0.06},
		"ability": "Медвежий дух", "ability_text": "Зовёт духа-медведя на 13 с: он рвёт врагов по 15 урона и уводит их на себя.", "ability_cd": 26.0,
		"a": Color("4a5a2e"), "b": Color("b98a4a")},
	"polyanica": {"name": "Настасья", "role": "Поляница", "model": "hero_polyanica", "hp": 115.0, "speed": 7.6, "weapon": "shashka", "spell": "sickle", "price": 460,
		"text": "Удалая наездница. Первый удар после рывка бьёт на 25% больнее.", "mods": {"melee": 0.08, "dash": 1.0},
		"ability": "Сеча", "ability_text": "3 с кружит с саблями: 38 урона дважды в секунду всем в четырёх шагах, а раны вдвое легче.", "ability_cd": 19.0,
		"a": Color("a8323a"), "b": Color("e0b04a")},
	"medovar": {"name": "Хмель", "role": "Медовар", "model": "hero_medovar", "hp": 135.0, "speed": 6.9, "weapon": "medomet", "spell": "skatert", "price": 520,
		"text": "Поит всю артель. Его зелье вполсилы лечит и тех, кто рядом, а в поход берёт на одно больше.", "mods": {"potions": 1.0, "healx": 0.1},
		"ability": "Братина", "ability_text": "Лужа медовухи на 7 с: своим 2 здоровья в секунду и урон выше на 8%, чужие вязнут по колено.", "ability_cd": 24.0,
		"a": Color("9a5a24"), "b": Color("f0c24a")},
	"gost": {"name": "Садко", "role": "Заморский гость", "model": "hero_gost", "hp": 110.0, "speed": 7.2, "weapon": "ostroga", "spell": "vodovorot", "price": 580,
		"text": "Торг знает с пелёнок. Лавка дешевле на 12%, грошей больше на 15%.", "mods": {"shop": 0.12, "gold": 0.15},
		"ability": "Живоловка", "ability_text": "Бросает сеть: 40 урона, враги в шести шагах спутаны на 3 с.", "ability_cd": 21.0,
		"a": Color("1f5f78"), "b": Color("e2c890")},
}

# ---------- Оружие ----------
# mode: hitscan, pellet, bolt (снаряд), lob (граната), stream, chain, melee, disc
const WEAPONS := {
	"pishal": {"name": "Пищаль", "model": "w_pishal", "mode": "pellet", "dmg": 4.4, "pellets": 9, "rate": 1.3, "mag": 6, "reload": 2.1, "spread": 4.6, "range": 22.0, "fall": Vector2(7, 20), "auto": false, "kick": 5.0, "knock": 6.0, "sfx": "shotgun", "text": "Сноп дроби. Вблизи сметает с ног.", "ads_fov": 62.0, "elem": "", "echance": 0.0},
	"samopal": {"name": "Самопал", "model": "w_samopal", "mode": "hitscan", "dmg": 18.0, "pellets": 1, "rate": 3.4, "mag": 6, "reload": 1.45, "spread": 0.7, "range": 48.0, "fall": Vector2(16, 44), "auto": false, "kick": 3.0, "knock": 3.0, "sfx": "revolver", "text": "Точный и злой. Последняя пуля барабана всегда бьёт в самое больное.", "ads_fov": 55.0, "elem": "", "echance": 0.0},
	"samostrel": {"name": "Самострел", "model": "w_samostrel", "mode": "bolt", "dmg": 7.8, "pellets": 1, "rate": 8.0, "mag": 32, "reload": 1.9, "spread": 1.3, "range": 46.0, "fall": Vector2(18, 44), "auto": true, "kick": 1.0, "knock": 1.0, "speed": 85.0, "sfx": "crossbow", "text": "Скорострельные болты. Просто, надёжно, без чудес.", "ads_fov": 58.0, "elem": "", "echance": 0.0},
	"gromoboy": {"name": "Громобой", "model": "w_gromoboy", "mode": "lob", "dmg": 37.0, "pellets": 1, "rate": 1.25, "mag": 5, "reload": 2.5, "spread": 0.8, "range": 36.0, "fall": Vector2(36, 36), "auto": false, "kick": 6.0, "knock": 9.0, "speed": 30.0, "blast": 3.3, "sfx": "mortar", "text": "Ручная мортира. Бочонок отскакивает и рвётся.", "ads_fov": 66.0, "elem": "", "echance": 0.0},
	"zharpero": {"name": "Жар-перо", "model": "w_zharpero", "mode": "bolt", "dmg": 9.0, "pellets": 1, "rate": 5.6, "mag": 26, "reload": 1.7, "spread": 1.6, "range": 34.0, "fall": Vector2(16, 34), "auto": true, "kick": 1.2, "knock": 1.0, "speed": 38.0, "homing": 4.5, "sfx": "feather", "text": "Перо Жар-птицы. Искры сами доворачивают на врага и жгут.", "ads_fov": 62.0, "elem": "fire", "echance": 0.28},
	"gusli": {"name": "Гусли-самогуды", "model": "w_gusli", "mode": "chain", "dmg": 6.6, "pellets": 1, "rate": 4.6, "mag": 42, "reload": 1.9, "spread": 5.0, "range": 15.0, "fall": Vector2(9, 15), "auto": true, "kick": 0.7, "knock": 0.5, "chain": 3, "sfx": "gusli", "text": "Молния бьёт недалеко, зато скачет по толпе и с каждым прыжком слабеет вдвое. Чем дольше играешь, тем быстрее бьёт.", "ads_fov": 64.0, "elem": "storm", "echance": 0.22},
	"samovarka": {"name": "Самоварка", "model": "w_samovarka", "mode": "stream", "dmg": 4.0, "pellets": 1, "rate": 13.0, "mag": 95, "reload": 2.3, "spread": 9.0, "range": 9.0, "fall": Vector2(5, 9), "auto": true, "kick": 0.25, "knock": 0.4, "sfx": "flame", "text": "Самовар на угле. Струя огня: первому полный жар, остальным что останется.", "ads_fov": 68.0, "elem": "fire", "echance": 0.2},
	"fuzeya": {"name": "Морозная фузея", "model": "w_fuzeya", "mode": "hitscan", "dmg": 66.0, "pellets": 1, "rate": 0.95, "mag": 5, "reload": 2.4, "spread": 0.1, "range": 80.0, "fall": Vector2(50, 80), "auto": false, "kick": 7.0, "knock": 5.0, "pierce": 1, "headmul": 2.3, "sfx": "sniper", "text": "Дальний бой. Пуля идёт сквозь врага и студит кровь.", "ads_fov": 26.0, "elem": "frost", "echance": 1.0},
	"kladenets": {"name": "Меч-кладенец", "model": "w_kladenets", "mode": "melee", "dmg": 18.0, "pellets": 1, "rate": 2.1, "mag": 0, "reload": 0.0, "spread": 0.0, "range": 3.6, "fall": Vector2(9, 9), "auto": true, "kick": 1.5, "knock": 5.0, "sfx": "sword", "text": "Рубит всех перед собой. Третий взмах пускает волну. Правая кнопка: защита.", "ads_fov": 74.0, "elem": "", "echance": 0.0},
	"kolovrat": {"name": "Коловрат", "model": "w_kolovrat", "mode": "disc", "dmg": 21.0, "pellets": 1, "rate": 1.9, "mag": 10, "reload": 1.8, "spread": 0.5, "range": 34.0, "fall": Vector2(16, 34), "auto": true, "kick": 2.4, "knock": 2.0, "speed": 42.0, "bounce": 2, "sfx": "disc", "text": "Солнечный диск. Скачет от врага к врагу, до трёх целей.", "ads_fov": 60.0, "elem": "fire", "echance": 0.12},
	"obrez": {"name": "Обрез", "model": "w_obrez", "mode": "pellet", "dmg": 3.9, "pellets": 13, "rate": 2.7, "mag": 2, "reload": 1.15, "spread": 7.5, "range": 15.0, "fall": Vector2(5, 14), "auto": false, "kick": 9.0, "knock": 9.0, "sfx": "shotgun2", "text": "Два ствола, два веских слова. Отдача отбрасывает и вас.", "ads_fov": 66.0, "elem": "", "echance": 0.0},
	"luk": {"name": "Тугой лук", "model": "w_luk", "mode": "bow", "dmg": 42.0, "pellets": 1, "rate": 1.25, "mag": 0, "reload": 0.0, "spread": 0.15, "range": 60.0, "fall": Vector2(30, 60), "auto": true, "kick": 2.0, "knock": 4.0, "speed": 88.0, "pierce": 1, "headmul": 2.2, "sfx": "bow", "text": "Держите, чтобы натянуть. Полная тяга бьёт втрое сильнее. Стрел без счёта.", "ads_fov": 48.0, "elem": "", "echance": 0.0},
	"sulica": {"name": "Сулицы", "model": "w_sulica", "mode": "bolt", "dmg": 37.0, "pellets": 1, "rate": 1.45, "mag": 5, "reload": 1.5, "spread": 0.5, "range": 42.0, "fall": Vector2(22, 42), "auto": true, "kick": 3.0, "knock": 7.0, "speed": 52.0, "grav": 9.0, "pierce": 1, "sfx": "throw", "text": "Метательные копья. Летят дугой и нанизывают до двух врагов.", "ads_fov": 62.0, "elem": "", "echance": 0.0},
	"sekira": {"name": "Секира", "model": "w_sekira", "mode": "melee", "dmg": 31.0, "pellets": 1, "rate": 1.25, "mag": 0, "reload": 0.0, "spread": 0.0, "range": 3.8, "fall": Vector2(9, 9), "auto": true, "kick": 3.0, "knock": 9.0, "arc": 0.3, "sfx": "sword", "text": "Тяжёлая и честная. Третий удар раскалывает землю. Правая кнопка: защита.", "ads_fov": 74.0, "elem": "", "echance": 0.0},
	"repomet": {"name": "Репомёт", "model": "w_repomet", "mode": "lob", "dmg": 24.0, "pellets": 1, "rate": 2.1, "mag": 9, "reload": 2.2, "spread": 1.2, "range": 34.0, "fall": Vector2(34, 34), "auto": true, "kick": 3.4, "knock": 6.0, "speed": 27.0, "blast": 2.4, "sfx": "mortar", "text": "Репа скачет и хлопает на каждом отскоке. Урожай что надо.", "ads_fov": 66.0, "elem": "", "echance": 0.0},
	"stuzhemet": {"name": "Стужемёт", "model": "w_stuzhemet", "mode": "stream", "dmg": 3.4, "pellets": 1, "rate": 13.0, "mag": 100, "reload": 2.2, "spread": 8.0, "range": 11.0, "fall": Vector2(7, 11), "auto": true, "kick": 0.2, "knock": 0.3, "sfx": "frostjet", "text": "Дыхание зимы. Студит врагов, пока не встанут столбом.", "ads_fov": 68.0, "elem": "frost", "echance": 0.12},
	"posoh": {"name": "Посох волхва", "model": "w_posoh", "mode": "bolt", "dmg": 14.5, "pellets": 1, "rate": 2.9, "mag": 16, "reload": 1.7, "spread": 2.5, "range": 32.0, "fall": Vector2(16, 32), "auto": true, "kick": 1.6, "knock": 2.0, "speed": 30.0, "homing": 7.5, "hops": 1, "sfx": "staff", "text": "Лесные духи сами находят врага и перескакивают на соседа.", "ads_fov": 62.0, "elem": "rot", "echance": 0.3},
	"kosa": {"name": "Коса Мары", "model": "w_kosa", "mode": "melee", "dmg": 20.0, "pellets": 1, "rate": 1.7, "mag": 0, "reload": 0.0, "spread": 0.0, "range": 4.4, "fall": Vector2(9, 9), "auto": true, "kick": 1.8, "knock": 3.0, "arc": 0.0, "leech": 0.012, "sfx": "sword", "text": "Жнёт широко и чуть пьёт жизнь. Третий взмах идёт по кругу. Правая кнопка: защита.", "ads_fov": 74.0, "elem": "rot", "echance": 0.1},
	"kartech": {"name": "Картечница", "model": "w_kartech", "mode": "hitscan", "dmg": 4.3, "pellets": 1, "rate": 4.0, "mag": 110, "reload": 3.4, "spread": 2.4, "range": 40.0, "fall": Vector2(14, 38), "auto": true, "kick": 1.1, "knock": 1.0, "spin": 2.6, "sfx": "gatling", "text": "Шесть стволов на ремне. Раскручивается до пятнадцати выстрелов в секунду, но ноги вязнут.", "ads_fov": 66.0, "elem": "", "echance": 0.0},
	"perunnica": {"name": "Перунница", "model": "w_perunnica", "mode": "hitscan", "dmg": 60.0, "pellets": 1, "rate": 0.95, "mag": 5, "reload": 2.3, "spread": 0.1, "range": 60.0, "fall": Vector2(36, 60), "auto": false, "kick": 6.0, "knock": 6.0, "pierce": 2, "arcs": 1, "headmul": 1.7, "sfx": "rail", "text": "Молния в стволе. Пробивает троих, искра скачет на соседа.", "ads_fov": 42.0, "elem": "storm", "echance": 0.6},
	"shashka": {"name": "Шашка", "model": "w_shashka", "mode": "melee", "dmg": 11.5, "pellets": 1, "rate": 3.3, "mag": 0, "reload": 0.0, "spread": 0.0, "range": 3.2, "fall": Vector2(9, 9), "auto": true, "kick": 1.0, "knock": 2.0, "arc": 0.5, "sfx": "sword", "text": "Лёгкая и быстрая. Бьёт узко, зато третий взмах всегда находит слабое место. Правая кнопка: защита.", "ads_fov": 74.0, "elem": "", "echance": 0.0},
	"medomet": {"name": "Медомёт", "model": "w_medomet", "mode": "lob", "dmg": 27.0, "pellets": 1, "rate": 1.7, "mag": 7, "reload": 2.2, "spread": 1.0, "range": 34.0, "fall": Vector2(34, 34), "auto": true, "kick": 3.0, "knock": 3.0, "speed": 29.0, "blast": 2.6, "goo": 1, "sfx": "mortar", "text": "Горшки с медовухой. Бьются обо всё, а в сладкой луже враги вязнут.", "ads_fov": 66.0, "elem": "", "echance": 0.0},
	"ostroga": {"name": "Острога", "model": "w_ostroga", "mode": "bolt", "dmg": 50.0, "pellets": 1, "rate": 1.15, "mag": 4, "reload": 1.9, "spread": 0.3, "range": 44.0, "fall": Vector2(24, 44), "auto": true, "kick": 4.0, "knock": -10.0, "speed": 74.0, "headmul": 1.9, "sfx": "crossbow", "text": "Гарпун на верёвке. Дёргает добычу к вам.", "ads_fov": 54.0, "elem": "", "echance": 0.0},
	"palka": {"name": "Палка", "model": "w_palka", "mode": "hitscan", "dmg": 1.0, "pellets": 1, "rate": 1.0, "mag": 1, "reload": 1.0, "spread": 0.0, "range": 120.0, "fall": Vector2(120, 120), "auto": false, "kick": 16.0, "knock": 30.0, "sfx": "palka", "text": "Палка как палка. С одного конца начинается, другим кончается. Дед говорил, что она не простая, но что именно, забыл.", "ads_fov": 40.0, "elem": "", "echance": 0.0, "one": 60.0},
}
const AFFIXES := {
	"dmg": {"name": "Злое", "mods": {"w_dmg": 0.06}}, "rate": {"name": "Скорое", "mods": {"w_rate": 0.05}}, "mag": {"name": "Ёмкое", "mods": {"w_mag": 0.2}},
	"reload": {"name": "Ладное", "mods": {"w_reload": 0.15}}, "crit": {"name": "Меткое", "mods": {"w_crit": 0.04}}, "critd": {"name": "Лютое", "mods": {"w_critd": 0.15}},
	"fire": {"name": "Огненное", "mods": {"w_fire": 0.07}}, "frost": {"name": "Студёное", "mods": {"w_frost": 0.07}}, "storm": {"name": "Грозовое", "mods": {"w_storm": 0.07}}, "rot": {"name": "Гнилое", "mods": {"w_rot": 0.07}},
	"steal": {"name": "Кровное", "mods": {"w_steal": 0.006}}, "pierce": {"name": "Сквозное", "mods": {"w_pierce": 1.0}}, "gold": {"name": "Денежное", "mods": {"gold": 0.12}},
}
## Один удар по толпе: первому достаётся всё, каждому следующему меньше. thin: пуля, струя и клинок; wide: взрыв.
const THIN := [1.0, 0.5, 0.34, 0.25, 0.2]
const WIDE := [1.0, 0.75, 0.57, 0.44, 0.35, 0.28, 0.23]
static func thin(n: int) -> float: return THIN[clampi(n, 0, 4)]
static func wide(n: int) -> float: return WIDE[clampi(n, 0, 6)]

# ---------- Заговоры ----------
const SPELLS := {
	"rooster": {"name": "Огненный петух", "elem": "fire", "cd": 12.5, "dmg": 38.0, "color": Color("ff7a26"), "text": "Летит вперёд и рвётся, поджигая всех в 5 шагах."},
	"storm": {"name": "Перунов гром", "elem": "storm", "cd": 16.0, "dmg": 15.0, "color": Color("a58bff"), "text": "Шесть молний падают туда, куда вы смотрите."},
	"frost": {"name": "Морозко", "elem": "frost", "cd": 14.5, "dmg": 28.0, "color": Color("7fdcff"), "text": "Стужа вокруг вас. Замораживает врагов на 3 с."},
	"whirl": {"name": "Вихорь", "elem": "", "cd": 19.0, "dmg": 6.8, "color": Color("d8e2cf"), "text": "Смерч затягивает врагов 6 с. Чужая стихия окрашивает его и усиливает вдвое."},
	"chur": {"name": "Чур меня!", "elem": "", "cd": 21.5, "dmg": 10.0, "color": Color("ffd98a"), "text": "Круг оберега на 6 с: внутри урон по артели ниже на 45%, врагов отталкивает."},
	"bees": {"name": "Пчелиный рой", "elem": "rot", "cd": 13.5, "dmg": 7.5, "color": Color("e8c53a"), "text": "Двенадцать злых пчёл сами находят врага и травят."},
	"bog": {"name": "Гиблое место", "elem": "rot", "cd": 16.0, "dmg": 2.6, "color": Color("9be24a"), "text": "Лужа гнили на 7 с. Вязнут и травятся все. От огня вспыхивает."},
	"sickle": {"name": "Лунный серп", "elem": "frost", "cd": 10.5, "dmg": 32.0, "color": Color("bfe6ff"), "text": "Серп летит сквозь врагов и возвращается к вам."},
	"sivka": {"name": "Сивка-Бурка", "elem": "fire", "cd": 17.5, "dmg": 34.0, "color": Color("ffb04a"), "text": "Огненный конь скачет вперёд на 30 шагов, топчет и поджигает всех на пути."},
	"geese": {"name": "Гуси-лебеди", "elem": "", "cd": 19.0, "dmg": 15.0, "color": Color("e8f2ff"), "text": "Восемь гусей пикируют на врагов у цели. Каждый бьёт на два шага вокруг."},
	"dvoinik": {"name": "Двойник", "elem": "", "cd": 23.0, "dmg": 30.0, "color": Color("7ff0ff"), "text": "Оставляет вашу тень на 7 с. Враги идут за ней, а в конце она рвётся."},
	"skatert": {"name": "Скатерть-самобранка", "elem": "", "cd": 32.5, "dmg": 0.0, "color": Color("ff8f7a"), "text": "Накрывает стол на 8 с: 4 здоровья в секунду всем рядом и полный запас оружия."},
	"sapogi": {"name": "Сапоги-скороходы", "elem": "storm", "cd": 10.5, "dmg": 24.0, "color": Color("9fd8ff"), "text": "Прыжок сквозь врагов на 14 шагов. След бьёт грозой, 4 с вы бежите быстрее."},
	"vodovorot": {"name": "Водоворот", "elem": "frost", "cd": 18.0, "dmg": 5.2, "color": Color("5fc8ff"), "text": "Воронка 4 с тащит врагов к середине, а потом бьёт столбом воды."},
	"kamni": {"name": "Каменный дождь", "elem": "fire", "cd": 17.0, "dmg": 16.0, "color": Color("ff9a4a"), "text": "Семь раскалённых глыб падают у цели одна за другой."},
	"pelena": {"name": "Пелена", "elem": "", "cd": 26.0, "dmg": 0.0, "color": Color("b48bff"), "text": "Вас и друзей в 6 шагах не видно 3 с. Первый удар из пелены бьёт на треть сильнее."},
	"kolokol": {"name": "Набат", "elem": "", "cd": 20.0, "dmg": 22.0, "color": Color("ffd23f"), "text": "Звон гасит вражеские снаряды в 11 шагах, отбрасывает и глушит врагов на секунду."},
}

# ---------- Обереги ----------
# r: редкость 0..5, 6: проклятое (сила за плату); f: наборы (Goods.FAM); mods прибавляются за каждый экземпляр; t: особое свойство; p: числа свойства
const ITEMS := {
	"horseshoe": {"name": "Ржавая подкова", "r": 0, "f": ["luck"], "mods": {"luck": 0.3, "gold": 0.05}},
	"whetstone": {"name": "Точило", "r": 0, "f": ["steel"], "mods": {"dmg": 0.03}},
	"goosefat": {"name": "Гусиный жир", "r": 0, "f": ["steel"], "mods": {"reload": 0.07, "rate": 0.015}},
	"lapti": {"name": "Лёгкие лапти", "r": 0, "f": ["luck"], "mods": {"speed": 0.04}, "max": 4},
	"loaf": {"name": "Каравай", "r": 0, "f": ["ward"], "mods": {"max_hp": 11.0}},
	"onion": {"name": "Лук от хвори", "r": 0, "f": ["ward"], "mods": {"regen": 0.25}, "max": 3},
	"nail": {"name": "Кованый гвоздь", "r": 0, "f": ["steel"], "mods": {"crit": 0.02}},
	"belt": {"name": "Тугой кушак", "r": 0, "f": ["ward"], "mods": {"armor": 5.0}},
	"pouch": {"name": "Пороховница", "r": 0, "f": ["steel"], "mods": {"mag": 0.1}},
	"thread": {"name": "Красная нить", "r": 0, "f": ["word"], "mods": {"spell": 0.04, "cdr": 0.015}},
	"spoon": {"name": "Ложка-едок", "r": 0, "f": ["blood"], "mods": {}, "t": "kill_heal", "p": [1], "text": "Убийство лечит на {0}. Чаще двух раз в секунду не кормит.", "max": 2},
	"bast": {"name": "Лыковый щит", "r": 0, "f": ["ward"], "mods": {"barrier": 8.0}},
	"poppy": {"name": "Маков цвет", "r": 0, "f": ["steel"], "mods": {}, "t": "full_dmg", "p": [5], "text": "При здоровье выше 90% урон больше на {0}%.", "max": 3},
	"cricket": {"name": "Сверчок", "r": 0, "f": ["steel"], "mods": {}, "t": "first_shot", "p": [20], "text": "Первый выстрел после перезарядки сильнее на {0}%.", "max": 3},
	"button": {"name": "Оловянная пуговица", "r": 0, "f": ["ward"], "mods": {"barrier": 4.0, "armor": 3.0}},
	"spindle": {"name": "Бабкино веретено", "r": 0, "f": ["steel"], "mods": {"rate": 0.015, "crit_dmg": 0.03}},
	"whisk": {"name": "Веник-голик", "r": 0, "f": ["blood"], "mods": {}, "t": "dash_push", "p": [12], "text": "Рывок расталкивает врагов: {0} урона.", "max": 3},
	"kvas": {"name": "Жбан кваса", "r": 0, "f": ["rot"], "mods": {}, "t": "potion_haste", "p": [9], "text": "Зелье на 8 с ускоряет бег и стрельбу на {0}%.", "max": 3},
	"flint": {"name": "Огниво", "r": 1, "f": ["fire"], "mods": {"fire": 0.04}, "text": "Попадания чаще поджигают."},
	"icicle": {"name": "Вечная сосулька", "r": 1, "f": ["frost"], "mods": {"frost": 0.04}, "text": "Попадания чаще студят."},
	"thunderstone": {"name": "Громовая стрелка", "r": 1, "f": ["storm"], "mods": {"storm": 0.04}, "text": "Попадания чаще бьют током."},
	"toadstool": {"name": "Мухомор", "r": 1, "f": ["rot"], "mods": {"rot": 0.04}, "text": "Попадания чаще травят."},
	"doll": {"name": "Куколка-мотанка", "r": 1, "f": ["blood"], "mods": {}, "t": "kill_blast", "p": [11, 15], "text": "С вероятностью {0}% убитый взрывается на {1} урона.", "max": 2},
	"bell": {"name": "Валдайский колокольчик", "r": 1, "f": ["storm"], "mods": {}, "t": "reload_nova", "p": [14], "text": "Перезарядка бьёт звоном вокруг: {0} урона и толчок."},
	"wolfpaw": {"name": "Волчья лапа", "r": 1, "f": ["blood"], "mods": {}, "t": "kill_haste", "p": [5], "text": "Убийство ускоряет бег и стрельбу на {0}% на 3 с."},
	"mirror": {"name": "Зеркальце", "r": 2, "f": ["ward"], "mods": {}, "t": "reflect", "p": [9], "text": "С вероятностью {0}% вражеский снаряд отлетает обратно."},
	"boots": {"name": "Сапоги-скороходы", "r": 2, "f": ["luck"], "mods": {"dash": 1.0, "speed": 0.03}, "max": 1},
	"fang": {"name": "Клык волколака", "r": 2, "f": ["blood"], "mods": {"steal": 0.006}, "max": 2},
	"abacus": {"name": "Счёты", "r": 1, "f": ["luck"], "mods": {}, "t": "gold_dmg", "p": [2], "text": "За каждые 100 грошей урон больше на {0}% (не выше 10%).", "max": 2},
	"hedgehog": {"name": "Ежовая рукавица", "r": 1, "f": ["blood"], "mods": {}, "t": "thorns", "p": [18], "text": "Ударивший вас получает {0} урона."},
	"eagle": {"name": "Орлиный глаз", "r": 1, "f": ["steel"], "mods": {"head": 0.07, "crit": 0.01}},
	"whistle": {"name": "Свистулька", "r": 1, "f": ["blood"], "mods": {}, "t": "low_dmg", "p": [11], "text": "При здоровье ниже 40% урон больше на {0}%."},
	"honey": {"name": "Горшочек мёда", "r": 1, "f": ["bee"], "mods": {"max_hp": 15.0, "regen": 0.2}, "max": 2},
	"owl": {"name": "Совиное перо", "r": 1, "f": ["word", "luck"], "mods": {"xp": 0.07, "cdr": 0.02}},
	"lantern": {"name": "Болотный фонарь", "r": 1, "f": ["word"], "mods": {}, "t": "opener", "p": [17], "text": "Первый удар по каждому врагу сильнее на {0}%."},
	"horn": {"name": "Турий рог", "r": 1, "f": ["blood"], "mods": {}, "t": "streak", "p": [2], "text": "Каждое убийство подряд прибавляет {0}% урона на 4 с, до пяти раз.", "max": 2},
	"heel": {"name": "Подкова на каблук", "r": 1, "f": ["luck"], "mods": {}, "t": "slam", "p": [22], "text": "Приземление с высоты бьёт вокруг: {0} урона."},
	"mitten": {"name": "Ледяная рукавица", "r": 1, "f": ["frost"], "mods": {}, "t": "cold_dmg", "p": [6], "text": "По студёным и замёрзшим урон больше на {0}%."},
	"ember": {"name": "Печной уголёк", "r": 1, "f": ["fire"], "mods": {}, "t": "burn_dmg", "p": [6], "text": "По горящим урон больше на {0}%."},
	"satchel": {"name": "Перемётная сума", "r": 1, "f": ["luck"], "mods": {}, "t": "save_ammo", "p": [9], "text": "С вероятностью {0}% выстрел не тратит заряд.", "max": 2},
	"firebird": {"name": "Уголёк-спутник", "r": 2, "f": ["fire"], "mods": {}, "t": "orbit", "p": [8], "text": "Вокруг кружит огонёк: {0} урона каждому, кого заденет.", "max": 3},
	"wisp": {"name": "Блуждающий огонёк", "r": 2, "f": ["word"], "mods": {}, "t": "wisp", "p": [10], "text": "Огонёк раз в секунду стреляет по врагу: {0} урона."},
	"matryoshka": {"name": "Матрёшка", "r": 3, "f": ["steel"], "mods": {}, "t": "split", "p": [6], "text": "С вероятностью {0}% выстрел делится: ещё две пули."},
	"carpet": {"name": "Лоскут ковра-самолёта", "r": 3, "f": ["luck"], "mods": {"jumps": 1.0}, "t": "air_dmg", "p": [7], "text": "Лишний прыжок. В воздухе урон больше на {0}%.", "max": 1},
	"rooster_i": {"name": "Золотой петушок", "r": 3, "f": ["storm"], "mods": {}, "t": "crow", "p": [14], "text": "Раз в {0} с кричит и оглушает всех вокруг."},
	"frostring": {"name": "Перстень Морозко", "r": 2, "f": ["frost"], "mods": {}, "t": "dash_frost", "p": [16], "text": "Рывок студит всех на пути: {0} урона."},
	"snakecrown": {"name": "Змеиный венец", "r": 3, "f": ["rot"], "mods": {"elem": 0.1}, "text": "Урон стихий больше на 10%."},
	"echo": {"name": "Эхо-ракушка", "r": 3, "f": ["word"], "mods": {}, "t": "spell_echo", "p": [9], "text": "С вероятностью {0}% заговор срабатывает дважды."},
	"chainmail": {"name": "Кольчуга Ильи", "r": 2, "f": ["ward"], "mods": {"armor": 14.0, "max_hp": 12.0}},
	"perun": {"name": "Топорик Перуна", "r": 3, "f": ["storm"], "mods": {}, "t": "crit_bolt", "p": [13], "text": "Точный удар призывает молнию: {0} урона. Не чаще раза в секунду."},
	"hourglass": {"name": "Песочные часы", "r": 2, "f": ["word"], "mods": {"cdr": 0.07}},
	"tooth": {"name": "Зуб Горыныча", "r": 2, "f": ["steel"], "mods": {"crit_dmg": 0.12, "crit": 0.015}},
	"latch": {"name": "Щеколда домового", "r": 2, "f": ["ward"], "mods": {"barrier": 12.0}, "t": "kill_barrier", "p": [2], "text": "Убийство возвращает {0} заслона."},
	"chain": {"name": "Звено Змеевой цепи", "r": 2, "f": ["storm"], "mods": {}, "t": "fifth", "p": [24], "text": "Каждый пятый выстрел бьёт молнией ещё одного врага: {0}% урона."},
	"mask": {"name": "Скоморошья личина", "r": 3, "f": ["ward"], "mods": {}, "t": "hurt_veil", "p": [24], "text": "Сильный удар на полторы секунды прячет вас от нечисти. Раз в {0} с.", "max": 2},
	"drum": {"name": "Шаманский бубен", "r": 3, "f": ["word"], "mods": {}, "t": "abil_free", "p": [8], "text": "С вероятностью {0}% умение сразу готово снова."},
	"scale": {"name": "Чешуя Полоза", "r": 2, "f": ["ward"], "mods": {"armor": 7.0}, "t": "boss_ward", "p": [9], "text": "Вожаки и лихие бьют вас слабее на {0}%."},
	"phoenix": {"name": "Перо Феникса", "r": 5, "f": ["ward"], "mods": {"lives": 1.0}, "text": "Один раз поднимает вас после смерти."},
	"needle": {"name": "Кощеева игла", "r": 4, "f": ["blood"], "mods": {}, "t": "execute", "p": [5], "text": "Враги со здоровьем ниже {0}% гибнут сразу. Вожаки не в счёт."},
	"sun": {"name": "Осколок солнца", "r": 4, "f": ["fire"], "mods": {"dmg": 0.09, "fire": 0.04}},
	"livingwater": {"name": "Живая вода", "r": 4, "f": ["ward"], "mods": {"max_hp": 35.0, "regen": 0.7}},
	"cap": {"name": "Шапка-невидимка", "r": 4, "f": ["luck"], "mods": {}, "t": "dodge", "p": [11], "text": "С вероятностью {0}% удар проходит мимо."},
	"axe": {"name": "Топор-саморуб", "r": 4, "f": ["steel"], "mods": {"rate": 0.07, "mag": 0.15}},
	"book": {"name": "Голубиная книга", "r": 4, "f": ["word"], "mods": {"spell": 0.12, "cdr": 0.06}},
	"ring": {"name": "Кольцо Лесного Царя", "r": 5, "f": ["luck"], "mods": {"dmg": 0.04, "speed": 0.05, "armor": 8.0, "crit": 0.02, "max_hp": 14.0}},
	"oak": {"name": "Сердце старого дуба", "r": 4, "f": ["ward"], "mods": {"max_hp": 10.0}, "t": "last_stand", "p": [1], "text": "Раз за землю смертельный удар оставляет вам каплю жизни и две секунды неуязвимости."},
	"plume": {"name": "Перо Жар-птицы", "r": 4, "f": ["fire"], "mods": {"fire": 0.04}, "t": "burn_spread", "p": [13], "text": "Горящий враг, погибая, поджигает соседей: {0} урона."},
	"egg": {"name": "Каменное яйцо", "r": 4, "f": ["steel"], "mods": {}, "t": "tenth", "p": [85], "text": "Каждый десятый выстрел сильнее на {0}%."},
	"pearl": {"name": "Жемчужина Морского царя", "r": 4, "f": ["word", "frost"], "mods": {"spell": 0.06, "barrier": 18.0, "cdr": 0.04}},
	"sota": {"name": "Медовые соты", "r": 0, "f": ["bee"], "mods": {"bees": 1.0}, "max": 4},
	"coal": {"name": "Берёзовый уголь", "r": 0, "f": ["fire"], "mods": {"el_fire": 0.08, "fire": 0.015}},
	"snowball": {"name": "Нетающий снежок", "r": 0, "f": ["frost"], "mods": {"el_frost": 0.08, "frost": 0.015}},
	"amber": {"name": "Янтарная капля", "r": 0, "f": ["storm"], "mods": {"el_storm": 0.08, "storm": 0.015}},
	"burdock": {"name": "Репейник", "r": 0, "f": ["rot"], "mods": {"el_rot": 0.08, "rot": 0.015}},
	"leech": {"name": "Пиявка в банке", "r": 0, "f": ["blood"], "mods": {"steal": 0.002}, "max": 3},
	"hive": {"name": "Улей", "r": 1, "f": ["bee"], "mods": {}, "t": "hive", "p": [2, 3], "text": "Пчёл в рое больше на {0}: они сами жалят ближних врагов. Каждые 10 убийств рождают ещё одну, до {1} сверх того.", "max": 4},
	"smoker": {"name": "Дымарь", "r": 1, "f": ["bee"], "mods": {"bee_dmg": 0.18}},
	"bort": {"name": "Борть", "r": 2, "f": ["bee"], "mods": {"bees": 2.0, "bee_dmg": 0.06}},
	"samovar": {"name": "Кипящий самовар", "r": 2, "f": ["fire"], "mods": {}, "t": "au_fire", "p": [22], "text": "Раз в 5 с обдаёт врагов рядом паром: {0} урона и ожог."},
	"snowjar": {"name": "Метель в кувшине", "r": 2, "f": ["frost"], "mods": {}, "t": "au_frost", "p": [18], "text": "Раз в 5 с выдувает на врагов рядом метель: {0} урона и стужа."},
	"cloud": {"name": "Тучка на верёвочке", "r": 2, "f": ["storm"], "mods": {}, "t": "au_storm", "p": [17], "text": "Раз в 4 с бьёт молнией двух ближних врагов: {0} урона."},
	"frog": {"name": "Жаба-травница", "r": 2, "f": ["rot"], "mods": {}, "t": "au_rot", "p": [16], "text": "Раз в 5 с плюёт отравой во врагов рядом: {0} урона и яд."},
	"queen": {"name": "Пчелиная матка", "r": 3, "f": ["bee"], "mods": {"bee_dmg": 0.3, "bees": 1.0}, "text": "Пчёлы жалят на 30% сильнее. Рой растёт вдвое быстрее и на четыре пчелы больше.", "max": 2},
	"salamander": {"name": "Ящерка-огнёвка", "r": 3, "f": ["fire"], "mods": {"el_fire": 0.22, "fire": 0.05}},
	"braid": {"name": "Коса Снегурочки", "r": 3, "f": ["frost"], "mods": {"el_frost": 0.22, "frost": 0.05}},
	"stormheart": {"name": "Сердце грозы", "r": 3, "f": ["storm"], "mods": {"el_storm": 0.22, "storm": 0.05}},
	"viper": {"name": "Гадючий клубок", "r": 3, "f": ["rot"], "mods": {"el_rot": 0.22, "rot": 0.05}},
	"pestle": {"name": "Пест Яги", "r": 4, "f": ["blood"], "mods": {"area": 0.15, "dmg": 0.06}},
	"bloodstone": {"name": "Алый камень", "r": 4, "f": ["blood"], "mods": {}, "t": "wound", "p": [4], "text": "За каждые 10% потерянного здоровья урон больше на {0}%."},
	"alatyr": {"name": "Алатырь-камень", "r": 5, "f": [], "mods": {"luck": 1.0}, "text": "Каждый начатый набор считается полнее на две вещи."},
	"kladenets": {"name": "Осколок Кладенца", "r": 5, "f": ["steel"], "mods": {"dmg": 0.14, "crit": 0.05, "crit_dmg": 0.2}},
	"four": {"name": "Сердце четырёх ветров", "r": 5, "f": ["fire", "frost", "storm", "rot"], "mods": {"elem": 0.2, "fire": 0.05, "frost": 0.05, "storm": 0.05, "rot": 0.05}},
	"glass": {"name": "Хрустальное сердце", "r": 6, "f": [], "mods": {"dmg": 0.35, "hp_pct": -0.35}},
	"deed": {"name": "Кабальная грамота", "r": 6, "f": [], "mods": {"gold": 0.6, "shop": -0.3}, "text": "Грошей больше на 60%, но всё в лавках дороже на 30%."},
	"wolfskin": {"name": "Волчья шкура", "r": 6, "f": [], "mods": {"rate": 0.18, "speed": 0.12, "armor": -25.0}},
	"stonelapti": {"name": "Каменные лапти", "r": 6, "f": [], "mods": {"armor": 35.0, "max_hp": 45.0, "speed": -0.14}},
	"deafbell": {"name": "Глухой колокол", "r": 6, "f": [], "mods": {"spell": 0.4, "cdr": 0.15, "dmg": -0.15}},
	"potgreed": {"name": "Ненасытный горшок", "r": 6, "f": [], "mods": {"steal": 0.01, "max_hp": -30.0, "regen": 0.4}},
}
## Больше стольких в одни руки не взять: сильное не копится стопкой.
static func item_max(id: String) -> int: return int(ITEMS[id].get("max", [8, 6, 4, 3, 2, 1, 1][int(ITEMS[id].r)]))
const ITEM_COST := [30, 50, 85, 150, 260, 420, 110]

# ---------- Дары за уровень ----------
const BOONS := {
	"b_dmg": {"name": "Крепкая рука", "icon": "it_whetstone", "mods": {"dmg": 0.03}, "max": 5},
	"b_rate": {"name": "Скорый палец", "icon": "it_goosefat", "mods": {"rate": 0.025}, "max": 5},
	"b_hp": {"name": "Дубовое сердце", "icon": "it_loaf", "mods": {"max_hp": 10.0}, "max": 6},
	"b_crit": {"name": "Верный глаз", "icon": "it_nail", "mods": {"crit": 0.02}, "max": 5},
	"b_critd": {"name": "Больное место", "icon": "it_tooth", "mods": {"crit_dmg": 0.08}, "max": 4},
	"b_spell": {"name": "Громкое слово", "icon": "it_thread", "mods": {"spell": 0.05}, "max": 5},
	"b_cdr": {"name": "Скороговорка", "icon": "it_hourglass", "mods": {"cdr": 0.035}, "max": 4},
	"b_speed": {"name": "Лёгкая нога", "icon": "it_lapti", "mods": {"speed": 0.04}, "max": 3},
	"b_armor": {"name": "Каменная кора", "icon": "it_belt", "mods": {"armor": 5.0}, "max": 5},
	"b_regen": {"name": "Живица", "icon": "it_onion", "mods": {"regen": 0.2}, "max": 3},
	"b_mag": {"name": "Полная сума", "icon": "it_pouch", "mods": {"mag": 0.1, "reload": 0.06}, "max": 3},
	"b_area": {"name": "Широкий замах", "icon": "it_bell", "mods": {"area": 0.04}, "max": 3},
	"b_steal": {"name": "Жадный уголь", "icon": "it_fang", "mods": {"steal": 0.004}, "max": 2},
	"b_luck": {"name": "Подружка-удача", "icon": "it_horseshoe", "mods": {"luck": 0.5, "gold": 0.08}, "max": 3},
	"b_fire": {"name": "Искра", "icon": "it_flint", "mods": {"fire": 0.04, "elem": 0.02}, "max": 2},
	"b_frost": {"name": "Стылая ладонь", "icon": "it_icicle", "mods": {"frost": 0.04, "elem": 0.02}, "max": 2},
	"b_storm": {"name": "Грозовая жила", "icon": "it_thunderstone", "mods": {"storm": 0.04, "elem": 0.02}, "max": 2},
	"b_rot": {"name": "Грибница", "icon": "it_toadstool", "mods": {"rot": 0.04, "elem": 0.02}, "max": 2},
	"b_dash": {"name": "Прыть", "icon": "it_boots", "mods": {"dash": 1.0}, "max": 1},
	"b_head": {"name": "Не в бровь", "icon": "it_eagle", "mods": {"head": 0.07}, "max": 3},
	"b_boss": {"name": "Вожакова погибель", "icon": "it_needle", "mods": {"boss": 0.06, "elite": 0.06}, "max": 3},
	"b_barrier": {"name": "Чуров круг", "icon": "it_bast", "mods": {"barrier": 8.0}, "max": 3},
	"b_spell1": {"name": "Первый заговор крепнет", "icon": "", "spell": 0, "max": 4, "text": "Урон заговора больше на 8%, готов быстрее на 4%."},
	"b_spell2": {"name": "Второй заговор крепнет", "icon": "", "spell": 1, "max": 4, "text": "Урон заговора больше на 8%, готов быстрее на 4%."},
	"b_ability": {"name": "Дар предков", "icon": "it_book", "mods": {"abil": 0.06}, "max": 3},
}

const STAT_TEXT := {
	"bees": ["%+d к рою пчёл", 1], "bee_dmg": ["%+d%% силы пчелиных укусов", 100], "el_fire": ["%+d%% урона огнём", 100], "el_frost": ["%+d%% урона стужей", 100], "el_storm": ["%+d%% урона грозой", 100], "el_rot": ["%+d%% урона ядом", 100], "hp_pct": ["%+d%% здоровья", 100],
	"max_hp": ["%+d здоровья", 1], "regen": ["%+.1f здоровья в секунду", 1], "armor": ["%+d брони", 1], "speed": ["%+d%% к бегу", 100], "jumps": ["%+d прыжок в воздухе", 1], "dash": ["%+d рывок", 1],
	"dmg": ["%+d%% урона", 100], "rate": ["%+d%% скорострельности", 100], "reload": ["%+d%% к перезарядке", 100], "mag": ["%+d%% к запасу патронов", 100], "crit": ["%+d%% к точному удару", 100], "crit_dmg": ["%+d%% силы точного удара", 100],
	"spell": ["%+d%% урона заговоров", 100], "cdr": ["%+d%% к готовности заговоров", 100], "area": ["%+d%% к размаху взрывов", 100], "steal": ["%.1f%% урона лечит", 100], "luck": ["%+.1f удачи", 1], "gold": ["%+d%% грошей", 100], "xp": ["%+d%% опыта", 100],
	"fire": ["%d%% шанс поджечь", 100], "frost": ["%d%% шанс застудить", 100], "storm": ["%d%% шанс ударить током", 100], "rot": ["%d%% шанс отравить", 100], "elem": ["%+d%% урона стихий", 100], "boss": ["%+d%% урона по вожакам", 100], "elite": ["%+d%% урона по лихим", 100],
	"head": ["%+d%% урона в голову", 100], "barrier": ["%+d заслона", 1], "lives": ["%+d жизнь", 1], "abil": ["%+d%% силы умения", 100], "melee": ["%+d%% урона мечом", 100],
	"w_dmg": ["%+d%% урона", 100], "w_rate": ["%+d%% скорострельности", 100], "w_mag": ["%+d%% патронов", 100], "w_reload": ["%+d%% к перезарядке", 100], "w_crit": ["%+d%% к точному удару", 100], "w_critd": ["%+d%% силы точного удара", 100],
	"w_fire": ["%d%% шанс поджечь", 100], "w_frost": ["%d%% шанс застудить", 100], "w_storm": ["%d%% шанс ударить током", 100], "w_rot": ["%d%% шанс отравить", 100], "w_steal": ["%d%% урона лечит", 100], "w_pierce": ["%+d цель насквозь", 1],
	"start_gold": ["%+d грошей на старте", 1], "potions": ["%+d зелье на старте", 1], "start_item": ["%+d оберег на старте", 1], "choices": ["%+d дар на выбор", 1], "reroll": ["%+d переброс даров", 1], "embers": ["%+d%% углей за поход", 100], "revive": ["поднимаете павших на %d%% быстрее", 100], "shop": ["лавка дешевле на %d%%", 100],
	"near": ["%+d%% урона ближе 8 шагов", 100], "far": ["%+d%% урона дальше 20 шагов", 100], "still": ["%+d%% урона, пока стоите", 100], "move": ["%+d%% урона на ходу", 100], "low": ["%+d%% урона при здоровье ниже 40%%", 100], "full": ["%+d%% урона при здоровье выше 90%%", 100], "air": ["%+d%% урона в воздухе", 100],
	"hurt": ["%+d%% получаемого урона", 100], "healx": ["%+d%% к любому лечению", 100], "acd": ["%+d%% к готовности умения", 100],
}

# ---------- Враги ----------
# ai: melee, ranged, flyer, tank, swarm, caster, pounce, shield, bomber, ghost
const ENEMIES := {
	"upyr": {"name": "Упырь", "model": "en_upyr", "hp": 90.0, "dmg": 15.0, "speed": 5.24, "r": 0.42, "h": 1.75, "head": Vector3(0, 1.57, -0.2), "hr": 0.24, "ai": "melee", "reach": 2.2, "wind": 0.45, "cd": 1.32, "xp": 9, "gold": 3, "cost": 1.0, "blood": Color("6fd0b8")},
	"zlyden": {"name": "Злыдень", "model": "en_zlyden", "hp": 31.0, "dmg": 9.0, "speed": 7.06, "r": 0.32, "h": 0.8, "head": Vector3(0, 0.42, 0), "hr": 0.3, "ai": "swarm", "reach": 1.7, "wind": 0.30, "cd": 0.97, "xp": 4, "gold": 1, "cost": 0.45, "blood": Color("7a6aa8")},
	"strelec": {"name": "Костяной стрелец", "model": "en_strelec", "hp": 68.0, "dmg": 19.0, "speed": 4.17, "r": 0.36, "h": 1.8, "head": Vector3(0, 1.62, -0.03), "hr": 0.22, "ai": "ranged", "reach": 28.0, "wind": 0.85, "cd": 2.46, "xp": 11, "gold": 4, "cost": 1.4, "blood": Color("e8dcc0")},
	"anchutka": {"name": "Анчутка", "model": "en_anchutka", "hp": 46.0, "dmg": 12.0, "speed": 7.92, "r": 0.4, "h": 0.95, "head": Vector3(0, 0.72, -0.1), "hr": 0.26, "ai": "flyer", "reach": 20.0, "wind": 0.50, "cd": 2.29, "xp": 9, "gold": 3, "cost": 1.1, "blood": Color("c07bf0")},
	"kikimora": {"name": "Кикимора", "model": "en_kikimora", "hp": 121.0, "dmg": 17.0, "speed": 3.96, "r": 0.38, "h": 1.85, "head": Vector3(0, 1.66, -0.18), "hr": 0.22, "ai": "caster", "reach": 24.0, "wind": 0.72, "cd": 2.99, "xp": 16, "gold": 6, "cost": 2.2, "blood": Color("9be24a")},
	"volkolak": {"name": "Волколак", "model": "en_volkolak", "hp": 163.0, "dmg": 22.0, "speed": 7.70, "r": 0.48, "h": 1.7, "head": Vector3(0, 1.52, -0.55), "hr": 0.27, "ai": "pounce", "reach": 2.5, "wind": 0.41, "cd": 1.41, "xp": 18, "gold": 6, "cost": 2.4, "blood": Color("c8452e")},
	"penek": {"name": "Пень-лешак", "model": "en_penek", "hp": 370.0, "dmg": 33.0, "speed": 2.89, "r": 0.85, "h": 2.2, "head": Vector3(0, 1.5, -0.42), "hr": 0.36, "ai": "tank", "reach": 3.4, "wind": 0.85, "cd": 2.38, "xp": 34, "gold": 12, "cost": 5.0, "blood": Color("b98a4a")},
	"rudokop": {"name": "Каменный рудокоп", "model": "en_rudokop", "hp": 285.0, "dmg": 27.0, "speed": 3.53, "r": 0.65, "h": 2.05, "head": Vector3(0, 1.88, -0.08), "hr": 0.26, "ai": "shield", "reach": 2.9, "wind": 0.63, "cd": 1.94, "xp": 28, "gold": 10, "cost": 4.0, "blood": Color("45e0a4")},
	"zharnik": {"name": "Жарник", "model": "en_zharnik", "hp": 56.0, "dmg": 38.0, "speed": 6.85, "r": 0.4, "h": 1.0, "head": Vector3(0, 0.65, 0), "hr": 0.33, "ai": "bomber", "reach": 2.6, "wind": 0.63, "cd": 7.92, "xp": 9, "gold": 3, "cost": 1.3, "blood": Color("ff7a26")},
	"vodyanoy": {"name": "Водяной", "model": "en_vodyanoy", "hp": 320.0, "dmg": 26.0, "speed": 3.21, "r": 0.85, "h": 2.1, "head": Vector3(0, 1.55, -0.62), "hr": 0.4, "ai": "spitter", "reach": 22.0, "wind": 0.81, "cd": 2.29, "xp": 32, "gold": 11, "cost": 4.4, "from": 1, "blood": Color("6fd8ff")},
	"kamenets": {"name": "Каменец", "model": "en_kamenets", "hp": 480.0, "dmg": 36.0, "speed": 2.78, "r": 0.95, "h": 2.5, "head": Vector3(0, 1.95, -0.45), "hr": 0.34, "ai": "golem", "reach": 3.4, "wind": 0.90, "cd": 2.11, "xp": 42, "gold": 15, "cost": 6.0, "from": 3, "blood": Color("45e0a4")},
	"zmeenysh": {"name": "Змеёныш", "model": "en_zmeenysh", "hp": 210.0, "dmg": 23.0, "speed": 7.49, "r": 0.6, "h": 1.2, "head": Vector3(0, 0.75, -0.85), "hr": 0.3, "ai": "drake", "reach": 24.0, "wind": 0.63, "cd": 2.46, "xp": 26, "gold": 9, "cost": 3.4, "from": 5, "blood": Color("ff6a3a")},
	"vorozheya": {"name": "Ворожея", "model": "en_vorozheya", "hp": 147.0, "dmg": 15.0, "speed": 4.17, "r": 0.4, "h": 1.9, "head": Vector3(0, 1.7, -0.05), "hr": 0.23, "ai": "healer", "reach": 26.0, "wind": 0.72, "cd": 2.82, "xp": 28, "gold": 10, "cost": 3.0, "from": 2, "blood": Color("8affc0")},
	"voevoda": {"name": "Мёртвый воевода", "model": "en_voevoda", "hp": 450.0, "dmg": 33.0, "speed": 3.85, "r": 0.6, "h": 2.25, "head": Vector3(0, 2.05, -0.04), "hr": 0.25, "ai": "knight", "reach": 3.4, "wind": 0.68, "cd": 1.58, "xp": 45, "gold": 16, "cost": 6.0, "from": 4, "blood": Color("7fe0ff")},
	"mara": {"name": "Мара", "model": "en_mara", "hp": 136.0, "dmg": 20.0, "speed": 4.92, "r": 0.38, "h": 1.85, "head": Vector3(0, 1.65, -0.07), "hr": 0.22, "ai": "ghost", "reach": 22.0, "wind": 0.59, "cd": 2.20, "xp": 17, "gold": 6, "cost": 2.3, "blood": Color("a8ecff")},
	"rusalka": {"name": "Русалка", "model": "en_rusalka", "hp": 150.0, "dmg": 17.0, "speed": 4.60, "r": 0.38, "h": 1.85, "head": Vector3(0, 1.66, -0.07), "hr": 0.23, "ai": "caster", "reach": 24.0, "wind": 0.70, "cd": 2.60, "xp": 20, "gold": 7, "cost": 2.6, "blood": Color("5fd8e8")},
	"polud": {"name": "Полудница", "model": "en_polud", "hp": 185.0, "dmg": 24.0, "speed": 6.10, "r": 0.4, "h": 1.95, "head": Vector3(0, 1.72, -0.07), "hr": 0.23, "ai": "ghost", "reach": 22.0, "wind": 0.60, "cd": 1.90, "xp": 24, "gold": 8, "cost": 3.0, "blood": Color("ffd96a")},
	"yashka": {"name": "Ящер-шустрик", "model": "en_yashka", "hp": 38.0, "dmg": 10.0, "speed": 7.60, "r": 0.34, "h": 1.05, "head": Vector3(0, 0.95, -0.27), "hr": 0.2, "ai": "swarm", "reach": 1.8, "wind": 0.30, "cd": 1.0, "xp": 5, "gold": 1, "cost": 0.55, "blood": Color("8ae05a")},
	"yakop": {"name": "Ящер-копейщик", "model": "en_yakop", "hp": 158.0, "dmg": 21.0, "speed": 5.60, "r": 0.46, "h": 1.95, "head": Vector3(0, 1.68, -0.42), "hr": 0.25, "ai": "spear", "reach": 3.5, "wind": 0.52, "cd": 1.55, "xp": 18, "gold": 6, "cost": 2.3, "blood": Color("6fdc6a")},
	"yaplev": {"name": "Ящер-плевун", "model": "en_yaplev", "hp": 118.0, "dmg": 16.0, "speed": 4.70, "r": 0.42, "h": 1.9, "head": Vector3(0, 1.62, -0.4), "hr": 0.26, "ai": "acid", "reach": 25.0, "wind": 0.62, "cd": 2.35, "xp": 16, "gold": 5, "cost": 2.0, "blood": Color("a8ff4a")},
	"yapan": {"name": "Ящер-панцирник", "model": "en_yapan", "hp": 430.0, "dmg": 33.0, "speed": 3.20, "r": 0.9, "h": 2.4, "head": Vector3(0, 2.15, -0.6), "hr": 0.33, "ai": "mace", "reach": 3.6, "wind": 0.85, "cd": 2.0, "xp": 38, "gold": 13, "cost": 5.4, "from": 2, "blood": Color("5fd0c0")},
	"istukan": {"name": "Истукан", "model": "en_istukan", "hp": 520.0, "dmg": 37.0, "speed": 2.60, "r": 0.85, "h": 2.9, "head": Vector3(0, 2.42, -0.12), "hr": 0.36, "ai": "golem", "reach": 3.4, "wind": 0.95, "cd": 2.10, "xp": 46, "gold": 16, "cost": 6.4, "from": 4, "blood": Color("ff5a3a")},
}
const ELITES := {
	"fire": {"name": "Огненный", "col": Color("ff6a1e")}, "frost": {"name": "Ледяной", "col": Color("7fdcff")}, "storm": {"name": "Грозовой", "col": Color("a58bff")}, "rot": {"name": "Гнилой", "col": Color("9be24a")}, "gold": {"name": "Золочёный", "col": Color("ffc53d")},
}
const BOSSES := {
	"izbushka": {"name": "Избушка «Курья Нога»", "sub": "Бабкин дом сорвался с цепи", "hp": 6800.0, "dmg": 40.0, "speed": 4.2, "r": 1.7, "h": 7.0, "xp": 320, "gold": 120, "blood": Color("ffb347")},
	"poloz": {"name": "Великий Полоз", "sub": "Хозяин малахитовых жил", "hp": 12500.0, "dmg": 42.0, "speed": 13.0, "r": 1.4, "h": 2.4, "xp": 420, "gold": 150, "blood": Color("45e0a4")},
	"gorynych": {"name": "Змей Горыныч", "sub": "Три головы, один голод", "hp": 19000.0, "dmg": 45.0, "speed": 5.0, "r": 2.2, "h": 5.5, "xp": 560, "gold": 180, "blood": Color("ff6a1e")},
	"solovey": {"name": "Соловей-разбойник", "sub": "Одихмантьев сын, хозяин степных дорог", "hp": 6800.0, "dmg": 38.0, "speed": 5.2, "r": 1.1, "h": 4.9, "xp": 340, "gold": 130, "blood": Color("ffd94a")},
	"liho": {"name": "Лихо Одноглазое", "sub": "Кого увидит, того не отпустит", "hp": 12500.0, "dmg": 42.0, "speed": 4.7, "r": 1.1, "h": 7.0, "xp": 440, "gold": 160, "blood": Color("a8d0a0")},
	"chudo": {"name": "Чудо-Юдо рыба-кит", "sub": "Все бока его изрыты, частоколы в рёбра вбиты", "hp": 18500.0, "dmg": 44.0, "speed": 4.8, "r": 2.6, "h": 5.8, "xp": 600, "gold": 190, "blood": Color("5fc8ff")},
	"viy": {"name": "Вий", "sub": "Веки его опущены до самой земли", "hp": 22500.0, "dmg": 46.0, "speed": 3.8, "r": 1.7, "h": 5.8, "xp": 760, "gold": 220, "blood": Color("ff4a2e")},
	"koschei": {"name": "Кощей Бессмертный", "sub": "Смерть его в игле, игла в яйце", "hp": 25500.0, "dmg": 47.0, "speed": 5.4, "r": 0.85, "h": 3.9, "xp": 900, "gold": 250, "blood": Color("b26bff")},
	"morskoy": {"name": "Морской Царь", "sub": "Запляшет он, и тонут корабли", "hp": 13000.0, "dmg": 42.0, "speed": 4.6, "r": 1.6, "h": 6.0, "xp": 460, "gold": 165, "blood": Color("4fc8e8")},
	"yasher": {"name": "Царь Ящер", "sub": "Пришёл выпить Байкал до дна", "hp": 10500.0, "dmg": 38.0, "speed": 5.0, "r": 1.35, "h": 6.2, "xp": 470, "gold": 170, "blood": Color("5fe08a")},
	"zhar": {"name": "Жар-птица", "sub": "За одно её перо царства отдавали", "hp": 17500.0, "dmg": 43.0, "speed": 8.0, "r": 1.4, "h": 5.0, "xp": 590, "gold": 190, "blood": Color("ffb03a")},
	"idolishe": {"name": "Идолище Поганое", "sub": "Голова как пивной котёл, а в брюхе печь", "hp": 23000.0, "dmg": 47.0, "speed": 4.0, "r": 1.8, "h": 6.8, "xp": 760, "gold": 220, "blood": Color("ff7a2a")},
}

# ---------- Земли ----------
const BIOMES := {
	"swamp": {"name": "Гиблая Топь", "boss": "izbushka", "sub": "Здесь тропа помнит всех, кто не вернулся", "music": "swamp",
		"enemies": {"upyr": 10, "zlyden": 7, "kikimora": 4, "anchutka": 5, "penek": 2.5, "strelec": 3, "vodyanoy": 3, "yashka": 2.5, "vorozheya": 1.5}},
	"mines": {"name": "Малахитовые Копи", "boss": "poloz", "sub": "Камень растёт сам и слушает шаги", "music": "mines",
		"enemies": {"zlyden": 7, "rudokop": 4, "strelec": 7, "anchutka": 6, "upyr": 7, "kikimora": 2, "kamenets": 2.5, "vorozheya": 1.8}},
	"burnt": {"name": "Горелый Бор", "boss": "gorynych", "sub": "Лес догорает третий век", "music": "burnt",
		"enemies": {"zharnik": 8, "volkolak": 7, "strelec": 6, "penek": 3.5, "anchutka": 5, "upyr": 5, "zmeenysh": 4, "vorozheya": 1.8}},
	"koschei": {"name": "Кощеево Царство", "boss": "koschei", "sub": "За Калиновым мостом нет утра", "music": "koschei",
		"enemies": {"mara": 8, "strelec": 8, "volkolak": 6, "rudokop": 2.5, "upyr": 7, "zharnik": 3, "kikimora": 3, "voevoda": 3.5, "vorozheya": 2.2, "zmeenysh": 1.5}},
	"steppe": {"name": "Ковыльная Степь", "boss": "solovey", "sub": "Здесь ветер свистит чужим голосом", "music": "steppe", "beast": "volkolak",
		"enemies": {"zlyden": 8, "volkolak": 6, "strelec": 6, "upyr": 6, "anchutka": 4, "kikimora": 3, "penek": 2, "vorozheya": 1.5}},
	"rifei": {"name": "Рифейские Горы", "boss": "liho", "sub": "За перевалом спит великан, и лучше бы ему не просыпаться", "music": "rifei", "beast": "kamenets",
		"enemies": {"volkolak": 8, "rudokop": 5, "strelec": 6, "mara": 5, "kamenets": 4, "zlyden": 6, "anchutka": 4, "vorozheya": 1.8}},
	"luko": {"name": "Лукоморье", "boss": "chudo", "sub": "Дуб зелёный стоит, а кот ушёл. И не зря", "music": "luko", "beast": "vodyanoy",
		"enemies": {"vodyanoy": 6, "kikimora": 7, "upyr": 7, "anchutka": 5, "strelec": 5, "penek": 3.5, "zmeenysh": 3.5, "yakop": 3, "yashka": 3, "vorozheya": 2}},
	"nav": {"name": "Навь", "boss": "viy", "sub": "Сюда приходят те, кого никто не помнит", "music": "nav", "beast": "voevoda",
		"enemies": {"mara": 8, "upyr": 8, "voevoda": 3, "strelec": 6, "vorozheya": 3, "volkolak": 5, "kikimora": 4, "zlyden": 5}},
	"dno": {"name": "Морское Дно", "boss": "morskoy", "sub": "Вода расступилась и ждёт, пока вы зазеваетесь", "music": "dno", "beast": "vodyanoy",
		"enemies": {"rusalka": 6, "vodyanoy": 5, "upyr": 7, "zlyden": 6, "anchutka": 5, "strelec": 5, "kikimora": 3, "yakop": 3, "yaplev": 2, "vorozheya": 1.6}},
	"iriy": {"name": "Ирийский Сад", "boss": "zhar", "sub": "Яблоки здесь золотые, а сторожа голодные", "music": "iriy", "beast": "istukan",
		"enemies": {"polud": 7, "zharnik": 5, "volkolak": 6, "strelec": 6, "anchutka": 5, "zmeenysh": 4, "penek": 3, "vorozheya": 2}},
	"kapishche": {"name": "Поганое Капище", "boss": "idolishe", "sub": "Идолы смотрят вслед и считают шаги", "music": "kapishche", "beast": "istukan",
		"enemies": {"istukan": 4, "zharnik": 5, "voevoda": 2.5, "upyr": 8, "volkolak": 6, "strelec": 6, "polud": 4, "vorozheya": 2.6, "zlyden": 5}},
	"baikal": {"name": "Берег Байкала", "boss": "yasher", "sub": "Ящеры пришли пить священное озеро. Омуль против", "music": "luko", "beast": "yapan",
		"enemies": {"yashka": 11, "yakop": 8, "yaplev": 5, "yapan": 3, "volkolak": 2, "strelec": 2, "vorozheya": 1.4}},
	"hub": {"name": "Застава", "boss": "", "sub": "Последний огонь по эту сторону", "music": "hub", "enemies": {}},
}
## Царства похода по порядку: в каждом выпадает одна из местностей. Земли считаются подряд, вожак последний в царстве.
const ACTS := [["swamp", "steppe"], ["baikal", "mines", "rifei", "dno"], ["burnt", "luko", "iriy"], ["nav", "kapishche"], ["koschei"]]
const ACT_OF := [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 4, 4]
const BOSS_AT := [2, 5, 8, 10, 12]
const WILD := ["swamp", "steppe", "baikal", "mines", "rifei", "dno", "burnt", "luko", "iriy", "nav", "kapishche", "koschei"]
static func act_of(d: int) -> int: return ACT_OF[clampi(d, 0, 12)]
static func boss_land(d: int) -> bool: return d in BOSS_AT
## На берегу Байкала дела зовутся по-своему: там воюют с ящерами за воду.
const TWIST := {
	"baikal/hearts": {"name": "Водососы", "text": "Разбейте три водососа, пока ящеры не выпили озеро", "icon": "it_doll"},
	"baikal/slay": {"name": "Прогнать племя", "text": "Перебейте ящеров в трёх станах", "icon": "it_axe"},
	"baikal/boss": {"name": "Царь Ящер", "text": "Не дайте ему выпить Байкал", "icon": "it_needle"},
}
static func goal(k: String, b: String = "") -> Dictionary: return TWIST.get(b + "/" + k, OBJECTIVES.get(k, {}))
const OBJECTIVES := {
	"slay": {"name": "Разорить станы", "text": "Перебейте нечисть в трёх станах", "icon": "it_axe"},
	"hearts": {"name": "Чёрные сердца", "text": "Найдите и разбейте три чёрных сердца", "icon": "it_doll"},
	"defend": {"name": "Отстоять идола", "text": "Пробудите идола и не дайте его разбить", "icon": "it_bast"},
	"feathers": {"name": "Перья Жар-птицы", "text": "Соберите пять перьев по всей земле", "icon": "it_phoenix"},
	"hunt": {"name": "Выследить Лихо", "text": "Идите по следам и убейте зверя", "icon": "it_wolfpaw"},
	"seals": {"name": "Три печати", "text": "Удержите каждую печать, стоя в её круге", "icon": "it_ring"},
	"coals": {"name": "Живые угли", "text": "Носите угли к жаровне. Руки заняты, зато жар жжёт всех вокруг", "icon": "it_flint"},
	"escort": {"name": "Самоходная печь", "text": "Доведите печь до врат: без вас она стоит", "icon": "it_loaf"},
	"arena": {"name": "Ночь без рассвета", "text": "Отбейте пять натисков", "icon": "it_hourglass"},
	"rest": {"name": "Перекрёсток", "text": "Передохните и снарядитесь: нечисти здесь нет", "icon": "it_loaf"},
	"boss": {"name": "Вожак", "text": "Одолейте вожака этой земли", "icon": "it_needle"},
}
const REWARDS := {
	"item": {"name": "Оберег", "icon": "it_horseshoe"}, "weapon": {"name": "Оружие", "icon": "w_pishal"}, "spell": {"name": "Заговор", "icon": "it_book"},
	"boon": {"name": "Дар предков", "icon": "it_ring"}, "embers": {"name": "Угли", "icon": "it_flint"}, "potion": {"name": "Зелья", "icon": "it_honey"},
}

# ---------- Древо рода ----------
# pos: место на полотне; need: узел, без которого не открыть
## Прежнее общее древо: осталась только цена узлов, чтобы вернуть за них угли.
const OLD_TREE := {"root": 0, "s1": 20, "s2": 45, "s3": 60, "s4": 80, "s5": 130, "s6": 110, "s7": 220, "s8": 400, "h1": 20, "h2": 45, "h3": 70, "h4": 80, "h5": 140, "h6": 100, "h7": 350, "h8": 300, "m1": 20, "m2": 45, "m3": 75, "m4": 80, "m5": 140, "m6": 130, "m7": 90, "m8": 400, "l1": 20, "l2": 45, "l3": 80, "l4": 90, "l5": 100, "l6": 160, "l7": 300, "l8": 140, "c1": 40, "c2": 180, "c3": 320, "c4": 40, "c5": 120, "c6": 500}
const WEAPON_UNLOCK := {"pishal": 0, "samopal": 0, "samostrel": 0, "zharpero": 0, "gromoboy": 60, "kladenets": 80, "gusli": 100, "samovarka": 100, "kolovrat": 130, "fuzeya": 130, "luk": 60, "obrez": 70, "sulica": 90, "sekira": 110, "repomet": 120, "stuzhemet": 140, "posoh": 150, "kosa": 170, "kartech": 210, "perunnica": 240, "shashka": 120, "medomet": 160, "ostroga": 180}
const SPELL_UNLOCK := {"rooster": 0, "storm": 0, "whirl": 0, "chur": 0, "frost": 50, "bees": 70, "bog": 70, "sickle": 90, "sapogi": 80, "sivka": 110, "dvoinik": 120, "geese": 140, "skatert": 160, "kolokol": 90, "vodovorot": 130, "kamni": 150, "pelena": 170}
const MASTERY_COST := [40, 80, 150, 260, 420]  ## за ступень: +3% урона этим оружием
const PAINTS := [
	["Родная", null, 0], ["Калина", Color("a82a2a"), 15], ["Дёготь", Color("2b2a30"), 15], ["Мята", Color("4fb08e"), 15], ["Лазурь", Color("2f6fc0"), 25], ["Охра", Color("cf8a2a"), 25], ["Снег", Color("e6eaf0"), 40], ["Черника", Color("4a3a8c"), 40], ["Жар-птица", Color("ff5a1e"), 90], ["Малахит", Color("14976a"), 90], ["Золото", Color("f0b52e"), 200], ["Навь", Color("1b1030"), 200],
]
## Как можно выйти с Заставы. len 0: пока держитесь.
const MODES := {
	"path": {"name": "Дорога за тридевять", "icon": "it_needle", "len": 13, "text": "Пять царств, восемь вылазок, пять вожаков. Больше часа. После Кощея можно идти дальше."},
	"short": {"name": "Вылазка", "icon": "it_lapti", "len": 3, "text": "Две вылазки и вожак в случайном царстве. Снаряжение под стать земле. Минут двадцать пять."},
	"arena": {"name": "Ночь без рассвета", "icon": "it_hourglass", "len": 0, "text": "Натиск за натиском. После каждых пяти решайте: дальше или домой с добычей."},
	"bosses": {"name": "Охота на вожаков", "icon": "it_tooth", "len": 5, "text": "Пять вожаков подряд. Перед первым вас снарядят, между ними только добыча."},
	"endless": {"name": "Без конца и края", "icon": "it_carpet", "len": 0, "text": "Царства без последней земли. Лихо только растёт, вожаки ходят стаей. Уйти можно на любой развилке."},
	"daily": {"name": "Дорога дня", "icon": "it_sun", "len": 6, "text": "Одна и та же для всех, меняется каждый день. Шесть земель, на каждой примета. Первая победа дня: 60 углей."},
}
## Приметы земли: меняют правила одной вылазки.
const OMENS := {
	"blood": {"name": "Кровавая ночь", "icon": "it_poppy", "col": Color("ff5a4a"), "text": "Нечисть быстрее на 20%, грошей в полтора раза больше", "speed": 1.2, "gold": 1.6},
	"horde": {"name": "Голодные стаи", "icon": "it_wolfpaw", "col": Color("ffb04a"), "text": "Врагов в полтора раза больше, опыта на 40% больше", "count": 1.5, "xp": 1.4},
	"breed": {"name": "Лихая порода", "icon": "it_tooth", "col": Color("ff8ad0"), "text": "Лихих втрое больше, и носят они больше добра", "elite": 3.0, "luck": 1.0},
	"iron": {"name": "Железная кожа", "icon": "it_chainmail", "col": Color("b8c8d8"), "text": "Враги крепче на 45%, углей за землю вдвое больше", "hp": 1.45, "embers": 1.0},
	"fog": {"name": "Слепой туман", "icon": "it_owl", "col": Color("9fb8c8"), "text": "Дальше тридцати шагов не видно, зато обереги лучше", "fog": 1.0, "luck": 2.0},
	"storm": {"name": "Сухая гроза", "icon": "it_thunderstone", "col": Color("a58bff"), "text": "Молнии бьют и вас, и нечисть. Гроши звенят чаще", "storm": 1.0, "gold": 1.5},
	"glass": {"name": "Хрупкий час", "icon": "it_mirror", "col": Color("8ff0ff"), "text": "Все бьют больнее: вы на 50%, враги на 60%", "pdmg": 1.5, "dmg": 1.6},
}
const HEAT := [
	"Обычный поход.", "Враги крепче на 20%.", "Враги бьют сильнее на 20%.", "Лихих вдвое больше.", "Лечение слабее на 40%.", "Вожаки в ярости с самого начала.",
]

func describe(mods: Dictionary, n: int = 1) -> String:
	var out: PackedStringArray = []
	for k: String in mods:
		if STAT_TEXT.has(k):
			var s: Array = STAT_TEXT[k]; var v: float = float(mods[k]) * float(s[1]) * n; var f := String(s[0])
			if absf(v - roundf(v)) > 0.05 and "%+d" in f: f = f.replace("%+d", "%+.1f")   # доли процента тоже честно показать
			elif absf(v - roundf(v)) > 0.05 and "%d" in f: f = f.replace("%d", "%.1f")
			out.append((f % v).replace(".", ",") if "." in f else f % (roundf(v) if "%+d" in f or "%d" in f else v))
	return ", ".join(out)

## Число без лишнего «.0» и с запятой, как принято в русском тексте.
func num(x: float) -> String:
	return str(roundi(x)) if absf(x - roundf(x)) < 0.05 else ("%.1f" % x).replace(".", ",")

## Имя особого врага с верным родом: «Огненный упырь», но «Огненная мара».
func elite_name(el: String, ty: String) -> String:
	var a: String = ELITES[el].name; if ty in ["mara", "kikimora", "rusalka", "polud", "vorozheya"]: a = a.left(-2) + "ая"
	return "%s %s" % [a, String(ENEMIES[ty].name).to_lower()]

func item_text(id: String, n: int = 1) -> String:
	var it: Dictionary = ITEMS[id]
	if it.has("p"):
		var t: String = it.text
		for i in (it.p as Array).size(): t = t.replace("{%d}" % i, num(trig_val(id, i, n)))
		var extra := describe(it.mods, n) if id not in ["carpet"] else ""
		return t + ((" " + extra.capitalize() + ".") if extra != "" else "")
	if it.has("text"): return it.text
	var d := describe(it.mods, n)
	return d.substr(0, 1).to_upper() + d.substr(1) + "."

## Величина особого свойства с учётом числа экземпляров.
func trig_val(id: String, i: int, n: int) -> float:
	var base: float = ITEMS[id].p[i]
	match ITEMS[id].get("t", ""):
		"reflect", "dodge": return roundf(100.0 * (1.0 - pow(1.0 - base / 100.0, n)))
		"kill_blast": return minf(base * (0.6 + 0.4 * n), 25.0) if i == 0 else base * n
		"crow", "hurt_veil": return maxf(base * pow(0.8, n - 1), 6.0)
		"execute": return minf(base + 2.0 * (n - 1), 10.0)
	return base * n

## Описание умения с теми числами урона, что выйдут на деле: в коде сила умения начинается с ABIL_K.
var _rx := RegEx.create_from_string("(урон |по |взрыв на |: )?(\\d+)( урона)?")
func abil_text(t: String) -> String:
	var out := ""; var at := 0
	for q in _rx.search_all(t):
		var pre := q.get_string(1); var post := q.get_string(3); if pre != "урон " and post == "": continue
		out += t.substr(at, q.get_start(2) - at) + str(roundi(float(q.get_string(2)) * RunState.ABIL_K)); at = q.get_end(2)
	return out + t.substr(at)
func boon_text(id: String, spells: Array) -> String:
	var b: Dictionary = BOONS[id]
	if b.has("spell"):
		var i: int = b.spell
		return "«%s». %s" % [SPELLS[spells[i].id].name, b.text] if i < spells.size() else b.text
	var d := describe(b.mods); return d.substr(0, 1).to_upper() + d.substr(1) + "."

func pick_weighted(w: Dictionary, rng: RandomNumberGenerator) -> String:
	var sum := 0.0
	for k: String in w: sum += float(w[k])
	var x := rng.randf() * sum
	for k: String in w:
		x -= float(w[k])
		if x <= 0.0: return k
	return w.keys()[0]

## Случайная редкость: удача сдвигает веса вверх.
func roll_rarity(luck: float, rng: RandomNumberGenerator, floor_r: int = 0) -> int:
	var w := [60.0, 28.0 + luck * 2.4, 8.0 + luck * 1.5, 1.2 + luck * 0.45]
	var sum := 0.0
	for i in 4:
		if i >= floor_r: sum += w[i]
	var x := rng.randf() * sum
	for i in 4:
		if i < floor_r: continue
		x -= w[i]
		if x <= 0.0: return i
	return 3

## Редкость оберега: ступеней больше, чем у оружия, и верхние выпадают редко. Удача двигает веса вверх.
const ITEM_W := [[58.0, 0.0], [27.0, 2.2], [10.5, 1.6], [3.3, 0.75], [0.9, 0.26], [0.15, 0.06]]
func roll_tier(luck: float, rng: RandomNumberGenerator, floor_r: int = 0) -> int:
	var sum := 0.0
	for i in range(floor_r, 6): sum += maxf(ITEM_W[i][0] + ITEM_W[i][1] * luck, 0.0)
	var x := rng.randf() * sum
	for i in range(floor_r, 6):
		x -= maxf(ITEM_W[i][0] + ITEM_W[i][1] * luck, 0.0)
		if x <= 0.0: return i
	return floor_r
func pool_of(r: int, avoid: Array = []) -> Array: return ITEMS.keys().filter(func(k: String) -> bool: return int(ITEMS[k].r) == r and k not in avoid)
func roll_item(luck: float, rng: RandomNumberGenerator, floor_r: int = 0, avoid: Array = []) -> String:
	var r := roll_tier(luck, rng, floor_r); var pool: Array = []
	while pool.is_empty() and r >= 0: pool = pool_of(r, avoid); r -= 1
	return pool[rng.randi() % pool.size()] if not pool.is_empty() else "loaf"
## Проклятая вещь: из проклятых сундуков, изредка из обычных.
func roll_cursed(rng: RandomNumberGenerator, avoid: Array = []) -> String:
	var pool := pool_of(6, avoid); return pool[rng.randi() % pool.size()] if not pool.is_empty() else roll_item(1.0, rng, 1, avoid)

func roll_weapon(luck: float, depth: int, rng: RandomNumberGenerator, avoid: Array = [], pool_in: Array = []) -> Dictionary:
	var pool: Array = (pool_in if pool_in.size() > 0 else WEAPONS.keys()).filter(func(k: String) -> bool: return k not in avoid)
	if pool.is_empty(): pool = WEAPONS.keys()
	pool.erase("palka") # палку не куют и не продают: она сама находится
	var id: String = pool[rng.randi() % pool.size()]
	var r := clampi(roll_rarity(luck + depth * 0.5, rng) + (1 if rng.randf() < 0.05 * depth else 0), 0, 4)
	return make_weapon(id, r, rng)

## Палка: падает с нечисти и из сундуков, по прикидке раз в десять полных походов. n: во сколько раз вероятнее обычного врага.
const STICK := 1.0 / 40000.0
func stick(n: float) -> Array: return [{"id": "palka", "r": 5, "aff": []}] if randf() < STICK * n and not Game.me.weapons.any(func(q: Dictionary) -> bool: return q.id == "palka") else []
## Ещё одно свойство оружию, которого у него нет.
func add_affix(wp: Dictionary, rng: RandomNumberGenerator) -> void:
	var l: Array = AFFIXES.keys().filter(func(k: String) -> bool: return k not in wp.aff)
	if not l.is_empty(): (wp.aff as Array).append(l[rng.randi() % l.size()])
func make_weapon(id: String, r: int, rng: RandomNumberGenerator) -> Dictionary:
	var keys := AFFIXES.keys(); var aff := []
	if WEAPONS[id].mode == "melee": keys = keys.filter(func(k: String) -> bool: return k not in ["mag", "reload", "pierce"])
	for i in r:
		var a: String = keys[rng.randi() % keys.size()]
		if a not in aff: aff.append(a)
	return {"id": id, "r": r, "aff": aff}

func weapon_title(w: Dictionary) -> String:
	var a: Array = w.aff
	return WEAPONS[w.id].name if a.is_empty() else "%s «%s»" % [WEAPONS[w.id].name, AFFIXES[a[0]].name]

## Надбавка за артель. Набирает полную силу к пятой земле, чтобы первая не сметала.
func crew(depth: int, players: int) -> float: return (players - 1) * minf(0.5 + 0.1 * depth, 1.0)
## Оберегов на земле вчетверо больше прежнего, и герой от них бьёт в полтора раза сильнее. Нечисть растёт следом.
static func bounty(ed: float, k: float, s: float, far: float) -> float: return 1.0 + k * (1.0 - exp(-ed / s)) + far * maxf(ed - 4.0, 0.0)
func enemy_hp_mult(ed: float, players: int, heat: int) -> float:
	return bounty(ed, 0.5, 2.5, 0.05) * 0.70 * (1.0 + 0.035 * minf(ed, 12.0)) * pow(1.152, minf(ed, 12.0)) * pow(1.13, maxf(ed - 12.0, 0.0)) * (1.0 + 0.6 * crew(int(ed), players)) * (1.2 if heat >= 1 else 1.0)
func boss_hp_mult(depth: int, ed: float, players: int, heat: int) -> float:
	return bounty(ed, 0.45, 2.5, 0.09) * (1.0 + 1.15 * (players - 1)) * (1.2 if heat >= 1 else 1.0) * pow(1.11, maxi(depth - 12, 0)) * (1.0 + 0.045 * maxf(depth - 4.0, 0.0)) * clampf(1.0 + 0.06 * (ed - depth), 0.85, 1.8)
func enemy_dmg_mult(ed: float, heat: int, players: int = 1) -> float:
	return bounty(ed, 0.33, 4.0, 0.04) * (0.60 + 0.11 * ed) * (1.2 if heat >= 2 else 1.0) * (1.0 + 0.11 * crew(int(ed), players))
## Лихо похода: растёт и с землями, и с минутами. При ровном ходе равно номеру земли.
func menace(depth: float, minutes: float) -> float: return depth * 0.7 + minutes * 0.055
const MENACE := [["Тихо", 0.0, Color("8fd07a")], ["Неспокойно", 1.0, Color("c9d86a")], ["Тревожно", 2.4, Color("f0cf5a")], ["Худо", 4.0, Color("f5a94a")], ["Лихо", 5.8, Color("f2803a")], ["Лютое лихо", 7.8, Color("ea5a34")], ["Погибель", 10.0, Color("d6352f")], ["Тьма кромешная", 12.6, Color("a8245a")], ["Ха-ха-ха", 16.0, Color("7a2a9a")]]
func menace_tier(ed: float) -> int:
	var k := 0
	for i in MENACE.size(): if ed >= float(MENACE[i][1]): k = i
	return k
func dps(wp: Dictionary) -> float:
	var d: Dictionary = WEAPONS[wp.id]; var per := float(d.dmg) * float(d.get("pellets", 1)) * float(RARITY_MULT[int(wp.r)]); var rate := float(d.rate) * (1.0 + 0.7 * float(d.get("spin", 0.5 if wp.id == "gusli" else 0.0))); var mag := float(d.mag) # раскрутка в очереди
	return per * rate if mag <= 0.0 else per * mag / (mag / rate + float(d.reload) * 0.7)

func xp_need(level: int) -> int:
	return 450 + 330 * level
