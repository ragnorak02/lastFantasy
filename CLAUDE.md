# Last Fantasy — Architecture & Development Guide

## Overview
2D turn-based JRPG (FF6-style) built in Godot 4.6. Full game flow from splash screen through party creation, overworld exploration with random encounters, into a complete battle loop with command selection, agility-sorted execution, and win/lose conditions. After battle, returns to overworld.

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
│   │   ├── enums.gd           # BattlePhase, ActionType, TargetSide, UnitSide, BattleResult, GameScene, TileType
│   │   ├── events.gd          # Signal bus (~35 signals)
│   │   ├── game_manager.gd    # Global state, party data, overworld position, scene transitions
│   │   ├── input_manager.gd   # Keyboard vs controller detection
│   │   ├── audio_manager.gd   # SFX pool + music hooks
│   │   └── achievement_manager.gd # Stub achievement listener
│   │
│   ├── battle/                # Core battle logic
│   │   ├── battle_manager.gd  # Scene root: spawns units, wires systems
│   │   ├── turn_manager.gd    # State machine: ROUND_START → COMMAND_SELECT → TACTICS → COMMIT → ROUND_END
│   │   ├── action_resolver.gd # Builds action dictionaries from player input
│   │   ├── battle_unit.gd     # Base class: HP, MP, stats, damage, animations, UnitSprite
│   │   ├── party_member.gd    # Extends BattleUnit: CharacterData, party_index
│   │   ├── enemy_unit.gd      # Extends BattleUnit: EnemyData, random-target AI
│   │   ├── damage_calculator.gd # Static: ATK - DEF/2, ±12% variance, power_up 2×, shield/defend halves
│   │   ├── party_generator.gd # Creates party from .tres or GameManager data
│   │   └── enemy_generator.gd # Creates encounter from .tres or GameManager data
│   │
│   ├── overworld/             # Tile-based overworld exploration
│   │   ├── overworld_manager.gd       # Scene root: builds tilemap, spawns player, camera, encounter system
│   │   ├── overworld_player.gd        # Tile-to-tile movement with smooth interpolation, step counting
│   │   ├── overworld_map_data.gd      # Static 60×40 tile map with towns, forests, mountains, caves, lake, roads
│   │   ├── overworld_tileset_builder.gd # Builds TileSet programmatically (8 tile types, dark fantasy palette)
│   │   ├── overworld_character_sprite.gd # 24×32 top-down character sprite with idle bob
│   │   └── encounter_system.gd        # Random encounters on grass tiles (8-25 step threshold)
│   │
│   ├── ui/                    # All UI built programmatically
│   │   ├── splash_screen.gd   # "LAST FANTASY" title fade-in, press any key to continue
│   │   ├── main_menu.gd       # New Game / Continue / Options / Exit with arrow navigation
│   │   ├── party_creation.gd  # 4-slot party builder: 8 classes × 2 genders, stat preview, GO button
│   │   ├── unit_sprite.gd     # Programmatic _draw() silhouettes for all 8 classes (M/F variants)
│   │   ├── battle_ui.gd       # Master UI: creates and positions all battle sub-panels
│   │   ├── command_menu.gd    # JRPG command box: Attack, Magic(dim), Skill(dim), Defend
│   │   ├── party_status_panel.gd # Right side: name + HP/MP bars × 4
│   │   ├── enemy_status_panel.gd # Left side: name + HP bar per enemy
│   │   ├── target_selector.gd # Pulsing gold arrow, Left/Right/Up/Down to switch
│   │   ├── battle_message.gd  # Top-center queued message display
│   │   ├── tactics_menu.gd    # Tactics phase: Haste/Power Up/Shield + Execute button
│   │   ├── queue_box.gd       # Action queue display during tactics/commit
│   │   ├── controls_bar.gd    # Context-sensitive controls hint bar
│   │   ├── confirm_prompt.gd  # Simple confirmation prompt
│   │   └── turn_order_display.gd # Bottom: shows execution order during commit
│   │
│   ├── data/                  # Resource scripts
│   │   ├── character_data.gd  # name, HP, MP, ATK, DEF, MATK, MDEF, AGI, color, gender, class_id
│   │   ├── enemy_data.gd      # name, HP, ATK, DEF, MDEF, AGI, color, rewards
│   │   └── ability_data.gd    # name, type, target_type, mp_cost, power
│   │
│   ├── scenes/
│   │   ├── splash_scene.tscn         # Entry point → SplashScreen
│   │   ├── main_menu_scene.tscn      # Main menu → MainMenu
│   │   ├── party_creation_scene.tscn # Party builder → PartyCreation
│   │   ├── overworld_scene.tscn      # Overworld → OverworldManager
│   │   └── battle_scene.tscn         # Battle → BattleManager + UnitContainer + UILayer
│   │
│   └── tests/
│       └── test_runner.gd     # Headless tests → JSON stdout
│
├── data/                      # .tres resource instances
│   ├── party/                 # 8 classes × 2 genders = 16 .tres + 4 legacy originals
│   │   ├── warrior_m.tres, warrior_f.tres
│   │   ├── mage_m.tres, mage_f.tres
│   │   ├── healer_m.tres, healer_f.tres
│   │   ├── thief_m.tres, thief_f.tres
│   │   ├── ranger_m.tres, ranger_f.tres
│   │   ├── knight_m.tres, knight_f.tres
│   │   ├── monk_m.tres, monk_f.tres
│   │   ├── bard_m.tres, bard_f.tres
│   │   └── warrior.tres, mage.tres, healer.tres, thief.tres  # legacy originals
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

### Scene Flow
```
splash_scene → main_menu_scene → party_creation_scene → overworld_scene ⇄ battle_scene
```
- **Splash**: Title fade-in, any key advances to main menu
- **Main Menu**: New Game / Continue (disabled w/o save) / Options (stub) / Exit
- **Party Creation**: Pick 4 classes from 8 (warrior, mage, healer, thief, ranger, knight, monk, bard), toggle M/F gender, view stats, then "BEGIN ADVENTURE" → loads .tres into GameManager
- **Overworld**: Tile-based exploration, camera follows player, random encounters on grass, step counter UI
- **Battle**: Full JRPG battle loop; after battle ends, auto-returns to overworld after 2s delay

### Autoload Order
1. Enums — shared enums (BattlePhase, ActionType, TargetSide, UnitSide, BattleResult, GameScene, TileType)
2. Events — signal bus for all cross-system communication
3. GameManager — global state (party data, encounter data, battle results, overworld position)
4. InputManager — keyboard/controller detection
5. AudioManager — SFX pool (8 players) + music player
6. AchievementManager — stub that listens for battle events

### Event Bus Pattern
All cross-system communication goes through the `Events` autoload. ~35 signals covering:
- Battle flow (started, ended, round start/end, phase changes)
- Turn/command (turn started/ended, command selected/cancelled)
- Action execution (started, finished, step forward/back)
- Damage/HP (damage dealt, healing, HP/MP changed, unit died)
- UI (show/hide menus, target selection, messages, tactics)
- Audio (play SFX/music)
- Achievements (unlocked, enemy defeated, battle won)
- Scene/Overworld (scene_transition_requested, return_to_overworld, player_moved, encounter_triggered)

### Battle Flow State Machine
```
ROUND_START → COMMAND_SELECT → TACTICS → COMMIT → ROUND_END → loop or BATTLE_OVER
```
1. **ROUND_START**: Increment round, enemies pre-commit AI actions (random target attack)
2. **COMMAND_SELECT**: Sequential per party member — step forward, show command menu, pick action+target. Cancel goes back to previous member.
3. **TACTICS**: Player can spend up to 3 tactical buffs (Haste +20 AGI, Power Up 2× damage, Shield 50% reduction). Cost deducted from shared tactical MP/AP pool. Queue reorders live. "Execute!" or Esc to redo commands.
4. **COMMIT**: Merge party+enemy actions, sort by AGI+speed_bonus (highest first), execute with step animations, damage, death checks. Dead target retargeting.
5. **ROUND_END**: Clear defend flags + all buffs, check win/lose, loop or end.

### Overworld System
- **Map**: 60×40 tiles (32px each), procedurally generated with mountains, forests, lakes, roads, 2 towns, 1 cave
- **Movement**: Tile-to-tile with smooth tween interpolation, collides with water/tree/mountain
- **Encounters**: Grass tiles trigger random encounters after 8-25 steps. 7 encounter tables (easy/medium/hard enemy combos). Screen flash transition to battle.
- **Camera**: 2× zoom, position smoothing, limited to map bounds
- **Return**: After battle ends, GameManager auto-returns to overworld, player position preserved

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

### Unit Positions (Battle, 1920×1080)
- Party (right): (1400,220), (1450,380), (1400,540), (1450,700)
- Enemies (left): (350,280), (300,440), (350,600), (300,760)
- Step forward: ±80px toward center

### Input
| Action | Keyboard | Controller |
|--------|----------|------------|
| Navigate | Arrows | D-pad + Left Stick |
| Confirm | Enter/Space | A button |
| Cancel | Escape/Backspace | B button |
| Toggle Gender (party creation) | Tab | Y button |

### Party Classes (8)
| Class | Archetype | Key Stats |
|-------|-----------|-----------|
| Warrior | Tank/DPS | High HP, ATK, DEF |
| Mage | Magic DPS | High MATK, MP; low DEF |
| Healer | Support | High MDEF, MP; moderate stats |
| Thief | Speed DPS | High AGI; moderate ATK |
| Ranger | Ranged DPS | Balanced ATK/AGI |
| Knight | Heavy Tank | Highest DEF, HP |
| Monk | Melee DPS | High ATK, AGI; low DEF |
| Bard | Support/Buff | Balanced; high MP |

Each class has M and F variants (separate .tres files, same stats, different sprite silhouettes).

## Conventions
- All UI built programmatically — no .tscn UI layouts
- Dark fantasy theme: near-black backgrounds, gold borders (#f0c850), cream text
- IIFE-like pattern: systems are self-contained scripts with clear initialize()/setup() entry points
- Event bus for all cross-system communication (no direct references between systems)
- UnitSprite class handles all battle sprite rendering via _draw() (swap-ready for PNG textures)
- Main scene is splash_scene.tscn (project.godot run/main_scene)

## Completion Checklist
- [x] Project skeleton (project.godot, autoloads, input mappings)
- [x] Enums and Event Bus
- [x] Core autoloads (GameManager, InputManager, AudioManager, AchievementManager)
- [x] Data resources (CharacterData with gender/class_id, EnemyData, AbilityData)
- [x] .tres files (8 classes × 2 genders = 16 party, 4 enemies, 4 abilities)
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
- [x] Splash screen (title fade-in, press any key)
- [x] Main menu (New Game, Continue, Options, Exit)
- [x] Party creation (8 classes, M/F gender, stat preview, 4-slot builder)
- [x] UnitSprite system (programmatic _draw() silhouettes for all classes)
- [x] Overworld map (60×40 procedural tile world)
- [x] Overworld player movement (tile-to-tile, smooth interpolation)
- [x] Overworld tileset (programmatic 8-tile atlas, dark fantasy palette)
- [x] Random encounter system (step-based, screen flash transition)
- [x] Battle→Overworld return flow (position preserved)
- [~] Sprite artwork (placeholder_v1: programmatic _draw() silhouettes, swap-ready for PNG)
- [ ] Audio assets (SFX + music)
- [ ] Magic/Skill system (currently dimmed stubs)
- [ ] Item system
- [ ] Save/load system
- [ ] Town interiors / NPC dialogue
- [ ] Cave/dungeon exploration
- [ ] Experience/leveling system
- [ ] Equipment system
