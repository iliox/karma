extends GridContainer
## The rules, each beside a picture of what it talks about. Two rules to a row.

const UI := "res://assets/sprites/ui/"
const ICON_HEIGHT := 56.0
const ICON_WIDTH := 108.0
const TEXT_WIDTH := 450.0

const RULES := [
	[[UI + "left.png", UI + "right.png"], "Move with the arrow buttons (A / D or arrow keys)."],
	[[UI + "jump.png"], "Jump (Space). Press again in the air to dash."],
	[["res://assets/sprites/level_01/momo_plate.png"], "Reach the momos to finish each of the five chapters."],
	[["res://assets/sprites/pickups/coin.png"], "Gold coins are karma. Collect as many as you can."],
	[["res://assets/sprites/pickups/orb_1.png"], "Blue orb: protects you for 5 seconds."],
	[["res://assets/sprites/pickups/weed_1.png"], "Weed: protects you too, but the screen shakes."],
	[["res://assets/sprites/items/sickle.png"], "Collect sickles, then throw one (round button or Shift) to destroy a danger."],
	[["res://assets/sprites/enemies/ghost_1.png"], "Pahadia the ghost is deadly."],
	[["res://assets/sprites/enemies/flame_1.png"], "Flames are deadly."],
	[["res://assets/sprites/level_01/grass.png"], "Pointy grass is deadly. So is falling."],
	[["res://assets/sprites/items/burnt_log.png"], "Burnt logs are hot: jump off quickly."],
	[["res://assets/sprites/items/snowball.png"], "Jump over snowballs or cut them down with a sickle."],
]


func _ready() -> void:
	columns = 4
	add_theme_constant_override("h_separation", 16)
	add_theme_constant_override("v_separation", 12)
	for rule in RULES:
		add_child(_icons(rule[0]))
		var label := Label.new()
		label.text = rule[1]
		label.custom_minimum_size = Vector2(TEXT_WIDTH, ICON_HEIGHT)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 22)
		add_child(label)


func _icons(paths: Array) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.custom_minimum_size = Vector2(ICON_WIDTH, ICON_HEIGHT)
	for path: String in paths:
		var icon := TextureRect.new()
		icon.texture = load(path)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(ICON_WIDTH if paths.size() == 1 else 50.0, ICON_HEIGHT)
		box.add_child(icon)
	return box
