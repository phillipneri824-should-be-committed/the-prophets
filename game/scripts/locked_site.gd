extends Area2D

## A locked overworld site (story 5.2): walking onto or next to it shows its name and a friendly
## "not yet" bubble. No travel, no blocking, nothing to get stuck on: walking away hides it.
## Built by near_east_map.gd from the site registry; children are made in code.

const RADIUS := 30.0
const BG := Color(0.15, 0.17, 0.27, 0.94)
const BORDER := Color(0.25, 0.15, 0.19, 1)
const NAME_COLOR := Color(1.0, 0.91, 0.38, 1)
const TEXT_COLOR := Color(1.0, 0.96, 0.84, 1)
const BUBBLE_WIDTH := 150.0

var site_id := ""
var display_name := ""
var message := ""

var _bubble: Control = null


func setup(id: String, site_name: String, line: String) -> void:
	site_id = id
	display_name = site_name
	message = line


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	var shape := CircleShape2D.new()
	shape.radius = RADIUS
	var cs := CollisionShape2D.new()
	cs.name = "CollisionShape2D"
	cs.shape = shape
	add_child(cs)
	_bubble = _make_bubble()
	add_child(_bubble)
	_bubble.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func is_showing() -> bool:
	return _bubble != null and _bubble.visible


func bubble_text() -> String:
	return "%s\n%s" % [display_name, message]


func _on_body_entered(body: Node2D) -> void:
	if body != null and body.name == "Player":
		_bubble.visible = true
		_bubble.reset_size()
		_place_bubble()
		# Wrapped labels settle their height a frame later.
		call_deferred("_place_bubble")


func _on_body_exited(body: Node2D) -> void:
	if body != null and body.name == "Player":
		_bubble.visible = false


func _make_bubble() -> Control:
	var panel := PanelContainer.new()
	panel.name = "Bubble"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 20
	var box := StyleBoxFlat.new()
	box.bg_color = BG
	box.border_color = BORDER
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	box.content_margin_left = 6
	box.content_margin_right = 6
	box.content_margin_top = 3
	box.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", box)
	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 1)
	panel.add_child(vbox)
	vbox.add_child(_text("Name", display_name, 9, NAME_COLOR))
	vbox.add_child(_text("Line", message, 8, TEXT_COLOR))
	panel.custom_minimum_size = Vector2(BUBBLE_WIDTH, 0)
	return panel


## Above the marker and its name label, whatever the bubble's height.
func _place_bubble() -> void:
	_bubble.position = Vector2(-_bubble.size.x * 0.5, -34.0 - _bubble.size.y)


func _text(node_name: String, text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(BUBBLE_WIDTH - 12, 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
