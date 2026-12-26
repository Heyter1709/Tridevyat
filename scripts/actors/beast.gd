class_name Beast
extends RefCounted
## Оживляет спутника: сам узнаёт по суставам, лапы у него, крылья или плавники, и шагает, сидит, машет хвостом, шевелит ушами.
var j := {}
var rest := {}
var root: Node3D
var kind := "stand"            ## quad, biped, bird, wing, jelly, seal
var hop := false               ## зайцы, белки и лягушки скачут
var h := 1.0                   ## рост модели до ужимания: шаг меряется от него
var t := randf() * 20.0
var ph := 0.0
var amp := 0.0
var run := 0.0
var sit := 0.0
var joy := 0.0                 ## радость: подпрыгивает и виляет
var look := Vector2.ZERO       ## куда глядеть относительно тела: вбок и вверх
var _lk := Vector2.ZERO
var _tw := [0.0, 0.0]
var _twt := 1.0
var _fold := 0.0
const HOPS := ["pet_matr", "pet_tykva", "pet_lyagushka"]

func setup(n: Node3D, model: String, height: float) -> void:
	root = n; h = height; hop = model in HOPS; _walk(n)
	kind = "quad" if j.has("leg_fl") else ("seal" if j.has("fin_l") else ("jelly" if j.has("ten_0") else ("bird" if j.has("wing_l") and (j.has("thigh_l") or j.has("leg_l")) else ("wing" if j.has("wing_l") else ("biped" if j.has("thigh_l") else "stand")))))
func _walk(n: Node) -> void:
	for c in n.get_children():
		if c is Node3D: j[String(c.name)] = c; rest[String(c.name)] = (c as Node3D).position
		_walk(c)
func r(n: String, x: float, y: float = 0.0, z: float = 0.0) -> void:
	var o: Node3D = j.get(n); if o: o.rotation = Vector3(x, y, z)
func p(n: String, v: Vector3) -> void:
	var o: Node3D = j.get(n); if o: o.position = rest[n] + v

## sp: скорость в ростах за секунду, air: летит ли, rest_t: сколько уже стоит на месте.
func tick(dt: float, sp: float, air: bool, still: float = 0.0) -> void:
	t += dt; amp = lerpf(amp, clampf(sp / 1.6, 0.0, 1.0), 1.0 - exp(-dt * 9.0)); run = lerpf(run, smoothstep(3.6, 7.5, sp), 1.0 - exp(-dt * 6.0)); joy = maxf(joy - dt, 0.0)
	ph += dt * minf(sp * lerpf(3.6, 2.3, run) + 0.001, 21.0); sit = lerpf(sit, 1.0 if still > 2.4 and joy <= 0.0 and not air else 0.0, 1.0 - exp(-dt * 4.0)); _lk = _lk.lerp(look, 1.0 - exp(-dt * 5.0))
	_twt -= dt
	if _twt <= 0.0: _twt = randf_range(0.8, 3.6); _tw[randi() % 2] = 1.0
	for i in 2: _tw[i] = maxf(float(_tw[i]) - dt * 4.0, 0.0)
	match kind:
		"quad": _quad()
		"biped": _two()
		"bird": _bird(air)
		"wing": _wing()
		"jelly": _jelly()
		"seal": _seal()
	var br := sin(t * 2.4) * 0.012 * (1.0 - amp); if j.has("torso"): (j.torso as Node3D).scale = Vector3(1.0 + br, 1.0 + br, 1.0 + br)

func _head(px: float, bob: float = 0.0) -> void:
	r("head", px + clampf(_lk.y, -0.5, 0.6) + bob, clampf(_lk.x, -1.1, 1.1), sin(t * 0.7) * 0.07 * (1.0 - amp)); r("jaw", -0.12 - 0.1 * absf(sin(t * 6.0)) * run)
func _ears(back: float) -> void:
	for i in 2: var k: String = ["ear_l", "ear_r"][i]; var s := -1.0 if i == 0 else 1.0; r(k, back * 0.7 + sin(float(_tw[i]) * PI * 3.0) * 0.22 * float(_tw[i]), 0.0, -s * back * 0.15)
func _tail(up: float, fast: float) -> void:
	var w := sin(t * (4.0 + 9.0 * fast)) * (0.22 + 0.4 * fast); r("tail", up, w, 0.0); r("tail2", up * 0.5, sin(t * (4.0 + 9.0 * fast) - 0.9) * 0.25, 0.0)
	for i in 6: r("tail_%d" % i, -0.06 + 0.05 * sin(t * 1.7 - i * 0.6), 0.14 * sin(t * 2.3 - i * 0.7), 0.0)

func _quad() -> void:
	var a := amp; var g := 1.0 if hop else run; var bob := 0.0; var up := joy > 0.0
	for q: Array in [["fl", 0.0, 0.0], ["br", 0.0, PI], ["fr", PI, 0.35], ["bl", PI, PI + 0.35]]: # рысь: лапы крест-накрест; вскачь: передние и задние парами
		var o := lerpf(float(q[1]), float(q[2]), g); var x := sin(ph + o); var lift := maxf(cos(ph + o), 0.0); var back: bool = String(q[0])[0] == "b"; var sw := x * lerpf(0.62, 0.95, g) * a
		if back: r("leg_" + q[0], sw + sit * 1.15 + lift * 0.25 * a, 0.0, 0.0); r("shin_" + q[0], -lift * 1.05 * a - sit * 1.5 + (0.0 if a > 0.1 else 0.0))
		else: r("leg_" + q[0], sw - sit * 0.5 + (0.75 * absf(sin(t * 9.0)) if up and a < 0.2 else 0.0)); r("shin_" + q[0], -lift * 1.15 * a)
	bob = absf(sin(ph)) * 0.03 * (1.0 - g) + maxf(sin(ph + 0.6), 0.0) * (0.3 if hop else 0.17) * g; if up and a < 0.2: bob += absf(sin(t * 7.0)) * 0.12
	p("torso", Vector3(0, (bob * a if not up else bob) - sit * h * 0.085, sit * h * 0.05)); r("torso", sit * 0.5 + sin(ph + 1.9) * 0.24 * g * a, 0.0, sin(ph) * 0.045 * (1.0 - g) * a)
	_head(-sit * 0.45 - sin(ph + 1.9) * 0.18 * g * a, sin(ph * 2.0) * 0.04 * a); _ears(run * a); _tail(-0.25 * run * a + sit * -0.2, 1.0 if up else 0.18 + 0.2 * a)

func _two() -> void:
	var a := amp
	for i in 2:
		var k: String = ["l", "r"][i]; var o := PI * i; var x := sin(ph + o); var lift := maxf(cos(ph + o), 0.0)
		r("thigh_" + k, x * lerpf(0.6, 0.95, run) * a + lift * 0.2 * a); r("shin_" + k, -lift * 0.9 * a); r("foot_" + k, lift * 0.3 * a)
		r("arm_" + k, -x * 0.7 * a + (2.5 + 0.4 * sin(t * 11.0) if joy > 0.0 else 0.08 * sin(t * 1.8 + i)), 0.0, (0.25 if i else -0.25) * (0.3 + a))
	var b := absf(sin(ph)) * 0.055 * a + (absf(sin(t * 7.0)) * 0.12 if joy > 0.0 else 0.0); p("torso", Vector3(0, b * h, 0)); p("hips", Vector3(0, b * h * 0.5, 0)); r("torso", -0.1 * run * a, sin(ph) * 0.1 * a, sin(ph) * 0.07 * a + sin(t * 1.3) * 0.03 * (1.0 - a)); _head(0.05 * a, sin(ph * 2.0) * 0.03 * a)

func _flap(f: float, w2: float) -> void:
	r("wing_l", 0.0, 0.0, -f); r("wing_r", 0.0, 0.0, f)
	for k: String in ["wing2_", "tip_", "wtip_"]: r(k + "l", 0.0, 0.0, -w2); r(k + "r", 0.0, 0.0, w2)
func _bird(air: bool) -> void:
	var a := amp
	if air:
		var fq := lerpf(7.0, 12.0, run) if not j.has("wtip_l") else 6.5; _flap(0.18 + sin(t * fq) * 0.62, sin(t * fq - 0.9) * 0.45); p("torso", Vector3(0, -cos(t * fq) * 0.02 * h, 0)); r("torso", -0.12 - 0.3 * run)
		for k: String in ["l", "r"]: r("thigh_" + k, -0.55 + 0.12 * sin(t * 2.0)); r("shin_" + k, -0.5); r("leg_" + k, -0.6 + 0.1 * sin(t * 2.2)); r("foot_" + k, -0.4)
		for c: String in ["a", "b", "c"]: for i in 5: r("neck_%s%d" % [c, i], 0.07 * sin(t * 1.6 + i * 0.5 + c.unicode_at(0)), 0.09 * sin(t * 1.1 - i * 0.4 + c.unicode_at(0) * 2.0))
		r("neck", 0.06 * sin(t * 1.8)); for c: String in ["_a", "_b", "_c"]: r("jaw" + c, -0.12 - 0.12 * sin(t * 1.4 + c.unicode_at(1) * 2.0))
		_tail(-0.1, 0.12); _head(0.2 * run)
	else: # петушок шагает, крылья сложены, на бегу хлопает
		_fold = lerpf(_fold, 0.0 if run > 0.4 or joy > 0.0 else 1.0, 0.12); var f := (1.0 - _fold) * (0.4 + 0.7 * sin(t * 19.0))
		r("wing_l", 0.0, 1.3 * _fold, 0.95 * _fold * 0.25 - f); r("wing_r", 0.0, -1.3 * _fold, -0.95 * _fold * 0.25 + f); r("wing2_l", 0.0, 0.25 * _fold, -f * 0.6); r("wing2_r", 0.0, -0.25 * _fold, f * 0.6)
		for i in 2: var k: String = ["l", "r"][i]; var o := PI * i; var lift := maxf(cos(ph + o), 0.0); r("thigh_" + k, sin(ph + o) * 0.75 * a + lift * 0.35 * a); r("shin_" + k, -lift * 1.0 * a)
		p("torso", Vector3(0, absf(sin(ph)) * 0.03 * a, 0)); r("torso", -0.16 * run, 0.0, sin(ph) * 0.05 * a); p("head", Vector3(0, 0, -0.05 * sin(ph * 2.0) * a)); r("tail", 0.12 * sin(t * 2.0) + 0.1 * run, 0.1 * sin(t * 1.3)); _head(0.12 * run)
		if sit > 0.3 and fmod(t, 7.0) < 1.4: r("head", -0.9 * sin(fmod(t, 7.0) / 1.4 * PI) - 0.25 * absf(sin(t * 12.0)), 0.0) # поклёвывает землю
func _wing() -> void:
	var bug: bool = not j.has("wing2_l"); var fq := 46.0 if bug else lerpf(7.5, 13.0, run); _flap(0.35 + sin(t * fq) * 0.55 if bug else 0.12 + sin(t * fq) * 0.68, sin(t * fq - 0.9) * 0.5); r("torso", -0.1 - 0.4 * run + (0.25 if not bug and run < 0.2 else 0.0), 0.0, sin(t * 1.7) * 0.06); p("torso", Vector3(0, (-cos(t * fq) * 0.018 if not bug else 0.0) * h, 0)); r("tail", 0.1 * sin(t * 2.1) + (-0.25 if bug else 0.0), 0.12 * sin(t * 1.5)); _head(0.1 + 0.3 * run)
	if fmod(t, 9.0) < 1.6 and not bug: r("head", 0.1, sin(fmod(t, 9.0) / 1.6 * PI) * 2.2) # сова крутит головой
func _jelly() -> void:
	var u := pow(0.5 + 0.5 * sin(t * (2.6 + 3.0 * run)), 2.0); var o: Node3D = j.head; o.scale = Vector3(1.0 + 0.1 * u, 1.0 - 0.14 * u, 1.0 + 0.1 * u); r("torso", -0.45 * run); r("head", 0.0, _lk.x * 0.7)
	for i in 8: r("ten_%d" % i, 0.18 * sin(t * 2.6 - 1.0 + i) + 0.7 * run, 0.0, 0.18 * cos(t * 2.1 + i * 1.7))
func _seal() -> void: # ползёт волной: грудь, живот, хвост
	var x := sin(ph); var a := amp; p("torso", Vector3(0, maxf(x, 0.0) * 0.09 * a * h, 0)); r("torso", (0.2 * sin(ph + 0.9)) * a + sit * 0.1); r("tail", -0.35 * sin(ph - 0.4) * a - 0.1, 0.1 * sin(t * 1.5)); r("tail2", -0.4 * sin(ph - 1.2) * a + 0.2 * sin(t * 2.0) * (1.0 - a), 0.16 * sin(t * 1.5 - 0.8)); _head(-0.15 * sin(ph + 0.9) * a + 0.05)
	for i in 2: var k: String = ["l", "r"][i]; var s := -1.0 if i == 0 else 1.0; r("fin_" + k, 0.0, s * (0.5 * sin(ph + 0.6) * a), s * (0.1 + 0.35 * maxf(sin(ph + 1.4), 0.0) * a + (0.6 * absf(sin(t * 10.0)) if joy > 0.0 else 0.0)))
