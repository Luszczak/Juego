extends CharacterBody2D

var hp = 500
var speed = 50.0
var damage = 30.0
var player_ref = null
var cheat_boss = false

func _ready():
	add_to_group("enemies")
	_load_sprite()

func _load_sprite():
	var tex = load("res://assets/sprites/enemies/quiero_gente_competente.jpg")
	if tex:
		var img = tex.get_image()
		var size = 64
		img.resize(size, size, Image.INTERPOLATE_LANCZOS)
		var cx = size / 2
		var cy = size / 2
		var r = size / 2 - 1
		for y in range(size):
			for x in range(size):
				if Vector2(x - cx, y - cy).length() > r:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
		$Sprite2D.texture = ImageTexture.create_from_image(img)
		$Sprite2D.centered = true
		$Sprite2D.scale = Vector2(3, 3)

func _physics_process(delta):
	if not player_ref or not is_instance_valid(player_ref): return
	if get_tree().current_scene.has_node("GameOver"): return
	var dir = (player_ref.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
	if global_position.distance_to(player_ref.global_position) < 48:
		player_ref.take_damage(damage * delta * 3)

func take_damage(amount):
	hp -= amount
	modulate = Color(2, 0.5, 0.5)
	await get_tree().create_timer(0.06).timeout
	modulate = Color(1, 1, 1)
	if hp <= 0:
		var main = get_tree().current_scene
		if main.has_method("on_enemy_killed"):
			main.on_enemy_killed(self)
		queue_free()
