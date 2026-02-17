class_name CommandMenu
extends PanelContainer

var party_members: Array = []
var enemies: Array = []
var action_resolver: Node = null
var current_unit: BattleUnit = null
var buttons: Array[Button] = []
var selected_index: int = 0
var is_visible_menu: bool = false
var waiting_for_target: bool = false
var pending_action_type: int = -1

const COMMANDS: Array[Dictionary] = [
	{"label": "Attack", "type": 0, "enabled": true},   # ATTACK
	{"label": "Magic", "type": 2, "enabled": false},    # MAGIC (dimmed)
	{"label": "Skill", "type": 4, "enabled": false},    # SKILL (dimmed)
	{"label": "Defend", "type": 1, "enabled": true}     # DEFEND
]

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.07, 0.14, 0.95)
	style.border_color = Color(0.94, 0.78, 0.31, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	add_theme_stylebox_override("panel", style)

func initialize(p_party: Array, p_enemies: Array, p_resolver: Node) -> void:
	party_members = p_party
	enemies = p_enemies
	action_resolver = p_resolver
	_build_ui()
	Events.show_command_menu.connect(_on_show)
	Events.hide_command_menu.connect(_on_hide)
	Events.target_confirmed.connect(_on_target_confirmed)
	visible = false

func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	add_child(vbox)

	# Title label
	var title := Label.new()
	title.text = "Command"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	vbox.add_child(title)

	for cmd in COMMANDS:
		var btn := Button.new()
		btn.text = cmd["label"]
		btn.custom_minimum_size = Vector2(160, 36)
		btn.disabled = not cmd["enabled"]
		btn.focus_mode = Control.FOCUS_ALL

		# Normal style
		var normal_style := StyleBoxFlat.new()
		normal_style.bg_color = Color(0.12, 0.1, 0.18)
		normal_style.set_corner_radius_all(3)
		btn.add_theme_stylebox_override("normal", normal_style)

		# Hover / focus style
		var hover_style := StyleBoxFlat.new()
		hover_style.bg_color = Color(0.2, 0.18, 0.3)
		hover_style.border_color = Color(0.94, 0.78, 0.31)
		hover_style.set_border_width_all(1)
		hover_style.set_corner_radius_all(3)
		btn.add_theme_stylebox_override("hover", hover_style)
		btn.add_theme_stylebox_override("focus", hover_style)

		# Disabled style
		var disabled_style := StyleBoxFlat.new()
		disabled_style.bg_color = Color(0.08, 0.07, 0.12)
		disabled_style.set_corner_radius_all(3)
		btn.add_theme_stylebox_override("disabled", disabled_style)

		btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
		btn.add_theme_color_override("font_hover_color", Color(0.94, 0.78, 0.31))
		btn.add_theme_color_override("font_focus_color", Color(0.94, 0.78, 0.31))
		btn.add_theme_color_override("font_disabled_color", Color(0.4, 0.38, 0.35))
		btn.add_theme_font_size_override("font_size", 16)

		var cmd_type: int = cmd["type"]
		btn.pressed.connect(_on_command_pressed.bind(cmd_type))
		vbox.add_child(btn)
		buttons.append(btn)

func _on_show(unit: Node) -> void:
	current_unit = unit as BattleUnit
	visible = true
	is_visible_menu = true
	waiting_for_target = false
	selected_index = 0
	if not buttons.is_empty():
		buttons[0].grab_focus()

func _on_hide() -> void:
	visible = false
	is_visible_menu = false
	waiting_for_target = false
	current_unit = null

func _on_command_pressed(action_type: int) -> void:
	if current_unit == null:
		return

	match action_type:
		EnumsClass.ActionType.ATTACK:
			# Need to select target
			pending_action_type = action_type
			waiting_for_target = true
			visible = false
			Events.show_target_selector.emit(EnumsClass.TargetSide.ENEMY, current_unit)

		EnumsClass.ActionType.DEFEND:
			var action: Dictionary = action_resolver.build_defend_action(current_unit)
			Events.command_selected.emit(current_unit, action)

		EnumsClass.ActionType.MAGIC, EnumsClass.ActionType.SKILL:
			# Stub — these are dimmed, shouldn't reach here
			pass

func _on_target_confirmed(target: Node) -> void:
	if current_unit == null or not waiting_for_target:
		return
	waiting_for_target = false

	var action: Dictionary
	match pending_action_type:
		EnumsClass.ActionType.ATTACK:
			action = action_resolver.build_attack_action(current_unit, target as BattleUnit)
		_:
			action = action_resolver.build_attack_action(current_unit, target as BattleUnit)

	Events.command_selected.emit(current_unit, action)

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_menu and not waiting_for_target:
		return

	if waiting_for_target:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			waiting_for_target = false
			Events.hide_target_selector.emit()
			visible = true
			is_visible_menu = true
			if not buttons.is_empty():
				buttons[selected_index].grab_focus()
		return

	if not visible:
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Events.command_cancelled.emit(current_unit)
