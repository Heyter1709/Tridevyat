class_name Post
extends CanvasLayer
## Последний слой картинки: тонировка под землю, резкость, рывок, удар. Рисуется под всеми окнами.
const GRADE := {
	"swamp": [Vector3(0.0, 0.035, 0.04), Vector3(1.02, 1.05, 0.97), Vector3(0.0, 0.035, 0.05)],
	"mines": [Vector3(0.03, 0.012, 0.055), Vector3(1.08, 1.0, 0.92), Vector3(0.05, 0.01, 0.08)],
	"burnt": [Vector3(0.022, 0.012, 0.055), Vector3(1.05, 1.01, 0.93), Vector3(0.09, 0.01, 0.02)],
	"koschei": [Vector3(0.008, 0.016, 0.034), Vector3(1.03, 1.03, 1.02), Vector3(0.0, 0.01, 0.09)],
	"steppe": [Vector3(0.012, 0.014, 0.05), Vector3(1.05, 1.02, 0.92), Vector3(0.05, 0.03, 0.0)],
	"rifei": [Vector3(0.0, 0.014, 0.05), Vector3(1.02, 1.02, 1.03), Vector3(0.0, 0.02, 0.07)],
	"luko": [Vector3(0.0, 0.03, 0.05), Vector3(1.05, 1.02, 0.95), Vector3(0.0, 0.04, 0.05)],
	"baikal": [Vector3(0.0, 0.016, 0.05), Vector3(1.05, 1.02, 0.96), Vector3(0.02, 0.03, 0.05)],
	"dno": [Vector3(0.004, 0.02, 0.05), Vector3(1.04, 1.03, 0.99), Vector3(0.0, 0.03, 0.08)],
	"iriy": [Vector3(0.03, 0.014, 0.05), Vector3(1.07, 1.02, 0.94), Vector3(0.07, 0.04, 0.03)],
	"kapishche": [Vector3(0.016, 0.01, 0.04), Vector3(1.05, 1.01, 0.96), Vector3(0.08, 0.0, 0.03)],
	"nav": [Vector3(0.02, 0.012, 0.045), Vector3(1.0, 1.06, 0.97), Vector3(0.03, 0.05, 0.05)],
	"hub": [Vector3(0.035, 0.012, 0.05), Vector3(1.07, 1.01, 0.93), Vector3(0.07, 0.01, 0.07)],
}
var m: ShaderMaterial
var w: World
var dash := 0.0
func _init(world: World) -> void:
	w = world; layer = 1; m = ShaderMaterial.new(); m.shader = load("res://shaders/screen.gdshader"); var g: Array = GRADE[w.desc.biome]
	m.set_shader_parameter("shade", g[0]); m.set_shader_parameter("light", g[1]); m.set_shader_parameter("edge", g[2]); m.set_shader_parameter("sharp", [0.0, 0.25, 0.4, 0.45][int(Save.opt("quality"))])
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.material = m; add_child(r)
func _process(dt: float) -> void:
	var p := w.me
	if p == null: return
	var h := Game.ui.hud; dash = move_toward(dash, 1.0 if p.dash_t > 0.0 else (0.35 if p.mounted else 0.0), dt * (14.0 if p.dash_t > 0.0 else 4.5))
	m.set_shader_parameter("dash", dash * clampf(0.3 + float(Save.opt("shake")), 0.3, 1.0)); m.set_shader_parameter("hurt", h.red); m.set_shader_parameter("low", clampf(1.0 - p.hpr / 0.3, 0.0, 1.0)); m.set_shader_parameter("ghost", 0.0 if p.ok() else 1.0)
