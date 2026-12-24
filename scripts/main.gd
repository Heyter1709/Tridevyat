extends Node3D
## Точка входа. Флаги для проверки: --autostart solo|host|join, --ip, --depth N, --obj, --cls, --bot, --god, --shot файл@секунда, --quit секунд
func _ready() -> void:
	Game.root = self; Game.ui = Ui.new(); add_child(Game.ui); Net.failed.connect(func(m: String) -> void: Game.to_menu(m)); var a := Array(OS.get_cmdline_user_args())
	if a.has("--dev"): Dev.start(self, a); return
	Game.apply_window(); Game.apply_view(); Game.to_menu()
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: Save.save(); Net.leave()
