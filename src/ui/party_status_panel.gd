class_name PartyStatusPanel
extends PanelContainer

var party_members: Array = []
var hp_bars: Dictionary = {} # unit -> {bar, label}
var mp_bars: Dictionary = {} # unit -> {bar, label}
var name_labels: Dictionary = {} # unit -> Label

const BAR_WIDTH: float = 160.0
const BAR_HEIGHT: float = 14.0

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.07, 0.14, 0.9)
	style.border_color = Color(0.94, 0.78, 0.31, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(10)
	add_theme_stylebox_override("panel", style)

func initialize(members: Array) -> void:
	party_members = members
	_build_ui()
	Events.unit_hp_changed.connect(_on_hp_changed)
	Events.unit_mp_changed.connect(_on_mp_changed)
	Events.unit_died.connect(_on_unit_died)

func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	for member in party_members:
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)

		# Name label
		var name_lbl := Label.new()
		name_lbl.text = member.get_display_name()
		name_lbl.add_theme_font_size_override("font_size", 14)
		name_lbl.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
		row.add_child(name_lbl)
		name_labels[member] = name_lbl

		# HP bar
		var hp_row := _create_bar("HP", member.current_hp, member.max_hp, Color(0.2, 0.7, 0.2))
		row.add_child(hp_row["container"])
		hp_bars[member] = hp_row

		# MP bar
		var mp_row := _create_bar("MP", member.current_mp, member.max_mp, Color(0.2, 0.4, 0.8))
		row.add_child(mp_row["container"])
		mp_bars[member] = mp_row

		vbox.add_child(row)

func _create_bar(prefix: String, current: int, maximum: int, fill_color: Color) -> Dictionary:
	var container := HBoxContainer.new()
	container.add_theme_constant_override("separation", 6)

	var prefix_lbl := Label.new()
	prefix_lbl.text = prefix
	prefix_lbl.custom_minimum_size = Vector2(24, 0)
	prefix_lbl.add_theme_font_size_override("font_size", 11)
	prefix_lbl.add_theme_color_override("font_color", Color(0.7, 0.65, 0.55))
	container.add_child(prefix_lbl)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	bar_bg.color = Color(0.15, 0.13, 0.2)
	container.add_child(bar_bg)

	var bar_fill := ColorRect.new()
	bar_fill.custom_minimum_size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	bar_fill.color = fill_color
	bar_fill.position = Vector2.ZERO
	bar_bg.add_child(bar_fill)

	var value_lbl := Label.new()
	value_lbl.text = str(current) + "/" + str(maximum)
	value_lbl.custom_minimum_size = Vector2(70, 0)
	value_lbl.add_theme_font_size_override("font_size", 11)
	value_lbl.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	container.add_child(value_lbl)

	return {"container": container, "bar": bar_fill, "label": value_lbl, "bg": bar_bg}

func _on_hp_changed(unit: Node, new_hp: int, max_hp: int) -> void:
	if unit not in hp_bars:
		return
	var data: Dictionary = hp_bars[unit]
	var ratio := float(new_hp) / float(max_hp) if max_hp > 0 else 0.0
	data["bar"].custom_minimum_size.x = BAR_WIDTH * ratio
	data["label"].text = str(new_hp) + "/" + str(max_hp)
	# Color shift when low
	if ratio < 0.25:
		data["bar"].color = Color(0.8, 0.15, 0.15)
	elif ratio < 0.5:
		data["bar"].color = Color(0.8, 0.6, 0.1)
	else:
		data["bar"].color = Color(0.2, 0.7, 0.2)

func _on_mp_changed(unit: Node, new_mp: int, max_mp: int) -> void:
	if unit not in mp_bars:
		return
	var data: Dictionary = mp_bars[unit]
	var ratio := float(new_mp) / float(max_mp) if max_mp > 0 else 0.0
	data["bar"].custom_minimum_size.x = BAR_WIDTH * ratio
	data["label"].text = str(new_mp) + "/" + str(max_mp)

func _on_unit_died(unit: Node) -> void:
	if unit in name_labels:
		name_labels[unit].add_theme_color_override("font_color", Color(0.5, 0.3, 0.3))
