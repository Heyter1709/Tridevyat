extends Node
## Сеть. Все удалённые вызовы живут в этом узле: он есть у всех и путь его не меняется.
## Хозяин решает за врагов, задачи и карту; каждый игрок сам отвечает за своё тело, здоровье и вещи.
signal roster_changed
signal failed(msg: String)
signal joined
const PORT := 27015
const LAN_PORT := 27016
const PROTO := 2          ## менять при несовместимых изменениях
const MAX := 4
var players := {}          ## номер -> {name, cls, paint, weapon, ready, lvl}
var mode := "none"         ## none, solo, host, client
var lan := {}              ## адрес -> сведения о найденной игре
var port := PORT
var upnp_state := ""
var _tx: PacketPeerUDP
var _rx: PacketPeerUDP
var _tt := 0.0
var _thread: Thread
var _upnp: UPNP
var _join_t := 0.0

func me() -> int: return multiplayer.get_unique_id()
func is_host() -> bool: return mode != "client"
func online() -> bool: return mode == "host" or mode == "client"
func count() -> int: return maxi(players.size(), 1)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(_on_gone)
	multiplayer.connected_to_server.connect(func() -> void: _join_t = 0.0; _register.rpc_id(1, PROTO, my_info()))
	multiplayer.connection_failed.connect(func() -> void: leave(); failed.emit("Не удалось подключиться. Проверьте адрес и порт %d у хозяина игры." % port))
	multiplayer.server_disconnected.connect(func() -> void: var m := mode; leave(); if m == "client": failed.emit("Хозяин игры отключился."))

func my_info() -> Dictionary:
	var c: String = Save.p.cls; var pa := Save.paint_of(c)
	return {"name": String(Save.p.name).left(18), "cls": c, "pa": (pa[0] as Color).to_html(false), "pb": (pa[1] as Color).to_html(false), "w": Save.cls_weapon(c), "lvl": 1}

func solo() -> void:
	_close(); mode = "solo"; players = {1: my_info()}; roster_changed.emit()

func host(p: int, upnp: bool) -> Error:
	_close(); port = p; var e := ENetMultiplayerPeer.new(); var err := e.create_server(p, MAX - 1)
	if err != OK: return err
	multiplayer.multiplayer_peer = e; mode = "host"; players = {1: my_info()}; _tx = PacketPeerUDP.new(); _tx.set_broadcast_enabled(true); _tx.set_dest_address("255.255.255.255", LAN_PORT); roster_changed.emit()
	if upnp: _open_port()
	return OK

func join(ip: String, p: int) -> Error:
	_close(); port = p; var e := ENetMultiplayerPeer.new(); var err := e.create_client(ip, p)
	if err != OK: return err
	multiplayer.multiplayer_peer = e; mode = "client"; _join_t = 8.0; return OK

func leave() -> void:
	_close(); mode = "none"; players = {}; roster_changed.emit()

func _close() -> void:
	_join_t = 0.0
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if _tx: _tx.close(); _tx = null
	if _upnp and upnp_state.begins_with("ok"): _upnp.delete_port_mapping(port, "UDP")
	upnp_state = ""

func _exit_tree() -> void:
	if _thread and _thread.is_started(): _thread.wait_to_finish()
	_close()

# ---------- Проброс порта ----------
func _open_port() -> void:
	upnp_state = "wait"
	if _thread and _thread.is_started(): _thread.wait_to_finish()
	_thread = Thread.new(); var p := port
	_thread.start(func() -> void:
		var u := UPNP.new(); var r := "fail"
		if u.discover(2500) == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() and u.get_gateway().is_valid_gateway() and u.add_port_mapping(p, p, "Tridevyat", "UDP") == UPNP.UPNP_RESULT_SUCCESS: r = "ok:" + u.query_external_address()
		(func() -> void: _upnp = u; upnp_state = r; roster_changed.emit()).call_deferred())

func local_ips() -> Array:
	return Array(IP.get_local_addresses()).filter(func(a: String) -> bool: return a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."))

# ---------- Поиск игр в локальной сети ----------
func scan(on: bool) -> void:
	lan.clear()
	if _rx: _rx.close(); _rx = null
	if on: _rx = PacketPeerUDP.new(); if _rx.bind(LAN_PORT) != OK: _rx = null

func _process(dt: float) -> void:
	if _join_t > 0.0:
		_join_t -= dt
		if _join_t <= 0.0 and mode == "client": leave(); failed.emit("Хозяин игры не отвечает. Проверьте адрес, порт и брандмауэр.")
	if _tx:
		_tt -= dt
		if _tt <= 0.0: _tt = 1.0; _tx.put_packet(JSON.stringify({"g": "tridevyat", "v": PROTO, "n": players[1].name, "c": players.size(), "p": port, "run": Game.in_run()}).to_utf8_buffer())
	if _rx:
		while _rx.get_available_packet_count() > 0:
			var d: Variant = JSON.parse_string(_rx.get_packet().get_string_from_utf8()); var ip := _rx.get_packet_ip()
			if d is Dictionary and d.get("g") == "tridevyat" and ip != "": lan["%s:%d" % [ip, int(d.get("p", PORT))]] = {"ip": ip, "port": int(d.get("p", PORT)), "name": String(d.get("n", "?")).left(18), "count": int(d.get("c", 1)), "run": bool(d.get("run", false)), "v": int(d.get("v", 0)), "t": Time.get_ticks_msec()}
		for k: String in lan.keys():
			if Time.get_ticks_msec() - int(lan[k].t) > 3500: lan.erase(k)

# ---------- Состав артели ----------
func _clean(i: Dictionary) -> Dictionary:
	var c := String(i.get("cls", "smith")); var w := String(i.get("w", "pishal"))
	return {"name": String(i.get("name", "Чур")).strip_edges().left(18), "cls": c if Data.CLASSES.has(c) else "smith", "pa": String(i.get("pa", "ffffff")).left(8), "pb": String(i.get("pb", "ffffff")).left(8), "w": w if Data.WEAPONS.has(w) else "pishal", "lvl": int(i.get("lvl", 1))}

@rpc("any_peer", "call_remote", "reliable") func _register(proto: int, info: Dictionary) -> void:
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id(); var why := ""
	if proto != PROTO: why = "Версии игры не совпадают. Обновите игру у всех участников."
	elif Game.in_run(): why = "Артель уже в походе. Дождитесь возвращения на Заставу."
	elif players.size() >= MAX: why = "Артель уже полная: четверо."
	if why != "":
		_refuse.rpc_id(id, why); await get_tree().create_timer(0.6).timeout
		if multiplayer.multiplayer_peer is ENetMultiplayerPeer and id in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	players[id] = _clean(info); _roster.rpc(players); roster_changed.emit(); Game.on_peer_joined(id)

@rpc("authority", "call_remote", "reliable") func _refuse(msg: String) -> void: leave(); failed.emit(msg)
@rpc("authority", "call_remote", "reliable") func _roster(p: Dictionary) -> void:
	var first := not players.has(me()); players = p; roster_changed.emit()
	if first and players.has(me()): joined.emit()

func send_info(extra: Dictionary = {}) -> void:
	var i := my_info(); i.merge(extra, true)
	if is_host():
		if players.has(1): players[1] = i
		roster_changed.emit()
		if mode == "host": _roster.rpc(players)
	else: _info.rpc_id(1, i)
@rpc("any_peer", "call_remote", "reliable") func _info(i: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if multiplayer.is_server() and players.has(id): players[id] = _clean(i); _roster.rpc(players); roster_changed.emit()

func _on_gone(id: int) -> void:
	if not players.has(id): return
	var n: String = players[id].name; players.erase(id); roster_changed.emit(); Game.on_peer_left(id, n)
	if multiplayer.is_server(): _roster.rpc(players)

# ---------- Общие события ----------
## Событие видят все, включая отправителя. Имена на h_ разрешены только хозяину.
func ev(kind: String, a: Array = []) -> void:
	if online(): _ev.rpc(kind, a)
	Game.on_event(me(), kind, a)
func ev_fast(kind: String, a: Array = []) -> void:
	if online(): _evf.rpc(kind, a)
	Game.on_event(me(), kind, a)
func req(kind: String, a: Array = []) -> void:
	if is_host(): Game.on_request(me(), kind, a)
	else: _rq.rpc_id(1, kind, a)
func to(peer: int, kind: String, a: Array = []) -> void:
	if peer == me(): Game.on_event(me(), kind, a)
	elif players.has(peer): _ev.rpc_id(peer, kind, a)
func snap(b: PackedByteArray) -> void:
	if online(): _snap.rpc(b)
func my_state(b: PackedByteArray) -> void:
	if online(): _st.rpc(b)

@rpc("any_peer", "call_remote", "reliable") func _ev(kind: String, a: Array) -> void: _dispatch(kind, a)
@rpc("any_peer", "call_remote", "unreliable", 2) func _evf(kind: String, a: Array) -> void: _dispatch(kind, a)
func _dispatch(kind: String, a: Array) -> void:
	var id := multiplayer.get_remote_sender_id()
	if kind.begins_with("h_") and id != 1: return
	if players.has(id): Game.on_event(id, kind, a)
@rpc("any_peer", "call_remote", "reliable") func _rq(kind: String, a: Array) -> void:
	var id := multiplayer.get_remote_sender_id()
	if multiplayer.is_server() and players.has(id): Game.on_request(id, kind, a)
@rpc("authority", "call_remote", "unreliable_ordered", 1) func _snap(b: PackedByteArray) -> void:
	if Game.world: Game.world.read_snap(b)
@rpc("any_peer", "call_remote", "unreliable_ordered", 3) func _st(b: PackedByteArray) -> void:
	if Game.world: Game.world.read_state(multiplayer.get_remote_sender_id(), b)
