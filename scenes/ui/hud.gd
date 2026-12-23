extends CanvasLayer

signal replay_pressed
signal menu_pressed

@onready var karma_label: Label = $KarmaLabel
@onready var effect_label: Label = $EffectLabel
@onready var message: Label = %Message
@onready var buttons: HBoxContainer = %Buttons


func _ready() -> void:
	Events.karma_changed.connect(_on_karma_changed)
	_on_karma_changed(Game.karma)
	%ReplayButton.pressed.connect(replay_pressed.emit)
	%MenuButton.pressed.connect(menu_pressed.emit)


func show_message(text: String, with_buttons := false) -> void:
	message.text = text
	buttons.visible = with_buttons
	if with_buttons:
		%ReplayButton.grab_focus()


func show_effects(shield_left: float, high_left: float) -> void:
	var parts := PackedStringArray()
	if shield_left > 0.0:
		parts.append("SHIELD %d" % ceili(shield_left))
	if high_left > 0.0:
		parts.append("TRIPPING %d" % ceili(high_left))
	effect_label.text = "   ".join(parts)


func _on_karma_changed(value: int) -> void:
	karma_label.text = "Karma: %d" % value
