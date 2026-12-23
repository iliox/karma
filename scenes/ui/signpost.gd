extends CanvasLayer
## The roadside sign, such as "UNA 0 KM". It stays at the bottom of the screen and follows the player.

## One drawing per chapter, all the same size.
const SIGNS: Array[Texture2D] = [
	preload("res://assets/sprites/level_01/una_sign.png"),
	preload("res://assets/sprites/level_02/sign.png"),
	preload("res://assets/sprites/level_03/sign.png"),
	preload("res://assets/sprites/level_04/sign.png"),
	preload("res://assets/sprites/level_05/sign.png"),
]
const SCALE := 2.0
## Space kept clear for the touch buttons on each side.
const LEFT_EDGE := 390.0
const RIGHT_EDGE := 410.0

var _sign := Sprite2D.new()

@onready var player: Player = $"../Player"


func _ready() -> void:
	_sign.texture = SIGNS[Game.level - 1]
	_sign.scale = Vector2(SCALE, SCALE)
	_sign.centered = false
	add_child(_sign)


func _process(_delta: float) -> void:
	var view := get_viewport().get_visible_rect().size
	var size := _sign.texture.get_size() * SCALE
	var screen_x := player.get_global_transform_with_canvas().origin.x - size.x / 2.0
	var x := clampf(screen_x, LEFT_EDGE, view.x - RIGHT_EDGE - size.x)
	_sign.position = Vector2(x, view.y - size.y).round()
