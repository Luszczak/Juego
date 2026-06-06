extends CanvasLayer

var main_container: Control
var options_container: Control

var resolutions = [
	{"label": "1920x1080", "w": 1920, "h": 1080},
	{"label": "1600x900", "w": 1600, "h": 900},
	{"label": "1280x720", "w": 1280, "h": 720},
	{"label": "960x640", "w": 960, "h": 640}
]
var current_res = 0
var fullscreen = false

func _ready():
	process_mode = PROCESS_MODE_WHEN_PAUSED
	_build_main()
	_build_options()
	options_container.hide()

func _build_main():
	main_container = Control.new()
	add_child(main_container)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.size = Vector2(960, 640)
	bg.position = Vector2(0, 0)
	main_container.add_child(bg)
	
	var title = Label.new()
	title.text = "PAUSA"
	title.position = Vector2(0, 180)
	title.size = Vector2(960, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.2, 0.6, 1))
	title.add_theme_font_size_override("font_size", 40)
	main_container.add_child(title)
	
	_add_btn("REANUDAR", 280, _on_resume)
	_add_btn("OPCIONES", 340, _on_options)
	_add_btn("VOLVER AL MENU", 400, _on_menu)

func _add_btn(text, y, callback):
	var btn = Button.new()
	btn.text = text
	btn.size = Vector2(300, 44)
	btn.position = Vector2((960 - 300) / 2, y)
	btn.add_theme_font_size_override("font_size", 20)
	btn.connect("pressed", callback)
	main_container.add_child(btn)

func _build_options():
	options_container = Control.new()
	add_child(options_container)
	
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.size = Vector2(960, 640)
	bg.position = Vector2(0, 0)
	options_container.add_child(bg)
	
	var title = Label.new()
	title.text = "OPCIONES"
	title.position = Vector2(0, 80)
	title.size = Vector2(960, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.2, 0.6, 1))
	title.add_theme_font_size_override("font_size", 40)
	options_container.add_child(title)
	
	var res_label = Label.new()
	res_label.text = "Resolucion"
	res_label.position = Vector2((960 - 300) / 2, 180)
	res_label.size = Vector2(300, 30)
	res_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	res_label.add_theme_font_size_override("font_size", 18)
	options_container.add_child(res_label)
	
	var res_btn = Button.new()
	res_btn.name = "ResButton"
	res_btn.text = resolutions[current_res].label
	res_btn.size = Vector2(300, 40)
	res_btn.position = Vector2((960 - 300) / 2, 215)
	res_btn.add_theme_font_size_override("font_size", 18)
	res_btn.connect("pressed", Callable(self, "_toggle_resolution"))
	options_container.add_child(res_btn)
	
	var fs_label = Label.new()
	fs_label.text = "Pantalla completa"
	fs_label.position = Vector2((960 - 300) / 2, 280)
	fs_label.size = Vector2(200, 30)
	fs_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	fs_label.add_theme_font_size_override("font_size", 18)
	options_container.add_child(fs_label)
	
	var fs_btn = Button.new()
	fs_btn.name = "FSButton"
	fs_btn.text = "No"
	fs_btn.size = Vector2(100, 40)
	fs_btn.position = Vector2((960 - 300) / 2 + 200, 275)
	fs_btn.add_theme_font_size_override("font_size", 18)
	fs_btn.connect("pressed", Callable(self, "_toggle_fullscreen"))
	options_container.add_child(fs_btn)
	
	_add_opt_btn("VOLVER", 420, _back_to_main)

func _add_opt_btn(text, y, callback):
	var btn = Button.new()
	btn.text = text
	btn.size = Vector2(240, 44)
	btn.position = Vector2((960 - 240) / 2, y)
	btn.add_theme_font_size_override("font_size", 20)
	btn.connect("pressed", callback)
	options_container.add_child(btn)

func _toggle_resolution():
	current_res = (current_res + 1) % resolutions.size()
	var r = resolutions[current_res]
	options_container.get_node("ResButton").text = r.label
	DisplayServer.window_set_size(Vector2i(r.w, r.h))

func _toggle_fullscreen():
	fullscreen = not fullscreen
	options_container.get_node("FSButton").text = "Si" if fullscreen else "No"
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _back_to_main():
	options_container.hide()
	main_container.show()

func _on_resume():
	get_tree().paused = false
	queue_free()

func _on_options():
	main_container.hide()
	options_container.show()

func _on_menu():
	get_tree().paused = false
	var main = get_tree().current_scene
	if main.has_method("_show_menu"):
		main._show_menu()
	queue_free()
