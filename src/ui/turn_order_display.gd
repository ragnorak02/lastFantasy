class_name TurnOrderDisplay
extends PanelContainer

var order_container: HBoxContainer = null

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.1, 0.8)
	style.border_color = Color(0.94, 0.78, 0.31, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(6)
	add_theme_stylebox_override("panel", style)

func initialize() -> void:
	_build_ui()
	Events.show_turn_order.connect(_on_show)
	Events.hide_turn_order.connect(_on_hide)
	visible = false

func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	add_child(vbox)

	var title := Label.new()
	title.text = "Turn Order"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color(0.94, 0.78, 0.31))
	vbox.add_child(title)

	order_container = HBoxContainer.new()
	order_container.add_theme_constant_override("separation", 8)
	vbox.add_child(order_container)

func _on_show(actions: Array) -> void:
	# Clear previous
	for child in order_container.get_children():
		child.queue_free()

	for action in actions:
		var user: BattleUnit = action["user"]
		if user.is_dead:
			continue

		var entry := Label.new()
		entry.text = user.get_display_name()
		entry.add_theme_font_size_override("font_size", 12)

		if user.unit_side == EnumsClass.UnitSide.PARTY:
			entry.add_theme_color_override("font_color", Color(0.4, 0.8, 1.0))
		else:
			entry.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))

		order_container.add_child(entry)

		# Arrow separator (except last)
		if action != actions.back():
			var arrow := Label.new()
			arrow.text = ">"
			arrow.add_theme_font_size_override("font_size", 12)
			arrow.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
			order_container.add_child(arrow)

	visible = true

func _on_hide() -> void:
	visible = false
