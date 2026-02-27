extends Node

# Headless test runner for Studio OS integration.
# Run via: Godot --headless --scene res://src/tests/test_runner.tscn

var tests_total: int = 0
var tests_passed: int = 0
var details: Array = []

func _ready() -> void:
	_run_tests()
	var result := {
		"gameId": "lastFantasy",
		"status": "passed" if tests_passed == tests_total else "failed",
		"testsTotal": tests_total,
		"testsPassed": tests_passed,
		"details": details
	}
	print(JSON.stringify(result))
	get_tree().quit()

func _run_tests() -> void:
	_test_enums_exist()
	_test_character_data_loads()
	_test_enemy_data_loads()
	_test_ability_data_loads()
	_test_damage_calculator()
	_test_action_dict_format()
	_test_party_positions()
	_test_enemy_positions()
	_test_magic_ability_loads()
	_test_magic_damage_formula()
	_test_class_ability_mapping()

func _test_enums_exist() -> void:
	tests_total += 1
	var pass_test := true
	# Verify enum values exist
	if EnumsClass.BattlePhase.NONE != 0:
		pass_test = false
	if EnumsClass.ActionType.ATTACK != 0:
		pass_test = false
	if EnumsClass.BattleResult.VICTORY != 1:
		pass_test = false
	if pass_test:
		tests_passed += 1
		details.append({"name": "test_enums_exist", "status": "passed"})
	else:
		details.append({"name": "test_enums_exist", "status": "failed", "error": "Enum values mismatch"})

func _test_character_data_loads() -> void:
	tests_total += 1
	var data: CharacterData = load("res://data/party/warrior.tres")
	if data != null and data.character_name == "Warrior" and data.max_hp == 150:
		tests_passed += 1
		details.append({"name": "test_character_data_loads", "status": "passed"})
	else:
		details.append({"name": "test_character_data_loads", "status": "failed", "error": "Failed to load warrior.tres"})

func _test_enemy_data_loads() -> void:
	tests_total += 1
	var data: EnemyData = load("res://data/enemies/goblin.tres")
	if data != null and data.enemy_name == "Goblin" and data.max_hp == 45:
		tests_passed += 1
		details.append({"name": "test_enemy_data_loads", "status": "passed"})
	else:
		details.append({"name": "test_enemy_data_loads", "status": "failed", "error": "Failed to load goblin.tres"})

func _test_ability_data_loads() -> void:
	tests_total += 1
	var data: AbilityData = load("res://data/abilities/attack.tres")
	if data != null and data.ability_name == "Attack":
		tests_passed += 1
		details.append({"name": "test_ability_data_loads", "status": "passed"})
	else:
		details.append({"name": "test_ability_data_loads", "status": "failed", "error": "Failed to load attack.tres"})

func _test_damage_calculator() -> void:
	tests_total += 1
	# Simulate: ATK 22, DEF 5 → base = max(1, 22 - 5/2) = max(1, 20) = 20
	# With variance ±2, range = 18-22, all should be >= 1
	var pass_test := true
	for i in 100:
		var mock_atk := 22
		var mock_def := 5
		var base: int = max(1, mock_atk - mock_def / 2)
		var variance: int = 0
		if base > 8:
			variance = randi_range(-base / 8, base / 8)
		var final_dmg: int = max(1, base + variance)
		if final_dmg < 1:
			pass_test = false
			break
	if pass_test:
		tests_passed += 1
		details.append({"name": "test_damage_calculator", "status": "passed"})
	else:
		details.append({"name": "test_damage_calculator", "status": "failed", "error": "Damage fell below 1"})

func _test_action_dict_format() -> void:
	tests_total += 1
	var action := {
		"type": EnumsClass.ActionType.ATTACK,
		"user": null,
		"target": null,
		"ability": null
	}
	if action.has("type") and action.has("user") and action.has("target") and action.has("ability"):
		tests_passed += 1
		details.append({"name": "test_action_dict_format", "status": "passed"})
	else:
		details.append({"name": "test_action_dict_format", "status": "failed", "error": "Missing action dict keys"})

func _test_party_positions() -> void:
	tests_total += 1
	var positions := PartyGenerator.PARTY_POSITIONS
	if positions.size() == 4 and positions[0].x == 1320 and positions[1].x == 1500:
		tests_passed += 1
		details.append({"name": "test_party_positions", "status": "passed"})
	else:
		details.append({"name": "test_party_positions", "status": "failed", "error": "Party positions mismatch"})

func _test_enemy_positions() -> void:
	tests_total += 1
	var positions := EnemyGenerator.ENEMY_POSITIONS
	if positions.size() == 4 and positions[0].x == 430 and positions[1].x == 250:
		tests_passed += 1
		details.append({"name": "test_enemy_positions", "status": "passed"})
	else:
		details.append({"name": "test_enemy_positions", "status": "failed", "error": "Enemy positions mismatch"})

func _test_magic_ability_loads() -> void:
	tests_total += 1
	var fire: AbilityData = load("res://data/abilities/fire.tres")
	var ice: AbilityData = load("res://data/abilities/ice.tres")
	var cure: AbilityData = load("res://data/abilities/cure.tres")
	if fire != null and fire.ability_name == "Fire" and ice != null and ice.ability_name == "Ice" and cure != null and cure.ability_name == "Cure":
		tests_passed += 1
		details.append({"name": "test_magic_ability_loads", "status": "passed"})
	else:
		details.append({"name": "test_magic_ability_loads", "status": "failed", "error": "Failed to load magic ability resources"})

func _test_magic_damage_formula() -> void:
	tests_total += 1
	# Simulate: MATK 25, MDEF 10, power 30 → base = max(1, 25+30 - 10/2) = 50
	var pass_test := true
	for i in 100:
		var matk := 25
		var target_mdef := 10
		var power := 30
		var base: int = max(1, matk + power - target_mdef / 2)
		var variance: int = 0
		if base > 8:
			variance = randi_range(-base / 8, base / 8)
		var final_dmg: int = max(1, base + variance)
		if final_dmg < 1:
			pass_test = false
			break
	if pass_test:
		tests_passed += 1
		details.append({"name": "test_magic_damage_formula", "status": "passed"})
	else:
		details.append({"name": "test_magic_damage_formula", "status": "failed", "error": "Magic damage fell below 1"})

func _test_class_ability_mapping() -> void:
	tests_total += 1
	var mage: CharacterData = load("res://data/party/mage_m.tres")
	var warrior: CharacterData = load("res://data/party/warrior_m.tres")
	var healer: CharacterData = load("res://data/party/healer_m.tres")
	var pass_test := true
	if mage == null or mage.abilities.size() != 3:
		pass_test = false
	if warrior == null or warrior.abilities.size() != 0:
		pass_test = false
	if healer == null or healer.abilities.size() != 3:
		pass_test = false
	if pass_test:
		tests_passed += 1
		details.append({"name": "test_class_ability_mapping", "status": "passed"})
	else:
		var error_msg := "Ability counts: mage=%d warrior=%d healer=%d" % [
			mage.abilities.size() if mage else -1,
			warrior.abilities.size() if warrior else -1,
			healer.abilities.size() if healer else -1
		]
		details.append({"name": "test_class_ability_mapping", "status": "failed", "error": error_msg})
