extends Area2D
## A sickle in flight. It seeks the nearest danger ahead and destroys the first it touches.

const TEXTURE := preload("res://assets/sprites/items/sickle.png")
const SPEED := 850.0
const RANGE := 700.0
const SEEK := Vector2(560, 320)

var facing := 1.0

var _travelled := 0.0
var _spin := 0.0
var _direction := Vector2.RIGHT


func _ready() -> void:
	var shape := RectangleShape2D.new()
	# Tall, so a low throw still clips the pointy grass.
	shape.size = Vector2(44, 68)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	_direction = Vector2(facing, 0)


func _physics_process(delta: float) -> void:
	_spin += delta * 18.0 * facing
	var target := _nearest_hazard()
	if target:
		_direction = global_position.direction_to(target.global_position)
	position += _direction * SPEED * delta
	_travelled += SPEED * delta
	queue_redraw()
	for area in get_overlapping_areas():
		if area is Hazard and not area.is_queued_for_deletion():
			area.destroy()
			queue_free()
			return
	if _travelled > RANGE:
		queue_free()


func _nearest_hazard() -> Hazard:
	var nearest: Hazard = null
	var best := INF
	for hazard: Hazard in get_tree().get_nodes_in_group("hazard"):
		var offset := hazard.global_position - global_position
		if hazard.is_queued_for_deletion() or offset.x * facing < 0.0 \
				or absf(offset.x) > SEEK.x or absf(offset.y) > SEEK.y:
			continue
		if offset.length() < best:
			best = offset.length()
			nearest = hazard
	return nearest


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, _spin, Vector2(facing, 1))
	draw_texture_rect(TEXTURE, Rect2(-32, -32, 64, 64), false)
