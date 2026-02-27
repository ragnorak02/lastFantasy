extends Control

var buttons: Array[Button] = []
var selected_index: int = 0
var can_input: bool = true

const BUTTON_LABELS := ["New Game", "Continue", "Options", "Exit"]
const NORMAL_COLOR := Color(0.95, 0.92, 0.82)
const SELECTED_COLOR := Color(0.94, 0.78, 0.31)
const DISABLED_COLOR := Color(0.4, 0.38, 0.34)

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP

	# Dark background
	var bg := ColorRect.new()
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.03, 0.08)
	add_child(bg)

	# Decorative stars (simple dots)
	var stars_container := Node2D.new()
	add_child(stars_container)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(60):
		var star := ColorRect.new()
		star.size = Vector2(2, 2)
		star.position = Vector2(rng.randf_range(0, 1920), rng.randf_range(0, 600))
		star.color = Color(0.8, 0.8, 0.9, rng.randf_range(0.2, 0.6))
		stars_container.add_child(star)

	# Title
	var title := Label.new()
	title.text = "LAST FANTASY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(PRESET_CENTER_TOP)
	title.position = Vector2(-400, 140)
	title.custom_minimum_size = Vector2(800, 100)
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	add_child(title)

	# Subtitle
	var subtitle := Label.new()
	subtitle.text = "— Battle of the Forgotten Realms —"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.set_anchors_preset(PRESET_CENTER_TOP)
	subtitle.position = Vector2(-400, 230)
	subtitle.custom_minimum_size = Vector2(800, 40)
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.68, 0.6))
	add_child(subtitle)

	# Menu panel
	var panel := Panel.new()
	panel.set_anchors_preset(PRESET_CENTER)
	panel.position = Vector2(-160, -40)
	panel.custom_minimum_size = Vector2(320, 280)
	panel.size = Vector2(320, 280)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.14, 0.9)
	style.border_color = Color(0.94, 0.78, 0.31, 0.6)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	# Buttons
	var has_save := GameManager.has_save_data()
	for i in BUTTON_LABELS.size():
		var btn := Button.new()
		btn.text = BUTTON_LABELS[i]
		btn.custom_minimum_size = Vector2(240, 44)
		btn.size = Vector2(240, 44)
		btn.position = Vector2(40, 20 + i * 62)
		btn.add_theme_font_size_override("font_size", 22)
		btn.flat = true
		btn.mouse_filter = MOUSE_FILTER_PASS
		btn.focus_mode = Control.FOCUS_NONE

		# Disable Continue if no save, Options is stub
		if i == 1 and not has_save:
			btn.disabled = true
			btn.text = "Continue (No save data)"
			btn.add_theme_font_size_override("font_size", 17)
		elif i == 2:
			btn.disabled = true
			btn.text = "Options (Coming Soon)"
			btn.add_theme_font_size_override("font_size", 17)

		var normal_style := StyleBoxFlat.new()
		normal_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		btn.add_theme_stylebox_override("normal", normal_style)
		btn.add_theme_stylebox_override("hover", normal_style)
		btn.add_theme_stylebox_override("pressed", normal_style)
		btn.add_theme_stylebox_override("disabled", normal_style)

		panel.add_child(btn)
		buttons.append(btn)

	_update_selection()

	# Version label — bottom-right
	var version_label := Label.new()
	version_label.text = "v" + GameManager.GAME_VERSION
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version_label.set_anchors_preset(PRESET_BOTTOM_RIGHT)
	version_label.position = Vector2(-120, -40)
	version_label.custom_minimum_size = Vector2(100, 24)
	version_label.add_theme_font_size_override("font_size", 14)
	version_label.add_theme_color_override("font_color", Color(0.5, 0.48, 0.42))
	add_child(version_label)

	# Arrow indicator
	var arrow := Label.new()
	arrow.name = "Arrow"
	arrow.text = "▶"
	arrow.add_theme_font_size_override("font_size", 22)
	arrow.add_theme_color_override("font_color", SELECTED_COLOR)
	panel.add_child(arrow)

func _process(_delta: float) -> void:
	# Update arrow position
	var arrow := get_node_or_null("Panel/Arrow") if false else null
	for child in get_children():
		if child is Panel:
			for pchild in child.get_children():
				if pchild.name == "Arrow":
					arrow = pchild
					break
	if arrow:
		arrow.position = Vector2(14, 28 + selected_index * 62)

func _unhandled_input(event: InputEvent) -> void:
	if not can_input:
		return

	if event.is_action_pressed("ui_up"):
		_move_selection(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_move_selection(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_confirm_selection()

func _move_selection(dir: int) -> void:
	var start := selected_index
	selected_index = wrapi(selected_index + dir, 0, buttons.size())
	# Skip disabled buttons
	var attempts := 0
	while buttons[selected_index].disabled and attempts < buttons.size():
		selected_index = wrapi(selected_index + dir, 0, buttons.size())
		attempts += 1
	if buttons[selected_index].disabled:
		selected_index = start
	_update_selection()
	Events.play_sfx.emit("cursor")

func _update_selection() -> void:
	for i in buttons.size():
		var btn := buttons[i]
		if btn.disabled:
			btn.add_theme_color_override("font_color", DISABLED_COLOR)
		elif i == selected_index:
			btn.add_theme_color_override("font_color", SELECTED_COLOR)
		else:
			btn.add_theme_color_override("font_color", NORMAL_COLOR)

func _confirm_selection() -> void:
	if buttons[selected_index].disabled:
		return
	Events.play_sfx.emit("confirm")
	can_input = false

	match selected_index:
		0: # New Game
			get_tree().change_scene_to_file("res://src/scenes/party_creation_scene.tscn")
		1: # Continue
			pass # TODO: load save
		2: # Options
			pass # stub
		3: # Exit
			get_tree().quit()
