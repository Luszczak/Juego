extends Node2D

var world_size = 120
var tile_size = 32

var wave = 0
var enemies_in_wave = 0
var enemies_spawned = 0
var wave_interval = 5.0
var wave_timer = 3.0
var crate_timer = 8.0
var score = 0

var _real_score = 0
var _hash_seed = 0
var _hash_a = 0
var _hash_b = 0
var _cheater = false
var _disguised = 0
var _mask = 0
var _last_score = 0
var _legit_increment = false

var prank_texture: Texture2D
var prank_icon_texture: Texture2D

var player = null
var enemy_scene = preload("res://scenes/enemy.tscn")
var crate_scene = preload("res://scenes/crate.tscn")
var boss_scene = preload("res://scenes/boss_adrian.tscn")

func _ready():
	randomize()
	_hash_seed = randi() % 50000 + 100
	_mask = randi() % 90000 + 5000
	_spawn_world()
	_spawn_player()
	_setup_ui()
	_show_menu()
	_update_hashes()
	_sync_disguised()

func _show_menu():
	var menu = load("res://scripts/menu.gd").new()
	menu.name = "Menu"
	add_child(menu)
	get_tree().paused = true

func _setup_ui():
	var ui = load("res://scripts/ui.gd").new()
	ui.name = "UI"
	$UILayer.add_child(ui)

func get_score():
	return score

func get_wave():
	return wave

func _sync_disguised():
	_disguised = _real_score ^ _mask

func _update_hashes():
	_hash_a = score * _hash_seed + 12345
	_hash_b = score * (_hash_seed + 7) + 67890

func _detect_cheat():
	if _cheater: return
	if score > _last_score and not _legit_increment:
		_trigger_cheat()
		return
	_legit_increment = false
	_last_score = score
	
	var rs = _disguised ^ _mask
	if score != rs:
		_trigger_cheat()
		return
	if score * _hash_seed + 12345 != _hash_a:
		rs = score
		_real_score = rs
		_disguised = rs ^ _mask
		_update_hashes()
		_trigger_cheat()
		return
	if score * (_hash_seed + 7) + 67890 != _hash_b:
		rs = score
		_real_score = rs
		_disguised = rs ^ _mask
		_update_hashes()
		_trigger_cheat()

func _load_prank_texture():
	if prank_texture: return
	var tex = load("res://assets/sprites/enemies/quiero_gente_competente.jpg")
	if tex:
		var img = tex.get_image()
		img.resize(960, 640, Image.INTERPOLATE_LANCZOS)
		prank_texture = ImageTexture.create_from_image(img)
		var icon_img = tex.get_image()
		icon_img.resize(28, 28, Image.INTERPOLATE_LANCZOS)
		prank_icon_texture = ImageTexture.create_from_image(icon_img)

func _trigger_cheat():
	_cheater = true
	score = _real_score
	_sync_disguised()
	_update_hashes()
	_load_prank_texture()
	
	var prank = load("res://scripts/prank.gd").new()
	prank.name = "Prank"
	add_child(prank)
	
	_spawn_cheat_boss()

func _spawn_cheat_boss():
	for i in range(wave * 5 + 20):
		var enemy = enemy_scene.instantiate()
		var a = randf() * TAU
		var d = randf_range(300, 600)
		enemy.position = player.position + Vector2(cos(a), sin(a)) * d
		enemy.player_ref = player
		enemy.hp = 20 + wave * 5
		enemy.speed = 100 + wave * 2
		enemy.damage = 15 + wave
		enemy.cheat_boss = true
		enemy.prank_texture = prank_icon_texture
		$EnemyContainer.add_child(enemy)
		enemy.add_to_group("enemies")
		enemies_spawned += 1

var _esc_was_down = false

func _process(delta):
	_detect_cheat()
	if has_node("GameOver"):
		return
	if Input.is_key_pressed(KEY_ESCAPE) and not _esc_was_down:
		_esc_was_down = true
		if not has_node("Menu") and not has_node("PauseMenu") and not has_node("Prank"):
			var pause = load("res://scripts/pause_menu.gd").new()
			pause.name = "PauseMenu"
			add_child(pause)
			get_tree().paused = true
		return
	if not Input.is_key_pressed(KEY_ESCAPE):
		_esc_was_down = false
	wave_timer -= delta
	if wave_timer <= 0:
		_start_wave()
	
	if player:
		var alive_enemies = get_tree().get_nodes_in_group("enemies").size()
		if alive_enemies == 0 and enemies_spawned >= enemies_in_wave and enemies_in_wave > 0:
			wave_timer = min(wave_timer, 3.0)
	
	crate_timer -= delta
	if crate_timer <= 0:
		_spawn_crate()
		crate_timer = randf_range(8, 16)
	
	_update_ui()

func _spawn_world():
	var world = load("res://scripts/world.gd").new()
	world.world_size = world_size
	world.tile_size = tile_size
	world.name = "WorldGen"
	$World.add_child(world)

func _spawn_player():
	player = preload("res://scenes/player.tscn").instantiate()
	player.position = Vector2(world_size * tile_size / 2, world_size * tile_size / 2)
	$PlayerContainer.add_child(player)

func _start_wave():
	wave += 1
	enemies_in_wave = 3 + wave * 2
	enemies_spawned = 0
	wave_timer = 9999
	
	if wave == 10:
		_spawn_wave_boss()
	else:
		_spawn_enemies()

func _spawn_wave_boss():
	enemies_in_wave = 1
	var boss = boss_scene.instantiate()
	boss.position = Vector2(world_size * tile_size / 2, world_size * tile_size / 2)
	boss.player_ref = player
	boss.hp = 500 + wave * 50
	boss.speed = 50
	boss.damage = 30 + wave * 2
	$EnemyContainer.add_child(boss)
	boss.add_to_group("enemies")
	enemies_spawned += 1

func _spawn_enemies():
	for i in range(enemies_in_wave):
		var enemy = enemy_scene.instantiate()
		
		var spawn_x = player.position.x + randf_range(-700, 700)
		var spawn_y = player.position.y + randf_range(-700, 700)
		while Vector2(spawn_x, spawn_y).distance_to(player.position) < 200:
			spawn_x = player.position.x + randf_range(-700, 700)
			spawn_y = player.position.y + randf_range(-700, 700)
		spawn_x = clamp(spawn_x, 32, world_size * tile_size - 32)
		spawn_y = clamp(spawn_y, 32, world_size * tile_size - 32)
		enemy.position = Vector2(spawn_x, spawn_y)
		
		enemy.player_ref = player
		enemy.hp = 2 + wave
		enemy.speed = 60 + wave * 5
		enemy.damage = 8 + wave * 0.5
		
		$EnemyContainer.add_child(enemy)
		enemy.add_to_group("enemies")
		enemies_spawned += 1

func _spawn_crate():
	var crate = crate_scene.instantiate()
	var x = randf_range(64, world_size * tile_size - 64)
	var y = randf_range(64, world_size * tile_size - 64)
	crate.position = Vector2(x, y)
	crate.contents = "weapon" if randf() < 0.35 else "ammo"
	crate.weapon_type = ["shotgun", "smg"][randi() % 2]
	$CrateContainer.add_child(crate)

func restart_game():
	wave = 0
	score = 0
	_real_score = 0
	_cheater = false
	_legit_increment = false
	_last_score = 0
	wave_timer = 3.0
	crate_timer = 8.0
	enemies_in_wave = 0
	enemies_spawned = 0
	
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	for c in $CrateContainer.get_children():
		c.queue_free()
	
	if player:
		player.queue_free()
	
	_hash_seed = randi() % 50000 + 100
	_mask = randi() % 90000 + 5000
	_spawn_player()
	
	var go = get_node_or_null("GameOver")
	if go:
		go.queue_free()
	
	get_tree().paused = false
	_sync_disguised()
	_update_hashes()

func on_enemy_killed(enemy = null):
	if enemy and enemy.cheat_boss:
		return
	_legit_increment = true
	var add = 10 + wave * 5
	if enemy and enemy.get_script().resource_path == "res://scripts/boss_adrian.gd":
		add *= 10
	score += add
	_real_score += add
	_sync_disguised()
	_update_hashes()

func _update_ui():
	var ui = $UILayer.get_node_or_null("UI")
	if ui and player:
		var slot = player.weapon_slots[player.current_slot]
		var wdata = player.WEAPON_DATA[slot.type] if slot else null
		var w1 = player.weapon_slots[0]
		var w2 = player.weapon_slots[1]
		ui.update_hud(
			player.health, player.max_health,
			wdata, slot,
			wave, score,
			w1, w2, player.current_slot,
			player.global_position
		)
