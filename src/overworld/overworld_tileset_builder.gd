class_name OverworldTilesetBuilder
extends RefCounted

## Builds a TileSet programmatically at runtime with 8 tile types.
## Each tile is 32×32 in a single-row atlas (256×32).

const TILE_SIZE := 32

# Dark fantasy palette
const TILE_COLORS := {
	0: Color(0.18, 0.32, 0.14),  # GRASS — dark green
	1: Color(0.35, 0.28, 0.18),  # DIRT — dark brown
	2: Color(0.12, 0.18, 0.35),  # WATER — dark blue
	3: Color(0.1, 0.22, 0.08),   # TREE — deep forest green
	4: Color(0.3, 0.28, 0.32),   # MOUNTAIN — dark grey
	5: Color(0.4, 0.32, 0.2),    # TOWN — warm brown
	6: Color(0.15, 0.12, 0.2),   # CAVE — deep purple-black
	7: Color(0.42, 0.3, 0.15),   # BRIDGE — wood brown
}

static func build_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)

	# Create atlas image (8 tiles × 32px = 256×32)
	var atlas_image := Image.create(256, TILE_SIZE, false, Image.FORMAT_RGBA8)

	for tile_id in 8:
		var base_color: Color = TILE_COLORS[tile_id]
		_draw_tile(atlas_image, tile_id, base_color)

	var atlas_texture := ImageTexture.create_from_image(atlas_image)

	# Create TileSetAtlasSource
	var atlas_source := TileSetAtlasSource.new()
	atlas_source.texture = atlas_texture
	atlas_source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)

	# Create tile entries
	for tile_id in 8:
		var atlas_coords := Vector2i(tile_id, 0)
		atlas_source.create_tile(atlas_coords)

	tileset.add_source(atlas_source)

	# Add physics layer for collision
	tileset.add_physics_layer()

	# Set collision on non-walkable tiles (Water=2, Tree=3, Mountain=4)
	for tile_id in [2, 3, 4]:
		var atlas_coords := Vector2i(tile_id, 0)
		var tile_data := atlas_source.get_tile_data(atlas_coords, 0)
		if tile_data:
			var polygon := PackedVector2Array([
				Vector2(0, 0), Vector2(TILE_SIZE, 0),
				Vector2(TILE_SIZE, TILE_SIZE), Vector2(0, TILE_SIZE)
			])
			tile_data.add_collision_polygon(0)
			tile_data.set_collision_polygon_points(0, 0, polygon)

	return tileset

static func _draw_tile(image: Image, tile_id: int, base_color: Color) -> void:
	var x_offset := tile_id * TILE_SIZE
	var rng := RandomNumberGenerator.new()
	rng.seed = tile_id * 1000

	for y in TILE_SIZE:
		for x in TILE_SIZE:
			var px := x_offset + x
			var variance := rng.randf_range(-0.04, 0.04)
			var c := Color(
				clampf(base_color.r + variance, 0.0, 1.0),
				clampf(base_color.g + variance, 0.0, 1.0),
				clampf(base_color.b + variance, 0.0, 1.0),
				1.0
			)

			# Per-tile detail patterns
			match tile_id:
				0: # Grass — subtle blades
					if (x + y * 3) % 7 == 0:
						c = c.lightened(0.08)
				1: # Dirt — pebble texture
					if (x * 5 + y * 3) % 11 == 0:
						c = c.darkened(0.1)
				2: # Water — shimmer
					var wave := sin((x + y) * 0.5) * 0.05
					c = Color(c.r + wave, c.g + wave, c.b + wave * 2, 1.0)
				3: # Tree — canopy pattern
					if y < 20:
						c = c.lightened(0.05)
						if (x + y) % 5 == 0:
							c = c.lightened(0.08)
					else: # trunk
						c = Color(0.3, 0.2, 0.1)
						if x < 12 or x > 20:
							c = Color(0.1, 0.22, 0.08) # back to leaves
				4: # Mountain — craggy
					if y < 16:
						c = c.lightened(0.06)
					if (x * 3 + y * 7) % 13 == 0:
						c = c.darkened(0.08)
				5: # Town — building hint
					if x >= 8 and x <= 24 and y >= 8 and y <= 24:
						c = c.lightened(0.1)
					if x >= 12 and x <= 20 and y >= 18 and y <= 24:
						c = Color(0.15, 0.12, 0.1) # door
				6: # Cave — dark with opening
					if x >= 10 and x <= 22 and y >= 4 and y <= 20:
						c = Color(0.05, 0.03, 0.08) # dark opening
				7: # Bridge — plank pattern
					if y % 6 < 1:
						c = c.darkened(0.15) # gaps between planks
					if x == 0 or x == 31:
						c = c.darkened(0.2) # rail shadow

			image.set_pixel(px, y, c)
