extends CharacterBody2D

var speed = 600
var damage = 15
var direction = Vector2.RIGHT
var lifetime = 2.0

func _ready():
	_update_sprite()

func _physics_process(delta):
	var collision = move_and_collide(direction * speed * delta)
	if collision:
		var body = collision.get_collider()
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()
		return
	
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func _update_sprite():
	var img = Image.create(6, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 0))
	var tex = ImageTexture.create_from_image(img)
	$Sprite2D.texture = tex
	$Sprite2D.centered = true
