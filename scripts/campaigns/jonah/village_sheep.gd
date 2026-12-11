extends Node2D

## Free-roaming village sheep (spec-gath-hepher-village-layout). Ambient only: no collision, no
## prompt, no aid logic. The sheep wanders inside its own pasture rectangle and never leaves it.
## The stuck sheep in the brambles is a separate node (stuck_animal.gd) and is the only sheep with
## a status label.

@export var pasture := Rect2(0, 0, 64, 64)
@export_range(0.0, 200.0, 0.5) var speed := 12.0
@export var idle_min := 1.0
@export var idle_max := 3.0

var _rng := RandomNumberGenerator.new()
var _target := Vector2.ZERO
var _pause := 0.0

@onready var visual: AnimatedSprite2D = $Visual


func _ready() -> void:
	_rng.randomize()
	# A sheep placed outside its pasture is brought back in before it first moves.
	var bounds := pasture.abs()
	position = position.clamp(bounds.position, bounds.end)
	if visual.sprite_frames != null and visual.sprite_frames.has_animation(&"idle"):
		visual.play(&"idle")
	_pick_next()


func _process(delta: float) -> void:
	if speed <= 0.0:
		return
	if _pause > 0.0:
		_pause -= delta
		return
	var to_target := _target - position
	var step := speed * delta
	if to_target.length() <= step:
		position = _target
		_pause = _rng.randf_range(idle_min, idle_max)
		_pick_next()
		return
	var direction := to_target.normalized()
	position += direction * step
	visual.flip_h = direction.x < 0.0


func _pick_next() -> void:
	var bounds := pasture.abs()
	_target = Vector2(
		_rng.randf_range(bounds.position.x, bounds.end.x),
		_rng.randf_range(bounds.position.y, bounds.end.y),
	)
