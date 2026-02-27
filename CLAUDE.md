# LAST FANTASY
AMARIS Development Specification

Engine: Godot 4.6  
Platform: PC  
Renderer: 2D (GL Compatibility)  
Genre: Turn-Based JRPG  
Studio: AMARIS  
Controller Required: Yes (Xbox + Keyboard)

---

# AMARIS Studio Rules (Non-Negotiable)

- project_status.json is the single source of truth.
- CLAUDE.md defines structure + checkpoints only.
- Dashboard reads JSON only.
- Do NOT duplicate completion % here.
- All major systems must be testable.
- Debug flags default to false.
- Never delete checklist items — mark N/A if unused.

Launcher Integration:
- game.config.json must remain valid.
- test runner must execute without manual input.
- ISO8601 minute precision timestamps.

---

# Godot Execution Contract (MANDATORY)

Godot installed at:

Z:/godot

Actual binary: Godot_v4.6-stable_win64.exe
Alias copy:    godot.exe (copied from main binary)

Claude MUST use:

Z:/godot/godot.exe

Never assume PATH.
Never use Downloads directory.
Never reinstall engine.

Headless boot:
Z:/godot/godot.exe --path . --headless --quit-after 1

Headless test runner:
Z:/godot/godot.exe --path . --headless --scene res://src/tests/test_runner.tscn

If new class_name scripts added:
Z:/godot/godot.exe --path . --headless --import

---

# Project Overview

Dark fantasy JRPG inspired by FF6.

Core Flow:

Splash  
→ Main Menu  
→ Party Creation  
→ Overworld  
⇄ Battle  
→ Return  

Core Pillars:
- Deterministic battle state machine
- Event-bus architecture
- Programmatic UI only
- Overworld + random encounter loop
- Tactical pre-execution phase (Tactics)

---

# Architecture Summary

Autoload order:
Enums → Events → GameManager → InputManager → AudioManager → AchievementManager → Logger

Battle flow:
ROUND_START → COMMAND_SELECT → TACTICS → COMMIT → ROUND_END

Damage formula:
ATK - DEF/2 ±12% variance
PowerUp = ×2
Shield/Defend = ÷2

All UI built programmatically.

---

# Structured Development Checklist
AMARIS STANDARD — 85 Checkpoints

---

## Macro Phase 1 — Foundation (1–10)

- [x] 1. Repo standardized
- [x] 2. Autoload ordering correct
- [x] 3. Event bus operational
- [x] 4. Input abstraction stable
- [x] 5. Controller support verified
- [x] 6. Battle scene boots
- [x] 7. Overworld scene boots
- [x] 8. Splash + menu flow works
- [x] 9. Version visible in UI
- [x] 10. Logging standardization

---

## Macro Phase 2 — Battle Core (11–20)

- [x] 11. Turn manager state machine
- [x] 12. Command selection per unit
- [x] 13. Tactics phase system
- [x] 14. Agility-sorted commit phase
- [x] 15. Damage calculator deterministic
- [x] 16. Defend logic
- [x] 17. Buff logic (Haste/Power/Shield)
- [x] 18. Dead-target retargeting
- [x] 19. Magic system implemented
- [ ] 20. Skill system implemented

---

## Macro Phase 3 — Party Systems (21–30)

- [x] 21. Party creation (8 classes × M/F)
- [x] 22. .tres class resources
- [x] 23. UnitSprite programmatic system
- [ ] 24. Experience system
- [ ] 25. Leveling progression
- [ ] 26. Equipment system
- [ ] 27. Item system
- [ ] 28. Status effect system
- [ ] 29. Multi-battle resource persistence
- [ ] 30. Party death persistence

---

## Macro Phase 4 — Overworld & Encounters (31–40)

- [x] 31. 60×40 tile world
- [x] 32. Procedural tileset builder
- [x] 33. Player tile movement
- [x] 34. Camera follow + bounds
- [x] 35. Random encounter threshold
- [x] 36. Encounter tables
- [x] 37. Flash transition
- [x] 38. Battle return flow
- [x] 39. Town interiors
- [ ] 40. Cave/dungeon exploration

---

## Macro Phase 5 — Achievements (41–50)

Source file:
achievements.json

Reference IDs:
first_victory  
full_party  
warrior_spirit  
iron_defense  
healer_touch  
dark_knight_slayer  
flawless_battle  
last_stand  
speed_demon  
fallen_hero  

- [ ] 41. first_victory hook (battle win)
- [ ] 42. full_party hook (battle start check)
- [ ] 43. warrior_spirit tracking (100 dmg total)
- [ ] 44. iron_defense tracking (all defend)
- [ ] 45. healer_touch hook (heal to full)
- [ ] 46. dark_knight_slayer hook
- [ ] 47. flawless_battle condition
- [ ] 48. last_stand condition
- [ ] 49. speed_demon (≤3 rounds)
- [ ] 50. fallen_hero hook

Toast overlay required.
Queue behavior required.
Never reset unlocked state.

---

## Macro Phase 6 — Save & Persistence (51–58)

- [ ] 51. Save system implemented
- [ ] 52. Continue enabled conditionally
- [ ] 53. Overworld position saved
- [ ] 54. Party data saved
- [ ] 55. Achievement state persisted
- [ ] 56. Save version migration
- [ ] 57. Auto-save before battle
- [ ] 58. Load validation test

---

## Macro Phase 7 — Audio & Feedback (59–66)

- [ ] 59. Battle SFX
- [ ] 60. Menu SFX
- [ ] 61. Background music
- [ ] 62. Hit/crit effects
- [ ] 63. Spell effects
- [ ] 64. Screen transitions
- [ ] 65. Custom font integration
- [ ] 66. Final art swap pass

---

## Macro Phase 8 — Depth & Systems (67–75)

- [ ] 67. Boss encounters
- [ ] 68. Multi-stage battles
- [ ] 69. Tactical difficulty scaling
- [ ] 70. Hard mode modifiers
- [ ] 71. Enemy AI complexity upgrade
- [ ] 72. Unique enemy abilities
- [ ] 73. Party synergy mechanics
- [ ] 74. Equipment rarity tiers
- [ ] 75. Game completion flag

---

## Macro Phase 9 — Testing & Automation (76–85)

- [x] 76. Test runner exists
- [ ] 77. test_results.json contract
- [ ] 78. Damage formula regression test
- [ ] 79. Encounter distribution test
- [ ] 80. Achievement regression test
- [ ] 81. Save/load regression test
- [ ] 82. Performance baseline
- [ ] 83. State machine edge-case audit
- [ ] 84. Launcher compliance verification
- [ ] 85. Release candidate checklist

---

# Debug Flags

Must exist:

- DEBUG_BATTLE
- DEBUG_TURNS
- DEBUG_DAMAGE
- DEBUG_ENCOUNTERS
- DEBUG_UI

All default false.

---

# Automation Contract

After major updates:

1. Update project_status.json:
   - macroPhase
   - subphaseIndex
   - completionPercent
   - timestamps
   - testStatus

2. Run headless test:
Z:/godot/godot.exe --path . --headless --scene res://src/tests/test_runner.tscn

3. Verify no errors.
4. Commit.
5. Push.

Launcher depends on this.

---

# Current Focus

Current Goal:
Current Task:
Work Mode:
Next Milestone:

---

# Known Gaps

- Skill system incomplete
- Item system missing
- Save/load missing
- Achievement hooks missing
- Audio missing
- Town interiors missing
- Equipment/leveling missing

---

# Long-Term Vision

Last Fantasy should evolve into:

- Full multi-chapter campaign
- Unique boss mechanics
- Advanced class abilities
- Equipment rarity + loot tables
- NG+ mode
- Tactical challenge arena

---

END OF FILE