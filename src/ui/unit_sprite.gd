class_name UnitSprite
extends Node2D

## Programmatic character/enemy sprite with distinct _draw() silhouettes.
## Replaces flat ColorRect placeholders. Same 72x96 bounding box.
## Swap-ready: replace _draw() with Sprite2D + texture later.

var unit_color: Color = Color.WHITE
var sprite_type: String = ""
var facing: int = 1  # 1 = facing right, -1 = facing left
var anim_time: float = 0.0

# Backwards-compatible property for any code reading .color
var color: Color:
	get: return unit_color

const W: float = 72.0
const H: float = 96.0
const BOB_SPEED: float = 2.0
const BOB_AMOUNT: float = 1.5

# Shared palette
var skin := Color(0.88, 0.72, 0.58)
var gold := Color(0.94, 0.78, 0.31)
var silver := Color(0.75, 0.78, 0.82)
var brown := Color(0.45, 0.3, 0.15)

func setup(p_color: Color, p_type: String, p_side: int) -> void:
	unit_color = p_color
	sprite_type = p_type.to_lower()
	facing = -1 if p_side == EnumsClass.UnitSide.PARTY else 1

func _process(delta: float) -> void:
	if modulate.a > 0.6:
		anim_time += delta
	queue_redraw()

func _draw() -> void:
	var bob := sin(anim_time * BOB_SPEED) * BOB_AMOUNT
	var xf_origin := Vector2(0, bob)
	var xf_scale := Vector2(1, 1)
	if facing == -1:
		xf_origin.x = W
		xf_scale.x = -1
	draw_set_transform(xf_origin, 0.0, xf_scale)

	match sprite_type:
		"warrior": _draw_warrior()
		"warrior_f": _draw_warrior_f()
		"mage": _draw_mage()
		"mage_f": _draw_mage_f()
		"healer": _draw_healer()
		"healer_f": _draw_healer_f()
		"thief": _draw_thief()
		"thief_f": _draw_thief_f()
		"ranger": _draw_ranger()
		"ranger_f": _draw_ranger_f()
		"knight": _draw_knight()
		"knight_f": _draw_knight_f()
		"monk": _draw_monk()
		"monk_f": _draw_monk_f()
		"bard": _draw_bard()
		"bard_f": _draw_bard_f()
		"goblin": _draw_goblin()
		"slime": _draw_slime()
		"skeleton": _draw_skeleton()
		"dark knight": _draw_dark_knight()
		_: _draw_fallback()

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ─── PARTY MEMBERS ───────────────────────────────────────────

func _draw_warrior() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)
	var dp := c.darkened(0.45)

	# Cape
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 30), Vector2(20, 74), Vector2(48, 74), Vector2(48, 30)
	]), dp)

	# Boots
	draw_rect(Rect2(22, 82, 12, 12), dp)
	draw_rect(Rect2(38, 82, 12, 12), dp)

	# Legs
	draw_rect(Rect2(24, 62, 10, 22), dk)
	draw_rect(Rect2(38, 62, 10, 22), dk)

	# Torso (broad)
	draw_rect(Rect2(20, 34, 32, 30), c)
	draw_rect(Rect2(34, 36, 4, 26), lt)

	# Belt
	draw_rect(Rect2(18, 60, 36, 4), gold)

	# Shoulder pauldrons
	draw_rect(Rect2(16, 30, 12, 8), dk)
	draw_rect(Rect2(44, 30, 12, 8), dk)

	# Shield (back-hand side = left when facing right)
	draw_rect(Rect2(8, 38, 14, 20), dk)
	draw_rect(Rect2(10, 40, 10, 16), c.darkened(0.15))
	draw_rect(Rect2(13, 44, 4, 8), gold)

	# Sword arm (front-hand = right)
	draw_rect(Rect2(52, 36, 6, 16), skin)

	# Sword blade
	draw_rect(Rect2(54, 8, 3, 32), silver)
	draw_rect(Rect2(53, 6, 5, 4), silver.lightened(0.2))
	# Crossguard + grip
	draw_rect(Rect2(50, 38, 11, 3), brown)
	draw_rect(Rect2(55, 41, 3, 8), brown.darkened(0.2))

	# Head
	draw_circle(Vector2(36, 20), 13, skin)

	# Helmet
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 22), Vector2(22, 10), Vector2(36, 4), Vector2(50, 10), Vector2(50, 22)
	]), dk)
	# Visor opening
	draw_rect(Rect2(26, 16, 20, 6), skin.darkened(0.1))
	# Eyes
	draw_rect(Rect2(30, 17, 4, 3), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(40, 17, 4, 3), Color(0.1, 0.1, 0.1))

func _draw_mage() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)

	# Robe (wide trapezoid)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 34), Vector2(10, 92), Vector2(62, 92), Vector2(48, 34)
	]), c)
	# Highlight fold
	draw_colored_polygon(PackedVector2Array([
		Vector2(34, 36), Vector2(30, 90), Vector2(40, 90), Vector2(38, 36)
	]), lt)
	# Hem trim
	draw_rect(Rect2(10, 88, 52, 4), gold)

	# Belt
	draw_rect(Rect2(22, 54, 28, 3), gold)

	# Sleeves
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 36), Vector2(6, 52), Vector2(18, 54)
	]), dk)
	draw_colored_polygon(PackedVector2Array([
		Vector2(52, 36), Vector2(66, 52), Vector2(54, 54)
	]), dk)

	# Staff
	draw_line(Vector2(58, 8), Vector2(58, 56), brown, 3.0)
	# Orb
	draw_circle(Vector2(58, 7), 6, Color(0.9, 0.85, 0.3, 0.9))
	draw_circle(Vector2(58, 7), 3, Color(1.0, 0.95, 0.7, 0.8))

	# Head
	draw_circle(Vector2(36, 24), 11, skin)
	draw_rect(Rect2(32, 22, 3, 3), Color(0.1, 0.1, 0.3))
	draw_rect(Rect2(38, 22, 3, 3), Color(0.1, 0.1, 0.3))

	# Pointed hat
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 18), Vector2(36, -10), Vector2(50, 18)
	]), c)
	# Brim
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 18), Vector2(54, 18), Vector2(52, 22), Vector2(20, 22)
	]), dk)
	# Hat band
	draw_rect(Rect2(26, 14, 20, 3), gold)

func _draw_healer() -> void:
	var c := unit_color
	var dk := c.darkened(0.25)
	var robe_c := c.lerp(Color.WHITE, 0.3)

	# Robe
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 32), Vector2(14, 92), Vector2(58, 92), Vector2(46, 32)
	]), robe_c)
	# Shadow fold
	draw_colored_polygon(PackedVector2Array([
		Vector2(30, 40), Vector2(26, 90), Vector2(34, 90), Vector2(34, 40)
	]), robe_c.darkened(0.1))

	# Sash
	draw_line(Vector2(28, 38), Vector2(44, 58), gold, 3.0)

	# Hood
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 28), Vector2(20, 12), Vector2(30, 6),
		Vector2(42, 6), Vector2(52, 12), Vector2(50, 28)
	]), c)
	# Inner shadow
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 26), Vector2(26, 16), Vector2(46, 16), Vector2(46, 26)
	]), dk)

	# Face
	draw_circle(Vector2(36, 22), 8, skin)
	draw_rect(Rect2(32, 21, 3, 2), Color(0.15, 0.3, 0.15))
	draw_rect(Rect2(38, 21, 3, 2), Color(0.15, 0.3, 0.15))

	# Staff with cross
	draw_line(Vector2(56, 4), Vector2(56, 60), brown, 2.5)
	draw_rect(Rect2(52, 2, 8, 3), Color(0.95, 0.95, 0.9))
	draw_rect(Rect2(54, -2, 4, 10), Color(0.95, 0.95, 0.9))

	# Hands
	draw_circle(Vector2(38, 50), 4, skin)
	draw_circle(Vector2(34, 50), 4, skin)

func _draw_thief() -> void:
	var c := unit_color
	var lt := c.lightened(0.15)
	var dk := c.darkened(0.25)
	var dp := c.darkened(0.45)

	# Short cape
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 28), Vector2(16, 58), Vector2(38, 58), Vector2(40, 28)
	]), dp)

	# Boots (pointed)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 80), Vector2(16, 94), Vector2(34, 94), Vector2(32, 80)
	]), dp)
	draw_colored_polygon(PackedVector2Array([
		Vector2(40, 80), Vector2(38, 94), Vector2(56, 94), Vector2(50, 80)
	]), dp)

	# Legs (thin, wide stance)
	draw_rect(Rect2(24, 62, 8, 20), dk)
	draw_rect(Rect2(42, 62, 8, 20), dk)

	# Body (lean, angled)
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 30), Vector2(24, 62), Vector2(50, 62), Vector2(46, 30)
	]), c)
	# Vest highlight
	draw_colored_polygon(PackedVector2Array([
		Vector2(30, 32), Vector2(29, 58), Vector2(36, 58), Vector2(36, 32)
	]), lt)

	# Belt + buckle
	draw_rect(Rect2(22, 56, 30, 3), dk)
	draw_rect(Rect2(34, 55, 5, 5), gold)

	# Hood (sharp/angular)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 26), Vector2(20, 10), Vector2(36, 2),
		Vector2(50, 10), Vector2(48, 26)
	]), dk)

	# Face (half hidden)
	draw_circle(Vector2(36, 20), 10, skin)
	# Shadow over upper face
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 20), Vector2(24, 12), Vector2(48, 12), Vector2(46, 20)
	]), dk)
	# Glinting eyes
	draw_rect(Rect2(32, 17, 4, 2), Color(0.95, 0.9, 0.5))
	draw_rect(Rect2(40, 17, 4, 2), Color(0.95, 0.9, 0.5))

	# Scarf
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 24), Vector2(14, 44), Vector2(20, 42)
	]), c.lightened(0.1))

	# Daggers
	draw_line(Vector2(52, 42), Vector2(60, 32), silver, 2.5)
	draw_line(Vector2(52, 42), Vector2(52, 46), brown, 2.0)
	draw_line(Vector2(18, 44), Vector2(10, 34), silver, 2.5)
	draw_line(Vector2(18, 44), Vector2(18, 48), brown, 2.0)

# ─── FEMALE VARIANTS ────────────────────────────────────────

func _draw_warrior_f() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)
	var dp := c.darkened(0.45)

	# Cape (shorter)
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 32), Vector2(22, 68), Vector2(46, 68), Vector2(46, 32)
	]), dp)

	# Boots
	draw_rect(Rect2(24, 82, 10, 12), dp)
	draw_rect(Rect2(40, 82, 10, 12), dp)

	# Legs (slimmer)
	draw_rect(Rect2(26, 62, 8, 22), dk)
	draw_rect(Rect2(40, 62, 8, 22), dk)

	# Torso (narrower)
	draw_rect(Rect2(22, 34, 28, 28), c)
	draw_rect(Rect2(34, 36, 4, 24), lt)

	# Belt
	draw_rect(Rect2(20, 58, 32, 4), gold)

	# Shoulder pauldrons (smaller)
	draw_rect(Rect2(18, 30, 10, 6), dk)
	draw_rect(Rect2(44, 30, 10, 6), dk)

	# Shield
	draw_rect(Rect2(10, 38, 12, 18), dk)
	draw_rect(Rect2(12, 40, 8, 14), c.darkened(0.15))
	draw_rect(Rect2(14, 44, 4, 6), gold)

	# Sword arm
	draw_rect(Rect2(52, 36, 5, 14), skin)

	# Sword blade
	draw_rect(Rect2(54, 10, 3, 30), silver)
	draw_rect(Rect2(53, 8, 5, 4), silver.lightened(0.2))
	draw_rect(Rect2(50, 38, 11, 3), brown)
	draw_rect(Rect2(55, 41, 3, 7), brown.darkened(0.2))

	# Head
	draw_circle(Vector2(36, 20), 12, skin)

	# Long hair behind helmet
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 18), Vector2(24, 36), Vector2(30, 38), Vector2(32, 22)
	]), Color(0.55, 0.3, 0.15))
	draw_colored_polygon(PackedVector2Array([
		Vector2(40, 22), Vector2(42, 38), Vector2(48, 36), Vector2(46, 18)
	]), Color(0.55, 0.3, 0.15))

	# Helmet (open-face)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 20), Vector2(24, 10), Vector2(36, 5), Vector2(48, 10), Vector2(48, 20)
	]), dk)
	# Face visible
	draw_rect(Rect2(28, 16, 16, 8), skin.darkened(0.05))
	# Eyes
	draw_rect(Rect2(30, 17, 3, 3), Color(0.15, 0.35, 0.15))
	draw_rect(Rect2(39, 17, 3, 3), Color(0.15, 0.35, 0.15))

func _draw_mage_f() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)

	# Robe (fitted silhouette)
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 34), Vector2(14, 92), Vector2(58, 92), Vector2(46, 34)
	]), c)
	# Highlight fold
	draw_colored_polygon(PackedVector2Array([
		Vector2(34, 36), Vector2(30, 90), Vector2(40, 90), Vector2(38, 36)
	]), lt)
	# Hem trim
	draw_rect(Rect2(14, 88, 44, 4), gold)

	# Waist sash
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 50), Vector2(22, 54), Vector2(48, 54), Vector2(50, 50)
	]), gold)
	# Sash tail
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 54), Vector2(18, 68), Vector2(24, 66)
	]), gold.darkened(0.2))

	# Sleeves (puffed)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 36), Vector2(8, 48), Vector2(12, 52), Vector2(20, 50)
	]), dk)
	draw_colored_polygon(PackedVector2Array([
		Vector2(50, 36), Vector2(64, 48), Vector2(60, 52), Vector2(52, 50)
	]), dk)

	# Staff
	draw_line(Vector2(58, 6), Vector2(58, 56), brown, 3.0)
	# Crystal (star shape)
	draw_circle(Vector2(58, 5), 5, Color(0.8, 0.5, 0.9, 0.9))
	draw_circle(Vector2(58, 5), 2.5, Color(0.95, 0.8, 1.0, 0.8))

	# Head
	draw_circle(Vector2(36, 24), 11, skin)
	draw_rect(Rect2(32, 22, 3, 3), Color(0.1, 0.1, 0.3))
	draw_rect(Rect2(38, 22, 3, 3), Color(0.1, 0.1, 0.3))

	# Long flowing hair
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 20), Vector2(20, 44), Vector2(28, 42), Vector2(28, 18)
	]), Color(0.2, 0.15, 0.4))
	draw_colored_polygon(PackedVector2Array([
		Vector2(44, 18), Vector2(44, 42), Vector2(52, 44), Vector2(48, 20)
	]), Color(0.2, 0.15, 0.4))

	# Pointed hat (taller, with ribbon)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 18), Vector2(34, -14), Vector2(50, 18)
	]), c)
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 18), Vector2(54, 18), Vector2(52, 22), Vector2(20, 22)
	]), dk)
	draw_rect(Rect2(26, 14, 20, 3), gold)
	# Ribbon
	draw_colored_polygon(PackedVector2Array([
		Vector2(46, 16), Vector2(56, 10), Vector2(58, 18)
	]), c.lightened(0.1))

func _draw_healer_f() -> void:
	var c := unit_color
	var dk := c.darkened(0.25)
	var robe_c := c.lerp(Color.WHITE, 0.35)

	# Robe (fitted)
	draw_colored_polygon(PackedVector2Array([
		Vector2(28, 32), Vector2(16, 92), Vector2(56, 92), Vector2(44, 32)
	]), robe_c)
	# Shadow fold
	draw_colored_polygon(PackedVector2Array([
		Vector2(32, 40), Vector2(28, 90), Vector2(36, 90), Vector2(36, 40)
	]), robe_c.darkened(0.1))

	# Waist ribbon
	draw_rect(Rect2(26, 50, 20, 3), gold)
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 50), Vector2(18, 62), Vector2(24, 60)
	]), gold.darkened(0.15))

	# Hood (softer shape)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 28), Vector2(22, 12), Vector2(32, 6),
		Vector2(40, 6), Vector2(50, 12), Vector2(48, 28)
	]), c)
	draw_colored_polygon(PackedVector2Array([
		Vector2(28, 26), Vector2(28, 16), Vector2(44, 16), Vector2(44, 26)
	]), dk)

	# Face
	draw_circle(Vector2(36, 22), 8, skin)
	draw_rect(Rect2(32, 21, 3, 2), Color(0.15, 0.3, 0.15))
	draw_rect(Rect2(38, 21, 3, 2), Color(0.15, 0.3, 0.15))
	# Gentle smile
	draw_line(Vector2(33, 26), Vector2(36, 27), Color(0.5, 0.3, 0.25), 1.0)
	draw_line(Vector2(36, 27), Vector2(39, 26), Color(0.5, 0.3, 0.25), 1.0)

	# Hair peeking from hood
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 24), Vector2(24, 34), Vector2(28, 32)
	]), Color(0.85, 0.75, 0.5))
	draw_colored_polygon(PackedVector2Array([
		Vector2(46, 24), Vector2(48, 34), Vector2(44, 32)
	]), Color(0.85, 0.75, 0.5))

	# Staff with cross (thinner)
	draw_line(Vector2(54, 4), Vector2(54, 58), brown, 2.0)
	draw_rect(Rect2(50, 2, 8, 3), Color(0.95, 0.95, 0.9))
	draw_rect(Rect2(52, -2, 4, 10), Color(0.95, 0.95, 0.9))

	# Hands clasped
	draw_circle(Vector2(36, 50), 4, skin)

func _draw_thief_f() -> void:
	var c := unit_color
	var lt := c.lightened(0.15)
	var dk := c.darkened(0.25)
	var dp := c.darkened(0.45)

	# Short cape
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 28), Vector2(18, 54), Vector2(38, 54), Vector2(40, 28)
	]), dp)

	# Boots (pointed, heeled)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 78), Vector2(16, 94), Vector2(32, 94), Vector2(32, 82)
	]), dp)
	draw_colored_polygon(PackedVector2Array([
		Vector2(40, 78), Vector2(38, 94), Vector2(54, 94), Vector2(48, 82)
	]), dp)

	# Legs (thinner)
	draw_rect(Rect2(26, 62, 7, 18), dk)
	draw_rect(Rect2(42, 62, 7, 18), dk)

	# Body (slim, fitted)
	draw_colored_polygon(PackedVector2Array([
		Vector2(28, 30), Vector2(26, 60), Vector2(48, 60), Vector2(44, 30)
	]), c)
	# Vest highlight
	draw_colored_polygon(PackedVector2Array([
		Vector2(32, 32), Vector2(31, 56), Vector2(37, 56), Vector2(37, 32)
	]), lt)

	# Belt + buckle
	draw_rect(Rect2(24, 56, 26, 3), dk)
	draw_rect(Rect2(34, 55, 5, 5), gold)

	# Hood (angular)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 24), Vector2(22, 10), Vector2(36, 2),
		Vector2(50, 10), Vector2(48, 24)
	]), dk)

	# Face (half hidden)
	draw_circle(Vector2(36, 19), 9, skin)
	# Shadow over upper face
	draw_colored_polygon(PackedVector2Array([
		Vector2(27, 19), Vector2(25, 12), Vector2(47, 12), Vector2(45, 19)
	]), dk)
	# Glinting eyes
	draw_rect(Rect2(32, 16, 4, 2), Color(0.95, 0.9, 0.5))
	draw_rect(Rect2(40, 16, 4, 2), Color(0.95, 0.9, 0.5))

	# Ponytail from under hood
	draw_colored_polygon(PackedVector2Array([
		Vector2(42, 14), Vector2(52, 22), Vector2(56, 40), Vector2(50, 38), Vector2(46, 20)
	]), Color(0.35, 0.2, 0.1))

	# Scarf (flowing)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 22), Vector2(12, 46), Vector2(18, 44), Vector2(22, 24)
	]), c.lightened(0.1))

	# Daggers
	draw_line(Vector2(52, 40), Vector2(60, 30), silver, 2.5)
	draw_line(Vector2(52, 40), Vector2(52, 44), brown, 2.0)
	draw_line(Vector2(18, 42), Vector2(10, 32), silver, 2.5)
	draw_line(Vector2(18, 42), Vector2(18, 46), brown, 2.0)

# ─── NEW CLASSES ────────────────────────────────────────────

func _draw_ranger() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)
	var dp := c.darkened(0.45)

	# Hooded cloak
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 26), Vector2(14, 80), Vector2(50, 80), Vector2(50, 26)
	]), dp)

	# Boots (rugged)
	draw_rect(Rect2(22, 82, 12, 12), brown.darkened(0.2))
	draw_rect(Rect2(38, 82, 12, 12), brown.darkened(0.2))

	# Legs
	draw_rect(Rect2(24, 62, 10, 22), dk)
	draw_rect(Rect2(38, 62, 10, 22), dk)

	# Torso (leather vest)
	draw_rect(Rect2(22, 32, 28, 30), c)
	draw_rect(Rect2(34, 34, 3, 26), lt)

	# Belt with pouches
	draw_rect(Rect2(20, 58, 32, 4), brown)
	draw_rect(Rect2(42, 56, 6, 8), brown.darkened(0.15))
	draw_rect(Rect2(22, 56, 5, 7), brown.darkened(0.15))

	# Hood (up)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 26), Vector2(20, 10), Vector2(36, 4), Vector2(52, 10), Vector2(50, 26)
	]), dp)

	# Face in shadow
	draw_circle(Vector2(36, 20), 10, skin.darkened(0.1))
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 18), Vector2(24, 12), Vector2(48, 12), Vector2(48, 18)
	]), dp)
	# Eyes
	draw_rect(Rect2(30, 16, 4, 3), Color(0.2, 0.5, 0.2))
	draw_rect(Rect2(40, 16, 4, 3), Color(0.2, 0.5, 0.2))

	# Quiver (over shoulder)
	draw_rect(Rect2(14, 20, 6, 30), brown)
	# Arrow tips
	draw_colored_polygon(PackedVector2Array([
		Vector2(15, 18), Vector2(17, 14), Vector2(19, 18)
	]), silver)
	draw_colored_polygon(PackedVector2Array([
		Vector2(17, 18), Vector2(19, 12), Vector2(21, 18)
	]), silver)

	# Bow (right hand)
	draw_line(Vector2(56, 20), Vector2(58, 54), brown, 3.0)
	# Bowstring
	draw_line(Vector2(56, 20), Vector2(54, 37), Color(0.8, 0.8, 0.75), 1.0)
	draw_line(Vector2(54, 37), Vector2(58, 54), Color(0.8, 0.8, 0.75), 1.0)

	# Right arm
	draw_rect(Rect2(50, 36, 6, 14), skin)

func _draw_ranger_f() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)
	var dp := c.darkened(0.45)

	# Hooded cloak (shorter)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 26), Vector2(16, 72), Vector2(48, 72), Vector2(48, 26)
	]), dp)

	# Boots
	draw_rect(Rect2(24, 82, 10, 12), brown.darkened(0.2))
	draw_rect(Rect2(40, 82, 10, 12), brown.darkened(0.2))

	# Legs (slimmer)
	draw_rect(Rect2(26, 62, 8, 22), dk)
	draw_rect(Rect2(40, 62, 8, 22), dk)

	# Torso (fitted leather)
	draw_rect(Rect2(24, 32, 24, 28), c)
	draw_rect(Rect2(34, 34, 3, 24), lt)

	# Belt with pouches
	draw_rect(Rect2(22, 56, 28, 4), brown)
	draw_rect(Rect2(40, 54, 5, 7), brown.darkened(0.15))

	# Hood (up)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 24), Vector2(22, 10), Vector2(36, 4), Vector2(50, 10), Vector2(48, 24)
	]), dp)

	# Face
	draw_circle(Vector2(36, 19), 9, skin)
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 17), Vector2(26, 12), Vector2(46, 12), Vector2(46, 17)
	]), dp)
	draw_rect(Rect2(31, 16, 3, 3), Color(0.2, 0.5, 0.2))
	draw_rect(Rect2(40, 16, 3, 3), Color(0.2, 0.5, 0.2))

	# Braid from under hood
	draw_colored_polygon(PackedVector2Array([
		Vector2(44, 18), Vector2(50, 28), Vector2(52, 44), Vector2(48, 42), Vector2(46, 24)
	]), Color(0.5, 0.3, 0.15))

	# Quiver
	draw_rect(Rect2(16, 22, 5, 26), brown)
	draw_colored_polygon(PackedVector2Array([
		Vector2(17, 20), Vector2(18.5, 16), Vector2(20, 20)
	]), silver)

	# Bow
	draw_line(Vector2(54, 18), Vector2(56, 52), brown, 2.5)
	draw_line(Vector2(54, 18), Vector2(52, 35), Color(0.8, 0.8, 0.75), 1.0)
	draw_line(Vector2(52, 35), Vector2(56, 52), Color(0.8, 0.8, 0.75), 1.0)

	# Arm
	draw_rect(Rect2(48, 36, 5, 12), skin)

func _draw_knight() -> void:
	var c := unit_color
	var lt := c.lightened(0.15)
	var dk := c.darkened(0.2)
	var dp := c.darkened(0.4)

	# Cape
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 28), Vector2(12, 88), Vector2(52, 88), Vector2(52, 28)
	]), dp)

	# Boots (heavy plate)
	draw_rect(Rect2(20, 82, 14, 14), dk)
	draw_rect(Rect2(40, 82, 14, 14), dk)
	draw_rect(Rect2(20, 82, 14, 3), lt)
	draw_rect(Rect2(40, 82, 14, 3), lt)

	# Legs (full plate)
	draw_rect(Rect2(22, 60, 12, 24), c)
	draw_rect(Rect2(40, 60, 12, 24), c)
	# Knee guards
	draw_rect(Rect2(20, 68, 16, 5), lt)
	draw_rect(Rect2(38, 68, 16, 5), lt)

	# Torso (heavy plate)
	draw_rect(Rect2(16, 28, 40, 34), c)
	draw_line(Vector2(36, 30), Vector2(36, 60), lt, 2.0)

	# Belt
	draw_rect(Rect2(14, 58, 44, 4), dk)
	draw_rect(Rect2(32, 57, 8, 6), gold)

	# Shoulder plates (large)
	draw_rect(Rect2(10, 24, 14, 10), dk)
	draw_rect(Rect2(48, 24, 14, 10), dk)
	draw_rect(Rect2(10, 24, 14, 3), lt)
	draw_rect(Rect2(48, 24, 14, 3), lt)

	# Tower shield (left)
	draw_rect(Rect2(2, 30, 16, 32), dk)
	draw_rect(Rect2(4, 32, 12, 28), c)
	draw_colored_polygon(PackedVector2Array([
		Vector2(7, 40), Vector2(10, 36), Vector2(13, 40), Vector2(10, 44)
	]), gold)

	# Lance (right)
	draw_rect(Rect2(60, 4, 4, 52), silver)
	draw_colored_polygon(PackedVector2Array([
		Vector2(60, 4), Vector2(62, -4), Vector2(64, 4)
	]), silver.lightened(0.2))
	draw_rect(Rect2(58, 48, 8, 3), brown)

	# Arms
	draw_rect(Rect2(8, 34, 10, 16), c)
	draw_rect(Rect2(54, 34, 10, 16), c)

	# Full helm (no face visible)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 26), Vector2(20, 6), Vector2(28, 0),
		Vector2(44, 0), Vector2(52, 6), Vector2(52, 26)
	]), dk)
	# Narrow visor slit
	draw_rect(Rect2(26, 14, 20, 3), Color(0.15, 0.12, 0.2, 0.9))
	# Crest/plume
	draw_colored_polygon(PackedVector2Array([
		Vector2(34, 0), Vector2(36, -8), Vector2(38, 0)
	]), gold)

func _draw_knight_f() -> void:
	var c := unit_color
	var lt := c.lightened(0.15)
	var dk := c.darkened(0.2)
	var dp := c.darkened(0.4)

	# Cape (shorter)
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 28), Vector2(14, 82), Vector2(50, 82), Vector2(50, 28)
	]), dp)

	# Boots
	draw_rect(Rect2(22, 82, 12, 14), dk)
	draw_rect(Rect2(40, 82, 12, 14), dk)
	draw_rect(Rect2(22, 82, 12, 3), lt)
	draw_rect(Rect2(40, 82, 12, 3), lt)

	# Legs
	draw_rect(Rect2(24, 60, 10, 24), c)
	draw_rect(Rect2(40, 60, 10, 24), c)
	draw_rect(Rect2(22, 68, 14, 4), lt)
	draw_rect(Rect2(38, 68, 14, 4), lt)

	# Torso (contoured plate)
	draw_rect(Rect2(18, 28, 36, 32), c)
	draw_line(Vector2(36, 30), Vector2(36, 58), lt, 2.0)

	# Belt
	draw_rect(Rect2(16, 56, 40, 4), dk)
	draw_rect(Rect2(32, 55, 8, 6), gold)

	# Shoulder plates
	draw_rect(Rect2(12, 24, 12, 8), dk)
	draw_rect(Rect2(48, 24, 12, 8), dk)
	draw_rect(Rect2(12, 24, 12, 3), lt)
	draw_rect(Rect2(48, 24, 12, 3), lt)

	# Tower shield
	draw_rect(Rect2(4, 32, 14, 28), dk)
	draw_rect(Rect2(6, 34, 10, 24), c)
	draw_colored_polygon(PackedVector2Array([
		Vector2(9, 42), Vector2(11, 38), Vector2(13, 42), Vector2(11, 46)
	]), gold)

	# Sword (instead of lance)
	draw_rect(Rect2(58, 8, 3, 38), silver)
	draw_rect(Rect2(57, 6, 5, 4), silver.lightened(0.2))
	draw_rect(Rect2(54, 44, 11, 3), brown)
	draw_rect(Rect2(59, 47, 3, 7), brown.darkened(0.2))

	# Arms
	draw_rect(Rect2(10, 34, 8, 14), c)
	draw_rect(Rect2(54, 34, 8, 14), c)

	# Full helm with ponytail slot
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 26), Vector2(22, 6), Vector2(30, 0),
		Vector2(42, 0), Vector2(50, 6), Vector2(50, 26)
	]), dk)
	draw_rect(Rect2(28, 14, 16, 3), Color(0.15, 0.12, 0.2, 0.9))
	# Ponytail from helmet
	draw_colored_polygon(PackedVector2Array([
		Vector2(44, 8), Vector2(52, 16), Vector2(54, 36), Vector2(50, 34), Vector2(48, 14)
	]), Color(0.7, 0.6, 0.4))
	# Plume
	draw_colored_polygon(PackedVector2Array([
		Vector2(34, 0), Vector2(36, -6), Vector2(38, 0)
	]), gold)

func _draw_monk() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)

	# Loose pants
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 54), Vector2(16, 82), Vector2(32, 82), Vector2(34, 54)
	]), dk)
	draw_colored_polygon(PackedVector2Array([
		Vector2(38, 54), Vector2(40, 82), Vector2(56, 82), Vector2(52, 54)
	]), dk)

	# Feet (wrapped)
	draw_rect(Rect2(18, 82, 14, 10), brown)
	draw_rect(Rect2(40, 82, 14, 10), brown)

	# Bare torso (muscular)
	draw_rect(Rect2(20, 28, 32, 28), skin)
	# Chest definition
	draw_line(Vector2(36, 30), Vector2(36, 46), skin.darkened(0.1), 1.5)
	draw_line(Vector2(26, 34), Vector2(34, 36), skin.darkened(0.08), 1.0)
	draw_line(Vector2(38, 36), Vector2(46, 34), skin.darkened(0.08), 1.0)
	# Abs
	draw_line(Vector2(30, 42), Vector2(42, 42), skin.darkened(0.08), 1.0)
	draw_line(Vector2(30, 48), Vector2(42, 48), skin.darkened(0.08), 1.0)

	# Sash/belt
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 52), Vector2(16, 56), Vector2(54, 56), Vector2(56, 52)
	]), c)
	# Sash tail
	draw_colored_polygon(PackedVector2Array([
		Vector2(16, 56), Vector2(10, 72), Vector2(18, 70)
	]), c.darkened(0.1))

	# Arms (muscular)
	draw_rect(Rect2(12, 30, 10, 18), skin)
	draw_rect(Rect2(50, 30, 10, 18), skin)

	# Hand wraps
	draw_rect(Rect2(12, 44, 10, 8), Color(0.9, 0.88, 0.82))
	draw_rect(Rect2(50, 44, 10, 8), Color(0.9, 0.88, 0.82))
	# Fists
	draw_rect(Rect2(50, 48, 10, 6), skin)
	draw_rect(Rect2(12, 48, 10, 6), skin)

	# Head
	draw_circle(Vector2(36, 18), 12, skin)
	# Eyes (determined)
	draw_rect(Rect2(30, 16, 4, 3), Color(0.15, 0.1, 0.05))
	draw_rect(Rect2(40, 16, 4, 3), Color(0.15, 0.1, 0.05))
	# Brow
	draw_line(Vector2(28, 14), Vector2(35, 13), Color(0.15, 0.1, 0.05), 1.5)
	draw_line(Vector2(39, 13), Vector2(46, 14), Color(0.15, 0.1, 0.05), 1.5)

	# Topknot
	draw_colored_polygon(PackedVector2Array([
		Vector2(32, 8), Vector2(36, -4), Vector2(40, 8)
	]), Color(0.2, 0.15, 0.1))
	draw_rect(Rect2(34, 4, 4, 6), Color(0.2, 0.15, 0.1))

	# Headband
	draw_rect(Rect2(24, 10, 24, 3), c)

func _draw_monk_f() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)

	# Loose pants
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 54), Vector2(18, 82), Vector2(32, 82), Vector2(34, 54)
	]), dk)
	draw_colored_polygon(PackedVector2Array([
		Vector2(38, 54), Vector2(40, 82), Vector2(54, 82), Vector2(50, 54)
	]), dk)

	# Feet (wrapped)
	draw_rect(Rect2(20, 82, 12, 10), brown)
	draw_rect(Rect2(40, 82, 12, 10), brown)

	# Torso (wrapped top)
	draw_rect(Rect2(22, 28, 28, 26), c)
	# Wrap detail
	draw_line(Vector2(24, 32), Vector2(48, 38), c.lightened(0.1), 2.0)
	draw_line(Vector2(24, 38), Vector2(48, 44), c.lightened(0.1), 2.0)

	# Exposed midriff
	draw_rect(Rect2(26, 48, 20, 6), skin)

	# Sash/belt
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 52), Vector2(18, 56), Vector2(52, 56), Vector2(54, 52)
	]), c.darkened(0.1))

	# Arms (toned)
	draw_rect(Rect2(14, 30, 8, 16), skin)
	draw_rect(Rect2(50, 30, 8, 16), skin)

	# Hand wraps
	draw_rect(Rect2(14, 42, 8, 8), Color(0.9, 0.88, 0.82))
	draw_rect(Rect2(50, 42, 8, 8), Color(0.9, 0.88, 0.82))

	# Head
	draw_circle(Vector2(36, 18), 11, skin)
	draw_rect(Rect2(31, 16, 3, 3), Color(0.15, 0.1, 0.05))
	draw_rect(Rect2(40, 16, 3, 3), Color(0.15, 0.1, 0.05))

	# High ponytail
	draw_colored_polygon(PackedVector2Array([
		Vector2(32, 10), Vector2(36, 0), Vector2(40, 10)
	]), Color(0.2, 0.15, 0.1))
	draw_colored_polygon(PackedVector2Array([
		Vector2(38, 4), Vector2(46, 14), Vector2(48, 38), Vector2(44, 36), Vector2(42, 12)
	]), Color(0.2, 0.15, 0.1))

	# Headband
	draw_rect(Rect2(25, 10, 22, 3), c)

func _draw_bard() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)

	# Doublet (fancy tunic)
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 32), Vector2(18, 78), Vector2(54, 78), Vector2(48, 32)
	]), c)
	# Center seam with gold buttons
	draw_line(Vector2(36, 34), Vector2(36, 74), dk, 1.5)
	draw_circle(Vector2(36, 40), 2, gold)
	draw_circle(Vector2(36, 50), 2, gold)
	draw_circle(Vector2(36, 60), 2, gold)

	# Boots (knee-high, fancy)
	draw_rect(Rect2(20, 72, 12, 22), brown.darkened(0.2))
	draw_rect(Rect2(40, 72, 12, 22), brown.darkened(0.2))
	draw_rect(Rect2(20, 72, 12, 3), brown)
	draw_rect(Rect2(40, 72, 12, 3), brown)

	# Sleeves (puffy)
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 32), Vector2(8, 38), Vector2(6, 50), Vector2(16, 48)
	]), lt)
	draw_colored_polygon(PackedVector2Array([
		Vector2(52, 32), Vector2(64, 38), Vector2(66, 50), Vector2(56, 48)
	]), lt)

	# Belt
	draw_rect(Rect2(20, 54, 32, 3), gold)

	# Lute (held in front)
	draw_colored_polygon(PackedVector2Array([
		Vector2(8, 42), Vector2(4, 56), Vector2(8, 66), Vector2(18, 68),
		Vector2(22, 58), Vector2(18, 46)
	]), brown)
	draw_colored_polygon(PackedVector2Array([
		Vector2(10, 48), Vector2(8, 58), Vector2(14, 62), Vector2(18, 54)
	]), brown.lightened(0.1))
	# Strings
	draw_line(Vector2(12, 46), Vector2(14, 64), Color(0.85, 0.8, 0.6), 0.5)
	draw_line(Vector2(14, 46), Vector2(16, 64), Color(0.85, 0.8, 0.6), 0.5)
	# Neck
	draw_rect(Rect2(10, 32, 4, 14), brown)

	# Hands
	draw_circle(Vector2(16, 50), 4, skin)
	draw_circle(Vector2(56, 46), 4, skin)

	# Head
	draw_circle(Vector2(36, 20), 12, skin)
	draw_rect(Rect2(31, 18, 3, 3), Color(0.2, 0.15, 0.3))
	draw_rect(Rect2(40, 18, 3, 3), Color(0.2, 0.15, 0.3))

	# Feathered cap
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 18), Vector2(24, 6), Vector2(48, 6), Vector2(50, 18)
	]), c)
	draw_rect(Rect2(22, 16, 28, 3), dk)
	# Feather
	draw_colored_polygon(PackedVector2Array([
		Vector2(46, 6), Vector2(58, -4), Vector2(56, 4), Vector2(48, 8)
	]), lt)
	draw_line(Vector2(48, 6), Vector2(56, -2), dk, 1.0)

	# Wavy hair
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 16), Vector2(22, 30), Vector2(28, 28)
	]), Color(0.45, 0.3, 0.15))
	draw_colored_polygon(PackedVector2Array([
		Vector2(48, 16), Vector2(50, 30), Vector2(44, 28)
	]), Color(0.45, 0.3, 0.15))

func _draw_bard_f() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)

	# Dress (elegant, fitted top, flared bottom)
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 32), Vector2(12, 92), Vector2(60, 92), Vector2(46, 32)
	]), c)
	# Skirt highlight
	draw_colored_polygon(PackedVector2Array([
		Vector2(32, 54), Vector2(26, 90), Vector2(40, 90), Vector2(38, 54)
	]), lt)
	# Hem trim
	draw_rect(Rect2(12, 88, 48, 4), gold)

	# Bodice detail
	draw_line(Vector2(36, 34), Vector2(36, 52), dk, 1.5)
	draw_circle(Vector2(36, 38), 1.5, gold)
	draw_circle(Vector2(36, 44), 1.5, gold)

	# Belt/sash
	draw_rect(Rect2(24, 50, 24, 3), gold)

	# Sleeves (puffy)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 32), Vector2(10, 38), Vector2(8, 48), Vector2(18, 46)
	]), lt)
	draw_colored_polygon(PackedVector2Array([
		Vector2(50, 32), Vector2(62, 38), Vector2(64, 48), Vector2(54, 46)
	]), lt)

	# Lute (smaller, held gracefully)
	draw_colored_polygon(PackedVector2Array([
		Vector2(6, 42), Vector2(4, 54), Vector2(8, 62), Vector2(16, 64),
		Vector2(20, 56), Vector2(16, 44)
	]), brown)
	draw_colored_polygon(PackedVector2Array([
		Vector2(8, 46), Vector2(6, 56), Vector2(12, 58), Vector2(16, 52)
	]), brown.lightened(0.1))
	draw_line(Vector2(10, 44), Vector2(12, 60), Color(0.85, 0.8, 0.6), 0.5)
	draw_line(Vector2(12, 44), Vector2(14, 60), Color(0.85, 0.8, 0.6), 0.5)
	draw_rect(Rect2(8, 32, 4, 14), brown)

	# Hands
	draw_circle(Vector2(14, 48), 3.5, skin)
	draw_circle(Vector2(54, 44), 3.5, skin)

	# Head
	draw_circle(Vector2(36, 20), 11, skin)
	draw_rect(Rect2(32, 18, 3, 3), Color(0.2, 0.15, 0.3))
	draw_rect(Rect2(39, 18, 3, 3), Color(0.2, 0.15, 0.3))

	# Long flowing hair
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 16), Vector2(20, 42), Vector2(28, 40), Vector2(26, 14)
	]), Color(0.65, 0.45, 0.2))
	draw_colored_polygon(PackedVector2Array([
		Vector2(46, 14), Vector2(44, 40), Vector2(52, 42), Vector2(48, 16)
	]), Color(0.65, 0.45, 0.2))

	# Beret with feather
	draw_colored_polygon(PackedVector2Array([
		Vector2(24, 16), Vector2(26, 8), Vector2(46, 8), Vector2(48, 16)
	]), c)
	draw_rect(Rect2(24, 14, 24, 3), dk)
	# Feather
	draw_colored_polygon(PackedVector2Array([
		Vector2(44, 8), Vector2(56, -2), Vector2(54, 6), Vector2(46, 10)
	]), lt)
	draw_line(Vector2(46, 8), Vector2(54, 0), dk, 1.0)

# ─── ENEMIES ─────────────────────────────────────────────────

func _draw_goblin() -> void:
	var c := unit_color
	var lt := c.lightened(0.2)
	var dk := c.darkened(0.25)
	var dp := c.darkened(0.45)
	var yo: float = 8.0  # vertical offset (goblin is short)

	# Body
	draw_rect(Rect2(24, 50 + yo, 24, 20), c)

	# Loincloth
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 68 + yo), Vector2(30, 76 + yo),
		Vector2(42, 76 + yo), Vector2(46, 68 + yo)
	]), dk)

	# Legs
	draw_rect(Rect2(26, 70 + yo, 8, 10), dk)
	draw_rect(Rect2(38, 70 + yo, 8, 10), dk)
	# Feet
	draw_rect(Rect2(24, 78 + yo, 12, 6), dp)
	draw_rect(Rect2(36, 78 + yo, 12, 6), dp)

	# Arms
	draw_rect(Rect2(16, 52 + yo, 8, 4), c)
	draw_rect(Rect2(48, 52 + yo, 8, 4), c)

	# Club in right hand
	draw_rect(Rect2(54, 40 + yo, 6, 20), brown)
	draw_rect(Rect2(52, 36 + yo, 10, 8), brown.darkened(0.2))

	# Big head
	draw_circle(Vector2(36, 38 + yo), 16, c)
	draw_circle(Vector2(36, 40 + yo), 10, lt)

	# Big yellow eyes
	draw_circle(Vector2(30, 36 + yo), 5, Color(0.95, 0.9, 0.2))
	draw_circle(Vector2(42, 36 + yo), 5, Color(0.95, 0.9, 0.2))
	draw_circle(Vector2(31, 36 + yo), 2, Color(0.05, 0.05, 0.05))
	draw_circle(Vector2(43, 36 + yo), 2, Color(0.05, 0.05, 0.05))

	# Pointy ears
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 34 + yo), Vector2(8, 28 + yo), Vector2(20, 42 + yo)
	]), c)
	draw_colored_polygon(PackedVector2Array([
		Vector2(52, 34 + yo), Vector2(64, 28 + yo), Vector2(52, 42 + yo)
	]), c)

	# Jagged mouth
	var mouth_y := 46.0 + yo
	draw_line(Vector2(28, mouth_y), Vector2(32, mouth_y + 2), Color(0.15, 0.05, 0.05), 1.5)
	draw_line(Vector2(32, mouth_y + 2), Vector2(36, mouth_y - 1), Color(0.15, 0.05, 0.05), 1.5)
	draw_line(Vector2(36, mouth_y - 1), Vector2(40, mouth_y + 2), Color(0.15, 0.05, 0.05), 1.5)
	draw_line(Vector2(40, mouth_y + 2), Vector2(44, mouth_y), Color(0.15, 0.05, 0.05), 1.5)

func _draw_slime() -> void:
	var c := unit_color
	var lt := c.lightened(0.3)
	var dk := c.darkened(0.2)

	# Ground shadow
	draw_colored_polygon(PackedVector2Array([
		Vector2(10, 90), Vector2(62, 90), Vector2(58, 96), Vector2(14, 96)
	]), Color(0.05, 0.04, 0.08, 0.5))

	# Main blob
	draw_colored_polygon(PackedVector2Array([
		Vector2(12, 88), Vector2(8, 72), Vector2(10, 52),
		Vector2(18, 38), Vector2(30, 30), Vector2(42, 30),
		Vector2(54, 38), Vector2(62, 52), Vector2(64, 72),
		Vector2(60, 88)
	]), c)

	# Inner lighter area
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 82), Vector2(16, 64), Vector2(20, 48),
		Vector2(30, 40), Vector2(42, 40),
		Vector2(52, 48), Vector2(56, 64), Vector2(52, 82)
	]), lt)

	# Eyes
	draw_circle(Vector2(28, 52), 6, Color(0.95, 0.95, 0.98))
	draw_circle(Vector2(44, 52), 6, Color(0.95, 0.95, 0.98))
	draw_circle(Vector2(30, 53), 3, Color(0.1, 0.1, 0.2))
	draw_circle(Vector2(46, 53), 3, Color(0.1, 0.1, 0.2))

	# Highlight shine
	draw_circle(Vector2(30, 36), 4, Color(1, 1, 1, 0.35))

	# Mouth
	draw_line(Vector2(30, 64), Vector2(36, 68), dk, 2.0)
	draw_line(Vector2(36, 68), Vector2(42, 64), dk, 2.0)

func _draw_skeleton() -> void:
	var bone := unit_color
	var dk := bone.darkened(0.2)
	var shadow := Color(0.15, 0.12, 0.18)

	# Subtle shadow behind
	draw_rect(Rect2(26, 8, 20, 82), Color(0.08, 0.06, 0.1, 0.3))

	# Legs (thin bones)
	draw_line(Vector2(30, 60), Vector2(28, 78), bone, 3.0)
	draw_line(Vector2(28, 78), Vector2(26, 88), bone, 3.0)
	draw_rect(Rect2(22, 86, 10, 6), dk)
	draw_line(Vector2(42, 60), Vector2(44, 78), bone, 3.0)
	draw_line(Vector2(44, 78), Vector2(46, 88), bone, 3.0)
	draw_rect(Rect2(40, 86, 10, 6), dk)

	# Pelvis
	draw_rect(Rect2(26, 56, 20, 6), dk)

	# Spine
	draw_line(Vector2(36, 22), Vector2(36, 58), bone, 3.0)

	# Ribs (3 pairs)
	for i in range(3):
		var ry := 30.0 + i * 8.0
		draw_line(Vector2(36, ry), Vector2(24, ry + 2), bone, 2.0)
		draw_line(Vector2(36, ry), Vector2(48, ry + 2), bone, 2.0)

	# Left arm
	draw_line(Vector2(26, 30), Vector2(16, 46), bone, 2.5)
	draw_line(Vector2(16, 46), Vector2(14, 54), bone, 2.5)
	# Right arm (holding sword)
	draw_line(Vector2(46, 30), Vector2(56, 42), bone, 2.5)
	draw_line(Vector2(56, 42), Vector2(58, 48), bone, 2.5)

	# Sword
	draw_line(Vector2(58, 48), Vector2(62, 14), silver, 2.5)
	draw_rect(Rect2(55, 46, 8, 3), brown)

	# Skull
	draw_circle(Vector2(36, 14), 12, bone)
	# Eye sockets
	draw_circle(Vector2(30, 12), 4, shadow)
	draw_circle(Vector2(42, 12), 4, shadow)
	# Eye glow
	draw_circle(Vector2(30, 12), 2, Color(0.6, 0.1, 0.1, 0.8))
	draw_circle(Vector2(42, 12), 2, Color(0.6, 0.1, 0.1, 0.8))
	# Nose
	draw_colored_polygon(PackedVector2Array([
		Vector2(34, 16), Vector2(38, 16), Vector2(36, 19)
	]), shadow)
	# Jaw
	draw_colored_polygon(PackedVector2Array([
		Vector2(26, 20), Vector2(28, 28), Vector2(44, 28), Vector2(46, 20)
	]), dk)
	# Teeth
	for tx in range(3):
		draw_rect(Rect2(30.0 + tx * 4.0, 22, 3, 4), bone)

func _draw_dark_knight() -> void:
	var c := unit_color
	var lt := c.lightened(0.15)
	var dk := c.darkened(0.2)
	var dp := c.darkened(0.45)

	# Large cape
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, 26), Vector2(10, 92), Vector2(54, 92), Vector2(54, 26)
	]), dp)

	# Boots (heavy)
	draw_rect(Rect2(20, 80, 14, 16), dk)
	draw_rect(Rect2(40, 80, 14, 16), dk)
	draw_rect(Rect2(20, 80, 14, 3), lt)
	draw_rect(Rect2(40, 80, 14, 3), lt)

	# Legs (plate armor)
	draw_rect(Rect2(22, 60, 12, 22), c)
	draw_rect(Rect2(40, 60, 12, 22), c)
	# Knee guards
	draw_rect(Rect2(20, 66, 16, 6), lt)
	draw_rect(Rect2(38, 66, 16, 6), lt)

	# Torso (heavy breastplate)
	draw_rect(Rect2(16, 28, 42, 34), c)
	draw_line(Vector2(37, 30), Vector2(37, 60), lt, 2.0)
	# Chest emblem (dark red diamond)
	draw_colored_polygon(PackedVector2Array([
		Vector2(30, 38), Vector2(37, 32), Vector2(44, 38), Vector2(37, 44)
	]), Color(0.5, 0.1, 0.15, 0.8))

	# Belt
	draw_rect(Rect2(14, 58, 46, 4), dk)
	draw_rect(Rect2(33, 57, 8, 6), gold.darkened(0.3))

	# Shoulder spikes
	draw_colored_polygon(PackedVector2Array([
		Vector2(12, 28), Vector2(4, 16), Vector2(20, 28)
	]), dk)
	draw_colored_polygon(PackedVector2Array([
		Vector2(54, 28), Vector2(68, 16), Vector2(62, 28)
	]), dk)

	# Arms
	draw_rect(Rect2(8, 32, 10, 20), c)
	draw_rect(Rect2(56, 32, 10, 20), c)
	# Gauntlets
	draw_rect(Rect2(6, 48, 14, 8), dk)
	draw_rect(Rect2(54, 48, 14, 8), dk)

	# Large sword (right side)
	draw_rect(Rect2(62, 4, 5, 48), Color(0.4, 0.35, 0.45))
	draw_rect(Rect2(63, 6, 3, 44), Color(0.5, 0.45, 0.55))
	draw_rect(Rect2(58, 50, 13, 4), c)
	draw_rect(Rect2(63, 54, 3, 8), brown.darkened(0.3))

	# Helmet (full plate)
	draw_colored_polygon(PackedVector2Array([
		Vector2(22, 26), Vector2(20, 8), Vector2(28, 2),
		Vector2(46, 2), Vector2(52, 8), Vector2(52, 26)
	]), dk)
	# Glowing visor slit
	draw_rect(Rect2(26, 14, 22, 4), Color(0.7, 0.15, 0.2, 0.9))
	# Helmet crest
	draw_colored_polygon(PackedVector2Array([
		Vector2(34, 2), Vector2(37, -6), Vector2(40, 2)
	]), Color(0.5, 0.1, 0.15))

# ─── FALLBACK ────────────────────────────────────────────────

func _draw_fallback() -> void:
	draw_rect(Rect2(0, 0, W, H), unit_color)
