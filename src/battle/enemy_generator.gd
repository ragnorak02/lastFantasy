class_name EnemyGenerator
extends RefCounted

const ENEMY_POSITIONS: Array[Vector2] = [
	Vector2(430, 280),
	Vector2(250, 440),
	Vector2(430, 600),
	Vector2(250, 760)
]

static func create_default_encounter(parent: Node) -> Array[EnemyUnit]:
	var paths: Array[String] = [
		"res://data/enemies/goblin.tres",
		"res://data/enemies/slime.tres",
		"res://data/enemies/skeleton.tres",
		"res://data/enemies/dark_knight.tres"
	]
	var enemies: Array[EnemyUnit] = []
	for i in paths.size():
		var data: EnemyData = load(paths[i])
		if data == null:
			continue
		var enemy := EnemyUnit.new()
		enemy.initialize(data, i)
		enemy.position = ENEMY_POSITIONS[i]
		enemy.home_position = ENEMY_POSITIONS[i]
		parent.add_child(enemy)
		enemies.append(enemy)
	return enemies

static func create_from_data(enemy_data: Array, parent: Node) -> Array[EnemyUnit]:
	var enemies: Array[EnemyUnit] = []
	for i in enemy_data.size():
		if i >= ENEMY_POSITIONS.size():
			break
		var data: EnemyData = enemy_data[i]
		var enemy := EnemyUnit.new()
		enemy.initialize(data, i)
		enemy.position = ENEMY_POSITIONS[i]
		enemy.home_position = ENEMY_POSITIONS[i]
		parent.add_child(enemy)
		enemies.append(enemy)
	return enemies
