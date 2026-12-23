@tool
extends Hazard
## Pahadia: floats in place and now and then splits off a copy of itself.

const FRAMES: Array[Texture2D] = [
	preload("res://assets/sprites/enemies/ghost_1.png"),
	preload("res://assets/sprites/enemies/ghost_2.png"),
]
const WARNING_TIME := 1.0

@export var can_multiply := true
@export var max_copies := 2
@export var copy_interval := Vector2(2.5, 5.0)
@export var bob := 50.0
## Copies keep to this ghost's height or above, so the way underneath stays open.
@export var copies_stay_high := false

var _origin := Vector2.ZERO
var _time := 0.0
var _copies := 0
var _until_copy := 0.0
var _warning := 0.0


func _ready() -> void:
	cause = "Pahadia got you"
	hitbox = Vector2(52, 66)
	_origin = position
	_until_copy = randf_range(copy_interval.x, copy_interval.y)
	super()


## Makes this ghost a harmless, see-through newcomer for a moment.
func fade_in() -> void:
	_warning = WARNING_TIME
	armed = false


func _physics_process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if Engine.is_editor_hint():
		return
	position = _origin + Vector2(sin(_time * 1.3) * 30.0, sin(_time * 2.0) * bob)
	if _warning > 0.0:
		_warning -= delta
		armed = _warning <= 0.0
		modulate.a = 0.35 if not armed else 1.0
	_try_to_multiply(delta)
	super(delta)


func _try_to_multiply(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if not can_multiply or _copies >= max_copies or player == null:
		return
	if absf(player.global_position.x - global_position.x) > 800.0:
		return
	_until_copy -= delta
	if _until_copy > 0.0:
		return
	_until_copy = randf_range(copy_interval.x, copy_interval.y)
	var spot := _origin + Vector2(randf_range(-240.0, 240.0), randf_range(-100.0, 80.0))
	spot.y = clampf(spot.y, 140.0, 380.0)
	if copies_stay_high:
		spot.x = _origin.x + randf_range(-90.0, 90.0)
		spot.y = _origin.y - randf_range(0.0, 60.0)
	if spot.distance_to(player.position) < 220.0:
		return
	var copy: Hazard = load("res://scenes/objects/ghost.tscn").instantiate()
	copy.can_multiply = false
	copy.bob = bob
	copy.copies_stay_high = copies_stay_high
	copy.position = spot
	copy.fade_in()
	get_parent().add_child(copy)
	_copies += 1


func _draw() -> void:
	draw_texture_rect(FRAMES[int(_time * 3.0) % 2], Rect2(-48, -48, 96, 96), false)
