class_name OverworldCharacterSprite
extends Node2D

## Small 24×32 top-down character sprite using party leader's color.
## Subtle idle bob animation.

var char_color: Color = Color(0.8, 0.2, 0.2)
var anim_time: float = 0.0

const BOB_SPEED := 2.5
const BOB_AMOUNT := 1.0

func setup(color: Color) -> void:
	char_color = color

func _process(delta: float) -> void:
	anim_time += delta
	queue_redraw()

func _draw() -> void:
	var bob := sin(anim_time * BOB_SPEED) * BOB_AMOUNT
	var c := char_color
	var dk := c.darkened(0.25)
	var lt := c.lightened(0.15)
	var skin := Color(0.88, 0.72, 0.58)

	# Shadow
	draw_colored_polygon(PackedVector2Array([
		Vector2(4, 28 + bob), Vector2(20, 28 + bob),
		Vector2(22, 31 + bob), Vector2(2, 31 + bob)
	]), Color(0.0, 0.0, 0.0, 0.25))

	# Body
	draw_rect(Rect2(6, 14 + bob, 12, 14), c)
	# Highlight
	draw_rect(Rect2(10, 15 + bob, 4, 12), lt)

	# Legs
	draw_rect(Rect2(7, 26 + bob, 4, 5), dk)
	draw_rect(Rect2(13, 26 + bob, 4, 5), dk)

	# Arms
	draw_rect(Rect2(3, 16 + bob, 4, 8), c)
	draw_rect(Rect2(17, 16 + bob, 4, 8), c)

	# Head
	draw_circle(Vector2(12, 10 + bob), 7, skin)

	# Hair/helmet (top of head)
	draw_colored_polygon(PackedVector2Array([
		Vector2(5, 8 + bob), Vector2(7, 3 + bob), Vector2(17, 3 + bob), Vector2(19, 8 + bob)
	]), dk)

	# Eyes (tiny dots)
	draw_rect(Rect2(8, 9 + bob, 2, 2), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(14, 9 + bob, 2, 2), Color(0.1, 0.1, 0.1))
