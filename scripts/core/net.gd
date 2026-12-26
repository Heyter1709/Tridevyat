extends Node
## Сеть. Все удалённые вызовы живут в этом узле: он есть у всех и путь его не меняется.
## Хозяин решает за врагов, задачи и карту; каждый игрок сам отвечает за своё тело, здоровье и вещи.
signal roster_changed
signal failed(msg: String)
signal joined
const PORT := 27015
const LAN_PORT := 27016
const PROTO := 10          ## менять при несовместимых изменениях
const MAX := 4
const ROOM := {"name": "Комната", "max": 4, "lock": false, "pause": true, "late": true, "mode": "path", "heat": 0}
var room := ROOM.duplicate()  ## уклад комнаты, его задаёт хозяин
var _pass := ""               ## пароль знает только хозяин, гости шлют его отпечаток
var _my_pass := ""
var _rid := 0
var _bans := {}
var ready_me := false
func set_room(k: String, v: Variant) -> void:
	if not is_host(): return
	room[k] = v; if live(): _room.rpc(room)
	roster_changed.emit()
@rpc("authority", "call_remote", "reliable") func _room(r: Dictionary) -> void:
	room = ROOM.duplicate(); for k: String in ROOM: if r.has(k) and typeof(r[k]) == typeof(ROOM[k]): room[k] = r[k]
	room.name = String(room.name).left(28); roster_changed.emit()
func kick(id: int) -> void:
	if mode != "host" or id == 1: return
	var e := multiplayer.multiplayer_peer as ENetMultiplayerPeer; var q := e.get_peer(id) if e else null; if q and not q.get_remote_address().begins_with("127."): _bans[q.get_remote_address()] = true
	_refuse.rpc_id(id, "Хозяин комнаты попросил вас выйти."); await get_tree().create_timer(0.5).timeout
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer and id in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(id)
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
var waiting := {}          ## у хозяина: кто пришёл посреди похода и войдёт на следующей земле
var spectate := false      ## у гостя: ждём, пока артель перейдёт в новую землю
var _key := 0              ## по нему хозяин узнаёт вернувшегося после обрыва
var _keys := {}            ## номер -> ключ
var _addr := ["", 0]
var _back := 0.0           ## сколько ещё пытаемся вернуться
var _retry := 0.0
var _heard := 0.0          ## сколько секунд от хозяина ни слова
signal link(state: String) ## back: связь восстановлена, lost: возвращаемся, wait: ждём следующей земли

## Слабый компьютер может грузить землю дольше полминуты и всё это время молчать. Обычный срок
## ожидания (5 секунд) в таком случае выкидывал товарища в меню, поэтому терпим до полутора минут.
func _patience(id: int) -> void:
	var e := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if e == null or (mode == "client" and id != 1): return # прямая связь у гостя только с хозяином
	var q := e.get_peer(id)
	if q: q.set_timeout(64, 45000, 90000)
## Пока связь восстанавливается, номер остаётся прежним: у закрытого соединения его не спросить.
var _me := 1
func me() -> int:
	var e := multiplayer.multiplayer_peer
	if e and e.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED: _me = multiplayer.get_unique_id()
	return _me
func is_host() -> bool: return mode != "client"
func online() -> bool: return mode == "host" or mode == "client"
func live() -> bool: return online() and _back <= 0.0
func count() -> int: return maxi(players.size(), 1)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(_on_gone)
	multiplayer.peer_connected.connect(_patience)
	multiplayer.connected_to_server.connect(func() -> void: _join_t = 0.0; _heard = 0.0; _patience(1); _register.rpc_id(1, PROTO, my_info(), _key, _back > 0.0, _my_pass))
	multiplayer.connection_failed.connect(_no_way)
	multiplayer.server_disconnected.connect(_lost)
func _no_way() -> void:
	if _back > 0.0: _retry = 1.5; return
	leave(); failed.emit("Не удалось подключиться. Проверьте адрес и порт %d у хозяина игры." % port)
## Связь пропала, но хозяин не прощался: возвращаемся сами, меню тут ни при чём.
func _lost() -> void:
	if mode != "client": return
	if players.is_empty(): leave(); failed.emit("Хозяин игры отключился."); return
	if _back <= 0.0: _back = 40.0; link.emit("lost")
	_retry = 1.0
func _again() -> void:
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer: multiplayer.multiplayer_peer.close()
	var e := ENetMultiplayerPeer.new()
	if e.create_client(_addr[0], _addr[1]) == OK: multiplayer.multiplayer_peer = e
	_retry = 6.0

func my_info() -> Dictionary:
	var c: String = Save.p.cls; var pa := Save.paint_of(c)
	return {"name": String(Save.p.name).left(18), "cls": c, "pa": (pa[0] as Color).to_html(false), "pb": (pa[1] as Color).to_html(false), "w": Save.cls_weapon(c), "lvl": 1, "sk": Skins.mine(), "ready": ready_me}

func solo() -> void:
	_close(); mode = "solo"; players = {1: my_info()}; roster_changed.emit()

func host(p: int, upnp: bool) -> Error:
	_close(); port = p; var e := ENetMultiplayerPeer.new(); var err := e.create_server(p, MAX - 1)
	if err != OK: return err
	multiplayer.multiplayer_peer = e; mode = "host"; _pass = ""; _bans = {}; _rid = randi() | 1; room = ROOM.duplicate(); room.name = "Артель: %s" % String(Save.p.name).left(18); players = {1: my_info()}; _tx = PacketPeerUDP.new(); _tx.set_broadcast_enabled(true); _shout = Rooms.shouts(); roster_changed.emit()
	if upnp: _open_port()
	return OK

func join(ip: String, p: int, pw: String = "") -> Error:
	_close(); _my_pass = print_of(pw); ready_me = false; port = p; var e := ENetMultiplayerPeer.new(); var err := e.create_client(ip, p)
	if err != OK: return err
	multiplayer.multiplayer_peer = e; mode = "client"; _join_t = 8.0; _addr = [ip, p]; _key = randi() | 1; _patience(1); return OK

## Пароль по сети не ходит: только его отпечаток.
func print_of(pw: String) -> String: return "" if pw == "" else ("tridevyat:" + pw).sha256_text()
var _shout := []
func leave() -> void:
	_close(); mode = "none"; players = {}; roster_changed.emit()

func _close() -> void:
	_join_t = 0.0; _back = 0.0; _retry = 0.0; spectate = false; waiting = {}; _keys = {}
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		var e := multiplayer.multiplayer_peer as ENetMultiplayerPeer
		if mode == "host" and e.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and multiplayer.get_peers().size() > 0: _refuse.rpc("Хозяин игры закрыл Заставу."); e.host.flush()
		e.close()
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
	if _back > 0.0:
		_back -= dt; _retry -= dt
		if _back <= 0.0: leave(); failed.emit("Связь с хозяином игры потеряна."); return
		if _retry <= 0.0: _again()
	elif mode == "client" and players.size() > 0: _heard += dt
	if mode == "host":
		_pulse -= dt
		if _pulse <= 0.0: _pulse = 1.0; _beat.rpc()
	if _tx:
		_tt -= dt
		if _tt <= 0.0:
			_tt = 1.0; var pk := JSON.stringify({"g": "tridevyat", "v": PROTO, "i": _rid, "n": players[1].name, "c": players.size() + waiting.size(), "p": port, "r": room.name, "m": room.max, "l": room.lock, "d": room.mode, "s": ("run" if room.late else "shut") if Game.in_run() else ("hub" if Game.state == "hub" else "lobby")}).to_utf8_buffer()
			for ad: String in _shout: _tx.set_dest_address(ad, LAN_PORT); _tx.put_packet(pk)
	if _rx:
		while _rx.get_available_packet_count() > 0:
			var d: Variant = JSON.parse_string(_rx.get_packet().get_string_from_utf8()); var ip := _rx.get_packet_ip()
			if d is Dictionary and d.get("g") == "tridevyat" and ip != "": _found(ip, d)
		for k: String in lan.keys():
			if Time.get_ticks_msec() - int(lan[k].t) > 3500: lan.erase(k)

## Одна комната может отозваться из нескольких сетей: берём ту, что ближе.
func _found(ip: String, d: Dictionary) -> void:
	var k := str(d.get("i", "%s:%s" % [ip, d.get("p", PORT)])).left(24); var now := Time.get_ticks_msec(); var md := String(d.get("d", "path"))
	if lan.has(k) and lan[k].ip != ip and now - int(lan[k].t) < 2500 and int(Rooms.net_of(lan[k].ip)[1]) % 4 <= int(Rooms.net_of(ip)[1]) % 4: return
	if lan.size() > 30 and not lan.has(k): return
	lan[k] = {"ip": ip, "port": clampi(int(d.get("p", PORT)), 1, 65535), "name": String(d.get("n", "?")).left(18), "room": String(d.get("r", "Комната")).left(28), "count": int(d.get("c", 1)), "max": clampi(int(d.get("m", 4)), 1, MAX), "lock": bool(d.get("l", false)), "mode": md if Data.MODES.has(md) else "path", "st": String(d.get("s", "lobby")).left(6), "v": int(d.get("v", 0)), "t": now}
var _pulse := 0.0
@rpc("authority", "call_remote", "unreliable") func _beat() -> void: _heard = 0.0
func silence() -> float: return _heard if mode == "client" and _back <= 0.0 else 0.0

# ---------- Состав артели ----------
func _clean(i: Dictionary) -> Dictionary:
	var c := String(i.get("cls", "smith")); var w := String(i.get("w", "pishal"))
	return {"name": String(i.get("name", "Чур")).strip_edges().left(18), "cls": c if Data.CLASSES.has(c) else "smith", "pa": String(i.get("pa", "ffffff")).left(8), "pb": String(i.get("pb", "ffffff")).left(8), "w": w if Data.WEAPONS.has(w) else "pishal", "lvl": int(i.get("lvl", 1)), "sk": Skins.clean(i.get("sk")), "ready": bool(i.get("ready", false))}

@rpc("any_peer", "call_remote", "reliable") func _register(proto: int, info: Dictionary, key: int = 0, again: bool = false, pw: String = "") -> void:
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id(); var why := ""
	if proto != PROTO: why = "Версии игры не совпадают. Обновите игру у всех участников."
	if why == "" and key != 0: # вернулся после обрыва: прежнюю его тень убираем
		for o: int in _keys.keys(): if int(_keys[o]) == key and o != id: _keys.erase(o); waiting.erase(o); _on_gone(o); if o in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(o)
	var e := multiplayer.multiplayer_peer as ENetMultiplayerPeer; var who := e.get_peer(id) if e else null
	if why == "" and who and _bans.has(who.get_remote_address()): why = "Хозяин комнаты попросил вас выйти."
	if why == "" and _pass != "" and pw != _pass: why = "#pass" if pw == "" else "#badpass"
	if why == "" and players.size() + waiting.size() >= int(room.max): why = "В комнате нет мест."
	if why == "" and Game.in_run() and not room.late and not again: why = "Артель уже в походе, а посреди пути эта комната не пускает."
	if why != "":
		_refuse.rpc_id(id, why); await get_tree().create_timer(0.6).timeout
		if multiplayer.multiplayer_peer is ENetMultiplayerPeer and id in multiplayer.get_peers(): multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	_keys[id] = key; _room.rpc_id(id, room)
	if Game.in_run(): waiting[id] = _clean(info); _roster.rpc_id(id, players); _wait.rpc_id(id); Game.ui.toast("%s ждёт у ворот: войдёт на следующей земле" % waiting[id].name); return
	players[id] = _clean(info); _roster.rpc(players); roster_changed.emit(); _hello.rpc_id(id); Game.on_peer_joined(id)
## Перед каждой новой землёй хозяин впускает ожидающих.
func admit() -> void:
	if waiting.is_empty(): return
	for id: int in waiting: players[id] = waiting[id]; _hello.rpc_id(id)
	waiting = {}; _roster.rpc(players); roster_changed.emit()
@rpc("authority", "call_remote", "reliable") func _hello() -> void: spectate = false; var b := _back > 0.0; _back = 0.0; _heard = 0.0; link.emit("back") if b else null
@rpc("authority", "call_remote", "reliable") func _wait() -> void: _back = 0.0; _heard = 0.0; spectate = true; link.emit("wait")

@rpc("authority", "call_remote", "reliable") func _refuse(msg: String) -> void: leave(); failed.emit(msg)
@rpc("authority", "call_remote", "reliable") func _roster(p: Dictionary) -> void:
	var first := not players.has(me()); players = p; roster_changed.emit()
	if first and players.has(me()): joined.emit(); Rooms.remember(String(room.name), _addr[0], _addr[1])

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
	waiting.erase(id)
	if not multiplayer.is_server() and id == 1 or not players.has(id): return
	var n: String = players[id].name; players.erase(id); roster_changed.emit(); Game.on_peer_left(id, n)
	if multiplayer.is_server(): _roster.rpc(players)

# ---------- Общие события ----------
## Событие видят все, включая отправителя. Имена на h_ разрешены только хозяину.
func ev(kind: String, a: Array = []) -> void:
	if live(): _ev.rpc(kind, a)
	Game.on_event(me(), kind, a)
func ev_fast(kind: String, a: Array = []) -> void:
	if live(): _evf.rpc(kind, a)
	Game.on_event(me(), kind, a)
func req(kind: String, a: Array = []) -> void:
	if is_host(): Game.on_request(me(), kind, a)
	elif live(): _rq.rpc_id(1, kind, a)
func to(peer: int, kind: String, a: Array = []) -> void:
	if peer == me(): Game.on_event(me(), kind, a)
	elif players.has(peer): _ev.rpc_id(peer, kind, a)
func snap(b: PackedByteArray) -> void:
	if live(): _snap.rpc(b)
## Живой голос идёт своей дорожкой и без повторов: опоздавшее слово никому не нужно.
func talk(b: PackedByteArray) -> void:
	if live(): _tk.rpc(b)
@rpc("any_peer", "call_remote", "unreliable", 4) func _tk(b: PackedByteArray) -> void:
	var id := multiplayer.get_remote_sender_id(); if players.has(id): Talk.hear(id, b)
func my_state(b: PackedByteArray) -> void:
	if live(): _st.rpc(b)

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
