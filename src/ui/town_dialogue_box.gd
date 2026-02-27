class_name TownDialogueBox
extends CanvasLayer

## Bottom-screen dialogue box for NPC interactions.
## Shows NPC name + dialogue lines, A to advance, B to close.
## For shop NPCs: shows "Coming Soon" stub after greeting.

const BG_COLOR := Color(0.06, 0.04, 0.1, 0.95)
const GOLD := Color(0.94, 0.78, 0.31)
const TEXT_COLOR := Color(0.95, 0.92, 0.82)
const DIM_COLOR := Color(0.5, 0.48, 0.42)
const BORDER_COLOR := Color(0.94, 0.78, 0.31, 0.6)

var is_open: bool = false
var current_npc: Dictionary = {}
var dialogue_lines: Array = []
var current_line: int = 0
var showing_shop_stub: bool = false

var root: Control = null
var panel: Panel = null
var name_label: Label = null
var text_label: Label = null
var hint_label: Label = null
var shop_stub_panel: Panel = null
var shop_stub_label: Label = null

func _ready() -> void:
	layer = 15
	_build_ui()
	root.visible = false
	Events.npc_interaction_started.connect(_on_npc_interaction)

func _build_ui() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Main dialogue panel at bottom
	panel = Panel.new()
	panel.position = Vector2(80, 860)
	panel.custom_minimum_size = Vector2(1760, 180)
	panel.size = Vector2(1760, 180)
	var style := StyleBoxFlat.new()
	style.bg_color = BG_COLOR
	style.border_color = BORDER_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	# NPC name
	name_label = Label.new()
	name_label.position = Vector2(20, 10)
	name_label.custom_minimum_size = Vector2(400, 30)
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", GOLD)
	panel.add_child(name_label)

	# Separator under name
	var sep := ColorRect.new()
	sep.position = Vector2(20, 40)
	sep.custom_minimum_size = Vector2(1720, 1)
	sep.size = Vector2(1720, 1)
	sep.color = Color(GOLD, 0.3)
	panel.add_child(sep)

	# Dialogue text
	text_label = Label.new()
	text_label.position = Vector2(20, 52)
	text_label.custom_minimum_size = Vector2(1700, 80)
	text_label.add_theme_font_size_override("font_size", 20)
	text_label.add_theme_color_override("font_color", TEXT_COLOR)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(text_label)

	# Hint at bottom-right
	hint_label = Label.new()
	hint_label.position = Vector2(1500, 148)
	hint_label.custom_minimum_size = Vector2(240, 25)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.add_theme_color_override("font_color", DIM_COLOR)
	panel.add_child(hint_label)

	# Shop stub panel (hidden by default)
	shop_stub_panel = Panel.new()
	shop_stub_panel.position = Vector2(400, 400)
	shop_stub_panel.custom_minimum_size = Vector2(500, 200)
	shop_stub_panel.size = Vector2(500, 200)
	var stub_style := StyleBoxFlat.new()
	stub_style.bg_color = BG_COLOR
	stub_style.border_color = BORDER_COLOR
	stub_style.set_border_width_all(2)
	stub_style.set_corner_radius_all(6)
	shop_stub_panel.add_theme_stylebox_override("panel", stub_style)
	shop_stub_panel.visible = false
	root.add_child(shop_stub_panel)

	var stub_header := Label.new()
	stub_header.text = "SHOP"
	stub_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stub_header.position = Vector2(0, 20)
	stub_header.custom_minimum_size = Vector2(500, 40)
	stub_header.add_theme_font_size_override("font_size", 28)
	stub_header.add_theme_color_override("font_color", GOLD)
	shop_stub_panel.add_child(stub_header)

	shop_stub_label = Label.new()
	shop_stub_label.text = "Coming Soon"
	shop_stub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_stub_label.position = Vector2(0, 80)
	shop_stub_label.custom_minimum_size = Vector2(500, 40)
	shop_stub_label.add_theme_font_size_override("font_size", 22)
	shop_stub_label.add_theme_color_override("font_color", DIM_COLOR)
	shop_stub_panel.add_child(shop_stub_label)

	var stub_hint := Label.new()
	stub_hint.text = "[B] Close"
	stub_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stub_hint.position = Vector2(0, 150)
	stub_hint.custom_minimum_size = Vector2(500, 30)
	stub_hint.add_theme_font_size_override("font_size", 16)
	stub_hint.add_theme_color_override("font_color", DIM_COLOR)
	shop_stub_panel.add_child(stub_hint)

func _on_npc_interaction(npc_data: Dictionary) -> void:
	current_npc = npc_data
	dialogue_lines = npc_data.get("dialogue", [])
	current_line = 0
	showing_shop_stub = false
	shop_stub_panel.visible = false

	name_label.text = npc_data.get("name", "???")

	if dialogue_lines.size() > 0:
		text_label.text = dialogue_lines[0]
	else:
		text_label.text = "..."

	_update_hint()
	is_open = true
	root.visible = true

func _update_hint() -> void:
	if current_line < dialogue_lines.size() - 1:
		hint_label.text = "[A] Continue  [B] Close"
	else:
		if current_npc.get("type", "") == "shop":
			hint_label.text = "[A] Shop  [B] Close"
		else:
			hint_label.text = "[B] Close"

func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return

	if showing_shop_stub:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
			_close()
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_accept"):
		_advance()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()

func _advance() -> void:
	current_line += 1
	if current_line < dialogue_lines.size():
		text_label.text = dialogue_lines[current_line]
		_update_hint()
		Events.dialogue_advanced.emit()
	else:
		# End of dialogue
		if current_npc.get("type", "") == "shop":
			_show_shop_stub()
		else:
			_close()

func _show_shop_stub() -> void:
	showing_shop_stub = true
	var shop_type: String = current_npc.get("shop_type", "Shop")
	shop_stub_panel.get_child(0).text = shop_type.to_upper() + " SHOP"
	shop_stub_label.text = "Coming Soon\nThis shop is not yet available."
	shop_stub_panel.visible = true
	# Center the stub panel
	shop_stub_panel.position = Vector2(710, 380)

func _close() -> void:
	is_open = false
	root.visible = false
	showing_shop_stub = false
	shop_stub_panel.visible = false
	current_npc = {}
	dialogue_lines = []
	current_line = 0
	Events.npc_interaction_ended.emit()
