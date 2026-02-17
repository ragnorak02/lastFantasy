# Last Fantasy — Architecture & Development Guide

## Overview
2D turn-based JRPG battle prototype (FF6-style) built in Godot 4.6. Phase 1 focuses on a complete battle loop: party vs enemy encounter with command selection, agility-sorted execution, damage calculation, and win/lose conditions.

## Project Structure
```
lastFantasy/
├── project.godot              # Godot config, autoloads, input mappings, 1920x1080
├── icon.svg                   # Project icon
├── default_bus_layout.tres    # Audio buses: Master, Music, SFX
├── game.config.json           # Studio OS launcher integration
│
├── src/
│   ├── autoloads/             # Global singletons (load order matters)
│   │   ├── enums.gd           # BattlePhase, ActionType, TargetSide, UnitSide, BattleResult
│   │   ├── events.gd          # Signal bus (~30 signals)
│   │   ├── game_manager.gd    # Global state, party data
│   │   ├── input_manager.gd   # Keyboard vs controller detection
│   │   ├── audio_manager.gd   # SFX pool + music hooks
│   │   └── achievement_manager.gd # Stub achievement listener
│   │
│   ├── battle/                # Core battle logic
│   │   ├── battle_manager.gd  # Scene root: spawns units, wires systems
│   │   ├── turn_manager.gd    # State machine: ROUND_START → COMMAND_SELECT → TACTICS → COMMIT → ROUND_END
│   │   ├── action_resolver.gd # Builds action dictionaries from player input
│   │   ├── battle_unit.gd     # Base class: HP, MP, stats, damage, animations
│   │   ├── party_member.gd    # Extends BattleUnit: CharacterData, party_index
│   │   ├── enemy_unit.gd      # Extends BattleUnit: EnemyData, random-target AI
│   │   ├── damage_calculator.gd # Static: ATK - DEF/2, ±12% variance, power_up 2×, shield/defend halves
│   │   ├── party_generator.gd # Creates party from .tres or GameManager data
│   │   └── enemy_generator.gd # Creates encounter from .tres or GameManager data
│   │
│   ├── ui/                    # All UI built programmatically
│   │   ├── battle_ui.gd       # Master UI: creates and positions all sub-panels
│   │   ├── command_menu.gd    # JRPG command box: Attack, Magic(dim), Skill(dim), Defend
│   │   ├── party_status_panel.gd # Right side: name + HP/MP bars × 4
│   │   ├── enemy_status_panel.gd # Left side: name + HP bar per enemy
│   │   ├── target_selector.gd # Pulsing gold arrow, Left/Right/Up/Down to switch
│   │   ├── battle_message.gd  # Top-center queued message display
│   │   ├── tactics_menu.gd    # Tactics phase: Haste/Power Up/Shield + Execute button
│   │   └── turn_order_display.gd # Bottom: shows execution order during commit
│   │
│   ├── data/                  # Resource scripts
│   │   ├── character_data.gd  # name, HP, MP, ATK, DEF, MATK, MDEF, AGI, color
│   │   ├── enemy_data.gd      # name, HP, ATK, DEF, MDEF, AGI, color, rewards
│   │   └── ability_data.gd    # name, type, target_type, mp_cost, power
│   │
│   ├── scenes/
│   │   └── battle_scene.tscn  # Main scene: BattleManager + UnitContainer + UILayer
│   │
│   └── tests/
│       └── test_runner.gd     # Headless tests → JSON stdout
│
├── data/                      # .tres resource instances
│   ├── party/                 # warrior, mage, healer, thief
│   ├── enemies/               # goblin, slime, skeleton, dark_knight
│   └── abilities/             # attack, defend, fire, power_strike
│
├── assets/                    # Placeholder dirs for sprites/audio
│   ├── sprites/{party,enemies,ui}/
│   └── audio/{music,sfx}/
│
└── tests/
    └── run-tests.bat          # Studio OS test contract launcher
```

## Architecture

### Autoload Order
1. Enums — shared enums, no dependencies
2. Events — signal bus for all cross-system communication
3. GameManager — global state (party data, encounter data, battle results)
4. InputManager — keyboard/controller detection
5. AudioManager — SFX pool (8 players) + music player
6. AchievementManager — stub that listens for battle events

### Event Bus Pattern
All cross-system communication goes through the `Events` autoload. ~30 signals covering:
- Battle flow (started, ended, round start/end, phase changes)
- Turn/command (turn started/ended, command selected/cancelled)
- Action execution (started, finished, step forward/back)
- Damage/HP (damage dealt, healing, HP/MP changed, unit died)
- UI (show/hide menus, target selection, messages)
- Audio (play SFX/music)
- Achievements (unlocked, enemy defeated, battle won)

### Battle Flow State Machine
```
ROUND_START → COMMAND_SELECT → TACTICS → COMMIT → ROUND_END → loop or BATTLE_OVER
```
1. **ROUND_START**: Increment round, enemies pre-commit AI actions (random target attack)
2. **COMMAND_SELECT**: Sequential per party member — step forward, show command menu, pick action+target. Cancel goes back to previous member.
3. **TACTICS**: Player can spend up to 3 tactical buffs (Haste +20 AGI, Power Up 2× damage, Shield 50% reduction). Cost deducted from target ally's AP/MP. Queue reorders live. "Execute!" or Esc to redo commands.
4. **COMMIT**: Merge party+enemy actions, sort by AGI+speed_bonus (highest first), execute with step animations, damage, death checks. Dead target retargeting.
5. **ROUND_END**: Clear defend flags + all buffs, check win/lose, loop or end.

### Damage Formula
```
base = max(1, ATK - DEF/2)
variance = randi_range(-base/8, base/8)  # ~±12%
final = max(1, base + variance)
if powered_up: final *= 2 (then clear flag)
--- on take_damage ---
if shielded: actual = max(1, actual / 2)
if defending: actual = max(1, actual / 2)
```

### Action Dictionary
```gdscript
{"type": ActionType, "user": BattleUnit, "target": BattleUnit, "ability": AbilityData or null}
```

### Unit Positions (1920×1080)
- Party (right): (1400,220), (1450,380), (1400,540), (1450,700)
- Enemies (left): (350,280), (300,440), (350,600), (300,760)
- Step forward: ±80px toward center

### Input
| Action | Keyboard | Controller |
|--------|----------|------------|
| Navigate | Arrows | D-pad + Left Stick |
| Confirm | Enter/Space | A button |
| Cancel | Escape/Backspace | B button |

## Conventions
- All UI built programmatically — no .tscn UI layouts
- Dark fantasy theme: near-black backgrounds, gold borders (#f0c850), cream text
- IIFE-like pattern: systems are self-contained scripts with clear initialize() entry points
- Event bus for all cross-system communication (no direct references between systems)

## Completion Checklist
- [x] Project skeleton (project.godot, autoloads, input mappings)
- [x] Enums and Event Bus
- [x] Core autoloads (GameManager, InputManager, AudioManager, AchievementManager)
- [x] Data resources (CharacterData, EnemyData, AbilityData)
- [x] .tres files (4 party, 4 enemies, 4 abilities)
- [x] Battle units (BattleUnit, PartyMember, EnemyUnit)
- [x] Damage calculator, party/enemy generators
- [x] Turn manager state machine
- [x] Action resolver
- [x] Battle manager (scene root)
- [x] Battle scene .tscn
- [x] Party status panel (HP/MP bars)
- [x] Enemy status panel
- [x] Battle message system
- [x] Command menu (Attack, Defend, Magic/Skill dimmed)
- [x] Target selector (gold pulsing arrow)
- [x] Turn order display
- [x] Tactics phase (Haste, Power Up, Shield — pre-execution buff layer)
- [x] Test runner + Studio OS integration
- [ ] Sprite artwork (currently colored rectangles)
- [ ] Audio assets (SFX + music)
- [ ] Magic/Skill system (currently dimmed stubs)
- [ ] Item system
- [ ] Multi-encounter/dungeon flow
- [ ] Save/load
