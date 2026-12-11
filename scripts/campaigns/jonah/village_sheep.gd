extends CharacterBody2D

## Free-roaming village sheep. Ambient only: no prompt, no aid logic, no status label.
## Uses CharacterBody2D with a small collider so the player cannot walk through the sheep.
## Wanders inside its own pasture rectangle and never leaves it.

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
	var bounds := pasture.abs()
	position = position.clamp(bounds.position, bounds.end)
	if visual.sprite_frames != null and visual.sprite_frames.has_animation(&"idle"):
		visual.play(&"idle")
	_pick_next()


func _physics_process(delta: float) -> void:
	_step_wander(delta)


func _step_wander(delta: float) -> void:
	if speed <= 0.0:
		velocity = Vector2.ZERO
		return
	if _pause > 0.0:
		_pause -= delta
		velocity = Vector2.ZERO
		return
	var to_target := _target - position
	var step := speed * delta
	if to_target.length() <= step:
		position = _target
		velocity = Vector2.ZERO
		_pause = _rng.randf_range(idle_min, idle_max)
		_pick_next()
		return
	var direction := to_target.normalized()
	velocity = direction * speed
	move_and_slide()
	var bounds := pasture.abs()
	position = position.clamp(bounds.position, bounds.end)
	# If blocked by the player or another sheep, pause briefly and pick a fresh target.
	if get_slide_collision_count() > 0:
		_pause = _rng.randf_range(0.4, 1.0)
		_pick_next()
	visual.flip_h = direction.x < 0.0


func _pick_next() -> void:
	var bounds := pasture.abs()
	_target = Vector2(
		_rng.randf_range(bounds.position.x, bounds.end.x),
		_rng.randf_range(bounds.position.y, bounds.end.y),
	)
