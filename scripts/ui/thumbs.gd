class_name Thumbs
extends Node
## Картинки скинов: снимаются по одной за пару кадров и запоминаются.
static var me: Thumbs
static var _c := {}
var _q := []
var vp: SubViewport
var cam: Camera3D
var piv: Node3D
var _now := []
var _w := 0
static func key(id: String) -> String: return id + ("/" + String(Save.p.cls) if id[0] == "h" else ("/" + Save.cls_weapon(Save.p.cls) if id[0] == "g" and Skins.gun_of(id) == "" else ""))
## Картинка встанет сама, как только будет снята.
static func put(t: TextureRect, id: String) -> void:
	var k := key(id)
	if _c.has(k): t.texture = _c[k]; return
	if DisplayServer.get_name() == "headless": return
	if me == null: me = Thumbs.new(); Game.ui.add_child(me)
	for q: Array in me._q: if q[0] == k: q[2].append(t); return
	me._q.append([k, id, [t]])
static func warm() -> void: var t := TextureRect.new(); for id: String in Skins.all(): put(t, id)
func _ready() -> void: vp = SubViewport.new(); vp.size = Vector2i(192, 192); vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp); cam = Stand.room(vp); piv = Node3D.new(); vp.add_child(piv)
func _process(_dt: float) -> void:
	if _w > 0:
		_w -= 1; if _w > 0: return
		var im := vp.get_texture().get_image(); if im and not im.is_empty(): im.generate_mipmaps(); _c[_now[0]] = ImageTexture.create_from_image(im); for t: Variant in _now[2]: if is_instance_valid(t): (t as TextureRect).texture = _c[_now[0]]
	if _q.is_empty(): return
	_now = _q.pop_front(); var k: String = _now[1][0]; var wh: String = Save.p.cls if k == "h" else (Skins.gun_of(_now[1]) if Skins.gun_of(_now[1]) != "" else Save.cls_weapon(Save.p.cls)); Stand.frame(cam, piv, Stand.model(k, _now[1], wh), k, 1.0); piv.rotation = Vector3(0, 0.45 if k != "g" else 1.25, 0); vp.render_target_update_mode = SubViewport.UPDATE_ONCE; _w = 2
