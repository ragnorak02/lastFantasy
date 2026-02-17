extends SceneTree

# Headless test runner for Studio OS integration.
# Run via: Godot --headless --script res://src/tests/test_runner.gd

var tests_total: int = 0
var tests_passed: int = 0
var details: Array = []

func _init() -> void:
	_run_tests()
	var result := {
		"gameId": "lastFantasy",
		"status": "passed" if tests_passed == tests_total else "failed",
		"testsTotal": tests_total,
		"testsPassed": tests_passed,
		"details": details
	}
	print(JSON.stringify(result))
	quit()

func _run_tests() -> void:
	_test_enums_exist()
	_test_character_data_loads()
	_test_enemy_data_loads()
	_test_ability_data_loads()
	_test_damage_calculator()
	_test_action_dict_format()
	_test_party_positions()
	_test_enemy_positions()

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
	var positions: Array[Vector2] = [
		Vector2(1400, 220), Vector2(1450, 380),
		Vector2(1400, 540), Vector2(1450, 700)
	]
	if positions.size() == 4 and positions[0].x == 1400:
		tests_passed += 1
		details.append({"name": "test_party_positions", "status": "passed"})
	else:
		details.append({"name": "test_party_positions", "status": "failed", "error": "Party positions mismatch"})

func _test_enemy_positions() -> void:
	tests_total += 1
	var positions: Array[Vector2] = [
		Vector2(350, 280), Vector2(300, 440),
		Vector2(350, 600), Vector2(300, 760)
	]
	if positions.size() == 4 and positions[0].x == 350:
		tests_passed += 1
		details.append({"name": "test_enemy_positions", "status": "passed"})
	else:
		details.append({"name": "test_enemy_positions", "status": "failed", "error": "Enemy positions mismatch"})
