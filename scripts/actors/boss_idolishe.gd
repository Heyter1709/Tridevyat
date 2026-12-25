class_name BossIdolishe
extends Boss
## Идолище Поганое: в брюхе печь за решёткой. Открыл её — жжёт, но и сам беззащитен. Зовёт идолов, глотает, таранит.
var _act := ""
var _at := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _dur := 1.0
var _ph := 0.0
var _slam := 0.0
var _side := 0
var _open := 0.0               ## печь открыта
var _stomp := 0.0
var _clap := 0.0
var _maw := 0.0
var _idols: Array = []
const C := Color("ff7a2a")
func build() -> void:
	super.build(); part("torso", Vector3(0, 0.6, 0), 1.5, 0.9); part("head", Vector3(0, 0.95, 0), 1.05, 1.5, true); part("gate", Vector3(0, 0, 0.1), 0.75, 0.5); part("hips", Vector3(0, 0, 0), 1.1, 0.8); part("fore_l", Vector3(0, -0.5, 0), 0.5, 0.6); part("fore_r", Vector3(0, -0.5, 0), 0.5, 0.6); part("shin_l", Vector3(0, -0.4, 0), 0.45, 0.6); part("shin_r", Vector3(0, -0.4, 0), 0.45, 0.6)
func part_mul(p: int) -> float: return (2.4 if _open > 0.0 else 0.3) if p == 12 else super.part_mul(p)
func think(dt: float) -> void:
	_at += dt
	if _act == "charge":
		var u := clampf(_at / _dur, 0.0, 1.0); global_position = at_ground(_from.lerp(_to, u)); speed_now = 16.0; if u >= 1.0: _act = ""
		return
	if atk != "": vel *= exp(-dt * 6.0); speed_now = vel.length(); if _open <= 0.0 and _slam <= 0.0: _face(tpos() - global_position, dt, 1.8)
	if atk != "": return
	var l := walk_to(tpos(), float(def.speed) * (1.0 if phase == 1 else 1.35), dt, 5.5); cd -= dt
	if cd <= 0.0: choose((["fists", "fists", "stomp", "clap"] if l < 9.0 else ["cauldron", "charge", "coals", "stomp"]) + ["furnace", "idols"] + (["swallow", "charge", "furnace"] if phase > 1 else []) + (["feast", "feast", "idols"] if phase > 2 else []))
func belly() -> Vector3: return (j.gate as Node3D).global_position
func play(k: String, a: Array) -> void:
	var tp: Vector3 = a[0]; var who := int(a[1]); var d := dmg(); var g := RandomNumberGenerator.new(); g.seed = int(a[2])
	match k:
		"fists": # левый, правый, оба: последний пускает волну
			var n := 2 + phase; busy(0.8 + n * 0.68)
			for i in n: seq(i * 0.68, func() -> void: var both := i == n - 1; _side = 0 if both else (-1 if i % 2 else 1); _slam = 1.0; var p := at_ground(global_position + (hero_at(who) - global_position).limit_length(7.0)); var r := 5.2 if both else 3.4; Vfx.warn(p, r, 0.66 if not both else 0.85); seq(0.66 if not both else 0.85, func() -> void: rock(p, C, r * 0.45); Sfx.at("slam", p, 6.0, 0.75); Game.shake_at(p, 0.6, 32.0); w.foe_blast(p, r, d * (1.2 if both else 0.95), {"tall": 2.4, "push": 9.0}); if both: w.wave(p, 28.0, 12.5, d * 0.6, C)))
		"stomp":
			var n := 1 + phase; busy(0.9 + n * 0.8); for i in n: seq(i * 0.8, func() -> void: _stomp = 1.0; _side = -1 if i % 2 else 1; var c := at_ground(global_position + fwd() * 1.0); Vfx.warn(c, 5.0, 0.6); seq(0.6, func() -> void: rock(c, C, 2.0); Sfx.at("slam", c, 6.0, 0.6); Game.shake_at(c, 0.7, 44.0); w.foe_blast(c, 5.0, d, {"tall": 2.0, "push": 8.0}); w.wave(c, 30.0, 13.0, d * 0.55, C); if phase > 1: for z in 5: pound(at_ground(lead(who, 0.4) + Vector3(g.randf_range(-7, 7), 0, g.randf_range(-7, 7))), 2.2, 0.9, d * 0.7, "chip", Color("8a6a50"), {"sky": 1})))
		"clap": # хлопок: рядом безопасно, вдали нет, потом наоборот
			busy(2.7); var c := at_ground(global_position); _clap = 1.0; donut(c, 7.0, 32.0, 0.95, d, C); seq(1.15, func() -> void: _clap = 1.0; Vfx.warn(c, 8.5, 0.9); seq(0.9, func() -> void: rock(c, C, 2.6); w.foe_blast(c, 8.5, d * 1.1, {"push": 12.0, "tall": 3.0}); Sfx.at("slam", c, 7.0, 0.6); Game.shake_at(c, 0.7, 40.0)))
		"furnace": # брюхо нараспашку: огонь метёт из стороны в сторону
			var c := at_ground(global_position); var q := tp - c; var b := atan2(-q.x, -q.z); var sg := 1.0 if g.randf() < 0.5 else -1.0; var n := 8 + 3 * phase; busy(1.3 + n * 0.24 + 1.1); _open = 1.1 + n * 0.24 + 1.1; if Net.is_host(): yaw = b
			Game.ui.hud.word(belly() + Vector3(0, 3, 0), "Печь открыта: бейте в брюхо!", Color("ffd98a")); Sfx.at("inhale", c, 6.0, 0.5)
			for i in n: seq(0.35 + i * 0.24, func() -> void:
				var an := b + sg * lerpf(-0.95, 0.95, float(i) / (n - 1)) * (1.0 if phase < 3 or i < n / 2 else -1.0); if Net.is_host(): yaw = lerp_angle(yaw, an, 0.5)
				cone(c, an, 0.24, 24.0, 0.72, d * 0.75, C, {"burn": 1.0, "once": 58, "fx": "fire"})
				if i % 3 == 0: Sfx.at("breath", belly(), 3.0, 0.7)
				if i % 3 == 1: w.add_zone("foe_fire", at_ground(c + Vector3(-sin(an), 0, -cos(an)) * g.randf_range(7, 20)), 2.4, 4.0, 0, d * 0.25, 0))
		"coals":
			var n := 8 + 4 * phase; busy(1.2 + n * 0.16); _open = 0.8 + n * 0.16; for i in n: seq(0.3 + i * 0.16, func() -> void: var p := at_ground(lead(who, 0.6) if i % 3 == 0 else tp + Vector3(g.randf_range(-12, 12), 0, g.randf_range(-12, 12))); pound(p, 2.5, 1.1, d * 0.8, "fire", C, {"zone": "foe_fire", "stay": 3.5, "burn": 1.0, "snd": "boom"}); w.foe_shot(belly(), (p - belly()) / 1.1 + Vector3(0, 9.0, 0), 0.0, C, 1.1, {"life": 1.1, "grav": 16.4, "ghost": 1, "trail": "fire"}))
		"cauldron": # кидает котёл: взрыв и осколки кругом
			var n := phase; busy(1.4 + n * 0.7); for r in n: seq(r * 0.7, func() -> void:
				_slam = 1.0; _side = 0; var p := at_ground(hero_at(who)); Vfx.warn(p, 4.6, 1.15); w.foe_shot(center() + Vector3(0, 2, 0), (p - center() - Vector3(0, 2, 0)) / 1.15 + Vector3(0, 10.0, 0), 0.0, C, 2.0, {"life": 1.15, "grav": 17.4, "ghost": 1, "trail": "fire"})
				seq(1.15, func() -> void: Vfx.explosion(p + Vector3(0, 0.6, 0), 4.8, C); Sfx.at("boom", p, 6.0, 0.7); Game.shake_at(p, 0.7, 40.0); w.foe_blast(p, 4.6, d * 1.15, {"burn": 1.0, "push": 10.0}); w.add_zone("foe_fire", p, 3.4, 5.0, 0, d * 0.25, 0); for i in 8: var an := i * TAU / 8.0 + r * 0.39; w.foe_shot(p + Vector3(0, 0.9, 0), Vector3(cos(an), 0, sin(an)) * 13.0, d * 0.45, C, 0.7, {"life": 2.2, "burn": 1.0})))
		"charge": # таран: каждый следующий быстрее
			var n := 1 + phase; busy(0.8 + n * 1.35); for i in n: seq(i * 1.35, func() -> void:
				var s := at_ground(global_position); var q := lead(who, 0.35) - s; q.y = 0; var e := at_ground(s + q.normalized() * minf(q.length() + 9.0, 38.0)); var wt := 0.95 - 0.1 * i; Vfx.warn_line(s, q, s.distance_to(e), 5.4, wt); Sfx.at("roar", center(), 3.0, 1.1); if Net.is_host(): yaw = atan2(-q.x, -q.z)
				seq(wt, func() -> void: _from = s; _to = e; _at = 0.0; _dur = 0.4; if Net.is_host(): _act = "charge")
				seq(wt + 0.42, func() -> void: rock(e, C, 1.8); Sfx.at("slam", e, 5.0, 0.8); if phase > 1: w.wave(e, 20.0, 13.0, d * 0.5, C))
				for r in 8: seq(wt + r * 0.05, func() -> void: var p := at_ground(s.lerp(e, r / 7.0)); w.foe_blast(p, 2.9, d * 1.1, {"once": 53, "push": 18.0, "tall": 3.0}); Vfx.burst("dust", p, Color("8a6a50"), 2.0)))
		"idols": # идолы встают из земли и жгут крест-накрест
			busy(2.4); _clap = 1.0; var n := 2 + phase; Sfx.at("rumble", global_position, 6.0, 0.8)
			for i in n: var an := g.randf() * TAU; var p := at_ground(Vector3(cos(an), 0, sin(an)) * g.randf_range(9.0, 26.0)); Vfx.warn(p, 2.2, 0.9, C); seq(0.9, func() -> void:
				rock(p, C, 1.4); w.foe_blast(p, 2.2, d * 0.8, {"push": 8.0}); var m := Models.inst("p_idol_a", Models.prop_mat("thing")); w.add_child(m); m.position = p - Vector3(0, 5, 0); m.scale = Vector3.ONE * 0.8; m.create_tween().tween_property(m, "position:y", p.y, 0.35); _idols.append(m)
				for r in 3 + phase: seq(0.7 + r * 1.35, func() -> void: if is_instance_valid(m): var q := lead(who, 0.45) - p; var b := atan2(-q.x, -q.z); m.rotation.y = b + PI * 0.0; ray(p, b, 40.0, 2.0, 0.95, d * 0.7, C))
				w.later(1.2 + (3 + phase) * 1.35, func() -> void: if is_instance_valid(m): Vfx.burst("chip", m.global_position + Vector3(0, 2, 0), Color("8a6a50"), 3.0); m.queue_free()))
		"swallow": # втягивает и кусает
			busy(3.6); _maw = 2.9; var c := at_ground(global_position); Sfx.at("inhale", c, 8.0, 0.45); w.add_zone("pull", c, 26.0, 2.6, 0, 34.0 + 5.0 * phase, 0); Vfx.warn(c, 6.5, 2.7); for i in 5: seq(0.4 + i * 0.42, func() -> void: pound(at_ground(lead(who, 0.5)), 2.2, 0.75, d * 0.6, "chip", Color("8a6a50"), {"snd": "root"}))
			seq(2.7, func() -> void: Sfx.at("growl", center(), 8.0, 0.4); Game.shake_at(c, 0.9, 40.0); Vfx.ring(c, 7.0, C, 0.4, 0, 2.6); if w.foe_blast(c, 6.5, d * 1.6, {"push": 20.0, "tall": 4.0}) and Net.is_host(): hp = minf(hp + max_hp * 0.01, max_hp))
		"feast": # всё поле в огне, кроме трёх каменных кругов
			hold(5.0); _open = 4.8; Game.ui.hud.word(center() + Vector3(0, 4, 0), "Встаньте в зелёный круг!", Color("7dff9a")); for r in 2: seq(r * 2.4, func() -> void: flood(isles(g), 3.5, 2.2, d * 1.45, C))
func die(dir: Vector3) -> void:
	super.die(dir); for m: Variant in _idols: if is_instance_valid(m): (m as Node3D).queue_free()
func _animate(dt: float) -> void:
	rig.k = 1.0 - exp(-dt * 12.0)
	_ph += dt * speed_now * 1.1; _slam = maxf(_slam - dt * 1.35, 0.0); _open = maxf(_open - dt, 0.0); _stomp = maxf(_stomp - dt * 1.3, 0.0); _clap = maxf(_clap - dt * 0.9, 0.0); _maw = maxf(_maw - dt, 0.0); rig.t += dt; var a := clampf(speed_now / 5.0, 0.0, 1.2); gait(_ph, a, 0.06 + 0.12 * minf(_open, 1.0), 0.5)
	var up := smoothstep(1.0, 0.6, _slam) * smoothstep(0.08, 0.3, _slam); var dn := smoothstep(0.2, 0.05, _slam) * smoothstep(0.0, 0.04, _slam); var cl := smoothstep(1.0, 0.5, _clap) * smoothstep(0.0, 0.25, _clap); var op := smoothstep(0.0, 0.4, minf(_open, 0.4)); var mw := smoothstep(0.0, 0.4, minf(_maw, 0.4)); var st := sin(_stomp * PI)
	rig.p("hips", Vector3(0, -0.1 * absf(sin(_ph)) * a + 0.05 * sin(rig.t * 1.6), 0)); rig.s("torso", -0.1 * up + 0.45 * dn - 0.18 * op, 0.0, 0.07 * sin(_ph)); rig.s("head", 0.06 * sin(rig.t * 1.2) + 0.25 * mw, 0.1 * sin(rig.t * 0.6), -0.06 * sin(_ph)); rig.s("jaw", -0.05 - 0.55 * mw - 0.25 * op); rig.p("gate", Vector3(0, 1.35 * op, 0.1 * op))
	if st > 0.0: rig.s("thigh_" + ("l" if _side < 0 else "r"), 1.1 * st); rig.s("shin_" + ("l" if _side < 0 else "r"), -1.0 * st)
	for q: Array in [["l", -1], ["r", 1]]: var on := 1.0 if _side == 0 or _side == int(q[1]) else 0.15; var sd := float(q[1]) * -1.0; rig.s("arm_" + q[0], 0.15 + (2.5 * up + 1.2 * dn) * on + 1.4 * cl + 0.35 * sin(_ph) * a * sd - 0.3 * op, sd * 0.9 * cl * (1.0 - smoothstep(0.5, 0.2, _clap)), sd * (0.18 + 0.6 * op)); rig.s("fore_" + q[0], 0.35 + 0.4 * up * on)
