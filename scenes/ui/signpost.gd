extends CanvasLayer
## The roadside sign, such as "UNA 0 KM". It stays at the bottom of the screen and follows the player.

const TEXTURE := preload("res://assets/sprites/level_01/una_sign.png")
const SCALE := 2.0
## Space kept clear for the touch buttons on each side.
const LEFT_EDGE := 390.0
const RIGHT_EDGE := 200.0

var _sign := Node2D.new()

@onready var player: Player = $"../Player"


func _ready() -> void:
	_sign.draw.connect(_draw_sign)
	add_child(_sign)


## Level 1 has its own art; later places get a board drawn to match.
func _draw_sign() -> void:
	var size := TEXTURE.get_size() * SCALE
	if Game.level == 1:
		_sign.draw_texture_rect(TEXTURE, Rect2(Vector2.ZERO, size), false)
		return
	var place: Dictionary = Game.LEVELS[Game.level - 1]
	var board := Rect2(0, 0, size.x, size.y * 0.72)
	for x in [size.x * 0.18, size.x * 0.76]:
		_sign.draw_rect(Rect2(x, board.end.y, 14, size.y - board.end.y), Color(0.15, 0.15, 0.18))
	_sign.draw_rect(board, Color(0.1, 0.06, 0.08))
	_sign.draw_rect(board.grow(-5), Color(1.0, 0.83, 0.12))
	var font := ThemeDB.fallback_font
	var lines := [String(place.name).to_upper(), "0 KM"]
	for i in 2:
		_sign.draw_string(font, Vector2(0, board.size.y * (0.45 + 0.4 * i)), lines[i],
				HORIZONTAL_ALIGNMENT_CENTER, size.x, 32 - 6 * i, Color(0.1, 0.06, 0.08))


func _process(_delta: float) -> void:
	var view := get_viewport().get_visible_rect().size
	var size := TEXTURE.get_size() * SCALE
	var screen_x := player.get_global_transform_with_canvas().origin.x - size.x / 2.0
	var x := clampf(screen_x, LEFT_EDGE, view.x - RIGHT_EDGE - size.x)
	_sign.position = Vector2(x, view.y - size.y).round()
