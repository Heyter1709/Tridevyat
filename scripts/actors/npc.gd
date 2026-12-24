class_name Npc
extends Node
## Дыхание и взгляд жителей Заставы.
var m: Node3D
var j := {}
var t := randf() * 9.0
func _ready() -> void: _walk(m)
func _walk(n: Node) -> void:
	for c in n.get_children(): if c is Node3D: j[String(c.name)] = c
	for c in n.get_children(): _walk(c)
func _process(dt: float) -> void:
	t += dt
	if j.has("torso"): j.torso.rotation = Vector3(sin(t * 1.3) * 0.025, sin(t * 0.5) * 0.05, 0)
	if j.has("tail"): j.tail.rotation = Vector3(sin(t * 1.7) * 0.12, sin(t * 1.1) * 0.35, 0)
	if j.has("head"):
		var ya := sin(t * 0.4) * 0.3; var c := m.get_viewport().get_camera_3d()
		if c and Game.state == "hub":
			var l := m.to_local(c.global_position); if l.length() < 7.0: ya = clampf(atan2(-l.x, -l.z), -1.0, 1.0)
		j.head.rotation = (j.head.rotation as Vector3).lerp(Vector3(sin(t * 0.9) * 0.04, ya, 0), dt * 4.0)
