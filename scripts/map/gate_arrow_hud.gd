extends CanvasLayer

## Compass arrow toward the active gate (overworld only; ported from the prototype's story 5.2
## gate_arrow_hud.gd). The overworld sets the target from guidance (the campaign's active gate) and
## again whenever guidance changes. It hides when the gate is already close on screen.

const ARROW_SIZE := 28.0
const NEAR_DISTANCE := 110.0

var _target: Node2D = null
var _arrow: Control = null


func _ready() -> void:
	layer = 10
	_arrow = _ArrowDraw.new()
	_arrow.name = "Arrow"
	_arrow.custom_minimum_size = Vector2(ARROW_SIZE, ARROW_SIZE)
	_arrow.size = Vector2(ARROW_SIZE, ARROW_SIZE)
	_arrow.position = Vector2(24, 96)
	_arrow.pivot_offset = Vector2(ARROW_SIZE, ARROW_SIZE) * 0.5
	_arrow.visible = false
	add_child(_arrow)


func set_gate_target(target: Node2D) -> void:
	_target = target
	if _arrow != null:
		_arrow.visible = target != null


func gate_target() -> Node2D:
	if _target == null or not is_instance_valid(_target):
		return null
	return _target


func _process(_delta: float) -> void:
	if _arrow == null:
		return
	var gate := gate_target()
	if gate == null:
		_arrow.visible = false
		return
	var from := _arrow.global_position + _arrow.size * 0.5
	var to := gate.get_global_transform_with_canvas().origin
	var dir := to - from
	# Hide when the gate is already on screen nearby; avoids spinning at the gate.
	if dir.length_squared() < NEAR_DISTANCE * NEAR_DISTANCE:
		_arrow.modulate.a = 0.35
		return
	_arrow.modulate.a = 1.0
	_arrow.visible = true
	_arrow.rotation = dir.angle()


## A triangle pointing right (rotated toward the gate by the parent Control).
class _ArrowDraw:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var pts := PackedVector2Array([
			Vector2(2, 4), Vector2(size.x - 4, size.y * 0.5), Vector2(2, size.y - 4),
		])
		draw_colored_polygon(pts, Color(0.25, 0.15, 0.19, 1))
		var inner := PackedVector2Array([
			Vector2(6, 9), Vector2(size.x - 10, size.y * 0.5), Vector2(6, size.y - 9),
		])
		draw_colored_polygon(inner, Color(1.0, 0.91, 0.38, 1))
