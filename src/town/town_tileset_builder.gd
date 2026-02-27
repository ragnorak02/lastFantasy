class_name TownTilesetBuilder
extends RefCounted

## Builds a TileSet programmatically for town interiors (5 tile types).
## Each tile is 32x32 in a single-row atlas (160x32).

const TILE_SIZE := 32

const TILE_COLORS := {
	0: Color(0.28, 0.24, 0.2),   # FLOOR — stone grey-brown
	1: Color(0.18, 0.16, 0.2),   # WALL — dark stone
	2: Color(0.2, 0.28, 0.22),   # EXIT — dark green-grey
	3: Color(0.32, 0.22, 0.12),  # COUNTER — dark wood brown
	4: Color(0.22, 0.18, 0.26),  # DECORATION — dark purple-grey
}

static func build_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)

	var atlas_image := Image.create(160, TILE_SIZE, false, Image.FORMAT_RGBA8)

	for tile_id in 5:
		var base_color: Color = TILE_COLORS[tile_id]
		_draw_tile(atlas_image, tile_id, base_color)

	var atlas_texture := ImageTexture.create_from_image(atlas_image)

	var atlas_source := TileSetAtlasSource.new()
	atlas_source.texture = atlas_texture
	atlas_source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)

	for tile_id in 5:
		var atlas_coords := Vector2i(tile_id, 0)
		atlas_source.create_tile(atlas_coords)

	tileset.add_source(atlas_source)
	return tileset

static func _draw_tile(image: Image, tile_id: int, base_color: Color) -> void:
	var x_offset := tile_id * TILE_SIZE
	var rng := RandomNumberGenerator.new()
	rng.seed = tile_id * 2000 + 500

	for y in TILE_SIZE:
		for x in TILE_SIZE:
			var px := x_offset + x
			var variance := rng.randf_range(-0.03, 0.03)
			var c := Color(
				clampf(base_color.r + variance, 0.0, 1.0),
				clampf(base_color.g + variance, 0.0, 1.0),
				clampf(base_color.b + variance, 0.0, 1.0),
				1.0
			)

			match tile_id:
				0: # Floor — stone grid pattern
					if x % 16 == 0 or y % 16 == 0:
						c = c.darkened(0.12)
					if (x + y * 5) % 11 == 0:
						c = c.darkened(0.06)
				1: # Wall — block pattern
					if y % 8 == 0:
						c = c.darkened(0.15)
					if x % 16 == 0 and y % 8 > 0:
						c = c.darkened(0.1)
					if y < 4:
						c = c.lightened(0.05)
				2: # Exit — door plank pattern
					if x % 8 < 1:
						c = c.darkened(0.15)
					if y < 4 or y > 27:
						c = c.darkened(0.1)
					# Arrow hint
					if y >= 20 and y <= 26 and x >= 12 and x <= 19:
						if (y == 20 and x >= 14 and x <= 17) or \
						   (y == 22 and x >= 13 and x <= 18) or \
						   (y == 24 and x >= 12 and x <= 19) or \
						   (y == 26 and x >= 15 and x <= 16):
							c = c.lightened(0.15)
				3: # Counter — wood grain
					if (x + y * 3) % 6 < 1:
						c = c.lightened(0.06)
					if y < 3:
						c = c.lightened(0.08)
					if y > 28:
						c = c.darkened(0.1)
				4: # Decoration — barrel/pillar
					var cx := 16
					var cy := 16
					var dx := x - cx
					var dy := y - cy
					if dx * dx + dy * dy < 144: # Circle for barrel
						c = c.lightened(0.08)
						if abs(dx) < 2:
							c = c.lightened(0.05) # Vertical band
					else:
						c = Color(0.28, 0.24, 0.2, 1.0) # Match floor outside barrel

			image.set_pixel(px, y, c)
