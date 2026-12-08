extends Node

signal transition_started(scene_id: String)
signal transition_finished(scene_id: String)

var _busy := false


func request(
	scene_id: String,
	spawn: Vector2 = Vector2.ZERO,
	save_arrival: bool = true,
) -> bool:
	if _busy:
		return false
	var path := GrayboxConfig.scene_path(scene_id)
	if path.is_empty():
		push_error("Transition refused unknown scene: %s" % scene_id)
		return false
	_busy = true
	RunState.enter_unsafe_state("transition")
	transition_started.emit(scene_id)
	_transition.call_deferred(scene_id, path, spawn, save_arrival)
	return true


func request_checkpoint_recovery(scene_id: String, spawn: Vector2) -> bool:
	return request(scene_id, spawn, false)


func _transition(scene_id: String, path: String, spawn: Vector2, save_arrival: bool) -> void:
	var arrival_spawn: Vector2 = spawn
	if arrival_spawn == Vector2.ZERO:
		arrival_spawn = GrayboxConfig.SAFE_SPAWNS[scene_id] as Vector2
	RunState.current_scene_id = scene_id
	RunState.pending_spawn = arrival_spawn
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		_busy = false
		RunState.leave_unsafe_state("transition")
		push_error("Could not load transition scene %s" % path)
		return
	await get_tree().process_frame
	if save_arrival:
		var candidate := RunState.build_safe_boundary_candidate(
			scene_id,
			"%s-arrival" % scene_id,
			arrival_spawn,
		)
		var committed := SaveService.commit_safe_boundary(candidate)
		if not committed.ok:
			_busy = false
			RunState.leave_unsafe_state("transition")
			return
	RunState.leave_unsafe_state("transition")
	transition_finished.emit(scene_id)
	_busy = false


func is_transitioning() -> bool:
	return _busy


func go_to_title() -> void:
	get_tree().paused = false
	_busy = false
	RunState.clear_unsafe_states()
	_load_title.call_deferred()


func _load_title() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/graybox/title.tscn")
	if error != OK:
		push_error("Could not return to title scene (error %s)." % error)
