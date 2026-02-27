extends Node

var current_phase: int = EnumsClass.BattlePhase.NONE
var round_number: int = 0
var party_members: Array = []
var enemies: Array = []
var current_member_index: int = 0
var party_actions: Array = [] # Actions chosen by player
var enemy_actions: Array = [] # Actions chosen by AI
var is_processing: bool = false
var active_stepping_unit: BattleUnit = null
var current_executing_index: int = -1

# Speed costs per action type (used when no AbilityData provides one)
const SPEED_ATTACK: int = 10
const SPEED_DEFEND: int = 0
const SPEED_MAGIC: int = 20
const SPEED_SKILL: int = 15
const SPEED_ITEM: int = 5

# Tactic costs (from shared tactical pool)
const HASTE_MP_COST: int = 5
const POWER_UP_AP_COST: int = 5
const SHIELD_AP_COST: int = 4
const HASTE_BONUS: int = 20

func initialize(p_party: Array, p_enemies: Array) -> void:
	party_members = p_party
	enemies = p_enemies
	Events.command_selected.connect(_on_command_selected)
	Events.command_cancelled.connect(_on_command_cancelled)
	Events.tactic_applied.connect(_on_tactic_applied)
	Events.tactics_finished.connect(_on_tactics_finished)
	Events.execute_cancelled.connect(_on_execute_cancelled)

func start_battle() -> void:
	GameLogger.log_battle("Battle started — %d party vs %d enemies" % [party_members.size(), enemies.size()])
	Events.battle_started.emit()
	_start_round()

func _start_round() -> void:
	round_number += 1
	_set_phase(EnumsClass.BattlePhase.ROUND_START)
	Events.round_started.emit(round_number)
	Events.message_queued.emit("Round " + str(round_number))
	GameManager.reset_tactical_resources()

	# Enemies pre-commit their actions immediately — they appear in queue right away
	enemy_actions.clear()
	for enemy in enemies:
		if enemy.is_dead:
			continue
		var action: Dictionary = enemy.pick_ai_action(party_members)
		if not action.is_empty():
			action["speed_cost"] = SPEED_ATTACK # Enemies always attack for now
			enemy_actions.append(action)

	# Show queue with just enemy actions
	_emit_queue_update()

	await get_tree().create_timer(0.5).timeout
	_start_command_select()

func _start_command_select() -> void:
	_set_phase(EnumsClass.BattlePhase.COMMAND_SELECT)
	party_actions.clear()
	current_member_index = 0
	_emit_queue_update()
	_prompt_next_member()

func _prompt_next_member() -> void:
	while current_member_index < party_members.size() and party_members[current_member_index].is_dead:
		current_member_index += 1

	if current_member_index >= party_members.size():
		_all_commands_ready()
		return

	var member: BattleUnit = party_members[current_member_index]
	active_stepping_unit = member

	await member.step_forward()

	Events.turn_started.emit(member)
	Events.show_command_menu.emit(member)

func _on_command_selected(unit: Node, action: Dictionary) -> void:
	if current_phase != EnumsClass.BattlePhase.COMMAND_SELECT:
		return

	# Assign speed cost based on action type
	action["speed_cost"] = _get_speed_cost(action)
	party_actions.append(action)

	Events.turn_ended.emit(unit)
	Events.hide_command_menu.emit()
	Events.hide_target_selector.emit()

	if active_stepping_unit and active_stepping_unit == unit:
		await active_stepping_unit.step_back()
		active_stepping_unit = null

	# Update queue with the new action included
	_emit_queue_update()

	current_member_index += 1
	_prompt_next_member()

func _on_command_cancelled(_unit: Node) -> void:
	if current_phase != EnumsClass.BattlePhase.COMMAND_SELECT:
		return
	if party_actions.is_empty():
		return

	Events.hide_command_menu.emit()
	Events.hide_target_selector.emit()

	if active_stepping_unit:
		await active_stepping_unit.step_back()
		active_stepping_unit = null

	party_actions.pop_back()
	current_member_index -= 1
	while current_member_index >= 0 and party_members[current_member_index].is_dead:
		current_member_index -= 1
	if current_member_index < 0:
		current_member_index = 0
		return

	_emit_queue_update()
	_prompt_next_member()

func _all_commands_ready() -> void:
	Events.all_commands_submitted.emit()
	_emit_queue_update()
	_set_phase(EnumsClass.BattlePhase.TACTICS)
	Events.show_tactics_menu.emit()

func _on_tactic_applied(tactic_name: String, target: Node) -> void:
	if current_phase != EnumsClass.BattlePhase.TACTICS:
		return

	var unit: BattleUnit = target as BattleUnit
	if unit == null or unit.is_dead:
		return

	match tactic_name:
		"Haste":
			if unit.speed_bonus > 0:
				return # Already hasted
			if not GameManager.spend_tactical_mp(HASTE_MP_COST):
				return
			unit.apply_haste(HASTE_BONUS)
			Events.message_queued.emit(unit.get_display_name() + " gains Haste!")
		"Power Up":
			if unit.is_powered_up:
				return # Already powered up
			if not GameManager.spend_tactical_ap(POWER_UP_AP_COST):
				return
			unit.apply_power_up()
			Events.message_queued.emit(unit.get_display_name() + " is Powered Up!")
		"Shield":
			if unit.is_shielded:
				return # Already shielded
			if not GameManager.spend_tactical_ap(SHIELD_AP_COST):
				return
			unit.apply_shield()
			Events.message_queued.emit(unit.get_display_name() + " raises a Shield!")

	_emit_queue_update()
	Events.play_sfx.emit("tactic_apply")

func _on_tactics_finished() -> void:
	if current_phase != EnumsClass.BattlePhase.TACTICS:
		return
	Events.hide_tactics_menu.emit()
	_start_commit()

func _on_execute_cancelled() -> void:
	if current_phase != EnumsClass.BattlePhase.TACTICS:
		return
	Events.hide_tactics_menu.emit()
	# Clear any buffs applied this tactics phase
	for member in party_members:
		member.clear_buffs()
	GameManager.reset_tactical_resources()
	_start_command_select()

func _get_speed_cost(action: Dictionary) -> int:
	# If the action has an ability with explicit speed_cost, use it
	if action.has("ability") and action["ability"] != null:
		var ability: AbilityData = action["ability"]
		return ability.speed_cost

	# Otherwise use default per action type
	match action["type"]:
		EnumsClass.ActionType.ATTACK:
			return SPEED_ATTACK
		EnumsClass.ActionType.DEFEND:
			return SPEED_DEFEND
		EnumsClass.ActionType.MAGIC:
			return SPEED_MAGIC
		EnumsClass.ActionType.SKILL:
			return SPEED_SKILL
		EnumsClass.ActionType.ITEM:
			return SPEED_ITEM
	return SPEED_ATTACK

func _calc_effective_speed(action: Dictionary) -> int:
	# Higher = acts first. AGI + speed_bonus minus speed_cost.
	var user: BattleUnit = action["user"]
	var cost: int = action.get("speed_cost", SPEED_ATTACK)
	return user.agi + user.speed_bonus - cost

func _get_sorted_actions() -> Array:
	var all_actions: Array = []
	all_actions.append_array(party_actions)
	all_actions.append_array(enemy_actions)
	all_actions.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _calc_effective_speed(a) > _calc_effective_speed(b)
	)
	return all_actions

func _emit_queue_update() -> void:
	var sorted := _get_sorted_actions()
	Events.queue_updated.emit(sorted, current_executing_index, round_number)

func _start_commit() -> void:
	_set_phase(EnumsClass.BattlePhase.COMMIT)
	is_processing = true

	var all_actions := _get_sorted_actions()

	Events.action_queue_ready.emit(all_actions)
	Events.show_turn_order.emit(all_actions)

	await get_tree().create_timer(0.3).timeout

	for i in all_actions.size():
		var action: Dictionary = all_actions[i]
		if action["user"].is_dead:
			continue
		if action.has("target") and action["target"] != null and action["target"].is_dead:
			var new_target := _find_retarget(action)
			if new_target == null:
				continue
			action["target"] = new_target

		current_executing_index = i
		_emit_queue_update()
		Events.queue_highlight.emit(action["user"])
		Events.action_started.emit(action)
		GameLogger.log_turns("%s executes %s" % [action["user"].get_display_name(), EnumsClass.ActionType.keys()[action["type"]]])
		await _execute_action(action)
		Events.action_finished.emit(action)

		if _check_battle_end():
			return

		await get_tree().create_timer(0.2).timeout

	current_executing_index = -1
	Events.hide_turn_order.emit()
	is_processing = false
	_end_round()

func _execute_action(action: Dictionary) -> void:
	var user: BattleUnit = action["user"]
	var action_type: int = action["type"]

	match action_type:
		EnumsClass.ActionType.ATTACK:
			await user.step_forward()
			var target: BattleUnit = action["target"]
			var damage := DamageCalculator.calculate_physical(user, target)
			var actual := target.take_damage(damage)
			Events.damage_dealt.emit(target, actual, false)
			Events.message_queued.emit(user.get_display_name() + " attacks " + target.get_display_name() + "! " + str(actual) + " damage!")
			await get_tree().create_timer(0.4).timeout
			await user.step_back()

		EnumsClass.ActionType.DEFEND:
			user.set_defending(true)
			Events.message_queued.emit(user.get_display_name() + " defends!")
			await get_tree().create_timer(0.3).timeout

		EnumsClass.ActionType.MAGIC:
			await user.step_forward()
			var target: BattleUnit = action["target"]
			var ability: AbilityData = action["ability"]
			if ability and user.use_mp(ability.mp_cost):
				if ability.target_type == EnumsClass.TargetSide.SELF and ability.power == 0:
					# Barrier-type: apply shield to caster
					user.apply_shield()
					Events.message_queued.emit(user.get_display_name() + " casts " + ability.ability_name + "! Shield raised!")
					GameLogger.log_battle("%s casts %s → shield applied" % [user.get_display_name(), ability.ability_name])
				elif ability.target_type == EnumsClass.TargetSide.ALLY:
					# Healing spell
					var heal_power := DamageCalculator.calculate_magic(user, target, ability.power)
					var actual := target.heal(heal_power)
					Events.healing_done.emit(target, actual)
					Events.message_queued.emit(user.get_display_name() + " casts " + ability.ability_name + "! " + target.get_display_name() + " recovers " + str(actual) + " HP!")
					GameLogger.log_battle("%s casts %s → %s healed %d HP" % [user.get_display_name(), ability.ability_name, target.get_display_name(), actual])
				else:
					# Damage spell (ENEMY target)
					var damage := DamageCalculator.calculate_magic(user, target, ability.power)
					var actual := target.take_damage(damage)
					Events.damage_dealt.emit(target, actual, false)
					Events.message_queued.emit(user.get_display_name() + " casts " + ability.ability_name + "! " + str(actual) + " damage!")
			else:
				Events.message_queued.emit(user.get_display_name() + " lacks MP!")
			await get_tree().create_timer(0.4).timeout
			await user.step_back()

		EnumsClass.ActionType.SKILL:
			await user.step_forward()
			var target: BattleUnit = action["target"]
			var ability: AbilityData = action["ability"]
			if ability and user.use_mp(ability.mp_cost):
				var damage := DamageCalculator.calculate_skill(user, target, ability.power)
				var actual := target.take_damage(damage)
				Events.damage_dealt.emit(target, actual, false)
				Events.message_queued.emit(user.get_display_name() + " uses " + ability.ability_name + "! " + str(actual) + " damage!")
			else:
				Events.message_queued.emit(user.get_display_name() + " lacks MP!")
			await get_tree().create_timer(0.4).timeout
			await user.step_back()

func _find_retarget(action: Dictionary) -> BattleUnit:
	var user: BattleUnit = action["user"]
	# Check if this is a self-targeted ability — no retarget needed
	var ability = action.get("ability")
	if ability is AbilityData and ability.target_type == EnumsClass.TargetSide.SELF:
		return user if not user.is_dead else null
	# Check if this is an ally-targeted ability — retarget to another ally
	if ability is AbilityData and ability.target_type == EnumsClass.TargetSide.ALLY:
		var pool: Array = party_members if user.unit_side == EnumsClass.UnitSide.PARTY else enemies
		var alive := pool.filter(func(u: BattleUnit) -> bool: return not u.is_dead)
		if alive.is_empty():
			return null
		return alive[randi() % alive.size()]
	# Default: retarget to opposite side
	var pool: Array = []
	if user.unit_side == EnumsClass.UnitSide.PARTY:
		pool = enemies
	else:
		pool = party_members
	var alive := pool.filter(func(u: BattleUnit) -> bool: return not u.is_dead)
	if alive.is_empty():
		return null
	return alive[randi() % alive.size()]

func _end_round() -> void:
	_set_phase(EnumsClass.BattlePhase.ROUND_END)

	for member in party_members:
		member.is_defending = false
		member.clear_buffs()
	for enemy in enemies:
		enemy.is_defending = false
		enemy.clear_buffs()

	Events.round_ended.emit(round_number)

	if not _check_battle_end():
		await get_tree().create_timer(0.3).timeout
		_start_round()

func _check_battle_end() -> bool:
	var party_alive := party_members.filter(func(u: BattleUnit) -> bool: return not u.is_dead)
	var enemies_alive := enemies.filter(func(u: BattleUnit) -> bool: return not u.is_dead)

	if enemies_alive.is_empty():
		_set_phase(EnumsClass.BattlePhase.BATTLE_OVER)
		Events.message_queued.emit("Victory!")
		Events.battle_won.emit(round_number)
		for enemy in enemies:
			if enemy.is_dead:
				Events.enemy_defeated.emit(enemy.get_display_name())
		Events.battle_ended.emit(EnumsClass.BattleResult.VICTORY)
		return true

	if party_alive.is_empty():
		_set_phase(EnumsClass.BattlePhase.BATTLE_OVER)
		Events.message_queued.emit("Defeat...")
		Events.battle_ended.emit(EnumsClass.BattleResult.DEFEAT)
		return true

	return false

func _set_phase(phase: int) -> void:
	current_phase = phase
	GameLogger.log_turns("Phase → %s" % EnumsClass.BattlePhase.keys()[phase])
	Events.phase_changed.emit(phase)
