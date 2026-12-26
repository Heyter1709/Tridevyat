extends Node
## Голоса. Говорит древний рус: за каждого героя своей высотой, про находки, дела и лавку. Под речью строка внизу экрана.
var _p: Array[AudioStreamPlayer3D] = []
var _me: AudioStreamPlayer
var _me2: AudioStreamPlayer
var _bp: AudioStreamPlayer3D
var _i := 0
var _bag := {}                 ## перетасованная колода реплик на каждый случай: пока не прозвучат все, повторов нет
var _busy := 0.0               ## до этого мгновения кто-то говорит: остальные ждут
signal said(who: String, text: String, col: Color)
const PITCH := {"smith": 0.95, "witch": 0.97, "ranger": 1.05, "jester": 1.1, "bogatyr": 0.84, "pushkar": 1.0, "guslar": 1.05, "moroz": 0.89, "volhv": 0.8, "polyanica": 0.9, "medovar": 0.92, "gost": 1.07}
const FEMALE := ["witch", "ranger", "polyanica"]
## Слова героя и общие слова, которыми он их говорит.
const ALIAS := {"abil": "cast", "rare": "rare"}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 4: var p := AudioStreamPlayer3D.new(); p.bus = "Voice"; p.unit_size = 13.0; p.max_distance = 60.0; p.attenuation_filter_cutoff_hz = 12000.0; add_child(p); _p.append(p)
	_me = AudioStreamPlayer.new(); _me.bus = "Voice"; add_child(_me); _me2 = AudioStreamPlayer.new(); _me2.bus = "Voice"; add_child(_me2)
	_bp = AudioStreamPlayer3D.new(); _bp.bus = "Voice"; _bp.unit_size = 34.0; _bp.max_distance = 220.0; _bp.volume_db = 5.0; _bp.attenuation_filter_cutoff_hz = 14000.0; add_child(_bp)
func now() -> float: return Time.get_ticks_msec() / 1000.0
func key_of(k: String) -> String: return "cast" if k.begins_with("sp_") else String(ALIAS.get(k, k))
func has(k: String) -> bool: return Rus.T.has(key_of(k))
static func fem(cls: String) -> bool: return cls in FEMALE
## У героинь свои слова. Чего у них нет дословно, говорится общими словами про дело, а мужским голосом они не говорят никогда.
func fkey(k: String) -> String:
	if Rus.F.has(k): return k
	if k in ["domovoy_warm", "domovoy_cold", "reroll", "reroll_end", "limit", "spirit", "moon"]: return ""
	if k.begins_with("it_"): return "item"
	if k.ends_with("_win"): return "deed_win"
	if k.ends_with("_bad") or k in ["fail", "cursed"]: return "deed_bad"
	return "deed" if Rus.T.has(k) else ""
func _pick(k: String, n: int) -> int:
	var b: Array = _bag.get(k, [])
	if b.is_empty() or b.size() > n:
		var was := int(_bag.get(k + "/", -1)); b = range(n); b.shuffle(); if n > 1 and b[-1] == was: b.push_front(b.pop_back())
	var i: int = b.pop_back(); _bag[k] = b; _bag[k + "/"] = i; return i
## Реплика из уст героя. Своя звучит прямо, чужая издали.
func say(h: Hero, k: String, force: bool = false) -> bool:
	k = key_of(k); if h == null or (now() < _busy and not force): return false
	var f := fem(h.cls); if f: k = fkey(k)
	var words: Array = (Rus.F if f else Rus.T).get(k, []); if words.is_empty(): return false
	var mine := h.peer == Net.me(); var c := get_viewport().get_camera_3d()
	if not mine and c and c.global_position.distance_to(h.global_position) > 55.0: return false
	var i := _pick(("f_" if f else "") + k, words.size()); var path := "res://assets/voice/%s_%s_%d.ogg" % ["rusf" if f else "rus", k, i]; var pt: float = PITCH.get(h.cls, 1.0)
	if ResourceLoader.exists(path):
		var s: AudioStream = load(path); _busy = now() + s.get_length() / pt + 0.35
		if mine: _me.stream = s; _me.volume_db = 1.0; _me.pitch_scale = pt; _me.play()
		else: var p := _p[_i]; _i = (_i + 1) % _p.size(); p.stream = s; p.pitch_scale = pt; p.global_position = h.eye(); p.volume_db = 4.0; p.play()
	said.emit(h.hname, String(words[i]), Data.CLASSES[h.cls].b); return true
## Замечание к событию, которое видят все: говорит тот, кто его начал. Зовут на каждом компьютере, по сети ничего не шлёт.
func note(k: String, h: Hero = null, chance: float = 1.0) -> void:
	if Game.world == null or randf() > chance: return
	if h == null: h = Game.world.me
	if h and h.w and h.w.time - h._said > 2.5 and say(h, k): h._said = h.w.time
## Слово о находке: у приметных вещей оно своё.
func item(id: String, rar: int, h: Player) -> void:
	var k := "it_" + id if Rus.T.has("it_" + id) else (["item", "item", "rare", "rare", "legend", "legend", "cursed"][rar] as String); h.talk(k, 1.0 if rar >= 2 else 0.6)
## Вздох или стон героя: настоящие записи, мужские и женские.
func grunt(h: Hero, k: String, vol: float = 0.0) -> void:
	var s := Sfx.stream("%s_%s%d" % [k, "f" if fem(h.cls) else "m", randi() % (4 if k == "ow" else 3)]); if s == null: return
	if h.peer == Net.me(): _me2.stream = s; _me2.volume_db = vol; _me2.pitch_scale = randf_range(0.95, 1.05); _me2.play()
	else: var p := _p[_i]; _i = (_i + 1) % _p.size(); p.stream = s; p.pitch_scale = 1.0; p.global_position = h.eye(); p.volume_db = vol + 2.0; p.play()
var _bl := -99.0
var _bi := {}
const BOSS_RUS := {"zhar": ["b_zhar", 1.04], "morskoy": ["b_morskoy", 0.74], "idolishe": ["b_idol", 0.68], "yasher": ["b_yasher", 1.0]}
## Речь вожака: слышна по всему полю боя, с подписью. sub: особые слова (вторая ступень, гибель, павший герой).
func boss(b: Enemy, i: int = -1, sub: String = "") -> void:
	var rus: Array = (BOSS_RUS.get(b.type, []) as Array).duplicate()
	if sub != "" and (rus.is_empty() or not Rus.T.has(String(rus[0]) + sub)): # у этого вожака особых слов нет
		if sub != "2": return
		sub = ""
	if sub != "": rus[0] = String(rus[0]) + sub
	var l: Array = Rus.T.get(rus[0], []) if not rus.is_empty() else Lines.BOSS.get(b.type, []); if l.is_empty() or (now() - _bl < (6.0 if sub == "" else 3.5) and sub in ["", "2"]): return
	var bk: String = b.type + sub; if i < 0: i = (int(_bi.get(bk, -1)) + 1) % l.size()
	i = i % l.size(); _bl = now(); _bi[bk] = i; var path := "res://assets/voice/boss_%s_%d.wav" % [b.type, i] if rus.is_empty() else "res://assets/voice/rus_%s_%d.ogg" % [rus[0], i]
	if ResourceLoader.exists(path): _bp.stream = load(path); _bp.pitch_scale = 1.0 if rus.is_empty() else float(rus[1]); _bp.global_position = b.center(); _bp.play(); _busy = now() + 2.5
	said.emit(String(b.def.name), String(l[i]), (b.def.blood as Color).lightened(0.35))
## Рядовой ящер кричит по-русски: заметил (see), бьёт (atk), гибнет (die), победил (win), скучает (idle), ранен (hurt). Говорит один за раз, слова всплывают над ним.
const LIZ := {"yashka": 1.14, "yakop": 1.0, "yaplev": 1.07, "yapan": 0.8}
var _lz: AudioStreamPlayer3D
var _lt := -99.0
func liz(e: Enemy, k: String, chance: float) -> void:
	if randf() > chance or now() < _lt or now() - _bl < 4.0: return
	var c := get_viewport().get_camera_3d(); if c == null or c.global_position.distance_to(e.global_position) > 34.0: return
	k = "liz_" + k; var l: Array = Rus.T[k]; var i := _pick(k, l.size()); var pt: float = LIZ.get(e.type, 1.0); var s: AudioStream = load("res://assets/voice/rus_%s_%d.ogg" % [k, i])
	if _lz == null: _lz = AudioStreamPlayer3D.new(); _lz.bus = "Voice"; _lz.unit_size = 14.0; _lz.max_distance = 60.0; _lz.attenuation_filter_cutoff_hz = 13000.0; _lz.volume_db = 2.0; add_child(_lz)
	_lt = now() + s.get_length() / pt + randf_range(1.6, 4.0); _lz.stream = s; _lz.pitch_scale = pt * randf_range(0.97, 1.03); _lz.global_position = e.head_pos(); _lz.play(); Game.ui.hud.word(e.head_pos() + Vector3(0, 0.6, 0), String(l[i]), Color("b6f07a"))
	if Game.dev: print("ЯЩЕР ", k, " ", l[i])

## Проба голоса в окне героев.
func sample(cls: String) -> void:
	var f := fem(cls); var i := _pick("f_start" if f else "start", (Rus.F if f else Rus.T).start.size()); _me.stream = load("res://assets/voice/%s_start_%d.ogg" % ["rusf" if f else "rus", i]); _me.volume_db = 1.0; _me.pitch_scale = PITCH.get(cls, 1.0); _me.play()
