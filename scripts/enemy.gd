extends CharacterBody2D

var speed = 70.0
var hp = 3
var damage = 10.0
var player_ref = null
var cheat_boss = false
var prank_texture = null

func _ready():
	_update_sprite()

func _physics_process(delta):
	if not player_ref or not is_instance_valid(player_ref): return
	if get_tree().current_scene.has_node("GameOver"): return
	
	var dir = (player_ref.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
	
	if global_position.distance_to(player_ref.global_position) < 28:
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

func _update_sprite():
	if prank_texture:
		$Sprite2D.texture = prank_texture
		$Sprite2D.centered = true
		return
	var img = Image.create(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx = 10
	var cy = 10
	for r in range(9, 0, -1):
		for angle in range(0, 360, 4):
			var px = cx + cos(deg_to_rad(angle)) * r
			var py = cy + sin(deg_to_rad(angle)) * r
			if px >= 0 and px < 20 and py >= 0 and py < 20:
				img.set_pixel(px, py, Color(0.75, 0.15, 0.15))
	img.set_pixel(cx, cy - 2, Color(0, 0, 0))
	img.set_pixel(cx, cy + 2, Color(0, 0, 0))
	
	var tex = ImageTexture.create_from_image(img)
	$Sprite2D.texture = tex
	$Sprite2D.centered = true
