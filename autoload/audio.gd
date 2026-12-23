extends Node
## Background music and sound effects. Lives across scene reloads so music never restarts.

var _music := AudioStreamPlayer.new()
var _death := AudioStreamPlayer.new()
var _scream := AudioStreamPlayer.new()
var _effects := {}

## Seconds of silence to skip at the start of a sound, so it lands with the action.
const LEAD_IN := {"sickle": 0.1, "scream": 0.14}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var song: AudioStreamMP3 = load("res://assets/audio/music.mp3")
	song.loop = true
	_music.stream = song
	_music.volume_db = -10.0
	_death.stream = load("res://assets/audio/death.mp3")
	add_child(_music)
	add_child(_death)
	_scream.stream = load("res://assets/audio/scream.mp3")
	add_child(_scream)
	for effect: String in ["coin", "dash", "jump", "sickle"]:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/%s.mp3" % effect)
		# Coins come in quick succession: let one ring while the next starts.
		player.max_polyphony = 4
		add_child(player)
		_effects[effect] = player


func play_music() -> void:
	if not _music.playing:
		_music.play()


func stop_music() -> void:
	_music.stop()


## Plays "coin", "dash", "jump" or "sickle".
func play(effect: String) -> void:
	_effects[effect].play(LEAD_IN.get(effect, 0.0))


## Tara screams; Rohan has his own sound.
func play_death() -> void:
	if Game.character == 1:
		_scream.play(LEAD_IN["scream"])
	else:
		_death.play()
