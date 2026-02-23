extends Node

var unlocked: Dictionary = {} # achievement_id -> true
var _battle_damage_total: int = 0

func _ready() -> void:
	Events.battle_won.connect(_on_battle_won)
	Events.damage_dealt.connect(_on_damage_dealt)
	Events.enemy_defeated.connect(_on_enemy_defeated)
	Events.battle_started.connect(_on_battle_started)

func _on_battle_started() -> void:
	_battle_damage_total = 0

func _on_battle_won(rounds: int) -> void:
	if rounds <= 3:
		_unlock("speed_demon")
	_unlock("first_victory")

func _on_damage_dealt(_target: Node, amount: int, _is_critical: bool) -> void:
	_battle_damage_total += amount
	if _battle_damage_total >= 100:
		_unlock("warrior_spirit")

func _on_enemy_defeated(enemy_name: String) -> void:
	if enemy_name == "Dark Knight":
		_unlock("dark_knight_slayer")

func _unlock(achievement_id: String) -> void:
	if achievement_id not in unlocked:
		unlocked[achievement_id] = true
		Events.achievement_unlocked.emit(achievement_id)
