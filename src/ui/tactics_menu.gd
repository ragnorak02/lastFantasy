class_name TacticsMenu
extends PanelContainer

var mp_bar_fill: ColorRect = null
var mp_label: Label = null
var ap_bar_fill: ColorRect = null
var ap_label: Label = null
var main_buttons: VBoxContainer = null
var sub_menu_container: VBoxContainer = null
var execute_button: Button = null
var magic_button: Button = null
var abilities_button: Button = null
var redo_button: Button = null

var is_active: bool = false
var is_targeting: bool = false
var pending_tactic: String = ""
var selected_index: int = 0
var pulse_time: float = 0.0
var current_view: String = "main" # "main", "magic", "abilities"

var party_members: Array = []
var enemies: Array = []

const BAR_WIDTH: float = 220.0
const BAR_HEIGHT: float = 10.0

# Magic tactics (cost from tactical MP pool)
const MAGIC_TACTICS: Array = [
	{"name": "Haste", "cost": 5, "pool": "mp", "desc": "+20 Speed"},
]

# Ability tactics (cost from tactical AP pool)
const ABILITY_TACTICS: Array = [
	{"name": "Power Up", "cost": 5, "pool": "ap", "desc": "2x Damage"},
	{"name": "Shield", "cost": 4, "pool": "ap", "desc": "50% Dmg Reduction"},
]

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.1, 0.94)
	style.border_color = Color(0.94, 0.78, 0.31, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	add_theme_stylebox_override("panel", style)

func initialize(p_party: Array, p_enemies: Array) -> void:
	party_members = p_party
	enemies = p_enemies
	_build_ui()
	Events.show_tactics_menu.connect(_on_show)
	Events.hide_tactics_menu.connect(_on_hide)
	Events.target_confirmed.connect(_on_target_confirmed)
	Events.tactical_resources_changed.connect(_on_resources_changed)
	visible = false

func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	# === Resource bars ===
	var bars_container := VBoxContainer.new()
	bars_container.add_theme_constant_override("separation", 4)
	vbox.add_child(bars_container)

	# MP bar row
	var mp_row := HBoxContainer.new()
	mp_row.add_theme_constant_override("separation", 8)
	bars_container.add_child(mp_row)

	var mp_prefix := Label.new()
	mp_prefix.text = "MP"
	mp_prefix.custom_minimum_size = Vector2(24, 0)
	mp_prefix.add_theme_font_size_override("font_size", 12)
	mp_prefix.add_theme_color_override("font_color", Color(0.4, 0.6, 1.0))
	mp_row.add_child(mp_prefix)

	var mp_bar_bg := _make_bar_bg()
	mp_row.add_child(mp_bar_bg)
	mp_bar_fill = _make_bar_fill(Color(0.3, 0.5, 1.0))
	mp_bar_bg.add_child(mp_bar_fill)

	mp_label = Label.new()
	mp_label.text = "15/15"
	mp_label.custom_minimum_size = Vector2(48, 0)
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mp_label.add_theme_font_size_override("font_size", 12)
	mp_label.add_theme_color_override("font_color", Color(0.7, 0.8, 1.0))
	mp_row.add_child(mp_label)

	# AP bar row
	var ap_row := HBoxContainer.new()
	ap_row.add_theme_constant_override("separation", 8)
	bars_container.add_child(ap_row)

	var ap_prefix := Label.new()
	ap_prefix.text = "AP"
	ap_prefix.custom_minimum_size = Vector2(24, 0)
	ap_prefix.add_theme_font_size_override("font_size", 12)
	ap_prefix.add_theme_color_override("font_color", Color(1.0, 0.5, 0.3))
	ap_row.add_child(ap_prefix)

	var ap_bar_bg := _make_bar_bg()
	ap_row.add_child(ap_bar_bg)
	ap_bar_fill = _make_bar_fill(Color(0.9, 0.4, 0.2))
	ap_bar_bg.add_child(ap_bar_fill)

	ap_label = Label.new()
	ap_label.text = "10/10"
	ap_label.custom_minimum_size = Vector2(48, 0)
	ap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ap_label.add_theme_font_size_override("font_size", 12)
	ap_label.add_theme_color_override("font_color", Color(1.0, 0.7, 0.5))
	ap_row.add_child(ap_label)

	# Separator
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 4)
	vbox.add_child(sep)

	# === Main buttons container ===
	main_buttons = VBoxContainer.new()
	main_buttons.add_theme_constant_override("separation", 4)
	vbox.add_child(main_buttons)

	# Execute button (gold, prominent)
	execute_button = _make_execute_button()
	main_buttons.add_child(execute_button)

	# Magic button
	magic_button = _make_category_button("Magic", Color(0.4, 0.6, 1.0))
	main_buttons.add_child(magic_button)

	# Abilities button
	abilities_button = _make_category_button("Abilities", Color(1.0, 0.5, 0.3))
	main_buttons.add_child(abilities_button)

	# Redo Commands (subtle)
	redo_button = _make_redo_button()
	main_buttons.add_child(redo_button)

	# === Sub-menu container (hidden by default, replaces main buttons) ===
	sub_menu_container = VBoxContainer.new()
	sub_menu_container.add_theme_constant_override("separation", 4)
	sub_menu_container.visible = false
	vbox.add_child(sub_menu_container)

func _make_bar_bg() -> Control:
	var bg := ColorRect.new()
	bg.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	bg.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	bg.color = Color(0.12, 0.1, 0.16)
	return bg

func _make_bar_fill(fill_color: Color) -> ColorRect:
	var fill := ColorRect.new()
	fill.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	fill.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	fill.color = fill_color
	return fill

func _make_execute_button() -> Button:
	var btn := Button.new()
	btn.text = "Execute!"
	btn.custom_minimum_size = Vector2(280, 40)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.15, 0.06, 0.9)
	style.border_color = Color(0.94, 0.78, 0.31, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	btn.add_theme_stylebox_override("normal", style)

	var hover := style.duplicate()
	hover.bg_color = Color(0.25, 0.2, 0.08, 0.95)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)

	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	return btn

func _make_category_button(text: String, accent: Color) -> Button:
	var btn := Button.new()
	btn.text = text + "  \u25B8"
	btn.custom_minimum_size = Vector2(280, 36)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.09, 0.15, 0.8)
	style.border_color = accent * Color(1, 1, 1, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	btn.add_theme_stylebox_override("normal", style)

	var hover := style.duplicate()
	hover.bg_color = Color(0.15, 0.13, 0.22, 0.9)
	hover.border_color = accent
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)

	var disabled_style := style.duplicate()
	disabled_style.bg_color = Color(0.06, 0.05, 0.08, 0.5)
	disabled_style.border_color = Color(0.3, 0.28, 0.25, 0.3)
	btn.add_theme_stylebox_override("disabled", disabled_style)

	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color(0.9, 0.88, 0.8))
	btn.add_theme_color_override("font_disabled_color", Color(0.4, 0.38, 0.35))
	return btn

func _make_redo_button() -> Button:
	var btn := Button.new()
	btn.text = "Redo Commands"
	btn.custom_minimum_size = Vector2(280, 28)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.12, 0.6)
	style.border_color = Color(0.5, 0.45, 0.4, 0.4)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	btn.add_theme_stylebox_override("normal", style)

	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color(0.6, 0.55, 0.5))
	return btn

func _make_tactic_button(tactic: Dictionary) -> Button:
	var pool_label := "MP" if tactic["pool"] == "mp" else "AP"
	var btn := Button.new()
	btn.text = tactic["name"] + "  [" + str(tactic["cost"]) + " " + pool_label + "]  \u2014 " + tactic["desc"]
	btn.custom_minimum_size = Vector2(280, 34)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

	var accent := Color(0.4, 0.6, 1.0) if tactic["pool"] == "mp" else Color(1.0, 0.5, 0.3)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.09, 0.15, 0.8)
	style.border_color = accent * Color(1, 1, 1, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	btn.add_theme_stylebox_override("normal", style)

	var hover := style.duplicate()
	hover.bg_color = Color(0.15, 0.13, 0.22, 0.9)
	hover.border_color = accent
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)

	var disabled_style := style.duplicate()
	disabled_style.bg_color = Color(0.06, 0.05, 0.08, 0.5)
	disabled_style.border_color = Color(0.3, 0.28, 0.25, 0.3)
	btn.add_theme_stylebox_override("disabled", disabled_style)

	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", Color(0.9, 0.88, 0.8))
	btn.add_theme_color_override("font_disabled_color", Color(0.4, 0.38, 0.35))
	return btn

func _make_back_button() -> Button:
	var btn := Button.new()
	btn.text = "\u2190 Back"
	btn.custom_minimum_size = Vector2(280, 30)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.07, 0.12, 0.7)
	style.border_color = Color(0.5, 0.45, 0.4, 0.4)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	btn.add_theme_stylebox_override("normal", style)

	var hover := style.duplicate()
	hover.bg_color = Color(0.12, 0.1, 0.18, 0.8)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)

	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color(0.7, 0.65, 0.6))
	return btn

func _show_main_view() -> void:
	current_view = "main"
	main_buttons.visible = true
	sub_menu_container.visible = false
	# Clear sub-menu children
	for child in sub_menu_container.get_children():
		child.queue_free()
	selected_index = 0
	_update_main_buttons()
	execute_button.grab_focus()

func _show_magic_submenu() -> void:
	current_view = "magic"
	main_buttons.visible = false
	sub_menu_container.visible = true
	# Clear and rebuild
	for child in sub_menu_container.get_children():
		child.queue_free()

	for tactic in MAGIC_TACTICS:
		var btn := _make_tactic_button(tactic)
		btn.disabled = not _can_afford_tactic(tactic)
		sub_menu_container.add_child(btn)

	var back_btn := _make_back_button()
	sub_menu_container.add_child(back_btn)

	selected_index = 0
	_focus_submenu(0)

func _show_abilities_submenu() -> void:
	current_view = "abilities"
	main_buttons.visible = false
	sub_menu_container.visible = true
	# Clear and rebuild
	for child in sub_menu_container.get_children():
		child.queue_free()

	for tactic in ABILITY_TACTICS:
		var btn := _make_tactic_button(tactic)
		btn.disabled = not _can_afford_tactic(tactic)
		sub_menu_container.add_child(btn)

	var back_btn := _make_back_button()
	sub_menu_container.add_child(back_btn)

	selected_index = 0
	_focus_submenu(0)

func _can_afford_tactic(tactic: Dictionary) -> bool:
	var cost: int = tactic["cost"]
	var pool: String = tactic["pool"]
	# Check pool has enough
	if pool == "mp" and GameManager.tactical_mp < cost:
		return false
	if pool == "ap" and GameManager.tactical_ap < cost:
		return false
	# Check at least one ally doesn't already have this buff
	var has_valid_target := false
	for member in party_members:
		if member.is_dead:
			continue
		match tactic["name"]:
			"Haste":
				if member.speed_bonus <= 0:
					has_valid_target = true
			"Power Up":
				if not member.is_powered_up:
					has_valid_target = true
			"Shield":
				if not member.is_shielded:
					has_valid_target = true
	return has_valid_target

func _update_main_buttons() -> void:
	# Magic disabled if can't afford any magic tactic
	var any_magic := false
	for tactic in MAGIC_TACTICS:
		if _can_afford_tactic(tactic):
			any_magic = true
			break
	magic_button.disabled = not any_magic

	# Abilities disabled if can't afford any ability tactic
	var any_ability := false
	for tactic in ABILITY_TACTICS:
		if _can_afford_tactic(tactic):
			any_ability = true
			break
	abilities_button.disabled = not any_ability

func _update_resource_bars() -> void:
	var mp := GameManager.tactical_mp
	var max_mp := GameManager.max_tactical_mp
	var ap := GameManager.tactical_ap
	var max_ap := GameManager.max_tactical_ap

	var mp_ratio := float(mp) / float(max_mp) if max_mp > 0 else 0.0
	mp_bar_fill.size.x = BAR_WIDTH * mp_ratio
	mp_bar_fill.custom_minimum_size.x = BAR_WIDTH * mp_ratio
	mp_label.text = str(mp) + "/" + str(max_mp)

	var ap_ratio := float(ap) / float(max_ap) if max_ap > 0 else 0.0
	ap_bar_fill.size.x = BAR_WIDTH * ap_ratio
	ap_bar_fill.custom_minimum_size.x = BAR_WIDTH * ap_ratio
	ap_label.text = str(ap) + "/" + str(max_ap)

func _focus_submenu(idx: int) -> void:
	var children := sub_menu_container.get_children()
	if idx >= 0 and idx < children.size():
		children[idx].grab_focus()

func _get_submenu_count() -> int:
	return sub_menu_container.get_child_count()

func _on_show() -> void:
	is_active = true
	is_targeting = false
	pending_tactic = ""
	pulse_time = 0.0
	visible = true
	_update_resource_bars()
	_show_main_view()

func _on_hide() -> void:
	is_active = false
	is_targeting = false
	visible = false

func _on_resources_changed(_mp: int, _max_mp: int, _ap: int, _max_ap: int) -> void:
	if visible:
		_update_resource_bars()

func _on_target_confirmed(target: Node) -> void:
	if not is_active or not is_targeting:
		return
	is_targeting = false
	Events.hide_target_selector.emit()
	Events.tactic_applied.emit(pending_tactic, target)
	pending_tactic = ""
	# Refresh UI after applying
	_update_resource_bars()
	if current_view == "main":
		_update_main_buttons()
		execute_button.grab_focus()
	elif current_view == "magic":
		_show_magic_submenu()
	elif current_view == "abilities":
		_show_abilities_submenu()

func _pick_submenu_tactic(index: int) -> void:
	var tactics: Array
	if current_view == "magic":
		tactics = MAGIC_TACTICS
	elif current_view == "abilities":
		tactics = ABILITY_TACTICS
	else:
		return

	if index < 0 or index >= tactics.size():
		return
	var tactic: Dictionary = tactics[index]
	if not _can_afford_tactic(tactic):
		return

	pending_tactic = tactic["name"]
	is_targeting = true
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

	if current_view == "main":
		_handle_main_input(event)
	else:
		_handle_submenu_input(event)

func _handle_main_input(event: InputEvent) -> void:
	# Main view has 4 items: Execute(0), Magic(1), Abilities(2), Redo(3)
	var item_count := 4

	if event.is_action_pressed("ui_up"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index - 1) if selected_index > 0 else (item_count - 1)
		_focus_main(selected_index)

	elif event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index + 1) % item_count
		_focus_main(selected_index)

	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		match selected_index:
			0: # Execute
				Events.tactics_finished.emit()
			1: # Magic
				if not magic_button.disabled:
					_show_magic_submenu()
			2: # Abilities
				if not abilities_button.disabled:
					_show_abilities_submenu()
			3: # Redo
				Events.execute_cancelled.emit()

	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Events.execute_cancelled.emit()

	# Quick execute with Space or gamepad X
	elif event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		Events.tactics_finished.emit()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_X:
		get_viewport().set_input_as_handled()
		Events.tactics_finished.emit()

func _handle_submenu_input(event: InputEvent) -> void:
	var item_count := _get_submenu_count()
	var tactics_count: int = MAGIC_TACTICS.size() if current_view == "magic" else ABILITY_TACTICS.size()

	if event.is_action_pressed("ui_up"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index - 1) if selected_index > 0 else (item_count - 1)
		_focus_submenu(selected_index)

	elif event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		selected_index = (selected_index + 1) % item_count
		_focus_submenu(selected_index)

	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if selected_index < tactics_count:
			_pick_submenu_tactic(selected_index)
		else:
			# Back button
			_show_main_view()

	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_show_main_view()

func _focus_main(index: int) -> void:
	match index:
		0: execute_button.grab_focus()
		1: magic_button.grab_focus()
		2: abilities_button.grab_focus()
		3: redo_button.grab_focus()
