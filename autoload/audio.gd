extends Node
## Background music and sound effects. Lives across scene reloads so music never restarts.

var _music := AudioStreamPlayer.new()
var _death := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var song: AudioStreamMP3 = load("res://assets/audio/music.mp3")
	song.loop = true
	_music.stream = song
	_music.volume_db = -10.0
	_death.stream = load("res://assets/audio/death.mp3")
	add_child(_music)
	add_child(_death)


func play_music() -> void:
	if not _music.playing:
		_music.play()


func stop_music() -> void:
	_music.stop()


func play_death() -> void:
	_death.play()
