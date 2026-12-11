extends CharacterBody2D

## The optional local animal (story 2.2). Harmless and skippable: interacting asks the Gath-hepher
## hub to play the aid Story Scene, which commits only when it finishes. Before the call (the call
## auto-starts on entry) and after the aid is done, interacting does nothing.

signal aid_requested(animal: Node)

@export var display_name: String = "Sheep"
@export var aid_flag: String = "aided_sheep"
@export var free_position: Vector2 = Vector2(320, 316)

@onready var visual: AnimatedSprite2D = $Visual
@onready var status_label: Label = $Status

var _walk_tween: Tween


func _ready() -> void:
	_refresh_status()
	if not RunState.state_changed.is_connected(_refresh_status):
		RunState.state_changed.connect(_refresh_status)


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_refresh_status):
		RunState.state_changed.disconnect(_refresh_status)


func interact() -> void:
	if bool(RunState.transient.get("dialogue_active", false)):
		return
	aid_requested.emit(self)


func is_helped() -> bool:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	return bool(flags.get(aid_flag, false))


## Acts only once the call is heard and the aid is not yet done (the hub's own gate).
func can_interact() -> bool:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	return bool(flags.get("heard_call", false)) and not is_helped()


func face(direction: Vector2) -> void:
	if direction == Vector2.ZERO or visual == null:
		return
	visual.flip_h = direction.x < 0.0


func hop(amount: float = 4.0) -> void:
	if visual == null:
		return
	var base_y := visual.position.y
	var tween := create_tween()
	tween.tween_property(visual, "position:y", base_y - amount, 0.08)
	tween.tween_property(visual, "position:y", base_y, 0.1)


func walk_to(target: Vector2, speed: float = 48.0) -> Tween:
	stop_walk()
	var distance := global_position.distance_to(target)
	var duration := distance / maxf(speed, 1.0)
	if duration <= 0.0:
		global_position = target
		return null
	face(target - global_position)
	_walk_tween = create_tween()
	_walk_tween.tween_property(self, "global_position", target, duration)
	return _walk_tween


func stop_walk() -> void:
	if _walk_tween != null and _walk_tween.is_valid():
		_walk_tween.kill()
	_walk_tween = null


func _refresh_status() -> void:
	if status_label == null:
		return
	if is_helped():
		status_label.text = "%s (free)" % display_name
		status_label.modulate = Color(0.85, 0.85, 0.85)
		if _walk_tween == null or not _walk_tween.is_valid():
			global_position = free_position
	else:
		status_label.text = display_name
		status_label.modulate = Color.WHITE
