class_name Player
extends CharacterBody2D

@export var speed := 300.0
@export var jump_velocity := -500.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	velocity.x = Input.get_axis("move_left", "move_right") * speed
	move_and_slide()
