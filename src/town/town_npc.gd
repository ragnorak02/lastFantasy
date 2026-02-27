class_name TownNPC
extends Node2D

## NPC node for town interiors. Draws a 24x32 colored humanoid via _draw().
## Same visual style as OverworldCharacterSprite with subtle idle bob.

var npc_data: Dictionary = {}
var tile_pos: Vector2i = Vector2i.ZERO
var npc_color: Color = Color(0.5, 0.5, 0.5)
var anim_time: float = 0.0

const BOB_SPEED := 2.0
const BOB_AMOUNT := 0.8
const TILE_SIZE := 32

func setup(data: Dictionary) -> void:
	npc_data = data
	tile_pos = data.get("tile_pos", Vector2i.ZERO)
	npc_color = data.get("color", Color(0.5, 0.5, 0.5))
	position = Vector2(tile_pos) * TILE_SIZE

func _process(delta: float) -> void:
	anim_time += delta
	queue_redraw()

func _draw() -> void:
	var bob := sin(anim_time * BOB_SPEED) * BOB_AMOUNT
	var c := npc_color
	var dk := c.darkened(0.25)
	var lt := c.lightened(0.15)
	var skin := Color(0.88, 0.72, 0.58)

	# Offset to center in tile
	var ox := 4.0

	# Shadow
	draw_colored_polygon(PackedVector2Array([
		Vector2(ox + 0, 28 + bob), Vector2(ox + 16, 28 + bob),
		Vector2(ox + 18, 31 + bob), Vector2(ox - 2, 31 + bob)
	]), Color(0.0, 0.0, 0.0, 0.25))

	# Body
	draw_rect(Rect2(ox + 2, 14 + bob, 12, 14), c)
	draw_rect(Rect2(ox + 6, 15 + bob, 4, 12), lt)

	# Legs
	draw_rect(Rect2(ox + 3, 26 + bob, 4, 5), dk)
	draw_rect(Rect2(ox + 9, 26 + bob, 4, 5), dk)

	# Arms
	draw_rect(Rect2(ox - 1, 16 + bob, 4, 8), c)
	draw_rect(Rect2(ox + 13, 16 + bob, 4, 8), c)

	# Head
	draw_circle(Vector2(ox + 8, 10 + bob), 7, skin)

	# Hair
	draw_colored_polygon(PackedVector2Array([
		Vector2(ox + 1, 8 + bob), Vector2(ox + 3, 3 + bob),
		Vector2(ox + 13, 3 + bob), Vector2(ox + 15, 8 + bob)
	]), dk)

	# Eyes
	draw_rect(Rect2(ox + 4, 9 + bob, 2, 2), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(ox + 10, 9 + bob, 2, 2), Color(0.1, 0.1, 0.1))
