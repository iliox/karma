@tool
extends Hazard
## A flame that moves back and forth between its start and start + travel.

const FRAMES: Array[Texture2D] = [
	preload("res://assets/sprites/enemies/flame_1.png"),
	preload("res://assets/sprites/enemies/flame_2.png"),
]

@export var travel := Vector2(0, 200)
## Seconds for one full trip there and back.
@export var period := 3.0

var _origin := Vector2.ZERO
var _time := 0.0


func _ready() -> void:
	cause = "Burnt by a flame"
	hitbox = Vector2(46, 58)
	_origin = position
	super()


func _physics_process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if Engine.is_editor_hint():
		return
	position = _origin + travel * (0.5 - 0.5 * cos(TAU * _time / period))
	super(delta)


func _draw() -> void:
	draw_texture_rect(FRAMES[int(_time * 8.0) % 2], Rect2(-48, -52, 96, 96), false)
