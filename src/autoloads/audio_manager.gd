extends Node

const SFX_POOL_SIZE: int = 8

var sfx_players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer = null
var sfx_index: int = 0

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)

	for i in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		sfx_players.append(player)

	Events.play_sfx.connect(_on_play_sfx)
	Events.play_music.connect(_on_play_music)
	Events.stop_music.connect(_on_stop_music)

func _on_play_sfx(sfx_name: String) -> void:
	var path := "res://assets/audio/sfx/" + sfx_name + ".ogg"
	if not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream:
		sfx_players[sfx_index].stream = stream
		sfx_players[sfx_index].play()
		sfx_index = (sfx_index + 1) % SFX_POOL_SIZE

func _on_play_music(music_name: String) -> void:
	var path := "res://assets/audio/music/" + music_name + ".ogg"
	if not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStream
	if stream:
		music_player.stream = stream
		music_player.play()

func _on_stop_music() -> void:
	music_player.stop()
