class_name TownMapData
extends RefCounted

## Static town interior layouts, keyed by town ID string.
## Mirrors OverworldMapData pattern: lazy-initialized, tile-based.

const TILE_SIZE := 32

# Town tile type aliases
const F := 0 # Floor
const W := 1 # Wall
const E := 2 # Exit
const C := 3 # Counter
const D := 4 # Decoration

static var _towns: Dictionary = {}
static var _tile_registry: Dictionary = {}

static func _ensure_registry() -> void:
	if _tile_registry.size() > 0:
		return
	_tile_registry[Vector2i(10, 20)] = "thornwall"
	_tile_registry[Vector2i(50, 30)] = "ironmere"

static func _ensure_towns() -> void:
	if _towns.size() > 0:
		return
	_towns["thornwall"] = _build_thornwall()
	_towns["ironmere"] = _build_ironmere()

static func get_town_at_tile(overworld_pos: Vector2i) -> String:
	_ensure_registry()
	if _tile_registry.has(overworld_pos):
		return _tile_registry[overworld_pos]
	return ""

static func get_display_name(town_id: String) -> String:
	_ensure_towns()
	if _towns.has(town_id):
		return _towns[town_id]["display_name"]
	return ""

static func get_map_size(town_id: String) -> Vector2i:
	_ensure_towns()
	if _towns.has(town_id):
		return _towns[town_id]["size"]
	return Vector2i.ZERO

static func get_player_start(town_id: String) -> Vector2i:
	_ensure_towns()
	if _towns.has(town_id):
		return _towns[town_id]["player_start"]
	return Vector2i.ZERO

static func get_tile(town_id: String, x: int, y: int) -> int:
	_ensure_towns()
	if not _towns.has(town_id):
		return W
	var town: Dictionary = _towns[town_id]
	var sz: Vector2i = town["size"]
	if x < 0 or x >= sz.x or y < 0 or y >= sz.y:
		return W
	return town["map"][y][x]

static func is_walkable(town_id: String, x: int, y: int) -> bool:
	var tile := get_tile(town_id, x, y)
	return tile == EnumsClass.TownTileType.FLOOR or tile == EnumsClass.TownTileType.EXIT

static func is_exit(town_id: String, x: int, y: int) -> bool:
	return get_tile(town_id, x, y) == EnumsClass.TownTileType.EXIT

static func get_npcs(town_id: String) -> Array:
	_ensure_towns()
	if _towns.has(town_id):
		return _towns[town_id]["npcs"]
	return []

# === Thornwall (20x15) — Starting town with tavern ===

static func _build_thornwall() -> Dictionary:
	var map: Array = []
	var width := 20
	var height := 15

	for y in height:
		var row: Array = []
		for x in width:
			row.append(_thornwall_tile(x, y))
		map.append(row)

	var npcs: Array = [
		{
			"id": "tavern_keeper",
			"name": "Barkeep Mara",
			"tile_pos": Vector2i(4, 3),
			"color": Color(0.7, 0.45, 0.2),
			"type": "dialogue",
			"dialogue": [
				"Welcome to the Thornwall Tavern, traveler.",
				"These are dark times. Monsters grow bolder by the day.",
				"Stock up and stay sharp out there.",
			],
		},
		{
			"id": "townsman",
			"name": "Old Gareth",
			"tile_pos": Vector2i(14, 6),
			"color": Color(0.4, 0.5, 0.6),
			"type": "dialogue",
			"dialogue": [
				"I've lived here all my life, seen plenty of adventurers pass through.",
				"The road east leads to Ironmere. Good shops there, if you survive the journey.",
			],
		},
		{
			"id": "townswoman",
			"name": "Elira",
			"tile_pos": Vector2i(8, 10),
			"color": Color(0.65, 0.3, 0.5),
			"type": "dialogue",
			"dialogue": [
				"Have you heard the rumors? Something stirs in the northern caves.",
				"Be careful if you venture that way.",
			],
		},
	]

	return {
		"display_name": "Thornwall",
		"size": Vector2i(width, height),
		"player_start": Vector2i(10, 13),
		"map": map,
		"npcs": npcs,
	}

static func _thornwall_tile(x: int, y: int) -> int:
	# Walls around perimeter
	if y == 0 or x == 0 or x == 19:
		return W
	# Top wall with decorations
	if y == 1:
		if x >= 1 and x <= 6:
			return W # Tavern back wall
		return W
	# Exit at bottom center
	if y == 14:
		if x >= 9 and x <= 11:
			return E
		return W
	# Tavern counter (L-shape)
	if y == 4 and x >= 2 and x <= 6:
		return C
	if x == 6 and y >= 2 and y <= 4:
		return C
	# Decorations — barrels and pillars
	if x == 1 and y == 2:
		return D
	if x == 18 and y == 2:
		return D
	if x == 1 and y == 12:
		return D
	if x == 18 and y == 12:
		return D
	# Table decorations
	if x == 14 and y == 3:
		return D
	if x == 16 and y == 3:
		return D
	return F

# === Ironmere (24x18) — Merchant town with shops ===

static func _build_ironmere() -> Dictionary:
	var map: Array = []
	var width := 24
	var height := 18

	for y in height:
		var row: Array = []
		for x in width:
			row.append(_ironmere_tile(x, y))
		map.append(row)

	var npcs: Array = [
		{
			"id": "weapon_shop",
			"name": "Weapon Smith Dorn",
			"tile_pos": Vector2i(4, 3),
			"color": Color(0.75, 0.35, 0.2),
			"type": "shop",
			"shop_type": "Weapons",
			"dialogue": [
				"Looking for a fine blade? You've come to the right place.",
			],
		},
		{
			"id": "armor_shop",
			"name": "Armorer Vesta",
			"tile_pos": Vector2i(19, 3),
			"color": Color(0.5, 0.55, 0.65),
			"type": "shop",
			"shop_type": "Armor",
			"dialogue": [
				"Good armor is the difference between life and death.",
			],
		},
		{
			"id": "item_shop",
			"name": "Apothecary Linn",
			"tile_pos": Vector2i(4, 9),
			"color": Color(0.3, 0.65, 0.45),
			"type": "shop",
			"shop_type": "Items",
			"dialogue": [
				"Potions, salves, antidotes — I have what you need.",
			],
		},
		{
			"id": "magic_shop",
			"name": "Mage Solara",
			"tile_pos": Vector2i(19, 9),
			"color": Color(0.55, 0.3, 0.75),
			"type": "shop",
			"shop_type": "Magic",
			"dialogue": [
				"The arcane arts are not to be trifled with. Choose wisely.",
			],
		},
		{
			"id": "guild_master",
			"name": "Guild Master Bren",
			"tile_pos": Vector2i(8, 14),
			"color": Color(0.6, 0.5, 0.25),
			"type": "dialogue",
			"dialogue": [
				"The Recruitment Guild is always looking for able warriors.",
				"Recruitment services are not yet available. Check back soon.",
			],
		},
		{
			"id": "quest_board",
			"name": "Quest Board",
			"tile_pos": Vector2i(15, 14),
			"color": Color(0.45, 0.35, 0.2),
			"type": "dialogue",
			"dialogue": [
				"[The board is covered in faded notices and wanted posters.]",
				"No active quests are available at this time.",
			],
		},
	]

	return {
		"display_name": "Ironmere",
		"size": Vector2i(width, height),
		"player_start": Vector2i(12, 16),
		"map": map,
		"npcs": npcs,
	}

static func _ironmere_tile(x: int, y: int) -> int:
	# Walls around perimeter
	if y == 0 or x == 0 or x == 23:
		return W
	# Top wall
	if y == 1:
		return W
	# Exit at bottom center
	if y == 17:
		if x >= 10 and x <= 13:
			return E
		return W
	# Weapon shop zone (top-left) — counter
	if y == 4 and x >= 2 and x <= 6:
		return C
	if x == 1 and y >= 2 and y <= 5:
		return W
	# Armor shop zone (top-right) — counter
	if y == 4 and x >= 17 and x <= 21:
		return C
	if x == 22 and y >= 2 and y <= 5:
		return W
	# Divider walls between shop zones
	if x == 11 and y >= 2 and y <= 5:
		return W
	if x == 12 and y >= 2 and y <= 5:
		return W
	# Item shop zone (mid-left) — counter
	if y == 10 and x >= 2 and x <= 6:
		return C
	if x == 1 and y >= 7 and y <= 11:
		return W
	# Magic shop zone (mid-right) — counter
	if y == 10 and x >= 17 and x <= 21:
		return C
	if x == 22 and y >= 7 and y <= 11:
		return W
	# Mid divider
	if x == 11 and y >= 7 and y <= 11:
		return W
	if x == 12 and y >= 7 and y <= 11:
		return W
	# Decorations
	if x == 1 and y == 15:
		return D
	if x == 22 and y == 15:
		return D
	if x == 8 and y == 2:
		return D
	if x == 15 and y == 2:
		return D
	return F
