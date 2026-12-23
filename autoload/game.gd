extends Node
## Game-wide state and scene flow.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const MAIN := "res://scenes/main/main.tscn"
const STORY := "res://scenes/story/story.tscn"
## The chapters in order. Each roadside sign names its own place at 0 KM.
const LEVELS: Array[Dictionary] = [
	{"name": "Una"},
	{"name": "Kangra"},
	{"name": "Mandi"},
	{"name": "Kullu"},
	{"name": "Tosh"},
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
var _saved_collected: Array[StringName] = []

var karma := 0:
	set(value):
		karma = value
		Events.karma_changed.emit(karma)


func _ready() -> void:
	add_child(preload("res://autoload/landscape_guard.gd").new())


func start() -> void:
	level = 1
	ending = false
	karma = 0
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
	ending = true
	_change_scene(STORY)


## The story told before a game from the front page. It calls start() when done.
func open_story() -> void:
	ending = false
	_change_scene(STORY)


## Called at each checkpoint: what you have now survives a death.
func save_progress() -> void:
	_saved_karma = karma
	_saved_collected = collected.duplicate()


## Coins picked up since the last checkpoint go back.
func restore_progress() -> void:
	karma = _saved_karma
	collected = _saved_collected.duplicate()


func open_main_menu() -> void:
	_change_scene(MAIN_MENU)


func _change_scene(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
