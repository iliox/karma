extends CanvasLayer
## On-screen buttons. TouchScreenButton supports holding move and tapping jump together.

const SCALE := 3.0
const SIZE := 48.0 * SCALE
const MARGIN := 32.0

var _left := _make("left", "move_left")
var _right := _make("right", "move_right")
var _jump := _make("jump", "jump")
var _pause := _make("pause", "pause")


func _ready() -> void:
	get_viewport().size_changed.connect(_layout)
	_layout()


func _make(texture: String, action: String) -> TouchScreenButton:
	var button := TouchScreenButton.new()
	button.texture_normal = load("res://assets/sprites/ui/%s.png" % texture)
	button.action = action
	button.scale = Vector2(SCALE, SCALE)
	add_child(button)
	return button


func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var bottom := view.y - SIZE - MARGIN
	_left.position = Vector2(MARGIN, bottom)
	_right.position = Vector2(MARGIN * 2.0 + SIZE, bottom)
	_jump.position = Vector2(view.x - SIZE - MARGIN, bottom)
	_pause.scale = Vector2(1.5, 1.5)
	_pause.position = Vector2(view.x - 72.0 - MARGIN, MARGIN / 2.0)
