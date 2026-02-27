extends Node

enum InputMethod { KEYBOARD, CONTROLLER }

var current_method: InputMethod = InputMethod.KEYBOARD
var battle_speed_4x: bool = false
var _rt_was_pressed: bool = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		if current_method != InputMethod.KEYBOARD:
			current_method = InputMethod.KEYBOARD
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event is InputEventJoypadMotion and abs(event.axis_value) < 0.5:
			# Check RT release
			if event.axis == JOY_AXIS_TRIGGER_RIGHT:
				_rt_was_pressed = false
			return
		if current_method != InputMethod.CONTROLLER:
			current_method = InputMethod.CONTROLLER

	# RT toggle: 2x battle speed
	if event is InputEventJoypadMotion and event.axis == JOY_AXIS_TRIGGER_RIGHT:
		if event.axis_value > 0.5 and not _rt_was_pressed:
			_rt_was_pressed = true
			_toggle_battle_speed()
		elif event.axis_value <= 0.5:
			_rt_was_pressed = false

func _toggle_battle_speed() -> void:
	battle_speed_4x = not battle_speed_4x
	Engine.time_scale = 4.0 if battle_speed_4x else 1.0
	Events.message_queued.emit("Battle Speed: " + ("4x" if battle_speed_4x else "1x"))

func is_controller() -> bool:
	return current_method == InputMethod.CONTROLLER

func is_keyboard() -> bool:
	return current_method == InputMethod.KEYBOARD
