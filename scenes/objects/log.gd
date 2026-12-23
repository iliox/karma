@tool
class_name LogPlatform
extends StaticBody2D
## A log to stand on. Change the length or add grass patches in the Inspector.

const TILE := 48.0
const LEFT := preload("res://assets/sprites/level_01/log_left.png")
const MIDDLE := preload("res://assets/sprites/level_01/log_middle.png")
const KNOT := preload("res://assets/sprites/level_01/log_knot.png")
const RIGHT := preload("res://assets/sprites/level_01/log_right.png")
const GRASS := preload("res://assets/sprites/level_01/grass.png")
const GRASS_SIZE := Vector2(96, 24)

## Length in tiles of 48 px. The node's position is the top left corner.
@export_range(2, 30) var tiles := 5:
	set(value):
		tiles = value
		queue_redraw()
## Distance in px from the left end to each patch of pointy grass.
@export var grass_at := PackedFloat32Array():
	set(value):
		grass_at = value
		queue_redraw()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var width := tiles * TILE
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, TILE - 6.0)
	var body := CollisionShape2D.new()
	body.shape = shape
	body.position = Vector2(width / 2.0, shape.size.y / 2.0 + 3.0)
	body.one_way_collision = true
	add_child(body)
	for x in grass_at:
		var spikes := Hazard.new()
		spikes.cause = "Pointy grass"
		spikes.hitbox = Vector2(GRASS_SIZE.x - 24.0, 18.0)
		spikes.position = Vector2(x + GRASS_SIZE.x / 2.0, -8.0)
		add_child(spikes)


func _draw() -> void:
	for i in tiles:
		var texture := MIDDLE
		if i == 0:
			texture = LEFT
		elif i == tiles - 1:
			texture = RIGHT
		elif i % 3 == 2:
			texture = KNOT
		draw_texture_rect(texture, Rect2(i * TILE, 0, TILE, TILE), false)
	for x in grass_at:
		var rect := Rect2(Vector2(x, 3.0 - GRASS_SIZE.y), GRASS_SIZE)
		var source := Rect2(0, 0, 32, 8)
		# Dark outline, so the spikes stand out against the corn field.
		for offset in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3)]:
			draw_texture_rect_region(GRASS, Rect2(rect.position + offset, rect.size), source, Color(0.1, 0.06, 0.08))
		draw_texture_rect_region(GRASS, rect, source)
