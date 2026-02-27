class_name TownEntryPrompt
extends CanvasLayer

## Small HUD prompt near bottom of screen: "Press A to enter [Town Name]"

const BG_COLOR := Color(0.06, 0.04, 0.1, 0.9)
const GOLD := Color(0.94, 0.78, 0.31)
const TEXT_COLOR := Color(0.95, 0.92, 0.82)
const BORDER_COLOR := Color(0.94, 0.78, 0.31, 0.5)

var prompt_label: Label = null
var panel: Panel = null

func _ready() -> void:
	layer = 12
	_build_ui()
	panel.visible = false
	Events.town_entry_prompt_show.connect(_on_show)
	Events.town_entry_prompt_hide.connect(_on_hide)

func _build_ui() -> void:
	panel = Panel.new()
	panel.position = Vector2(760, 920)
	panel.custom_minimum_size = Vector2(400, 50)
	panel.size = Vector2(400, 50)
	var style := StyleBoxFlat.new()
	style.bg_color = BG_COLOR
	style.border_color = BORDER_COLOR
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	prompt_label = Label.new()
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.position = Vector2(0, 0)
	prompt_label.custom_minimum_size = Vector2(400, 50)
	prompt_label.size = Vector2(400, 50)
	prompt_label.add_theme_font_size_override("font_size", 20)
	prompt_label.add_theme_color_override("font_color", TEXT_COLOR)
	panel.add_child(prompt_label)

func _on_show(town_name: String) -> void:
	prompt_label.text = "[A] Enter %s" % town_name
	panel.visible = true

func _on_hide() -> void:
	panel.visible = false
