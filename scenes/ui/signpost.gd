extends CanvasLayer
## The "UNA 0 KM" roadside sign. It stays at the bottom of the screen and follows the player.

const TEXTURE := preload("res://assets/sprites/level_01/una_sign.png")
const SCALE := 2.0
## Space kept clear for the touch buttons on each side.
const LEFT_EDGE := 390.0
const RIGHT_EDGE := 200.0

var _sign := Sprite2D.new()

@onready var player: Player = $"../Player"


func _ready() -> void:
	_sign.texture = TEXTURE
	_sign.scale = Vector2(SCALE, SCALE)
	_sign.centered = false
	add_child(_sign)


func _process(_delta: float) -> void:
	var view := get_viewport().get_visible_rect().size
	var size := TEXTURE.get_size() * SCALE
	var screen_x := player.get_global_transform_with_canvas().origin.x - size.x / 2.0
	var x := clampf(screen_x, LEFT_EDGE, view.x - RIGHT_EDGE - size.x)
	_sign.position = Vector2(x, view.y - size.y).round()
