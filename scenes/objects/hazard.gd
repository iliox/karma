@tool
class_name Hazard
extends Area2D
## Anything that kills the player on touch.

var cause := "Ouch"
var hitbox := Vector2(40, 40)
var armed := true


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape := RectangleShape2D.new()
	shape.size = hitbox
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not armed:
		return
	# Polled rather than signalled, so it still kills if a shield runs out mid-overlap.
	for body in get_overlapping_bodies():
		if body is Player:
			body.hit(cause)
