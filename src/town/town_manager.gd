extends Node2D

## Town scene root: renders interior map, spawns NPCs + player, sets up camera/UI.
## Mirrors overworld_manager.gd structure. Reads GameManager.current_town_id.

var map_sprite: Sprite2D = null
var player: TownPlayer = null
var camera: Camera2D = null
var town_id: String = ""
var npc_nodes: Array = []

func _ready() -> void:
	town_id = GameManager.current_town_id
	if town_id == "":
		push_warning("TownManager: No town_id set, returning to overworld")
		GameManager.return_to_overworld_from_town()
		return
	_build_map()
	_spawn_npcs()
	_spawn_player()
	_setup_camera()
	_setup_ui()

func _build_map() -> void:
	var tileset := TownTilesetBuilder.build_tileset()
	var source := tileset.get_source(tileset.get_source_id(0)) as TileSetAtlasSource
	var atlas_img := source.texture.get_image()

	var map_size := TownMapData.get_map_size(town_id)
	var map_w := map_size.x * TownMapData.TILE_SIZE
	var map_h := map_size.y * TownMapData.TILE_SIZE
	var map_img := Image.create(map_w, map_h, false, Image.FORMAT_RGBA8)

	for y in map_size.y:
		for x in map_size.x:
			var tile_type := TownMapData.get_tile(town_id, x, y)
			var src_rect := Rect2i(tile_type * TownMapData.TILE_SIZE, 0, TownMapData.TILE_SIZE, TownMapData.TILE_SIZE)
			var dst := Vector2i(x * TownMapData.TILE_SIZE, y * TownMapData.TILE_SIZE)
			map_img.blit_rect(atlas_img, src_rect, dst)

	var map_texture := ImageTexture.create_from_image(map_img)
	map_sprite = Sprite2D.new()
	map_sprite.texture = map_texture
	map_sprite.centered = false
	map_sprite.name = "MapSprite"
	add_child(map_sprite)

func _spawn_npcs() -> void:
	var npcs := TownMapData.get_npcs(town_id)
	for npc_data: Dictionary in npcs:
		var npc := TownNPC.new()
		npc.setup(npc_data)
		npc.name = "NPC_" + npc_data.get("id", "unknown")
		add_child(npc)
		npc_nodes.append(npc)

func _spawn_player() -> void:
	player = TownPlayer.new()
	player.name = "Player"

	var leader_color := Color(0.8, 0.2, 0.2)
	if GameManager.party_data.size() > 0:
		leader_color = GameManager.party_data[0].color

	var start_tile: Vector2i
	if GameManager.town_player_position != Vector2i.ZERO:
		start_tile = GameManager.town_player_position
	else:
		start_tile = TownMapData.get_player_start(town_id)

	player.setup(start_tile, leader_color, town_id)
	player.register_npcs(TownMapData.get_npcs(town_id))
	add_child(player)

func _setup_camera() -> void:
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.zoom = Vector2(2.0, 2.0)
	var map_size := TownMapData.get_map_size(town_id)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = map_size.x * TownMapData.TILE_SIZE
	camera.limit_bottom = map_size.y * TownMapData.TILE_SIZE
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)

func _setup_ui() -> void:
	# Party status menu (same as overworld)
	var OverworldMenuScript := preload("res://src/ui/overworld_menu.gd")
	var menu := OverworldMenuScript.new()
	menu.name = "OverworldMenu"
	add_child(menu)

	# Dialogue box
	var dialogue := TownDialogueBox.new()
	dialogue.name = "DialogueBox"
	add_child(dialogue)

	# Info panel (CanvasLayer)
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
	location_label.text = TownMapData.get_display_name(town_id)
	location_label.position = Vector2(10, 4)
	location_label.add_theme_font_size_override("font_size", 16)
	location_label.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	info_panel.add_child(location_label)

	var subtitle := Label.new()
	subtitle.text = "Town Interior"
	subtitle.position = Vector2(10, 26)
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.68, 0.6))
	info_panel.add_child(subtitle)

	var controls := Label.new()
	controls.text = "Move: D-Pad  |  Talk: A  |  Menu: Start/Esc  |  Exit: Walk to door"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.position = Vector2(610, 1040)
	controls.custom_minimum_size = Vector2(700, 30)
	controls.add_theme_font_size_override("font_size", 14)
	controls.add_theme_color_override("font_color", Color(0.6, 0.58, 0.5, 0.7))
	ui_layer.add_child(controls)
