extends CanvasLayer
## Karma is landscape only. A browser cannot force a phone to rotate, so while the
## window is upright this covers the screen and pauses the game.

var _cover := ColorRect.new()
var _was_paused := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cover.color = Color(0.13, 0.09, 0.25, 1)
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	var label := Label.new()
	label.text = "Rotate your phone\nto play"
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 96)
	label.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
	_cover.add_child(label)
	add_child(_cover)
	_cover.hide()


func _process(_delta: float) -> void:
	var size := get_window().size
	var upright := size.y > size.x
	if upright and not _cover.visible:
		_was_paused = get_tree().paused
		_cover.show()
	elif not upright and _cover.visible:
		_cover.hide()
		get_tree().paused = _was_paused
	if upright:
		# Held every frame, so nothing underneath can unpause the game.
		get_tree().paused = true
