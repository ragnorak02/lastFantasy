extends Node

var party_data: Array = [] # Array of CharacterData resources
var current_encounter: Array = [] # Array of EnemyData resources
var battle_result: int = EnumsClass.BattleResult.NONE
var total_battles: int = 0
var total_victories: int = 0

func _ready() -> void:
	Events.battle_ended.connect(_on_battle_ended)

func set_party(data: Array) -> void:
	party_data = data

func set_encounter(data: Array) -> void:
	current_encounter = data

func _on_battle_ended(result: int) -> void:
	battle_result = result
	total_battles += 1
	if result == EnumsClass.BattleResult.VICTORY:
		total_victories += 1
