extends CanvasLayer
## On-screen buttons. TouchScreenButton supports holding move and tapping jump together.

const SCALE := 3.0
const SICKLE := preload("res://assets/sprites/items/sickle.png")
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
var _throw := TouchScreenButton.new()
var _throw_art := Node2D.new()


func _ready() -> void:
	_jump.scale = Vector2(JUMP_SCALE, JUMP_SCALE)
	var tap := RectangleShape2D.new()
	# In the button's own pixels, centred on it, so it reaches past the art.
	tap.size = Vector2(JUMP_TAP_SIZE, JUMP_TAP_SIZE)
	_jump.shape = tap
	var circle := CircleShape2D.new()
	circle.radius = SIZE / 2.0
	_throw.shape = circle
	_throw.shape_centered = false
	_throw.action = "throw"
	_throw_art.draw.connect(_draw_throw)
	_throw.add_child(_throw_art)
	add_child(_throw)
	Events.sickles_changed.connect(func(_count: int) -> void: _throw_art.queue_redraw())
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
	# The throw button's position is its centre.
	_throw.position = Vector2(_jump.position.x - SIZE / 2.0 - MARGIN, bottom + SIZE / 2.0)
	_pause.scale = Vector2(1.5, 1.5)
	_pause.position = Vector2(view.x - 72.0 - MARGIN, MARGIN / 2.0)


## A round button showing the sickle and how many are in hand; faded when empty.
func _draw_throw() -> void:
	var alpha := 1.0 if Game.sickles > 0 else 0.4
	_throw_art.draw_circle(Vector2.ZERO, SIZE / 2.0 - 4.0, Color(0.1, 0.08, 0.15, 0.55 * alpha))
	_throw_art.draw_arc(Vector2.ZERO, SIZE / 2.0 - 6.0, 0.0, TAU, 48, Color(1, 1, 1, 0.85 * alpha), 6.0)
	_throw_art.draw_texture_rect(SICKLE, Rect2(-48, -56, 96, 96), false, Color(1, 1, 1, alpha))
	_throw_art.draw_string(ThemeDB.fallback_font, Vector2(-SIZE / 2.0, 56), str(Game.sickles),
			HORIZONTAL_ALIGNMENT_CENTER, SIZE, 32, Color(1, 1, 1, alpha))
