class_name QueueBox
extends PanelContainer

# Top-right queue display showing turn order as colored portrait squares.
# Enemy actions appear as soon as they decide. Party slots fill in as player picks.
# Current executing actor gets a red highlight border.

var entries_container: VBoxContainer = null
var round_label: Label = null
var entry_nodes: Array = [] # Array of Control nodes representing each slot
var current_highlight_index: int = -1
var current_round: int = 0

const PORTRAIT_SIZE: float = 48.0
const PORTRAIT_GAP: int = 3
const HIGHLIGHT_COLOR: Color = Color(0.9, 0.15, 0.15, 1.0)
const PARTY_BORDER_COLOR: Color = Color(0.3, 0.7, 1.0, 0.7)
const ENEMY_BORDER_COLOR: Color = Color(1.0, 0.35, 0.35, 0.7)
const PENDING_COLOR: Color = Color(0.2, 0.18, 0.25, 0.6)

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.04, 0.09, 0.92)
	style.border_color = Color(0.94, 0.78, 0.31, 0.6)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 8
	add_theme_stylebox_override("panel", style)

func initialize() -> void:
	_build_ui()
	Events.queue_updated.connect(_on_queue_updated)
	Events.queue_highlight.connect(_on_queue_highlight)
	Events.battle_ended.connect(_on_battle_ended)

func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	add_child(vbox)

	# Round label at top
	round_label = Label.new()
	round_label.text = "R 1"
	round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	round_label.add_theme_font_size_override("font_size", 13)
	round_label.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	vbox.add_child(round_label)

	# Separator
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 2)
	sep.add_theme_stylebox_override("separator", StyleBoxLine.new())
	vbox.add_child(sep)

	# Container for portrait entries
	entries_container = VBoxContainer.new()
	entries_container.add_theme_constant_override("separation", PORTRAIT_GAP)
	vbox.add_child(entries_container)

func _on_queue_updated(sorted_actions: Array, exec_index: int, rnd: int) -> void:
	current_round = rnd
	current_highlight_index = exec_index
	round_label.text = "R " + str(rnd)
	_rebuild_entries(sorted_actions, exec_index)

func _on_queue_highlight(unit: Node) -> void:
	# Highlight the entry for this unit
	for i in entry_nodes.size():
		var entry: Dictionary = entry_nodes[i]
		if entry["unit"] == unit:
			_set_entry_highlight(entry, true)
		else:
			_set_entry_highlight(entry, false)

func _on_battle_ended(_result: int) -> void:
	# Clear highlight
	for entry in entry_nodes:
		_set_entry_highlight(entry, false)

func _rebuild_entries(sorted_actions: Array, exec_index: int) -> void:
	# Clear old entries
	for child in entries_container.get_children():
		child.queue_free()
	entry_nodes.clear()

	for i in sorted_actions.size():
		var action: Dictionary = sorted_actions[i]
		var user: BattleUnit = action["user"]
		var entry := _create_entry(user, action, i == exec_index)
		entries_container.add_child(entry["container"])
		entry_nodes.append(entry)

func _create_entry(unit: BattleUnit, action: Dictionary, is_current: bool) -> Dictionary:
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)

	# Portrait (colored square matching unit color)
	var portrait_wrapper := Control.new()
	portrait_wrapper.custom_minimum_size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)

	var portrait := ColorRect.new()
	portrait.custom_minimum_size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)
	portrait.size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)

	if unit.is_dead:
		portrait.color = Color(0.2, 0.18, 0.16, 0.4)
	elif unit.sprite_rect:
		portrait.color = unit.sprite_rect.color
	else:
		portrait.color = PENDING_COLOR

	portrait_wrapper.add_child(portrait)

	# Border around portrait
	var border := ReferenceRect.new()
	border.custom_minimum_size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)
	border.size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)
	border.editor_only = false
	border.border_width = 2.0

	if is_current:
		border.border_color = HIGHLIGHT_COLOR
	elif unit.unit_side == EnumsClass.UnitSide.PARTY:
		border.border_color = PARTY_BORDER_COLOR
	else:
		border.border_color = ENEMY_BORDER_COLOR

	portrait_wrapper.add_child(border)

	# Dim dead units
	if unit.is_dead:
		portrait_wrapper.modulate = Color(0.4, 0.4, 0.4, 0.5)

	hbox.add_child(portrait_wrapper)

	# Name + action label stacked
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 0)

	var name_lbl := Label.new()
	name_lbl.text = unit.get_display_name()
	name_lbl.add_theme_font_size_override("font_size", 11)
	if unit.unit_side == EnumsClass.UnitSide.PARTY:
		name_lbl.add_theme_color_override("font_color", Color(0.5, 0.82, 1.0))
	else:
		name_lbl.add_theme_color_override("font_color", Color(1.0, 0.5, 0.5))
	info.add_child(name_lbl)

	var action_lbl := Label.new()
	action_lbl.text = _get_action_label(action)
	action_lbl.add_theme_font_size_override("font_size", 9)
	action_lbl.add_theme_color_override("font_color", Color(0.6, 0.58, 0.5))
	info.add_child(action_lbl)

	hbox.add_child(info)

	# Buff indicator dots
	var dots_container := HBoxContainer.new()
	dots_container.add_theme_constant_override("separation", 2)
	info.add_child(dots_container)
	_add_buff_dots(dots_container, unit)

	return {
		"container": hbox,
		"portrait": portrait,
		"border": border,
		"unit": unit,
		"name_label": name_lbl,
	}

func _get_action_label(action: Dictionary) -> String:
	var action_type: int = action["type"]
	match action_type:
		EnumsClass.ActionType.ATTACK:
			return "Attack"
		EnumsClass.ActionType.DEFEND:
			return "Defend"
		EnumsClass.ActionType.MAGIC:
			if action.has("ability") and action["ability"] != null:
				return action["ability"].ability_name
			return "Magic"
		EnumsClass.ActionType.SKILL:
			if action.has("ability") and action["ability"] != null:
				return action["ability"].ability_name
			return "Skill"
		EnumsClass.ActionType.ITEM:
			return "Item"
	return "?"

func _add_buff_dots(container: HBoxContainer, unit: BattleUnit) -> void:
	if unit.is_powered_up:
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(8, 8)
		dot.size = Vector2(8, 8)
		dot.color = Color(0.9, 0.2, 0.2)
		container.add_child(dot)
	if unit.is_shielded:
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(8, 8)
		dot.size = Vector2(8, 8)
		dot.color = Color(0.3, 0.5, 1.0)
		container.add_child(dot)
	if unit.speed_bonus > 0:
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(8, 8)
		dot.size = Vector2(8, 8)
		dot.color = Color(0.9, 0.85, 0.2)
		container.add_child(dot)

func _set_entry_highlight(entry: Dictionary, highlighted: bool) -> void:
	var border: ReferenceRect = entry["border"]
	if highlighted:
		border.border_color = HIGHLIGHT_COLOR
		border.border_width = 3.0
	else:
		var unit: BattleUnit = entry["unit"]
		if unit.unit_side == EnumsClass.UnitSide.PARTY:
			border.border_color = PARTY_BORDER_COLOR
		else:
			border.border_color = ENEMY_BORDER_COLOR
		border.border_width = 2.0
