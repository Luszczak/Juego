extends CanvasLayer

func _ready():
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.8)
	overlay.size = Vector2(960, 640)
	overlay.position = Vector2(0, 0)
	add_child(overlay)
	
	var main = get_tree().current_scene
	var score = main.score if main else 0
	var wave = main.wave if main else 0
	
	var title = Label.new()
	title.text = "GAME OVER"
	title.position = Vector2(0, 200)
	title.size = Vector2(960, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	title.add_theme_font_size_override("font_size", 56)
	add_child(title)
	
	var info = Label.new()
	info.text = "Oleada: " + str(wave) + "  |  Puntos: " + str(score)
	info.position = Vector2(0, 280)
	info.size = Vector2(960, 40)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_color_override("font_color", Color(1, 1, 1))
	info.add_theme_font_size_override("font_size", 24)
	add_child(info)
	
	_add_button("REINICIAR", 360, _on_restart)
	_add_button("MENU PRINCIPAL", 420, _on_menu)

func _add_button(text, y, callback):
	var btn = Button.new()
	btn.text = text
	btn.size = Vector2(380, 44)
	btn.position = Vector2((960 - 380) / 2, y)
	btn.add_theme_font_size_override("font_size", 20)
	btn.connect("pressed", callback)
	add_child(btn)

func _on_restart():
	var main = get_tree().current_scene
	if main.has_method("restart_game"):
		main.restart_game()

func _on_menu():
	get_tree().paused = false
	call_deferred("_reload_scene")

func _reload_scene():
	get_tree().change_scene_to_file("res://scenes/main.tscn")
