extends CanvasLayer
## The leaderboard screen. Also the "level complete" screen, where a score is saved.
## Ranked by karma, then by the faster time.

signal replay_pressed
signal menu_pressed
signal closed

const Config := preload("res://scenes/ui/leaderboard_config.gd")
const LOCAL_FILE := "user://leaderboard.json"
const SHOWN := 8
const NAME_LENGTH := 16
const GOLD := Color(1.0, 0.8, 0.2)

var url := Config.URL
var key := Config.KEY
var local_file := LOCAL_FILE

var _karma := 0
var _seconds := 0.0

var _title := _label("", 40, GOLD)
var _status := _label("", 22)
var _entry := HBoxContainer.new()
var _name := LineEdit.new()
var _save := _button("Save score", 220)
var _table := GridContainer.new()
var _replay := _button("Play again", 220)
var _menu := _button("Main menu", 220)
var _back := _button("Back", 220)


func _ready() -> void:
	layer = 20
	var cover := ColorRect.new()
	cover.color = Color(0.09, 0.06, 0.18, 0.96)
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)

	_name.placeholder_text = "Your name"
	_name.max_length = NAME_LENGTH
	_name.custom_minimum_size = Vector2(360, 60)
	_name.add_theme_font_size_override("font_size", 28)
	_entry.alignment = BoxContainer.ALIGNMENT_CENTER
	_entry.add_child(_name)
	_entry.add_child(_save)
	_table.columns = 4
	_table.add_theme_constant_override("h_separation", 48)
	_table.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 32)
	for button in [_replay, _menu, _back]:
		row.add_child(button)
	for node in [_title, _entry, _status, _table, row]:
		box.add_child(node)

	_save.pressed.connect(_submit)
	_name.text_submitted.connect(func(_text: String) -> void: _submit())
	_name.gui_input.connect(_on_name_input)
	_replay.pressed.connect(replay_pressed.emit)
	_menu.pressed.connect(menu_pressed.emit)
	_back.pressed.connect(close)
	hide()


## Just the table, opened from the main menu.
func open_board() -> void:
	_title.text = "Leaderboard"
	_show_controls(false)
	_back.grab_focus()
	_refresh()


## Shown on finishing the level.
func open_result(karma: int, seconds: float) -> void:
	_karma = karma
	_seconds = seconds
	_title.text = "Level complete!  Karma %d  in %s" % [karma, format_time(seconds)]
	_save.disabled = false
	_name.editable = true
	_show_controls(true)
	_replay.grab_focus()
	_refresh()


func close() -> void:
	hide()
	closed.emit()


static func format_time(seconds: float) -> String:
	var whole := int(seconds)
	return "%d:%02d" % [whole / 60, whole % 60]


func _show_controls(result: bool) -> void:
	_entry.visible = result
	_replay.visible = result
	_menu.visible = result
	_back.visible = not result
	show()


## Phone browsers do not reliably open a keyboard for the game, so ask with their own prompt.
func _on_name_input(event: InputEvent) -> void:
	var tapped: bool = event is InputEventMouseButton and event.pressed
	if not tapped or not _name.editable:
		return
	if OS.has_feature("web") and DisplayServer.is_touchscreen_available():
		_name.accept_event()
		var answer = JavaScriptBridge.eval("window.prompt('Your name', %s)" % JSON.stringify(_name.text), true)
		if answer is String:
			_name.text = answer.strip_edges().left(NAME_LENGTH)


func _submit() -> void:
	var player_name := _name.text.strip_edges().left(NAME_LENGTH)
	if _save.disabled:
		return
	if player_name.is_empty():
		_status.text = "Type a name first."
		return
	_save.disabled = true
	_name.editable = false
	_status.text = "Saving..."
	var score := {"name": player_name, "karma": _karma, "seconds": snappedf(_seconds, 0.1)}
	if url.is_empty():
		_save_local(score)
	elif await _request(HTTPClient.METHOD_POST, "/rest/v1/scores", JSON.stringify(score)) == null:
		_status.text = "Could not save. Check your connection and try again."
		_save.disabled = false
		_name.editable = true
		return
	_save.text = "Saved"
	await _refresh()


func _refresh() -> void:
	if _entry.visible and not _save.disabled:
		_save.text = "Save score"
	_status.text = "Loading..."
	_fill([])
	var scores: Variant
	if url.is_empty():
		scores = _load_local()
	else:
		scores = await _request(HTTPClient.METHOD_GET, "/rest/v1/scores?select=name,karma,seconds&order=karma.desc,seconds.asc&limit=%d" % SHOWN)
	if scores is not Array:
		_status.text = "The leaderboard can't be reached right now."
		return
	var where := "Scores on this device" if url.is_empty() else "All players"
	_status.text = where + ("" if scores else ": none yet")
	_fill(scores)


## Returns the parsed reply, or null if the request failed.
func _request(method: HTTPClient.Method, path: String, body := "") -> Variant:
	var request := HTTPRequest.new()
	request.timeout = 10.0
	add_child(request)
	var headers := ["apikey: " + key, "Content-Type: application/json", "Prefer: return=minimal"]
	# Older "anon" keys are tokens and are also sent as the authorisation.
	if key.begins_with("eyJ"):
		headers.append("Authorization: Bearer " + key)
	if request.request(url + path, headers, method, body) != OK:
		request.queue_free()
		return null
	var reply: Array = await request.request_completed
	request.queue_free()
	if reply[0] != HTTPRequest.RESULT_SUCCESS or reply[1] >= 300:
		return null
	var text: String = reply[3].get_string_from_utf8()
	return true if text.is_empty() else JSON.parse_string(text)


func _load_local() -> Array:
	if not FileAccess.file_exists(local_file):
		return []
	var scores: Variant = JSON.parse_string(FileAccess.get_file_as_string(local_file))
	return scores.slice(0, SHOWN) if scores is Array else []


func _save_local(score: Dictionary) -> void:
	var scores := _load_local()
	scores.append(score)
	scores.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.karma > b.karma if a.karma != b.karma else a.seconds < b.seconds)
	var file := FileAccess.open(local_file, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(scores.slice(0, SHOWN)))


func _fill(scores: Array) -> void:
	for child in _table.get_children():
		_table.remove_child(child)
		child.queue_free()
	if scores.is_empty():
		return
	for heading in ["#", "Name", "Karma", "Time"]:
		_table.add_child(_label(heading, 24, GOLD))
	for i in scores.size():
		var score: Dictionary = scores[i]
		for text in [str(i + 1), str(score.name), str(int(score.karma)), format_time(float(score.seconds))]:
			_table.add_child(_label(text, 24))


static func _label(text: String, size: int, color := Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


static func _button(text: String, width: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 60)
	button.add_theme_font_size_override("font_size", 28)
	var normal := _box(Color(0.13, 0.09, 0.25), GOLD)
	var active := _box(Color(0.45, 0.16, 0.3), Color(1.0, 0.92, 0.55))
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", active)
	button.add_theme_stylebox_override("pressed", active)
	return button


static func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(4)
	return box
