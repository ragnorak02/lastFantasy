class_name PartyMember
extends BattleUnit

var character_data: CharacterData = null
var party_index: int = 0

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
	setup_visuals(data.color, data.character_name)
