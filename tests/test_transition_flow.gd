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


func _wait_for_transition() -> void:
	for _frame in range(20):
		await Engine.get_main_loop().process_frame
		if not TransitionService.is_transitioning():
			return
