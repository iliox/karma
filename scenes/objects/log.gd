@tool
class_name LogPlatform
extends AnimatableBody2D
## A log to stand on. Change the length or add grass patches in the Inspector.

const TILE := 48.0
const LEFT := preload("res://assets/sprites/level_01/log_left.png")
const MIDDLE := preload("res://assets/sprites/level_01/log_middle.png")
const KNOT := preload("res://assets/sprites/level_01/log_knot.png")
const RIGHT := preload("res://assets/sprites/level_01/log_right.png")
const GRASS := preload("res://assets/sprites/level_01/grass.png")
const GRASS_SIZE := Vector2(96, 24)
const BURNT := preload("res://assets/sprites/items/burnt_log.png")
## Seconds you can stand on a burnt log before it gets you.
const BURN_TIME := 1.2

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


## How far the log drifts from where it is placed: x sideways, y up and down.
@export var drift := Vector2.ZERO
@export var drift_period := 3.5
## A burnt log is too hot to stay on.
@export var burnt := false:
	set(value):
		burnt = value
		queue_redraw()

var _home := Vector2.ZERO
var _time := 0.0
var _stood := 0.0


func _ready() -> void:
	_home = position
	# Lets a moving log carry whoever stands on it.
	sync_to_physics = drift != Vector2.ZERO
	set_physics_process(not Engine.is_editor_hint() and (burnt or drift != Vector2.ZERO))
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
		spikes.destroyed.connect(_remove_grass.bind(x))
		add_child(spikes)


func _physics_process(delta: float) -> void:
	if drift != Vector2.ZERO:
		_time += delta
		position = _home + drift * sin(TAU * _time / drift_period)
	if burnt:
		_burn(delta)


func _burn(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null or player.is_dead or not player.is_on_floor():
		return
	# The player is 90 tall, so their feet are 45 below their position.
	var on_top := absf(player.position.y + 45.0 - position.y - 3.0) < 8.0
	if on_top and player.position.x > position.x - 24.0 and player.position.x < position.x + tiles * TILE + 24.0:
		_stood += delta
		queue_redraw()
		if _stood >= BURN_TIME:
			player.hit("Burnt by a hot log")


func _remove_grass(x: float) -> void:
	var left := grass_at.duplicate()
	left.remove_at(left.find(x))
	grass_at = left


func _draw() -> void:
	if burnt:
		# It glows hotter the longer you stand there.
		var heat := clampf(_stood / BURN_TIME, 0.0, 1.0)
		var tint := Color.WHITE.lerp(Color(2.4, 1.1, 0.7), heat)
		for i in tiles:
			draw_texture_rect_region(BURNT, Rect2(i * TILE, 0, TILE, TILE),
					Rect2((i % 4) * 16, 0, 16, 16), tint)
		return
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
