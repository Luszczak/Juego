extends Node2D

var world_size = 80
var tile_size = 32

func _ready():
	_draw_terrain()

func _draw_terrain():
	var img_w = world_size * tile_size
	var img_h = world_size * tile_size
	var image = Image.create(img_w, img_h, false, Image.FORMAT_RGBA8)
	
	var grass = Color(0.3, 0.5, 0.18)
	var dark_grass = Color(0.22, 0.4, 0.13)
	
	for x in range(world_size):
		for y in range(world_size):
			var n = (sin(x * 0.15) * cos(y * 0.12) + sin(x * 0.07 + y * 0.09) * 0.4) * 0.5 + 0.5
			var color = dark_grass if n > 0.55 else grass
			
			var px = x * tile_size
			var py = y * tile_size
			for ty in range(tile_size):
				for tx in range(tile_size):
					var v = (sin((px + tx) * 0.3) * cos((py + ty) * 0.3)) * 0.06
					image.set_pixel(px + tx, py + ty, Color(
						clamp(color.r + v, 0, 1),
						clamp(color.g + v, 0, 1),
						clamp(color.b + v, 0, 1)
					))
	
	var texture = ImageTexture.create_from_image(image)
	var sprite = Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	add_child(sprite)
