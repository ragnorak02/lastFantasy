extends Node2D

var party_members: Array[PartyMember] = []
var enemies: Array[EnemyUnit] = []
var turn_manager: Node = null
var action_resolver: Node = null
var battle_ui: Node = null

@onready var bg_layer: CanvasLayer = $BGLayer
@onready var unit_container: Node2D = $UnitContainer
@onready var ui_layer: CanvasLayer = $UILayer

func _ready() -> void:
	_setup_background()
	_spawn_units()
	_setup_systems()
	_setup_ui()

	# Start battle after a brief delay
	await get_tree().create_timer(0.5).timeout
	turn_manager.start_battle()

func _setup_background() -> void:
	# Dark background on BGLayer (behind everything)
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.12, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.size = Vector2(1920, 1080)
	bg_layer.add_child(bg)

	# Ground area
	var ground := ColorRect.new()
	ground.color = Color(0.12, 0.1, 0.18, 1.0)
	ground.position = Vector2(0, 750)
	ground.size = Vector2(1920, 330)
	ground.z_index = -5
	unit_container.add_child(ground)

	# Subtle horizon line
	var horizon := ColorRect.new()
	horizon.color = Color(0.18, 0.15, 0.25, 0.6)
	horizon.position = Vector2(0, 745)
	horizon.size = Vector2(1920, 3)
	horizon.z_index = -4
	unit_container.add_child(horizon)

func _spawn_units() -> void:
	if GameManager.party_data.is_empty():
		party_members = PartyGenerator.create_default_party(unit_container)
	else:
		party_members = PartyGenerator.create_from_data(GameManager.party_data, unit_container)

	if GameManager.current_encounter.is_empty():
		enemies = EnemyGenerator.create_default_encounter(unit_container)
	else:
		enemies = EnemyGenerator.create_from_data(GameManager.current_encounter, unit_container)

func _setup_systems() -> void:
	turn_manager = preload("res://src/battle/turn_manager.gd").new()
	turn_manager.name = "TurnManager"
	turn_manager.add_to_group("turn_manager")
	add_child(turn_manager)
	turn_manager.initialize(party_members, enemies)

	action_resolver = preload("res://src/battle/action_resolver.gd").new()
	action_resolver.name = "ActionResolver"
	add_child(action_resolver)

func _setup_ui() -> void:
	var BattleUIScript = preload("res://src/ui/battle_ui.gd")
	battle_ui = BattleUIScript.new()
	battle_ui.name = "BattleUI"
	ui_layer.add_child(battle_ui)
	battle_ui.initialize(party_members, enemies, action_resolver)
