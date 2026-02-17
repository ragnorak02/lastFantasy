extends Node

# ActionResolver validates and builds action dictionaries from player input.
# The actual execution is handled by TurnManager.

func build_attack_action(user: BattleUnit, target: BattleUnit) -> Dictionary:
	return {
		"type": EnumsClass.ActionType.ATTACK,
		"user": user,
		"target": target,
		"ability": null
	}

func build_defend_action(user: BattleUnit) -> Dictionary:
	return {
		"type": EnumsClass.ActionType.DEFEND,
		"user": user,
		"target": user,
		"ability": null
	}

func build_magic_action(user: BattleUnit, target: BattleUnit, ability: AbilityData) -> Dictionary:
	return {
		"type": EnumsClass.ActionType.MAGIC,
		"user": user,
		"target": target,
		"ability": ability
	}

func build_skill_action(user: BattleUnit, target: BattleUnit, ability: AbilityData) -> Dictionary:
	return {
		"type": EnumsClass.ActionType.SKILL,
		"user": user,
		"target": target,
		"ability": ability
	}
