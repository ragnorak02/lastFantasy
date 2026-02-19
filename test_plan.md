# Last Fantasy — Test Plan

## Test Runner
- **Location**: `tests/run-tests.bat`
- **Engine Script**: `src/tests/test_runner.gd`
- **Execution**: `Godot --headless --script res://src/tests/test_runner.gd`
- **Output**: Structured JSON to stdout (`gameId`, `status`, `testsTotal`, `testsPassed`, `details[]`)

## Current Tests (8)

| Test | What It Verifies |
|------|-----------------|
| `test_enums_exist` | EnumsClass values (BattlePhase.NONE=0, ActionType.ATTACK=0, BattleResult.VICTORY=1) |
| `test_character_data_loads` | warrior.tres loads with name="Warrior", max_hp=150 |
| `test_enemy_data_loads` | goblin.tres loads with name="Goblin", max_hp=45 |
| `test_ability_data_loads` | attack.tres loads with name="Attack" |
| `test_damage_calculator` | 100 iterations of ATK=22 vs DEF=5 all produce damage >= 1 |
| `test_action_dict_format` | Action dictionary has required keys: type, user, target, ability |
| `test_party_positions` | 4 party positions, first at x=1320, second at x=1500 |
| `test_enemy_positions` | 4 enemy positions, first at x=430, second at x=250 |

## Planned Tests

### Battle System
- [ ] Turn manager state transitions (ROUND_START → COMMAND_SELECT → TACTICS → COMMIT → ROUND_END)
- [ ] Defend halves incoming damage
- [ ] Power Up doubles outgoing damage then clears
- [ ] Shield halves incoming damage then clears
- [ ] Haste adds +20 AGI to speed bonus
- [ ] Dead target retargeting during commit phase
- [ ] Win condition: all enemies HP <= 0
- [ ] Lose condition: all party members HP <= 0

### Party Creation
- [ ] All 16 gendered .tres files load without error
- [ ] Party creation populates GameManager.party_data with 4 entries
- [ ] Each class has valid stats (HP > 0, ATK > 0, etc.)

### Overworld
- [ ] Map data generates 60x40 grid
- [ ] Start position (10, 21) is walkable
- [ ] Water/tree/mountain tiles are not walkable
- [ ] Grass tiles trigger encounter checks
- [ ] Encounter threshold is 8-25 range

### Scene Flow
- [ ] Splash → Main Menu transition
- [ ] Main Menu → Party Creation transition
- [ ] Party Creation → Overworld transition with party data
- [ ] Overworld → Battle transition on encounter
- [ ] Battle → Overworld return with position preserved

## Output Contract
```json
{
  "gameId": "lastFantasy",
  "status": "passed|failed",
  "testsTotal": 8,
  "testsPassed": 8,
  "details": [
    {"name": "test_name", "status": "passed|failed", "error": "optional message"}
  ]
}
```
