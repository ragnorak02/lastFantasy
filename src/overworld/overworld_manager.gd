extends Node2D

## Overworld scene root: renders map as Sprite2D, spawns player, sets up camera.

var map_sprite: Sprite2D = null
var player: OverworldPlayer = null
var camera: Camera2D = null
var encounter_system: Node = null

func _ready() -> void:
	# Auto-populate default party for quick start
	if GameManager.party_data.is_empty():
		var default_party: Array = [
			load("res://data/party/warrior_m.tres"),
			load("res://data/party/mage_f.tres"),
			load("res://data/party/healer_f.tres"),
			load("res://data/party/thief_m.tres"),
		]
		GameManager.set_party(default_party)
	if not GameManager.game_started:
		GameManager.initialize_new_game()
	_build_map()
	_spawn_player()
	_setup_camera()
	_setup_encounter_system()
	_setup_ui()

func _build_map() -> void:
	var tileset := OverworldTilesetBuilder.build_tileset()
	var source := tileset.get_source(tileset.get_source_id(0)) as TileSetAtlasSource
	var atlas_img := source.texture.get_image()

	# Blit tile atlas onto full map image
	var map_w := OverworldMapData.MAP_WIDTH * OverworldMapData.TILE_SIZE
	var map_h := OverworldMapData.MAP_HEIGHT * OverworldMapData.TILE_SIZE
	var map_img := Image.create(map_w, map_h, false, Image.FORMAT_RGBA8)

	for y in OverworldMapData.MAP_HEIGHT:
		for x in OverworldMapData.MAP_WIDTH:
			var tile_type := OverworldMapData.get_tile(x, y)
			var src_rect := Rect2i(tile_type * OverworldMapData.TILE_SIZE, 0, OverworldMapData.TILE_SIZE, OverworldMapData.TILE_SIZE)
			var dst := Vector2i(x * OverworldMapData.TILE_SIZE, y * OverworldMapData.TILE_SIZE)
			map_img.blit_rect(atlas_img, src_rect, dst)

	var map_texture := ImageTexture.create_from_image(map_img)
	map_sprite = Sprite2D.new()
	map_sprite.texture = map_texture
	map_sprite.centered = false
	map_sprite.name = "MapSprite"
	add_child(map_sprite)

func _spawn_player() -> void:
	player = OverworldPlayer.new()
	player.name = "Player"

	# Get leader color from party
	var leader_color := Color(0.8, 0.2, 0.2) # default warrior red
	if GameManager.party_data.size() > 0:
		leader_color = GameManager.party_data[0].color

	# Restore position or use start
	var start_tile: Vector2i
	if GameManager.overworld_player_position != Vector2.ZERO:
		start_tile = Vector2i(
			int(GameManager.overworld_player_position.x) / OverworldMapData.TILE_SIZE,
			int(GameManager.overworld_player_position.y) / OverworldMapData.TILE_SIZE
		)
	else:
		start_tile = OverworldMapData.get_start_position()

	player.setup(start_tile, leader_color)
	add_child(player)

func _setup_camera() -> void:
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.zoom = Vector2(2.0, 2.0)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = OverworldMapData.MAP_WIDTH * OverworldMapData.TILE_SIZE
	camera.limit_bottom = OverworldMapData.MAP_HEIGHT * OverworldMapData.TILE_SIZE
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)

func _setup_encounter_system() -> void:
	var EncounterScript := preload("res://src/overworld/encounter_system.gd")
	encounter_system = EncounterScript.new()
	encounter_system.name = "EncounterSystem"
	add_child(encounter_system)

func _setup_ui() -> void:
	# Party status menu (CanvasLayer built-in, layer 20)
	var OverworldMenuScript := preload("res://src/ui/overworld_menu.gd")
	var menu := OverworldMenuScript.new()
	menu.name = "OverworldMenu"
	add_child(menu)

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	var info_panel := Panel.new()
	info_panel.position = Vector2(10, 10)
	info_panel.custom_minimum_size = Vector2(220, 50)
	info_panel.size = Vector2(220, 50)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.04, 0.1, 0.8)
	style.border_color = Color(0.94, 0.78, 0.31, 0.4)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	info_panel.add_theme_stylebox_override("panel", style)
	ui_layer.add_child(info_panel)

	var location_label := Label.new()
	location_label.name = "LocationLabel"
	location_label.text = "Overworld"
	location_label.position = Vector2(10, 4)
	location_label.add_theme_font_size_override("font_size", 16)
	location_label.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	info_panel.add_child(location_label)

	var step_label := Label.new()
	step_label.name = "StepLabel"
	step_label.text = "Steps: 0"
	step_label.position = Vector2(10, 26)
	step_label.add_theme_font_size_override("font_size", 13)
	step_label.add_theme_color_override("font_color", Color(0.7, 0.68, 0.6))
	info_panel.add_child(step_label)

	var controls := Label.new()
	controls.text = "Move: D-Pad  |  Menu: Start/Esc"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.position = Vector2(660, 1040)
	controls.custom_minimum_size = Vector2(600, 30)
	controls.add_theme_font_size_override("font_size", 14)
	controls.add_theme_color_override("font_color", Color(0.6, 0.58, 0.5, 0.7))
	ui_layer.add_child(controls)

	Events.player_moved.connect(func(_tile_pos: Vector2i) -> void:
		step_label.text = "Steps: %d" % player.step_count
	)

	# Town entry prompt
	var TownEntryPromptScript := preload("res://src/ui/town_entry_prompt.gd")
	var entry_prompt := TownEntryPromptScript.new()
	entry_prompt.name = "TownEntryPrompt"
	add_child(entry_prompt)
