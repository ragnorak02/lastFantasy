extends Node
class_name EnumsClass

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
	BATTLE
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
