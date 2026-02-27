extends Node

## Lightweight logging utility. Each category checks its DEBUG_* flag before printing.

static func log_battle(msg: String) -> void:
	if EnumsClass.DEBUG_BATTLE:
		print("[BATTLE] " + msg)

static func log_turns(msg: String) -> void:
	if EnumsClass.DEBUG_TURNS:
		print("[TURNS] " + msg)

static func log_damage(msg: String) -> void:
	if EnumsClass.DEBUG_DAMAGE:
		print("[DAMAGE] " + msg)

static func log_encounters(msg: String) -> void:
	if EnumsClass.DEBUG_ENCOUNTERS:
		print("[ENCOUNTERS] " + msg)

static func log_ui(msg: String) -> void:
	if EnumsClass.DEBUG_UI:
		print("[UI] " + msg)

static func log_info(msg: String) -> void:
	print("[INFO] " + msg)

static func log_error(msg: String) -> void:
	printerr("[ERROR] " + msg)
