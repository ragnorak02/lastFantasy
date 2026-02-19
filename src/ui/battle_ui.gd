class_name BattleUI
extends Control

var party_members: Array = []
var enemies: Array = []
var action_resolver: Node = null

var command_menu: Node = null # CommandMenu
var target_selector: Node = null # TargetSelector
var battle_message: BattleMessage = null
var queue_box: QueueBox = null
var tactics_menu: TacticsMenu = null
var controls_bar: ControlsBar = null

func initialize(p_party: Array, p_enemies: Array, p_resolver: Node) -> void:
	party_members = p_party
	enemies = p_enemies
	action_resolver = p_resolver
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func _build_ui() -> void:
	# Battle message — top center
	battle_message = BattleMessage.new()
	battle_message.position = Vector2(660, 30)
	add_child(battle_message)
	battle_message.initialize()

	# Queue box — top right
	queue_box = QueueBox.new()
	queue_box.position = Vector2(1760, 20)
	add_child(queue_box)
	queue_box.initialize()

	# Command menu — bottom right
	var CommandMenuScript = preload("res://src/ui/command_menu.gd")
	command_menu = CommandMenuScript.new()
	command_menu.position = Vector2(1350, 700)
	add_child(command_menu)
	command_menu.initialize(party_members, enemies, action_resolver)

	# Target selector — overlays on units
	var TargetSelectorScript = preload("res://src/ui/target_selector.gd")
	target_selector = TargetSelectorScript.new()
	add_child(target_selector)
	target_selector.initialize(enemies, party_members)

	# Tactics menu — bottom-right near command menu area
	tactics_menu = TacticsMenu.new()
	tactics_menu.position = Vector2(1350, 650)
	add_child(tactics_menu)
	tactics_menu.initialize(party_members, enemies)

	# Controls bar — bottom letterbox (always visible)
	controls_bar = ControlsBar.new()
	controls_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	controls_bar.position = Vector2(0, 1040)
	controls_bar.size = Vector2(1920, 40)
	add_child(controls_bar)
	controls_bar.initialize()
