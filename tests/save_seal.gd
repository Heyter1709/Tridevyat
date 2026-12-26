extends SceneTree
## Проверка печати на сохранении. Запускать только с подменённой APPDATA: читает и пишет user://
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	var s: Node = root.get_node("Save"); var a := OS.get_cmdline_user_args(); var p: Dictionary = s.p
	print("ПЕЧАТЬ broken=%d угли=%d всего=%d походов=%d шапки=%d имя_есть=%s файлы=%s" % [s.broken, p.embers, p.embers_total, p.runs, (p.skins as Array).size(), p.name != "", ",".join(Array(DirAccess.get_files_at("user://")).filter(func(x: String) -> bool: return x.begins_with("profile")))])
	for q in a: if q.begins_with("embers="): p.embers = int(q.substr(7)); s.save()
	quit()
