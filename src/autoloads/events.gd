extends Node

# === Battle Flow ===
signal battle_started()
signal battle_ended(result: int) # BattleResult
signal round_started(round_number: int)
signal round_ended(round_number: int)
signal phase_changed(new_phase: int) # BattlePhase

# === Turn / Command ===
signal turn_started(unit: Node)
signal turn_ended(unit: Node)
signal command_selected(unit: Node, action: Dictionary)
signal command_cancelled(unit: Node)
signal all_commands_submitted()
signal action_queue_ready(actions: Array)

# === Action Execution ===
signal action_started(action: Dictionary)
signal action_finished(action: Dictionary)
signal step_forward_started(unit: Node)
signal step_forward_finished(unit: Node)
signal step_back_started(unit: Node)
signal step_back_finished(unit: Node)

# === Damage / HP ===
signal damage_dealt(target: Node, amount: int, is_critical: bool)
signal healing_done(target: Node, amount: int)
signal unit_hp_changed(unit: Node, new_hp: int, max_hp: int)
signal unit_mp_changed(unit: Node, new_mp: int, max_mp: int)
signal unit_defending(unit: Node)
signal unit_died(unit: Node)

# === UI ===
signal show_command_menu(unit: Node)
signal hide_command_menu()
signal show_target_selector(side: int, unit: Node) # TargetSide
signal hide_target_selector()
signal target_changed(target: Node)
signal target_confirmed(target: Node)
signal message_queued(text: String)
signal message_display_finished()
signal show_turn_order(actions: Array)
signal hide_turn_order()
signal queue_updated(sorted_actions: Array, current_index: int, round_number: int)
signal queue_highlight(unit: Node)
signal show_tactics_menu()
signal hide_tactics_menu()
signal tactic_applied(tactic_name: String, target: Node)
signal tactics_finished()
signal execute_cancelled()
signal tactical_resources_changed(mp: int, max_mp: int, ap: int, max_ap: int)

# === Audio ===
signal play_sfx(sfx_name: String)
signal play_music(music_name: String)
signal stop_music()

# === Achievement ===
signal achievement_unlocked(achievement_id: String)
signal enemy_defeated(enemy_name: String)
signal battle_won(rounds: int)

# === Menu ===
signal menu_opened()
signal menu_closed()

# === Scene / Overworld ===
signal scene_transition_requested(scene_path: String)
signal return_to_overworld()
signal player_moved(tile_pos: Vector2i)
signal encounter_triggered(encounter_data: Array)

# === Town ===
signal town_entered(town_id: String)
signal town_exited(town_id: String)
signal npc_interaction_started(npc_data: Dictionary)
signal npc_interaction_ended()
signal dialogue_advanced()
signal town_entry_prompt_show(town_name: String)
signal town_entry_prompt_hide()
