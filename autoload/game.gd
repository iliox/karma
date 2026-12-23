extends Node
## Game-wide state and scene flow.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const MAIN := "res://scenes/main/main.tscn"
const STORY := "res://scenes/story/story.tscn"
## The unfinished game, kept on the player's own device.
const SAVE_FILE := "user://progress.json"
## The chapters in order. Each roadside sign names its own place at 0 KM.
const LEVELS: Array[Dictionary] = [
	{"name": "Una"},
	{"name": "Kangra"},
	{"name": "Mandi"},
	{"name": "Kullu", "snow": 4.5},
	{"name": "Tosh", "snow": 3.0},
]

## Which character the player picked: 0 is the man, 1 the woman.
var character := 0
## The level being played, from 1.
var level := 1
## True when the story scene should tell the ending, not the beginning.
var ending := false
## Last checkpoint reached in this run, 0 for none.
var checkpoint := 0
## Seconds played in this run, for the leaderboard.
var run_time := 0.0
## Names of the coins picked up, and what to restore after dying.
var collected: Array[StringName] = []
var _saved_karma := 0
## Sickles in hand.
var sickles := 0:
	set(value):
		sickles = value
		Events.sickles_changed.emit(sickles)
var _saved_sickles := 0
var _saved_collected: Array[StringName] = []

var karma := 0:
	set(value):
		karma = value
		Events.karma_changed.emit(karma)


func _ready() -> void:
	add_child(preload("res://autoload/landscape_guard.gd").new())
	InputMap.add_action("throw")
	for key: Key in [KEY_SHIFT, KEY_F, KEY_X]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event("throw", event)


func start() -> void:
	level = 1
	ending = false
	karma = 0
	sickles = 0
	checkpoint = 0
	run_time = 0.0
	collected.clear()
	save_progress()
	_change_scene(MAIN)


## On to the next chapter. Karma and time carry over.
func next_level() -> void:
	level += 1
	checkpoint = 0
	collected.clear()
	save_progress()
	_change_scene(MAIN)


## The ending: story, credits and then the score.
func open_ending() -> void:
	# The journey is over, so there is nothing left to carry on.
	clear_save()
	ending = true
	_change_scene(STORY)


## The story told before a game from the front page. It calls start() when done.
func open_story() -> void:
	ending = false
	_change_scene(STORY)


## Called at each checkpoint: what you have now survives a death.
func save_progress() -> void:
	_saved_karma = karma
	_saved_sickles = sickles
	_saved_collected = collected.duplicate()
	write_save()


## Writes down where to carry on from: the last checkpoint, and the time so far.
func write_save() -> void:
	var file := FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({
		"character": character, "level": level, "checkpoint": checkpoint,
		"karma": _saved_karma, "sickles": _saved_sickles, "collected": _saved_collected, "seconds": run_time,
	}))


## The saved game, or an empty dictionary if there is none to carry on.
func read_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_FILE):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_FILE))
	if data is not Dictionary or not data.has_all(
			["character", "level", "checkpoint", "karma", "collected", "seconds"]):
		return {}
	return data if data.level >= 1 and data.level <= LEVELS.size() else {}


func clear_save() -> void:
	if FileAccess.file_exists(SAVE_FILE):
		DirAccess.remove_absolute(SAVE_FILE)


func continue_game() -> void:
	var data := read_save()
	if data.is_empty():
		return
	character = int(data.character)
	level = int(data.level)
	checkpoint = int(data.checkpoint)
	run_time = data.seconds
	ending = false
	collected.assign(data.collected.map(func(coin: String) -> StringName: return StringName(coin)))
	karma = int(data.karma)
	# Saves from before sickles have none.
	sickles = int(data.get("sickles", 0))
	_saved_sickles = sickles
	_saved_karma = karma
	_saved_collected = collected.duplicate()
	_change_scene(MAIN)


## Coins picked up since the last checkpoint go back.
func restore_progress() -> void:
	karma = _saved_karma
	sickles = _saved_sickles
	collected = _saved_collected.duplicate()


func open_main_menu() -> void:
	_change_scene(MAIN_MENU)


func _change_scene(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
