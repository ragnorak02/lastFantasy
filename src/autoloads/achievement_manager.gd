extends Node

var unlocked: Dictionary = {} # achievement_id -> true

func _ready() -> void:
	Events.battle_won.connect(_on_battle_won)
	Events.damage_dealt.connect(_on_damage_dealt)
	Events.enemy_defeated.connect(_on_enemy_defeated)

func _on_battle_won(rounds: int) -> void:
	if rounds <= 1:
		_unlock("speed_demon")
	_unlock("first_victory")

func _on_damage_dealt(target: Node, amount: int, _is_critical: bool) -> void:
	if amount >= 100:
		_unlock("heavy_hitter")

func _on_enemy_defeated(enemy_name: String) -> void:
	if enemy_name == "Dark Knight":
		_unlock("knight_slayer")

func _unlock(achievement_id: String) -> void:
	if achievement_id not in unlocked:
		unlocked[achievement_id] = true
		Events.achievement_unlocked.emit(achievement_id)
