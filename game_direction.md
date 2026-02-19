# Last Fantasy — Game Direction

## Art Style Intent
Dark fantasy JRPG (FF6-inspired). Near-black backgrounds, gold UI accents, distinct character silhouettes. Party members face left from the right side; enemies face right from the left.

## Phase Planning
- **Phase 1**: Battle loop prototype (complete)
- **Phase 2**: Game flow + overworld (complete)
- **Phase 3**: Magic/Skill system + experience/leveling
- **Phase 4**: Item system + town interiors + save/load
- **Phase 5**: Cave/dungeon exploration + multi-encounter flow

---

### Graphics Pass V1 — 2026-02-18
- Replaced 12 primitive/placeholder visuals with improved assets
- Added animation cycles for: all 8 battle units (idle breathing bob)
- Techniques used: Programmatic (_draw() silhouettes), Shader (sky + ground), Programmatic (enhanced arrow, circular buff dots, portrait initials)
- Asset stage: placeholder_v1 (swap-ready for final art)

### Game Flow + Overworld — 2026-02-18
- Added splash screen with title fade-in
- Main menu: New Game, Continue (save-aware), Options (stub), Exit
- Party creation: 4-slot builder with 8 classes (warrior, mage, healer, thief, ranger, knight, monk, bard), M/F gender toggle, stat preview panel, "BEGIN ADVENTURE" confirmation
- 16 gendered .tres files for all class/gender combinations
- Overworld: 60x40 tile map with procedural terrain (grass, dirt roads, forests, mountains, lakes, 2 towns, 1 cave, bridge)
- Tile rendering via Sprite2D blit (TileMapLayer has runtime rendering issues in Godot 4.6)
- Player movement: tile-to-tile with smooth tween interpolation, camera follow with 2x zoom
- Random encounter system: step-based (8-25 step threshold) on grass tiles, screen flash transition, 7 encounter tables
- Battle→Overworld return: auto-returns after 2s, player position preserved
- Overworld character sprite: 24x32 top-down with idle bob
