extends Area2D

var contents = "ammo"
var weapon_type = "shotgun"

func _ready():
	add_to_group("crate")
	_update_sprite()

func pickup(player):
	if contents == "ammo":
		player.add_ammo()
	else:
		player.add_weapon(weapon_type)
	
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.2)
	await tween.finished
	queue_free()

func _update_sprite():
	var img = Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var color = Color(0.9, 0.7, 0.1) if contents == "ammo" else Color(0.2, 0.6, 0.9)
	
	for x in range(24):
		for y in range(24):
			if x > 1 and x < 22 and y > 1 and y < 22:
				var border = (x <= 3 or x >= 20) or (y <= 3 or y >= 20)
				if border:
					img.set_pixel(x, y, Color(0.5, 0.35, 0.05))
				else:
					img.set_pixel(x, y, color)
	
	if contents == "ammo":
		for x in range(6, 18):
			for y in range(9, 15):
				img.set_pixel(x, y, Color(1, 1, 0.3))
				img.set_pixel(x, y - 4, Color(1, 1, 0.3))
	else:
		for x in range(8, 16):
			for y in range(5, 19):
				img.set_pixel(x, y, Color(0.8, 0.8, 0.8))
	
	var tex = ImageTexture.create_from_image(img)
	$Sprite2D.texture = tex
	$Sprite2D.centered = true
