extends CanvasLayer
## The credits, shown after the ending.

signal done

const GOLD := Color(1, 0.8, 0.2)
const LINES := [
	["KARMA", 80, GOLD],
	["Design and Story", 30, GOLD],
	["Nishant Thakur & Kritika Singhal", 44, Color.WHITE],
	["Code", 30, GOLD],
	["Claude", 44, Color.WHITE],
]


func _ready() -> void:
	layer = 10
	var cover := ColorRect.new()
	cover.color = Color(0.09, 0.06, 0.18)
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	center.add_child(box)
	for line in LINES:
		var label := Label.new()
		label.text = line[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", line[1])
		label.add_theme_color_override("font_color", line[2])
		box.add_child(label)
	var button := Button.new()
	button.text = "Continue"
	button.custom_minimum_size = Vector2(280, 80)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 30)
	button.pressed.connect(done.emit)
	box.add_child(button)
	button.grab_focus()
