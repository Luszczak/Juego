extends CanvasLayer

var overlay: ColorRect
var cmd_window: ColorRect
var cmd_lines: Label
var shutdown_bg: ColorRect
var shutdown_label: Label

func _ready():
	process_mode = PROCESS_MODE_WHEN_PAUSED
	_build_image()
	_build_cmd()
	_build_shutdown()
	cmd_window.hide()
	shutdown_bg.hide()
	get_tree().paused = true
	_start_sequence()

func _build_image():
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 1)
	overlay.size = Vector2(960, 640)
	overlay.position = Vector2(0, 0)
	add_child(overlay)
	
	var tex_rect = TextureRect.new()
	tex_rect.texture = get_parent().prank_texture
	tex_rect.size = Vector2(960, 640)
	tex_rect.position = Vector2(0, 0)
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	overlay.add_child(tex_rect)

func _build_cmd():
	cmd_window = ColorRect.new()
	cmd_window.color = Color(0.05, 0.05, 0.05, 1)
	cmd_window.size = Vector2(700, 360)
	cmd_window.position = Vector2(130, 140)
	add_child(cmd_window)
	
	var title = Label.new()
	title.text = "C:\\Windows\\system32\\cmd.exe"
	title.position = Vector2(138, 148)
	title.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	title.add_theme_font_size_override("font_size", 14)
	add_child(title)
	
	cmd_lines = Label.new()
	cmd_lines.text = ""
	cmd_lines.position = Vector2(140, 176)
	cmd_lines.size = Vector2(680, 320)
	cmd_lines.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cmd_lines.add_theme_color_override("font_color", Color(0.2, 0.9, 0.2))
	cmd_lines.add_theme_font_size_override("font_size", 16)
	add_child(cmd_lines)

func _build_shutdown():
	shutdown_bg = ColorRect.new()
	shutdown_bg.color = Color(0, 0, 0.1, 1)
	shutdown_bg.size = Vector2(960, 640)
	shutdown_bg.position = Vector2(0, 0)
	add_child(shutdown_bg)
	
	var circle = TextureRect.new()
	var cimg = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	cimg.fill(Color(0, 0, 0, 0))
	for y in range(64):
		for x in range(64):
			var d = Vector2(x - 32, y - 32).length()
			if d > 26 and d < 30:
				cimg.set_pixel(x, y, Color(0.3, 0.5, 1))
	cimg.resize(48, 48, Image.INTERPOLATE_NEAREST)
	circle.texture = ImageTexture.create_from_image(cimg)
	circle.size = Vector2(48, 48)
	circle.position = Vector2(456, 260)
	shutdown_bg.add_child(circle)
	
	shutdown_label = Label.new()
	shutdown_label.text = "Apagando..."
	shutdown_label.position = Vector2(0, 320)
	shutdown_label.size = Vector2(960, 40)
	shutdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shutdown_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	shutdown_label.add_theme_font_size_override("font_size", 24)
	shutdown_bg.add_child(shutdown_label)

func _start_sequence():
	await get_tree().create_timer(3.0).timeout
	cmd_window.show()
	await _type_cmd("Microsoft Windows [Versi" + char(243) + "n 10.0.19045.2965]\n(c) Microsoft Corporation. Todos los derechos reservados.\n\n")
	await _type_cmd("C:\\Users\\Tramposo>shutdown /s /t 0\n\n")
	await _type_cmd(">> Apagando el sistema de " + char(233) + "ste tramposo...\n")
	
	await get_tree().create_timer(1.5).timeout
	cmd_window.hide()
	shutdown_bg.show()
	
	await get_tree().create_timer(1.0).timeout
	shutdown_label.text = ""
	
	await get_tree().create_timer(2.5).timeout
	shutdown_bg.hide()
	overlay.hide()
	
	var msg = Label.new()
	msg.text = "nah, mentira... segui jugando tramposo >:)"
	msg.position = Vector2(0, 300)
	msg.size = Vector2(960, 40)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	msg.add_theme_font_size_override("font_size", 24)
	msg.process_mode = PROCESS_MODE_WHEN_PAUSED
	add_child(msg)
	
	await get_tree().create_timer(2.0).timeout
	get_tree().paused = false
	queue_free()

func _type_cmd(text):
	var current = cmd_lines.text
	var chars_to_add = min(text.length(), 2)
	cmd_lines.text = current + text.substr(0, chars_to_add)
	if text.length() > chars_to_add:
		await get_tree().create_timer(0.03).timeout
		await _type_cmd(text.substr(chars_to_add))
