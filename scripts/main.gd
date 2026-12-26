extends Node3D
## Точка входа. Флаги для проверки: --autostart solo|host|join, --ip, --depth N, --obj, --cls, --bot, --god, --shot файл@секунда, --quit секунд
func _ready() -> void:
	Game.root = self; Game.ui = Ui.new(); add_child(Game.ui); Net.failed.connect(func(m: String) -> void: Game.refused(m)); var a := Array(OS.get_cmdline_user_args())
	if a.has("--dev") and OS.has_feature("editor"): Dev.start(self, a); return # в готовой игре проверочного режима нет
	Game.apply_window(); Game.apply_view(); Game.to_menu()
	if Save.broken > 0: Game.ui.toast("Сохранение изменено не игрой: взята прошлая целая запись" if Save.broken == 1 else "Сохранение изменено не игрой, целой записи нет: всё сначала")
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: Save.save(); Net.leave()
