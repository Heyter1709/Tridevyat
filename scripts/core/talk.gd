extends Node
## Живой голос артели. Микрофон открывается, только пока зажата кнопка разговора, пока игрок сам выбрал
## «Всегда» или пока идёт проба в настройках. Вне сети и в главном меню он закрыт. Записи нигде не хранятся.
## Звук: 16 кГц, один канал, 4 бита на отсчёт. Каждая посылка (40 мс) раскрывается сама по себе, потеря соседней её не портит.
const RATE := 16000
const N := 640                  ## отсчётов в посылке
const HEAD := 5                 ## номер посылки и начальное состояние сжатия
const SIZE := HEAD + N / 2
const STEP: PackedInt32Array = [7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767]
const NEXT: PackedInt32Array = [-1, -1, -1, -1, 2, 4, 6, 8]
enum {OFF, PUSH, OPEN}

class Ear extends RefCounted: ## чей-то голос у меня
	var p: AudioStreamPlayer
	var q: Array[PackedVector2Array] = []
	var seq := -1
	var last := 0.0                ## когда пришла последняя посылка
	var level := 0.0
	var on := false
	var got := 0
	var budget := 40.0
var ears := {}                  ## номер игрока -> Ear
var muted := {}                 ## кого я не слышу: имя -> true
var live := false               ## вещаю прямо сейчас
var level := 0.0                ## громкость своего микрофона
var test := false               ## проба: слышу сам себя
var denied := false             ## микрофон не открылся
var _open := false
var _tail := 0.0
var _hang := 0.0
var _seq := 0
var _idx := 0
var _self := Ear.new()
var _silent := 0.0
var _amp: AudioEffectAmplify
var fake_k := 1.0               ## проверкам: насколько тих микрофон
var fake: AudioStreamPlayback   ## проверкам: вместо микрофона звучит запись
var _fake_t := 0.0
var sent := 0
var dump := PackedFloat32Array() ## проверкам: что услышано
var keep := false
var loud := -99.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if AudioServer.get_bus_index("Talk") < 0:
		AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, "Talk"); AudioServer.set_bus_send(i, "Master")
		var c := AudioEffectCompressor.new(); c.threshold = -20.0; c.ratio = 1.6; c.gain = 4.0; c.attack_us = 3000.0; c.release_ms = 160.0; AudioServer.add_bus_effect(i, c)
		_amp = AudioEffectAmplify.new(); AudioServer.add_bus_effect(i, _amp) # ползунок стоит после сжатия, иначе оно съест прибавку
		var lm := AudioEffectHardLimiter.new(); lm.ceiling_db = -1.0; AudioServer.add_bus_effect(i, lm)
		for n: String in ["SFX", "Voice"]: # под речь друга бой звучит вдвое тише
			var k := AudioEffectCompressor.new(); k.sidechain = "Talk"; k.threshold = -36.0; k.ratio = 1.4; k.attack_us = 6000.0; k.release_ms = 320.0; AudioServer.add_bus_effect(AudioServer.get_bus_index(n), k)
		var m := AudioServer.get_bus_index("Music"); var d := AudioEffectCompressor.new(); d.sidechain = "Talk"; d.threshold = -38.0; d.ratio = 5.0; d.attack_us = 8000.0; d.release_ms = 420.0; AudioServer.add_bus_effect(m, d) # пока друг говорит, музыка тише
	volume(); Net.roster_changed.connect(_roster)
func volume() -> void:
	var i := AudioServer.get_bus_index("Talk"); var v := float(Save.opt("talk")); _amp.volume_db = linear_to_db(maxf(v, 0.001)); AudioServer.set_bus_mute(i, v < 0.005)
	var dev := String(Save.opt("mic")); if dev != "" and dev in AudioServer.get_input_device_list() and AudioServer.get_input_device() != dev: AudioServer.set_input_device(dev)
func _roster() -> void:
	for id: int in ears.keys(): if not Net.players.has(id): (ears[id] as Ear).p.queue_free(); ears.erase(id)

## Можно ли сейчас говорить: только в сети и вместе с кем-то.
func able() -> bool: return Net.live() and Net.count() > 1 and int(Save.opt("vmode")) != OFF
func talking(id: int) -> float:
	if id == Net.me(): return level if live else 0.0
	var e: Ear = ears.get(id); return e.level if e and _now() - e.last < 0.3 else 0.0
func is_muted(id: int) -> bool: return muted.has(String((Net.players.get(id, {}) as Dictionary).get("name", "")))
func mute(id: int, on: bool) -> void:
	var n := String((Net.players.get(id, {}) as Dictionary).get("name", "")); if n == "": return
	if on: muted[n] = true
	else: muted.erase(n)
func _now() -> float: return Time.get_ticks_msec() / 1000.0

# ---------- Микрофон ----------
func _mic(on: bool) -> void:
	if on == _open: return
	_open = on
	if fake != null or DisplayServer.get_name() == "headless": return
	if on:
		var r: Error = AudioServer.set_input_device_active(true); denied = r != OK; if denied: _open = false; return
		var n := AudioServer.get_input_frames_available(); if n > 0: AudioServer.get_input_frames(n) # старое не нужно
	else: AudioServer.set_input_device_active(false)
	_silent = 0.0
func _exit_tree() -> void: _mic(false)

func _process(dt: float) -> void:
	var md := int(Save.opt("vmode")); var can := able(); var press := can and md == PUSH and Input.is_action_pressed("voice") and not _typing()
	if fake != null: press = can
	if press: _tail = 0.22
	else: _tail = maxf(_tail - dt, 0.0)
	var want := test or (can and (md == OPEN or press or _tail > 0.0)); _mic(want)
	if _open: _take(dt, press or _tail > 0.0)
	else: live = false; level = 0.0
	for id: int in ears: _play(ears[id], dt)
	if keep: var i := AudioServer.get_bus_index("Talk"); loud = maxf(loud, AudioServer.get_bus_peak_volume_left_db(i, 0))
	if _self.p: _play(_self, dt); if not test and _self.q.is_empty() and not _self.on: _self.p.queue_free(); _self.p = null
func _typing() -> bool:
	if Game.ui == null: return false
	if Game.ui.chat_in.visible or Game.ui._bind_btn != null: return true
	return get_viewport().gui_get_focus_owner() is LineEdit

func _take(dt: float, held: bool) -> void:
	var mr := float(AudioServer.get_input_mix_rate()) if fake == null else AudioServer.get_mix_rate(); if mr < 8000.0: return
	var need := ceili(N * mr / RATE); var guard := 0
	while guard < 6:
		guard += 1; var b: PackedVector2Array
		if fake != null: # запись идёт с той же скоростью, что и живая речь
			_fake_t += dt if guard == 1 else 0.0; if _fake_t < float(N) / RATE: return
			_fake_t -= float(N) / RATE; b = fake.mix_audio(1.0, need); for i in b.size(): b[i] *= fake_k
		else:
			if AudioServer.get_input_frames_available() < need: return
			b = AudioServer.get_input_frames(need)
		if b.size() < need: return
		_packet(b, mr / RATE, held)
## Сорок миллисекунд речи: проредить до 16 кГц, померить громкость, сжать, послать.
func _packet(b: PackedVector2Array, ratio: float, held: bool) -> void:
	var pcm := even(b, ratio, float(Save.opt("mic_vol")))
	if raw < 0.00002 and fake == null: _silent += 0.04
	else: _silent = 0.0
	var was := live; live = able() and (held or _hang > 0.0)
	if not live and not test: _pre = pcm; return
	if live and not was and not held and _pre.size() == N: _send(_pre) # порог открылся на середине слова: шлём и его начало
	_pre = PackedFloat32Array(); _send(pcm)
var _pre := PackedFloat32Array()
func _send(pcm: PackedFloat32Array) -> void:
	var pk := encode(pcm, _seq, _idx); _idx = _end; _seq = (_seq + 1) & 0xffff
	if live: Net.talk(pk); sent += 1
	if test: _hear(_self, pk)
## Ровный голос из любого микрофона: гул срезан, речь подтянута к одной громкости, шум между словами приглушён.
const LOUD := 0.15              ## к такой громкости тянем речь, это около -16 дБ
const BOOST := 40.0             ## тихий микрофон поднимаем самое большее на 32 дБ
var raw := 0.0                  ## громкость как есть, до выравнивания
var agc := 6.0                  ## во сколько раз сейчас усиливаем
var speech := false
var _env := 0.025               ## громкость речи на этом микрофоне
var _hush := 0.0015             ## громкость тишины на нём же
var _lr := Vector2(1e-6, 1e-6)
var _hx := 0.0
var _hy := 0.0
var _g := 0.0
func even(b: PackedVector2Array, ratio: float, vol: float) -> PackedFloat32Array:
	var pcm := PackedFloat32Array(); pcm.resize(N); var w := maxi(int(ratio), 1); var last := b.size() - 1; var e := Vector2.ZERO
	for i in range(0, b.size(), 4): e += b[i] * b[i]
	_lr = _lr.lerp(e * 4.0 / b.size(), 0.2); var a := 0.5; var c := 0.5
	if _lr.x > _lr.y * 16.0: a = 1.0; c = 0.0 # говорит лишь один канал: второй только убавил бы вдвое
	elif _lr.y > _lr.x * 16.0: a = 0.0; c = 1.0
	var sum := 0.0
	for i in N:
		var j := int(i * ratio); var s := 0.0
		for q in w: var f := b[mini(j + q, last)]; s += f.x * a + f.y * c
		s /= w; _hy = 0.966 * (_hy + s - _hx); _hx = s; pcm[i] = _hy; sum += _hy * _hy
	raw = sqrt(sum / N); _hush = clampf(lerpf(_hush, raw, 0.3) if raw < _hush else _hush * 1.012, 0.0001, 0.012)
	speech = raw > maxf(_hush * 2.8, 0.0008); _hang = 0.45 if speech else maxf(_hang - 0.04, 0.0)
	if speech:
		_env = lerpf(_env, raw, 0.4 if raw > _env else (0.0 if _others() else 0.12)); var want := clampf(LOUD / maxf(_env, 0.0001), 0.4, BOOST)
		agc = lerpf(agc, want, 0.55 if want < agc else 0.2)
	var g1 := agc * vol * (1.0 if _hang > 0.2 else 0.18); var out := 0.0
	for i in N:
		var s := pcm[i] * lerpf(_g, g1, minf(i / 200.0, 1.0)); var m := absf(s)
		if m > 0.55: s = signf(s) * (0.55 + 0.4 * tanh((m - 0.55) / 0.4)) # громкое скругляем, а не рубим
		pcm[i] = s; out += s * s
	_g = g1; level = lerpf(level, clampf(sqrt(out / N) * 4.5, 0.0, 1.0), 0.5); return pcm
## Пока говорит друг, не подтягиваем своё: иначе в микрофон полезет он же из колонок.
func _others() -> bool:
	for id: int in ears: if talking(id) > 0.12: return true
	return false
## Микрофон открыт, но от него ни звука: выключен в Windows или запрещён.
func dead_mic() -> bool: return _open and _silent > 1.5

# ---------- Сжатие ----------
static func encode(pcm: PackedFloat32Array, seq: int, idx: int) -> PackedByteArray:
	var o := PackedByteArray(); o.resize(SIZE); var pred := clampi(int(pcm[0] * 32000.0), -32768, 32767); o.encode_u16(0, seq); o.encode_s16(2, pred); o[4] = idx; var n := HEAD
	for i in N:
		var st := STEP[idx]; var d := int(pcm[i] * 32000.0) - pred; var c := 0
		if d < 0: c = 8; d = -d
		var v := st >> 3
		if d >= st: c |= 4; d -= st; v += st
		st >>= 1
		if d >= st: c |= 2; d -= st; v += st
		st >>= 1
		if d >= st: c |= 1; v += st
		pred = clampi(pred - v if c & 8 else pred + v, -32768, 32767); idx = clampi(idx + NEXT[c & 7], 0, 88)
		if i & 1: o[n] |= c << 4; n += 1
		else: o[n] = c
	_end = idx; return o # в заголовке осталось начальное состояние, следующей посылке отдаём конечное
static var _end := 0
static func decode(b: PackedByteArray) -> PackedVector2Array:
	var o := PackedVector2Array(); o.resize(N); var pred := b.decode_s16(2); var idx := clampi(b[4], 0, 88)
	for i in N:
		var c := (b[HEAD + (i >> 1)] >> 4) if i & 1 else (b[HEAD + (i >> 1)] & 15); var st := STEP[idx]; var v := st >> 3
		if c & 4: v += st
		if c & 2: v += st >> 1
		if c & 1: v += st >> 2
		pred = clampi(pred - v if c & 8 else pred + v, -32768, 32767); idx = clampi(idx + NEXT[c & 7], 0, 88); var s := pred / 32768.0; o[i] = Vector2(s, s)
	return o

# ---------- Слух ----------
func hear(id: int, b: PackedByteArray) -> void:
	if b.size() != SIZE or int(Save.opt("vmode")) == OFF or is_muted(id): return
	if not ears.has(id): ears[id] = Ear.new()
	_hear(ears[id], b)
func _hear(e: Ear, b: PackedByteArray) -> void:
	if e.budget < 1.0: return # никто не говорит быстрее, чем живёт
	e.budget -= 1.0; var seq := b.decode_u16(0); var gap := (seq - e.seq) & 0xffff if e.seq >= 0 else 1
	if gap == 0 or gap > 0x8000 and _now() - e.last < 1.0: return # повтор или опоздавшая
	e.seq = seq; e.last = _now(); e.got += 1
	if e.p == null:
		var g := AudioStreamGenerator.new(); g.mix_rate_mode = AudioStreamGenerator.MIX_RATE_CUSTOM; g.mix_rate = RATE; g.buffer_length = 0.6; e.p = AudioStreamPlayer.new(); e.p.stream = g; e.p.bus = "Talk"; add_child(e.p)
	var pcm := decode(b); var s := 0.0
	for i in range(0, N, 4): s += pcm[i].x * pcm[i].x
	e.level = lerpf(e.level, clampf(sqrt(s * 4.0 / N) * 6.0, 0.0, 1.0), 0.5)
	if keep: for v in pcm: dump.append(v.x)
	e.q.append(pcm); if e.q.size() > 9: e.q = e.q.slice(-4) # отстали больше чем на треть секунды: догоняем
func _play(e: Ear, dt: float) -> void:
	e.budget = minf(e.budget + dt * 32.0, 40.0)
	if e.p == null: return
	if not e.on:
		if e.q.size() >= 3 or (not e.q.is_empty() and _now() - e.last > 0.12): e.on = true; e.p.play() # запас в 120 мс прячет рывки сети
		else: return
	var g := e.p.get_stream_playback() as AudioStreamGeneratorPlayback; if g == null: return
	while not e.q.is_empty() and g.can_push_buffer(N): g.push_buffer(e.q.pop_front())
	if e.q.is_empty() and _now() - e.last > 0.7: e.on = false; e.p.stop(); e.level = 0.0
