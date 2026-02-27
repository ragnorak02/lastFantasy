extends Node

const GAME_VERSION := "0.2.0"

var party_data: Array = [] # Array of CharacterData resources
var current_encounter: Array = [] # Array of EnemyData resources
var battle_result: int = EnumsClass.BattleResult.NONE
var total_battles: int = 0
var total_victories: int = 0
var overworld_player_position: Vector2 = Vector2.ZERO
var game_started: bool = false
var current_town_id: String = ""
var is_in_town: bool = false
var town_player_position: Vector2i = Vector2i.ZERO

# Shared tactical resource pool (used during Tactics phase)
var tactical_mp: int = 15
var max_tactical_mp: int = 15
var tactical_ap: int = 10
var max_tactical_ap: int = 10

func reset_tactical_resources() -> void:
	tactical_mp = max_tactical_mp
	tactical_ap = max_tactical_ap
	Events.tactical_resources_changed.emit(tactical_mp, max_tactical_mp, tactical_ap, max_tactical_ap)

func spend_tactical_mp(amount: int) -> bool:
	if tactical_mp < amount:
		return false
	tactical_mp -= amount
	Events.tactical_resources_changed.emit(tactical_mp, max_tactical_mp, tactical_ap, max_tactical_ap)
	return true

func spend_tactical_ap(amount: int) -> bool:
	if tactical_ap < amount:
		return false
	tactical_ap -= amount
	Events.tactical_resources_changed.emit(tactical_mp, max_tactical_mp, tactical_ap, max_tactical_ap)
	return true

func _ready() -> void:
	Events.battle_ended.connect(_on_battle_ended)

func set_party(data: Array) -> void:
	party_data = data

func set_encounter(data: Array) -> void:
	current_encounter = data

func has_save_data() -> bool:
	return FileAccess.file_exists("user://save_data.json")

func initialize_new_game() -> void:
	game_started = true
	overworld_player_position = Vector2.ZERO
	total_battles = 0
	total_victories = 0

func return_to_overworld() -> void:
	current_encounter.clear()
	battle_result = EnumsClass.BattleResult.NONE
	is_in_town = false
	current_town_id = ""
	get_tree().change_scene_to_file("res://src/scenes/overworld_scene.tscn")

func enter_town(town_id: String) -> void:
	current_town_id = town_id
	is_in_town = true
	town_player_position = Vector2i.ZERO
	Events.town_entered.emit(town_id)
	get_tree().change_scene_to_file("res://src/scenes/town_scene.tscn")

func return_to_overworld_from_town() -> void:
	var exited_id := current_town_id
	is_in_town = false
	current_town_id = ""
	town_player_position = Vector2i.ZERO
	Events.town_exited.emit(exited_id)
	get_tree().change_scene_to_file("res://src/scenes/overworld_scene.tscn")

func _on_battle_ended(result: int) -> void:
	battle_result = result
	total_battles += 1
	if result == EnumsClass.BattleResult.VICTORY:
		total_victories += 1
	if game_started:
		await get_tree().create_timer(2.0).timeout
		return_to_overworld()
