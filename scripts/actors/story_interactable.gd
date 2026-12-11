extends CharacterBody2D

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

@export var dialogue_id: String = ""
@export var display_name: String = "Neighbour"
@export var once_flag: String = ""
@export var sprite_frames: SpriteFrames

## Nameplate above the head (prototype NameTag). Hidden while a chat is open, so the bubble's tail
## never lands on it.
@onready var visual: AnimatedSprite2D = $Visual
@onready var status_label: Label = $Status
## "[E] Talk" above the nameplate: shown only in reach and once the NPC can be talked to.
@onready var prompt_label: Label = get_node_or_null("Prompt") as Label

var _busy := false
var _walk_tween: Tween


func _ready() -> void:
	if sprite_frames != null:
		visual.sprite_frames = sprite_frames
	if visual.sprite_frames != null and visual.sprite_frames.has_animation(&"idle_down"):
		visual.play(&"idle_down")
	UiTheme.style_world_label(status_label, UiTheme.NAMETAG_TEXT)
	if prompt_label != null:
		UiTheme.style_world_label(prompt_label, UiTheme.PROMPT_TEXT)
		prompt_label.visible = false
	_refresh_status()
	if not RunState.state_changed.is_connected(_refresh_status):
		RunState.state_changed.connect(_refresh_status)


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_refresh_status):
		RunState.state_changed.disconnect(_refresh_status)


func _process(_delta: float) -> void:
	var chat_open := bool(RunState.transient.get("dialogue_active", false))
	status_label.visible = not chat_open
	if prompt_label != null:
		prompt_label.visible = _talkable() and not chat_open and not _busy and _player_in_reach()


func interact() -> void:
	if _busy:
		return
	if bool(RunState.transient.get("dialogue_active", false)):
		return
	if not _talkable():
		# Prototype: call scene owns the first greeting.
		return
	status_label.text = _neighbor_line()
	_busy = true
	await get_tree().create_timer(1.2).timeout
	_busy = false
	_refresh_status()


## Talkable once the call has been heard. Before that the call scene owns the greeting.
## Acts only when it would answer. Before the call, or mid-line, it does not take E from a villager.
func can_interact() -> bool:
	return _talkable() and not _busy


func _talkable() -> bool:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	return bool(flags.get("heard_call", false))


## Jonah's interact zone (the same overlap top_down_player uses) contains this NPC.
func _player_in_reach() -> bool:
	if not is_inside_tree():
		return false
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var player := scene.get_node_or_null("Player")
	if player == null:
		return false
	var reach := player.get_node_or_null("InteractionArea") as Area2D
	return reach != null and reach.get_overlapping_bodies().has(self)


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
