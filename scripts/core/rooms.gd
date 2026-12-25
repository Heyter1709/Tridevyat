class_name Rooms
extends RefCounted
## Комнаты: короткий код вместо адреса, виды сетей, список недавних. Посредника нет: код и есть адрес хозяина, записанный буквами.
const ABC := "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"
const SALT := 0x5A3C96E1
const LIKE := {"А": "A", "В": "B", "Е": "E", "К": "K", "М": "M", "Н": "H", "Р": "P", "С": "C", "Т": "T", "Х": "X", "У": "Y", "З": "3"}
static func _sum(ip: int, port: int) -> int: var h := (ip * 2654435 + port * 40503) & 0xFFFFFFFFFF; h ^= h >> 13; h = (h * 1597334) & 0xFFFFFFFFFF; return (h ^ h >> 17) & 0xFFFF
static func code(ip: String, port: int) -> String:
	var q := ip.split("."); if q.size() != 4: return ""
	var v := 0; for x in q: v = v << 8 | (int(x) & 255)
	var std := port == Net.PORT; var k := ((v ^ SALT) << 8 | (_sum(v, port) & 255)) if std else ((v ^ SALT) << 28 | (port & 65535) << 12 | (_sum(v, port) & 4095)); var s := ""
	for i in (8 if std else 12): s = ABC[k & 31] + s; k >>= 5
	return s.left(4) + "-" + s.substr(4) if std else s.left(4) + "-" + s.substr(4, 4) + "-" + s.substr(8)
## Понимает код, адрес и адрес с портом. Возвращает [адрес, порт] или пусто.
static func parse(t: String) -> Array:
	t = t.strip_edges(); var p := t.get_slice(":", 0).strip_edges()
	if p.count(".") == 3 and p.is_valid_ip_address(): return [p, clampi(int(t.get_slice(":", 1)), 1024, 65535) if t.contains(":") and int(t.get_slice(":", 1)) > 0 else Net.PORT]
	var s := ""; for c in t.to_upper(): var d: String = LIKE.get(c, c); if ABC.contains(d): s += d
	if s.length() not in [8, 12]: return []
	var k := 0; for c in s: k = k << 5 | ABC.find(c)
	var std := s.length() == 8; var v := ((k >> 8) & 0xFFFFFFFF) ^ SALT if std else ((k >> 28) & 0xFFFFFFFF) ^ SALT; var port := Net.PORT if std else (k >> 12) & 65535
	if _sum(v, port) & (255 if std else 4095) != k & (255 if std else 4095): return []
	return ["%d.%d.%d.%d" % [v >> 24 & 255, v >> 16 & 255, v >> 8 & 255, v & 255], port]
## Какая это сеть и насколько адрес полезен друзьям.
static func net_of(ip: String) -> Array:
	if ip.begins_with("26."): return ["Radmin VPN", 1]
	if ip.begins_with("25."): return ["Hamachi", 1]
	if ip.begins_with("100."): return ["Tailscale", 1]
	if ip.begins_with("192.168.56.") or ip.begins_with("192.168.99.") or ip.begins_with("172."): return ["Другая сеть", 4]
	if ip.begins_with("192.168.") or ip.begins_with("10."): return ["Домашняя сеть", 2]
	return ["Сеть", 3]
## Все коды нынешней комнаты: [сеть, код, адрес]
static func codes() -> Array:
	var o := []; if Net.upnp_state.begins_with("ok:") and Net.upnp_state.substr(3).count(".") == 3: o.append(["Через интернет", code(Net.upnp_state.substr(3), Net.port), Net.upnp_state.substr(3), 0])
	for ip: String in Net.local_ips(): var q := net_of(ip); o.append([q[0], code(ip, Net.port), ip, q[1]])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3])
	if o.any(func(a: Array) -> bool: return a[3] < 4): o = o.filter(func(a: Array) -> bool: return a[3] < 4)
	return o
## Куда кричать о комнате: общая сеть и сети VPN, у них свой широкий адрес.
static func shouts() -> Array:
	var o := ["255.255.255.255"]
	for ip: String in Net.local_ips(): var q := ip.split("."); var a := "%s.255.255.255" % q[0] if q[0] in ["25", "26"] else "%s.%s.%s.255" % [q[0], q[1], q[2]]; if a not in o: o.append(a)
	return o
static func remember(nm: String, ip: String, port: int) -> void:
	var l: Array = (Save.p.rooms as Array).filter(func(q: Variant) -> bool: return q is Dictionary and not (q.get("ip") == ip and int(q.get("port", 0)) == port)); l.push_front({"n": nm.left(28), "ip": ip, "port": port}); Save.p.rooms = l.slice(0, 5); Save.save()
