class_name TownPlayer
extends Node2D

## Tile-to-tile movement inside town interiors.
## Mirrors OverworldPlayer but uses TownMapData for collision.

var tile_pos: Vector2i = Vector2i.ZERO
var facing: Vector2i = Vector2i(0, 1) # Start facing down
var is_moving: bool = false
var movement_enabled: bool = true
var sprite: OverworldCharacterSprite = null
var town_id: String = ""
var npc_positions: Dictionary = {} # Vector2i -> npc_data

const MOVE_SPEED := 160.0
const TILE_SIZE := 32

func _ready() -> void:
	Events.menu_opened.connect(func() -> void: movement_enabled = false)
	Events.menu_closed.connect(func() -> void: movement_enabled = true)
	Events.npc_interaction_started.connect(func(_d: Dictionary) -> void: movement_enabled = false)
	Events.npc_interaction_ended.connect(func() -> void: movement_enabled = true)

func setup(start_tile: Vector2i, color: Color, p_town_id: String) -> void:
	tile_pos = start_tile
	town_id = p_town_id
	position = Vector2(start_tile) * TILE_SIZE
	sprite = OverworldCharacterSprite.new()
	sprite.setup(color)
	sprite.position = Vector2(4, 0)
	add_child(sprite)

func register_npcs(npcs: Array) -> void:
	npc_positions.clear()
	for npc_data: Dictionary in npcs:
		var pos: Vector2i = npc_data.get("tile_pos", Vector2i.ZERO)
		npc_positions[pos] = npc_data

func _process(_delta: float) -> void:
	if not movement_enabled or is_moving:
		return

	var dir := Vector2i.ZERO
	if Input.is_action_pressed("ui_up"):
		dir = Vector2i(0, -1)
	elif Input.is_action_pressed("ui_down"):
		dir = Vector2i(0, 1)
	elif Input.is_action_pressed("ui_left"):
		dir = Vector2i(-1, 0)
	elif Input.is_action_pressed("ui_right"):
		dir = Vector2i(1, 0)

	if dir != Vector2i.ZERO:
		_try_move(dir)

func _unhandled_input(event: InputEvent) -> void:
	if not movement_enabled:
		return
	if is_moving:
		return
	if event.is_action_pressed("ui_accept"):
		_try_interact()
		get_viewport().set_input_as_handled()

func _try_move(dir: Vector2i) -> void:
	facing = dir
	var target_tile := tile_pos + dir

	# Check NPC blocking
	if npc_positions.has(target_tile):
		return

	if not TownMapData.is_walkable(town_id, target_tile.x, target_tile.y):
		return

	is_moving = true
	tile_pos = target_tile
	var target_pos := Vector2(target_tile) * TILE_SIZE
	var distance := position.distance_to(target_pos)
	var duration := distance / MOVE_SPEED

	var tween := create_tween()
	tween.tween_property(self, "position", target_pos, duration)
	await tween.finished

	is_moving = false
	GameManager.town_player_position = tile_pos

	# Check if landed on exit tile
	if TownMapData.is_exit(town_id, tile_pos.x, tile_pos.y):
		movement_enabled = false
		_flash_and_exit()

func _try_interact() -> void:
	var interact_tile := tile_pos + facing
	if npc_positions.has(interact_tile):
		Events.npc_interaction_started.emit(npc_positions[interact_tile])

func _flash_and_exit() -> void:
	# White flash transition
	var flash := ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var canvas := CanvasLayer.new()
	canvas.layer = 50
	canvas.add_child(flash)
	get_tree().root.add_child(canvas)

	var tween := create_tween()
	tween.tween_property(flash, "color:a", 1.0, 0.3)
	await tween.finished
	GameManager.return_to_overworld_from_town()
