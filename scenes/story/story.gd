extends Control
## Tells the opening or the ending one page at a time. Tap, Space or Next moves on.
## The opening leads into level 1; the ending into the credits and the score.

const Chapter := preload("res://scenes/story/chapter_1.gd")
const Ending := preload("res://scenes/story/ending.gd")
const Credits := preload("res://scenes/story/credits.gd")
const Leaderboard := preload("res://scenes/ui/leaderboard.gd")
const FRIEND_ART := "res://assets/sprites/friends/%s_%s.png"
const FIELD := preload("res://assets/sprites/level_01/cornfield.png")
const PLAYER := preload("res://scenes/player/player.tscn")
const HER_FRAMES := "res://assets/sprites/player2/frames.tres"

const LETTERS_PER_SECOND := 45.0
const SPRITE_SCALE := 7.0
const GOLD := Color(1, 0.8, 0.2)
const TINTS := {
	"home": Color(1, 1, 1),
	"dusk": Color(0.95, 0.6, 0.55),
	"night": Color(0.28, 0.32, 0.6),
}

var _pages: Array = []
var _page := -1
var _shown := 0.0
var _clock := 0.0

var _me := AnimatedSprite2D.new()
var _them := AnimatedSprite2D.new()
var _friend := AnimatedSprite2D.new()
var _title := Label.new()
var _text := Label.new()
var _next := Button.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gui_input.connect(_on_gui_input)

	_pages = Ending.PAGES if Game.ending else Chapter.PAGES
	for sprite: AnimatedSprite2D in [_me, _them, _friend]:
		sprite.scale = Vector2.ONE * SPRITE_SCALE
		add_child(sprite)
	# Each of the two has their own friend. That art is four times larger.
	_friend.sprite_frames = _friend_frames("man" if Game.character == 0 else "woman")
	_friend.scale /= 4.0
	_me.sprite_frames = _frames(Game.character)
	_them.sprite_frames = _frames(1 - Game.character)

	_title.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_title.offset_top = 110.0
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 64)
	_title.add_theme_color_override("font_color", GOLD)
	_title.add_theme_constant_override("outline_size", 12)
	_title.add_theme_color_override("font_outline_color", Color(0.09, 0.06, 0.18))
	add_child(_title)

	_add_text_box()

	var skip := _button("Skip story", Vector2(220, 64))
	skip.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	skip.offset_left = -240.0
	skip.offset_right = -20.0
	skip.offset_top = 16.0
	skip.offset_bottom = 80.0
	skip.pressed.connect(_finish)
	add_child(skip)

	Audio.play_music()
	_advance()
	_next.grab_focus()


func _process(delta: float) -> void:
	_clock += delta
	if _text.visible_ratio < 1.0:
		_shown += delta * LETTERS_PER_SECOND
		_text.visible_characters = int(_shown)
	_place_sprites()


func _frames(character: int) -> SpriteFrames:
	if character == 1:
		return load(HER_FRAMES)
	var player := PLAYER.instantiate()
	var frames: SpriteFrames = player.get_node("Sprite").sprite_frames
	player.free()
	return frames


func _friend_frames(who: String) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.add_frame("idle", load(FRIEND_ART % [who, "idle"]))
	frames.add_animation("walk")
	frames.set_animation_speed("walk", 9.0)
	for step in ["walk_1", "walk_2", "walk_3", "walk_2"]:
		frames.add_frame("walk", load(FRIEND_ART % [who, step]))
	return frames


## After the last page, or on Skip.
func _finish() -> void:
	if not Game.ending:
		Game.start()
		return
	set_process(false)
	for child in get_children():
		child.queue_free()
	var credits := Credits.new()
	add_child(credits)
	await credits.done
	credits.queue_free()
	var board := Leaderboard.new()
	add_child(board)
	board.replay_pressed.connect(Game.start)
	board.menu_pressed.connect(Game.open_main_menu)
	board.open_result(Game.karma, Game.run_time)


func _add_text_box() -> void:
	var box := PanelContainer.new()
	box.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	box.offset_left = 40.0
	box.offset_right = -40.0
	box.offset_top = -230.0
	box.offset_bottom = -24.0
	box.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.06, 0.18, 0.94)
	style.border_color = GOLD
	style.set_border_width_all(4)
	style.set_content_margin_all(22)
	box.add_theme_stylebox_override("panel", style)
	add_child(box)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_child(row)

	_text.size_flags_horizontal = SIZE_EXPAND_FILL
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_text.add_theme_font_size_override("font_size", 30)
	_text.add_theme_constant_override("line_spacing", 10)
	row.add_child(_text)

	_next = _button("Next", Vector2(180, 84))
	_next.size_flags_vertical = SIZE_SHRINK_END
	_next.pressed.connect(_advance)
	row.add_child(_next)


func _button(label: String, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = min_size
	button.add_theme_font_size_override("font_size", 30)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.13, 0.09, 0.25) if state == "normal" else Color(0.45, 0.16, 0.3)
		style.border_color = GOLD
		style.set_border_width_all(4)
		button.add_theme_stylebox_override(state, style)
	return button


## The first tap finishes the line being typed, the next one turns the page.
func _advance() -> void:
	if _page >= 0 and _text.visible_ratio < 1.0:
		_shown = _text.text.length()
		_text.visible_characters = -1
		return
	if _page == _pages.size() - 1:
		_finish()
		return
	_page += 1
	var page: Dictionary = _pages[_page]
	var names := {"me": Chapter.NAMES[Game.character], "them": Chapter.NAMES[1 - Game.character]}
	_text.text = String(page["text"]).format(names)
	_text.visible_characters = 0
	_shown = 0.0
	_clock = 0.0
	_title.text = page.get("title", "")
	var last := "Credits" if Game.ending else "Begin"
	_next.text = last if _page == _pages.size() - 1 else "Next"
	_place_sprites()
	queue_redraw()


func _on_gui_input(event: InputEvent) -> void:
	# A touch also arrives as a mouse click, so only the click is handled.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()


func _place_sprites() -> void:
	var pose: String = _pages[_page]["pose"]
	var middle := size.x / 2.0
	var feet := size.y - 230.0 - 17.0 * SPRITE_SCALE
	_me.visible = pose != "none"
	_them.visible = pose in ["together", "apart", "leaving", "arrive", "all"]
	_friend.visible = pose in ["friend", "arrive", "all"]
	_friend.position = Vector2(middle, feet)
	_friend.flip_h = false
	_me.position = Vector2(middle, feet)
	_them.position = Vector2(middle, feet)
	_me.flip_h = false
	_them.flip_h = false
	var walking := false
	var walking_in := false
	match pose:
		"together":
			_me.position.x -= 100.0
			_them.position.x += 100.0
			_them.flip_h = true
		"apart":
			# Backs turned.
			_me.position.x += 230.0
			_them.position.x -= 230.0
			_them.flip_h = true
		"leaving":
			_them.position.x -= 300.0
			_me.position.x += minf(-100.0 + _clock * 110.0, size.x)
			walking = true
		"friend":
			_me.position.x -= 100.0
			_friend.position.x += 100.0
		"arrive":
			_me.position.x += 60.0
			_friend.position.x += 260.0
			var stop := middle - 200.0
			_them.position.x = minf(-60.0 + _clock * 260.0, stop)
			walking_in = _them.position.x < stop
		"all":
			_them.position.x -= 200.0
			_friend.position.x += 200.0
	_play(_me, "walk" if walking else "idle")
	_play(_them, "walk" if walking_in else "idle")
	_play(_friend, "idle")


func _play(sprite: AnimatedSprite2D, animation: String) -> void:
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)


func _draw() -> void:
	var scene: String = _pages[_page]["scene"]
	if scene != "peaks":
		draw_texture_rect(FIELD, Rect2(Vector2.ZERO, _cover(FIELD.get_size())), false, TINTS[scene])
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.11, 0.28))
	for star in 60:
		draw_rect(Rect2(hash(star) % int(size.x), hash(star + 997) % 300, 4, 4), Color(1, 1, 1, 0.7))
	draw_circle(Vector2(size.x * 0.16, 130), 46, Color(0.98, 0.95, 0.8))
	_draw_range(440.0, 260.0, 340.0, Color(0.27, 0.3, 0.52))
	_draw_range(560.0, 220.0, 430.0, Color(0.16, 0.18, 0.36))


func _cover(art: Vector2) -> Vector2:
	return art * maxf(size.x / art.x, size.y / art.y)


## A row of snow-capped peaks standing on the line y = base.
func _draw_range(base: float, height: float, width: float, color: Color) -> void:
	for i in int(size.x / width) + 2:
		var x := i * width - (width * 0.4 if height > 240.0 else 0.0)
		var top := Vector2(x, base - height + 50.0 * (i % 3 - 1))
		var left := Vector2(x - width * 0.7, size.y)
		var right := Vector2(x + width * 0.7, size.y)
		draw_colored_polygon(PackedVector2Array([left, top, right]), color)
		var snow_left := top.lerp(left, 0.2)
		var snow_right := top.lerp(right, 0.2)
		draw_colored_polygon(PackedVector2Array([
			top, snow_right, Vector2(x + 18, snow_right.y - 16),
			Vector2(x - 14, snow_left.y + 14), snow_left]), Color(0.9, 0.93, 1))
