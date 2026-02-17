class_name EnemyUnit
extends BattleUnit

var enemy_data: EnemyData = null
var enemy_index: int = 0

func initialize(data: EnemyData, index: int) -> void:
	enemy_data = data
	enemy_index = index
	unit_name = data.enemy_name
	max_hp = data.max_hp
	current_hp = data.max_hp
	max_mp = 0
	current_mp = 0
	atk = data.atk
	def_stat = data.def_stat
	matk = 0
	mdef = data.mdef
	agi = data.agi
	unit_side = EnumsClass.UnitSide.ENEMY
	setup_visuals(data.color, data.enemy_name)

func pick_ai_action(party_members: Array) -> Dictionary:
	var alive_targets := party_members.filter(func(u: BattleUnit) -> bool: return not u.is_dead)
	if alive_targets.is_empty():
		return {}
	var target: BattleUnit = alive_targets[randi() % alive_targets.size()]
	return {
		"type": EnumsClass.ActionType.ATTACK,
		"user": self,
		"target": target,
		"ability": null
	}
