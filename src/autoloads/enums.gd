extends Node
class_name EnumsClass

# Debug flags — all default false per AMARIS spec
const DEBUG_BATTLE: bool = false
const DEBUG_TURNS: bool = false
const DEBUG_DAMAGE: bool = false
const DEBUG_ENCOUNTERS: bool = false
const DEBUG_UI: bool = false

enum BattlePhase {
	NONE,
	ROUND_START,
	COMMAND_SELECT,
	TACTICS,
	COMMIT,
	ROUND_END,
	BATTLE_OVER
}

enum ActionType {
	ATTACK,
	DEFEND,
	MAGIC,
	SKILL,
	ITEM
}

enum TargetSide {
	ENEMY,
	ALLY,
	SELF,
	ALL_ENEMIES,
	ALL_ALLIES
}

enum UnitSide {
	PARTY,
	ENEMY
}

enum BattleResult {
	NONE,
	VICTORY,
	DEFEAT,
	FLEE
}

enum GameScene {
	SPLASH,
	MAIN_MENU,
	PARTY_CREATION,
	OVERWORLD,
	BATTLE,
	TOWN
}

enum TownTileType {
	FLOOR,
	WALL,
	EXIT,
	COUNTER,
	DECORATION
}

enum TileType {
	GRASS,
	DIRT,
	WATER,
	TREE,
	MOUNTAIN,
	TOWN,
	CAVE,
	BRIDGE
}
