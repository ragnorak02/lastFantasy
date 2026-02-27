class_name OverworldMapData
extends RefCounted

## Static 60×40 tile map. Tile types from EnumsClass.TileType:
## 0=GRASS, 1=DIRT, 2=WATER, 3=TREE, 4=MOUNTAIN, 5=TOWN, 6=CAVE, 7=BRIDGE

const MAP_WIDTH := 60
const MAP_HEIGHT := 40
const TILE_SIZE := 32

# Shorthand aliases
const G := 0 # Grass
const D := 1 # Dirt
const W := 2 # Water
const T := 3 # Tree
const M := 4 # Mountain
const N := 5 # Town
const C := 6 # Cave
const B := 7 # Bridge

static var _map: Array = []

static func _ensure_map() -> void:
	if _map.size() > 0:
		return
	_map = _generate_map()

static func _generate_map() -> Array:
	var map: Array = []
	for y in MAP_HEIGHT:
		var row: Array = []
		for x in MAP_WIDTH:
			row.append(_tile_at(x, y))
		map.append(row)
	return map

static func _tile_at(x: int, y: int) -> int:
	# Mountain border at top (rows 0-2)
	if y <= 2:
		return M
	# Mountain border at bottom (rows 37-39)
	if y >= 37:
		return M
	# Mountain walls on left (col 0-1) and right (col 58-59)
	if x <= 1 or x >= 58:
		return M

	# Cave in mountains — must check before mountain range
	if y == 4 and x == 30:
		return C

	# Mountain range across top (rows 3-5, with gaps)
	if y >= 3 and y <= 5:
		if x >= 2 and x <= 8:
			return M
		if x >= 12 and x <= 20:
			return M
		if x >= 24 and x <= 35:
			if x == 30 or x == 31: # Gap for path
				return D
			return M
		if x >= 39 and x <= 48:
			return M
		if x >= 52 and x <= 57:
			return M

	# Start town (around 10, 20)
	if y >= 18 and y <= 22 and x >= 8 and x <= 12:
		if y == 20 and x == 10:
			return N
		if (y == 18 or y == 22) and x >= 8 and x <= 12:
			return D
		if (x == 8 or x == 12) and y >= 18 and y <= 22:
			return D
		return G

	# Town 2 — western area (50, 30)
	if y >= 28 and y <= 32 and x >= 48 and x <= 52:
		if y == 30 and x == 50:
			return N
		if (y == 28 or y == 32) and x >= 48 and x <= 52:
			return D
		if (x == 48 or x == 52) and y >= 28 and y <= 32:
			return D
		return G

	# Main dirt road from start town going east
	if y == 20 and x >= 12 and x <= 48:
		return D
	# Road going north from junction to cave
	if x == 30 and y >= 5 and y <= 20:
		return D
	# Road going south to town 2
	if x == 50 and y >= 20 and y <= 28:
		return D
	if y == 20 and x == 50:
		return D

	# Forest region (25-40, 10-18)
	if x >= 25 and x <= 40 and y >= 10 and y <= 18:
		# Clear the road
		if x == 30:
			return D
		if y == 20:
			return D
		# Dense forest with some grass clearings
		var hash_val := (x * 7 + y * 13) % 10
		if hash_val < 6:
			return T
		return G

	# Second forest patch (south)
	if x >= 15 and x <= 24 and y >= 28 and y <= 35:
		var hash_val := (x * 11 + y * 7) % 10
		if hash_val < 5:
			return T
		return G

	# Lake (east side, 42-56, 8-16)
	if x >= 44 and x <= 55 and y >= 8 and y <= 16:
		# Lake shore
		if x == 44 or x == 55 or y == 8 or y == 16:
			if (x + y) % 3 == 0:
				return G
			return W
		return W

	# Bridge over lake narrows
	if y == 12 and x == 43:
		return B

	# River from lake going south
	if x >= 43 and x <= 44 and y >= 16 and y <= 36:
		if y == 20: # Bridge at road crossing
			return B
		return W

	# Scattered trees
	var scatter := (x * 31 + y * 17 + x * y) % 100
	if scatter < 8 and y > 5 and y < 37:
		return T

	return G

static func get_tile(x: int, y: int) -> int:
	_ensure_map()
	if x < 0 or x >= MAP_WIDTH or y < 0 or y >= MAP_HEIGHT:
		return M # Out of bounds = impassable
	return _map[y][x]

static func is_walkable(x: int, y: int) -> bool:
	var tile := get_tile(x, y)
	return tile != EnumsClass.TileType.WATER and tile != EnumsClass.TileType.TREE and tile != EnumsClass.TileType.MOUNTAIN and tile != EnumsClass.TileType.CAVE

static func is_encounter_tile(x: int, y: int) -> bool:
	var tile := get_tile(x, y)
	return tile == EnumsClass.TileType.GRASS or tile == EnumsClass.TileType.DIRT

static func get_start_position() -> Vector2i:
	return Vector2i(10, 21) # Just south of start town
