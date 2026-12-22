extends CanvasLayer

@onready var karma_label: Label = $KarmaLabel


func _ready() -> void:
	Events.karma_changed.connect(_on_karma_changed)
	_on_karma_changed(Game.karma)


func _on_karma_changed(value: int) -> void:
	karma_label.text = "Karma: %d" % value
