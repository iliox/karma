extends Node
## Game-wide state and scene flow.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const MAIN := "res://scenes/main/main.tscn"

var karma := 0:
	set(value):
		karma = value
		Events.karma_changed.emit(karma)


func start() -> void:
	karma = 0
	_change_scene(MAIN)


func open_main_menu() -> void:
	_change_scene(MAIN_MENU)


func _change_scene(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
