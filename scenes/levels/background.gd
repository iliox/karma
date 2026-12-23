extends Node2D
## Tiles the backdrop sideways and scrolls it slower than the level, for depth.

const SCROLL := 0.3
const WORKER_FRAMES: Array[Texture2D] = [
	preload("res://assets/sprites/level_01/worker_1.png"),
	preload("res://assets/sprites/level_01/worker_2.png"),
]
## Women in the fields, per backdrop tile: foot position in art pixels, size, facing.
## Smaller ones stand further away.
const WORKERS: Array[Dictionary] = [
	{"at": Vector2(160, 171), "size": 0.66, "flip": false},
	{"at": Vector2(372, 169), "size": 0.66, "flip": true},
	{"at": Vector2(62, 214), "size": 1.0, "flip": false},
	{"at": Vector2(268, 214), "size": 1.0, "flip": true},
]

@export var texture: Texture2D = preload("res://assets/sprites/level_01/cornfield.png")
## The women in the fields belong to level 1's cornfield only.
@export var workers := true

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var view := get_viewport_rect().size
	var size := texture.get_size() * maxf(3.0, view.y / texture.get_height())
	var camera := get_viewport().get_camera_2d()
	var scrolled := 0.0
	if camera:
		scrolled = fposmod(camera.global_position.x * SCROLL, size.x)
	for i in ceili(view.x / size.x) + 1:
		draw_texture_rect(texture, Rect2(Vector2(i * size.x - scrolled, view.y - size.y), size), false)
		if workers:
			_draw_workers(Vector2(i * size.x - scrolled, view.y - size.y), size.y / texture.get_height())


func _draw_workers(tile: Vector2, pixel: float) -> void:
	for i in WORKERS.size():
		var worker := WORKERS[i]
		var width: float = 32.0 * pixel * worker.size
		var foot: Vector2 = tile + worker.at * pixel
		# Each one bends and straightens at her own moment.
		var frame := WORKER_FRAMES[int(_time * 1.6 + i * 0.7) % 2]
		var rect := Rect2(foot - Vector2(width / 2.0, width), Vector2(width, width))
		if worker.flip:
			rect.size.x = -width
		draw_texture_rect(frame, rect, false)
