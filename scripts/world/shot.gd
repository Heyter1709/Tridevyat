class_name Shot
extends RefCounted
## Летящий снаряд. side: 0 мой (попадания считаю я), 1 чужой игрок (только вид), 2 вражеский (проверяю только себя).
var side := 0
var pos: Vector3
var vel: Vector3
var life := 3.0
var r := 0.06
var grav := 0.0
var homing := 0.0
var bounce := 0
var pierce := 0
var blast := 0.0
var dmg := 0.0
var o := {}
var node: Node3D
var seen := {}
var col := Color.WHITE
var trail := ""
var tt := 0.0
var target: Node3D
var spin := Vector3.ZERO
var owner_id := 0
var on_end := Callable():
	set(f): on_end = f; end_id = f.get_object_id()
var end_id := 0
var back: Node3D        ## к кому вернуться (серп)
var age := 0.0
var far := 0.0            ## предел полёта в шагах, 0: без предела
var gone := 0.0           ## сколько уже пролетел
