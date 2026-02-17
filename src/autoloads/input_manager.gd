extends Node

enum InputMethod { KEYBOARD, CONTROLLER }

var current_method: InputMethod = InputMethod.KEYBOARD

func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		if current_method != InputMethod.KEYBOARD:
			current_method = InputMethod.KEYBOARD
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event is InputEventJoypadMotion and abs(event.axis_value) < 0.5:
			return
		if current_method != InputMethod.CONTROLLER:
			current_method = InputMethod.CONTROLLER

func is_controller() -> bool:
	return current_method == InputMethod.CONTROLLER

func is_keyboard() -> bool:
	return current_method == InputMethod.KEYBOARD
