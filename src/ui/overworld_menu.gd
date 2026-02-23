extends CanvasLayer

## Full-screen party status menu, opened with Start/Escape on the overworld.

const BG_COLOR := Color(0.08, 0.07, 0.14, 0.95)
const GOLD := Color(0.94, 0.78, 0.31)
const TEXT_COLOR := Color(0.95, 0.92, 0.82)
const DIM_COLOR := Color(0.5, 0.48, 0.42)
const BORDER_COLOR := Color(0.94, 0.78, 0.31, 0.6)
const PANEL_BG := Color(0.1, 0.09, 0.18, 0.95)
const SELECTED_BG := Color(0.14, 0.12, 0.24, 0.95)

const TAB_NAMES := ["Status", "Equipment", "Skills", "Spells", "Items"]
const LEFT_PANEL_WIDTH := 320.0
const SCREEN_W := 1920.0
const SCREEN_H := 1080.0

var is_open: bool = false
var selected_member: int = 0
var selected_tab: int = 0

# UI nodes
var root: Control = null
var party_slots: Array[Panel] = []
var party_name_labels: Array[Label] = []
var party_hp_labels: Array[Label] = []
var party_mp_labels: Array[Label] = []
var party_hp_bars: Array[ColorRect] = []
var party_mp_bars: Array[ColorRect] = []
var party_arrows: Array[Label] = []
var tab_labels: Array[Label] = []
var content_panel: Panel = null
var content_container: Control = null
var sprite_anchor: Node2D = null
var current_sprite: Node2D = null
var title_label: Label = null
var hint_label: Label = null

func _ready() -> void:
	layer = 20
	_build_ui()
	root.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu_pause"):
		if is_open:
			_close_menu()
		else:
			_open_menu()
		get_viewport().set_input_as_handled()
		return

	if not is_open:
		return

	if event.is_action_pressed("ui_cancel"):
		_close_menu()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_select_member(selected_member - 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_select_member(selected_member + 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("menu_tab_left"):
		_select_tab(selected_tab - 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("menu_tab_right"):
		_select_tab(selected_tab + 1)
		get_viewport().set_input_as_handled()

func _open_menu() -> void:
	if GameManager.party_data.size() == 0:
		return
	is_open = true
	selected_member = 0
	selected_tab = 0
	_refresh_party_list()
	_refresh_tabs()
	_refresh_content()
	root.visible = true
	Events.menu_opened.emit()

func _close_menu() -> void:
	is_open = false
	root.visible = false
	Events.menu_closed.emit()

func _select_member(index: int) -> void:
	var count: int = GameManager.party_data.size()
	if count == 0:
		return
	selected_member = wrapi(index, 0, count)
	_refresh_party_list()
	_refresh_content()
	Events.play_sfx.emit("cursor")

func _select_tab(index: int) -> void:
	selected_tab = wrapi(index, 0, TAB_NAMES.size())
	_refresh_tabs()
	_refresh_content()
	Events.play_sfx.emit("cursor")

# === BUILD UI ===

func _build_ui() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	# Full-screen background
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = BG_COLOR
	root.add_child(bg)

	# Title bar
	title_label = Label.new()
	title_label.text = "PARTY STATUS"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.position = Vector2(0, 12)
	title_label.custom_minimum_size = Vector2(SCREEN_W, 40)
	title_label.add_theme_font_size_override("font_size", 32)
	title_label.add_theme_color_override("font_color", GOLD)
	root.add_child(title_label)

	# Separator line under title
	var title_sep := ColorRect.new()
	title_sep.position = Vector2(30, 54)
	title_sep.custom_minimum_size = Vector2(SCREEN_W - 60, 1)
	title_sep.size = Vector2(SCREEN_W - 60, 1)
	title_sep.color = Color(GOLD, 0.4)
	root.add_child(title_sep)

	_build_left_panel()
	_build_tab_bar()
	_build_content_panel()
	_build_hint_bar()

func _build_left_panel() -> void:
	var left_bg := Panel.new()
	left_bg.position = Vector2(20, 64)
	left_bg.custom_minimum_size = Vector2(LEFT_PANEL_WIDTH, SCREEN_H - 120)
	left_bg.size = Vector2(LEFT_PANEL_WIDTH, SCREEN_H - 120)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_BG
	style.border_color = Color(GOLD, 0.3)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	left_bg.add_theme_stylebox_override("panel", style)
	root.add_child(left_bg)

	# Build 4 member slots (max party size)
	for i in 4:
		var slot := Panel.new()
		slot.position = Vector2(8, 8 + i * 230)
		slot.custom_minimum_size = Vector2(LEFT_PANEL_WIDTH - 16, 220)
		slot.size = Vector2(LEFT_PANEL_WIDTH - 16, 220)
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color.TRANSPARENT
		slot_style.border_color = Color.TRANSPARENT
		slot_style.set_border_width_all(0)
		slot.add_theme_stylebox_override("panel", slot_style)
		left_bg.add_child(slot)
		party_slots.append(slot)

		# Selection arrow
		var arrow := Label.new()
		arrow.text = "▶"
		arrow.position = Vector2(4, 10)
		arrow.add_theme_font_size_override("font_size", 22)
		arrow.add_theme_color_override("font_color", GOLD)
		arrow.visible = false
		slot.add_child(arrow)
		party_arrows.append(arrow)

		# Name label
		var name_label := Label.new()
		name_label.text = ""
		name_label.position = Vector2(30, 8)
		name_label.custom_minimum_size = Vector2(260, 30)
		name_label.add_theme_font_size_override("font_size", 22)
		name_label.add_theme_color_override("font_color", TEXT_COLOR)
		slot.add_child(name_label)
		party_name_labels.append(name_label)

		# HP bar background
		var hp_bg := ColorRect.new()
		hp_bg.position = Vector2(30, 48)
		hp_bg.custom_minimum_size = Vector2(200, 12)
		hp_bg.size = Vector2(200, 12)
		hp_bg.color = Color(0.2, 0.18, 0.15)
		slot.add_child(hp_bg)

		# HP bar fill
		var hp_fill := ColorRect.new()
		hp_fill.position = Vector2(30, 48)
		hp_fill.custom_minimum_size = Vector2(200, 12)
		hp_fill.size = Vector2(200, 12)
		hp_fill.color = Color(0.2, 0.75, 0.3)
		slot.add_child(hp_fill)
		party_hp_bars.append(hp_fill)

		# HP text
		var hp_label := Label.new()
		hp_label.text = "HP 0"
		hp_label.position = Vector2(236, 42)
		hp_label.custom_minimum_size = Vector2(60, 20)
		hp_label.add_theme_font_size_override("font_size", 14)
		hp_label.add_theme_color_override("font_color", TEXT_COLOR)
		slot.add_child(hp_label)
		party_hp_labels.append(hp_label)

		# MP bar background
		var mp_bg := ColorRect.new()
		mp_bg.position = Vector2(30, 70)
		mp_bg.custom_minimum_size = Vector2(200, 12)
		mp_bg.size = Vector2(200, 12)
		mp_bg.color = Color(0.2, 0.18, 0.15)
		slot.add_child(mp_bg)

		# MP bar fill
		var mp_fill := ColorRect.new()
		mp_fill.position = Vector2(30, 70)
		mp_fill.custom_minimum_size = Vector2(200, 12)
		mp_fill.size = Vector2(200, 12)
		mp_fill.color = Color(0.3, 0.4, 0.85)
		slot.add_child(mp_fill)
		party_mp_bars.append(mp_fill)

		# MP text
		var mp_label := Label.new()
		mp_label.text = "MP 0"
		mp_label.position = Vector2(236, 64)
		mp_label.custom_minimum_size = Vector2(60, 20)
		mp_label.add_theme_font_size_override("font_size", 14)
		mp_label.add_theme_color_override("font_color", TEXT_COLOR)
		slot.add_child(mp_label)
		party_mp_labels.append(mp_label)

func _build_tab_bar() -> void:
	var tab_y := 68.0
	var tab_start_x := LEFT_PANEL_WIDTH + 40
	var tab_width := 160.0

	# LB hint
	var lb_label := Label.new()
	lb_label.text = "[LB]"
	lb_label.position = Vector2(tab_start_x - 4, tab_y + 4)
	lb_label.add_theme_font_size_override("font_size", 16)
	lb_label.add_theme_color_override("font_color", DIM_COLOR)
	root.add_child(lb_label)

	for i in TAB_NAMES.size():
		var tab := Label.new()
		tab.text = TAB_NAMES[i]
		tab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.position = Vector2(tab_start_x + 44 + i * tab_width, tab_y)
		tab.custom_minimum_size = Vector2(tab_width - 10, 30)
		tab.add_theme_font_size_override("font_size", 20)
		tab.add_theme_color_override("font_color", DIM_COLOR)
		root.add_child(tab)
		tab_labels.append(tab)

	# RB hint
	var rb_label := Label.new()
	rb_label.text = "[RB]"
	rb_label.position = Vector2(tab_start_x + 44 + TAB_NAMES.size() * tab_width, tab_y + 4)
	rb_label.add_theme_font_size_override("font_size", 16)
	rb_label.add_theme_color_override("font_color", DIM_COLOR)
	root.add_child(rb_label)

	# Separator under tabs
	var tab_sep := ColorRect.new()
	tab_sep.position = Vector2(LEFT_PANEL_WIDTH + 30, tab_y + 32)
	tab_sep.custom_minimum_size = Vector2(SCREEN_W - LEFT_PANEL_WIDTH - 60, 1)
	tab_sep.size = Vector2(SCREEN_W - LEFT_PANEL_WIDTH - 60, 1)
	tab_sep.color = Color(GOLD, 0.3)
	root.add_child(tab_sep)

func _build_content_panel() -> void:
	content_panel = Panel.new()
	content_panel.position = Vector2(LEFT_PANEL_WIDTH + 30, 106)
	content_panel.custom_minimum_size = Vector2(SCREEN_W - LEFT_PANEL_WIDTH - 60, SCREEN_H - 168)
	content_panel.size = Vector2(SCREEN_W - LEFT_PANEL_WIDTH - 60, SCREEN_H - 168)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_BG
	style.border_color = Color(GOLD, 0.3)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	content_panel.add_theme_stylebox_override("panel", style)
	root.add_child(content_panel)

	content_container = Control.new()
	content_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_panel.add_child(content_container)

func _build_hint_bar() -> void:
	hint_label = Label.new()
	hint_label.text = "[B] Close   [D-Pad] Select   [LB/RB] Tab   [Start] Close"
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.position = Vector2(0, SCREEN_H - 40)
	hint_label.custom_minimum_size = Vector2(SCREEN_W, 30)
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.add_theme_color_override("font_color", DIM_COLOR)
	root.add_child(hint_label)

# === REFRESH ===

func _refresh_party_list() -> void:
	var party: Array = GameManager.party_data
	for i in 4:
		if i < party.size():
			var data: CharacterData = party[i]
			party_slots[i].visible = true
			party_name_labels[i].text = data.character_name
			party_hp_labels[i].text = "HP %d" % data.max_hp
			party_mp_labels[i].text = "MP %d" % data.max_mp
			# HP bar always full (no runtime HP tracking yet)
			party_hp_bars[i].size.x = 200.0
			party_mp_bars[i].size.x = 200.0

			# Selection highlight
			if i == selected_member:
				party_arrows[i].visible = true
				party_name_labels[i].add_theme_color_override("font_color", GOLD)
				var style := StyleBoxFlat.new()
				style.bg_color = SELECTED_BG
				style.border_color = Color(GOLD, 0.5)
				style.set_border_width_all(1)
				style.set_corner_radius_all(3)
				party_slots[i].add_theme_stylebox_override("panel", style)
			else:
				party_arrows[i].visible = false
				party_name_labels[i].add_theme_color_override("font_color", TEXT_COLOR)
				var style := StyleBoxFlat.new()
				style.bg_color = Color.TRANSPARENT
				style.border_color = Color.TRANSPARENT
				style.set_border_width_all(0)
				party_slots[i].add_theme_stylebox_override("panel", style)
		else:
			party_slots[i].visible = false

func _refresh_tabs() -> void:
	for i in tab_labels.size():
		if i == selected_tab:
			tab_labels[i].add_theme_color_override("font_color", GOLD)
		else:
			tab_labels[i].add_theme_color_override("font_color", DIM_COLOR)

func _refresh_content() -> void:
	# Clear existing content
	for child in content_container.get_children():
		child.queue_free()

	# Remove old sprite if exists
	if current_sprite and is_instance_valid(current_sprite):
		current_sprite.queue_free()
		current_sprite = null
	if sprite_anchor and is_instance_valid(sprite_anchor):
		sprite_anchor.queue_free()
		sprite_anchor = null

	var party: Array = GameManager.party_data
	if selected_member >= party.size():
		return

	match selected_tab:
		0:
			_build_status_content(party[selected_member])
		1:
			_build_equipment_content()
		2:
			_build_skills_content()
		3:
			_build_spells_content()
		4:
			_build_items_content()

func _build_status_content(data: CharacterData) -> void:
	var x_offset := 30.0
	var y_start := 20.0

	# Character name (large)
	var name_label := Label.new()
	name_label.text = data.character_name
	name_label.position = Vector2(x_offset, y_start)
	name_label.add_theme_font_size_override("font_size", 36)
	name_label.add_theme_color_override("font_color", GOLD)
	content_container.add_child(name_label)

	# Class + Gender
	var class_gender := Label.new()
	var gender_text := "Male" if data.gender == "M" else "Female"
	class_gender.text = "Class: %s  |  %s" % [data.class_id.capitalize(), gender_text]
	class_gender.position = Vector2(x_offset, y_start + 46)
	class_gender.add_theme_font_size_override("font_size", 18)
	class_gender.add_theme_color_override("font_color", DIM_COLOR)
	content_container.add_child(class_gender)

	# Level
	var level_label := Label.new()
	level_label.text = "Level: 1"
	level_label.position = Vector2(x_offset, y_start + 76)
	level_label.add_theme_font_size_override("font_size", 18)
	level_label.add_theme_color_override("font_color", TEXT_COLOR)
	content_container.add_child(level_label)

	# Separator
	var sep := ColorRect.new()
	sep.position = Vector2(x_offset, y_start + 110)
	sep.custom_minimum_size = Vector2(500, 1)
	sep.size = Vector2(500, 1)
	sep.color = Color(GOLD, 0.3)
	content_container.add_child(sep)

	# Stats block
	var stats_y := y_start + 130.0
	var stat_pairs := [
		["HP", str(data.max_hp), "MP", str(data.max_mp)],
		["ATK", str(data.atk), "DEF", str(data.def_stat)],
		["MATK", str(data.matk), "MDEF", str(data.mdef)],
		["AGI", str(data.agi), "", ""],
	]

	for row_i in stat_pairs.size():
		var row: Array = stat_pairs[row_i]
		var row_y := stats_y + row_i * 44.0

		# Left stat name
		var left_name := Label.new()
		left_name.text = row[0]
		left_name.position = Vector2(x_offset, row_y)
		left_name.custom_minimum_size = Vector2(70, 30)
		left_name.add_theme_font_size_override("font_size", 22)
		left_name.add_theme_color_override("font_color", DIM_COLOR)
		content_container.add_child(left_name)

		var left_val := Label.new()
		left_val.text = row[1]
		left_val.position = Vector2(x_offset + 75, row_y)
		left_val.custom_minimum_size = Vector2(80, 30)
		left_val.add_theme_font_size_override("font_size", 22)
		left_val.add_theme_color_override("font_color", TEXT_COLOR)
		content_container.add_child(left_val)

		# Right stat name (if exists)
		if row[2] != "":
			var right_name := Label.new()
			right_name.text = row[2]
			right_name.position = Vector2(x_offset + 200, row_y)
			right_name.custom_minimum_size = Vector2(70, 30)
			right_name.add_theme_font_size_override("font_size", 22)
			right_name.add_theme_color_override("font_color", DIM_COLOR)
			content_container.add_child(right_name)

			var right_val := Label.new()
			right_val.text = row[3]
			right_val.position = Vector2(x_offset + 275, row_y)
			right_val.custom_minimum_size = Vector2(80, 30)
			right_val.add_theme_font_size_override("font_size", 22)
			right_val.add_theme_color_override("font_color", TEXT_COLOR)
			content_container.add_child(right_val)

	# Character sprite on the right side
	sprite_anchor = Node2D.new()
	sprite_anchor.position = Vector2(content_panel.size.x - 250, 300)
	content_container.add_child(sprite_anchor)

	var sprite_name: String = data.class_id
	if data.gender == "F":
		sprite_name += "_f"
	current_sprite = UnitSprite.new()
	current_sprite.setup(data.color, sprite_name, EnumsClass.UnitSide.PARTY)
	current_sprite.position = Vector2(-54, -72)
	current_sprite.scale = Vector2(2.0, 2.0)
	sprite_anchor.add_child(current_sprite)

func _build_equipment_content() -> void:
	var header := Label.new()
	header.text = "Equipment"
	header.position = Vector2(30, 20)
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", GOLD)
	content_container.add_child(header)

	var slots := ["Weapon", "Armor", "Accessory"]
	for i in slots.size():
		var slot_label := Label.new()
		slot_label.text = slots[i] + ":"
		slot_label.position = Vector2(30, 80 + i * 50)
		slot_label.custom_minimum_size = Vector2(140, 30)
		slot_label.add_theme_font_size_override("font_size", 20)
		slot_label.add_theme_color_override("font_color", DIM_COLOR)
		content_container.add_child(slot_label)

		var val_label := Label.new()
		val_label.text = "---"
		val_label.position = Vector2(175, 80 + i * 50)
		val_label.add_theme_font_size_override("font_size", 20)
		val_label.add_theme_color_override("font_color", TEXT_COLOR)
		content_container.add_child(val_label)

	var note := Label.new()
	note.text = "Equipment system not yet available."
	note.position = Vector2(30, 260)
	note.add_theme_font_size_override("font_size", 16)
	note.add_theme_color_override("font_color", DIM_COLOR)
	content_container.add_child(note)

func _build_skills_content() -> void:
	var header := Label.new()
	header.text = "Skills"
	header.position = Vector2(30, 20)
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", GOLD)
	content_container.add_child(header)

	var note := Label.new()
	note.text = "No skills learned."
	note.position = Vector2(30, 80)
	note.add_theme_font_size_override("font_size", 20)
	note.add_theme_color_override("font_color", DIM_COLOR)
	content_container.add_child(note)

func _build_spells_content() -> void:
	var header := Label.new()
	header.text = "Spells"
	header.position = Vector2(30, 20)
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", GOLD)
	content_container.add_child(header)

	var note := Label.new()
	note.text = "No spells learned."
	note.position = Vector2(30, 80)
	note.add_theme_font_size_override("font_size", 20)
	note.add_theme_color_override("font_color", DIM_COLOR)
	content_container.add_child(note)

func _build_items_content() -> void:
	var header := Label.new()
	header.text = "Items"
	header.position = Vector2(30, 20)
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", GOLD)
	content_container.add_child(header)

	var note := Label.new()
	note.text = "No items."
	note.position = Vector2(30, 80)
	note.add_theme_font_size_override("font_size", 20)
	note.add_theme_color_override("font_color", DIM_COLOR)
	content_container.add_child(note)
