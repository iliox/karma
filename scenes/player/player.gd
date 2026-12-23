class_name Player
extends CharacterBody2D

signal died(cause: String)
signal effects_changed(shield_left: float, high_left: float)

const COYOTE_TIME := 0.1
const THROW_WAIT := 0.3
const ThrownSickle := preload("res://scenes/objects/thrown_sickle.gd")

@export var speed := 300.0
@export var jump_velocity := -500.0
@export var dash_speed := 850.0
@export var dash_time := 0.18

var shield_left := 0.0
var high_left := 0.0
var is_dead := false
var _can_dash := true
var _dash_left := 0.0
var _coyote := 0.0
var _facing := 1.0
var _until_throw := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group("player")
	# A log sinking under you must not take height off your jump.
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY
	if Game.character == 1:
		sprite.sprite_frames = load("res://assets/sprites/player2/frames.tres")
		sprite.play("idle")


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_tick_effects(delta)

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		_facing = signf(direction)

	if is_on_floor():
		_can_dash = true
		_coyote = COYOTE_TIME
	else:
		_coyote -= delta

	# First press jumps, a second press in the air dashes.
	if Input.is_action_just_pressed("jump"):
		if _coyote > 0.0:
			velocity.y = jump_velocity
			_coyote = 0.0
			Audio.play("jump")
		elif _can_dash:
			_can_dash = false
			_dash_left = dash_time
			Audio.play("dash")

	_until_throw -= delta
	if Input.is_action_just_pressed("throw"):
		throw_sickle()

	if _dash_left > 0.0:
		_dash_left -= delta
		velocity = Vector2(_facing * dash_speed, 0.0)
	else:
		if not is_on_floor():
			velocity += get_gravity() * delta
		velocity.x = direction * speed

	move_and_slide()
	_update_animation()


func throw_sickle() -> void:
	if is_dead or Game.sickles <= 0 or _until_throw > 0.0:
		return
	_until_throw = THROW_WAIT
	Game.sickles -= 1
	Audio.play("sickle")
	var sickle := ThrownSickle.new()
	sickle.facing = _facing
	sickle.position = position + Vector2(_facing * 30.0, 8.0)
	get_parent().add_child(sickle)


func shield(seconds: float) -> void:
	shield_left = seconds


func get_high(seconds: float) -> void:
	high_left = seconds


## Called by hazards. The orb's shield blocks it.
func hit(cause: String) -> void:
	if shield_left <= 0.0:
		die(cause)


## Also used for falling, which no shield can block.
func die(cause: String) -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	high_left = 0.0
	sprite.pause()
	modulate = Color(1.0, 0.35, 0.35)
	effects_changed.emit(0.0, 0.0)
	died.emit(cause)


func _tick_effects(delta: float) -> void:
	shield_left = maxf(shield_left - delta, 0.0)
	high_left = maxf(high_left - delta, 0.0)
	modulate = Color(0.55, 0.85, 1.6) if shield_left > 0.0 else Color.WHITE
	effects_changed.emit(shield_left, high_left)


func _update_animation() -> void:
	# The side-view frames face right.
	if velocity.x != 0.0:
		sprite.flip_h = velocity.x < 0.0

	if not is_on_floor():
		sprite.play("jump")
	elif velocity.x != 0.0:
		sprite.play("walk")
	else:
		sprite.play("idle")
