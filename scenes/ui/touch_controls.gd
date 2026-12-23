extends CanvasLayer
## On-screen buttons. TouchScreenButton supports holding move and tapping jump together.

const SCALE := 3.0
const SIZE := 48.0 * SCALE
const MARGIN := 32.0
## Jump is larger than the move buttons, and its tap area larger still.
const JUMP_SCALE := 4.0
const JUMP_SIZE := 48.0 * JUMP_SCALE
const JUMP_TAP_SIZE := 64.0

var _left := _make("left", "move_left")
var _right := _make("right", "move_right")
var _jump := _make("jump", "jump")
var _pause := _make("pause", "pause")


func _ready() -> void:
	_jump.scale = Vector2(JUMP_SCALE, JUMP_SCALE)
	var tap := RectangleShape2D.new()
	# In the button's own pixels, centred on it, so it reaches past the art.
	tap.size = Vector2(JUMP_TAP_SIZE, JUMP_TAP_SIZE)
	_jump.shape = tap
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
	_jump.position = view - Vector2.ONE * (JUMP_SIZE + MARGIN)
	_pause.scale = Vector2(1.5, 1.5)
	_pause.position = Vector2(view.x - 72.0 - MARGIN, MARGIN / 2.0)
