extends Control

@onready var buttons: HBoxContainer = $Buttons
@onready var start_button: Button = %StartButton
@onready var rules_button: Button = %RulesButton
@onready var character_panel: ColorRect = %CharacterPanel
@onready var rules_panel: ColorRect = %RulesPanel


func _ready() -> void:
	start_button.pressed.connect(_open.bind(character_panel, %ManButton))
	rules_button.pressed.connect(_open.bind(rules_panel, %RulesBack))
	%ManButton.pressed.connect(_play_as.bind(0))
	%WomanButton.pressed.connect(_play_as.bind(1))
	%CharacterBack.pressed.connect(_close)
	%RulesBack.pressed.connect(_close)
	start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_close()


func _open(panel: ColorRect, focus: Button) -> void:
	panel.show()
	buttons.hide()
	focus.grab_focus()


func _close() -> void:
	character_panel.hide()
	rules_panel.hide()
	buttons.show()
	start_button.grab_focus()


func _play_as(character: int) -> void:
	Game.character = character
	Game.start()
