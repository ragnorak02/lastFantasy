extends Control

var fade_tween: Tween = null
var skip_pressed: bool = false

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP

	# Dark background
	var bg := ColorRect.new()
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.02, 0.06)
	add_child(bg)

	# Title
	var title := Label.new()
	title.text = "LAST FANTASY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.set_anchors_preset(PRESET_CENTER)
	title.position = Vector2(-300, -60)
	title.custom_minimum_size = Vector2(600, 80)
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	title.modulate.a = 0.0
	add_child(title)

	# Subtitle
	var subtitle := Label.new()
	subtitle.text = "A Tale of Swords and Sorcery"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.set_anchors_preset(PRESET_CENTER)
	subtitle.position = Vector2(-300, 30)
	subtitle.custom_minimum_size = Vector2(600, 40)
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	subtitle.modulate.a = 0.0
	add_child(subtitle)

	# Prompt
	var prompt := Label.new()
	prompt.text = "Press any key..."
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.set_anchors_preset(PRESET_CENTER)
	prompt.position = Vector2(-200, 120)
	prompt.custom_minimum_size = Vector2(400, 30)
	prompt.add_theme_font_size_override("font_size", 16)
	prompt.add_theme_color_override("font_color", Color(0.7, 0.68, 0.6))
	prompt.modulate.a = 0.0
	add_child(prompt)

	# Fade in sequence
	fade_tween = create_tween()
	fade_tween.tween_property(title, "modulate:a", 1.0, 1.0)
	fade_tween.tween_property(subtitle, "modulate:a", 1.0, 0.6)
	fade_tween.tween_property(prompt, "modulate:a", 1.0, 0.4)
	fade_tween.tween_interval(1.5)
	fade_tween.tween_callback(_advance)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton:
		if event.is_pressed() and not skip_pressed:
			skip_pressed = true
			_advance()

func _advance() -> void:
	if fade_tween and fade_tween.is_running():
		fade_tween.kill()
	get_tree().change_scene_to_file("res://src/scenes/main_menu_scene.tscn")
