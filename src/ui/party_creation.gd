extends Control

const CLASS_LIST := ["warrior", "mage", "healer", "thief", "ranger", "knight", "monk", "bard"]
const CLASS_NAMES := ["Warrior", "Mage", "Healer", "Thief", "Ranger", "Knight", "Monk", "Bard"]
const DEFAULT_CLASSES := [0, 1, 2, 3] # warrior, mage, healer, thief
const DEFAULT_GENDERS := ["M", "F", "F", "M"]

const NORMAL_COLOR := Color(0.95, 0.92, 0.82)
const SELECTED_COLOR := Color(0.94, 0.78, 0.31)
const DIM_COLOR := Color(0.5, 0.48, 0.42)
const BG_COLOR := Color(0.04, 0.03, 0.08)
const PANEL_BG := Color(0.08, 0.06, 0.14, 0.9)
const BORDER_COLOR := Color(0.94, 0.78, 0.31, 0.6)

# Per-slot state
var slot_class_index: Array[int] = []
var slot_gender: Array[String] = []

# Navigation
var active_slot: int = 0
var focus_area: int = 0 # 0=slot select, 1=class cycle, 2=gender toggle, 3=GO button
var can_input: bool = true

# UI references
var slot_panels: Array[Panel] = []
var slot_sprites: Array[Node2D] = []
var slot_name_labels: Array[Label] = []
var slot_gender_labels: Array[Label] = []
var class_name_label: Label = null
var stat_labels: Dictionary = {}
var gender_m_label: Label = null
var gender_f_label: Label = null
var go_button: Panel = null
var go_label: Label = null
var arrow_label: Label = null
var class_detail_panel: Panel = null

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP

	# Initialize slot state
	for i in 4:
		slot_class_index.append(DEFAULT_CLASSES[i])
		slot_gender.append(DEFAULT_GENDERS[i])

	_build_ui()
	_update_all_slots()
	_update_class_detail()
	_update_focus()

func _build_ui() -> void:
	# Background
	var bg := ColorRect.new()
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.color = BG_COLOR
	add_child(bg)

	# Title
	var title := Label.new()
	title.text = "SELECT YOUR PARTY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(460, 30)
	title.custom_minimum_size = Vector2(1000, 60)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", SELECTED_COLOR)
	add_child(title)

	# Slot panels (4 across the top area)
	for i in 4:
		var panel := Panel.new()
		panel.position = Vector2(160 + i * 400, 100)
		panel.custom_minimum_size = Vector2(340, 340)
		panel.size = Vector2(340, 340)
		var style := StyleBoxFlat.new()
		style.bg_color = PANEL_BG
		style.border_color = BORDER_COLOR
		style.set_border_width_all(2)
		style.set_corner_radius_all(4)
		panel.add_theme_stylebox_override("panel", style)
		add_child(panel)
		slot_panels.append(panel)

		# Slot number
		var slot_num := Label.new()
		slot_num.text = "Slot " + str(i + 1)
		slot_num.position = Vector2(10, 6)
		slot_num.add_theme_font_size_override("font_size", 14)
		slot_num.add_theme_color_override("font_color", DIM_COLOR)
		panel.add_child(slot_num)

		# Sprite container (centered in panel)
		var sprite_anchor := Node2D.new()
		sprite_anchor.position = Vector2(170, 190)
		panel.add_child(sprite_anchor)

		var sprite := UnitSprite.new()
		sprite.setup(Color.WHITE, "warrior", EnumsClass.UnitSide.PARTY)
		sprite.position = Vector2(-36, -48)
		sprite.scale = Vector2(1.3, 1.3)
		sprite_anchor.add_child(sprite)
		slot_sprites.append(sprite)

		# Class name
		var name_label := Label.new()
		name_label.text = "Warrior"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.position = Vector2(20, 270)
		name_label.custom_minimum_size = Vector2(300, 30)
		name_label.add_theme_font_size_override("font_size", 22)
		name_label.add_theme_color_override("font_color", NORMAL_COLOR)
		panel.add_child(name_label)
		slot_name_labels.append(name_label)

		# Gender label
		var gender_label := Label.new()
		gender_label.text = "Male"
		gender_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gender_label.position = Vector2(20, 300)
		gender_label.custom_minimum_size = Vector2(300, 24)
		gender_label.add_theme_font_size_override("font_size", 16)
		gender_label.add_theme_color_override("font_color", DIM_COLOR)
		panel.add_child(gender_label)
		slot_gender_labels.append(gender_label)

	# Class detail panel (bottom area)
	class_detail_panel = Panel.new()
	class_detail_panel.position = Vector2(360, 480)
	class_detail_panel.custom_minimum_size = Vector2(560, 220)
	class_detail_panel.size = Vector2(560, 220)
	var detail_style := StyleBoxFlat.new()
	detail_style.bg_color = PANEL_BG
	detail_style.border_color = BORDER_COLOR
	detail_style.set_border_width_all(2)
	detail_style.set_corner_radius_all(4)
	class_detail_panel.add_theme_stylebox_override("panel", detail_style)
	add_child(class_detail_panel)

	# Class cycle label
	var cycle_hint := Label.new()
	cycle_hint.text = "◀  CLASS  ▶"
	cycle_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cycle_hint.position = Vector2(130, 8)
	cycle_hint.custom_minimum_size = Vector2(300, 30)
	cycle_hint.add_theme_font_size_override("font_size", 14)
	cycle_hint.add_theme_color_override("font_color", DIM_COLOR)
	class_detail_panel.add_child(cycle_hint)

	class_name_label = Label.new()
	class_name_label.text = "Warrior"
	class_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	class_name_label.position = Vector2(130, 30)
	class_name_label.custom_minimum_size = Vector2(300, 36)
	class_name_label.add_theme_font_size_override("font_size", 28)
	class_name_label.add_theme_color_override("font_color", SELECTED_COLOR)
	class_detail_panel.add_child(class_name_label)

	# Stats grid
	var stat_names := ["HP", "MP", "ATK", "DEF", "MATK", "MDEF", "AGI"]
	for j in stat_names.size():
		var col := j % 4
		var row := j / 4
		var x_pos := 30.0 + col * 135.0
		var y_pos := 80.0 + row * 36.0

		var stat_name := Label.new()
		stat_name.text = stat_names[j] + ":"
		stat_name.position = Vector2(x_pos, y_pos)
		stat_name.custom_minimum_size = Vector2(60, 24)
		stat_name.add_theme_font_size_override("font_size", 16)
		stat_name.add_theme_color_override("font_color", DIM_COLOR)
		class_detail_panel.add_child(stat_name)

		var stat_val := Label.new()
		stat_val.text = "0"
		stat_val.position = Vector2(x_pos + 58, y_pos)
		stat_val.custom_minimum_size = Vector2(50, 24)
		stat_val.add_theme_font_size_override("font_size", 16)
		stat_val.add_theme_color_override("font_color", NORMAL_COLOR)
		class_detail_panel.add_child(stat_val)
		stat_labels[stat_names[j]] = stat_val

	# Gender toggle
	var gender_hint := Label.new()
	gender_hint.text = "Tab / Y : Toggle Gender"
	gender_hint.position = Vector2(30, 165)
	gender_hint.custom_minimum_size = Vector2(200, 24)
	gender_hint.add_theme_font_size_override("font_size", 13)
	gender_hint.add_theme_color_override("font_color", DIM_COLOR)
	class_detail_panel.add_child(gender_hint)

	gender_m_label = Label.new()
	gender_m_label.text = "[M]"
	gender_m_label.position = Vector2(30, 188)
	gender_m_label.add_theme_font_size_override("font_size", 20)
	class_detail_panel.add_child(gender_m_label)

	gender_f_label = Label.new()
	gender_f_label.text = "[F]"
	gender_f_label.position = Vector2(80, 188)
	gender_f_label.add_theme_font_size_override("font_size", 20)
	class_detail_panel.add_child(gender_f_label)

	# GO button
	go_button = Panel.new()
	go_button.position = Vector2(1060, 560)
	go_button.custom_minimum_size = Vector2(320, 60)
	go_button.size = Vector2(320, 60)
	var go_style := StyleBoxFlat.new()
	go_style.bg_color = PANEL_BG
	go_style.border_color = BORDER_COLOR
	go_style.set_border_width_all(2)
	go_style.set_corner_radius_all(4)
	go_button.add_theme_stylebox_override("panel", go_style)
	add_child(go_button)

	go_label = Label.new()
	go_label.text = "BEGIN ADVENTURE"
	go_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	go_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	go_label.position = Vector2(10, 10)
	go_label.custom_minimum_size = Vector2(300, 40)
	go_label.add_theme_font_size_override("font_size", 24)
	go_label.add_theme_color_override("font_color", NORMAL_COLOR)
	go_button.add_child(go_label)

	# Controls hint
	var controls := Label.new()
	controls.text = "↑↓ Slot  |  ←→ Class  |  Tab: Gender  |  Enter: Confirm  |  Esc: Back"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.position = Vector2(360, 720)
	controls.custom_minimum_size = Vector2(1200, 30)
	controls.add_theme_font_size_override("font_size", 15)
	controls.add_theme_color_override("font_color", DIM_COLOR)
	add_child(controls)

	# Selection arrow
	arrow_label = Label.new()
	arrow_label.text = "▶"
	arrow_label.add_theme_font_size_override("font_size", 28)
	arrow_label.add_theme_color_override("font_color", SELECTED_COLOR)
	add_child(arrow_label)

func _unhandled_input(event: InputEvent) -> void:
	if not can_input:
		return

	if event.is_action_pressed("ui_up"):
		_move_slot(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_move_slot(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_cycle_class(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_cycle_class(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		_confirm()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_go_back()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_TAB:
			_toggle_gender()
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.is_pressed():
		if event.button_index == JOY_BUTTON_Y:
			_toggle_gender()
			get_viewport().set_input_as_handled()

func _move_slot(dir: int) -> void:
	# 5 positions: slot 0-3 + GO button (index 4)
	var total_positions := 5
	var current_pos := active_slot if active_slot < 4 else 4
	if focus_area == 1: # on GO button conceptually
		current_pos = 4
	else:
		current_pos = active_slot

	current_pos = wrapi(current_pos + dir, 0, total_positions)

	if current_pos < 4:
		active_slot = current_pos
		focus_area = 0
	else:
		focus_area = 1

	_update_class_detail()
	_update_focus()
	Events.play_sfx.emit("cursor")

func _cycle_class(dir: int) -> void:
	if focus_area == 1:
		return # Can't cycle class on GO button
	slot_class_index[active_slot] = wrapi(slot_class_index[active_slot] + dir, 0, CLASS_LIST.size())
	_update_slot(active_slot)
	_update_class_detail()
	Events.play_sfx.emit("cursor")

func _toggle_gender() -> void:
	if focus_area == 1:
		return
	slot_gender[active_slot] = "F" if slot_gender[active_slot] == "M" else "M"
	_update_slot(active_slot)
	_update_class_detail()
	Events.play_sfx.emit("cursor")

func _confirm() -> void:
	if focus_area == 1:
		_begin_adventure()
	else:
		# Move to GO button
		focus_area = 1
		_update_focus()
		Events.play_sfx.emit("confirm")

func _go_back() -> void:
	if focus_area == 1:
		focus_area = 0
		_update_focus()
		Events.play_sfx.emit("cancel")
	else:
		can_input = false
		get_tree().change_scene_to_file("res://src/scenes/main_menu_scene.tscn")

func _begin_adventure() -> void:
	can_input = false
	Events.play_sfx.emit("confirm")

	# Build party data array
	var party_array: Array = []
	for i in 4:
		var class_id: String = CLASS_LIST[slot_class_index[i]]
		var gender: String = slot_gender[i]
		var tres_path := "res://data/party/%s_%s.tres" % [class_id, gender.to_lower()]
		var data: CharacterData = load(tres_path)
		if data:
			party_array.append(data)

	GameManager.set_party(party_array)
	GameManager.initialize_new_game()
	get_tree().change_scene_to_file("res://src/scenes/overworld_scene.tscn")

func _update_all_slots() -> void:
	for i in 4:
		_update_slot(i)

func _update_slot(index: int) -> void:
	var class_id: String = CLASS_LIST[slot_class_index[index]]
	var gender: String = slot_gender[index]
	var class_display: String = CLASS_NAMES[slot_class_index[index]]

	# Load data to get color
	var tres_path := "res://data/party/%s_%s.tres" % [class_id, gender.to_lower()]
	var data: CharacterData = load(tres_path)
	var color := data.color if data else Color.WHITE

	# Update sprite
	var old_sprite := slot_sprites[index]
	var parent := old_sprite.get_parent()
	old_sprite.queue_free()

	var sprite_name := class_id
	if gender == "F":
		sprite_name += "_f"
	var new_sprite := UnitSprite.new()
	new_sprite.setup(color, sprite_name, EnumsClass.UnitSide.PARTY)
	new_sprite.position = Vector2(-36, -48)
	new_sprite.scale = Vector2(1.3, 1.3)
	parent.add_child(new_sprite)
	slot_sprites[index] = new_sprite

	# Update labels
	slot_name_labels[index].text = class_display
	slot_gender_labels[index].text = "Male" if gender == "M" else "Female"

func _update_class_detail() -> void:
	if focus_area == 1:
		return

	var class_id: String = CLASS_LIST[slot_class_index[active_slot]]
	var gender: String = slot_gender[active_slot]
	var tres_path := "res://data/party/%s_%s.tres" % [class_id, gender.to_lower()]
	var data: CharacterData = load(tres_path)

	class_name_label.text = CLASS_NAMES[slot_class_index[active_slot]]

	if data:
		stat_labels["HP"].text = str(data.max_hp)
		stat_labels["MP"].text = str(data.max_mp)
		stat_labels["ATK"].text = str(data.atk)
		stat_labels["DEF"].text = str(data.def_stat)
		stat_labels["MATK"].text = str(data.matk)
		stat_labels["MDEF"].text = str(data.mdef)
		stat_labels["AGI"].text = str(data.agi)

	# Update gender indicators
	if gender == "M":
		gender_m_label.add_theme_color_override("font_color", SELECTED_COLOR)
		gender_f_label.add_theme_color_override("font_color", DIM_COLOR)
	else:
		gender_m_label.add_theme_color_override("font_color", DIM_COLOR)
		gender_f_label.add_theme_color_override("font_color", SELECTED_COLOR)

func _update_focus() -> void:
	# Update slot panel borders
	for i in 4:
		var style: StyleBoxFlat = slot_panels[i].get_theme_stylebox("panel").duplicate()
		if focus_area == 0 and i == active_slot:
			style.border_color = SELECTED_COLOR
			style.set_border_width_all(3)
		else:
			style.border_color = BORDER_COLOR
			style.set_border_width_all(2)
		slot_panels[i].add_theme_stylebox_override("panel", style)

	# Update GO button
	var go_style: StyleBoxFlat = go_button.get_theme_stylebox("panel").duplicate()
	if focus_area == 1:
		go_style.border_color = SELECTED_COLOR
		go_style.set_border_width_all(3)
		go_label.add_theme_color_override("font_color", SELECTED_COLOR)
	else:
		go_style.border_color = BORDER_COLOR
		go_style.set_border_width_all(2)
		go_label.add_theme_color_override("font_color", NORMAL_COLOR)
	go_button.add_theme_stylebox_override("panel", go_style)

	# Update arrow position
	if focus_area == 0:
		arrow_label.visible = true
		arrow_label.position = Vector2(130, 240 + active_slot * 0) # Beside the active slot panel
		# Position arrow to the left of the active slot panel
		var panel_pos := slot_panels[active_slot].position
		arrow_label.position = Vector2(panel_pos.x - 34, panel_pos.y + 160)
	elif focus_area == 1:
		arrow_label.visible = true
		arrow_label.position = Vector2(go_button.position.x - 34, go_button.position.y + 16)
