extends Node2D

const CAMERA_LEAD := 200.0
## Looking this far down lifts the logs clear of the touch buttons.
const CAMERA_Y := 450.0
## Room the camera shows past the finish.
const END_MARGIN := 200.0
const FALL_LIMIT := 850.0
const RESPAWN_DELAY := 1.6
const Snowball := preload("res://scenes/objects/snowball.gd")
## No snowballs this close to where you start or to the momos.
const SNOW_CLEAR := 700.0
const LevelCard := preload("res://scenes/ui/level_card.gd")
const LEVEL_PATH := "res://scenes/levels/level_%02d.tscn"

var _finished := false
var _level_end := 0.0
var _until_snow := 0.0
## The height the player last stood at, which is where snowballs aim.
var _ground_y := 0.0
var _level: Node2D

@onready var player: Player = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var hud := $HUD
@onready var trippy: CanvasLayer = $Trippy
@onready var touch: CanvasLayer = $TouchControls


func _ready() -> void:
	_level = load(LEVEL_PATH % Game.level).instantiate()
	add_child(_level)
	move_child(_level, 0)
	player.global_position = _respawn_point()
	player.died.connect(_on_player_died)
	player.effects_changed.connect(_on_effects_changed)
	_level.get_node("Goal").reached.connect(_on_goal_reached)
	camera.top_level = true
	camera.position_smoothing_enabled = false
	_level_end = _level.get_node("Goal").position.x + END_MARGIN
	_move_camera()
	_until_snow = Game.LEVELS[Game.level - 1].get("snow", 0.0)
	_ground_y = player.position.y
	Audio.play_music()
	if Game.checkpoint == 0:
		_show_briefly("Chapter %d: %s" % [Game.level, Game.LEVELS[Game.level - 1].name])


func _physics_process(delta: float) -> void:
	# Time spent playing, kept across deaths. Pausing stops it.
	if not _finished:
		Game.run_time += delta
	if player.position.y > FALL_LIMIT:
		player.die("You fell")
	_check_checkpoints()
	_throw_snow(delta)
	_move_camera()


func _throw_snow(delta: float) -> void:
	var every: float = Game.LEVELS[Game.level - 1].get("snow", 0.0)
	if player.is_on_floor():
		_ground_y = player.position.y
	if every <= 0.0 or _finished:
		return
	_until_snow -= delta
	if _until_snow > 0.0:
		return
	_until_snow = every * randf_range(0.8, 1.25)
	var start: float = _respawn_point().x
	if player.position.x < start + SNOW_CLEAR or player.position.x > _level_end - SNOW_CLEAR * 2.0:
		return
	var ball := Snowball.new()
	var right_edge := camera.global_position.x + get_viewport_rect().size.x / 2.0
	ball.position = Vector2(right_edge + 40.0, _ground_y + 5.0)
	ball.speed = randf_range(240.0, 320.0)
	add_child(ball)


func _respawn_point() -> Vector2:
	var marker := _level.get_node_or_null("Checkpoint%d" % Game.checkpoint) as Marker2D
	return marker.global_position if marker else _level.get_node("PlayerSpawn").global_position


func _check_checkpoints() -> void:
	var next := _level.get_node_or_null("Checkpoint%d" % (Game.checkpoint + 1)) as Marker2D
	if next == null or player.is_dead or player.position.x < next.position.x:
		return
	Game.checkpoint += 1
	Game.save_progress()
	_show_briefly("Checkpoint!")


func _show_briefly(text: String) -> void:
	hud.show_message(text)
	await get_tree().create_timer(1.2, false).timeout
	if not _finished:
		hud.show_message("")


func _move_camera() -> void:
	var half := get_viewport_rect().size.x / 2.0
	var x := clampf(player.position.x + CAMERA_LEAD, half, maxf(half, _level_end - half))
	camera.global_position = Vector2(x, CAMERA_Y)


func _on_effects_changed(shield_left: float, high_left: float) -> void:
	hud.show_effects(shield_left, high_left)
	var high := high_left > 0.0
	trippy.visible = high
	camera.offset = Vector2(randf_range(-7, 7), randf_range(-7, 7)) if high else Vector2.ZERO


func _on_player_died(cause: String) -> void:
	if _finished:
		return
	_finished = true
	touch.hide()
	hud.show_message(cause + "!")
	Audio.play_death()
	await get_tree().create_timer(RESPAWN_DELAY, false).timeout
	Game.restore_progress()
	Game.write_save()
	get_tree().reload_current_scene()


func _on_goal_reached() -> void:
	if _finished or player.is_dead:
		return
	_finished = true
	player.set_physics_process(false)
	player.sprite.play("idle")
	_on_effects_changed(0.0, 0.0)
	touch.hide()
	hud.show_message("")
	$PauseMenu.process_mode = Node.PROCESS_MODE_DISABLED
	if Game.level == Game.LEVELS.size():
		await get_tree().create_timer(1.0).timeout
		Game.open_ending()
		return
	var card := LevelCard.new()
	add_child(card)
	card.next_pressed.connect(Game.next_level)
