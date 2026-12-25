class_name MapView
extends Control
## Большая карта: лист с землёй, поверх него отметки. Колесо приближает.
var hud: Hud
var land := ColorRect.new()
var ink := Control.new()
var zoom := 1.0
var z := 1.0                   ## куда едет приближение
var mid := Vector2.ZERO
var box := Rect2()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE; land.mouse_filter = Control.MOUSE_FILTER_IGNORE; ink.mouse_filter = Control.MOUSE_FILTER_IGNORE; visible = false
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(land); ink.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(ink); ink.draw.connect(_ink)
## Краска земли. Одна и та же для листа и для круга у края.
static func paint(l: Level) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/map.gdshader"); var k := l.look; var lo := Color(k.base[0]).lerp(Color(k.base[1]), 0.38); var hi := Color(k.base[1]).lightened(0.1)
	for q: Array in [["hmap", l.map_h], ["mmap", l.map_m], ["things", l.map_t], ["grid", float(l.N)], ["half_w", l.HALF], ["land_r", l.R + 2.0], ["cell", Level.MAPC], ["water_y", l.water_y], ["lava_y", l.lava_y], ["c_low", lo], ["c_high", hi], ["c_sec", Color(k.sec[1]).lerp(Color(k.sec[0]), 0.28)], ["c_path", Color(k.path[1]).lightened(0.14)], ["c_rock", Color(k.rock[1])], ["c_tree", Color(k.top_c).lerp(Color(k.g_high), 0.35)], ["c_water", Color("2b7f96")], ["h0", l.map_lo], ["h1", l.map_hi]]: m.set_shader_parameter(q[0], q[1])
	return m
func scale_by(d: float) -> void: z = clampf(z * d, 1.0, 5.0); Sfx.play("ui", -14.0, 1.0 + z * 0.08)
func at(p: Vector2) -> Vector2: return box.get_center() + (p - mid) / _span() * box.size.x * 0.5
func _span() -> float: return hud.wide / zoom
func _process(dt: float) -> void:
	var a := hud.map_a; visible = a > 0.01; var w := Game.world
	if not visible or w == null or w.me == null or not w.level.map_h: return
	if not (land.material is ShaderMaterial) or (land.material as ShaderMaterial).get_shader_parameter("hmap") != w.level.map_h: land.material = paint(w.level); zoom = 1.0; z = 1.0
	zoom = lerpf(zoom, z, 1.0 - exp(-dt * 12.0)); var s := size; var side := minf(s.y * 0.86, s.x * 0.62); var c := Vector2(s.x * 0.5, s.y * 0.5 + 16.0); box = Rect2(c - Vector2(side, side) * 0.5, Vector2(side, side))
	var far := maxf(hud.wide - _span(), 0.0); var p := Vector2(w.me.global_position.x, w.me.global_position.z); mid = Vector2(clampf(p.x, -far, far), clampf(p.y, -far, far))
	land.position = box.position; land.size = box.size; var m := land.material as ShaderMaterial; m.set_shader_parameter("center", mid); m.set_shader_parameter("span", _span()); m.set_shader_parameter("alpha", a); queue_redraw(); ink.queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.025, 0.045, 0.8 * hud.map_a)); draw_rect(box.grow(9.0), Color(0.05, 0.045, 0.05, hud.map_a)); draw_rect(box.grow(8.0), Color(Color("a8834a"), hud.map_a), false, 3.0)
func _ink() -> void:
	var w := Game.world; if w == null or w.me == null or hud.cam == null: return
	hud.cv = ink; hud._bigmap(w, w.me, self); hud.cv = hud
