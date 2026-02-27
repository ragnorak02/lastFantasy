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
var pending_ability: AbilityData = null

# Spell submenu state
var spell_panel: PanelContainer = null
var spell_buttons: Array[Button] = []
var spell_list_visible: bool = false
var spell_selected_index: int = 0
var unit_abilities: Array[AbilityData] = []

const COMMANDS: Array[Dictionary] = [
	{"label": "Attack", "type": 0, "enabled": true},   # ATTACK
	{"label": "Magic", "type": 2, "enabled": false},    # MAGIC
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
	_build_spell_panel()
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

func _build_spell_panel() -> void:
	spell_panel = PanelContainer.new()
	spell_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.12, 0.95)
	style.border_color = Color(0.4, 0.55, 0.9, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	spell_panel.add_theme_stylebox_override("panel", style)
	# Position to the right of the command menu
	spell_panel.position = Vector2(180, 0)
	add_child(spell_panel)

func _populate_spell_list(abilities: Array[AbilityData]) -> void:
	unit_abilities = abilities
	# Clear old children
	for child in spell_panel.get_children():
		child.queue_free()
	spell_buttons.clear()

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	spell_panel.add_child(vbox)

	var title := Label.new()
	title.text = "Spells"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.4, 0.55, 0.9))
	vbox.add_child(title)

	for i in abilities.size():
		var ability: AbilityData = abilities[i]
		var btn := Button.new()
		btn.text = "%s  %dMP" % [ability.ability_name, ability.mp_cost]
		btn.custom_minimum_size = Vector2(180, 32)
		btn.focus_mode = Control.FOCUS_ALL
		btn.flat = false

		var can_afford := current_unit != null and current_unit.current_mp >= ability.mp_cost
		btn.disabled = not can_afford

		# Normal style
		var normal_style := StyleBoxFlat.new()
		normal_style.bg_color = Color(0.1, 0.08, 0.16)
		normal_style.set_corner_radius_all(3)
		btn.add_theme_stylebox_override("normal", normal_style)

		# Hover / focus style
		var hover_style := StyleBoxFlat.new()
		hover_style.bg_color = Color(0.15, 0.14, 0.28)
		hover_style.border_color = Color(0.4, 0.55, 0.9)
		hover_style.set_border_width_all(1)
		hover_style.set_corner_radius_all(3)
		btn.add_theme_stylebox_override("hover", hover_style)
		btn.add_theme_stylebox_override("focus", hover_style)

		# Disabled style
		var disabled_style := StyleBoxFlat.new()
		disabled_style.bg_color = Color(0.06, 0.05, 0.1)
		disabled_style.set_corner_radius_all(3)
		btn.add_theme_stylebox_override("disabled", disabled_style)

		btn.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95))
		btn.add_theme_color_override("font_hover_color", Color(0.4, 0.55, 0.9))
		btn.add_theme_color_override("font_focus_color", Color(0.4, 0.55, 0.9))
		btn.add_theme_color_override("font_disabled_color", Color(0.35, 0.33, 0.4))
		btn.add_theme_font_size_override("font_size", 14)

		btn.pressed.connect(_on_spell_pressed.bind(i))
		vbox.add_child(btn)
		spell_buttons.append(btn)

func _on_show(unit: Node) -> void:
	current_unit = unit as BattleUnit
	visible = true
	is_visible_menu = true
	waiting_for_target = false
	spell_list_visible = false
	spell_panel.visible = false
	selected_index = 0
	pending_ability = null

	# Dynamically enable/disable Magic based on unit
	_update_magic_button()

	if not buttons.is_empty():
		buttons[0].grab_focus()

func _update_magic_button() -> void:
	# Magic is button index 1
	if buttons.size() < 2:
		return
	var magic_btn := buttons[1]
	var has_magic := false
	if current_unit is PartyMember:
		var pm: PartyMember = current_unit as PartyMember
		has_magic = pm.is_magic_user and pm.abilities.size() > 0
	magic_btn.disabled = not has_magic

func _on_hide() -> void:
	visible = false
	is_visible_menu = false
	waiting_for_target = false
	spell_list_visible = false
	spell_panel.visible = false
	current_unit = null
	pending_ability = null

func _on_command_pressed(action_type: int) -> void:
	if current_unit == null:
		return

	match action_type:
		EnumsClass.ActionType.ATTACK:
			pending_action_type = action_type
			pending_ability = null
			waiting_for_target = true
			visible = false
			Events.show_target_selector.emit(EnumsClass.TargetSide.ENEMY, current_unit)

		EnumsClass.ActionType.DEFEND:
			var action: Dictionary = action_resolver.build_defend_action(current_unit)
			Events.command_selected.emit(current_unit, action)

		EnumsClass.ActionType.MAGIC:
			_show_spell_list()

		EnumsClass.ActionType.SKILL:
			pass

func _show_spell_list() -> void:
	if current_unit is PartyMember:
		var pm: PartyMember = current_unit as PartyMember
		_populate_spell_list(pm.abilities)
		spell_panel.visible = true
		spell_list_visible = true
		spell_selected_index = 0
		# Focus the first enabled spell
		for i in spell_buttons.size():
			if not spell_buttons[i].disabled:
				spell_selected_index = i
				spell_buttons[i].grab_focus()
				break

func _hide_spell_list() -> void:
	spell_panel.visible = false
	spell_list_visible = false
	# Return focus to Magic button
	if buttons.size() > 1:
		buttons[1].grab_focus()

func _on_spell_pressed(index: int) -> void:
	if index < 0 or index >= unit_abilities.size():
		return
	var ability: AbilityData = unit_abilities[index]
	if current_unit == null or current_unit.current_mp < ability.mp_cost:
		return

	pending_ability = ability
	pending_action_type = EnumsClass.ActionType.MAGIC
	spell_panel.visible = false
	spell_list_visible = false

	# Handle target type
	if ability.target_type == EnumsClass.TargetSide.SELF:
		# Self-target: auto-confirm with caster
		var action: Dictionary = action_resolver.build_magic_action(current_unit, current_unit, ability)
		Events.command_selected.emit(current_unit, action)
	elif ability.target_type == EnumsClass.TargetSide.ALLY:
		waiting_for_target = true
		visible = false
		Events.show_target_selector.emit(EnumsClass.TargetSide.ALLY, current_unit)
	else:
		# ENEMY target
		waiting_for_target = true
		visible = false
		Events.show_target_selector.emit(EnumsClass.TargetSide.ENEMY, current_unit)

func _on_target_confirmed(target: Node) -> void:
	if current_unit == null or not waiting_for_target:
		return
	waiting_for_target = false

	var action: Dictionary
	match pending_action_type:
		EnumsClass.ActionType.ATTACK:
			action = action_resolver.build_attack_action(current_unit, target as BattleUnit)
		EnumsClass.ActionType.MAGIC:
			action = action_resolver.build_magic_action(current_unit, target as BattleUnit, pending_ability)
		_:
			action = action_resolver.build_attack_action(current_unit, target as BattleUnit)

	pending_ability = null
	Events.command_selected.emit(current_unit, action)

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_menu and not waiting_for_target and not spell_list_visible:
		return

	# Handle target selection cancel
	if waiting_for_target:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			waiting_for_target = false
			Events.hide_target_selector.emit()
			# If we came from a spell, go back to spell list
			if pending_ability != null:
				pending_ability = null
				visible = true
				is_visible_menu = true
				_show_spell_list()
			else:
				visible = true
				is_visible_menu = true
				if not buttons.is_empty():
					buttons[selected_index].grab_focus()
		return

	# Handle spell list input
	if spell_list_visible:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_hide_spell_list()
		return

	if not visible:
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Events.command_cancelled.emit(current_unit)
