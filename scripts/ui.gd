extends CanvasLayer

var health_bar: ProgressBar
var health_label: Label
var ammo_label: Label
var wave_label: Label
var score_label: Label

var slot1_bg: ColorRect
var slot2_bg: ColorRect
var slot1_icon: TextureRect
var slot2_icon: TextureRect
var slot1_name: Label
var slot2_name: Label

var minimap_bg: ColorRect
var minimap_tex: TextureRect
var minimap_img: Image
var minimap_size = 150
var minimap_range = 2500

var weapon_tex = {}
var weapon_names = {"pistol": "Pistola", "shotgun": "Escopeta", "smg": "Subfusil"}
var weapon_sprites = {"pistol": "pistola_usp.png", "shotgun": "escopeta_rara.png", "smg": "rifle_m4a1.png"}

func _ready():
	_load_sprites()
	_build_ui()

func _load_sprites():
	for key in weapon_sprites:
		var path = "res://assets/sprites/weapons/" + weapon_sprites[key]
		var tex = load(path)
		if tex:
			var img = tex.get_image()
			var h = 40
			var w = img.get_width() * h / img.get_height()
			w = mini(w, 80)
			img.resize(w, h, Image.INTERPOLATE_NEAREST)
			weapon_tex[key] = ImageTexture.create_from_image(img)

func _build_ui():
	var panel_color = Color(0, 0, 0, 0.55)
	
	var hp_panel = ColorRect.new()
	hp_panel.color = panel_color
	hp_panel.size = Vector2(220, 50)
	hp_panel.position = Vector2(10, 540)
	add_child(hp_panel)
	
	var hp_icon = Label.new()
	hp_icon.text = "VIDA"
	hp_icon.position = Vector2(16, 544)
	hp_icon.add_theme_color_override("font_color", Color(0.3, 0.9, 0.3))
	add_child(hp_icon)
	
	health_bar = ProgressBar.new()
	health_bar.position = Vector2(16, 564)
	health_bar.size = Vector2(180, 16)
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.modulate = Color(0.2, 0.8, 0.2)
	add_child(health_bar)
	
	health_label = Label.new()
	health_label.position = Vector2(150, 564)
	health_label.size = Vector2(50, 16)
	health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	health_label.add_theme_color_override("font_color", Color(1, 1, 1))
	add_child(health_label)
	
	var wp_panel = ColorRect.new()
	wp_panel.color = panel_color
	wp_panel.size = Vector2(240, 110)
	wp_panel.position = Vector2(710, 490)
	add_child(wp_panel)
	
	slot1_bg = ColorRect.new()
	slot1_bg.color = Color(1, 1, 1, 0.1)
	slot1_bg.size = Vector2(226, 44)
	slot1_bg.position = Vector2(717, 496)
	add_child(slot1_bg)
	
	slot1_icon = TextureRect.new()
	slot1_icon.size = Vector2(60, 40)
	slot1_icon.position = Vector2(720, 498)
	slot1_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	slot1_icon.expand = true
	add_child(slot1_icon)
	
	slot1_name = Label.new()
	slot1_name.position = Vector2(785, 500)
	slot1_name.size = Vector2(140, 24)
	slot1_name.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	add_child(slot1_name)
	
	slot2_bg = ColorRect.new()
	slot2_bg.color = Color(0, 0, 0, 0)
	slot2_bg.size = Vector2(226, 44)
	slot2_bg.position = Vector2(717, 542)
	add_child(slot2_bg)
	
	slot2_icon = TextureRect.new()
	slot2_icon.size = Vector2(60, 40)
	slot2_icon.position = Vector2(720, 544)
	slot2_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	slot2_icon.expand = true
	add_child(slot2_icon)
	
	slot2_name = Label.new()
	slot2_name.position = Vector2(785, 546)
	slot2_name.size = Vector2(140, 24)
	slot2_name.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	add_child(slot2_name)
	
	ammo_label = Label.new()
	ammo_label.position = Vector2(720, 588)
	ammo_label.size = Vector2(220, 16)
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_label.add_theme_color_override("font_color", Color(1, 1, 0))
	add_child(ammo_label)
	
	var info_panel = ColorRect.new()
	info_panel.color = Color(0, 0, 0, 0.5)
	info_panel.size = Vector2(150, 40)
	info_panel.position = Vector2(10, 10)
	add_child(info_panel)
	
	wave_label = Label.new()
	wave_label.position = Vector2(16, 14)
	wave_label.add_theme_color_override("font_color", Color(0.3, 0.8, 1))
	add_child(wave_label)
	
	score_label = Label.new()
	score_label.position = Vector2(16, 32)
	score_label.add_theme_color_override("font_color", Color(1, 1, 1))
	add_child(score_label)
	
	minimap_bg = ColorRect.new()
	minimap_bg.color = Color(0, 0, 0, 0.6)
	minimap_bg.size = Vector2(minimap_size + 4, minimap_size + 4)
	minimap_bg.position = Vector2(960 - minimap_size - 14, 10)
	add_child(minimap_bg)
	
	minimap_tex = TextureRect.new()
	minimap_tex.size = Vector2(minimap_size, minimap_size)
	minimap_tex.position = Vector2(960 - minimap_size - 12, 12)
	add_child(minimap_tex)

func update_hud(health, max_health, wdata, slot, wave, score, w1, w2, current_slot, player_pos):
	health_bar.value = health
	health_bar.max_value = max_health
	health_label.text = str(ceil(health))
	
	if slot and wdata:
		if slot.ammo > 999:
			ammo_label.text = wdata.name + "  ∞"
		else:
			ammo_label.text = wdata.name + "  " + str(slot.ammo) + "/" + str(wdata.max_ammo) + " [" + str(slot.reserve) + "]"
	
	_show_slot(slot1_bg, slot1_icon, slot1_name, w1, current_slot == 0)
	_show_slot(slot2_bg, slot2_icon, slot2_name, w2, current_slot == 1)
	
	wave_label.text = "OLEADA " + str(wave)
	score_label.text = str(score) + " pts"
	
	_update_minimap(player_pos)

func _show_slot(bg, icon, name_label, slot_data, is_active):
	bg.color = Color(1, 1, 1, 0.1) if is_active else Color(0, 0, 0, 0)
	if slot_data:
		name_label.text = "[ " + weapon_names.get(slot_data.type, slot_data.type.capitalize()) + " ]"
		name_label.add_theme_color_override("font_color", Color(1, 1, 1) if is_active else Color(0.5, 0.5, 0.5))
		if weapon_tex.has(slot_data.type):
			icon.texture = weapon_tex[slot_data.type]
	else:
		name_label.text = "—"
		name_label.add_theme_color_override("font_color", Color(0.3, 0.3, 0.3))
		icon.texture = null

func _update_minimap(player_pos):
	minimap_img = Image.create(minimap_size, minimap_size, false, Image.FORMAT_RGBA8)
	minimap_img.fill(Color(0, 0.08, 0.15, 0.85))
	
	var cx = minimap_size / 2.0
	var cy = minimap_size / 2.0
	
	var enemies = get_tree().get_nodes_in_group("enemies")
	var crates = get_tree().get_nodes_in_group("crate")
	
	for e in enemies:
		if not is_instance_valid(e): continue
		var rel = e.global_position - player_pos
		var mx = cx + rel.x / minimap_range * minimap_size
		var my = cy + rel.y / minimap_range * minimap_size
		if mx >= 0 and mx < minimap_size and my >= 0 and my < minimap_size:
			_dot(mx, my, 2, Color(1, 0.15, 0.15))
	
	for c in crates:
		if not is_instance_valid(c): continue
		var rel = c.global_position - player_pos
		var mx = cx + rel.x / minimap_range * minimap_size
		var my = cy + rel.y / minimap_range * minimap_size
		if mx >= 0 and mx < minimap_size and my >= 0 and my < minimap_size:
			_dot(mx, my, 2, Color(0.9, 0.7, 0.1))
	
	_dot(cx, cy, 3, Color(0.2, 0.5, 1))
	
	minimap_tex.texture = ImageTexture.create_from_image(minimap_img)

func _dot(cx, cy, r, color):
	for y in range(int(cy) - r, int(cy) + r + 1):
		for x in range(int(cx) - r, int(cx) + r + 1):
			if x >= 0 and x < minimap_size and y >= 0 and y < minimap_size:
				var d = sqrt(float((x - cx) * (x - cx) + (y - cy) * (y - cy)))
				if d <= r:
					minimap_img.set_pixel(x, y, color)
