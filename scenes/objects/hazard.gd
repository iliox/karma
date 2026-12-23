@tool
class_name Hazard
extends Area2D
## Anything that kills the player on touch.

signal destroyed

var cause := "Ouch"
var hitbox := Vector2(40, 40)
var armed := true


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_to_group("hazard")
	var shape := RectangleShape2D.new()
	shape.size = hitbox
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)


## Hit by a sickle. It comes back if the level is replayed.
func destroy() -> void:
	if is_queued_for_deletion():
		return
	armed = false
	destroyed.emit()
	queue_free()


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not armed:
		return
	# Polled rather than signalled, so it still kills if a shield runs out mid-overlap.
	for body in get_overlapping_bodies():
		if body is Player:
			body.hit(cause)
