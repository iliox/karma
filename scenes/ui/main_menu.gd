extends Control

const Leaderboard := preload("res://scenes/ui/leaderboard.gd")
const CONTACT_URL := "https://www.instagram.com/nshnt.eth"

var _leaderboard := Leaderboard.new()

@onready var buttons: HBoxContainer = $Buttons
@onready var start_button: Button = %StartButton
@onready var continue_button: Button = %ContinueButton
@onready var rules_button: Button = %RulesButton
@onready var character_panel: ColorRect = %CharacterPanel
@onready var rules_panel: ColorRect = %RulesPanel


func _ready() -> void:
	# A new game shows the rules first, then asks who to play as.
	start_button.pressed.connect(_open_rules.bind(true))
	rules_button.pressed.connect(_open_rules.bind(false))
	%RulesNext.pressed.connect(_choose_character)
	%ManButton.pressed.connect(_play_as.bind(0))
	%WomanButton.pressed.connect(_play_as.bind(1))
	%CharacterBack.pressed.connect(_close)
	%RulesBack.pressed.connect(_close)
	# Browsers hold sound back until the first tap; it starts from there.
	Audio.play_music()
	add_child(_leaderboard)
	_leaderboard.closed.connect(_close)
	%BoardButton.pressed.connect(_open_leaderboard)
	%ContactButton.pressed.connect(OS.shell_open.bind(CONTACT_URL))
	var saved := Game.read_save()
	if not saved.is_empty():
		continue_button.text = "Continue: Ch %d" % saved.level
		continue_button.pressed.connect(Game.continue_game)
		continue_button.show()
		start_button.text = "New game"
	_first_button().grab_focus()


func _first_button() -> Button:
	return continue_button if continue_button.visible else start_button


func _open_leaderboard() -> void:
	buttons.hide()
	_leaderboard.open_board()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_leaderboard.hide()
		_close()


func _open(panel: ColorRect, focus: Button) -> void:
	panel.show()
	buttons.hide()
	focus.grab_focus()


func _open_rules(starting: bool) -> void:
	%RulesNext.visible = starting
	_open(rules_panel, %RulesNext if starting else %RulesBack)


func _choose_character() -> void:
	rules_panel.hide()
	_open(character_panel, %ManButton)


func _close() -> void:
	character_panel.hide()
	rules_panel.hide()
	buttons.show()
	_first_button().grab_focus()


func _play_as(character: int) -> void:
	Game.character = character
	Game.open_story()
