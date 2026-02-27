extends Node

## Tracks steps on grass tiles and triggers random encounters.

var steps_since_encounter: int = 0
var encounter_threshold: int = 0
var is_transitioning: bool = false
var rng := RandomNumberGenerator.new()

# Encounter tables: arrays of EnemyData .tres paths
const ENCOUNTER_TABLES := [
	# Easy (early encounters)
	["res://data/enemies/goblin.tres", "res://data/enemies/slime.tres"],
	["res://data/enemies/goblin.tres", "res://data/enemies/goblin.tres", "res://data/enemies/slime.tres"],
	["res://data/enemies/slime.tres", "res://data/enemies/slime.tres"],
	# Medium
	["res://data/enemies/skeleton.tres", "res://data/enemies/goblin.tres"],
	["res://data/enemies/skeleton.tres", "res://data/enemies/slime.tres", "res://data/enemies/goblin.tres"],
	# Hard
	["res://data/enemies/dark_knight.tres", "res://data/enemies/skeleton.tres"],
	["res://data/enemies/dark_knight.tres", "res://data/enemies/goblin.tres", "res://data/enemies/skeleton.tres"],
]

func _ready() -> void:
	rng.randomize()
	_reset_threshold()
	Events.player_moved.connect(_on_player_moved)

func _reset_threshold() -> void:
	encounter_threshold = rng.randi_range(8, 25)
	steps_since_encounter = 0

func _on_player_moved(tile_pos: Vector2i) -> void:
	if is_transitioning:
		return
	if not OverworldMapData.is_encounter_tile(tile_pos.x, tile_pos.y):
		return

	steps_since_encounter += 1
	if EnumsClass.DEBUG_ENCOUNTERS:
		print("[ENCOUNTERS] Step %d/%d at tile (%d,%d)" % [steps_since_encounter, encounter_threshold, tile_pos.x, tile_pos.y])
	if steps_since_encounter >= encounter_threshold:
		_trigger_encounter()

func _trigger_encounter() -> void:
	is_transitioning = true

	if EnumsClass.DEBUG_ENCOUNTERS:
		print("[ENCOUNTERS] Encounter triggered after %d steps (threshold %d)" % [steps_since_encounter, encounter_threshold])
	# Pick random encounter
	var table_index := rng.randi_range(0, ENCOUNTER_TABLES.size() - 1)
	var enemy_paths: Array = ENCOUNTER_TABLES[table_index]

	# Load enemy data
	var encounter_data: Array = []
	for path in enemy_paths:
		var data: EnemyData = load(path)
		if data:
			encounter_data.append(data)

	# Save to GameManager
	GameManager.set_encounter(encounter_data)

	Events.encounter_triggered.emit(encounter_data)

	# Screen flash effect
	var flash := ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(1, 1, 1, 0)
	flash.z_index = 100
	# Add to a canvas layer so it renders on top
	var flash_layer := CanvasLayer.new()
	flash_layer.layer = 50
	get_tree().current_scene.add_child(flash_layer)
	flash_layer.add_child(flash)

	var tween := create_tween()
	tween.tween_property(flash, "color:a", 0.8, 0.15)
	tween.tween_property(flash, "color:a", 0.0, 0.3)
	tween.tween_interval(0.2)
	tween.tween_callback(func() -> void:
		_reset_threshold()
		is_transitioning = false
		get_tree().change_scene_to_file("res://src/scenes/battle_scene.tscn")
	)
