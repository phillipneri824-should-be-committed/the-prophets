extends Area2D

## Supply-crate objective: interact completes the odd-job while active.

@onready var _prompt: Label = $Prompt

var _player_near := false
var _odd_job: Node = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	call_deferred("_bind_odd_job")
	_update_prompt()


func _bind_odd_job() -> void:
	var node: Node = self
	while node != null:
		var job := node.get_node_or_null("HubOddJob")
		if job != null:
			_odd_job = job
			break
		node = node.get_parent()
	if _odd_job != null and _odd_job.has_signal("status_changed"):
		if not _odd_job.status_changed.is_connected(_on_odd_job_status_changed):
			_odd_job.status_changed.connect(_on_odd_job_status_changed)


func _on_odd_job_status_changed(_new_status: int) -> void:
	_update_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if not _player_near:
		return
	if _is_input_echo(event):
		return
	if event.is_action_pressed("interact"):
		if _odd_job != null and _odd_job.has_method("try_complete_objective"):
			if bool(_odd_job.call("try_complete_objective")):
				get_viewport().set_input_as_handled()
		_update_prompt()


func _is_input_echo(event: InputEvent) -> bool:
	if event is InputEventKey:
		return (event as InputEventKey).echo
	if event is InputEventJoypadButton:
		return (event as InputEventJoypadButton).echo
	return false


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		_player_near = true
		_update_prompt()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		_player_near = false
		_update_prompt()


func _update_prompt() -> void:
	if _prompt == null:
		return
	var show := false
	if _player_near and _odd_job != null and _odd_job.has_method("is_active"):
		show = bool(_odd_job.call("is_active"))
	_prompt.visible = show