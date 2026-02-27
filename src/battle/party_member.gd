class_name PartyMember
extends BattleUnit

var character_data: CharacterData = null
var party_index: int = 0
var abilities: Array[AbilityData] = []

func initialize(data: CharacterData, index: int) -> void:
	character_data = data
	party_index = index
	unit_name = data.character_name
	max_hp = data.max_hp
	current_hp = data.max_hp
	max_mp = data.max_mp
	current_mp = data.max_mp
	atk = data.atk
	def_stat = data.def_stat
	matk = data.matk
	mdef = data.mdef
	agi = data.agi
	unit_side = EnumsClass.UnitSide.PARTY
	# Magic user = matk > atk (Mage, Healer get blue MP; Warrior, Thief get red AP)
	is_magic_user = data.matk > data.atk
	# Load abilities from character data
	abilities.clear()
	for res in data.abilities:
		if res is AbilityData:
			abilities.append(res)
	var sprite_name: String = data.class_id if data.class_id != "" else data.character_name
	if data.gender == "F" and data.class_id != "":
		sprite_name += "_f"
	setup_visuals(data.color, data.character_name, sprite_name)
