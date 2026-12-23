extends Hazard
## Rolls through the air at the player. Jump over it or cut it down.

const TEXTURE := preload("res://assets/sprites/items/snowball.png")

var speed := 280.0
var _spin := 0.0


func _ready() -> void:
	cause = "Hit by a snowball"
	hitbox = Vector2(44, 44)
	super()


func _physics_process(delta: float) -> void:
	position.x -= speed * delta
	_spin -= delta * 7.0
	queue_redraw()
	super(delta)
	var player := get_tree().get_first_node_in_group("player") as Player
	if player and position.x < player.position.x - 900.0:
		queue_free()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, _spin)
	draw_texture_rect(TEXTURE, Rect2(-32, -32, 64, 64), false)
