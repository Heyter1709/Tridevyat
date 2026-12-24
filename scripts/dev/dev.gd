class_name Dev
extends Node
## Проверочный запуск из командной строки. В обычной игре не участвует.
var a: Array
var shots: Array = []
var t := 0.0
var tl: Array = []
var quit_t := 0.0
var fps_log := []
func arg(k: String, d: String = "") -> String: var i := a.find(k); return a[i + 1] if i >= 0 and i + 1 < a.size() else d
static func start(main: Node, args: Array) -> void:
	var d := Dev.new(); d.a = args; d.process_mode = Node.PROCESS_MODE_ALWAYS; main.add_child(d); d.run()
func run() -> void:
	Save.p.set.full = false; Save.p.set.vsync = false
	if a.has("--mute"): Save.p.set.master = 0.0; Sfx.apply_volumes()
	if a.has("--q"): Save.p.set.quality = int(arg("--q"))
	Game.dev = true; DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true); Game.apply_view(); Game.god = a.has("--god"); Game.bot = a.has("--bot"); quit_t = float(arg("--quit", "0"))
	if a.has("--speed"): Game.pace = float(arg("--speed")); Engine.time_scale = Game.pace; Engine.max_physics_steps_per_frame = 16
	Director.few = float(arg("--few", "1"))
	if a.has("--cls"): Save.p.cls = arg("--cls")
	if a.has("--name"): Save.p.name = arg("--name")
	for i in a.size(): if a[i] == "--shot": var p := String(a[i + 1]).rsplit("@", true, 1); shots.append([p[0], float(p[1])])
	for x in arg("--tl").split(";", false): var c := x.split("|"); tl.append([float(c[0]), c[1]])
	match arg("--start", "menu"):
		"menu": Game.to_menu()
		"solo": Net.solo(); _go()
		"host": Net.host(int(arg("--port", "27015")), false); _go()
		"join": Game.ui.show_menu(); Net.join(arg("--ip", "127.0.0.1"), int(arg("--port", "27015")))
	if Game.bot: var b := Bot.new(); b.side = a.has("--side"); b._need = 99 if a.has("--wait") and not a.has("--hub") else int(arg("--wait", "1")); add_child(b)
func _go() -> void:
	if a.has("--hub"): Game.enter_hub(); return
	var need := int(arg("--wait", "1"))
	if need > 1:
		Game.enter_hub()
		while Net.players.size() < need or Game.state != "hub": await get_tree().create_timer(0.3).timeout
		await get_tree().create_timer(2.0).timeout
	Game.run = {}; var dp := int(arg("--depth", "0")); var d := Game._stage_desc(dp, int(arg("--seed", "12345")), arg("--obj", "slay"), arg("--rew", "item"), int(arg("--heat", "0")), arg("--biome", ""))
	if a.has("--relief"): d.relief = arg("--relief")
	if a.has("--boss"): d.bosses = Array(arg("--boss").split("+")); d.kind = "boss"; d.objective = "boss"
	if a.has("--rest"): Game.run = {"depth": dp, "heat": 0, "num": dp}; Game._desc = d; d = Game._rest_desc()
	Game._plan = [0, 1, 2, "r", 3, 4, 5, "r", 6, 7, 8, "r", 9, 10, "r", 11, 12]; d.step = Game._plan.find(dp); d.num = dp
	if dp > 0: Game.me = RunState.new(); Game.me.setup(Save.p.cls); Game.run = {"on": true, "t": 0.0, "ct": float(arg("--ct", str(dp * 300.0 / 0.917))), "kills": 0, "embers": 0, "heat": int(d.heat), "bosses": dp / 3}; if not a.has("--bare"): _gear(dp)
	var md := arg("--mode", "path"); d.merge({"mode": md, "len": int(Data.MODES[md].len)}, true); Game.run.merge({"mode": md, "len": int(Data.MODES[md].len)}, true)
	Game.load_level(d)
## Снаряжение, похожее на то, с чем игрок приходит на эту глубину.
static func _gear(dp: int) -> void:
	var st := Game.me; st.set_weapon(1, Data.roll_weapon(1.0, dp, st.rng, [st.weapons[0].id]))
	for i in dp * 5: st.add_item(Data.roll_item(0.5, st.rng))
	var up := roundi(dp * 1.5); st.level = 1 + up; st.gifts = up
	for i in up: st.take_boon(st.offer()[0])
	if dp > 2: st.weapons[0].r = mini(dp / 3 + 1, 4)
	if dp > 1 and st.spells.size() < 2: st.spells.append({"id": "storm" if st.spells[0].id != "storm" else "frost", "lvl": 0})
	st.recompute(); st.hp = st.max_hp()
var _fire := false
func _process(dt: float) -> void:
	if Game.bot and not a.has("--bot") and Game.world and Game.world.me: for k: String in ["s1", "s2", "abil", "dash", "reload", "use_p", "fire_p"]: Game.world.me.inp[k] = false
	if _fire and Game.world and Game.world.me: var ip: Variant = Game.world.me.inp; ip.fire = Game.world.me.gun != "luk" or Game.world.me.draw < 1.0; ip.fire_p = int(t * 8.0) % 2 == 0
	if Net.spectate: t += dt
	if Game.state in ["stage", "hub", "menu", "over"] and (Game.world and (Game.world.ready_go or Game.world.backdrop and Game.world._cam)): t += dt; fps_log.append(dt); if t > 9.0 and a.has("--perf") and Game.world: _measure()
	if shots.size() > 0 and t >= shots[0][1]: var s: Array = shots.pop_front(); _shot(s[0])
	while tl.size() > 0 and t >= tl[0][0]: _cmd(tl.pop_front()[1])
	if a.has("--cmd") and t > float(arg("--cmdt", "2.0")): var c := arg("--cmd"); a.erase("--cmd"); _cmd(c)
	if quit_t > 0.0 and t > quit_t: _report(); quit_t = 0.0; get_tree().quit()
var _d0 := 0.0
func _cmd(c: String) -> void:
	print("CMD ", c)
	for x in c.split(","):
		if x.begins_with("shot:"): _shot(OS.get_environment("TRI_SHOTS").path_join("%s.png" % x.substr(5)))
		elif x == "noads": Game.world.me.inp.aim = false
		elif x == "bothold": Game.bot = true
		elif x == "clear": for e in Game.world.elist.duplicate(): e.queue_free(); Game.world.enemies.erase(e.id); Game.world.elist.erase(e)
		elif x == "nodir": Game.world.director = null
		elif x == "close": Game.ui.close()
		elif x.begins_with("panel:"): Game.ui.open_panel(x.substr(6))
		elif x == "gift": Game.me.gifts = 2; Panels.gift(Game.ui)
		elif x == "shop":
			for th in Game.world.things: if th.kind == "shop": Game.ui.open_shop(th)
		elif x == "items": Game.ui.pick_items(0, 3, 1, "Награда за дело")
		elif x == "weapon": Game.ui.offer_weapon(Data.roll_weapon(5.0, 5, Game.me.rng))
		elif x == "spell": Game.ui.offer_spell()
		elif x == "info": Panels.info(Game.ui)
		elif x == "vote": Game.open_vote()
		elif x == "next": Game.next_land()
		elif x.begins_with("pick:"): Net.req("vote", [int(x.substr(5))])
		elif x == "nav": _nav()
		elif x == "over": Game.finish("lose")
		elif x == "win": Game.finish("win")
		elif x.begins_with("stall:"): print("СТОЮ ", x); OS.delay_msec(int(float(x.substr(6)) * 1000.0))
		elif x == "homer": Net.req("home_ready")
		elif x == "cut": print("ОБРЫВ"); Net.multiplayer.multiplayer_peer.close(); Net._lost()
		elif x == "state": print("СОСТОЯНИЕ %s режим %s игроков %d ждём %s окно %s" % [Game.state, Net.mode, Net.players.size(), Net.spectate, Game.ui.win_kind])
		elif x == "settings": Panels.settings(Game.ui, 0)
		elif x == "keys": Panels.settings(Game.ui, 2)
		elif x == "join": Panels.join(Game.ui)
		elif x == "rich": Save.p.embers = 900
		elif x.begins_with("pts:"): Drevo.state(Game.me.cls).lvl = int(x.substr(4))
		elif x == "dmg0": _d0 = Game.me.damage
		elif x.begins_with("dmg:"): print("УРОН %s %.0f" % [x.substr(4), (Game.me.damage) - _d0])
		elif x == "grow": for i in 900: Drevo.add(Game.me.cls, Drevo.nodes(Game.me.cls).keys()[randi() % 97])
		elif x.begins_with("take:"): for id in x.substr(5).split("+"): print("УЗЕЛ ", id, " ", Drevo.add(Game.me.cls, id))
		elif x.begins_with("ab:"): Game.me.abil = x.substr(3); Game.world.me.acd = 0.0
		elif x.begins_with("th:"):
			for th in Game.world.things:
				if th.kind != x.substr(3) or th.used: continue
				var pl := Game.world.me; var q := th.global_position; var v := Vector3(-q.x, 0, -q.z).normalized() * (2.6 + maxf(th.reach, 0.0)); if v.length() < 1.0: v = Vector3(0, 0, 3.5)
				pl.global_position = Game.world.level.at(Vector2(q.x + v.x, q.z + v.z), 0.3); pl._cur = pl.global_position; pl._prev = pl._cur; pl.velocity = Vector3.ZERO; pl.yaw = atan2(v.x, v.z); pl.pitch = -0.12; break
		elif x.begins_with("goto:"): var q := x.substr(5); var p: Vector2 = Game.world.level.pois[q][0] if Game.world.level.pois[q] is Array else Game.world.level.pois[q]; var pl := Game.world.me; var v := (Vector2.ZERO - p).normalized() * 4.2; pl.global_position = Game.world.level.at(p + v, 0.3); pl._cur = pl.global_position; pl._prev = pl._cur; pl.velocity = Vector3.ZERO; pl.yaw = atan2(v.x, v.y); pl.pitch = -0.08
		elif x.begins_with("yaw:"): Game.world.me.yaw += deg_to_rad(float(x.substr(4)))
		elif x.begins_with("gun:"): Game.me.weapons[0] = {"id": x.substr(4), "r": 2, "aff": ["dmg"]}; Game.me.cur = 0; Game.me.ammo[0] = Game.me.mag(0); Game.world.me.equip()
		elif x.begins_with("spawn:"): var pl := Game.world.me; var i := 0; for ty in x.substr(6).split("+"): var p := pl.global_position + (Vector3(-sin(pl.yaw), 0, -cos(pl.yaw)) * 6.0).rotated(Vector3.UP, (i - 2) * 0.28); Game.world.spawn(ty, Game.world.level.at(Vector2(p.x, p.z))); i += 1
		elif x == "ads": Game.world.me.inp.aim = true
		elif x == "fire": _fire = true
		elif x == "nofire": _fire = false; Game.world.me.inp.fire = false
		elif x.begins_with("cast:"): Game.me.spells[0] = {"id": x.substr(5), "lvl": 0}; Game.me.scd[0] = 0.0; Game.world.me.inp.s1 = true
		elif x == "abil": Game.world.me.acd = 0.0; Game.world.me.inp.abil = true
		elif x == "die": Game.god = false; Game.world.me._raw_hurt(9999.0)
		elif x.begins_with("go:"): _to(x.substr(3))
		elif x == "use": var u: Node3D = Game.world.me.use_t; print("USE ", u.kind if u else "нет"); (u as Node).call("use") if u else null
		elif x == "only": Game.me.weapons.resize(1); Game.me.ammo.resize(1); Game.me.cur = 0
		elif x.begins_with("deed:"): _deed(x.substr(5))
		elif x.begins_with("boss:"): # поставить героя в 15 м от вожака и велеть тому ударить
			for e: Enemy in Game.world.elist:
				if e is Boss:
					var pl := Game.world.me; var bp := Vector3(e.global_position.x, 0, e.global_position.z); var q := (bp + Vector3(0, 0, 15)).limit_length(Game.world.level.R - 12.0); pl.global_position = Vector3(q.x, Game.world.level.height(q.x, q.z) + 0.2, q.z)
					var to := bp - q; pl.yaw = atan2(-to.x, -to.z); pl.pitch = 0.05; e.set("phase", 3); e.set("rest_t", 0.0); e.target = pl; Net.ev("h_atk", [e.id, x.substr(5), e._args()])
		elif x == "light": Game.world.director.light(Game.world.me.global_position)
		elif x == "main": Game.world.director.main_done()
		elif x.begins_with("setn:"): Game.world.director._obj.n = int(x.substr(5)); Game.world.director._push(Game.world.director._obj)
		elif x == "star": Game.world.deeds._star_at = 0.0
		elif x == "goblin": Game.world.deeds.goblin()
		elif x == "moon": Net.ev("h_moon", [30.0])
		elif x == "map": Game.ui.hud.big_map = not Game.ui.hud.big_map
		elif x.begins_with("drop:"): Game.world.reward_drop(Game.world.me.global_position + Game.world.me.look() * 4.0 + Vector3(0, 0.6, 0), int(x.substr(5)))
		elif x == "gold": Game.me.gold += 9999
		elif x == "calm": Game.world.director.on = false
		elif x == "done": if Game.world.director: Game.world.director.complete()
var _pf := [0.0, 0.0, 0.0, 0.0, 0.0]
var _pn := 0
func _measure() -> void:
	var v := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true)
	_pf[0] += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0; _pf[1] += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0; _pf[2] += RenderingServer.viewport_get_measured_render_time_cpu(v) + RenderingServer.get_frame_setup_time_cpu(); _pf[3] += RenderingServer.viewport_get_measured_render_time_gpu(v); _pf[4] += Game.world.elist.size(); _pn += 1
func _shot(p: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(p); print("SHOT ", p)
## Встать лицом к вещи: go:chest, go:trophy, go:seal...
func _to(k: String) -> void:
	var w := Game.world; var pl := w.me; var p := Vector3.INF; var bd := 1e9; var r := 3.4
	if k.begins_with("pt"): p = w.level.at(w.deeds.main.pts[int(k.substr(2))]); r = 3.4
	elif k == "dummy": p = w.level.at(w.level.pois.dummy[1]); r = 6.5
	elif k == "main": p = w.level.at(w.deeds.main.pts[0]); r = 9.0
	elif k == "camp":
		for q: Dictionary in w.deeds.list:
			if q.k == "camp" and p == Vector3.INF: p = w.level.at(q.p); r = 16.0
	else:
		for th in w.things: if th.kind == k and not th.used: var d := th.global_position.distance_to(pl.global_position); if d < bd: bd = d; p = th.global_position; r = 3.2 + maxf(th.reach, 0.0)
	if p == Vector3.INF: print("нет такой вещи: ", k); return
	var a := 0.0; var q2 := Vector2(p.x, p.z)
	for i in 12: a = i * TAU / 12.0; q2 = Vector2(p.x, p.z) + Vector2(cos(a), sin(a)) * r; if w.level.walkable(q2): break
	pl.global_position = w.level.at(q2, 0.3); pl._cur = pl.global_position; pl._prev = pl._cur; pl.velocity = Vector3.ZERO; pl.yaw = atan2(q2.x - p.x, q2.y - p.z); pl.pitch = -0.08
func _report() -> void:
	if _pn > 0: print("PERF логика=%.2f физика=%.2f рисование_ЦП=%.2f ВИДЕО=%.2f мс, при врагах %.0f" % [_pf[0] / _pn, _pf[1] / _pn, _pf[2] / _pn, _pf[3] / _pn, _pf[4] / _pn])
	fps_log.sort(); var n := fps_log.size(); if n < 10: print("REPORT few frames"); return
	var sum := 0.0; for x: float in fps_log: sum += x
	var st := Game.me; print("REPORT t=%.1f fps_avg=%.0f p99_ms=%.1f max_ms=%.0f state=%s obj=%s hp=%.0f/%.0f lvl=%d gold=%d kills=%d dmg=%.0f taken=%.0f enemies=%d items=%d draw=%d nodes=%d" % [t, n / sum, fps_log[int(n * 0.99)] * 1000.0, fps_log[-1] * 1000.0, Game.state, Game.world.obj if Game.world else {}, st.hp if st else 0.0, st.max_hp() if st else 0.0, st.level if st else 0, st.gold if st else 0, st.kills if st else 0, st.damage if st else 0.0, st.taken if st else 0.0, Game.world.elist.size() if Game.world else 0, st.items.size() if st else 0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])

## Сверка сетки путей с настоящими телами: где сетка обещает проход, а капсула не помещается.
func _nav() -> void:
	var l := Game.world.level; var sp := Game.world.space(); var q := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.4; c.height = 1.6; q.shape = c; q.collision_mask = 1
	var free := 0; var bad := 0; var steep := 0; var who := {}
	for y in l.GN:
		for x in l.GN:
			var i := Vector2i(x, y); if l.grid.is_point_solid(i): continue
			var p := l.grid.get_point_position(i); if p.length() > l.R - 1.0: continue
			free += 1; var h := l.height(p.x, p.y); var g := maxf(absf(l.height(p.x + 0.4, p.y) - l.height(p.x - 0.4, p.y)), absf(l.height(p.x, p.y + 0.4) - l.height(p.x, p.y - 0.4))) / 0.8
			if g > 1.28: steep += 1
			q.transform = Transform3D(Basis(), Vector3(p.x, h + 1.45, p.y))
			for r in sp.intersect_shape(q, 2):
				var n: Node = r.collider; if n.name.begins_with("Ground") or n.has_meta("ground"): continue
				bad += 1; var k := "%s/%s" % [n.get_parent().name, n.name]; k = k.rstrip("0123456789@"); who[k] = int(who.get(k, 0)) + 1; break
	var lost := []; var a: Vector2 = Vector2(Game.world.me.global_position.x, Game.world.me.global_position.z)
	for k: String in l.pois: for p: Variant in (l.pois[k] if l.pois[k] is Array else [l.pois[k]]): if p is Vector2: var w := l.path(a, p); if w.size() == 0 or w[-1].distance_to(p) > 4.0: lost.append([k, p.round(), w[-1].distance_to(p) if w.size() > 0 else -1.0])
	for th in Game.world.things: var p := Vector2(th.global_position.x, th.global_position.z); var w := l.path(a, p); if w.size() == 0 or w[-1].distance_to(p) > 4.5: if th.kind != "urn": lost.append([th.key, p.round(), w[-1].distance_to(p) if w.size() > 0 else -1.0])
	print("ЯМЫ %d клеток из %d, подъёмов %d" % [l.pockets, l.GN * l.GN, l.ramps]); print("NAV %s свободно %d, не пройти %d (%.1f%%), круто %d, виновники %s, недостижимы %s" % [Game.world.desc.biome, free, bad, 100.0 * bad / maxi(free, 1), steep, who, lost])
## Пройти побочное дело так, как это сделал бы игрок: начать, выполнить, дождаться награды.
func _deed(k: String) -> void:
	var w := Game.world; var D: Deeds = w.deeds; var pl := w.me; var d := {}
	for q: Dictionary in D.list: if q.k == k: d = q
	if d.is_empty(): print("ДЕЛО %s: на этой земле нет" % k); return
	pl.global_position = w.level.at(d.p) + Vector3(0, 0.3, 0); var l0 := w.loots.size(); await get_tree().create_timer(0.5).timeout
	if k == "star": D._star_at = 0.0
	else: D.used(1, ("stone#%d#0" if k == "choir" else k + "#%d") % int(d.id), pl.global_position)
	for i in 160:
		await get_tree().create_timer(0.4).timeout
		if int(d.st) >= 3: break
		if i == 5 and Game.world.me: _shot(OS.get_environment("TRI_SHOTS").path_join("deed_%s.png" % k))
		match k:
			"race": if (d.ex as Array).size() > int(d.n): pl.global_position = d.ex[int(d.n)]
			"tir": for e: Enemy in w.elist.duplicate(): if e.type == "target" and not e.dead: e.damage(9999.0, 1, {}, Vector3.ZERO); break
			"kurgan": if D._prince and i > 8: D._prince.damage(99999.0, 1, {}, Vector3.ZERO)
			"star": if is_instance_valid(D._star) and i > 10: D._star.damage(99999.0, 1, {}, Vector3.ZERO)
			"choir": if int(d.st) == 2 and not D.showing(int(d.id)): D.used(1, "stone#%d#%d" % [int(d.id), int(d.ex[D._pos])], pl.global_position)
	await get_tree().create_timer(1.5).timeout; print("ДЕЛО %s: итог %d, добычи прибыло %d" % [k, int(d.st), w.loots.size() - l0])
