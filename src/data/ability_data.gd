class_name AbilityData
extends Resource

@export var ability_name: String = ""
@export var action_type: int = 0 # ActionType enum
@export var target_type: int = 0 # TargetSide enum
@export var mp_cost: int = 0
@export var power: int = 0
@export var speed_cost: int = 10 # Lower = faster. Defend=0, Attack=10, Magic=20, Skill=15
@export var description: String = ""
