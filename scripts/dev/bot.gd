class_name Bot
extends Node
## Игрок-автомат для проверок: ходит, целится с опозданием, стреляет, делает дело и входит во Врата.
var t := 0.0
var path := PackedVector2Array()
var pi := 0
var pt := 0.0
var goal := Vector3.ZERO
var strafe := 1.0
var st_t := 0.0
var stuck := 0.0
var last := Vector3.ZERO
var ui_t := 0.0
var log_t := 0.0
var err := Vector2.ZERO
func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS
func _process(dt: float) -> void:
	t += dt; log_t += dt; _ui(dt); var w := Game.world
	if w and Game.state == "over" and not w.has_meta("bl"): w.set_meta("bl", 1); var q: Array = w.elist.filter(func(x: Enemy) -> bool: return x.is_boss()); print("BOSSDOWN поражение за %.0f с, у вожака осталось %d%%" % [w.time, 100.0 * q[0].hp / q[0].max_hp if q.size() > 0 else 0.0])
	if w and w.obj.get("k", "") == "boss" and w.obj.get("done", false) and not w.has_meta("bl"): w.set_meta("bl", 1); print("BOSSDOWN %s за %.0f с, урон %d, здоровье %d, получено %d (%.1f полной жизни)" % [w.desc.biome, w.time, Game.me.damage, Game.me.hp, Game.me.taken, Game.me.taken / Game.me.max_hp()])
	if w == null or w.me == null or not w.ready_go or Game.ui.blocking() or Game.state != "stage": return
	var p := w.me; var inp := p.inp; var pos := p.global_position
	if log_t > 15.0: log_t = 0.0; if w.boss: print("ВОЖАК t=%d %d%% ступень %d кам=%.2f неуяз=%s урон/с %.0f оружие %s" % [int(w.time), int(100.0 * w.boss.hp / w.boss.max_hp), w.boss.phase, w.boss._hard, w.boss.immune, p.st.damage / maxf(float(Game.run.t), 1.0), p.gun])
	if log_t == 0.0: print("BOT[%s] %s d%d t=%d hp=%d/%d lvl=%d gold=%d kills=%d obj=%s foes=%d fps=%d" % [p.hname, w.desc.biome, w.desc.depth, Game.run.t, p.st.hp, p.st.max_hp(), p.st.level, p.st.gold, p.st.kills, ("%s/%s" % [w.obj.get("n", "-"), w.obj.get("max", "-")]) if int(w.obj.get("act", 0)) != 3 else "врата:%d/%d,стражей:%d" % [int(w.obj.get("g", 0)), int(w.obj.get("gm", 0)), int(w.obj.get("gs", 0))], w.elist.size(), Engine.get_frames_per_second()], " %s %.0f м, я %s, цель %s, стою %.1f, у руки %s, путь %d" % [why, goal.distance_to(pos), Vector3i(pos), Vector3i(goal), stuck, p.use_t.kind if p.use_t else "-", path.size()])
	inp.mv = Vector2.ZERO; inp.fire = false; inp.aim = false; inp.use = false; if not p.ok(): return
	var e := w.nearest(p.eye(), 34.0, true); var rng := float(p.st.w().range); var melee: bool = p.st.w().mode == "melee"; st_t -= dt; if st_t <= 0.0: st_t = randf_range(0.7, 1.8); strafe = -strafe; err = Vector2(randf_range(-0.05, 0.05), randf_range(-0.035, 0.035))
	for q in w.elist: if (q.type == "egg" and q.global_position.distance_to(pos) < 40.0 or q.type == "heart" and q.global_position.distance_to(pos) < 16.0 and not q.hidden) and not q.dead: e = q
	goal = _goal(w, p); var want := goal; if e and melee and (e.global_position.distance_to(pos) < 9.0 or w.obj.get("k", "") == "boss"): want = e.global_position
	var a := Vector2(pos.x, pos.z); var b := Vector2(want.x, want.z); pt -= dt; if pt <= 0.0: pt = 0.6; path = w.level.path(a, b); pi = 1
	var nx := b; if path.size() > pi: nx = path[pi]; if a.distance_to(nx) < 1.4: pi += 1
	var dir := (nx - a); dir = dir.normalized() if a.distance_to(b) > 1.8 else Vector2.ZERO
	if e:
		var q := e.aim_point()
		if melee and e is Boss: # живой человек рубит то, что ближе
			for i in (e as Boss).parts.size(): var c := (e as Boss).part_pos(i); if c.distance_to(p.eye()) < q.distance_to(p.eye()): q = c
		if p.st.w().has("speed"): q += e.vel * (q.distance_to(p.eye()) / float(p.st.w().speed))
		var d := q - p.eye(); var ty := atan2(-d.x, -d.z) + err.x; var tp := atan2(d.y, Vector2(d.x, d.z).length()) + err.y; p.yaw = lerp_angle(p.yaw, ty, 1.0 - exp(-dt * 7.0)); p.pitch = lerpf(p.pitch, tp, 1.0 - exp(-dt * 7.0)); var close := absf(angle_difference(p.yaw, ty)) < 0.12
		if close and d.length() < rng + 2.0: inp.fire = p.gun != "luk" or p.draw < 1.0; inp.fire_p = int(t * 7.0) % 2 == 0
		inp.aim = d.length() > 14.0 and not melee; var sd := Vector2(-d.z, d.x).normalized() * strafe; var busy: bool = w.obj.get("k", "") != "boss"; dir = (dir * (1.0 if d.length() > 9.0 or melee or busy else 0.2) + sd * (0.35 if busy else 0.8) + (-Vector2(d.x, d.z).normalized() * (0.45 if busy else 0.8) if d.length() < (3.5 if busy else 6.0) and not melee else Vector2.ZERO)).normalized()
		var sweet: float = (p.st.w().get("fall", Vector2(20, 40)) as Vector2).x * 1.1 # ближе этого урон полный: туда и подходим
		if not melee and d.length() > sweet: dir = (dir * 0.4 + Vector2(d.x, d.z).normalized()).normalized()
		if w.elist.size() > 3 or e.is_boss(): inp.s1 = float(p.st.scd[0]) <= 0.0 and close; inp.s2 = p.st.spells.size() > 1 and float(p.st.scd[1]) <= 0.0 and close; inp.abil = p.acd <= 0.0 and d.length() < 12.0
	elif goal.distance_to(pos) < 4.5 and p.use_t == null: p.yaw = lerp_angle(p.yaw, atan2(pos.x - goal.x, pos.z - goal.z), 1.0 - exp(-dt * 8.0)); p.pitch = lerpf(p.pitch, -0.2, dt * 4.0)
	elif dir != Vector2.ZERO: p.yaw = lerp_angle(p.yaw, atan2(-dir.x, -dir.y), 1.0 - exp(-dt * 6.0)); p.pitch = lerpf(p.pitch, 0.0, dt * 4.0)
	# уход от предупреждений
	for o in Vfx.rings:
		var n: Node3D = o.n; if n.visible and int((o.m as ShaderMaterial).get_shader_parameter("mode")) == 1 and hash(roundi(n.position.x * 7.0) + roundi(n.position.z * 13.0)) % 100 > 45: # половину предупреждений живой человек замечает поздно
			var q := Vector2(pos.x - n.position.x, pos.z - n.position.z); if q.length() < n.scale.x * 0.5 + 0.5: dir = (q.normalized() if q.length() > 0.3 else Vector2(1, 0)); if o.d - o.t < 0.35 and randf() < 0.2: inp.dash = true
	for q: Dictionary in w.waves: var dd: float = Vector2(pos.x - q.p.x, pos.z - q.p.z).length() - q.t * q.v; if dd > 0.0 and dd < 3.2 and p.ground and randf() < 0.75: inp.jump = true; inp.jump_h = true
	if dir != Vector2.ZERO: var l := Basis(Vector3.UP, -p.yaw) * Vector3(dir.x, 0, dir.y); inp.mv = Vector2(l.x, l.z)
	if pos.distance_to(last) < 0.03 and dir != Vector2.ZERO:
		stuck += dt; if stuck > 0.7: inp.jump = true; inp.jump_h = true; if stuck > 1.6: stuck = 0.0; pt = 0.0; inp.mv = Vector2(randf_range(-1, 1), randf_range(-1, 1)); inp.dash = true
	else: stuck = maxf(stuck - dt, 0.0)
	if String(w.obj.get("k", "")) == "seals" and int(w.obj.get("act", 0)) == 1 and goal.distance_to(pos) < 5.0: var c := goal - pos; var l2 := Basis(Vector3.UP, -p.yaw) * Vector3(c.x, 0, c.z); inp.mv = Vector2(l2.x, l2.z).limit_length(1.0) if c.length() > 2.5 else Vector2.ZERO
	if p.carry != "":
		for k: String in ["fire", "fire_p", "s1", "s2", "abil", "dash"]: inp[k] = false
		if w.in_radius(pos, 6.0).size() > 6 and randf() < dt * 1.5: inp.fire_p = true
	if OS.get_environment("TRI_DODGE") != "" and w.boss: _dodge(w, p, dt)
	last = pos; if p.st.hp < p.st.max_hp() * 0.4 and p.st.potions > 0: p.drink()
	if p.st.weapons.size() > 1 and p.rel > 0.0 and randf() < dt * 0.6: p.switch_to(1 - p.st.cur)
	if w.boss and melee and p.st.weapons.size() > 1 and Data.WEAPONS[p.st.weapons[1 - p.st.cur].id].mode != "melee" and randf() < dt: p.switch_to(1 - p.st.cur)
	if p._pit > 5.0 and p.use_t == null: inp.use = true
	if p.use_h: inp.use = true; inp.mv = Vector2.ZERO
	elif p.use_t and _wants(w, p, p.use_t): inp.use = true; inp.use_p = int(t * 5.0) % 3 == 0; inp.mv = Vector2.ZERO
## Проверка честности ударов: игрок, который смотрит на землю и уходит от всего, что видит, с задержкой человека (TRI_DODGE = секунды до реакции).
var _hits := 0
var _by := {}
var _seen0 := ""
var _seen1 := ""
var _tk := 0.0
var _ddir := Vector2.ZERO
func _dodge(w: World, p: Player, dt: float) -> void:
	var react := float(OS.get_environment("TRI_DODGE")); var pos := Vector2(p.global_position.x, p.global_position.z); var sp := 6.9; var bad := []
	var bs := w.boss as Boss; if bs and bs.last != _seen0: _seen1 = _seen0; _seen0 = bs.last
	if p.st.taken > _tk + 0.5: _hits += 1; _tk = p.st.taken; var ky := "%s<%s" % [_seen0, _seen1]; _by[ky] = int(_by.get(ky, 0)) + 1
	if int(w.time) != int(w.time - dt) and int(w.time) % 10 == 0: print("УВОРОТ t=%d попаданий %d урона %d %s" % [int(w.time), _hits, int(p.st.taken), str(_by).replace("\"", "")])
	for o in Vfx.rings:
		var n: Node3D = o.n; if not n.visible: continue
		var md := int((o.m as ShaderMaterial).get_shader_parameter("mode")); if md not in [1, 3, 5] or o.t < react: continue
		var c := Vector2(n.position.x, n.position.z); var rem: float = o.d - o.t
		if md == 1: bad.append([0, c, n.scale.x * 0.5 + 0.45, rem])
		elif md == 5: bad.append([2, c, float((o.m as ShaderMaterial).get_shader_parameter("hole")) * n.scale.x * 0.5 - 0.3, rem])
		else: var f := -n.global_basis.z; bad.append([1, c, n.scale.x * 0.5 + 0.45, rem, Vector2(f.x, f.z).normalized(), n.scale.z * 0.5 + 0.4])
	var ds := func(q: Vector2, b: Array) -> float: # глубина внутри опасного места
		if b[0] == 0: return maxf(float(b[2]) - q.distance_to(b[1]), 0.0)
		if b[0] == 2: return maxf(q.distance_to(b[1]) - float(b[2]), 0.0)
		var v: Vector2 = q - b[1]; var al: float = absf(v.dot(b[4])); return maxf(float(b[2]) - absf(v.cross(b[4])), 0.0) if al < float(b[5]) else 0.0
	var best := 1e9; var bd := Vector2.ZERO; var boss := Vector2(w.boss.global_position.x, w.boss.global_position.z)
	for i in 17:
		var d := Vector2.ZERO if i == 16 else Vector2.from_angle(i * TAU / 16.0); var cost := 0.0
		for b: Array in bad:
			var q := pos + d * sp * clampf(float(b[3]), 0.05, 0.9); var z: float = ds.call(q, b); if z > 0.0: cost += (2.0 + z) / maxf(float(b[3]), 0.15)
		for s: Shot in w.shots:
			if s.side != 2 or s.o.has("ghost") or s.age < react: continue
			for k in 5: var tm := 0.12 + k * 0.14; var q := pos + d * sp * tm; var sv := s.pos + s.vel * tm; if Vector2(sv.x, sv.z).distance_to(q) < s.r + s.blast * 0.6 + 0.8 and absf(sv.y - p.global_position.y - 0.9) < 1.6: cost += 2.5 / (0.3 + tm); break
		for hz in get_tree().get_nodes_in_group("hazard"): var h := hz as Hazard; if h.kind == "twister": var q := pos + d * sp * 0.6; var hp := h.global_position + h.v * 0.6; if Vector2(hp.x, hp.z).distance_to(q) < h.r + 1.6: cost += 3.0
		var q2 := pos + d * 3.5; cost += maxf(4.5 - q2.distance_to(boss), 0.0) * 0.25 + maxf(q2.distance_to(boss) - 15.0, 0.0) * 0.05 + maxf(q2.length() - (w.level.R - 9.0), 0.0) * 0.6 - 0.12 * d.dot(_ddir)
		if cost < best: best = cost; bd = d
	_ddir = bd; var l := Basis(Vector3.UP, -p.yaw) * Vector3(bd.x, 0, bd.y); p.inp.mv = Vector2(l.x, l.z); p.inp.use = false
	p.inp.dash = false; for b: Array in bad: if float(b[3]) < 0.32 and float(ds.call(pos + bd * sp * float(b[3]), b)) > 0.0 and bd != Vector2.ZERO: p.inp.dash = true
func _wants(w: World, p: Player, x: Node3D) -> bool:
	if x is Loot:
		var l := x as Loot
		return l.kind == "item" or (l.kind == "spell" and p.st.spells.size() < 2) or (l.kind == "weapon" and (p.st.weapons.size() < 2 or Data.dps(l.wp) > Data.dps(p.st.weapons[p.st.cur]) * 1.05))
	var th := x as Thing
	match th.kind:
		"chest": return p.st.gold >= th.cost()
		"feather", "idol", "portal", "beacon", "track", "coal", "furnace": return true
		"trophy", "cage": return th._clear()
		"altar": return p.st.hp > p.st.max_hp() * 0.8
		"race", "tir", "kurgan", "choir": return side
	return false
var side := false
var why := ""
func _goal(w: World, p: Player) -> Vector3:
	var pos := p.global_position; var L := w.level
	for h: Hero in w.heroes.values(): if h.down: return h.global_position
	why = "дело"; var best := Vector3.INF; var bd := 1e9; var ob := w.obj; var act := int(ob.get("act", 1)); var k := String(ob.get("k", ""))
	if w.deeds and not w.deeds.active().is_empty():
		var dd: Dictionary = w.deeds.active()
		if dd.k == "race" and int(dd.n) < (dd.ex as Array).size(): return dd.ex[int(dd.n)]
		if side and dd.k in ["star", "tir", "kurgan"]: return L.at(dd.p)
	if p.carry == "":
		for l in w.loots: if l.big() and l.usable() and _wants(w, p, l): var d := l.global_position.distance_to(pos); if d < minf(bd, 26.0): bd = d; best = l.global_position; why = "добыча " + l.kind
		if best != Vector3.INF: return best
		for th in w.things:
			if th.used or not th.usable() or th.kind not in ["chest", "trophy", "cage"] or not _wants(w, p, th): continue
			var d := th.global_position.distance_to(pos); if d < minf(bd, 40.0): bd = d; best = th.global_position; why = th.kind
		if best != Vector3.INF: return best
	if act >= 2 and k != "boss" or w.portal_open or w.desc.kind == "rest": return L.at(L.pois.portal)
	if act == 0 and w.deeds: return L.at(w.deeds.main.beacon)
	var P: Array = w.deeds.main.pts if w.deeds else []
	match k:
		"boss":
			for e in w.elist: if e.type == "egg" and not e.dead: return e.global_position + (pos - e.global_position).normalized() * 7.0
			for e in w.elist: if e.is_boss(): return e.global_position + (pos - e.global_position).normalized() * 7.0
		"slay", "hearts", "feathers", "seals":
			for i in P.size(): if not ob.st[i]: var d := L.at(P[i]).distance_to(pos); if d < bd: bd = d; best = L.at(P[i])
			if k == "hearts" and best != Vector3.INF: best += (pos - best).normalized() * 6.0
		"hunt":
			if not ob.get("hunt", false): best = L.at(P[mini(int(ob.n), P.size() - 1)])
			else: for e in w.elist: if e.big > 2.0 and not e.dead: best = e.global_position + (pos - e.global_position).normalized() * 7.0
		"coals": best = L.at(P[0]) if p.carry != "" else L.at(P[1])
		"defend": best = L.at(P[0])
		"escort": for e in w.elist: if e.type == "pech": best = e.global_position + Vector3(3, 0, 0)
	if k == "coals" and p.carry == "": for th in w.things: if th.kind == "coal" and th.usable(): var d := th.global_position.distance_to(pos); if d < bd: bd = d; best = th.global_position
	if best != Vector3.INF: return best
	for e in w.elist: if not e.dead and not e.friend(): var d := e.global_position.distance_to(pos); if d < bd: bd = d; best = e.global_position
	return best if best != Vector3.INF else L.at(Vector2(cos(t * 0.05), sin(t * 0.05)) * 35.0)
## Нажимает первые подходящие кнопки в окнах.
func _ui(dt: float) -> void:
	ui_t -= dt; if ui_t > 0.0: return
	ui_t = 0.7; var ui := Game.ui
	if Game.state == "hub" and Net.is_host() and ui.win == null and Game.world and Game.world.time > 4.0 and Net.players.size() >= _need: print("BOTRUN Застава: угли %d, рекорд %d, побед %d" % [Save.p.embers, Save.p.best, Save.p.wins]); _spend(); Game.start_run(0, OS.get_environment("TRI_MODE") if OS.get_environment("TRI_MODE") != "" else "path"); ui_t = 5.0; return
	if ui.win_kind == "results": var bl := []; _btns(ui.win, bl); print("BOTRUN итог: ступень похода %d, время %.0f, убито %d, урон %d" % [int(Game.run.get("depth", 0)) + 1, float(Game.run.get("t", 0.0)), Game.me.kills, Game.me.damage]); if bl.size() > 0: (bl[-1] as Button).pressed.emit()
	if ui.win == null:
		if Game.state == "stage" and Game.me and Game.me.gifts > 0: Panels.gift(ui)
	elif ui.win_kind in ["choice", "gift", "vote"]: var l := []; _btns(ui.win, l); if l.size() > 0: (l[l.size() - 1 if ui.win_kind == "vote" and "--gohome" in OS.get_cmdline_user_args() else randi() % mini(maxi(l.size() - int(ui.win_kind == "vote"), 1), 3)] as Button).pressed.emit()
var _need := 1
## Вкладывает свободные очки древа куда попало, но по правилам.
func _spend() -> void:
	var c: String = Save.p.cls; var ids := Drevo.nodes(c).keys()
	for i in 400: if Drevo.left(c) > 0: Drevo.add(c, ids[randi() % ids.size()])
	if Game.me: Game.me.retree()
func _btns(n: Node, l: Array) -> void:
	for c in n.get_children():
		if c is Button and not c.disabled: l.append(c)
		else: _btns(c, l)
