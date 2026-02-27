class_name ControlsBar
extends PanelContainer

var controls_label: Label = null
var current_phase: int = EnumsClass.BattlePhase.NONE

func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.025, 0.06, 0.95)
	style.border_color = Color(0.94, 0.78, 0.31, 0.4)
	style.border_width_top = 1
	style.border_width_bottom = 0
	style.border_width_left = 0
	style.border_width_right = 0
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	add_theme_stylebox_override("panel", style)

func initialize() -> void:
	_build_ui()
	Events.phase_changed.connect(_on_phase_changed)
	Events.show_target_selector.connect(_on_target_mode)
	Events.hide_target_selector.connect(_on_target_mode_end)
	_update_text()

var _in_target_mode: bool = false

func _build_ui() -> void:
	controls_label = Label.new()
	controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls_label.add_theme_font_size_override("font_size", 13)
	controls_label.add_theme_color_override("font_color", Color(0.65, 0.62, 0.55))
	controls_label.custom_minimum_size = Vector2(1920, 0)
	add_child(controls_label)

func _on_phase_changed(new_phase: int) -> void:
	current_phase = new_phase
	_in_target_mode = false
	_update_text()

func _on_target_mode(_side: int, _unit: Node) -> void:
	_in_target_mode = true
	_update_text()

func _on_target_mode_end() -> void:
	_in_target_mode = false
	_update_text()

func _process(_delta: float) -> void:
	_update_text()

func _update_text() -> void:
	if controls_label == null:
		return

	var kb: String = ""
	var gp: String = ""

	if _in_target_mode and current_phase == EnumsClass.BattlePhase.TACTICS:
		kb = "[Arrows] Select Ally    [Enter] Apply Tactic    [Esc] Cancel"
		gp = "[D-Pad] Select Ally    (A) Apply Tactic    (B) Cancel"
	elif _in_target_mode:
		kb = "[Arrows] Select Target    [Enter] Confirm    [Esc] Back"
		gp = "[D-Pad] Select Target    (A) Confirm    (B) Back"
	elif current_phase == EnumsClass.BattlePhase.TACTICS:
		kb = "[Up/Down] Select Tactic    [Enter] Apply    [Esc] Redo    [Space] Execute!"
		gp = "[D-Pad] Select Tactic    (A) Apply    (B) Redo    (X) Execute!"
	elif current_phase == EnumsClass.BattlePhase.COMMAND_SELECT:
		kb = "[Up/Down] Navigate    [Enter] Select    [Esc] Cancel"
		gp = "[D-Pad] Navigate    (A) Select    (B) Cancel"
	elif current_phase == EnumsClass.BattlePhase.COMMIT:
		kb = "Executing actions..."
		gp = "Executing actions..."
	elif current_phase == EnumsClass.BattlePhase.BATTLE_OVER:
		kb = "Battle Complete"
		gp = "Battle Complete"
	else:
		kb = "Waiting..."
		gp = "Waiting..."

	var speed_hint := "  [4x]" if InputManager.battle_speed_4x else ""
	controls_label.text = "KB/M: " + kb + "        Controller: " + gp + "    (RT) Speed" + speed_hint
