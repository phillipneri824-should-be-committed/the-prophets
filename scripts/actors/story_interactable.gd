extends CharacterBody2D

@export var dialogue_id: String = ""
@export var display_name: String = "Neighbour"
@export var once_flag: String = ""
@export var sprite_frames: SpriteFrames

@onready var visual: AnimatedSprite2D = $Visual
@onready var status_label: Label = $Status

var _busy := false
var _walk_tween: Tween


func _ready() -> void:
	if sprite_frames != null:
		visual.sprite_frames = sprite_frames
	if visual.sprite_frames != null and visual.sprite_frames.has_animation(&"idle_down"):
		visual.play(&"idle_down")
	_refresh_status()
	if not RunState.state_changed.is_connected(_refresh_status):
		RunState.state_changed.connect(_refresh_status)


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_refresh_status):
		RunState.state_changed.disconnect(_refresh_status)


func interact() -> void:
	if _busy:
		return
	if bool(RunState.transient.get("dialogue_active", false)):
		return
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	if not bool(flags.get("heard_call", false)):
		# Prototype: call scene owns the first greeting.
		return
	status_label.text = _neighbor_line()
	_busy = true
	await get_tree().create_timer(1.2).timeout
	_busy = false
	_refresh_status()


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


func neighbor_line_for_tests() -> String:
	return _neighbor_line()


func _neighbor_line() -> String:
	var replies: Dictionary = RunState.durable.get("reply_memory", {})
	var reply := str(replies.get("call_reply", ""))
	match reply:
		"enemies":
			return "You shouted about Nineveh, then ran off west. Joppa is the other way!"
		"silent":
			return "You went so quiet this morning, Jonah. Then off you ran!"
		_:
			return "Morning, Jonah!"


func _refresh_status() -> void:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	if bool(flags.get("heard_call", false)):
		status_label.text = "Neighbour"
		status_label.modulate = Color(0.85, 0.85, 0.85)
	else:
		status_label.text = display_name
		status_label.modulate = Color.WHITE
