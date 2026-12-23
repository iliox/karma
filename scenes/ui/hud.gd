extends CanvasLayer

@onready var karma_label: Label = $KarmaLabel
@onready var effect_label: Label = $EffectLabel
@onready var message: Label = %Message


func _ready() -> void:
	Events.karma_changed.connect(_on_karma_changed)
	_on_karma_changed(Game.karma)


func show_message(text: String) -> void:
	message.text = text


func show_effects(shield_left: float, high_left: float) -> void:
	var parts := PackedStringArray()
	if shield_left > 0.0:
		parts.append("SHIELD %d" % ceili(shield_left))
	if high_left > 0.0:
		parts.append("TRIPPING %d" % ceili(high_left))
	effect_label.text = "   ".join(parts)


func _on_karma_changed(value: int) -> void:
	karma_label.text = "Karma: %d" % value
