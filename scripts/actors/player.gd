class_name Player
extends Hero
## Мой чур: движение, камера, оружие в руках, заговоры, раны.
const GRAV := 21.0
var st: RunState
var cam: Camera3D
var vm: Node3D                ## всё, что в руках
var gm: Node3D                ## модель оружия
var g := {}                   ## суставы оружия
var arm_r: Node3D
var arm_l: Node3D
var fpm: ShaderMaterial
var active := false
var inp := {"mv": Vector2.ZERO, "jump": false, "jump_h": false, "dash": false, "fire": false, "fire_p": false, "aim": false, "reload": false, "s1": false, "s2": false, "abil": false, "use": false, "use_p": false}
var _prev := Vector3.ZERO
var _cur := Vector3.ZERO
var coyote := 0.0
var jbuf := 0.0
var jumps := 0
var dashes := 1
var dash_cd := 0.0
var dash_t := 0.0
var dash_d := Vector3.ZERO
var inv := 0.0
var fcd := 0.0
var fbuf := 0.0
var rel := -1.0               ## ход перезарядки в секундах, -1 нет
var rel_t := 1.0
var first := false
var combo := 0
var spin_up := 0.0
var acd := 0.0
var eagle := 0.0
var fury := 0.0                ## клич или волчья шкура: урон больше
var fury_n := 0.2
var fury_run := 0.0
var brew := 0.0                ## кипучее слово: заговоры зреют вдвое быстрее
var wolf := 0.0                ## волчья шкура: удары лечат
var veil := 0.0                ## отвод глаз: не видят и не ранят
var haste := 0.0
var slow_t := 0.0
var burn_t := 0.0
var since_hurt := 9.0
var spell_row := 0
var ads := 0.0
var swap := 0.0
var rec := Vector3.ZERO       ## отдача в руках: назад, вверх, крен
var rec_v := Vector3.ZERO
var cam_kick := 0.0
var trauma := 0.0
var bob := 0.0
var sway := Vector2.ZERO
var tilt := 0.0
var land := 0.0
var swing := 0.0
var swing_side := 1.0
var block_t := 0.0
var orb_n: Array[Node3D] = []
var _tick := 0.0
var _crow := 0.0
var _wisp := 0.0
var _perun := 0.0
var _orb_hit := {}
var _once := {}
var use_t: Node3D             ## вещь или добыча под рукой
var use_h: Hero
var hold := 0.0
var spec := 0
var mount_lock := 0.0
var _step := 0.0
var _lava := 0.0
var _rot := Vector2.ZERO

func _process(dt: float) -> void: _frame(minf(dt, 0.06))

func build() -> void:
	st = Game.me; collision_layer = 2; collision_mask = 1; floor_max_angle = deg_to_rad(55.0); floor_snap_length = 0.45; var cs := CollisionShape3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.38; c.height = 1.75; cs.shape = c; cs.position.y = 0.88; add_child(cs)
	cls = st.cls; hname = Net.players[peer].name; cam = Camera3D.new(); cam.top_level = true; cam.near = 0.04; cam.far = 420.0; add_child(cam); cam.current = true; fpm = ShaderMaterial.new(); fpm.shader = load("res://shaders/char_fp.gdshader"); fpm.set_shader_parameter("detail_tex", load("res://assets/textures/detail.png")); fpm.set_shader_parameter("noise_tex", Vfx.noise)
	vm = Node3D.new(); cam.add_child(vm); var vl := OmniLight3D.new(); vl.light_color = Color("ffe6c8"); vl.light_energy = 0.9; vl.omni_range = 2.2; vl.light_cull_mask = 1 << 10; vl.light_volumetric_fog_energy = 0.0; vl.position = Vector3(-0.35, 0.45, 0.25); cam.add_child(vl); arm_r = Models.inst("fp_arm_r", fpm); arm_l = Models.inst("fp_arm_l", fpm); vm.add_child(arm_r); vm.add_child(arm_l); refresh_info(); equip(); _prev = global_position; _cur = _prev; dashes = max_dash(); refresh_orbs()
func refresh_info() -> void:
	var i: Dictionary = Net.players.get(peer, {})
	if i.is_empty(): return
	hname = i.name
	if w.desc.kind == "hub" and (st.cls != i.cls or st.weapons[0].id != i.w): Game.me = RunState.new(); st = Game.me; st.setup(i.cls); cls = i.cls; if vm: equip()
	for m in Models.meshes(vm) if vm else []: m.set_instance_shader_parameter("paint_a", Color(i.pa)); m.set_instance_shader_parameter("paint_b", Color(i.pb))
	_fp_skin(); _reskin()
## Свои руки и оружие у глаз.
func _fp_skin() -> void:
	for q: Node3D in [arm_r, arm_l]: if q: Skins.dress(q, Skins.of(peer, "h"))
	if gm: Skins.dress(gm, Skins.of(peer, "g", gun))
func max_dash() -> int: return 1 + int(st.s("dash"))

func equip() -> void:
	if gm: gm.queue_free()
	gun = st.weapons[st.cur].id; gm = Models.inst(Data.WEAPONS[gun].model, fpm); vm.add_child(gm); g = {}; _collect(gm); swap = 1.0; rel = -1.0; fcd = 0.25; combo = 0; spin_up = 0.0
	arm_r.visible = gun != "gusli" or true; arm_l.visible = g.has("grip_l") and not melee_gun(); draw = 0.0
	if g.has("grip_l"): arm_l.position = g.grip_l.position
	var i: Dictionary = Net.players[peer]
	for m in Models.meshes(vm): m.set_instance_shader_parameter("paint_a", Color(i.pa)); m.set_instance_shader_parameter("paint_b", Color(i.pb)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.layers = 1 << 10
	_fp_skin()
	if st.ammo[st.cur] <= 0 and st.mag(st.cur) > 0: st.ammo[st.cur] = st.mag(st.cur) if w.desc.kind == "hub" else 0
	Sfx.play("swap", -6.0)
func _collect(n: Node) -> void:
	for c in n.get_children():
		if c is Node3D: g[String(c.name)] = c; c.set_meta("r", (c as Node3D).position)
		_collect(c)

# ---------- Ввод ----------
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not dead:
		if Game.ui.wheel.on: Game.ui.wheel.push(e.relative); return
		var s: float = 0.0022 * float(Save.opt("sens")) * lerpf(1.0, clampf(float(st.w().ads_fov) / 80.0, 0.3, 1.0), ads); turn(-e.relative.x * s, -e.relative.y * s * (-1.0 if Save.opt("invert") else 1.0)); sway += e.relative * 0.0006
func turn(dx: float, dy: float) -> void:
	if emo != "": _orb += Vector2(dx, dy); _orb.y = clampf(_orb.y, -0.9, 0.5); return
	yaw = wrapf(yaw + dx, -PI, PI); pitch = clampf(pitch + dy, -1.5, 1.5)

func _read() -> void:
	if Game.bot: return
	var free: bool = active and not Game.ui.blocking()
	inp.mv = Input.get_vector("move_l", "move_r", "move_f", "move_b") if free else Vector2.ZERO
	for q: Array in [["jump_h", "jump"], ["fire", "fire"], ["aim", "aim"], ["use", "use"]]: inp[q[0]] = free and Input.is_action_pressed(q[1])
	for q: Array in [["jump", "jump"], ["dash", "dash"], ["fire_p", "fire"], ["reload", "reload"], ["s1", "spell1"], ["s2", "spell2"], ["abil", "ability"], ["use_p", "use"]]: inp[q[0]] = free and Input.is_action_just_pressed(q[1])
	if free and Game.ui.wheel.on: for k: String in ["fire", "fire_p", "aim"]: inp[k] = false
	if not free or Game.ui.wheel.on: return
	var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if j.length() > 0.15: var dt := get_process_delta_time(); var c := j * j.length() * 3.4 * float(Save.opt("sens")) * lerpf(1.0, 0.5, ads) * dt; turn(-c.x, -c.y * 0.8 * (-1.0 if Save.opt("invert") else 1.0)); _assist(dt)
	if Input.is_action_just_pressed("w1"): switch_to(0)
	if Input.is_action_just_pressed("w2"): switch_to(1)
	if Input.is_action_just_pressed("swap"): switch_to(1 - st.cur)
	if Input.is_action_just_pressed("mount"): toggle_mount()
	if Input.is_action_just_pressed("potion"): drink()
	if Input.is_action_just_pressed("diva"): diva()
	if Input.is_action_just_pressed("ping"): _ping()
func _input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and active and not Game.ui.blocking()): return
	if Game.ui.hud.big_map: Game.ui.hud.sheet.scale_by(1.3 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.3)
	else: switch_to(1 - st.cur)
## Мягкая помощь геймпаду: прицел чуть липнет к врагу.
func _assist(dt: float) -> void:
	var e := w.nearest(cam.global_position, 40.0, false, look(), 0.985)
	if e: var l := cam.global_transform.affine_inverse() * e.aim_point(); turn(clampf(-l.x / maxf(-l.z, 1.0), -0.1, 0.1) * dt * 2.5, clampf(l.y / maxf(-l.z, 1.0), -0.1, 0.1) * dt * 2.0)
func switch_to(i: int) -> void:
	if i == st.cur or i >= st.weapons.size() or i < 0 or not ok(): return
	st.cur = i; equip()
func look() -> Vector3: return Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch + cam_kick) * Vector3.FORWARD
func eye() -> Vector3: return global_position + Vector3(0, 1.62, 0)

# ---------- Движение ----------
var _pit := 0.0
## Из глухой ямы героя вытаскивает Чур: пешком оттуда не выбраться.
func _haul() -> void:
	_pit = 0.0; var c := w.level._near(w.level.cell(Vector2(global_position.x, global_position.z)), 40); if c.x < 0: return
	Vfx.burst("magic", eye(), Color("ffd98a"), 1.4); global_position = w.level.at(w.level.grid.get_point_position(c), 0.4); velocity = Vector3.ZERO; _cur = global_position; _prev = _cur
	Vfx.ring(global_position, 3.0, Color("ffd98a"), 0.6); Sfx.play("phoenix", -8.0, 1.3); Game.ui.toast("Чур вытащил вас из ямы")
func _physics_process(dt: float) -> void:
	if w == null or not active: return
	_prev = _cur; var mv: Vector2 = inp.mv if ok() else Vector2.ZERO; var dir := Basis(Vector3.UP, yaw) * Vector3(mv.x, 0, mv.y); var sp := st.speed() * w.level.sky.run() * (1.0 + haste * 0.01 + (fury_run if fury > 0.0 else 0.0) + (0.3 if veil > 0.0 else 0.0)) * (0.62 if slow_t > 0.0 else 1.0) * (2.05 if mounted else 1.0) * (0.86 if carry != "" else 1.0) * (1.35 if boots > 0.0 else 1.0) * (1.15 if song > 0.0 else 1.0) * (1.0 - 0.32 * spin_up if gun == "kartech" else 1.0) * (1.0 - 0.25 * draw) * lerpf(1.0, 0.72, ads); var was := velocity.y
	var deep := w.level.water_y > -50.0 and global_position.y < w.level.water_y - 0.55
	if deep and not mounted: sp *= 0.72
	ground = is_on_floor(); coyote = 0.13 if ground else maxf(coyote - dt, 0.0); jbuf = maxf(jbuf - dt, 0.0)
	if ground: jumps = int(st.s("jumps"))
	if dash_t > 0.0:
		dash_t -= dt; velocity = dash_d * 23.0; velocity.y = maxf(velocity.y, -1.0)
		if dash_t <= 0.0: velocity *= 0.45
	else:
		var hv := Vector3(velocity.x, 0, velocity.z); hv = hv.move_toward(dir * sp, dt * ((70.0 if mv != Vector2.ZERO else 55.0) if ground else 24.0)); velocity.x = hv.x; velocity.z = hv.z
		if mounted and w.deeds and w.deeds.racing(): velocity.y = move_toward(velocity.y, 8.5 if inp.jump_h else -6.5, dt * 26.0) # в гонке ступа летает по-настоящему
		elif not ground: velocity.y = maxf(velocity.y - GRAV * dt * (1.25 if velocity.y < 0.0 or not inp.jump_h else 1.0), -45.0)
		if jbuf > 0.0 and ok():
			if coyote > 0.0: jbuf = 0.0; coyote = 0.0; velocity.y = 8.1; Sfx.play("jump", -10.0)
			elif jumps > 0: jumps -= 1; jbuf = 0.0; velocity.y = 8.4; Sfx.play("jump", -6.0, 1.25); Vfx.ring(global_position, 1.4, Color("cfe8ff"), 0.3)
	for e in w.elist: # сквозь врагов не пройти
		if e.dead or e.hidden or e.def.ai == "flyer" or dash_t > 0.0: continue
		var q := global_position - e.global_position; if absf(q.y) > e.hgt: continue
		q.y = 0; var m := e.rad + 0.72; var l := q.length(); if l < m and l > 0.01: velocity += q / l * (m - l) * 60.0 * dt * 6.0
	move_and_slide(); _cur = global_position
	if is_on_floor() and not ground and was < -7.0: land = clampf(-was / 26.0, 0.0, 1.0); Sfx.play("land", -8.0 + land * 8.0); if was < -13.0: Vfx.burst("dust", global_position, Color("8a7a66"), 0.8)
	if is_on_floor() and not ground and st.t("slam") and was < -8.0 and not mounted: Vfx.ring(global_position, 4.0, Color("ffcf8a"), 0.35); Net.req("area", [global_position + Vector3(0, 0.5, 0), 3.8, st.tv("slam") * (1.0 + st.s("dmg")) * clampf(-was / 11.0, 0.8, 1.6), {}, 9.0])
	_pit = _pit + dt if ground and w.level.in_pit(Vector2(global_position.x, global_position.z)) else maxf(_pit - dt * 0.5, 0.0)
	if _pit > 5.0 and _pit - dt <= 5.0: Game.ui.toast("Не выбраться? Удерживайте %s: Чур вытащит" % Controls.label("use"))
	if global_position.y < -30.0 or global_position.y < w.level.height(global_position.x, global_position.z) - 3.0: global_position = w.level.at(Vector2(global_position.x, global_position.z).limit_length(w.level.R), 0.5); velocity = Vector3.ZERO; _cur = global_position; _prev = _cur
	if w.level.lava_y > -50.0 and global_position.y < w.level.lava_y + 0.25 and ok(): velocity.y = 11.5; hurt(16.0, global_position, {"dot": 1, "burn": 1.0}); Vfx.burst("fire", global_position, Color("ff6a1e"), 1.2); Sfx.play("lava")
	var v2 := Vector2(velocity.x, velocity.z).length()
	if ground and v2 > 2.0 and not mounted: _step += v2 * dt; if _step > 2.5: _step = 0.0; Sfx.play("step_water" if deep else ("step_snow" if w.desc.biome == "koschei" else "step"), -15.0, 1.0, 0.12)

func toggle_mount() -> void:
	if mounted: set_mount(false); return
	if carry != "": Game.ui.toast("С углём в руках в ступу не сесть"); return
	if mount_lock > 0.0 or not ok(): Game.ui.toast("Ступа ещё не готова"); return
	set_mount(true); rel = -1.0
func carry_drop() -> void:
	if carry == "": return
	Net.req("use", ["drop", global_position]); Net.ev("hero", ["uncarry"])
## Злыдень вышиб гроши из-за пазухи: они рядом, их можно подобрать.
func drop_gold(n: int) -> void:
	n = mini(n, st.gold); if n <= 0: return
	st.gold -= n; w.spill(global_position + Vector3(0, 1.2, 0), n, 4)
func set_mount(on: bool) -> void:
	if on == mounted: return
	if on: talk("stupa", 0.4)
	mounted = on; Sfx.play("mount", -3.0); vm.visible = not on; Vfx.burst("smoke", global_position, Color("b8c8d8"), 0.8)
	if on and stupa == null: _stupa()
	if stupa: stupa.visible = on

# ---------- Кадр ----------
func _frame(dt: float) -> void:
	if w == null or cam == null: return
	_read(); _timers(dt)
	if ok() and active: _act(dt)
	elif down: _bleeding(dt)
	_camera(dt); _view(dt); hpr = st.hp / st.max_hp(); bar = st.barrier; lvl = st.level; aiming = ads > 0.5; _find_use(dt)
	for k: String in ["jump", "dash", "fire_p", "reload", "s1", "s2", "abil", "use_p"]: if Game.bot: inp[k] = false

func _timers(dt: float) -> void:
	fcd -= dt; fbuf -= dt; inv -= dt; acd = maxf(acd - dt, 0.0); eagle = maxf(eagle - dt, 0.0); fury = maxf(fury - dt, 0.0); brew = maxf(brew - dt, 0.0); veil = maxf(veil - dt, 0.0); wolf = maxf(wolf - dt, 0.0); slow_t = maxf(slow_t - dt, 0.0); boots = maxf(boots - dt, 0.0); song = maxf(song - dt, 0.0); mead = maxf(mead - dt, 0.0); sneak = maxf(sneak - dt, 0.0); lunge = maxf(lunge - dt, 0.0); since_hurt += dt; mount_lock = maxf(mount_lock - dt, 0.0); _perun -= dt; haste = move_toward(haste, 0.0, dt * (0.0 if _hst > 0.0 else 40.0)); _hst -= dt
	for i in 2: st.scd[i] = maxf(float(st.scd[i]) - dt * (2.0 if brew > 0.0 else 1.0), 0.0)
	if dashes < max_dash(): dash_cd += dt / 2.5; if dash_cd >= 1.0: dash_cd = 0.0; dashes += 1
	if not ok(): return
	_mutter(dt)
	if burn_t > 0.0: burn_t -= dt; _raw_hurt(5.0 * w_mult() * dt)
	heal(minf(st.s("regen"), 3.0) * dt * (1.0 if since_hurt > 5.0 else 0.25), true); if since_hurt > 6.0 and st.hp < st.max_hp() * 0.5: st.hp = minf(st.hp + st.max_hp() * 0.014 * dt, st.max_hp() * 0.5) # передышка: отбежал и отдышался до половины
	_sip = minf(_sip + st.max_hp() * 0.008 * dt, st.max_hp() * 0.02); _veil_cd -= dt; streak_t -= dt; if streak_t <= 0.0: streak = 0
	if since_hurt > (3.5 if st.lv("ward") > 2 else 7.0) and st.barrier < st.max_barrier(): st.barrier = minf(st.barrier + 12.0 * dt, st.max_barrier())
	if w.desc.kind != "hub": _trinkets(dt)
var _hst := 0.0
var _veil_cd := 0.0
var streak := 0                ## убийств подряд с турьим рогом
var streak_t := 0.0
var shot_n := 0                ## счёт выстрелов: пятый и десятый особенные
var _met := {}                 ## кого уже били
var _fell := 0.0
var _stood := false            ## сердце дуба уже спасло на этой земле
var _was_carry := false
var _heat := 0.0
func w_mult() -> float: return Data.enemy_dmg_mult(Game.ed(), int(w.desc.heat), 1)

func _act(dt: float) -> void:
	for i in st.weapons.size():
		var wp: Dictionary = st.weapons[i]; if float(wp.get("cool", 0.0)) <= 0.0: continue
		wp.cool = float(wp.cool) - dt
		if float(wp.cool) <= 0.0: st.ammo[i] = 1; Game.ui.toast("Палка потеплела"); Sfx.play("reload3", -4.0, 0.7)
	if inp.jump: jbuf = 0.13
	if carry != "":
		if inp.fire_p or inp.s1 or inp.s2 or inp.abil or inp.dash: carry_drop()
		vm.visible = false; _was_carry = true; _heat -= dt
		if _heat <= 0.0: # живой уголь жжёт и теснит всех вокруг несущего
			_heat = 0.6; Net.req("area", [global_position + Vector3(0, 0.9, 0), 4.6, 17.0 * Data.enemy_hp_mult(Game.ed(), 1, 0), {"fire": 14.0}, 5.0]); Vfx.ring(global_position, 4.4, Color("ff8a3a"), 0.45); Vfx.burst("fire", global_position + Vector3(0, 1.2, 0) + look() * 0.7, Color("ffb03a"), 0.5)
		return
	if _was_carry: _was_carry = false; vm.visible = true; swap = 1.0
	if inp.dash and dashes > 0 and dash_t <= 0.0: _dash()
	if inp.fire_p: fbuf = 0.16
	if mounted:
		if inp.fire_p or inp.s1 or inp.s2 or inp.abil: set_mount(false); fcd = 0.25
		return
	var d := st.w(); swap = move_toward(swap, 0.0, dt * 4.5); var melee: bool = d.mode == "melee"
	ads = move_toward(ads, 1.0 if inp.aim and rel < 0.0 and swap <= 0.1 else 0.0, dt * 7.0); block_t = block_t + dt if melee and inp.aim else 0.0
	if inp.reload and rel < 0.0 and st.ammo[st.cur] < st.mag(st.cur): _reload()
	if rel >= 0.0:
		var o := rel; rel += dt
		if o < rel_t * 0.55 and rel >= rel_t * 0.55: Sfx.play("reload2", -4.0)
		if rel >= rel_t:
			rel = -1.0; st.ammo[st.cur] = st.mag(st.cur); first = true; Sfx.play("reload3", -3.0)
			if st.t("reload_nova"): var p := global_position + Vector3(0, 0.8, 0); Vfx.ring(p, 5.5, Color("ffe08a"), 0.45); Sfx.play("bells"); Net.req("area", [p, 5.0 * st.area(), st.tv("reload_nova") * (1.0 + st.s("dmg")), {}, 8.0])
	var want: bool = inp.fire if d.auto else fbuf > 0.0
	if gun == "gusli" or d.has("spin"): spin_up = move_toward(spin_up, 1.0 if inp.fire and rel < 0.0 else 0.0, dt * ((0.35 if gun == "gusli" else 0.8) if inp.fire else 1.2))
	if d.mode == "bow":
		want = false
		if fcd <= 0.0 and swap <= 0.15 and dash_t <= 0.0:
			if inp.fire:
				if draw <= 0.0: Sfx.play("bow_draw", -6.0)
				draw = minf(draw + dt * st.rate(_hs()) * 1.1, 1.0)
			elif draw > 0.15: _fire(d); draw = 0.0
			else: draw = 0.0
		if inp.reload: draw = 0.0
	if want and fcd <= 0.0 and rel < 0.0 and swap <= 0.15 and dash_t <= 0.0 and not (melee and inp.aim):
		if d.has("one"):
			fbuf = 0.0; if st.ammo[st.cur] > 0: _stick(d)
			else: Sfx.play("swing", -8.0, 1.3); rec_v += Vector3(2.0, 1.0, 0); fcd = 0.45; if w.time > _dry: _dry = w.time + 4.0; Game.ui.toast(["Палка молчит", "Просто палка", "Палка думает"][randi() % 3])
		elif st.mag(st.cur) > 0 and st.ammo[st.cur] <= 0: _reload()
		else: fbuf = 0.0; _fire(d)
	if st.mag(st.cur) > 0 and st.ammo[st.cur] <= 0 and rel < 0.0 and fcd <= -0.12: _reload()
	if inp.s1: say(0)
	if inp.s2: say(1)
	if inp.abil and acd <= 0.0: _ability()

func _hs() -> float: return haste * 0.01 + (0.1 if song > 0.0 else 0.0)
## Сапоги-скороходы: дальняя точка прыжка по земле, без стен и пропастей.
func blink_to(reach: float) -> Vector3:
	var d := look(); d.y = 0; d = d.normalized(); var best := global_position; var p := best
	for i in 28:
		p = best + d * reach / 28.0; p.y = w.level.height(p.x, p.z)
		if not w.level.walkable(Vector2(p.x, p.z)) or p.y - best.y > 1.0 or w.ray(best + Vector3(0, 1.0, 0), p + Vector3(0, 1.0, 0) + d * 0.5): break
		best = p
	return best
func blink(p: Vector3) -> void:
	global_position = p + Vector3(0, 0.05, 0); _prev = global_position; _cur = global_position; velocity = Vector3(look().x, 0, look().z) * 8.0; boots = 4.0; inv = maxf(inv, 0.4); trauma = minf(trauma + 0.25, 0.8); Vfx.burst("spark", p + Vector3(0, 0.8, 0), Color("9fd8ff"), 1.4)
func _dash() -> void:
	dashes -= 1; lunge = 2.5; dash_t = 0.17; inv = 0.27; var mv: Vector2 = inp.mv; dash_d = (Basis(Vector3.UP, yaw) * Vector3(mv.x, 0, mv.y)).normalized() if mv.length() > 0.2 else -Vector3(sin(yaw), 0, cos(yaw)); Sfx.play("dash", -4.0); trauma = minf(trauma + 0.12, 1.0); Vfx.burst("dust", global_position, Color("a8b8c0"), 0.7)
	if st.t("dash_push"): Vfx.ring(global_position, 2.6, Color("e8d8a8"), 0.3); Net.req("area", [global_position + dash_d * 1.6 + Vector3(0, 0.8, 0), 2.8, st.tv("dash_push") * (1.0 + st.s("dmg")), {}, 11.0])
	if st.t("dash_frost"): var p := global_position + dash_d * 2.0 + Vector3(0, 0.8, 0); Vfx.burst("frost", p, Color("a8ecff"), 1.4); Net.req("area", [p, 3.2, st.tv("dash_frost") * (1.0 + st.s("dmg")), {"frost": 40.0, "cold": 5 if "icestep" in st.syn else 2}, 2.0])
func _reload() -> void:
	if st.mag(st.cur) <= 0 or st.w().has("one"): return
	rel = 0.0; rel_t = st.reload_time(); Sfx.play("reload1", -4.0); if st.mag(st.cur) >= 3: talk("ammo", 0.13)

# ---------- Стрельба ----------
func muzzle() -> Vector3:
	if not g.has("muzzle"): return cam.global_position + look() * 0.6
	var l := cam.global_transform.affine_inverse() * (g.muzzle as Node3D).global_position; var f: float = _fs; return cam.global_transform * Vector3(l.x * f, l.y * f, l.z)
var _fs := 1.0
func _spread(deg: float) -> Vector3:
	var a := randf() * TAU; var r := tan(deg_to_rad(deg)) * sqrt(randf()); return (Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch + cam_kick) * Vector3(cos(a) * r, sin(a) * r, -1.0)).normalized()

## Раз в год и палка стреляет: один заряд, один снаряд, и первого, в кого он попал, больше нет. Вожак теряет восьмую часть здоровья.
var _dry := 0.0
func _stick(d: Dictionary) -> void:
	st.ammo[st.cur] = 0; (st.weapons[st.cur] as Dictionary).cool = float(d.one); fcd = 0.8; loud_t = w.time; shot_n += 1
	var from := cam.global_position; var mz := muzzle(); var dir := _spread(0.0); var c := w.cast(from, dir, float(d.range)); var col := gun_col(gun); w.smash_line(from, c.end)
	for i in 3: Vfx.tracer(mz, c.end, [Color("fff6d8"), col, col][i], [0.12, 0.3, 0.55][i], [0.7, 0.45, 0.25][i])
	Vfx.flare("p_muzzle", mz + dir * 0.1, col, 1.5, 0.09, 1.8); Vfx.light(mz, col, 5.0, 16.0, 0.2); Vfx.burst("chip", mz, Color("7a6248"), 1.4, dir); Vfx.burst("bigsmoke", mz + dir * 0.8, Color("8a8478"), 0.35); Vfx.ring(global_position + Vector3(0, 0.1, 0), 3.4, Color("e8d8a8"), 0.35)
	if c.hits.size() > 0:
		var h: Dictionary = c.hits[0]; var e: Enemy = h.e; var big_one := e.is_boss(); Vfx.explosion(h.pos, 3.0 if not big_one else 5.0, col, false); Sfx.at("boom", h.pos, 2.0, 0.8); Game.ui.hud.hitmark(true, false)
		w.deal(e, 0.0 if big_one and e.immune else (e.max_hp * 0.125 if big_one else maxf(e.hp, 1.0)), true, {} if big_one else {"slay": 1}, dir * float(d.knock), h.pos)
	elif c.wall: Vfx.explosion(c.wall.position, 1.8, col, false); Sfx.at("boom", c.wall.position, -2.0, 1.1)
	Net.ev_fast("shot", [gun, [c.end]]); Sfx.play("w_palka", 2.0); var k := float(d.kick); rec_v += Vector3(k * 0.55, k * 0.5, randf_range(-3.0, 3.0)); cam_kick += deg_to_rad(k) * 0.25; trauma = minf(trauma + 0.5, 0.9); _anim_fire(); velocity -= dir * Vector3(5.0, 2.0, 5.0)
	w.later(0.55, func() -> void: var k0: bool = Game.run.get("stick", false) and randf() < 0.45; Game.run.stick = true; _said = -9.0; talk("stick2" if k0 else "stick"))

func _fire(d: Dictionary) -> void:
	var rate := st.rate(_hs() + (spin_up * 0.5 if gun == "gusli" else 0.0)); if d.has("spin"): rate *= 1.0 + float(d.spin) * spin_up
	if d.mode == "bow": rate = 5.0
	fcd = maxf(fcd, -0.02) + 1.0 / rate; var mode := String(d.mode)
	loud_t = w.time
	if mode == "melee": _slash(d); return
	var last := false
	if st.mag(st.cur) > 0:
		if not (st.t("save_ammo") and randf() * 100.0 < st.tv("save_ammo")): st.ammo[st.cur] -= 1
		last = st.ammo[st.cur] == 0
	shot_n += 1
	var o := {"src": "gun", "headmul": float(d.get("headmul", 2.0)), "first": first, "fall": d.fall, "crit": 1.0 if last and gun == "samopal" else 0.0}; first = false; var dmg := float(d.dmg) * st.w_mult(); var spread := float(d.spread) * lerpf(1.0, 0.45 if mode != "pellet" else 0.72, ads) * (1.25 if not ground else 1.0); var from := cam.global_position; var mz := muzzle(); var col := gun_col(gun); var ends := []; var pierce := int(d.get("pierce", 0)) + int(st.wmod("w_pierce")); if st.t("tenth") and shot_n % (7 if "chips" in st.syn else 10) == 0: dmg *= 1.0 + st.tv("tenth") * 0.01; Vfx.flare("p_soft", mz, Color("ffd98a"), 0.8, 0.12, 2.0)
	if st.t("fifth") and shot_n % 5 == 0 and mode != "stream" or mode == "stream" and st.t("fifth") and shot_n % 25 == 0: _fifth(mz, dmg * (int(d.pellets) if mode == "pellet" else 1) * st.tv("fifth") * 0.01)
	var reps := 3 if st.t("split") and randf() * 100.0 < st.tv("split") else 1
	match mode:
		"hitscan", "pellet":
			for i in int(d.pellets) * reps:
				var dir := _spread(spread if i < int(d.pellets) or mode == "pellet" else spread + 2.5); var c := w.cast(from, dir, float(d.range), 0.0, pierce); ends.append(c.end); w.smash_line(from, c.end)
				for hi in c.hits.size(): var h: Dictionary = c.hits[hi]; hit(h.e, dmg, o.merged({"nth": hi, "head": h.head, "part": h.part, "pos": h.pos, "dir": dir, "dist": h.d, "push": float(d.knock) * (1.0 if mode == "hitscan" else 0.45)}, true))
				if c.wall: Vfx.burst("chip", c.wall.position, Color("a89a88"), 0.6, c.wall.normal); if i < 2: Vfx.burst("spark", c.wall.position, col, 0.4, c.wall.normal)
				Vfx.tracer(mz, c.end, col, 0.035 if mode == "pellet" else 0.07, 0.07 if mode == "pellet" else 0.13)
			if gun == "fuzeya": Vfx.tracer(mz, ends[0], Color("9fe6ff"), 0.22, 0.35); Vfx.burst("frost", mz + look() * 1.2, col, 0.5)
			if d.has("arcs"): _arcs(mz, ends[0], int(d.arcs), dmg * 0.45, col)
		"chain":
			var e := w.nearest(from, float(d.range), true, look(), 0.9); var p := mz
			if e == null: ends.append(w.cast(_c(from), _spread(3.0), float(d.range)).end); Vfx.bolt(mz, ends[0], col, 0.05, 0.12)
			var seen := {}; var n := int(d.chain) + int(st.wmod("w_pierce"))
			while e and n > 0:
				seen[e.id] = true; var q := e.aim_point(); Vfx.bolt(p, q, col, 0.075, 0.14); ends.append(q); hit(e, dmg, o.merged({"head": false, "part": 0, "pos": q, "dir": (q - p).normalized(), "dist": from.distance_to(q), "push": 1.0}, true)); dmg *= 0.5; p = q; n -= 1; e = w.nearest(p, 5.5, true, Vector3.ZERO, 0.0, seen)
		"stream":
			var dir := _spread(3.0); ends.append(from + dir * 4.0); Vfx.burst("jet", mz + dir * 0.25, col, 1.0, dir); Vfx.burst("puff" if d.elem == "fire" else "frost", mz + dir * randf_range(3.0, 7.0), col, 1.6 if d.elem == "fire" else 0.6, dir); Vfx.light(mz + dir * 2.5, col, 1.5, 8.0, 0.12)
			var got := []
			for e in w.elist:
				if e.dead or e.hidden or e.friend(): continue
				var pt := e.near_point(from, dir); var q := pt - from; var l := q.length(); if l < float(d.range) + e.rad and (l < 1.6 or q.normalized().dot(dir) > 0.93 - e.rad * 0.06 / maxf(l, 1.0)): got.append([l, e, pt])
			got.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0]); var nn := 0
			for z: Array in got.slice(0, 7):
				var e: Enemy = z[1]; var pt: Vector3 = z[2]; var l: float = z[0]; if w.sees(from, pt): nn += 1; hit(e, dmg * (1.5 if e.is_boss() else 1.0), o.merged({"nth": 0 if e.is_boss() else nn - 1, "head": false, "part": 1 if e._shielded(dir) else 0, "pos": pt, "dir": dir, "dist": l, "push": 0.6}, true))
		_:
			for i in reps:
				var dir := _spread(spread + (3.0 if i > 0 else 0.0)); var aim: Vector3 = w.cast(from, dir, float(d.range)).end; var a := mz if from.distance_to(aim) > 2.5 else from + dir * 0.3; var v: Vector3 = (aim - a).normalized() * float(d.speed)
				if mode == "lob": v = dir * float(d.speed) + Vector3(0, 2.6, 0)
				if d.has("grav"): v.y += 1.6
				if mode == "bow": v *= lerpf(0.42, 1.0, draw)
				var s := make_shot(gun, a, v); s.dmg = dmg * (lerpf(0.3, 1.0, draw) if mode == "bow" else 1.0); s.pierce = pierce; s.blast *= st.area(); s.o.merge(o); s.o.push = float(d.knock)
				if mode == "disc": s.o.hops = int(d.bounce) + 1 + int(st.wmod("w_pierce"))
				if d.has("hops"): s.o.hops = int(d.hops) + int(st.wmod("w_pierce"))
				if mode == "bow" and draw >= 0.98: s.o.crit = 0.25
				w.shoot(s); if i == 0: ends.append(v)
	Net.ev_fast("shot", [gun, ends]); Sfx.play("w_" + String(d.sfx), -4.0 if mode in ["stream", "chain"] else -1.0, 1.0 + spin_up * 0.35, 0.04); if last and gun == "samopal": Sfx.play("last", -4.0)
	var k := float(d.kick); rec_v += Vector3(k * 0.55, k * 0.5, randf_range(-0.3, 0.3) * k); cam_kick += deg_to_rad(k) * 0.22 * lerpf(1.0, 0.75, ads); trauma = minf(trauma + k * 0.022, 0.6); _anim_fire()
	if mode != "stream": Vfx.flare("p_muzzle", mz + look() * 0.06, col, 0.34 + k * 0.04, 0.05, 1.6); Vfx.light(mz, col, 0.95 + k * 0.16, 7.0, 0.07); if mode in ["pellet", "lob", "hitscan"] and gun != "fuzeya": Vfx.burst("smoke", mz + look() * 0.3, Color("8a8a90"), 0.25)
func _c(v: Vector3) -> Vector3: return v

func _slash(d: Dictionary) -> void:
	combo = combo % 3 + 1; swing = 1.0; swing_side = -swing_side; var third := combo == 3; var ax := gun == "sekira"; var sc := gun == "kosa"
	Sfx.play("w_sword", -2.0, (1.0 if not third else 0.8) * (0.72 if ax else (0.88 if sc else 1.0))); Net.ev_fast("swing", []); var dir := look(); velocity += Vector3(dir.x, 0, dir.z) * (4.0 if ground else 1.5)
	var fl := Vector3(dir.x, 0, dir.z).normalized(); var c := {"sekira": Color("ffcf8a"), "kosa": Color("c77dff"), "shashka": Color("ffc8a8")}.get(gun, Color("ffe9b8")) as Color
	var strike := func() -> void:
		if not ok(): return
		var dmg := float(d.dmg) * st.w_mult() * (1.4 if third else 1.0); var from := eye(); var any := false; var rch := float(d.range) * (1.15 if third else 1.0); var arc := float(d.get("arc", 0.35)); if sc and third: arc = -2.0
		var dr := look(); Vfx.slash(from + fl * 0.35 - Vector3(0, 0.3, 0), yaw, rch * 0.85, c, swing_side, 0.75 if ax and combo != 2 else (0.05 if sc else 0.28), 0.24); var nn := 0; var near := w.elist.duplicate(); near.sort_custom(func(x: Enemy, y: Enemy) -> bool: return x.near(from) < y.near(from))
		for e: Enemy in near:
			if e.dead or e.hidden or e.friend(): continue
			var q := e.near_point(from, dr) - from; var l := q.length() - e.rad - (0.8 if e.is_boss() else 0.0)
			if l < rch and (l < 0.7 or q.normalized().dot(dr) > arc): any = true; nn += 1; hit(e, dmg * (1.2 if e.is_boss() else 1.0), {"nth": 0 if e.is_boss() else nn - 1, "src": "gun", "melee": true, "crit": 1.0 if third and gun == "shashka" else 0.0, "head": false, "part": 0, "pos": from + q.normalized() * minf(q.length(), rch), "dir": dr, "push": float(d.knock) * (1.8 if third else 1.0), "first": false})
		w.smash_area(from + dr * 1.2 - Vector3(0, 0.8, 0), 1.7)
		if any: trauma = minf(trauma + (0.26 if ax else 0.16), 0.6); Sfx.play("slash_hit", -3.0, 0.75 if ax else 1.0)
		if third and ax:
			var p := global_position + fl * 2.6; p.y = w.level.height(p.x, p.z) + 0.2; Net.ev_fast("boom", [p, 3.4, Color("ffb35a")]); Net.req("area", [p, 3.4 * st.area(), dmg * 0.4, {"stun": 0.6}, 9.0]); trauma = minf(trauma + 0.3, 0.8)
		elif third and gun == "kladenets":
			var s := Shot.new(); s.side = 0; s.pos = from + dr * 0.7; s.vel = dr * 26.0; s.life = 0.32; s.r = 1.0; s.pierce = 3; s.dmg = dmg * 0.4; s.o = {"src": "gun", "melee": true, "push": 4.0}; s.node = Spells._sickle(Color("ffe2a0"), 1.2); s.spin = Vector3(0, 0.01, 0); w.shoot(s); s.node.basis = Basis.looking_at(-dr if absf(dr.y) < 0.95 else Vector3.RIGHT) * Basis(Vector3.UP, -PI * 0.5)
	if ax: w.later(0.13, strike)
	else: strike.call()
## Перунница: искра перескакивает на соседей.
func _arcs(a: Vector3, b: Vector3, n: int, dmg: float, col: Color) -> void:
	Vfx.bolt(a, b, col, 0.12, 0.22, 0.03); Vfx.bolt(a, b, Color.WHITE, 0.05, 0.14, 0.05); var seen := {}; var p := b
	for i in n:
		var e := w.nearest(p, 6.0, true, Vector3.ZERO, 0.0, seen)
		if e == null: return
		seen[e.id] = true; var q := e.aim_point(); Vfx.bolt(p, q, col, 0.08, 0.2); hit(e, dmg, {"src": "gun", "pos": q, "dir": (q - p).normalized(), "push": 1.0}); p = q

## Звено Змеевой цепи: молния в ещё одного врага.
func _fifth(a: Vector3, dmg: float) -> void:
	var e := w.nearest(eye(), 14.0, true, look(), 0.5); if e: var q := e.aim_point(); Vfx.bolt(a, q, Color("a58bff"), 0.09, 0.2); hit(e, dmg, {"src": "item", "pos": q, "st": {"storm": 14.0}})

# ---------- Урон врагу ----------
## o: src, head, headmul, dist, fall, st, crit, first, melee, part, pos, dir, push
func hit(e: Enemy, base: float, o: Dictionary) -> void:
	if e.dead or e.friend(): return
	var gunny: bool = o.get("src", "") == "gun"; var m := 1.0 + st.s("dmg") + (st.s("melee") if o.get("melee", false) else 0.0)
	if st.t("full_dmg") and st.hp >= st.max_hp() * 0.9: m += st.tv("full_dmg") * 0.01
	if st.t("low_dmg") and st.hp < st.max_hp() * 0.4: m += st.tv("low_dmg") * 0.01
	if st.t("gold_dmg"): m += minf(st.gold / 100.0 * st.tv("gold_dmg"), 20.0 if "merchant" in st.syn else 10.0) * 0.01
	if st.t("opener") and not _met.has(e.id): m += st.tv("opener") * 0.01
	_met[e.id] = true; if streak > 0: m += st.tv("streak") * 0.01 * streak
	if st.t("cold_dmg") and e.status_bits() & 6: m += st.tv("cold_dmg") * 0.01
	if st.t("burn_dmg") and e.status_bits() & 1: m += st.tv("burn_dmg") * 0.01
	if st.t("air_dmg") and not ground: m += st.tv("air_dmg") * 0.01
	if st.t("wound"): m += st.tv("wound") * 0.1 * clampf(1.0 - st.hp / st.max_hp(), 0.0, 1.0)
	if st.lv("frost") > 1 and e.status_bits() & 6: m += 0.2
	if st.lv("blood") > 1 and st.hp < st.max_hp() * 0.5: m += 0.12
	if st.hp < st.max_hp() * 0.4: m += st.s("low")
	if st.hp >= st.max_hp() * 0.9: m += st.s("full")
	if not ground: m += st.s("air")
	m += st.s("still") if Vector2(velocity.x, velocity.z).length() < 1.0 else st.s("move")
	var ed := e.global_position.distance_to(global_position); if ed < 8.0 + e.rad: m += st.s("near")
	elif ed > 20.0: m += st.s("far")
	if fury > 0.0: m += fury_n
	if mead > 0.0: m += 0.08
	if sneak > 0.0 and o.get("src", "") != "spell": m += 0.33; sneak = 0.0; Game.ui.hud.word(e.head_pos() + Vector3(0, 0.6, 0), "Из пелены!", Color("c9a8ff"))
	if cls == "polyanica" and lunge > 0.0 and gunny: m += 0.25; lunge = 0.0
	if st.t("first_shot") and o.get("first", false): m += st.tv("first_shot") * 0.01
	if o.get("src", "") == "spell": m = 1.0
	elif not gunny: m = 1.0 + (m - 1.0) * 0.4 # умения и безделушки растут от прибавок к урону вполсилы
	m = maxf(m, 0.2) * w.om("pdmg")
	var d := base * m * Data.thin(int(o.get("nth", 0)))
	if e.is_boss(): d *= 1.0 + st.s("boss")
	elif e.elite != "": d *= 1.0 + st.s("elite")
	if o.has("dist") and o.has("fall"): var f: Vector2 = o.fall; d *= lerpf(1.0, 0.35, clampf((float(o.dist) - f.x) / maxf(f.y - f.x, 0.1), 0.0, 1.0))
	var part := int(o.get("part", 0)); var head: bool = o.get("head", false); if head: d *= float(o.get("headmul", 2.0)) * (1.0 + st.s("head"))
	if cls == "moroz" and e.status_bits() & 36: d *= 1.1
	d *= e.part_mul(part); var crit := gunny and randf() < st.crit() + float(o.get("crit", 0.0)) + (0.18 if eagle > 0.0 else 0.0)
	if crit: d *= st.crit_mult()
	var s: Dictionary = (o.get("st", {}) as Dictionary).duplicate(); for k: String in s: if k in Data.ELEM: s[k] = float(s[k]) * st.el(k)
	if gunny:
		var wd := st.w()
		for k: String in ["fire", "frost", "storm", "rot"]:
			var ch := st.s(k) + st.wmod("w_" + k) + (float(wd.echance) if wd.elem == k else 0.0); if ch > 0.0 and randf() < ch * (1.0 if gun != "pishal" else 0.35): s[k] = clampf(d, 3.0, 45.0) * st.el(k)
		if wd.elem == "frost" and (wd.mode != "stream" or randf() < 0.2): s.cold = 2 if wd.mode != "stream" else 1
	_long(s); if s.has("storm") and st.lv("storm") > 1 and _jolt <= 0.0: _hop_bolt(e, d * 0.35 + 6.0)
	if st.t("execute"): s.exec = st.tv("execute") * 0.01
	if e.is_boss() and e.immune: d = 0.0
	var pos: Vector3 = o.get("pos", e.aim_point()); w.deal(e, d, crit or head, s, (o.get("dir", Vector3.UP) as Vector3) * float(o.get("push", 0.0)), pos, part); Game.ui.hud.hitmark(crit or head, part == 1 or d <= 0.0)
	if gunny and gun == "ostroga": Vfx.tracer(muzzle(), pos, Color("d8c49a"), 0.03, 0.22)
	if part == 1: Vfx.burst("spark", pos, Color("ffe0a0"), 0.6); Sfx.play("clang", -8.0)
	elif o.has("quiet"): Vfx.burst("blood", pos, e.def.blood, 0.25); Sfx.play("hit", -19.0, 1.7, 0.2)
	else: Vfx.burst("blood", pos, e.def.blood, 0.55 if not head else 0.9, -(o.get("dir", Vector3.DOWN) as Vector3)); Sfx.play("crit" if crit or head else "hit", -9.0 if not head else -5.0, 1.0, 0.1)
	if wolf > 0.0: leech(d * 0.05)
	if gunny and st.steal() > 0.0: leech(d * st.steal() * (0.35 if gun in ["samovarka", "gusli", "stuzhemet", "kartech"] else 1.0))
	if gunny and st.w().has("leech"): leech(minf(d * float(st.w().leech), 6.0))
	if crit and st.t("crit_bolt") and _perun <= 0.0: _perun = 1.0; var p := e.global_position; var big := "tempest" in st.syn; Spells.strike(w, p, 1.1 if big else 0.7); Net.req("area", [p + Vector3(0, 0.6, 0), 5.2 if big else 2.6, st.tv("crit_bolt") * (1.25 if big else 1.0) * (1.0 + st.s("dmg")) * st.el("storm"), {"storm": 40.0}, 3.0])

## Наборы огня и яда меняют само горение и отраву: это считает хозяин врага.
func _long(s: Dictionary) -> void:
	if s.has("fire") and st.lv("fire") > 1: s.long = 1.0
	if s.has("rot") and st.lv("rot") > 1: s.deep = 1.0
var _jolt := 0.0
func _hop_bolt(e: Enemy, d: float) -> void:
	_jolt = 0.4; var best: Enemy = null; var bd := 8.0
	for q: Enemy in w.elist: if q != e and not q.dead and not q.hidden and not q.friend(): var l := q.global_position.distance_to(e.global_position); if l < bd: bd = l; best = q
	if best: Vfx.bolt(e.aim_point(), best.aim_point(), Color("b9a4ff"), 0.08, 0.2); hit(best, minf(d, 40.0), {"src": "item", "pos": best.aim_point()})

## Взрыв моего снаряда.
func blast(pos: Vector3, r: float, dmg: float, o: Dictionary) -> void:
	Net.ev_fast("boom", [pos, r, Color("ff9a3a")]); w.smash_area(pos, r); var gunny: bool = o.get("src", "") == "gun"; var m := 1.0 + (st.s("dmg") if gunny else 0.0); var s: Dictionary = (o.get("st", {}) as Dictionary).duplicate(); var crit := gunny and randf() < st.crit() + (0.18 if eagle > 0.0 else 0.0)
	if gunny: for k: String in ["fire", "frost", "storm", "rot"]: var ch := st.s(k) + st.wmod("w_" + k); if ch > 0.0 and randf() < ch: s[k] = minf(dmg * m, 45.0) * st.el(k)
	_long(s)
	Net.req("area", [pos, r, dmg * m * (st.crit_mult() if crit else 1.0), s, float(o.get("push", 8.0)) * 1.2])
	var q := global_position + Vector3(0, 0.8, 0) - pos; if gunny and q.length() < r: velocity += q.normalized() * 9.0 + Vector3(0, 4.0, 0)

func on_kill(e: Enemy) -> void:
	_chain = _chain + 1 if w.time - _chain_t < 2.4 else 1; _chain_t = w.time; _mute = maxf(_mute, 14.0)
	if _chain == 4: talk("combo", 0.65)
	elif e.elite != "" or e.big > 1.5: talk("kill", 0.45)
	else: talk("kill", 0.07)
	st.kills += 1; Game.ui.hud.killmark(e.elite != "" or e.is_boss()); Sfx.play("kill", -6.0)
	if cls == "volhv": leech(1.0)
	if st.t("kill_heal") and w.time > _fed: _fed = w.time + 0.5; leech(st.tv("kill_heal"))
	if st.t("kill_barrier"): st.barrier = minf(st.barrier + st.tv("kill_barrier"), st.max_barrier())
	if st.t("streak"): streak = mini(streak + 1, 5); streak_t = 4.0
	if st.t("burn_spread") and e.status_bits() & 1: var bp := e.center(); Vfx.burst("fire", bp, Color("ff8a2a"), 1.6); Net.req("area", [bp, 4.0, st.tv("burn_spread") * (1.0 + st.s("elem")), {"fire": 20.0}, 1.0])
	var b := e.status_bits(); var c := e.center()
	if b & 1 and st.lv("fire") > 2: Vfx.explosion(c, 4.0, Color("ff8a2a"), false); Net.req("area", [c, 4.0 * st.area(), 26.0 * st.el("fire"), {"fire": 20.0, "long": 1.0}, 5.0])
	if b & 6 and st.lv("frost") > 2: Vfx.burst("frost", c, Color("a8ecff"), 2.2); Vfx.ring(c, 4.0, Color("a8ecff"), 0.3); Net.req("area", [c, 4.0 * st.area(), 20.0 * st.el("frost"), {"frost": 24.0, "cold": 2}, 3.0])
	if b & 8 and st.lv("storm") > 2:
		var k := 0
		for q: Enemy in w.elist: if k < 3 and q != e and not q.dead and not q.hidden and not q.friend() and q.global_position.distance_to(c) < 9.0: k += 1; Vfx.bolt(c, q.aim_point(), Color("b9a4ff"), 0.1, 0.25); hit(q, 22.0 * st.el("storm"), {"src": "item", "pos": q.aim_point()})
	if b & 16 and st.lv("rot") > 2: Vfx.burst("puff", c, Color("a6e05a"), 2.2); Net.req("area", [c, 4.5 * st.area(), 10.0 * st.el("rot"), {"rot": 26.0, "deep": 1.0}, 0.0])
	if st.t("hive"): st.bee_k += 1; if st.bee_k >= (Goods.HIVE_N / 2 if st.items.has("queen") else Goods.HIVE_N): st.bee_k = 0; st.brood = mini(st.brood + 1, 16)
	if st.t("kill_haste"): haste = st.tv("kill_haste"); _hst = 3.0
	if st.t("kill_blast") and randf() * 100.0 < st.tv("kill_blast"): var p := e.center(); var hot := "firedoll" in st.syn; var rr := 5.0 if hot else 3.6; Vfx.explosion(p, rr, Color("ffb35a"), false); Sfx.at("boom", p, -4.0, 1.4); Net.req("area", [p, rr * st.area(), st.tv("kill_blast", 1) * (1.0 + st.s("dmg")), {"fire": 24.0} if hot else {}, 6.0])

func _trinkets(dt: float) -> void:
	_tick += dt; _jolt -= dt; _auras(dt); _hold(dt)
	if st.t("crow"): _crow += dt; if _crow >= st.tv("crow"): _crow = 0.0; Vfx.ring(global_position + Vector3(0, 1, 0), 9.0, Color("ffd23f"), 0.5); Sfx.play("rooster", -2.0); Net.req("area", [global_position + Vector3(0, 1, 0), 9.0, 10.0, {"stun": 1.4}, 2.0])
	if st.t("wisp"):
		_wisp += dt * (2.0 if "dance" in st.syn else 1.0); if _wisp >= 1.0: var e := w.nearest(eye(), 15.0, true); _wisp = 0.7; if e: _wisp = 0.0; var a := eye() + Vector3(sin(w.time * 2.0) * 0.8, 0.7, cos(w.time * 2.0) * 0.8); Vfx.tracer(a, e.aim_point(), Color("8affd8"), 0.09, 0.2); Sfx.play("wisp", -9.0); hit(e, st.tv("wisp"), {"src": "item", "pos": e.aim_point(), "st": {"fire": 14.0} if "dance" in st.syn else {}})
	if st.t("orbit"):
		for i in orb_n.size():
			var a := w.time * 2.6 + i * TAU / orb_n.size(); var p := global_position + Vector3(cos(a) * 2.6, 1.1 + sin(w.time * 2.0 + i) * 0.2, sin(a) * 2.6); orb_n[i].global_position = p
			for e in w.elist: if not e.dead and not e.hidden and e.near(p) < 0.6 and w.time > float(_orb_hit.get(e.id, 0.0)): _orb_hit[e.id] = w.time + 0.5; hit(e, st.tv("orbit"), {"src": "item", "pos": p, "st": {"fire": 25.0}, "push": 2.0})
## Самовар, метель, тучка и жаба: раз в несколько секунд бьют сами.
var _au := {"fire": 0.0, "frost": 0.0, "storm": 0.0, "rot": 0.0}
func _auras(dt: float) -> void:
	for k: String in _au:
		if not st.t("au_" + k): continue
		_au[k] += dt; if float(_au[k]) < (4.0 if k == "storm" else 5.0): continue
		if w.nearest(eye(), 8.0, false) == null: continue
		_au[k] = 0.0; var p := global_position + Vector3(0, 0.9, 0); var d := st.tv("au_" + k) * (1.0 + st.s("dmg") * 0.4) * st.el(k)
		match k:
			"fire": Vfx.burst("fire", p, Color("ff9a3a"), 2.0); Vfx.ring(p, 6.0, Color("ff9a3a"), 0.4); Sfx.play("ignite", -10.0)
			"frost": Vfx.burst("frost", p, Color("a8ecff"), 2.4); Vfx.ring(p, 6.0, Color("a8ecff"), 0.4); Sfx.play("breath", -12.0, 1.4)
			"rot": Vfx.burst("puff", p, Color("a6e05a"), 2.4); Vfx.ring(p, 6.0, Color("a6e05a"), 0.4); Sfx.play("splat", -12.0)
			"storm":
				var l: Array = w.elist.filter(func(e: Enemy) -> bool: return not e.dead and not e.hidden and not e.friend() and not e.asleep and e.global_position.distance_to(global_position) < 14.0); l.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(global_position) < b.global_position.distance_squared_to(global_position))
				for e: Enemy in l.slice(0, 2): Vfx.bolt(p + Vector3(0, 2.4, 0), e.aim_point(), Color("b9a4ff"), 0.1, 0.25); hit(e, d, {"src": "item", "pos": e.aim_point(), "st": {"storm": 20.0}})
				if l.size() > 0: Sfx.play("zap", -12.0, 1.2)
		if k == "storm": continue
		var o := {k: 24.0}; if k == "frost": o.cold = 2
		_long(o); Net.req("area", [p, 6.0 * st.area(), d, o, 2.0])
## Рой, настойка, гневный улей и отдых диковины.
var _bn := -1
var _frt := 0.0
var _btick := 0.0
func _hold(dt: float) -> void:
	st.act_cd = maxf(st.act_cd - dt, 0.0); st.nest = maxf(st.nest - dt, 0.0)
	if st.tonic > 0.0:
		st.tonic -= dt; if int(_tick * 5.0) != int((_tick - dt) * 5.0): Vfx.burst("rise", global_position, Color("ff7a3a"), 0.35)
		if st.tonic <= 0.0:
			st.tonic = 0.0; if randf() < 0.2: st.hang += 1; Game.ui.banner("Похмелье", "Урон и здоровье меньше на 4% до конца похода"); Sfx.play("deny")
			else: Game.ui.toast("Настойка выдохлась")
			st.recompute()
	_frt -= dt; if st.fresh.size() > 0 and _frt <= 0.0: _frt = 0.9; Game.ui.syn_card(st.fresh.pop_front())
	_btick += dt; var b := st.bees()
	if b != _bn or b > 0 and _btick > 8.0 and Net.online(): _bn = b; _btick = 0.0; Net.ev("hero", ["swarm", b])
## Пустить диковину в ход.
func diva() -> void:
	if st.act == "" or not ok() or w.desc.kind in (["hub"] if st.act_once() else ["hub", "rest"]): Sfx.play("deny", -10.0); return
	if st.act_rest() > 0.0: Sfx.play("deny", -10.0); return
	var fired := true; var c := global_position + Vector3(0, 0.9, 0)
	match st.act:
		"dv_tonic": st.tonic = 15.0; st.recompute(); Sfx.play("potion", 0.0, 0.7); Vfx.explosion(c, 3.0, Color("ff7a3a"), false); Game.ui.hud.word(eye() + look() * 2.0, "Эх, крепка!", Color("ff9a5a"))
		"dv_rog": Vfx.ring(c, 14.0, Color("ffd98a"), 0.6, 0, 2.0); Sfx.play("roar", -2.0, 1.2); Net.ev_fast("boom", [c, 3.0, Color("ffd98a")]); Net.req("area", [c, 14.0, 12.0, {"stun": 2.5}, 9.0])
		"dv_apple": heal(st.max_hp() * 0.5); st.barrier = maxf(st.barrier, st.max_barrier()); Sfx.play("heal"); Vfx.burst("rise", global_position, Color("7dff9a"), 2.0)
		"dv_nest": st.nest = 12.0; Sfx.play("wisp", 0.0, 0.6); Vfx.burst("magic", c, Color("ffd23f"), 1.6)
		"dv_keg":
			var s := Shot.new(); s.side = 0; s.pos = eye() + look() * 0.8; s.vel = look() * 22.0 + Vector3(0, 4.0, 0); s.grav = 17.0; s.life = 3.0; s.r = 0.3; s.col = Color("ff9a3a"); s.trail = "puff"; s.blast = 5.0 * st.area(); s.dmg = 90.0 * (1.0 + st.s("dmg") * 0.5); s.o = {"src": "item", "st": {"fire": 40.0}, "push": 11.0}; s.node = Models.inst("it_dv_keg"); s.node.scale = Vector3.ONE * 0.55; s.spin = Vector3(9, 0, 4); w.shoot(s); Sfx.play("throw", -2.0, 0.8)
		"dv_dice":
			var l := st.items.keys().filter(func(k: String) -> bool: return int(Data.ITEMS[k].r) < 6 and k != "phoenix"); fired = l.size() > 0
			if fired: var old: String = l[randi() % l.size()]; var pool := Data.pool_of(int(Data.ITEMS[old].r), st.full() + [old, "phoenix"]); fired = pool.size() > 0; if fired: remake(old, pool[randi() % pool.size()]); Sfx.play("item3")
			if not fired: Game.ui.toast("Костям нечего менять")
	if not fired: return
	if st.act_once(): st.act = ""; Vfx.burst("chip", c + look() * 0.8, Color("f4e8cf"), 0.8)
	else: st.act_cd = st.act_max()
## Одна вещь вместо другой: котёл мены и кости судьбы.
func remake(old: String, id: String) -> void: st.drop_item(old); st.add_item(id); refresh_orbs(); Game.ui.item_card(id); Game.ui.toast("«%s» стала «%s»" % [Data.ITEMS[old].name, Data.ITEMS[id].name])
func refresh_orbs() -> void:
	for o in orb_n: o.queue_free()
	orb_n.clear()
	if st.t("orbit") and w.desc.kind != "hub": for i in mini(int(st.items.get("firebird", 1)), 6): var o := w.orb(Color("ff9a2e"), 0.75); w.add_child(o); orb_n.append(o)

# ---------- Заговоры ----------
var _chain := 0                ## сколько врагов подряд положил за пару секунд
var _chain_t := -9.0
var _mute := 24.0              ## столько ещё молчать: в тишине герой ворчит себе под нос
func _mutter(dt: float) -> void:
	_mute -= dt
	if Sfx.heat > 0.05 or since_hurt < 6.0: _mute = maxf(_mute, 14.0)
	elif _mute <= 0.0: _mute = randf_range(38.0, 75.0) * (1.6 if w.desc.kind == "hub" else 1.0) * (0.6 + 0.4 * Net.count()); talk("idle")
## Реплика, которую услышит вся артель.
func talk(k: String, chance: float = 1.0) -> void:
	if ok() and w.time - _said > 4.0 and randf() < chance: Net.ev("talk", [k])
var _fed := 0.0
func melee_gun() -> bool: return Data.WEAPONS[gun].mode == "melee"
func say(i: int) -> void:
	if i >= st.spells.size(): if i == 1: Game.ui.toast("Второй заговор откроется в Древе умений или найдётся в походе"); return
	if float(st.scd[i]) > 0.0: Sfx.play("deny", -10.0); return
	st.scd[i] = st.spell_cd(i); var id: String = st.spells[i].id; var pw := st.spell_power(i); spell_row = spell_row % 3 + 1
	if cls == "witch" and spell_row == 3: pw *= 1.33; Game.ui.hud.word(eye() + look() * 3.0, "Тройное слово!", Color("9dffb0"))
	_cast(id, pw)
	if st.t("spell_echo") and randf() * 100.0 < st.tv("spell_echo"): w.later(0.45, func() -> void: if ok(): _cast(id, pw))
func _cast(id: String, pw: float) -> void:
	var dir := look(); var c := w.cast(eye(), dir, 28.0); var at: Vector3 = c.end; at.y = w.level.height(at.x, at.z); if id == "sapogi": at = blink_to(14.0)
	cast_t = 1.0; trauma = minf(trauma + 0.12, 0.6); Net.ev("cast", [id, eye(), dir, at, pw, st.area(), randi() % 100000])
var cast_t := 0.0
var draw := 0.0                ## натяжение лука 0..1
var boots := 0.0               ## сапоги-скороходы: секунды бега
var song := 0.0                ## под песней сказителя
var mead := 0.0                ## хлебнул из братины
var sneak := 0.0               ## ударит из пелены
var lunge := 0.0               ## только что рванул
func _ability() -> void:
	acd = st.ability_cd() if not (st.t("abil_free") and randf() * 100.0 < st.tv("abil_free")) else 1.0; cast_t = 1.0; trauma = minf(trauma + 0.2, 0.7); Net.ev("abil", [cls if st.abil == "" else st.abil, global_position, look(), st.ability_power(), randi() % 100000])
func drink() -> void:
	if st.potions <= 0 or not ok() or st.hp >= st.max_hp() - 1.0: Sfx.play("deny", -10.0); return
	if w.time < _gulp: Sfx.play("deny", -10.0); return
	_gulp = w.time + 6.0; if st.t("potion_haste"): haste = st.tv("potion_haste"); _hst = 8.0
	if cls == "medovar": Net.ev("sip", [global_position])
	st.potions -= 1; heal(st.max_hp() * 0.35); Voice.note("potion", self, 0.6); Sfx.play("potion"); Vfx.burst("rise", global_position, Color("ff7a8a"), 1.0)
var _gulp := 0.0
func _ping() -> void:
	var c := w.cast(cam.global_position, look(), 140.0); var nm := ""; if c.hits.size() > 0: nm = (c.hits[0].e as Enemy).def.name
	Net.ev("ping", [c.end, nm])

# ---------- Раны ----------
## Лечение ударами и убийствами: меньше сотой доли здоровья в секунду, иначе поздний герой бессмертен.
var _sip := 0.0
func leech(n: float) -> void: n = minf(n, _sip); _sip -= n; heal(n, true)
func heal(n: float, quiet: bool = false) -> void:
	if not ok() or n <= 0.0: return
	n *= maxf(1.0 + st.s("healx"), 0.1); if int(w.desc.heat) >= 4: n *= 0.6
	st.hp = minf(st.hp + n, st.max_hp()); if not quiet and n >= 2.0: Game.ui.hud.heal_flash()
func armor() -> float:
	var a := st.s("armor"); if cls == "smith": a += 2.0 * mini(w.in_radius(global_position, 5.0).size(), 8)
	if cls == "bogatyr": a += 40.0 * (1.0 - st.hp / st.max_hp())
	return a
func _prick(e: Enemy) -> void:
	if e.global_position.distance_to(global_position) >= 5.0: return
	if "steelhog" in st.syn: Vfx.ring(global_position, 4.5, Color("d8e2f0"), 0.3); Net.req("area", [global_position + Vector3(0, 0.8, 0), 4.5, st.tv("thorns") * 2.0 * (1.0 + st.s("dmg") * 0.4), {}, 4.0])
	else: hit(e, st.tv("thorns"), {"src": "item"})
func hurt(d: float, from: Vector3, o: Dictionary = {}) -> void:
	if not ok() or w.desc.kind in ["hub", "rest"] or Game.state != "stage" or w.haven(global_position): return
	if veil > 0.0 or inv > 0.0 and not o.has("dot"): return
	if o.has("once"): if w.time < float(_once.get(o.once, 0.0)): return
	if o.has("once"): _once[o.once] = w.time + 0.8
	if st.t("dodge") and randf() * 100.0 < st.tv("dodge"): Game.ui.hud.word(eye() + look() * 2.0, "Мимо", Color("dfe8ff")); return
	if st.w().mode == "melee" and inp.aim and not o.has("dot") and (from - global_position).normalized().dot(look()) > 0.1:
		Sfx.play("clang"); Vfx.burst("spark", eye() + look() * 0.8, Color("ffe0a0"), 1.0); trauma = minf(trauma + 0.2, 0.8)
		if block_t < 0.28: d = 0.0; Game.ui.hud.word(eye() + look() * 2.0, "Отбито!", Color("ffd98a")); Net.req("area", [eye() + look() * 1.5, 3.5, 60.0 * st.w_mult(), {"stun": 1.5}, 8.0]); return
		d *= 0.25
	for z in w.zones: if z.kind in ["chur", "wall"] and z.inside(global_position) or z.kind == "secha" and z.by == peer: d *= {"chur": 0.55, "wall": 0.6, "secha": 0.5}[z.kind]; break
	d *= 100.0 / (100.0 + maxf(armor(), -50.0)) * maxf(1.0 + st.s("hurt"), 0.5); since_hurt = 0.0
	if st.t("boss_ward") and o.has("e") and w.enemies.has(o.e) and (w.enemies[o.e] as Enemy).elite != "" or st.t("boss_ward") and w.boss: d *= 1.0 - st.tv("boss_ward") * 0.01
	if st.t("hurt_veil") and _veil_cd <= 0.0 and d > st.max_hp() * 0.12: _veil_cd = st.tv("hurt_veil"); veil = 1.5; Vfx.burst("smoke", eye(), Color("d8c8ff"), 1.0); Net.ev("hero", ["veil", 1.5])
	if o.has("push") : var q := global_position - from; q.y = 0; velocity += q.normalized() * float(o.push) + Vector3(0, 3.5, 0)
	if o.has("pull"): var q2 := from - global_position; q2.y = 0; velocity += q2.normalized() * float(o.pull) + Vector3(0, 4.0, 0)
	if float(o.get("slow", 0.0)) > 0.0: slow_t = maxf(slow_t, float(o.slow))
	if o.has("burn"): burn_t = 2.0
	if st.t("thorns") and o.has("e") and w.enemies.has(o.e): _prick(w.enemies[o.e])
	if not o.has("dot"): inv = 0.2; trauma = minf(trauma + 0.18 + d * 0.006, 0.9); Sfx.play("hurt", -3.0); _ow(d); if mounted: set_mount(false); mount_lock = 3.0
	if emo != "": emo_stop()
	if not o.has("dot") and st.hp > st.max_hp() * 0.9 and d >= st.hp: d = st.hp - 1.0 # с полного здоровья один удар не убивает: успейте испугаться
	Game.ui.hud.hurt_from(from, d); st.taken += d; _raw_hurt(d)
var _ow_t := 0
## Стонет не от каждой царапины.
func _ow(d: float) -> void:
	var n := Time.get_ticks_msec(); if n - _ow_t < 900 or d < st.max_hp() * 0.035: return
	_ow_t = n; Voice.grunt(self, "ow", -5.0)
func _raw_hurt(d: float) -> void:
	if st.barrier > 0.0: var b := minf(st.barrier, d); st.barrier -= b; d -= b; if st.barrier <= 0.0: Sfx.play("shield_break")
	var was := st.hp / st.max_hp(); st.hp -= d
	if st.hp <= 0.0 and ok(): _fall()
	elif was >= 0.3 and st.hp / st.max_hp() < 0.3: talk("low")
func _fall() -> void:
	if Game.god: st.hp = st.max_hp(); st.set_meta("falls", int(st.get_meta("falls", 0)) + 1); return
	if st.t("last_stand") and not _stood: _stood = true; st.hp = 1.0; inv = 2.0; Vfx.explosion(global_position + Vector3(0, 0.8, 0), 4.0, Color("8fd07a"), false); Sfx.play("phoenix", -3.0, 0.8); Game.ui.banner("Сердце дуба", "Удар был смертельным. Второй такой не простит"); return
	st.hp = 0.0; ads = 0.0; rel = -1.0; set_mount(false); carry_drop()
	if st.lives > 0:
		st.lives -= 1; st.hp = st.max_hp() * 0.5; inv = 2.5; Vfx.explosion(global_position + Vector3(0, 0.8, 0), 6.0, Color("ffb03a")); Sfx.play("phoenix"); Net.req("area", [global_position + Vector3(0, 0.8, 0), 6.5, 120.0, {"fire": 60.0}, 14.0]); Game.ui.banner("Второй огонь", "Уголь в груди вспыхнул снова" + (". Больше запаса нет" if st.lives <= 0 else "")); return
	Sfx.play("down"); bleed = 32.0; Net.ev("hero", ["down" if Net.count() > 1 else "dead"])
func _bleeding(dt: float) -> void:
	bleed -= dt * (0.0 if _being > 0.0 else 1.0); _being -= dt
	if bleed <= 0.0: Net.ev("hero", ["dead"])
var _being := 0.0
func revived(_from: int) -> void:
	if dead or not down: return
	st.hp = st.max_hp() * 0.4; inv = 2.0; Net.ev("hero", ["up"])
func come_back() -> void:
	if ok(): return
	st.hp = maxf(st.max_hp() * 0.4, 1.0); inv = 2.0; Net.ev("hero", ["up"])

# ---------- Добыча ----------
func gain(x: int, gold: int, pos: Vector3) -> void:
	if gold > 0: var n := maxi(roundi(gold * (1.0 + st.s("gold"))), 1); st.gold += n; Vfx.burst("coin", pos, Color("ffd23f"), 0.7); Sfx.play("coin", -14.0); Game.ui.hud.gold_pop(n)
	if x > 0: var up := st.add_xp(x); if up > 0: Sfx.play("level"); talk("level", 0.5); heal(st.max_hp() * 0.06); Vfx.burst("rise", global_position, Color("ffd98a"), 1.6); Game.ui.hud.level_up()
	if x > 0 and w.desc.kind != "hub":
		var g := Drevo.learn(cls, x); if g > 0: Sfx.play("deed", -2.0); Game.ui.toast("%s вырос до %d ступени. Очков древа: %d" % [Data.CLASSES[cls].name, int(Drevo.state(cls).lvl), Drevo.left(cls)])
func reward(r: String) -> void:
	match r:
		"item": Game.ui.pick_items(st.rng.randi_range(0, 9999), 3, 0, "Награда за дело")
		"weapon": Game.ui.offer_weapon(Data.roll_weapon(st.luck() + 2.0, int(w.desc.depth) + 1, st.rng, st.weapons.map(func(x: Dictionary) -> String: return x.id)))
		"spell": Game.ui.offer_spell()
		"boon": st.gifts += 1; Game.ui.toast("Дар предков: выберите, что окрепнет"); Game.ui.hud.level_up()
		"embers": Game.run.embers = int(Game.run.get("embers", 0)) + 18 + 3 * int(w.desc.depth); Game.ui.toast("Угли для Древа: +%d" % (18 + 3 * int(w.desc.depth)))
		"boss": Skins.give_case(1 if randf() < 0.3 else 0, 1, "С вожака"); st.potions = mini(st.potions + 1, RunState.POTIONS); heal(st.max_hp() * 0.4); Game.ui.pick_items(0, 3, 1, "Добыча с вожака"); Game.ui.offer_weapon(Data.roll_weapon(st.luck() + 2.0, int(w.desc.depth) + 1, st.rng, st.weapons.map(func(x: Dictionary) -> String: return x.id)))
		"potion": st.potions = mini(st.potions + 2, RunState.POTIONS); Game.ui.toast("Два зелья")

func _find_use(dt: float) -> void:
	use_t = null; use_h = null
	if not ok() or not active or Game.ui.blocking(): return
	var bd := 3.3; var ld := look()
	for h: Hero in w.heroes.values(): if h != self and h.down and h.global_position.distance_to(global_position) < 2.8: use_h = h
	if use_h == null:
		var gp := global_position
		for arr: Array in [w.things, w.loots]:
			for t: Node3D in arr:
				if t.global_position.distance_squared_to(gp) > 60.0 or not t.usable(): continue
				var q := t.global_position + Vector3(0, 1.0, 0) - eye(); var l := Vector2(q.x, q.z).length() - float(t.reach); var fit := Vector3(q.x, 0, q.z).normalized().dot(Vector3(ld.x, 0, ld.z).normalized()); l += (1.0 - fit) * 1.2
				if l < bd and (l < 1.4 or fit > 0.45): bd = l; use_t = t
	if use_h and inp.use:
		hold += dt / (3.0 / (1.0 + st.s("revive"))); if hold >= 1.0: hold = 0.0; st.revives += 1; Net.ev("revive", [use_h.peer])
	elif use_t == null and _pit > 5.0 and inp.use:
		hold += dt / 1.2; if hold >= 1.0: hold = 0.0; _haul()
	elif use_t and inp.use and use_t.hold_time() > 0.0:
		hold += dt / use_t.hold_time(); if hold >= 1.0: hold = 0.0; use_t.use()
	else:
		hold = 0.0
		if use_t and inp.use_p and use_t.hold_time() <= 0.0: use_t.use()

# ---------- Камера и руки ----------
func shake(a: float) -> void: trauma = minf(trauma + a, 1.0)
func _camera(dt: float) -> void:
	var f := clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0); var p := _prev.lerp(_cur, f); trauma = maxf(trauma - dt * 1.7, 0.0); cam_kick = lerpf(cam_kick, 0.0, 1.0 - exp(-dt * 9.0)); land = move_toward(land, 0.0, dt * 3.5); tilt = lerpf(tilt, -inp.mv.x * 0.018 if ok() else 0.0, 1.0 - exp(-dt * 8.0))
	if dead: _spectate(dt); return
	if emo != "": _emo_cam(p, dt); return
	var sh := trauma * trauma * float(Save.opt("shake")); var t := w.time * 28.0; var v := Vector2(velocity.x, velocity.z).length(); bob += v * dt * 1.55 if ground else 0.0; var ba := clampf(v / 8.0, 0.0, 1.0) * lerpf(1.0, 0.25, ads) * (0.0 if mounted else 1.0)
	var h := 1.62 if not down else 0.55; if mounted: h = 1.9 + hover(w.time) # глаза и ступа качаются вместе
	if mounted or _rise > 0.0: # ступа живёт в том же плавном времени, что и камера, иначе она дрожит под ногами
		var q := ride(p, dt); if stupa: stupa.top_level = true; stupa.global_transform = q.scaled_local(Vector3.ONE * 1.12)
	_h = lerpf(_h, h, 1.0 - exp(-dt * 9.0)); cam.global_position = p + Vector3(0, _h + sin(bob * 2.0) * 0.032 * ba - sin(land * PI) * 0.17 * land, 0) + Basis(Vector3.UP, yaw) * Vector3(cos(bob) * 0.022 * ba, 0, 0)
	cam.rotation = Vector3(pitch + cam_kick + sin(t * 1.1) * sh * 0.055, yaw + sin(t * 0.9 + 2.0) * sh * 0.055, tilt + sin(t * 1.3 + 4.0) * sh * 0.07 + (0.32 if down else 0.0))
	var hf := lerpf(float(Save.opt("fov")), minf(float(st.w().ads_fov) if not mounted else 100.0, float(Save.opt("fov"))), smoothstep(0.0, 1.0, ads)) + (9.0 if dash_t > 0.0 else 0.0) + (8.0 if mounted else 0.0); cam.fov = lerpf(cam.fov, rad_to_deg(2.0 * atan(tan(deg_to_rad(hf) * 0.5) * 9.0 / 16.0)), 1.0 - exp(-dt * 18.0)); _fs = tan(deg_to_rad(cam.fov) * 0.5) / tan(deg_to_rad(46.0) * 0.5); fpm.set_shader_parameter("fov_scale", _fs)
var _h := 1.62
# ---------- Эмоции: на время пляски камера выходит наружу и смотрит герою в лицо ----------
var _orb := Vector2.ZERO
func start_emote(k: String) -> void:
	if w.time - _emo_last < 0.7: return
	_emo_last = w.time; Net.ev("emote", [k])
var _emo_last := -9.0
func emote(k: String) -> void:
	super.emote(k); if emo == "": return
	_body(); if gun_n: gun_n.visible = false
	model.visible = true; model.position = Vector3.ZERO; rig.k = 1.0; _orb = Vector2(yaw + PI * 0.86, -0.08); ads = 0.0; vm.visible = false
func emo_stop() -> void:
	super.emo_stop(); if model: model.queue_free(); model = null; rig = null; gun_n = null
	vm.visible = not down
func _emo_cam(p: Vector3, dt: float) -> void:
	if (inp.mv as Vector2).length() > 0.15 or inp.fire_p or inp.jump or inp.dash or not ok() or mounted: emo_stop(); return
	pose(dt); if emo == "": return
	vm.visible = false; var c := p + Vector3(0, 1.15, 0); var d := Basis(Vector3.UP, _orb.x) * Basis(Vector3.RIGHT, _orb.y) * Vector3(0, 0, 1); var far := lerpf(1.2, 3.3, smoothstep(0.0, 0.35, emo_t)); var hit_w := w.ray(c, c + d * (far + 0.3)); if hit_w: far = maxf(c.distance_to(hit_w.position) - 0.3, 0.6)
	cam.global_position = c + d * far; cam.look_at(c); cam.fov = lerpf(cam.fov, 52.0, 1.0 - exp(-dt * 8.0))
func _spectate(dt: float) -> void:
	vm.visible = false; var l := w.alive_heroes(); if l.is_empty(): return
	if inp.fire_p or (Input.is_action_just_pressed("fire") and not Game.ui.blocking()): spec += 1
	var h: Hero = l[spec % l.size()]; Game.ui.hud.spectate = h.hname; var q := h.global_position + Vector3(0, 2.6, 0) + Vector3(sin(h.yaw), 0, cos(h.yaw)) * 4.2; cam.global_position = cam.global_position.lerp(q, 1.0 - exp(-dt * 6.0)); cam.look_at(h.global_position + Vector3(0, 1.4, 0))

const POSE := {"palka": [Vector3(0.24, -0.24, -0.5), Vector3(0.03, -0.17, -0.44), 0.95], "pishal": [Vector3(0.21, -0.23, -0.47), Vector3(0, -0.195, -0.36), 0.95], "samopal": [Vector3(0.21, -0.2, -0.48), Vector3(0, -0.152, -0.42), 1.0], "samostrel": [Vector3(0.21, -0.26, -0.48), Vector3(0, -0.225, -0.38), 0.95], "gromoboy": [Vector3(0.25, -0.27, -0.56), Vector3(0.06, -0.24, -0.5), 0.85], "zharpero": [Vector3(0.21, -0.23, -0.46), Vector3(0.03, -0.2, -0.4), 1.0], "gusli": [Vector3(0.22, -0.29, -0.5), Vector3(0.1, -0.26, -0.46), 0.9], "samovarka": [Vector3(0.27, -0.27, -0.6), Vector3(0.14, -0.27, -0.56), 0.62], "fuzeya": [Vector3(0.2, -0.22, -0.42), Vector3(0, -0.146, -0.24), 1.0], "kladenets": [Vector3(0.36, -0.33, -0.56), Vector3(0.1, -0.26, -0.52), 0.66], "kolovrat": [Vector3(0.21, -0.24, -0.47), Vector3(0.04, -0.2, -0.42), 0.95], "obrez": [Vector3(0.2, -0.2, -0.42), Vector3(0, -0.17, -0.36), 1.0], "luk": [Vector3(0.23, -0.17, -0.68), Vector3(0.08, -0.12, -0.62), 0.74], "sulica": [Vector3(0.28, -0.12, -0.3), Vector3(0.17, -0.09, -0.26), 0.85], "sekira": [Vector3(0.4, -0.4, -0.66), Vector3(0.12, -0.32, -0.6), 0.52], "repomet": [Vector3(0.24, -0.26, -0.52), Vector3(0.06, -0.25, -0.46), 0.86], "stuzhemet": [Vector3(0.28, -0.29, -0.62), Vector3(0.15, -0.28, -0.58), 0.55], "posoh": [Vector3(0.23, -0.24, -0.44), Vector3(0.08, -0.21, -0.4), 0.9], "kosa": [Vector3(0.36, -0.36, -0.62), Vector3(0.1, -0.28, -0.55), 0.62], "shashka": [Vector3(0.33, -0.32, -0.54), Vector3(0.1, -0.26, -0.5), 0.72], "medomet": [Vector3(0.27, -0.33, -0.6), Vector3(0.13, -0.32, -0.56), 0.66], "ostroga": [Vector3(0.21, -0.23, -0.44), Vector3(0, -0.18, -0.34), 0.92], "kartech": [Vector3(0.26, -0.3, -0.46), Vector3(0.16, -0.28, -0.42), 0.85], "perunnica": [Vector3(0.21, -0.23, -0.42), Vector3(0, -0.17, -0.3), 0.95]}
func _view(dt: float) -> void:
	if mounted or dead or emo != "": return
	vm.visible = not down; sway = sway.lerp(Vector2.ZERO, 1.0 - exp(-dt * 9.0)).limit_length(0.06); rec_v -= rec * 190.0 * dt; rec_v *= exp(-dt * 15.0); rec += rec_v * dt; cast_t = maxf(cast_t - dt * 2.4, 0.0); swing = maxf(swing - dt * 3.3, 0.0)
	var a := smoothstep(0.0, 1.0, ads); var q: Array = POSE[gun]; var p: Vector3 = (q[0] as Vector3).lerp(q[1], a); var r := Vector3.ZERO; var v := Vector2(velocity.x, velocity.z).length(); var ba := clampf(v / 8.0, 0.0, 1.0) * lerpf(1.0, 0.12, a) * (1.0 if ground else 0.3)
	p += Vector3(cos(bob) * 0.014, -absf(sin(bob)) * 0.016, 0) * ba + Vector3(sin(w.time * 1.1) * 0.0025, sin(w.time * 1.7) * 0.004, 0); p += Vector3(-sway.x * 0.5, sway.y * 0.5, 0) * lerpf(1.0, 0.3, a); r += Vector3(-sway.y * 1.4, -sway.x * 1.6, -sway.x * 1.2) * lerpf(1.0, 0.3, a)
	p.z += rec.x * 0.055; r.x += rec.y * 0.09; r.z += rec.z * 0.05; p.y -= sin(land * PI) * 0.05; p.y += clampf(-velocity.y * 0.003, -0.03, 0.03)
	if swap > 0.0: p.y -= swap * 0.32; r.x -= swap * 0.9
	if rel >= 0.0: var u := rel / rel_t; var e := smoothstep(0.0, 0.18, u) * smoothstep(1.0, 0.82, u); p += Vector3(-0.05, -0.05, 0.03) * e; r += Vector3(0.42 + sin(u * PI * 4.0) * 0.06, 0.25, 0.5) * e; if g.has("mag"): g.mag.position = g.mag.get_meta("r") + Vector3(0, -0.3 * sin(clampf((u - 0.15) / 0.5, 0, 1) * PI), 0)
	if cast_t > 0.0: var e2 := sin(cast_t * PI); p += Vector3(0.07, -0.13, 0.05) * e2; r += Vector3(-0.35, -0.2, 0.25) * e2
	if gun == "luk": r += Vector3(0, 0, lerpf(-0.42, -0.16, draw)); p += Vector3(-0.05, 0.02, 0.05) * draw + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.0012 * (1.0 if draw >= 1.0 else 0.0)
	if gun == "sulica": var th := sin(_pump * PI); r += Vector3(-0.5 * th, 0, 0.1); p += Vector3(-0.05, 0.02, -0.28) * th
	if gun == "kartech": p += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.0022 * spin_up
	if gun in ["sekira", "kosa"]:
		if swing > 0.0:
			var u := 1.0 - swing; var c := sin(minf(u * 1.25, 1.0) * PI); var bk := smoothstep(0.0, 0.18, u) * smoothstep(0.42, 0.2, u)
			if gun == "sekira" and combo != 2: p += Vector3(-0.22 * c, 0.14 * bk - 0.1 * c, -0.2 * c); r += Vector3(0.75 * bk - 1.9 * c, 0.15 * c, 0.25 * c)
			else: var sd := swing_side if combo < 3 else 1.0; p += Vector3(-0.24 * c, 0.05 * c, -0.2 * c); r += Vector3(-1.15 * c, sd * lerpf(1.5, -1.7, u) * c, sd * 1.5 * c)
		else: r += Vector3(-0.5, 0.15, 0.22) + Vector3(0.35, 0.4, 0.95) * a
	if gun in ["kladenets", "shashka"]:
		if swing > 0.0: var u := 1.0 - swing; var c := sin(minf(u * 1.35, 1.0) * PI); var sd := swing_side if combo < 3 else 0.0; p += Vector3(-0.2 * c, 0.1 * c, -0.16 * c); r += Vector3(-1.75 * c if combo == 3 else -1.1 * c, sd * lerpf(1.1, -1.3, u) * c, sd * 1.35 * c)
		else: r += Vector3(-0.6, 0.1, 0.16) + Vector3(0.35, 0.4, 0.85) * a
	vm.position = p; vm.rotation = r; vm.scale = Vector3.ONE * float(q[2]); if gun == "fuzeya" and a > 0.92: vm.visible = false
	_anim_idle(dt)
func _anim_fire() -> void:
	match gun:
		"pishal": _pump = 1.0
		"samopal": _cyl += 60.0
		"gromoboy": _cyl += 72.0
		"kartech": rec.y *= 0.5
		"samostrel": _pump = 1.0
		"fuzeya": _pump = 1.0
		_: _pump = 1.0
var _pump := 0.0
var _cyl := 0.0
var _cylv := 0.0
func _anim_idle(dt: float) -> void:
	_pump = maxf(_pump - dt * (3.0 if gun in ["pishal", "fuzeya", "perunnica", "sulica", "ostroga"] else (4.5 if gun in ["obrez", "luk"] else 9.0)), 0.0); _cylv = lerpf(_cylv, _cyl, 1.0 - exp(-dt * 18.0)); var b := sin(_pump * PI)
	if g.has("pump"): g.pump.position = g.pump.get_meta("r") + Vector3(0, 0, 0.085 * b); arm_l.position = g.grip_l.position + Vector3(0, 0, 0.085 * b)
	if g.has("hammer"): g.hammer.rotation.x = -0.7 * _pump
	if g.has("cyl"): g.cyl.rotation.z = deg_to_rad(_cylv)
	if gun == "luk":
		var dv := draw if draw > 0.0 else -0.12 * sin(_pump * 26.0) * _pump; g.string.position = g.string.get_meta("r") + Vector3(0, 0, 0.0); g.string.scale.z = 1.0; g.bolt.visible = _pump < 0.3; g.bolt.position = g.bolt.get_meta("r") + Vector3(0, 0, 0.3 * maxf(dv, 0.0)); g.string.position.z += 0.16 * dv
	elif g.has("string"): g.string.position = g.string.get_meta("r") + Vector3(0, 0, -0.1 * _pump)
	if g.has("bolt") and gun != "luk": g.bolt.visible = _pump < 0.5 and (gun not in ["sulica", "ostroga"] or rel < 0.0 or rel > rel_t * 0.7)
	if gun == "kartech": _cyl += spin_up * 1300.0 * dt
	if g.has("boltk"): g.boltk.position = g.boltk.get_meta("r") + Vector3(0, 0, 0.09 * b); g.boltk.rotation.z = -0.9 * clampf(b * 2.0, 0, 1)
	if g.has("fan"): g.fan.rotation.x = -0.25 * _pump + sin(w.time * 2.0) * 0.03
	if g.has("strings"): g.strings.scale.y = 1.0 + 0.5 * _pump * sin(w.time * 90.0)
	if g.has("disc"): _dsp = lerpf(_dsp, 26.0 if _pump > 0.0 else 3.0, dt * 6.0); g.disc.rotation.z += _dsp * dt; g.disc.visible = _pump < 0.75
var _dsp := 3.0
