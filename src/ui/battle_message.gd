class_name BattleMessage
extends PanelContainer

var message_queue: Array[String] = []
var message_label: Label = null
var is_displaying: bool = false

const DISPLAY_DURATION: float = 1.2
const FADE_DURATION: float = 0.3

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.1, 0.85)
	style.border_color = Color(0.94, 0.78, 0.31, 0.6)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	add_theme_stylebox_override("panel", style)

func initialize() -> void:
	_build_ui()
	Events.message_queued.connect(_on_message_queued)
	visible = false

func _build_ui() -> void:
	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	message_label.custom_minimum_size = Vector2(400, 30)
	add_child(message_label)

func _on_message_queued(text: String) -> void:
	message_queue.append(text)
	if not is_displaying:
		_display_next()

func _display_next() -> void:
	if message_queue.is_empty():
		is_displaying = false
		visible = false
		Events.message_display_finished.emit()
		return

	is_displaying = true
	var text: String = message_queue.pop_front()
	message_label.text = text
	visible = true
	modulate = Color(1, 1, 1, 1)

	await get_tree().create_timer(DISPLAY_DURATION).timeout

	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1, 1, 1, 0), FADE_DURATION)
	await tween.finished

	_display_next()
