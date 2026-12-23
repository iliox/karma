@tool
extends Area2D
## A power-up: the orb shields you, the weed scrambles your view.

enum Kind { ORB, WEED }

const DURATION := 5.0
const FRAMES := {
	Kind.ORB: [preload("res://assets/sprites/pickups/orb_1.png"), preload("res://assets/sprites/pickups/orb_2.png")],
	Kind.WEED: [preload("res://assets/sprites/pickups/weed_1.png"), preload("res://assets/sprites/pickups/weed_2.png")],
}

@export var kind := Kind.ORB:
	set(value):
		kind = value
		queue_redraw()

## How far the orb swings up and down. It is only within reach near the bottom.
const ORB_SWING := 24.0
const ORB_SWING_SPEED := 2.5

var _time := 0.0
var _home_y := 0.0
var _swing := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_home_y = position.y
	var shape := CircleShape2D.new()
	# The orb's is small on purpose: only the very top of a jump reaches it.
	shape.radius = 18.0 if kind == Kind.ORB else 30.0
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _physics_process(delta: float) -> void:
	if kind == Kind.ORB and not Engine.is_editor_hint():
		_swing += delta
		position.y = _home_y + sin(_swing * ORB_SWING_SPEED) * ORB_SWING


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if kind == Kind.ORB:
			body.shield(DURATION)
		else:
			body.get_high(DURATION)
		queue_free()


func _draw() -> void:
	var offset := Vector2.ZERO if kind == Kind.ORB else Vector2(0, sin(_time * 3.0) * 6.0)
	draw_texture_rect(FRAMES[kind][int(_time * 3.0) % 2], Rect2(offset - Vector2(48, 48), Vector2(96, 96)), false)
