extends RefCounted


func test_safe_transitions_work_in_both_directions() -> Dictionary:
	var failures: Array[String] = []
	TransitionService.request("town", GrayboxConfig.SAFE_SPAWNS["town"], false)
	await _wait_for_transition()
	if Engine.get_main_loop().current_scene.get_scene_file_path() != GrayboxConfig.TOWN_SCENE:
		failures.append("town arrival did not load")

	TransitionService.request("arena", GrayboxConfig.SAFE_SPAWNS["arena"], false)
	await _wait_for_transition()
	if Engine.get_main_loop().current_scene.get_scene_file_path() != GrayboxConfig.ARENA_SCENE:
		failures.append("arena arrival did not load")

	RunState.set_safe_boundary(
		"arena",
		"arena-checkpoint",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	RunState.transient["player_hp"] = 1
	var player: Node = Engine.get_main_loop().current_scene.get_node("Player")
	player.take_damage(1)
	await _wait_for_transition()
	if RunState.transient.get("player_hp") != GrayboxConfig.STARTING_HP:
		failures.append("checkpoint recovery did not restore player HP")
	if RunState.durable.get("checkpoint_id") != "arena-checkpoint":
		failures.append("checkpoint recovery changed durable checkpoint identity")

	TransitionService.request("town", GrayboxConfig.SAFE_SPAWNS["town"], false)
	await _wait_for_transition()
	if Engine.get_main_loop().current_scene.get_scene_file_path() != GrayboxConfig.TOWN_SCENE:
		failures.append("return transition did not load")

	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func test_arrival_save_failure_preserves_boundary_and_success_waits_for_commit() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"transactional_transition_test"
	)
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Transition Transaction",
		RunState.new_run_save(1, "Transition Transaction"),
	)
	RunState.apply_save(SaveService.inspect_slot(1))
	var previous_registered := RunState.registered_safe_save()
	var previous_durable := RunState.durable.duplicate(true)
	var previous_checkpoint_transient := RunState._checkpoint_transient.duplicate(true)
	var previous_source := FileAccess.get_file_as_string(paths["1"])
	var completed_scenes: Array[String] = []
	var completed_boundaries: Array[bool] = []
	var errors: Array[String] = []
	var on_finished := func(scene_id: String):
		completed_scenes.append(scene_id)
		var inspected := SaveService.inspect_slot(1)
		var at_signal := RunState.registered_safe_save()
		completed_boundaries.append(
			inspected.ok
			and str(inspected.durable.checkpoint_id) == "arena-arrival"
			and str(at_signal.durable.checkpoint_id) == "arena-arrival"
		)
	var on_error := func(message: String):
		errors.append(message)
	TransitionService.transition_finished.connect(on_finished)
	SaveService.error_reported.connect(on_error)

	SaveService.fail_next_atomic_write_for_tests("after_backup")
	var failed_request := TransitionService.request(
		"arena",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	await _wait_for_transition()
	var failure_preserved := (
		RunState.registered_safe_save() == previous_registered
		and RunState.durable == previous_durable
		and RunState._checkpoint_transient == previous_checkpoint_transient
		and FileAccess.get_file_as_string(paths["1"]) == previous_source
	)
	var loaded_after_failure: bool = (
		Engine.get_main_loop().current_scene.get_scene_file_path()
		== GrayboxConfig.ARENA_SCENE
	)
	var failure_finished_count := completed_scenes.size()

	var boundary_at_write: Array[Dictionary] = []
	var on_written := func(path: String):
		var observed: Dictionary = {
			"registered": RunState.registered_safe_save(),
			"disk": JSON.parse_string(FileAccess.get_file_as_string(path)),
		}
		boundary_at_write.append(observed)
	SaveService.save_written.connect(on_written)
	var succeeded_request := TransitionService.request(
		"arena",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	await _wait_for_transition()
	SaveService.save_written.disconnect(on_written)
	TransitionService.transition_finished.disconnect(on_finished)
	SaveService.error_reported.disconnect(on_error)
	var committed := SaveService.inspect_slot(1)
	var registered := RunState.registered_safe_save()
	var write_observation: Dictionary = (
		boundary_at_write[0] if not boundary_at_write.is_empty() else {}
	)
	var boundary_at_success: bool = (
		committed.ok
		and str(committed.durable.checkpoint_id) == "arena-arrival"
		and registered.durable.checkpoint_id == "arena-arrival"
		and not write_observation.is_empty()
		and write_observation.registered.durable.checkpoint_id
			== write_observation.disk.durable.checkpoint_id
		and write_observation.registered.scene_id
			== write_observation.disk.scene_id
	)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	var failures: Array[String] = []
	if not failed_request or not succeeded_request:
		failures.append("arrival transition request was refused")
	if not failure_preserved:
		failures.append("failed arrival changed recovery or committed state")
	if not loaded_after_failure:
		failures.append("failed arrival did not keep the destination loaded")
	if failure_finished_count != 0:
		failures.append("failed arrival emitted transition success")
	if errors.size() != 1 or errors[0].is_empty():
		failures.append("failed arrival did not report its save error")
	if completed_scenes != ["arena"]:
		failures.append("successful arrival did not emit exactly once")
	if completed_boundaries != [true]:
		failures.append("transition success was emitted before boundary publication")
	if not boundary_at_success:
		failures.append("arrival success did not commit before publishing")
	if RunState.has_unsafe_state():
		failures.append("arrival transition left an unsafe state registered")
	return _result(failures)


func _wait_for_transition() -> void:
	for _frame in range(20):
		await Engine.get_main_loop().process_frame
		if not TransitionService.is_transitioning():
			return


func _remove_paths(paths: Dictionary) -> void:
	var unique: Array[String] = []
	for key in paths:
		var path: String = str(paths[key])
		if unique.has(path):
			continue
		unique.append(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	if paths.has("directory"):
		DirAccess.remove_absolute(str(paths["directory"]))


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}


func _result(failures: Array[String]) -> Dictionary:
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}
