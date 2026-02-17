class_name TacticsMenu
extends PanelContainer

var title_label: Label = null
var counter_label: Label = null
var buttons_container: VBoxContainer = null
var execute_button: Button = null
var redo_button: Button = null
var tactic_buttons: Array = [] # Array of Button nodes
var is_active: bool = false
var is_targeting: bool = false
var pending_tactic: String = ""
var selected_index: int = 0
var pulse_time: float = 0.0

var party_members: Array = []
var enemies: Array = []

const TACTICS: Array = [
	{"name": "Haste", "cost": 3, "desc": "+20 Speed", "color": Color(0.9, 0.85, 0.2)},
	{"name": "Power Up", "cost": 4, "desc": "2x Damage", "color": Color(0.9, 0.2, 0.2)},
	{"name": "Shield", "cost": 3, "desc": "50% Dmg Reduction", "color": Color(0.3, 0.5, 1.0)},
]

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.1, 0.94)
	style.border_color = Color(0.94, 0.78, 0.31, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	add_theme_stylebox_override("panel", style)

func initialize(p_party: Array, p_enemies: Array) -> void:
	party_members = p_party
	enemies = p_enemies
	_build_ui()
	Events.show_tactics_menu.connect(_on_show)
	Events.hide_tactics_menu.connect(_on_hide)
	Events.target_confirmed.connect(_on_target_confirmed)
	visible = false

func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	# Title
	title_label = Label.new()
	title_label.text = "Tactics Phase"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 20)
	title_label.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	vbox.add_child(title_label)

	# Counter
	counter_label = Label.new()
	counter_label.text = "3/3 remaining"
	counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter_label.add_theme_font_size_override("font_size", 13)
	counter_label.add_theme_color_override("font_color", Color(0.7, 0.68, 0.6))
	vbox.add_child(counter_label)

	# Separator
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 4)
	vbox.add_child(sep)

	# Tactic buttons
	buttons_container = VBoxContainer.new()
	buttons_container.add_theme_constant_override("separation", 4)
	vbox.add_child(buttons_container)

	for tactic in TACTICS:
		var btn := Button.new()
		btn.text = tactic["name"] + "  [" + str(tactic["cost"]) + " AP/MP]  — " + tactic["desc"]
		btn.custom_minimum_size = Vector2(320, 36)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

		var btn_style := StyleBoxFlat.new()
		btn_style.bg_color = Color(0.1, 0.09, 0.15, 0.8)
		btn_style.border_color = tactic["color"] * Color(1, 1, 1, 0.5)
		btn_style.set_border_width_all(1)
		btn_style.set_corner_radius_all(4)
		btn_style.content_margin_left = 12
		btn_style.content_margin_right = 12
		btn_style.content_margin_top = 4
		btn_style.content_margin_bottom = 4
		btn.add_theme_stylebox_override("normal", btn_style)

		var hover_style := btn_style.duplicate()
		hover_style.bg_color = Color(0.15, 0.13, 0.22, 0.9)
		hover_style.border_color = tactic["color"]
		btn.add_theme_stylebox_override("hover", hover_style)
		btn.add_theme_stylebox_override("focus", hover_style)

		var pressed_style := btn_style.duplicate()
		pressed_style.bg_color = Color(0.2, 0.18, 0.28, 0.9)
		btn.add_theme_stylebox_override("pressed", pressed_style)

		var disabled_style := btn_style.duplicate()
		disabled_style.bg_color = Color(0.06, 0.05, 0.08, 0.5)
		disabled_style.border_color = Color(0.3, 0.28, 0.25, 0.3)
		btn.add_theme_stylebox_override("disabled", disabled_style)

		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_color_override("font_color", Color(0.9, 0.88, 0.8))
		btn.add_theme_color_override("font_disabled_color", Color(0.4, 0.38, 0.35))

		buttons_container.add_child(btn)
		tactic_buttons.append(btn)

	# Separator before action buttons
	var sep2 := HSeparator.new()
	sep2.add_theme_constant_override("separation", 6)
	vbox.add_child(sep2)

	# Execute button (gold, prominent)
	execute_button = Button.new()
	execute_button.text = "Execute!"
	execute_button.custom_minimum_size = Vector2(320, 42)

	var exec_style := StyleBoxFlat.new()
	exec_style.bg_color = Color(0.18, 0.15, 0.06, 0.9)
	exec_style.border_color = Color(0.94, 0.78, 0.31, 1.0)
	exec_style.set_border_width_all(2)
	exec_style.set_corner_radius_all(6)
	exec_style.content_margin_left = 12
	exec_style.content_margin_right = 12
	exec_style.content_margin_top = 6
	exec_style.content_margin_bottom = 6
	execute_button.add_theme_stylebox_override("normal", exec_style)

	var exec_hover := exec_style.duplicate()
	exec_hover.bg_color = Color(0.25, 0.2, 0.08, 0.95)
	execute_button.add_theme_stylebox_override("hover", exec_hover)
	execute_button.add_theme_stylebox_override("focus", exec_hover)

	execute_button.add_theme_font_size_override("font_size", 18)
	execute_button.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	vbox.add_child(execute_button)

	# Redo commands (smaller, subtle)
	redo_button = Button.new()
	redo_button.text = "Redo Commands"
	redo_button.custom_minimum_size = Vector2(320, 30)

	var redo_style := StyleBoxFlat.new()
	redo_style.bg_color = Color(0.08, 0.06, 0.12, 0.6)
	redo_style.border_color = Color(0.5, 0.45, 0.4, 0.4)
	redo_style.set_border_width_all(1)
	redo_style.set_corner_radius_all(4)
	redo_style.content_margin_left = 12
	redo_style.content_margin_right = 12
	redo_style.content_margin_top = 2
	redo_style.content_margin_bottom = 2
	redo_button.add_theme_stylebox_override("normal", redo_style)

	redo_button.add_theme_font_size_override("font_size", 12)
	redo_button.add_theme_color_override("font_color", Color(0.6, 0.55, 0.5))
	vbox.add_child(redo_button)

func _on_show() -> void:
	is_active = true
	is_targeting = false
	pending_tactic = ""
	selected_index = 0
	pulse_time = 0.0
	visible = true
	_update_buttons()
	_update_counter()
	if not tactic_buttons.is_empty():
		tactic_buttons[0].grab_focus()

func _on_hide() -> void:
	is_active = false
	is_targeting = false
	visible = false

func _get_tactics_remaining() -> int:
	# Read from turn_manager via parent tree
	var tm := get_tree().get_first_node_in_group("turn_manager")
	if tm and "tactics_remaining" in tm:
		return tm.tactics_remaining
	return 0

func _update_counter() -> void:
	var remaining := _get_tactics_remaining()
	counter_label.text = str(remaining) + "/" + str(TacticsMenu.MAX_TACTICS) + " remaining"

const MAX_TACTICS: int = 3

func _update_buttons() -> void:
	var remaining := _get_tactics_remaining()
	for i in TACTICS.size():
		var tactic: Dictionary = TACTICS[i]
		var btn: Button = tactic_buttons[i]
		var can_afford := _any_ally_can_afford(tactic["cost"], tactic["name"])
		btn.disabled = remaining <= 0 or not can_afford

func _any_ally_can_afford(cost: int, tactic_name: String) -> bool:
	for member in party_members:
		if member.is_dead:
			continue
		if member.current_mp < cost:
			continue
		# Check if already has this buff
		match tactic_name:
			"Haste":
				if member.speed_bonus > 0:
					continue
			"Power Up":
				if member.is_powered_up:
					continue
			"Shield":
				if member.is_shielded:
					continue
		return true
	return false

func _on_target_confirmed(target: Node) -> void:
	if not is_active or not is_targeting:
		return
	is_targeting = false
	Events.hide_target_selector.emit()
	Events.tactic_applied.emit(pending_tactic, target)
	pending_tactic = ""
	# Refresh UI after applying
	_update_buttons()
	_update_counter()
	# Re-grab focus on first available button
	for btn in tactic_buttons:
		if not btn.disabled:
			btn.grab_focus()
			break

func _pick_tactic(index: int) -> void:
	if index < 0 or index >= TACTICS.size():
		return
	var tactic: Dictionary = TACTICS[index]
	if tactic_buttons[index].disabled:
		return

	pending_tactic = tactic["name"]
	is_targeting = true
	# Show target selector for allies
	Events.show_target_selector.emit(EnumsClass.TargetSide.ALLY, null)

func _process(delta: float) -> void:
	if not is_active:
		return
	# Pulse execute button
	pulse_time += delta
	var alpha := 0.7 + sin(pulse_time * 2.5) * 0.3
	execute_button.modulate = Color(1, 1, 1, alpha)

func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		return

	# If in target selection mode, let target_selector handle nav
	if is_targeting:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			is_targeting = false
			pending_tactic = ""
			Events.hide_target_selector.emit()
		return

	# Navigate tactic buttons with Up/Down
	if event.is_action_pressed("ui_up"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index - 1) if selected_index > 0 else (TACTICS.size() + 1) # +2 for execute/redo
		_focus_selected()

	elif event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index + 1) % (TACTICS.size() + 2)
		_focus_selected()

	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if selected_index < TACTICS.size():
			_pick_tactic(selected_index)
		elif selected_index == TACTICS.size():
			# Execute
			Events.tactics_finished.emit()
		else:
			# Redo
			Events.execute_cancelled.emit()

	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Events.execute_cancelled.emit()

	# Quick execute with ui_text_submit (Space) or gamepad X
	elif event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		Events.tactics_finished.emit()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_X:
		get_viewport().set_input_as_handled()
		Events.tactics_finished.emit()

func _focus_selected() -> void:
	if selected_index < TACTICS.size():
		tactic_buttons[selected_index].grab_focus()
	elif selected_index == TACTICS.size():
		execute_button.grab_focus()
	else:
		redo_button.grab_focus()
