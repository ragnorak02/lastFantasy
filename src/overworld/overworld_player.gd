class_name OverworldPlayer
extends Node2D

## Tile-to-tile movement with smooth interpolation.

var tile_pos: Vector2i = Vector2i.ZERO
var is_moving: bool = false
var step_count: int = 0
var sprite: OverworldCharacterSprite = null
var movement_enabled: bool = true

const MOVE_SPEED := 160.0 # pixels per second
const TILE_SIZE := 32

func _ready() -> void:
	Events.menu_opened.connect(func() -> void: movement_enabled = false)
	Events.menu_closed.connect(func() -> void: movement_enabled = true)

func setup(start_tile: Vector2i, color: Color) -> void:
	tile_pos = start_tile
	position = Vector2(start_tile) * TILE_SIZE
	sprite = OverworldCharacterSprite.new()
	sprite.setup(color)
	sprite.position = Vector2(4, 0) # Center in tile
	add_child(sprite)

func _process(_delta: float) -> void:
	if not movement_enabled:
		return
	if is_moving:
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

func _try_move(dir: Vector2i) -> void:
	var target_tile := tile_pos + dir
	if not OverworldMapData.is_walkable(target_tile.x, target_tile.y):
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
	step_count += 1

	# Save position
	GameManager.overworld_player_position = position

	Events.player_moved.emit(tile_pos)
