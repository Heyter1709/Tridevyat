class_name Rig
extends RefCounted
## Оживляет модель из суставов. Походка считается на лету, а удары разыгрываются по ключам: замах, удар, провод, возврат.
var j := {}
var rest := {}
var mis: Array[MeshInstance3D] = []
var root: Node3D
var t := randf() * 9.0
var ph := randf() * 6.0
var amp := 0.0
var jolt := 0.0                ## толчок от попадания, пружинит
var _jv := 0.0
var _js := 0.0
var style := "biped"
var gait := ""                 ## shamble, beast, guard, march
var k := 0.2
var tg := {}                   ## куда суставы должны прийти в этом кадре
var rrot := Vector3.ZERO       ## наклон всего тела
var rpos := Vector3.ZERO
var rsq := 0.0                 ## сжатие (+) и вытягивание (-)
var _stiff := 0.0
static var CLIPS := {}

func setup(n: Node3D, st: String = "biped") -> void:
	root = n; style = st; _walk(n); mis = Models.meshes(n)
	if CLIPS.is_empty(): _make()
func _walk(n: Node) -> void:
	for c in n.get_children():
		if c is Node3D: j[String(c.name)] = c; rest[String(c.name)] = (c as Node3D).position
		_walk(c)
func has(n: String) -> bool: return j.has(n)
func n(name: String) -> Node3D: return j.get(name)
func s(name: String, x: float, y: float = 0.0, z: float = 0.0, q: float = -1.0) -> void:
	var o: Node3D = j.get(name)
	if o: o.rotation = o.rotation.lerp(Vector3(x, y, z), k if q < 0.0 else q)
func p(name: String, off: Vector3, q: float = -1.0) -> void:
	var o: Node3D = j.get(name)
	if o: o.position = o.position.lerp(rest[name] + off, k if q < 0.0 else q)
func g(name: String, x: float, y: float = 0.0, z: float = 0.0) -> void: tg[name] = Vector3(x, y, z)
func inst(param: String, v: Variant) -> void:
	for m in mis: m.set_instance_shader_parameter(param, v)
## Толчок от попадания: бок случайный, сила 0..1.
func flinch(v: float) -> void: _jv += v * 9.0; _js = clampf(_js + randf_range(-1.0, 1.0) * v, -1.0, 1.0)

## speed — м/с, stride — длина шага, air — в воздухе. Для ударов по ключам wind идёт 0..1 замах и 1..2 удар с возвратом.
func tick(dt: float, speed: float, stride: float, air: bool, atk: String = "", wind: float = 0.0, hit: float = 0.0, pitch: float = 0.0) -> void:
	t += dt; k = 1.0 - exp(-dt * 15.0); amp = lerpf(amp, clampf(speed / 4.0, 0.0, 1.15) if not air else 0.15, 1.0 - exp(-dt * 9.0)); ph += speed / maxf(stride, 0.2) * PI * dt
	var h := minf(dt, 0.04) # дальних двигают раз в несколько кадров: на длинном шаге пружина раскачалась бы до бесконечности
	_jv = clampf(_jv + (-jolt * 210.0 - _jv * 17.0) * h, -40.0, 40.0); jolt = clampf(jolt + _jv * h, -1.0, 1.0); _js *= exp(-dt * 5.0); tg.clear(); _stiff = 0.0; tg["@rot"] = Vector3.ZERO; tg["@pos"] = Vector3.ZERO; tg["@sq"] = Vector3.ZERO
	var clip := CLIPS.has(atk)
	match style:
		"biped": _biped("" if clip else atk, wind, hit, pitch, air)
		"float": _float()
		"imp": _imp()
		"hop": _hop()
		"brute": _brute()
		"quad": _quad(atk, wind)
	if clip: _clip(CLIPS[atk], wind)
	elif absf(rrot.y) > PI: rrot.y = wrapf(rrot.y, -PI, PI) # после полного оборота не раскручиваться обратно
	if tg.has("torso"): tg.torso += Vector3(jolt * 0.55, _js * jolt * 0.9, _js * jolt * 0.35)
	if tg.has("head"): tg.head += Vector3(jolt * 0.7, -_js * jolt * 0.6, 0)
	var kk := lerpf(k, 1.0, _stiff)
	for q: String in tg:
		var v: Vector3 = tg[q]
		if q[0] == "@":
			if q == "@rot": rrot = rrot.lerp(v, kk)
			elif q == "@pos": rpos = rpos.lerp(v, kk)
			else: rsq = lerpf(rsq, v.x, kk)
		elif q == "hips^" or q == "torso^":
			var o: Node3D = j.get(q.left(-1)); if o: o.position = o.position.lerp(rest[q.left(-1)] + v, kk)
		else:
			var o: Node3D = j.get(q); if o: o.rotation = o.rotation.lerp(v, kk)
	if j.has("shield") and style == "biped": # щит всегда стоит торчком, как ни сгибай руку
		j.shield.rotation = Vector3(-(j.arm_l.rotation.x + j.fore_l.rotation.x + j.hand_l.rotation.x) * 0.92 - j.torso.rotation.x * 0.6, 0, 0)

func _clip(ks: Array, u: float) -> void:
	var i := 0
	while i < ks.size() - 2 and u >= float(ks[i + 1][0]): i += 1
	var a: Array = ks[i]; var b: Array = ks[i + 1]; var f := clampf((u - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0); var fast: bool = b.size() > 2
	f = 1.0 - pow(1.0 - f, 2.6) if fast else smoothstep(0.0, 1.0, f); _stiff = 0.75 if fast else 0.35; var ka: Dictionary = a[1]; var kb: Dictionary = b[1]
	for q: String in ka: if not kb.has(q): tg[q] = (ka[q] as Vector3).lerp(tg.get(q, Vector3.ZERO), f)
	for q: String in kb: tg[q] = (ka.get(q, tg.get(q, Vector3.ZERO)) as Vector3).lerp(kb[q], f)

# ---------- Походка ----------
func _legs(a: float, lift: float = 1.0) -> void:
	var q := sin(ph); var c := cos(ph)
	g("thigh_l", q * 0.78 * a + 0.05 + 0.08 * a); g("thigh_r", -q * 0.78 * a + 0.05 + 0.08 * a); g("shin_l", -(0.12 + maxf(c, 0.0) * 1.25 * a * lift)); g("shin_r", -(0.12 + maxf(-c, 0.0) * 1.25 * a * lift)); g("foot_l", 0.08 + maxf(-q, 0.0) * 0.45 * a); g("foot_r", 0.08 + maxf(q, 0.0) * 0.45 * a)

func _biped(atk: String, w: float, h: float, pitch: float, air: bool) -> void:
	var a := amp; var q := sin(ph); var b := sin(t * 1.9) * 0.03; _legs(a)
	if air: g("thigh_l", 0.75); g("thigh_r", 0.15); g("shin_l", -1.1); g("shin_r", -0.6)
	tg["hips^"] = Vector3(q * 0.03 * a, absf(cos(ph)) * 0.09 * a - 0.03 * a + b * 0.3, 0); g("hips", 0, -q * 0.16 * a, q * 0.05 * a)
	var lean := -0.17 * a; var tw := q * 0.24 * a; g("head", b - lean * 0.6, -tw * 0.7, sin(t * 0.8) * 0.04); g("jaw", -0.12 - 0.12 * sin(t * 3.0))
	match atk:
		"gun":
			g("torso", lean * 0.4 + pitch * 0.35 + jolt * 0.3, tw * 0.3 + 0.12, 0); g("arm_r", 1.12 + pitch * 0.7 + h * 0.35, 0.0, 0.1); g("fore_r", 0.42 + h * 0.2); g("arm_l", 1.28 + pitch * 0.7 + h * 0.2, 0.0, 0.48); g("fore_l", 0.5)
			var wn: Node3D = j.get("weapon")
			if wn: wn.rotation.x = pitch - (j.arm_r.rotation.x + j.fore_r.rotation.x + j.hand_r.rotation.x + j.torso.rotation.x) + h * 0.15
		"sword": _stiff = 0.45; g("torso", lean * 0.5 - 0.15 * h, tw - 0.75 * w + 0.8 * h); g("arm_r", 1.0 + 1.5 * w + 0.35 * h, 0, 0.9 * w - 0.7 * h + 0.1); g("fore_r", 0.7 + 0.4 * w - 0.6 * h); g("arm_l", 0.5 - 0.7 * h, 0, -0.3); g("fore_l", 0.9)
		"cast": _stiff = 0.3; g("torso", 0.1 - 0.35 * h, -0.45 * h); g("arm_r", 0.7, 0, 0.35); g("fore_r", 0.9); g("arm_l", 1.0 + 0.8 * h, 0, 0.25); g("fore_l", 1.0 - 0.95 * h); g("head", -0.05, 0.3 * h)
		"carry": g("torso", lean * 0.5 + 0.12, tw * 0.3); g("arm_r", 1.25, 0, -0.32); g("fore_r", 0.75); g("arm_l", 1.25, 0, 0.32); g("fore_l", 0.75)
		"cheer": var c := sin(t * 11.0); g("torso", 0.1, 0.15 * c); g("arm_r", 2.75 + 0.25 * c, 0, 0.3); g("arm_l", 2.75 - 0.25 * c, 0, -0.3); g("fore_r", 0.35); g("fore_l", 0.35); g("head", 0.25)
		"block": g("torso", lean, 0.4); g("arm_l", 1.35, 0, 0.35); g("fore_l", 0.8); g("arm_r", 0.4 - q * 0.3 * a, 0, 0.15); g("fore_r", 0.9)
		"down": g("torso", -0.55 + b); g("head", -0.5); g("arm_l", 0.9, 0, -0.2); g("arm_r", 0.7, 0, 0.2); g("fore_l", 0.5); g("fore_r", 0.9); g("thigh_l", 1.5); g("shin_l", -1.5); g("thigh_r", 0.0); g("shin_r", -1.6); tg["hips^"] = Vector3(0, -0.42, 0)
		"em_bow":
			var u := smoothstep(0.0, 0.55, w) * smoothstep(2.0, 1.45, w); g("torso", -1.0 * u + b, 0.2 * u); g("head", -0.25 * u); g("arm_r", 1.0 * u, 0, 0.12 - 0.75 * u); g("fore_r", 0.25 + 1.1 * u); g("arm_l", -0.55 * u, 0, -0.1 - 0.5 * u); g("fore_l", 0.25); g("thigh_l", 0.38 * u); g("shin_l", -0.5 * u)
		"em_dance": # вприсядку
			var bt := w * 7.4; var c := sin(bt); var x := absf(cos(bt)); _stiff = 0.35; tg["hips^"] = Vector3(0.05 * c, -0.36 + 0.13 * x, 0); g("hips", 0, 0.12 * c, 0); g("torso", 0.06, -0.2 * c, 0.07 * c); g("head", 0.14, 0.25 * c, -0.1 * c); g("arm_r", 0.62, 0, 0.12); g("fore_r", 1.5, 1.2); g("arm_l", 0.86, 0, -0.12); g("fore_l", 1.5, -1.2); var kl := maxf(c, 0.0); var kr := maxf(-c, 0.0); g("thigh_l", 1.05 + 0.5 * kl); g("shin_l", -1.95 + 1.85 * kl); g("thigh_r", 1.05 + 0.5 * kr); g("shin_r", -1.95 + 1.85 * kr); g("foot_l", 0.3 * kl); g("foot_r", 0.3 * kr)
		"em_cheer": var c := sin(w * 11.0); var u := absf(sin(w * 7.0)); g("torso", 0.12, 0.15 * c); g("arm_r", 2.75 + 0.25 * c, 0, 0.3); g("arm_l", 2.75 - 0.25 * c, 0, -0.3); g("fore_r", 0.35); g("fore_l", 0.35); g("head", 0.25); tg["hips^"] = Vector3(0, 0.2 * u, 0); g("thigh_l", 0.35 * u); g("thigh_r", 0.2 * u); g("shin_l", -0.7 * u); g("shin_r", -0.5 * u)
		"em_help": var c := sin(w * 7.5); _stiff = 0.3; g("torso", 0.05, 0.1 * c); g("arm_r", 2.7, 0, 0.15 + 0.6 * c); g("arm_l", 2.7, 0, -0.15 - 0.6 * c); g("fore_r", 0.2); g("fore_l", 0.2); g("head", 0.15, 0.2 * c)
		"em_come": var c := 0.5 + 0.5 * sin(w * 8.0); _stiff = 0.3; g("torso", 0.05, 0.3); g("arm_r", 1.45 + 0.5 * c, 0, 0.1); g("fore_r", 0.2 + 1.5 * c); g("arm_l", 0.1, 0, -0.45); g("fore_l", 1.2); g("head", 0.05, -0.15)
		"em_thanks": var u := smoothstep(0.0, 0.4, w) * smoothstep(2.2, 1.7, w); var c := absf(sin(w * 3.4)); g("torso", -0.22 * u * c, 0.0); g("head", -0.4 * u * c); g("arm_r", 0.5 * u, 0, 0.1); g("fore_r", 0.25 + 1.45 * u, 1.05 * u); g("arm_l", 0.1, 0, -0.1); g("fore_l", 0.25)
		"em_laugh": var c := sin(w * 21.0); _stiff = 0.25; g("torso", 0.3 + 0.08 * c, 0.0, 0.08 * sin(w * 3.0)); g("head", 0.45 + 0.08 * c, 0, 0.12 * sin(w * 3.0)); g("jaw", -0.5); g("arm_r", 0.12 + 0.05 * c, 0, 0.3); g("fore_r", 1.35, 1.05); g("arm_l", 0.12 - 0.05 * c, 0, -0.3); g("fore_l", 1.35, -1.05); tg["hips^"] = Vector3(0, 0.02 * c, 0)
		"em_angry": var c := sin(w * 13.0); var u := maxf(sin(w * 8.0), 0.0); _stiff = 0.3; g("torso", -0.22, 0.32); g("arm_r", 2.15 + 0.3 * c, 0, 0.1); g("fore_r", 1.35 + 0.25 * c); g("arm_l", -0.1, 0, -0.35); g("fore_l", 1.3); g("head", -0.05, -0.25); g("thigh_l", 0.75 * u); g("shin_l", -0.9 * u)
		"sleep": var z := sin(t * 1.1) * 0.05; g("torso", -0.42 + z, 0.12); g("head", -0.5 + z, 0.25, 0.2); g("arm_l", 0.75, 0, -0.1); g("arm_r", 0.65, 0, 0.1); g("fore_l", 0.8); g("fore_r", 0.9); g("thigh_l", 1.65, 0, -0.2); g("thigh_r", 1.5, 0, 0.25); g("shin_l", -1.75); g("shin_r", -1.5); tg["hips^"] = Vector3(0, -0.5, 0)
		"watch": var z := sin(t * 0.55); g("torso", 0.02 + b, z * 0.35); g("head", b, z * 0.55, 0.06 * sin(t * 1.3)); g("arm_r", 0.25 + b, 0, 0.16); g("fore_r", 0.45); g("arm_l", 0.15 - b, 0, -0.16); g("fore_l", 0.35); g("hips", 0, z * 0.1, 0.05 * z)
		_:
			match gait:
				"shamble": var l := sin(ph * 2.0); g("torso", lean - 0.16 + b - 0.05 * l * a, tw * 1.2, 0.1 * q * a); g("arm_l", 0.85 + 0.4 * a - q * 0.28 * a + b * 2.0, 0, -0.1); g("arm_r", 0.35 + 0.75 * a + q * 0.28 * a - b * 2.0, 0, 0.12); g("fore_l", 0.55 + 0.2 * l * a); g("fore_r", 0.75 - 0.2 * l * a); g("head", 0.1 + b - lean * 0.6, -tw, 0.16 * sin(t * 1.3) + 0.1 * q * a)
				"beast":
					var f := clampf(a, 0.0, 1.0); var u := sin(ph); var v := sin(ph - 0.9); var x := sin(ph + 2.4); g("torso", lerpf(-0.42, -1.12, f) + 0.16 * u * f + b, 0.06 * v * f); g("head", lerpf(0.35, 0.95, f) - 0.12 * u * f, 0.12 * sin(t * 1.1)); g("arm_l", lerpf(0.55, 1.05, f) + u * 0.95 * f + b * 2.0, 0, -0.14); g("arm_r", lerpf(0.55, 1.05, f) + v * 0.95 * f - b * 2.0, 0, 0.14); g("fore_l", 0.35 + maxf(-u, 0.0) * 0.8 * f); g("fore_r", 0.35 + maxf(-v, 0.0) * 0.8 * f)
					g("thigh_l", 0.35 + x * 0.95 * f); g("thigh_r", 0.35 + sin(ph + 1.7) * 0.95 * f); g("shin_l", -0.65 - maxf(cos(ph + 2.4), 0.0) * 0.9 * f); g("shin_r", -0.65 - maxf(cos(ph + 1.7), 0.0) * 0.9 * f); tg["hips^"] = Vector3(0, -0.12 - 0.08 * f + 0.17 * f * maxf(sin(ph + 0.8), -0.3), 0); g("tail", 0.4 + 0.3 * u * f, sin(t * 3.0) * 0.4)
				"guard": g("torso", lean, 0.42 + tw * 0.3); g("arm_l", 1.3 + b, 0, 0.35); g("fore_l", 0.8); g("arm_r", 0.35 - q * 0.45 * a, 0, 0.18); g("fore_r", 1.0)
				"march": g("torso", lean * 0.6 + b, tw * 0.8, 0.05 * q * a); g("arm_l", 0.75 - q * 0.25 * a, 0, 0.1); g("fore_l", 0.9); g("arm_r", 0.25 + q * 0.5 * a, 0, 0.2); g("fore_r", 0.35)
				"lizard": # корпус вперёд, хвост в противовес, лапы поджаты, голова смотрит ровно
					var f := clampf(a, 0.0, 1.0); var y := sin(ph) * 0.16 * f; g("hips", 0, -y, 0); g("torso", -0.3 - 0.36 * f + b, y * 2.0, 0.04 * q * f); g("head", 0.26 + 0.34 * f - b + 0.05 * sin(ph * 2.0) * f, -y * 1.6 + 0.14 * sin(t * 0.9), 0.1 * sin(t * 0.7)); g("arm_l", 0.85 + 0.25 * f - q * 0.3 * a, 0, -0.12); g("arm_r", 0.85 + 0.25 * f + q * 0.3 * a, 0, 0.12); g("fore_l", 0.95 + 0.1 * b); g("fore_r", 0.95 - 0.1 * b)
					g("hand_l", -0.5); g("hand_r", -1.25 if j.has("spear") else -0.5); tg["hips^"] += Vector3(0, -0.05 - 0.03 * f, 0); g("thigh_l", tg.thigh_l.x + 0.22); g("thigh_r", tg.thigh_r.x + 0.22); g("shin_l", tg.shin_l.x - 0.3); g("shin_r", tg.shin_r.x - 0.3); g("tail", 0.16 + 0.3 * f + 0.06 * sin(t * 1.7), -y * 1.8 + 0.2 * sin(t * 1.3)); g("tail2", 0.1 + 0.12 * f, -sin(ph - 0.9) * 0.35 * f + 0.35 * sin(t * 1.3 - 0.9)); g("jaw", -0.05 - 0.14 * maxf(sin(t * 2.3), 0.0))
				"archer": g("torso", lean * 0.5 + b, 0.3 + tw * 0.4); g("arm_r", 0.75 + 0.1 * q * a, 0, 0.05); g("fore_r", 0.55); g("arm_l", 0.7 - 0.15 * q * a, 0, 0.35); g("fore_l", 0.9)
				_: g("torso", lean + b, tw); g("arm_l", -q * 0.75 * a + 0.1 + b, 0, -0.1); g("arm_r", q * 0.75 * a + 0.1 - b, 0, 0.1); g("fore_l", 0.25 + 0.75 * a); g("fore_r", 0.25 + 0.75 * a)

func _float() -> void:
	var b := sin(t * 2.0); g("torso", -0.2 * amp + 0.03 * b, sin(t * 0.9) * 0.1, sin(t * 1.3) * 0.05); g("head", 0.08 + 0.12 * b, sin(t * 0.7) * 0.25); g("skirt", 0.26 * amp + sin(t * 2.3) * 0.1, 0, sin(t * 1.7) * 0.09); g("skirt2", 0.36 * amp + sin(t * 2.3 - 0.9) * 0.14, 0, sin(t * 1.7 - 0.8) * 0.13); g("jaw", -0.15)
	if j.has("hips"): tg["hips^"] = Vector3(0, b * 0.07, 0)
	else: tg["torso^"] = Vector3(0, b * 0.07, 0)
	g("arm_l", 0.45 + b * 0.16, 0, -0.28 - 0.08 * b); g("arm_r", 0.45 - b * 0.16, 0, 0.28 - 0.08 * b); g("fore_l", 0.5 + 0.12 * b); g("fore_r", 0.5 - 0.12 * b)

func _imp() -> void:
	var f := sin(t * (24.0 if style == "imp" and gait == "" else 11.0)); var fa := 0.75 if gait == "" else 0.6; g("torso", -0.28 * amp + sin(t * 2.0) * 0.06, sin(t * 1.4) * 0.15); g("head", 0.22 * amp, sin(t * 1.1) * 0.25); g("tail", -0.4 + sin(t * 4.0) * 0.3, sin(t * 3.0) * 0.4); g("tail2", sin(t * 4.0 - 0.8) * 0.3, sin(t * 3.0 - 0.8) * 0.4); g("arm_l", 0.5 + sin(t * 3.3) * 0.1, 0, -0.3); g("arm_r", 0.5 - sin(t * 3.3) * 0.1, 0, 0.3); g("thigh_l", 0.4 + sin(t * 3.0) * 0.2); g("thigh_r", 0.4 - sin(t * 3.0) * 0.2); g("jaw", -0.1)
	tg["torso^"] = Vector3(0, -f * 0.03, 0); s("wing_l", 0, 0, 0.35 + f * fa, 0.8); s("wing_r", 0, 0, -0.35 - f * fa, 0.8)

func _hop() -> void:
	var q := sin(ph); var u := absf(q) * amp; tg["torso^"] = Vector3(0, u * 0.24, 0); g("torso", 0.22 * u - 0.12 * amp, 0, q * 0.16 * amp); g("thigh_l", q * 0.95 * amp); g("thigh_r", -q * 0.95 * amp); g("foot_l", 0.1); g("foot_r", 0.1); g("arm_l", 0.4 - q * 1.1 * amp + sin(t * 4.0) * 0.1, 0, -0.3 - 0.4 * u); g("arm_r", 0.4 + q * 1.1 * amp - sin(t * 4.0) * 0.1, 0, 0.3 + 0.4 * u); g("jaw", -0.1 - 0.25 * absf(sin(t * 5.0))); tg["@sq"] = Vector3(0.12 * (1.0 - absf(q)) * amp - 0.05 * u, 0, 0)

## Зверь на четырёх лапах: рысь на малом ходу, галоп на большом.
func _quad(atk: String, u: float) -> void:
	var a := clampf(amp, 0.0, 1.0); var b := sin(t * 1.8); var o := {"fl": 0.0, "fr": 0.55, "bl": 2.7, "br": 3.2}
	for q: String in o: var v := sin(ph + float(o[q])); var c := cos(ph + float(o[q])); g("leg_" + q, v * 0.95 * a); g("shin_" + q, (-1.0 if q[0] == "f" else 1.0) * (0.06 + maxf(c, 0.0) * 1.15 * a))
	var s2 := sin(ph + 0.6); tg["torso^"] = Vector3(0, maxf(sin(ph + 2.2), -0.4) * 0.16 * a + b * 0.012, 0); g("torso", 0.14 * s2 * a); g("head", -0.12 * s2 * a + 0.05 * b, 0.12 * sin(t * 0.8)); g("tail", 0.35 * a + 0.15 * sin(t * 2.4), 0.3 * sin(t * 1.9)); g("jaw", -0.08 - 0.05 * b)
	if atk == "swipe": _stiff = 0.6; var k1 := smoothstep(0.0, 0.25, u) * smoothstep(1.0, 0.5, u); var k2 := smoothstep(0.18, 0.4, u) * smoothstep(1.0, 0.55, u); g("torso", 0.75 * k1 - 0.35 * k2, 0.4 * k1 - 0.9 * k2); g("leg_fr", 1.6 * k1 - 0.9 * k2, 0, 0.5 * k1); g("leg_fl", 0.9 * k1); g("shin_fr", -0.8 * k1); g("jaw", -0.6 * k1); g("leg_bl", -0.4 * k1); g("leg_br", -0.4 * k1)
func _brute() -> void:
	var a := amp; var q := sin(ph); var c := absf(cos(ph)); g("thigh_l", q * 0.55 * a); g("thigh_r", -q * 0.55 * a); g("foot_l", -q * 0.3 * a); g("foot_r", q * 0.3 * a); tg["hips^"] = Vector3(q * 0.06 * a, c * 0.1 * a + sin(t * 1.4) * 0.02, 0); g("jaw", -0.08); g("torso", -0.1 * a + sin(t * 1.4) * 0.03, q * 0.16 * a, q * 0.09 * a); g("arm_l", 0.35 - q * 0.5 * a, 0, -0.14 - 0.05 * sin(t * 1.4)); g("arm_r", 0.35 + q * 0.5 * a, 0, 0.14 + 0.05 * sin(t * 1.4)); g("fore_l", 0.35 + 0.15 * a); g("fore_r", 0.35 + 0.15 * a); g("head", 0.05, -q * 0.12 * a + 0.1 * sin(t * 0.7))

# ---------- Удары по ключам ----------
## Ключ: [доля времени, {сустав: поворот}, быстрый?]. 0..1 замах, 1 сам удар, 1..2 провод и возврат.
static func _mir(ks: Array) -> Array:
	var out := []
	for q: Array in ks:
		var d := {}
		for n: String in q[1]:
			var v: Vector3 = q[1][n]; var m := n
			if n.ends_with("_l"): m = n.left(-1) + "r"
			elif n.ends_with("_r"): m = n.left(-1) + "l"
			d[m] = v if n == "@sq" else (Vector3(-v.x, v.y, v.z) if n in ["hips^", "torso^", "@pos"] else Vector3(v.x, -v.y, -v.z))
		var r := [q[0], d]; if q.size() > 2: r.append(true)
		out.append(r)
	return out
static func V(x: float, y: float = 0.0, z: float = 0.0) -> Vector3: return Vector3(x, y, z)
static func _make() -> void:
	var c := {}
	c.swipe_r = [[0.0, {}], [0.6, {"torso": V(0.1, -0.8, 0.08), "head": V(0, 0.6), "arm_r": V(1.55, 0, 1.3), "fore_r": V(1.0), "arm_l": V(0.8, 0, -0.1), "fore_l": V(1.1), "thigh_r": V(-0.4), "shin_r": V(-0.4), "thigh_l": V(0.45), "shin_l": V(-0.5), "hips^": V(0, -0.08)}], [1.0, {"torso": V(0.16, -0.95, 0.1), "head": V(0.05, 0.75), "arm_r": V(1.7, 0, 1.5), "fore_r": V(1.25), "arm_l": V(0.9, 0, -0.1), "fore_l": V(1.2), "thigh_r": V(-0.45), "shin_r": V(-0.4), "thigh_l": V(0.5), "shin_l": V(-0.6), "hips^": V(0, -0.1)}],
		[1.14, {"torso": V(-0.42, 0.85, -0.12), "head": V(0.2, -0.6), "arm_r": V(1.3, 0, -0.85), "fore_r": V(0.1), "arm_l": V(-0.6, 0, -0.55), "fore_l": V(0.6), "thigh_l": V(0.85), "shin_l": V(-0.65), "thigh_r": V(-0.6), "shin_r": V(-0.15), "hips^": V(0, -0.16)}, 1], [1.42, {"torso": V(-0.5, 1.0, -0.15), "head": V(0.25, -0.65), "arm_r": V(0.95, 0, -1.05), "fore_r": V(0.3), "arm_l": V(-0.7, 0, -0.6), "fore_l": V(0.6), "thigh_l": V(0.85), "shin_l": V(-0.7), "thigh_r": V(-0.6), "shin_r": V(-0.2), "hips^": V(0, -0.17)}], [2.0, {}]]
	c.swipe_l = _mir(c.swipe_r)
	c.smash = [[0.0, {}], [0.65, {"torso": V(0.42), "head": V(0.15), "arm_r": V(2.95, 0, 0.12), "arm_l": V(2.95, 0, -0.12), "fore_r": V(0.75), "fore_l": V(0.75), "hips^": V(0, 0.05), "thigh_l": V(0.25), "jaw": V(-0.7)}], [1.0, {"torso": V(0.55), "head": V(0.2), "arm_r": V(3.15, 0, 0.1), "arm_l": V(3.15, 0, -0.1), "fore_r": V(0.95), "fore_l": V(0.95), "hips^": V(0, 0.09), "thigh_l": V(0.35), "shin_l": V(-0.4), "jaw": V(-0.8)}],
		[1.13, {"torso": V(-0.95), "head": V(0.6), "arm_r": V(0.75, 0, -0.1), "arm_l": V(0.75, 0, 0.1), "fore_r": V(0.05), "fore_l": V(0.05), "hips^": V(0, -0.3), "thigh_l": V(1.15), "shin_l": V(-1.25), "thigh_r": V(-0.3), "shin_r": V(-0.8), "jaw": V(-0.3)}, 1], [1.5, {"torso": V(-1.0), "head": V(0.55), "arm_r": V(0.6, 0, -0.1), "arm_l": V(0.6, 0, 0.1), "fore_r": V(0.15), "fore_l": V(0.15), "hips^": V(0, -0.33), "thigh_l": V(1.15), "shin_l": V(-1.3), "thigh_r": V(-0.3), "shin_r": V(-0.85)}], [2.0, {}]]
	c.flurry = [[0.0, {}], [1.0, {"torso": V(0.1, -0.9), "head": V(0.4, 0.6), "arm_r": V(1.6, 0, 1.4), "fore_r": V(1.0), "arm_l": V(1.0, 0, -0.5), "fore_l": V(0.8), "jaw": V(-0.7), "hips^": V(0, -0.14)}], [1.1, {"torso": V(-0.45, 0.8), "head": V(0.5, -0.4), "arm_r": V(1.2, 0, -0.8), "fore_r": V(0.1), "arm_l": V(1.6, 0, -1.4), "fore_l": V(1.0), "jaw": V(-0.7)}, 1], [1.3, {"torso": V(-0.45, 0.9), "head": V(0.5, -0.5), "arm_r": V(1.1, 0, -0.9), "fore_r": V(0.3), "arm_l": V(1.7, 0, -1.45), "fore_l": V(1.1), "jaw": V(-0.5)}], [1.4, {"torso": V(-0.5, -0.8), "head": V(0.5, 0.4), "arm_l": V(1.2, 0, 0.8), "fore_l": V(0.1), "arm_r": V(2.8, 0, 0.4), "fore_r": V(0.9), "jaw": V(-0.7)}, 1], [1.58, {"torso": V(0.1, -0.7), "head": V(0.4, 0.4), "arm_l": V(1.0, 0, 0.8), "fore_l": V(0.3), "arm_r": V(3.0, 0, 0.3), "fore_r": V(0.9), "jaw": V(-0.8)}], [1.68, {"torso": V(-0.9, 0.3), "head": V(0.7), "arm_r": V(0.8, 0, -0.2), "fore_r": V(0.05), "arm_l": V(-0.5, 0, -0.6), "fore_l": V(0.4), "hips^": V(0, -0.25), "thigh_l": V(1.0), "shin_l": V(-1.0)}, 1], [2.0, {}]]
	c.leap = [[0.0, {}], [0.9, {"torso": V(-0.7), "head": V(0.7), "arm_r": V(-0.9, 0, 0.35), "arm_l": V(-0.9, 0, -0.35), "fore_r": V(0.3), "fore_l": V(0.3), "thigh_l": V(1.35), "thigh_r": V(1.1), "shin_l": V(-1.9), "shin_r": V(-1.8), "hips^": V(0, -0.42), "jaw": V(-0.2), "@sq": V(0.12)}], [1.0, {"torso": V(-0.75), "head": V(0.75), "arm_r": V(-1.1, 0, 0.35), "arm_l": V(-1.1, 0, -0.35), "thigh_l": V(1.4), "thigh_r": V(1.15), "shin_l": V(-2.0), "shin_r": V(-1.9), "hips^": V(0, -0.46), "@sq": V(0.16)}], [1.1, {"torso": V(-0.9), "head": V(1.0), "arm_r": V(2.6, 0, 0.25), "arm_l": V(2.6, 0, -0.25), "fore_r": V(0.2), "fore_l": V(0.2), "thigh_l": V(-0.6), "thigh_r": V(-0.8), "shin_l": V(-0.3), "shin_r": V(-0.4), "jaw": V(-0.9), "@rot": V(-0.35), "@sq": V(-0.14)}, 1], [1.5, {"torso": V(-0.7), "head": V(0.8), "arm_r": V(2.3, 0, 0.3), "arm_l": V(2.3, 0, -0.3), "thigh_l": V(0.4), "thigh_r": V(0.1), "shin_l": V(-0.8), "shin_r": V(-0.8), "jaw": V(-0.9), "@rot": V(-0.2)}], [1.66, {"torso": V(-1.0), "head": V(0.8), "arm_r": V(0.8, 0, -0.1), "arm_l": V(0.8, 0, 0.1), "thigh_l": V(1.3), "thigh_r": V(0.9), "shin_l": V(-1.6), "shin_r": V(-1.4), "hips^": V(0, -0.36), "@sq": V(0.14)}, 1], [2.0, {}]]
	c.howl = [[0.0, {}], [0.35, {"torso": V(-0.7), "head": V(-0.3), "arm_r": V(0.5, 0, 0.2), "arm_l": V(0.5, 0, -0.2), "hips^": V(0, -0.2), "thigh_l": V(0.8), "thigh_r": V(0.6), "shin_l": V(-1.1), "shin_r": V(-0.9)}], [0.7, {"torso": V(0.5), "head": V(0.95), "arm_r": V(-0.4, 0, 1.0), "arm_l": V(-0.4, 0, -1.0), "fore_r": V(0.6), "fore_l": V(0.6), "jaw": V(-1.0), "hips^": V(0, 0.03), "@sq": V(-0.06)}, 1], [1.6, {"torso": V(0.55), "head": V(1.0), "arm_r": V(-0.5, 0, 1.1), "arm_l": V(-0.5, 0, -1.1), "fore_r": V(0.7), "fore_l": V(0.7), "jaw": V(-1.0), "hips^": V(0, 0.03), "@sq": V(-0.06)}], [2.0, {}]]
	c.wake = [[0.0, {"torso": V(-0.42, 0.12), "head": V(-0.5, 0.25), "thigh_l": V(1.65, 0, -0.2), "thigh_r": V(1.5, 0, 0.25), "shin_l": V(-1.75), "shin_r": V(-1.5), "hips^": V(0, -0.5)}], [0.25, {"head": V(0.4), "torso": V(0.1), "thigh_l": V(1.2), "thigh_r": V(1.2), "shin_l": V(-1.6), "shin_r": V(-1.4), "hips^": V(0, -0.35), "arm_r": V(0.6, 0, 0.8), "arm_l": V(0.6, 0, -0.8)}, 1], [0.6, {"torso": V(0.35), "head": V(0.4), "arm_r": V(1.4, 0, 1.1), "arm_l": V(1.4, 0, -1.1), "fore_r": V(1.0), "fore_l": V(1.0), "jaw": V(-0.9), "hips^": V(0, 0.12), "@sq": V(-0.1)}, 1], [1.2, {"torso": V(-0.3), "head": V(0.4), "arm_r": V(0.9, 0, 0.7), "arm_l": V(0.9, 0, -0.7), "fore_r": V(0.9), "fore_l": V(0.9), "jaw": V(-0.8), "hips^": V(0, -0.1)}], [2.0, {}]]
	c.emerge = [[0.0, {"torso": V(-0.1), "head": V(0.5), "arm_r": V(3.0, 0, 0.2), "arm_l": V(3.0, 0, -0.2), "fore_r": V(0.1), "fore_l": V(0.1)}], [0.7, {"torso": V(-0.15, 0.3), "head": V(0.6), "arm_r": V(2.9, 0, 0.3), "arm_l": V(2.2, 0, -0.5), "fore_r": V(0.3), "fore_l": V(1.0), "jaw": V(-0.6)}], [1.1, {"torso": V(-0.6, -0.3), "head": V(0.6), "arm_r": V(1.6, 0, 0.6), "arm_l": V(1.3, 0, -0.6), "fore_r": V(1.2), "fore_l": V(0.9), "thigh_l": V(1.2), "shin_l": V(-1.4), "hips^": V(0, -0.1)}], [1.5, {"torso": V(0.25), "head": V(0.4), "arm_r": V(0.6, 0, 0.7), "arm_l": V(0.6, 0, -0.7), "jaw": V(-0.8), "@sq": V(-0.05)}, 1], [2.0, {}]]
	c.shoot = [[0.0, {}], [0.3, {"torso": V(0.0, 0.55), "head": V(0, -0.5), "arm_r": V(1.5, 0, -0.1), "fore_r": V(0.08), "arm_l": V(1.45, 0, 0.6), "fore_l": V(0.3)}], [0.95, {"torso": V(0.05, 0.85), "head": V(0.02, -0.8), "arm_r": V(1.55, 0, -0.35), "fore_r": V(0.02), "arm_l": V(1.35, 0, -0.55), "fore_l": V(1.75), "hips^": V(0, -0.05)}], [1.0, {"torso": V(0.05, 0.87), "head": V(0.02, -0.82), "arm_r": V(1.55, 0, -0.35), "fore_r": V(0.02), "arm_l": V(1.35, 0, -0.6), "fore_l": V(1.8), "hips^": V(0, -0.05)}], [1.08, {"torso": V(0.12, 0.95), "head": V(0.05, -0.8), "arm_r": V(1.72, 0, -0.3), "fore_r": V(0.02), "arm_l": V(0.9, 0, -1.3), "fore_l": V(0.9)}, 1], [1.5, {"torso": V(0.05, 0.8), "head": V(0, -0.7), "arm_r": V(1.5, 0, -0.3), "arm_l": V(0.7, 0, -1.0), "fore_l": V(0.8)}], [2.0, {}]]
	c.volley = [[0.0, {}], [0.4, {"torso": V(0.4, 0.7), "head": V(0.4, -0.6), "arm_r": V(2.1, 0, -0.2), "fore_r": V(0.05), "arm_l": V(1.9, 0, 0.3), "fore_l": V(0.6)}], [1.0, {"torso": V(0.5, 0.85), "head": V(0.45, -0.75), "arm_r": V(2.2, 0, -0.3), "fore_r": V(0.02), "arm_l": V(1.8, 0, -0.6), "fore_l": V(1.8), "thigh_r": V(-0.3), "hips^": V(0, -0.05)}], [1.08, {"torso": V(0.6, 0.9), "head": V(0.5, -0.75), "arm_r": V(2.35, 0, -0.3), "arm_l": V(1.2, 0, -1.3), "fore_l": V(0.9)}, 1], [2.0, {}]]
	c.chop = [[0.0, {}], [0.65, {"torso": V(0.3, -0.5), "head": V(0, 0.4), "arm_r": V(2.9, 0, 0.45), "fore_r": V(0.9), "arm_l": V(1.2, 0, 0.1), "fore_l": V(1.0), "thigh_l": V(0.4)}], [1.0, {"torso": V(0.42, -0.6), "head": V(0, 0.5), "arm_r": V(3.15, 0, 0.45), "fore_r": V(1.15), "arm_l": V(1.2, 0, 0.1), "fore_l": V(1.0), "thigh_l": V(0.5), "shin_l": V(-0.5)}], [1.12, {"torso": V(-0.75, 0.45), "head": V(0.4, -0.3), "arm_r": V(0.7, 0, -0.35), "fore_r": V(0.02), "arm_l": V(0.4, 0, -0.5), "fore_l": V(1.0), "hips^": V(0, -0.2), "thigh_l": V(1.0), "shin_l": V(-0.95), "thigh_r": V(-0.35)}, 1], [1.55, {"torso": V(-0.8, 0.5), "head": V(0.4, -0.3), "arm_r": V(0.6, 0, -0.35), "fore_r": V(0.1), "arm_l": V(0.4, 0, -0.5), "fore_l": V(1.0), "hips^": V(0, -0.2), "thigh_l": V(1.0), "shin_l": V(-0.95), "thigh_r": V(-0.35)}], [2.0, {}]]
	c.bash = [[0.0, {}], [1.0, {"torso": V(0.1, 0.9), "head": V(0, -0.6), "arm_l": V(0.8, 0, -0.3), "fore_l": V(1.7), "arm_r": V(0.3, 0, 0.4), "fore_r": V(1.0), "hips^": V(0, -0.15), "thigh_l": V(0.7), "shin_l": V(-0.9)}], [1.12, {"torso": V(-0.4, -0.7), "head": V(0.2, 0.4), "arm_l": V(1.55, 0, 0.3), "fore_l": V(0.2), "arm_r": V(-0.5, 0, 0.5), "thigh_l": V(0.9), "shin_l": V(-0.5), "thigh_r": V(-0.6), "@pos": V(0, 0, -0.35)}, 1], [1.4, {"torso": V(-0.4, -0.7), "arm_l": V(1.5, 0, 0.3), "fore_l": V(0.25), "thigh_l": V(0.9), "shin_l": V(-0.5), "thigh_r": V(-0.6), "@pos": V(0, 0, -0.35)}], [2.0, {}]]
	c.charge = [[0.0, {}], [1.0, {"torso": V(-0.3, 0.5), "head": V(0.25, -0.3), "arm_l": V(1.45, 0, 0.4), "fore_l": V(0.9), "arm_r": V(-0.5, 0, 0.3), "fore_r": V(1.0), "thigh_r": V(-0.55), "shin_r": V(-0.5), "thigh_l": V(0.8), "shin_l": V(-1.1), "hips^": V(0, -0.2)}], [1.1, {"torso": V(-0.65, 0.4), "head": V(0.55, -0.3), "arm_l": V(1.6, 0, 0.4), "fore_l": V(0.75), "arm_r": V(-0.8, 0, 0.3), "@rot": V(-0.2)}, 1], [1.6, {"torso": V(-0.6, 0.4), "head": V(0.5, -0.3), "arm_l": V(1.6, 0, 0.4), "fore_l": V(0.75), "arm_r": V(-0.8, 0, 0.3), "@rot": V(-0.15)}], [2.0, {}]]
	c.thrust = [[0.0, {}], [1.0, {"torso": V(0.05, -1.0), "head": V(0, 0.8), "arm_r": V(0.6, 0, 0.6), "fore_r": V(1.7), "arm_l": V(1.4, 0, 0.1), "fore_l": V(0.3), "thigh_r": V(-0.6), "shin_r": V(-0.5), "thigh_l": V(0.7), "shin_l": V(-0.8), "hips^": V(0, -0.18)}], [1.1, {"torso": V(-0.45, 0.9), "head": V(0.3, -0.7), "arm_r": V(1.5, 0, -0.15), "fore_r": V(0.02), "arm_l": V(-0.6, 0, -0.5), "fore_l": V(0.5), "thigh_l": V(1.15), "shin_l": V(-1.0), "thigh_r": V(-0.85), "shin_r": V(-0.1), "hips^": V(0, -0.28)}, 1], [1.6, {"torso": V(-0.4, 0.9), "head": V(0.3, -0.7), "arm_r": V(1.45, 0, -0.15), "fore_r": V(0.05), "arm_l": V(-0.6, 0, -0.5), "thigh_l": V(1.1), "shin_l": V(-1.0), "thigh_r": V(-0.8), "hips^": V(0, -0.26)}], [2.0, {}]]
	c.cleave = [[0.0, {}], [1.0, {"torso": V(0.1, -1.25), "head": V(0, 0.9), "arm_r": V(1.5, 0, 1.4), "fore_r": V(0.5), "arm_l": V(1.3, 0, 0.7), "fore_l": V(0.9), "thigh_l": V(0.4), "thigh_r": V(-0.4), "hips^": V(0, -0.12), "@rot": V(0, -0.5)}], [1.2, {"torso": V(-0.2, 1.1), "head": V(0.1, -0.5), "arm_r": V(1.45, 0, -0.6), "fore_r": V(0.05), "arm_l": V(0.2, 0, -0.9), "@rot": V(0, 1.1), "hips^": V(0, -0.2), "thigh_l": V(0.6), "thigh_r": V(-0.5)}, 1], [1.6, {"torso": V(-0.2, 1.2), "arm_r": V(1.2, 0, -0.8), "fore_r": V(0.1), "arm_l": V(0.2, 0, -0.9), "@rot": V(0, 1.2), "hips^": V(0, -0.2)}], [2.0, {}]]
	c.tail = [[0.0, {}], [0.7, {"torso": V(-0.35, 0.8), "head": V(0.3, 0.5), "tail": V(0.15, 0.9), "tail2": V(0.05, 0.8), "arm_r": V(0.7, 0, 0.6), "arm_l": V(0.9, 0, -0.5), "thigh_l": V(0.9), "thigh_r": V(0.6), "shin_l": V(-1.3), "shin_r": V(-1.1), "hips^": V(0, -0.2), "@rot": V(0, 0.45)}], [1.0, {"torso": V(-0.4, 0.95), "head": V(0.3, 0.6), "tail": V(0.1, 1.05), "tail2": V(0.0, 1.0), "arm_r": V(0.7, 0, 0.7), "arm_l": V(0.9, 0, -0.6), "thigh_l": V(0.95), "thigh_r": V(0.65), "shin_l": V(-1.4), "shin_r": V(-1.2), "hips^": V(0, -0.24), "@rot": V(0, 0.55)}],
		[1.45, {"torso": V(-0.45, -0.5), "head": V(0.35, -0.6), "tail": V(0.28, -0.9), "tail2": V(0.1, -0.9), "arm_r": V(0.9, 0, 0.9), "arm_l": V(0.9, 0, -0.9), "thigh_l": V(0.7), "thigh_r": V(0.7), "shin_l": V(-1.1), "shin_r": V(-1.1), "hips^": V(0, -0.2), "@rot": V(0, -5.4)}, 1], [2.0, {"@rot": V(0, -TAU)}]]
	c.spew = [[0.0, {}], [0.8, {"torso": V(0.32), "head": V(0.5), "arm_r": V(0.2, 0, 0.8), "arm_l": V(0.2, 0, -0.8), "fore_r": V(1.2), "fore_l": V(1.2), "jaw": V(-0.25), "hips^": V(0, 0.03), "@sq": V(-0.05)}], [1.0, {"torso": V(0.4), "head": V(0.6), "arm_r": V(0.1, 0, 0.9), "arm_l": V(0.1, 0, -0.9), "fore_r": V(1.3), "fore_l": V(1.3), "jaw": V(-0.3), "@sq": V(-0.08)}], [1.1, {"torso": V(-0.75), "head": V(0.55), "arm_r": V(-0.5, 0, 0.5), "arm_l": V(-0.5, 0, -0.5), "fore_r": V(0.8), "fore_l": V(0.8), "jaw": V(-0.85), "hips^": V(0, -0.14), "thigh_l": V(0.8), "shin_l": V(-0.9)}, 1], [1.5, {"torso": V(-0.7), "head": V(0.5), "arm_r": V(-0.4, 0, 0.5), "arm_l": V(-0.4, 0, -0.5), "jaw": V(-0.7), "hips^": V(0, -0.12)}], [2.0, {}]]
	c.command = [[0.0, {}], [0.6, {"torso": V(0.25, 0.2), "head": V(0.4), "arm_r": V(3.0, 0, 0.2), "fore_r": V(0.05), "arm_l": V(0.4, 0, -0.5), "jaw": V(-0.7)}], [1.0, {"torso": V(0.3, 0.2), "head": V(0.5), "arm_r": V(3.1, 0, 0.2), "fore_r": V(0.05), "arm_l": V(0.4, 0, -0.5), "jaw": V(-0.8)}], [1.12, {"torso": V(-0.4, 0.4), "head": V(0.2), "arm_r": V(1.5, 0, -0.1), "fore_r": V(0.02), "jaw": V(-0.8)}, 1], [1.6, {"torso": V(-0.35, 0.4), "arm_r": V(1.5, 0, -0.1), "fore_r": V(0.02)}], [2.0, {}]]
	c.stagger = [[0.0, {}], [0.15, {"torso": V(0.6, 0.4), "head": V(0.7), "arm_r": V(1.2, 0, 1.2), "arm_l": V(0.8, 0, -1.2), "thigh_l": V(0.7), "shin_l": V(-0.4), "thigh_r": V(-0.4), "hips^": V(0, -0.1)}, 1], [1.4, {"torso": V(-0.35, -0.3), "head": V(-0.5, 0.4, 0.3), "arm_r": V(0.4, 0, 0.3), "arm_l": V(0.4, 0, -0.3), "thigh_l": V(0.4), "shin_l": V(-0.7), "thigh_r": V(0.3), "shin_r": V(-0.7), "hips^": V(0, -0.14)}], [2.0, {}]]
	c.die_b = [[0.0, {}], [0.16, {"torso": V(0.7, 0.3), "head": V(0.9), "arm_r": V(1.8, 0, 1.4), "arm_l": V(1.3, 0, -1.4), "fore_r": V(0.2), "fore_l": V(0.3), "thigh_l": V(1.2), "thigh_r": V(0.7), "shin_l": V(-0.5), "shin_r": V(-0.8), "@rot": V(0.5)}, 1], [0.42, {"torso": V(0.3, 0.2), "head": V(0.4), "arm_r": V(2.4, 0, 1.2), "arm_l": V(2.2, 0, -1.3), "thigh_l": V(0.7), "thigh_r": V(0.3), "shin_l": V(-0.6), "shin_r": V(-0.3), "@rot": V(1.5), "@pos": V(0, 0.12, 0.3)}], [0.6, {"torso": V(-0.2, 0.1), "head": V(-0.3, 0.5), "arm_r": V(2.0, 0, 1.6), "arm_l": V(1.6, 0, -1.6), "thigh_l": V(0.35, 0, -0.2), "thigh_r": V(0.05, 0, 0.3), "shin_l": V(-0.5), "shin_r": V(-0.1), "@rot": V(1.45), "@pos": V(0, 0.2, 0.3)}], [2.0, {"torso": V(0.0, 0.1), "head": V(0.0, 0.7), "arm_r": V(1.9, 0, 1.7), "arm_l": V(1.5, 0, -1.7), "thigh_l": V(0.2, 0, -0.25), "thigh_r": V(0.0, 0, 0.3), "shin_l": V(-0.3), "shin_r": V(0.0), "@rot": V(1.5), "@pos": V(0, 0.14, 0.3)}]]
	c.die_f = [[0.0, {}], [0.2, {"torso": V(-0.5, -0.3), "head": V(-0.6), "arm_r": V(0.5, 0, 0.3), "arm_l": V(0.9, 0, -0.2), "fore_r": V(1.2), "fore_l": V(1.2), "thigh_l": V(0.3), "thigh_r": V(-0.1), "shin_l": V(-1.6), "shin_r": V(-1.5), "hips^": V(0, -0.45)}, 1], [0.5, {"torso": V(-0.7, 0.1), "head": V(-0.4, 0.3), "arm_r": V(1.6, 0, 0.6), "arm_l": V(1.9, 0, -0.5), "fore_r": V(0.6), "fore_l": V(0.4), "thigh_l": V(0.1), "thigh_r": V(0.0), "shin_l": V(-1.5), "shin_r": V(-1.4), "hips^": V(0, -0.5), "@rot": V(-0.5)}], [0.75, {"torso": V(-0.1, 0.1), "head": V(0.3, 0.8), "arm_r": V(2.5, 0, 0.7), "arm_l": V(2.8, 0, -0.5), "fore_r": V(0.5), "fore_l": V(0.3), "thigh_l": V(0.0), "thigh_r": V(-0.1), "shin_l": V(-0.4), "shin_r": V(-0.2), "@rot": V(-1.5), "@pos": V(0, 0.2, -0.5)}], [2.0, {"torso": V(-0.05, 0.1), "head": V(0.3, 0.9), "arm_r": V(2.5, 0, 0.8), "arm_l": V(2.8, 0, -0.6), "fore_r": V(0.4), "fore_l": V(0.3), "thigh_l": V(0.0), "thigh_r": V(-0.05), "shin_l": V(-0.1), "shin_r": V(-0.1), "@rot": V(-1.52), "@pos": V(0, 0.15, -0.5)}]]
	# летучие колдуны
	c.hurl = [[0.0, {}], [0.8, {"torso": V(0.35, -0.5), "head": V(0.1, 0.4), "arm_r": V(2.7, 0, 0.6), "fore_r": V(0.9), "arm_l": V(1.2, 0, -0.5), "fore_l": V(0.3), "jaw": V(-0.5), "@sq": V(-0.05)}], [1.0, {"torso": V(0.42, -0.6), "head": V(0.1, 0.5), "arm_r": V(2.9, 0, 0.6), "fore_r": V(1.1), "arm_l": V(1.3, 0, -0.5), "fore_l": V(0.2), "jaw": V(-0.5)}], [1.12, {"torso": V(-0.5, 0.55), "head": V(0.3, -0.4), "arm_r": V(1.1, 0, -0.25), "fore_r": V(0.02), "arm_l": V(-0.2, 0, -0.8), "jaw": V(-0.9), "skirt": V(-0.4), "skirt2": V(-0.6)}, 1], [1.5, {"torso": V(-0.4, 0.45), "arm_r": V(0.9, 0, -0.2), "fore_r": V(0.1), "arm_l": V(0.0, 0, -0.7), "skirt": V(-0.2)}], [2.0, {}]]
	c.chant = [[0.0, {}], [0.4, {"torso": V(-0.3), "head": V(-0.3), "arm_r": V(0.6, 0, -0.3), "arm_l": V(0.6, 0, 0.3), "fore_r": V(1.5), "fore_l": V(1.5), "@sq": V(0.08)}], [0.85, {"torso": V(0.35), "head": V(0.55), "arm_r": V(2.6, 0, 0.8), "arm_l": V(2.6, 0, -0.8), "fore_r": V(0.4), "fore_l": V(0.4), "jaw": V(-0.8), "@pos": V(0, 0.25, 0), "@sq": V(-0.08)}, 1], [1.5, {"torso": V(0.4), "head": V(0.6), "arm_r": V(2.8, 0, 0.7), "arm_l": V(2.8, 0, -0.7), "fore_r": V(0.3), "fore_l": V(0.3), "jaw": V(-0.9), "@pos": V(0, 0.3, 0), "@sq": V(-0.08)}], [2.0, {}]]
	c.fan = [[0.0, {}], [1.0, {"torso": V(0.2, 0.0), "arm_r": V(1.2, 0, -0.9), "arm_l": V(1.2, 0, 0.9), "fore_r": V(1.3), "fore_l": V(1.3), "head": V(-0.2), "@sq": V(0.07)}], [1.1, {"torso": V(-0.35), "arm_r": V(1.5, 0, 1.2), "arm_l": V(1.5, 0, -1.2), "fore_r": V(0.05), "fore_l": V(0.05), "head": V(0.3), "jaw": V(-0.9), "skirt": V(-0.45), "skirt2": V(-0.6), "@sq": V(-0.1)}, 1], [1.5, {"torso": V(-0.25), "arm_r": V(1.4, 0, 1.3), "arm_l": V(1.4, 0, -1.3), "jaw": V(-0.5)}], [2.0, {}]]
	c.die_s = [[0.0, {}], [0.2, {"torso": V(0.7, 0.5), "head": V(0.9), "arm_r": V(2.0, 0, 1.3), "arm_l": V(2.3, 0, -1.3), "jaw": V(-1.0), "@sq": V(-0.15)}, 1], [1.0, {"torso": V(-0.9, 1.5), "head": V(-0.6), "arm_r": V(0.4, 0, 0.2), "arm_l": V(0.4, 0, -0.2), "skirt": V(0.5), "skirt2": V(0.8), "@pos": V(0, -0.7, 0), "@rot": V(0, 2.4), "@sq": V(0.25)}], [2.0, {"torso": V(-1.2, 2.0), "head": V(-0.8), "@pos": V(0, -1.0, 0), "@rot": V(0, 3.2), "@sq": V(0.4)}]]
	# громилы
	c.slam = [[0.0, {}], [0.6, {"torso": V(0.4), "arm_r": V(2.6, 0, 0.3), "arm_l": V(2.6, 0, -0.3), "fore_r": V(0.6), "fore_l": V(0.6), "jaw": V(-0.6), "hips^": V(0, 0.05), "@rot": V(0.12)}], [1.0, {"torso": V(0.55), "arm_r": V(3.0, 0, 0.2), "arm_l": V(3.0, 0, -0.2), "fore_r": V(0.8), "fore_l": V(0.8), "jaw": V(-0.9), "hips^": V(0, 0.12), "@rot": V(0.18), "@sq": V(-0.08)}], [1.1, {"torso": V(-0.95), "arm_r": V(0.9, 0, -0.1), "arm_l": V(0.9, 0, 0.1), "fore_r": V(0.05), "fore_l": V(0.05), "jaw": V(-0.2), "hips^": V(0, -0.2), "@rot": V(-0.15), "@sq": V(0.12)}, 1], [1.55, {"torso": V(-0.95), "arm_r": V(0.8, 0, -0.1), "arm_l": V(0.8, 0, 0.1), "fore_r": V(0.1), "fore_l": V(0.1), "hips^": V(0, -0.18), "@rot": V(-0.12)}], [2.0, {}]]
	c.root_call = [[0.0, {}], [0.5, {"torso": V(-0.85), "arm_r": V(0.75, 0, -0.15), "arm_l": V(0.75, 0, 0.15), "fore_r": V(0.05), "fore_l": V(0.05), "hips^": V(0, -0.2), "jaw": V(-0.7), "@sq": V(0.08)}, 1], [1.0, {"torso": V(-0.9, 0.12), "arm_r": V(0.7, 0, -0.2), "arm_l": V(0.8, 0, 0.1), "hips^": V(0, -0.24), "jaw": V(-0.9), "@sq": V(0.1)}], [1.7, {"torso": V(-0.9, -0.12), "arm_r": V(0.8, 0, -0.1), "arm_l": V(0.7, 0, 0.2), "hips^": V(0, -0.24), "jaw": V(-0.9), "@sq": V(0.1)}], [2.0, {}]]
	c.toss = [[0.0, {}], [0.45, {"torso": V(-0.9, -0.3), "arm_r": V(0.7, 0, 0.0), "fore_r": V(0.1), "arm_l": V(0.5, 0, -0.2), "hips^": V(0, -0.15)}], [1.0, {"torso": V(0.4, -0.7), "arm_r": V(2.9, 0, 0.5), "fore_r": V(0.7), "arm_l": V(1.3, 0, -0.2), "jaw": V(-0.6), "@rot": V(0.1)}], [1.12, {"torso": V(-0.6, 0.6), "arm_r": V(1.0, 0, -0.4), "fore_r": V(0.05), "arm_l": V(-0.3, 0, -0.5), "jaw": V(-0.9), "@rot": V(-0.12)}, 1], [2.0, {}]]
	c.backhand = [[0.0, {}], [1.0, {"torso": V(-0.1, 1.0), "arm_r": V(1.3, 0, -0.9), "fore_r": V(0.8), "arm_l": V(0.2, 0, -0.5)}], [1.13, {"torso": V(-0.2, -1.0), "arm_r": V(1.4, 0, 1.3), "fore_r": V(0.05), "arm_l": V(0.9, 0, -0.3), "jaw": V(-0.6)}, 1], [1.5, {"torso": V(-0.2, -1.1), "arm_r": V(1.2, 0, 1.4), "fore_r": V(0.1)}], [2.0, {}]]
	c.die_t = [[0.0, {}], [0.25, {"torso": V(0.4, 0.4), "arm_r": V(2.4, 0, 0.9), "arm_l": V(1.8, 0, -0.9), "jaw": V(-1.0), "@rot": V(0.15, 0, 0.1)}, 1], [0.7, {"torso": V(-0.5), "arm_r": V(1.0, 0, 0.6), "arm_l": V(0.8, 0, -0.6), "hips^": V(0, -0.35), "@rot": V(-0.7)}], [0.95, {"torso": V(-0.3, 0.1), "arm_r": V(2.2, 0, 0.9), "arm_l": V(2.0, 0, -0.9), "@rot": V(-1.45), "@pos": V(0, 0.3, -0.5)}, 1], [2.0, {"torso": V(-0.3, 0.1), "arm_r": V(2.2, 0, 1.0), "arm_l": V(2.0, 0, -1.0), "@rot": V(-1.5), "@pos": V(0, 0.2, -0.5)}]]
	# мелочь
	c.bite = [[0.0, {}], [0.8, {"torso": V(0.35), "arm_r": V(2.3, 0, 0.8), "arm_l": V(2.3, 0, -0.8), "jaw": V(-1.1), "thigh_l": V(0.5), "thigh_r": V(0.5), "@sq": V(0.22)}], [1.0, {"torso": V(0.4), "arm_r": V(2.5, 0, 0.8), "arm_l": V(2.5, 0, -0.8), "jaw": V(-1.25), "@sq": V(0.28)}], [1.25, {"torso": V(-0.6), "arm_r": V(1.4, 0, 0.2), "arm_l": V(1.4, 0, -0.2), "jaw": V(-1.2), "thigh_l": V(-0.7), "thigh_r": V(-0.7), "@rot": V(-0.35), "@sq": V(-0.18)}, 1], [1.5, {"torso": V(-0.4), "jaw": V(0.0), "arm_r": V(0.9), "arm_l": V(0.9), "@sq": V(0.15)}, 1], [2.0, {}]]
	c.fuse = [[0.0, {}], [0.3, {"torso": V(0.2), "arm_r": V(2.6, 0, 0.5), "arm_l": V(2.6, 0, -0.5), "jaw": V(-0.6), "@sq": V(0.18)}], [0.5, {"torso": V(-0.1, 0.4), "arm_r": V(2.2, 0, 0.9), "arm_l": V(2.8, 0, -0.5), "@sq": V(-0.14)}], [0.7, {"torso": V(0.1, -0.4), "arm_r": V(2.8, 0, 0.5), "arm_l": V(2.2, 0, -0.9), "@sq": V(0.2)}], [0.88, {"torso": V(0.0, 0.5), "arm_r": V(2.4, 0, 0.9), "arm_l": V(2.8, 0, -0.6), "@sq": V(-0.24)}], [1.0, {"torso": V(0.2), "arm_r": V(2.9, 0, 0.7), "arm_l": V(2.9, 0, -0.7), "jaw": V(-1.2), "@sq": V(-0.32)}], [2.0, {}]]
	c.steal = [[0.0, {}], [0.8, {"torso": V(0.3), "arm_r": V(1.8, 0, 0.9), "arm_l": V(1.8, 0, -0.9), "@sq": V(0.15)}], [1.15, {"torso": V(-0.7), "arm_r": V(1.5, 0, -0.5), "arm_l": V(1.5, 0, 0.5), "@sq": V(-0.12)}, 1], [2.0, {}]]
	c.die_p = [[0.0, {}], [0.3, {"torso": V(0.5, 0.5), "arm_r": V(2.6, 0, 1.0), "arm_l": V(2.6, 0, -1.0), "thigh_l": V(0.9), "thigh_r": V(-0.6), "jaw": V(-1.1), "@rot": V(1.4, 0.8), "@sq": V(-0.15)}, 1], [0.7, {"arm_r": V(2.2, 0, 1.4), "arm_l": V(2.2, 0, -1.4), "thigh_l": V(0.2), "thigh_r": V(0.4), "@rot": V(3.0, 1.4), "@pos": V(0, 0.4, 0), "@sq": V(0.2)}], [2.0, {"arm_r": V(1.6, 0, 1.5), "arm_l": V(1.6, 0, -1.5), "@rot": V(3.1, 1.6), "@pos": V(0, 0.35, 0), "@sq": V(0.3)}]]
	# крылатые
	c.spit = [[0.0, {}], [0.8, {"torso": V(0.5), "head": V(0.5), "arm_r": V(1.9, 0, 0.6), "arm_l": V(1.9, 0, -0.6), "tail": V(0.4), "jaw": V(-0.3), "@pos": V(0, 0.18, 0.15), "@sq": V(0.1)}], [1.0, {"torso": V(0.6), "head": V(0.6), "arm_r": V(2.1, 0, 0.6), "arm_l": V(2.1, 0, -0.6), "tail": V(0.5), "jaw": V(-0.4), "@pos": V(0, 0.22, 0.2), "@sq": V(0.14)}], [1.12, {"torso": V(-0.75), "head": V(0.1), "arm_r": V(-0.3, 0, 0.7), "arm_l": V(-0.3, 0, -0.7), "tail": V(-1.0), "jaw": V(-1.1), "@pos": V(0, -0.05, -0.3), "@sq": V(-0.12)}, 1], [2.0, {}]]
	c.dive = [[0.0, {}], [0.8, {"torso": V(0.6), "head": V(-0.3), "arm_r": V(2.5, 0, 0.9), "arm_l": V(2.5, 0, -0.9), "tail": V(0.6), "@pos": V(0, 0.5, 0.2)}], [1.0, {"torso": V(0.6), "head": V(-0.3), "@pos": V(0, 0.55, 0.25)}], [1.1, {"torso": V(-1.1), "head": V(0.8), "arm_r": V(2.9, 0, 0.3), "arm_l": V(2.9, 0, -0.3), "tail": V(-0.9), "jaw": V(-1.0), "@rot": V(-0.4)}, 1], [1.6, {"torso": V(-1.0), "head": V(0.7), "arm_r": V(2.7, 0, 0.3), "arm_l": V(2.7, 0, -0.3), "@rot": V(-0.3)}], [2.0, {}]]
	c.die_w = [[0.0, {}], [0.5, {"torso": V(0.8, 1.0), "arm_r": V(2.0, 0, 1.2), "arm_l": V(2.0, 0, -1.2), "head": V(0.8), "tail": V(0.8), "@rot": V(1.0, 3.0, 1.0)}], [2.0, {"torso": V(0.2, 0.5), "@rot": V(1.6, 7.0, 1.6)}]]
	CLIPS = c
