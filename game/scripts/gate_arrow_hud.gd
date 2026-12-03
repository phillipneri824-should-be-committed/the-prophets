extends CanvasLayer

## Upper-left compass arrow toward the active gate (overworld only). The overworld sets the target
## from guidance (SaveGame.active_gate_id, story 5.2) and again whenever guidance changes.

@onready var _arrow: Control = $Margin/Arrow


func _ready() -> void:
	layer = 10


func set_gate_target(target: Node2D) -> void:
	if _arrow == null:
		return
	if target == null:
		_arrow.set_meta("gate_target", null)
		_arrow.visible = false
		return
	_arrow.visible = true
	_arrow.set_meta("gate_target", target)


func gate_target() -> Node2D:
	if _arrow == null:
		return null
	var target: Variant = _arrow.get_meta("gate_target", null)
	if target == null or not is_instance_valid(target):
		return null
	return target as Node2D


func _process(_delta: float) -> void:
	if _arrow == null:
		return
	var target: Variant = _arrow.get_meta("gate_target", null)
	if target == null or not is_instance_valid(target):
		_arrow.visible = false
		return
	var gate := target as Node2D
	if gate == null:
		_arrow.visible = false
		return
	var from := _arrow.global_position + _arrow.size * 0.5
	var to := gate.get_global_transform_with_canvas().origin
	var dir := to - from
	# Hide when the gate is on-screen nearby — avoids spin/flicker at Jerusalem.
	if dir.length_squared() < 110.0 * 110.0:
		_arrow.modulate.a = 0.35
		return
	_arrow.modulate.a = 1.0
	_arrow.visible = true
	_arrow.rotation = dir.angle()