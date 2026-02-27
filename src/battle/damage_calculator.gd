class_name DamageCalculator
extends RefCounted

static func calculate_physical(attacker: BattleUnit, target: BattleUnit) -> int:
	var base: int = max(1, attacker.atk - target.def_stat / 2)
	var variance: int = 0
	if base > 8:
		variance = randi_range(-base / 8, base / 8)
	var final_dmg: int = max(1, base + variance)
	if attacker.is_powered_up:
		final_dmg *= 2
		attacker.is_powered_up = false
	GameLogger.log_damage("Physical: %s→%s base=%d var=%d final=%d" % [attacker.get_display_name(), target.get_display_name(), base, variance, final_dmg])
	return final_dmg

static func calculate_magic(attacker: BattleUnit, target: BattleUnit, power: int) -> int:
	var base: int = max(1, attacker.matk + power - target.mdef / 2)
	var variance: int = 0
	if base > 8:
		variance = randi_range(-base / 8, base / 8)
	var final_dmg: int = max(1, base + variance)
	if attacker.is_powered_up:
		final_dmg *= 2
		attacker.is_powered_up = false
	GameLogger.log_damage("Magic: %s→%s power=%d base=%d final=%d" % [attacker.get_display_name(), target.get_display_name(), power, base, final_dmg])
	return final_dmg

static func calculate_skill(attacker: BattleUnit, target: BattleUnit, power: int) -> int:
	var base: int = max(1, attacker.atk + power - target.def_stat / 2)
	var variance: int = 0
	if base > 8:
		variance = randi_range(-base / 8, base / 8)
	var final_dmg: int = max(1, base + variance)
	if attacker.is_powered_up:
		final_dmg *= 2
		attacker.is_powered_up = false
	return final_dmg
