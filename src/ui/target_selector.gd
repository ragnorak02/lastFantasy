class_name TargetSelector
extends Control

var enemies: Array = []
var party_members: Array = []
var targets: Array = [] # Current valid targets
var selected_index: int = 0
var is_active: bool = false
var arrow: Control = null
var current_unit: BattleUnit = null

const ARROW_SIZE: Vector2 = Vector2(24, 20)
const PULSE_SPEED: float = 3.0

func initialize(p_enemies: Array, p_party: Array) -> void:
	enemies = p_enemies
	party_members = p_party
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_arrow()
	Events.show_target_selector.connect(_on_show)
	Events.hide_target_selector.connect(_on_hide)
	visible = false

func _build_arrow() -> void:
	arrow = Control.new()
	arrow.custom_minimum_size = ARROW_SIZE
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow.draw.connect(_draw_arrow)
	add_child(arrow)

func _draw_arrow() -> void:
	var gld := Color(0.94, 0.78, 0.31)
	var cx := ARROW_SIZE.x / 2

	# Glow behind (larger, semi-transparent)
	var glow_pts := PackedVector2Array([
		Vector2(-4, -4),
		Vector2(ARROW_SIZE.x + 4, -4),
		Vector2(cx, ARROW_SIZE.y + 5)
	])
	arrow.draw_colored_polygon(glow_pts, Color(0.94, 0.78, 0.31, 0.2))

	# Main arrow
	var points := PackedVector2Array([
		Vector2(0, 0),
		Vector2(ARROW_SIZE.x, 0),
		Vector2(cx, ARROW_SIZE.y)
	])
	arrow.draw_colored_polygon(points, gld)

	# Inner highlight
	var inner := PackedVector2Array([
		Vector2(cx - 4, 3),
		Vector2(cx + 4, 3),
		Vector2(cx, ARROW_SIZE.y - 5)
	])
	arrow.draw_colored_polygon(inner, gld.lightened(0.3))

func _on_show(side: int, unit: Node) -> void:
	current_unit = unit as BattleUnit
	targets.clear()
	selected_index = 0

	if side == EnumsClass.TargetSide.ENEMY:
		for e in enemies:
			if not e.is_dead:
				targets.append(e)
	elif side == EnumsClass.TargetSide.ALLY:
		for p in party_members:
			if not p.is_dead:
				targets.append(p)

	if targets.is_empty():
		return

	is_active = true
	visible = true
	_update_arrow_position()
	Events.target_changed.emit(targets[selected_index])

func _on_hide() -> void:
	is_active = false
	visible = false
	current_unit = null

func _update_arrow_position() -> void:
	if targets.is_empty() or selected_index >= targets.size():
		return
	var target: BattleUnit = targets[selected_index]
	# Position arrow above the unit's sprite
	arrow.global_position = Vector2(
		target.global_position.x - ARROW_SIZE.x / 2,
		target.global_position.y - 100
	)

func _process(delta: float) -> void:
	if not is_active:
		return
	# Pulse the arrow
	var pulse := (sin(Time.get_ticks_msec() / 1000.0 * PULSE_SPEED) + 1.0) / 2.0
	arrow.modulate = Color(1, 1, 1, 0.6 + pulse * 0.4)

func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		return

	if event.is_action_pressed("ui_left"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index - 1) if selected_index > 0 else targets.size() - 1
		_update_arrow_position()
		Events.target_changed.emit(targets[selected_index])

	elif event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index + 1) % targets.size()
		_update_arrow_position()
		Events.target_changed.emit(targets[selected_index])

	elif event.is_action_pressed("ui_up"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index - 1) if selected_index > 0 else targets.size() - 1
		_update_arrow_position()
		Events.target_changed.emit(targets[selected_index])

	elif event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index + 1) % targets.size()
		_update_arrow_position()
		Events.target_changed.emit(targets[selected_index])

	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if not targets.is_empty():
			Events.target_confirmed.emit(targets[selected_index])
			Events.hide_target_selector.emit()
