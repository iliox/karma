extends Node2D

const CAMERA_LEAD := 200.0
## Looking this far down lifts the logs clear of the touch buttons.
const CAMERA_Y := 450.0
## Room the camera shows past the finish.
const END_MARGIN := 200.0
const FALL_LIMIT := 850.0
const RESPAWN_DELAY := 1.6
const Leaderboard := preload("res://scenes/ui/leaderboard.gd")

var _finished := false
var _level_end := 0.0
var _leaderboard := Leaderboard.new()

@onready var player: Player = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var spawn: Marker2D = $Level01/PlayerSpawn
@onready var hud := $HUD
@onready var trippy: CanvasLayer = $Trippy
@onready var touch: CanvasLayer = $TouchControls


func _ready() -> void:
	player.global_position = _respawn_point()
	player.died.connect(_on_player_died)
	player.effects_changed.connect(_on_effects_changed)
	$Level01/Goal.reached.connect(_on_goal_reached)
	add_child(_leaderboard)
	_leaderboard.replay_pressed.connect(Game.start)
	_leaderboard.menu_pressed.connect(Game.open_main_menu)
	camera.top_level = true
	camera.position_smoothing_enabled = false
	_level_end = $Level01/Goal.position.x + END_MARGIN
	_move_camera()
	Audio.play_music()


func _physics_process(delta: float) -> void:
	# Time spent playing, kept across deaths. Pausing stops it.
	if not _finished:
		Game.run_time += delta
	if player.position.y > FALL_LIMIT:
		player.die("You fell")
	_check_checkpoints()
	_move_camera()


func _respawn_point() -> Vector2:
	var marker := $Level01.get_node_or_null("Checkpoint%d" % Game.checkpoint) as Marker2D
	return marker.global_position if marker else spawn.global_position


func _check_checkpoints() -> void:
	var next := $Level01.get_node_or_null("Checkpoint%d" % (Game.checkpoint + 1)) as Marker2D
	if next == null or player.is_dead or player.position.x < next.position.x:
		return
	Game.checkpoint += 1
	Game.save_progress()
	hud.show_message("Checkpoint!")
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
	_leaderboard.open_result(Game.karma, Game.run_time)
