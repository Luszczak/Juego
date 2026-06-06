extends CharacterBody2D

const WEAPON_DATA = {
	"pistol": {"damage": 15, "fire_rate": 0.25, "ammo": 9999, "max_ammo": 9999, "bullet_speed": 600, "spread": 2, "bullets": 1, "name": "Pistola", "reserve": 9999, "max_reserve": 9999},
	"shotgun": {"damage": 10, "fire_rate": 0.7, "ammo": 8, "max_ammo": 8, "bullet_speed": 500, "spread": 12, "bullets": 5, "name": "Escopeta", "reserve": 96, "max_reserve": 96},
	"smg": {"damage": 8, "fire_rate": 0.07, "ammo": 30, "max_ammo": 30, "bullet_speed": 650, "spread": 4, "bullets": 1, "name": "Subfusil", "reserve": 240, "max_reserve": 240}
}

var speed = 160.0
var health = 100.0
var max_health = 100.0

var weapon_slots = [{"type": "pistol", "ammo": 9999, "reserve": 9999, "max_reserve": 9999}, null]
var current_slot = 0
var fire_cooldown = 0.0
var e_was_down = false

var mouse_aim = Vector2.RIGHT
var map_bounds = Rect2(16, 16, 120 * 32 - 32, 120 * 32 - 32)

func _ready():
	add_to_group("player")
	_setup_inputs()
	_update_sprites()

func _setup_inputs():
	var actions = {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"switch_1": [KEY_1],
		"switch_2": [KEY_2],
		"interact": [KEY_E],
		"reload": [KEY_R]
	}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for key in actions[action]:
				var ev = InputEventKey.new()
				ev.keycode = key
				InputMap.action_add_event(action, ev)

var dead = false

func _process(delta):
	if dead: return
	fire_cooldown -= delta
	
	health = clamp(health, 0, max_health)
	if health <= 0:
		dead = true
		var go = load("res://scripts/game_over.gd").new()
		go.name = "GameOver"
		get_tree().current_scene.add_child(go)
	
	mouse_aim = (get_global_mouse_position() - global_position).normalized()
	rotation = mouse_aim.angle()
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and fire_cooldown <= 0:
		_shoot()
	
	if Input.is_action_just_pressed("switch_1"):
		current_slot = 0
	if Input.is_action_just_pressed("switch_2"):
		if weapon_slots[1] != null:
			current_slot = 1
	
	if Input.is_action_just_pressed("reload"):
		_reload()
	if Input.is_action_just_pressed("interact"):
		_try_pickup()

func _physics_process(delta):
	var dir = Vector2.ZERO
	if Input.is_action_pressed("move_up"): dir.y -= 1
	if Input.is_action_pressed("move_down"): dir.y += 1
	if Input.is_action_pressed("move_left"): dir.x -= 1
	if Input.is_action_pressed("move_right"): dir.x += 1
	
	if dir.length() > 0:
		dir = dir.normalized()
	
	velocity = dir * speed
	move_and_slide()
	global_position = global_position.clamp(map_bounds.position, map_bounds.position + map_bounds.size)

func _shoot():
	var slot = weapon_slots[current_slot]
	if slot == null: return
	var data = WEAPON_DATA[slot.type]
	if slot.ammo <= 0: return
	
	slot.ammo -= 1
	fire_cooldown = data.fire_rate
	
	var bullet_scene = preload("res://scenes/bullet.tscn")
	
	for i in range(data.bullets):
		var bullet = bullet_scene.instantiate()
		var spread_deg = randf_range(-data.spread, data.spread)
		var aim_dir = mouse_aim.rotated(deg_to_rad(spread_deg))
		bullet.direction = aim_dir
		bullet.speed = data.bullet_speed
		bullet.damage = data.damage
		bullet.global_position = $Muzzle.global_position + aim_dir * 4
		get_tree().current_scene.get_node("BulletContainer").add_child(bullet)

func _reload():
	var slot = weapon_slots[current_slot]
	if slot == null: return
	var data = WEAPON_DATA[slot.type]
	if data.max_ammo >= 9999: return
	if slot.ammo >= data.max_ammo: return
	if slot.reserve <= 0: return
	var needed = data.max_ammo - slot.ammo
	var taken = min(needed, slot.reserve)
	slot.ammo += taken
	slot.reserve -= taken

func _try_pickup():
	var areas = $PickupArea.get_overlapping_areas()
	for area in areas:
		if area.is_in_group("crate") and area.has_method("pickup"):
			area.pickup(self)
			return

func take_damage(amount):
	health -= amount
	modulate = Color(2, 0.5, 0.5)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1)

func add_weapon(w_type):
	var data = WEAPON_DATA[w_type]
	var slot = {"type": w_type, "ammo": data.max_ammo, "reserve": data.max_reserve, "max_reserve": data.max_reserve}
	if weapon_slots[0] != null and weapon_slots[1] != null:
		weapon_slots[current_slot] = slot
	elif weapon_slots[1] == null:
		weapon_slots[1] = slot
		current_slot = 1
	else:
		weapon_slots[0] = slot
		current_slot = 0

func add_ammo():
	var slot = weapon_slots[current_slot]
	if slot == null: return
	var data = WEAPON_DATA[slot.type]
	if data.max_ammo >= 9999: return
	slot.reserve = min(slot.reserve + data.max_ammo, slot.max_reserve)

func _update_sprites():
	var img = Image.create(22, 22, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx = 11
	var cy = 11
	for r in range(10, 0, -1):
		for angle in range(0, 360, 4):
			var px = cx + cos(deg_to_rad(angle)) * r
			var py = cy + sin(deg_to_rad(angle)) * r
			if px >= 0 and px < 22 and py >= 0 and py < 22:
				img.set_pixel(px, py, Color(0.15, 0.35, 0.85))
	img.set_pixel(cx + 4, cy - 2, Color(1, 1, 1))
	img.set_pixel(cx + 4, cy + 2, Color(1, 1, 1))
	
	var tex = ImageTexture.create_from_image(img)
	$Sprite2D.texture = tex
	$Sprite2D.centered = true
	
	var wimg = Image.create(14, 4, false, Image.FORMAT_RGBA8)
	wimg.fill(Color(0, 0, 0, 0))
	for x in range(14):
		for y in range(4):
			wimg.set_pixel(x, y, Color(0.1, 0.1, 0.1))
	
	var wtex = ImageTexture.create_from_image(wimg)
	var wsprite = Sprite2D.new()
	wsprite.name = "WeaponSprite"
	wsprite.texture = wtex
	wsprite.position = Vector2(14, 0)
	wsprite.centered = true
	add_child(wsprite)
