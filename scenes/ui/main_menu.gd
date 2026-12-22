extends Control

@onready var start_button: Button = %StartButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	start_button.pressed.connect(Game.start)
	quit_button.pressed.connect(get_tree().quit)
	start_button.grab_focus()
