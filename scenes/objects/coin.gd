@tool
extends Area2D
## A karma coin.

const TEXTURE := preload("res://assets/sprites/pickups/coin.png")
const SIZE := 48.0

var _time := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if name in Game.collected:
		queue_free()
		return
	_time = position.x * 0.01
	var shape := CircleShape2D.new()
	shape.radius = 20.0
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not body.is_dead and name not in Game.collected:
		Game.collected.append(name)
		Game.karma += 1
		Audio.play("coin")
		queue_free()


func _draw() -> void:
	# Narrowing and widening makes it look like it spins.
	var width := maxf(SIZE * absf(cos(_time * 3.0)), 6.0)
	draw_texture_rect(TEXTURE, Rect2(-width / 2.0, -SIZE / 2.0, width, SIZE), false)
