extends CanvasLayer
## "Chapter complete", with the way on to the next one.

signal next_pressed

const GOLD := Color(1, 0.8, 0.2)


func _ready() -> void:
	layer = 20
	var cover := ColorRect.new()
	cover.color = Color(0.09, 0.06, 0.18, 0.92)
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 24)
	center.add_child(box)
	var next: Dictionary = Game.LEVELS[Game.level]
	_add_label(box, "Chapter %d complete!" % Game.level, 56, GOLD)
	_add_label(box, "Karma %d" % Game.karma, 32, Color.WHITE)
	_add_label(box, "Next: Chapter %d, %s" % [Game.level + 1, next.name], 32, Color.WHITE)
	var button := Button.new()
	button.text = "Continue"
	button.custom_minimum_size = Vector2(320, 90)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 34)
	button.pressed.connect(next_pressed.emit)
	box.add_child(button)
	button.grab_focus()


func _add_label(box: VBoxContainer, text: String, font_size: int, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	box.add_child(label)
