@tool
extends Area2D
## The finish: a plate of momos. The node's position is the bottom of the plate.

signal reached

const PLATE := preload("res://assets/sprites/level_01/momo_plate.png")


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(80, 90)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0, -45)
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		reached.emit()


func _draw() -> void:
	draw_texture_rect(PLATE, Rect2(-48, -96, 96, 96), false)
