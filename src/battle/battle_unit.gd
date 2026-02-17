class_name BattleUnit
extends Node2D

var unit_name: String = ""
var current_hp: int = 0
var max_hp: int = 0
var current_mp: int = 0
var max_mp: int = 0
var atk: int = 0
var def_stat: int = 0
var matk: int = 0
var mdef: int = 0
var agi: int = 0
var unit_side: int = EnumsClass.UnitSide.PARTY
var is_defending: bool = false
var is_dead: bool = false
var home_position: Vector2 = Vector2.ZERO
var is_magic_user: bool = false # true = blue MP bar, false = red AP bar

# Tactics buffs (cleared each round)
var is_powered_up: bool = false
var is_shielded: bool = false
var speed_bonus: int = 0

var sprite_rect: ColorRect = null
var name_label: Label = null

# Overhead bars
var hp_bar_fill: ColorRect = null
var hp_bar_bg: ColorRect = null
var resource_bar_fill: ColorRect = null
var resource_bar_bg: ColorRect = null
var hp_label: Label = null
var resource_label: Label = null

const STEP_DISTANCE: float = 80.0
const STEP_DURATION: float = 0.25
const BAR_WIDTH: float = 76.0
const HP_BAR_HEIGHT: float = 8.0
const RES_BAR_HEIGHT: float = 6.0

func setup_visuals(unit_color: Color, display_name: String) -> void:
	# === Character sprite (colored rect placeholder) ===
	sprite_rect = ColorRect.new()
	sprite_rect.custom_minimum_size = Vector2(72, 96)
	sprite_rect.size = Vector2(72, 96)
	sprite_rect.color = unit_color
	sprite_rect.position = Vector2(-36, -96)
	add_child(sprite_rect)

	# Border outline
	var border := ReferenceRect.new()
	border.custom_minimum_size = Vector2(72, 96)
	border.size = Vector2(72, 96)
	border.position = Vector2(-36, -96)
	border.border_color = Color(0.94, 0.78, 0.31, 0.5)
	border.border_width = 2.0
	border.editor_only = false
	add_child(border)

	# === Name label above bars ===
	name_label = Label.new()
	name_label.text = display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(-BAR_WIDTH / 2, -140)
	name_label.custom_minimum_size = Vector2(BAR_WIDTH, 16)
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	add_child(name_label)

	# === HP bar (green) ===
	hp_bar_bg = ColorRect.new()
	hp_bar_bg.custom_minimum_size = Vector2(BAR_WIDTH, HP_BAR_HEIGHT)
	hp_bar_bg.size = Vector2(BAR_WIDTH, HP_BAR_HEIGHT)
	hp_bar_bg.color = Color(0.12, 0.1, 0.16)
	hp_bar_bg.position = Vector2(-BAR_WIDTH / 2, -124)
	add_child(hp_bar_bg)

	hp_bar_fill = ColorRect.new()
	hp_bar_fill.custom_minimum_size = Vector2(BAR_WIDTH, HP_BAR_HEIGHT)
	hp_bar_fill.size = Vector2(BAR_WIDTH, HP_BAR_HEIGHT)
	hp_bar_fill.color = Color(0.2, 0.72, 0.2)
	add_child(hp_bar_fill)
	hp_bar_fill.position = hp_bar_bg.position

	# HP border
	var hp_border := ReferenceRect.new()
	hp_border.custom_minimum_size = Vector2(BAR_WIDTH, HP_BAR_HEIGHT)
	hp_border.size = Vector2(BAR_WIDTH, HP_BAR_HEIGHT)
	hp_border.position = hp_bar_bg.position
	hp_border.border_color = Color(0.3, 0.28, 0.24, 0.6)
	hp_border.border_width = 1.0
	hp_border.editor_only = false
	add_child(hp_border)

	# === Resource bar (MP blue or AP red) — only for party members with max_mp > 0 ===
	if max_mp > 0:
		var res_color: Color
		var res_label_prefix: String
		if is_magic_user:
			res_color = Color(0.25, 0.45, 0.9) # Blue for MP
			res_label_prefix = "MP"
		else:
			res_color = Color(0.85, 0.2, 0.2) # Red for AP/skills
			res_label_prefix = "AP"

		resource_bar_bg = ColorRect.new()
		resource_bar_bg.custom_minimum_size = Vector2(BAR_WIDTH, RES_BAR_HEIGHT)
		resource_bar_bg.size = Vector2(BAR_WIDTH, RES_BAR_HEIGHT)
		resource_bar_bg.color = Color(0.12, 0.1, 0.16)
		resource_bar_bg.position = Vector2(-BAR_WIDTH / 2, -114)
		add_child(resource_bar_bg)

		resource_bar_fill = ColorRect.new()
		resource_bar_fill.custom_minimum_size = Vector2(BAR_WIDTH, RES_BAR_HEIGHT)
		resource_bar_fill.size = Vector2(BAR_WIDTH, RES_BAR_HEIGHT)
		resource_bar_fill.color = res_color
		resource_bar_fill.position = resource_bar_bg.position
		add_child(resource_bar_fill)

		# Resource border
		var res_border := ReferenceRect.new()
		res_border.custom_minimum_size = Vector2(BAR_WIDTH, RES_BAR_HEIGHT)
		res_border.size = Vector2(BAR_WIDTH, RES_BAR_HEIGHT)
		res_border.position = resource_bar_bg.position
		res_border.border_color = Color(0.3, 0.28, 0.24, 0.6)
		res_border.border_width = 1.0
		res_border.editor_only = false
		add_child(res_border)

	# Connect to update events
	Events.unit_hp_changed.connect(_on_hp_changed)
	Events.unit_mp_changed.connect(_on_mp_changed)

func _on_hp_changed(unit: Node, new_hp: int, p_max_hp: int) -> void:
	if unit != self or hp_bar_fill == null:
		return
	var ratio := float(new_hp) / float(p_max_hp) if p_max_hp > 0 else 0.0
	hp_bar_fill.size.x = BAR_WIDTH * ratio
	hp_bar_fill.custom_minimum_size.x = BAR_WIDTH * ratio
	# Color shifts
	if ratio < 0.25:
		hp_bar_fill.color = Color(0.85, 0.15, 0.15)
	elif ratio < 0.5:
		hp_bar_fill.color = Color(0.85, 0.6, 0.1)
	else:
		hp_bar_fill.color = Color(0.2, 0.72, 0.2)

func _on_mp_changed(unit: Node, new_mp: int, p_max_mp: int) -> void:
	if unit != self or resource_bar_fill == null:
		return
	var ratio := float(new_mp) / float(p_max_mp) if p_max_mp > 0 else 0.0
	resource_bar_fill.size.x = BAR_WIDTH * ratio
	resource_bar_fill.custom_minimum_size.x = BAR_WIDTH * ratio

func apply_power_up() -> void:
	is_powered_up = true
	if sprite_rect:
		sprite_rect.modulate = Color(1.4, 0.7, 0.7, 1.0)

func apply_shield() -> void:
	is_shielded = true
	if sprite_rect:
		sprite_rect.modulate = Color(0.7, 0.8, 1.4, 1.0)

func apply_haste(bonus: int) -> void:
	speed_bonus = bonus

func clear_buffs() -> void:
	is_powered_up = false
	is_shielded = false
	speed_bonus = 0
	if sprite_rect and not is_dead:
		sprite_rect.modulate = Color(1, 1, 1, 1)

func take_damage(amount: int) -> int:
	var actual: int = amount
	if is_shielded:
		actual = max(1, actual / 2)
	if is_defending:
		actual = max(1, actual / 2)
	current_hp = max(0, current_hp - actual)
	Events.unit_hp_changed.emit(self, current_hp, max_hp)
	if current_hp <= 0:
		_die()
	return actual

func heal(amount: int) -> int:
	var actual: int = int(min(amount, max_hp - current_hp))
	current_hp += actual
	Events.unit_hp_changed.emit(self, current_hp, max_hp)
	return actual

func use_mp(amount: int) -> bool:
	if current_mp < amount:
		return false
	current_mp -= amount
	Events.unit_mp_changed.emit(self, current_mp, max_mp)
	return true

func set_defending(value: bool) -> void:
	is_defending = value
	if value:
		Events.unit_defending.emit(self)

func _die() -> void:
	is_dead = true
	if sprite_rect:
		sprite_rect.modulate = Color(0.3, 0.3, 0.3, 0.5)
	if hp_bar_fill:
		hp_bar_fill.modulate = Color(0.5, 0.5, 0.5, 0.5)
	if resource_bar_fill:
		resource_bar_fill.modulate = Color(0.5, 0.5, 0.5, 0.5)
	Events.unit_died.emit(self)

func step_forward() -> void:
	home_position = position
	var direction := -1.0 if unit_side == EnumsClass.UnitSide.PARTY else 1.0
	var target_pos := position + Vector2(STEP_DISTANCE * direction, 0)
	Events.step_forward_started.emit(self)
	var tween := create_tween()
	tween.tween_property(self, "position", target_pos, STEP_DURATION)
	await tween.finished
	Events.step_forward_finished.emit(self)

func step_back() -> void:
	Events.step_back_started.emit(self)
	var tween := create_tween()
	tween.tween_property(self, "position", home_position, STEP_DURATION)
	await tween.finished
	Events.step_back_finished.emit(self)

func get_display_name() -> String:
	return unit_name
