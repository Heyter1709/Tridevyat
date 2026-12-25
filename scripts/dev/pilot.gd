class_name Pilot
extends Node
## Проверочный наездник для полосы: жмёт те же кнопки, что и человек. slop: насколько он неточен.
var ri := 1
var slop := 0.0
var _wait := 0.0
var _log := {}
var _on := -1
var _said := false
var _dn := false
var _tr := []
var a_tr := true
var stuck := 0.0
func _ready() -> void: process_physics_priority = -20; Game.bot = true
func _physics_process(dt: float) -> void:
	var w := Game.world; if w == null or w.park == null or w.me == null or not w.me.active: return
	var P := w.park; var me := w.me; var inp := me.inp; var p := me.global_position
	if P.done:
		if not _said: _said = true; print("ФИНИШ %s: %.2f с, падений %d, длина %.0f м, расчёт %.1f, медаль %d, заставы %s, падали на %s" % [P.key, P.run_t, P.falls, P.length, P.par, int(P.fin.m), P.sp.map(func(x: float) -> String: return "%.1f" % x), _log])
		inp.mv = Vector2.ZERO; return
	if me.velocity.y < -13.0 and not _dn: _dn = true; var rr: Dictionary = P.route[mini(ri, P.route.size() - 1)]; var tp0: Vector3 = P.place(P.pcs[int(rr.i)], P.t) if int(rr.i) >= 0 else rr.p; var l := Basis(Vector3.UP, -me.yaw) * (tp0 - p); print("ПАДАЕТ %s вежа %d с плиты %s, до цели вперёд %.1f вбок %.1f вверх %.1f, половина %.1f, запас %.2f рывок %s удар %.1f" % [rr.seg, ri, P.pcs[P.on].k if P.on >= 0 else "", -l.z, l.x, l.y, float(P.pcs[int(rr.i)].h) if int(rr.i) >= 0 else 0.0, me.fuel, me.pdash, me.knock]); print("  ", range(0, _tr.size(), 7).map(func(i: int) -> String: return _tr[i]))
	elif me.ground: _dn = false
	_tr.append("%.1f/%.1f/%.0f" % [Vector2(P.route[mini(ri, P.route.size() - 1)].p.x - p.x, P.route[mini(ri, P.route.size() - 1)].p.z - p.z).length(), p.y - float(P.route[mini(ri, P.route.size() - 1)].p.y), Vector2(me.velocity.x, me.velocity.z).length()] + ("з" if me.ground else "") + ("у" if me.knock > 0.0 else "") + str(ri)); if _tr.size() > 110: _tr.pop_front()
	inp.jump_h = inp.jump_h and not me.ground; inp.mv = Vector2.ZERO
	if P.falls > int(_log.get("n", 0)): _log.n = P.falls; var k := String(P.route[mini(ri, P.route.size() - 1)].seg); _log[k] = int(_log.get(k, 0)) + 1; _on = -1
	if P.falls > 60 and not _said: _said = true; print("НЕ ПРОШЁЛ %s: застава %d, %s" % [P.key, P.cp, _log])
	if me.ground:
		var cur := P.on if P.falls == int(_log.get("n", 0)) else -1
		if P.run_t == 0.0 or cur < 0: cur = P.cps[P.cp].i
		if _far(P.pcs[cur], p) : cur = P.cps[P.cp].i
		for i in P.route.size(): if int(P.route[i].i) == cur: ri = i + 1; break
	ri = mini(ri, P.route.size() - 1); var r: Dictionary = P.route[ri]; var tp: Vector3 = r.p; var half := 2.0; var d := {}; var eta := Vector2(tp.x - p.x, tp.z - p.z).length() / 13.0
	if int(r.i) >= 0: d = P.pcs[int(r.i)]; tp = P.place(d, P.t + clampf(eta, 0.0, 1.2)); half = float(d.h)
	elif r.has("ring") and not me.ground:
		if float(P.rings[r.ring].cd) > 0.0 or (tp - p).dot(P.rings[r.ring].dir) < -0.5: ri += 1; return
	elif r.has("wind") and not me.ground and p.y > (P.route[ri + 1].p as Vector3).y + 1.0: ri += 1; return
	var v := Vector3(tp.x - p.x, 0, tp.z - p.z); var hd := v.length(); var u := v.normalized() if hd > 0.05 else Vector3.ZERO; if u != Vector3.ZERO: me.yaw = atan2(-u.x, -u.z)
	var go := 1.0
	if me.ground:
		if not d.is_empty() and d.k == "plank": # на мостки метят в ближний край
			var fw := Basis(Vector3.UP, d.yaw) * Vector3.FORWARD; tp = d.p - fw * (half - 2.2); v = Vector3(tp.x - p.x, 0, tp.z - p.z); hd = v.length(); u = v.normalized(); me.yaw = atan2(-u.x, -u.z)
		if P.on >= 0 and P.pcs[P.on].k == "plank" and not _far(P.pcs[P.on], p): # по мосткам едут вдоль середины
			var c0: Dictionary = P.pcs[P.on]; var f0 := Basis(Vector3.UP, c0.yaw) * Vector3.FORWARD; var s0 := (p - (c0.p as Vector3)).dot(f0)
			if s0 < float(c0.h) - 1.6: var aim: Vector3 = c0.p + f0 * (s0 + 3.0); u = Vector3(aim.x - p.x, 0, aim.z - p.z).normalized(); me.yaw = atan2(-u.x, -u.z)
		var edge := w.ray(p + u * (0.75 - slop * randf()) + Vector3(0, 0.4, 0), p + u * 0.75 - Vector3(0, 1.3, 0)).is_empty(); var ok := true; var ta := maxf(hd / 13.0, 0.35)
		if d.get("k", "") == "blink": ta = maxf(hd / 13.0, 0.8); ok = Park.lit(d, P.t + 0.5) and Park.lit(d, P.t + ta) and Park.lit(d, P.t + ta + (0.9 if P.on < 0 or P.pcs[P.on].k != "blink" else 0.25))
		if d.get("k", "") == "mover" and (d.amp as Vector3).y > 0.1: ok = tp.y - p.y < 1.5
		if d.get("k", "") == "crumble" and bool(d.off): ok = false
		for b in P.balls:
			var l: Vector3 = b.p - p; l.y = 0.0; var ah := l.dot(u); var sd: float = absf(l.dot(b.x)); if ah < 0.6 or ah > 3.6 or sd > 3.0: continue
			for k in 4: var tt := P.t + (ah - 0.9) / 13.0 + k * 0.07; if absf(sin(TAU * tt / float(b.per) + float(b.ph)) * 1.02) * 7.0 < 2.7: go = 0.0
		for b in P.bars:
			var l: Vector3 = p - b.p; if absf(l.y) > 1.5 or Vector2(l.x, l.z).length() > float(b.r) + 1.5: continue
			for k in 3: var tt := 0.1 + k * 0.08; var q := Basis(Vector3.UP, -float(b.w) * (P.t + tt)) * Vector3(l.x + u.x * 13.0 * tt, 0, l.z + u.z * 13.0 * tt); if absf(q.z) < 0.95: me.jbuf = 0.05; inp.jump_h = true
		if edge and ok and go > 0.0: me.jbuf = 0.05; inp.jump_h = true
		elif not ok and w.ray(p + u * 1.7 + Vector3(0, 0.4, 0), p + u * 1.7 - Vector3(0, 1.3, 0)).is_empty(): go = 0.0
		stuck = stuck + dt if go == 0.0 else 0.0
		if stuck > 7.0: stuck = 0.0; print("СТОИТ на %s перед %s, вежа %d" % [r.seg, d.get("k", ""), ri])
	else:
		var need := hd - half * 0.35; var top := tp.y; var vy := me.velocity.y; var h := p.y - top; var tf := (vy + sqrt(maxf(vy * vy + 2.0 * 26.0 * maxf(h, 0.0), 0.0))) / 26.0 if h > 0.0 else 0.0
		var sp2 := Vector2(me.velocity.x, me.velocity.z).length(); inp.jump_h = r.has("ring") or need > tf * maxf(sp2, 6.0) or vy > 0.0
		if vy < -0.5 and me.fuel <= 0.12 and need > 2.0 and me.pdash and h < 1.6 and me.glide <= 0.0 and me.knock <= 0.0: me._pdash()
		if vy > 0.0 and not r.has("ring") and not r.has("wind"): inp.jump_h = hd > 4.5 or h < 0.4
		var along := Vector2(me.velocity.x, me.velocity.z).dot(Vector2(u.x, u.z))
		if along > 0.0 and along * along / 76.0 > hd - 0.15 and not r.has("ring"): go = -1.0
		elif hd < 0.4: go = 0.0
	inp.mv = Vector2(0, -go); _wait -= dt
	if _wait <= 0.0: _wait = 12.0; print("ПУТЬ %s: %.0f с, застава %d из %d, участок %s, вежа %d из %d, падений %s" % [P.key, P.run_t, P.cp, P.cps.size() - 1, r.seg, ri, P.route.size(), _log])
func _far(d: Dictionary, p: Vector3) -> bool: return absf(p.y - (Game.world.park.place(d, Game.world.park.t)).y) > 1.6 or Vector2(p.x - d.a.x, p.z - d.a.z).length() > float(d.h) + 2.5
