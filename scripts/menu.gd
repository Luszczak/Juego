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
	current_res = 0
	fullscreen = false
	_build_main()
	_build_options()
	options_container.hide()

func _build_main():
	main_container = Control.new()
	add_child(main_container)
	
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.1, 1)
	bg.size = Vector2(960, 640)
	bg.position = Vector2(0, 0)
	main_container.add_child(bg)
	
	var title = Label.new()
	title.text = "SURVIVAL SHOOTER"
	title.position = Vector2(0, 100)
	title.size = Vector2(960, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.2, 0.6, 1))
	title.add_theme_font_size_override("font_size", 48)
	main_container.add_child(title)
	
	var subtitle = Label.new()
	subtitle.text = "Sobrevive a las oleadas de enemigos"
	subtitle.position = Vector2(0, 160)
	subtitle.size = Vector2(960, 30)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	subtitle.add_theme_font_size_override("font_size", 18)
	main_container.add_child(subtitle)
	
	var btn_y = 260
	var btn_w = 240
	var btn_h = 44
	var btn_gap = 10
	
	for b in [["JUGAR", "_on_jugar"], ["OPCIONES", "_on_opciones"], ["SALIR", "_on_salir"]]:
		var btn = Button.new()
		btn.text = b[0]
		btn.size = Vector2(btn_w, btn_h)
		btn.position = Vector2((960 - btn_w) / 2, btn_y)
		btn.add_theme_font_size_override("font_size", 20)
		main_container.add_child(btn)
		btn.connect("pressed", Callable(self, b[1]))
		btn_y += btn_h + btn_gap

func _build_options():
	options_container = Control.new()
	add_child(options_container)
	
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.1, 1)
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
	
	var back = Button.new()
	back.text = "VOLVER"
	back.size = Vector2(240, 44)
	back.position = Vector2((960 - 240) / 2, 420)
	back.add_theme_font_size_override("font_size", 20)
	back.connect("pressed", Callable(self, "_back_to_menu"))
	options_container.add_child(back)

func _on_jugar():
	get_tree().paused = false
	queue_free()

func _on_opciones():
	main_container.hide()
	options_container.show()

func _on_salir():
	get_tree().quit()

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

func _back_to_menu():
	options_container.hide()
	main_container.show()
