class_name PartyGenerator
extends RefCounted

const PARTY_POSITIONS: Array[Vector2] = [
	Vector2(1400, 220),
	Vector2(1450, 380),
	Vector2(1400, 540),
	Vector2(1450, 700)
]

static func create_default_party(parent: Node) -> Array[PartyMember]:
	var paths: Array[String] = [
		"res://data/party/warrior.tres",
		"res://data/party/mage.tres",
		"res://data/party/healer.tres",
		"res://data/party/thief.tres"
	]
	var members: Array[PartyMember] = []
	for i in paths.size():
		var data: CharacterData = load(paths[i])
		if data == null:
			continue
		var member := PartyMember.new()
		member.initialize(data, i)
		member.position = PARTY_POSITIONS[i]
		member.home_position = PARTY_POSITIONS[i]
		parent.add_child(member)
		members.append(member)
	return members

static func create_from_data(party_data: Array, parent: Node) -> Array[PartyMember]:
	var members: Array[PartyMember] = []
	for i in party_data.size():
		if i >= PARTY_POSITIONS.size():
			break
		var data: CharacterData = party_data[i]
		var member := PartyMember.new()
		member.initialize(data, i)
		member.position = PARTY_POSITIONS[i]
		member.home_position = PARTY_POSITIONS[i]
		parent.add_child(member)
		members.append(member)
	return members
