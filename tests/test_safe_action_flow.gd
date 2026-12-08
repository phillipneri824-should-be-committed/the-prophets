extends RefCounted


func test_unsafe_partial_states_never_write_and_always_offer_cancel() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("unsafe_action_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Unsafe", RunState.new_run_save(1, "Unsafe"))
	SaveService.select_slot(1)
	RunState.set_safe_boundary(
		"town",
		"town-arrival",
		GrayboxConfig.SAFE_SPAWNS["town"],
	)
	var before := FileAccess.get_file_as_string(paths["1"])
	var failures: Array[String] = []
	for state in ["dialogue", "menu", "map", "transition", "transient-only"]:
		RunState.enter_unsafe_state(state)
		var result: Dictionary = SaveService.request_safe_action("save")
		if result.get("ok", false) or not result.get("prompt", "").is_empty() == false:
			failures.append("%s request did not offer a safe no-write prompt" % state)
		if result.get("wrote", true):
			failures.append("%s request wrote unsafe state" % state)
		RunState.leave_unsafe_state(state)
	if FileAccess.get_file_as_string(paths["1"]) != before:
		failures.append("unsafe requests changed committed bytes")
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _result(failures)


func test_safe_close_and_quit_write_registered_boundary_only() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("safe_exit_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Exit", RunState.new_run_save(1, "Exit"))
	SaveService.select_slot(1)
	var registered: Dictionary = RunState.set_safe_boundary(
		"arena",
		"arena-checkpoint",
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
	)
	RunState.transient["player_hp"] = 1
	RunState.pending_spawn = Vector2(500, 200)
	var close_result := SaveService.request_safe_action("close")
	var close_save := _read_json(paths["1"])
	RunState.set_safe_boundary(
		"town",
		"town-arrival",
		GrayboxConfig.SAFE_SPAWNS["town"],
	)
	var quit_result := SaveService.request_safe_action("quit")
	var quit_save := _read_json(paths["1"])
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		close_result.ok
		and close_result.wrote
		and close_result.get("continue_exit", false)
		and quit_result.ok
		and quit_result.wrote
		and quit_result.get("continue_exit", false)
		and close_save.scene_id == "arena"
		and close_save.spawn_position == registered.spawn_position
		and quit_save.scene_id == "town"
		and quit_save.spawn_position == [96.0, 272.0],
		"safe exit actions must commit the registered boundary, not live partial position or HP",
	)


func test_exit_write_failure_blocks_exit_and_preserves_previous_save() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("failed_exit_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Exit Failure", RunState.new_run_save(1, "Exit Failure"))
	SaveService.select_slot(1)
	RunState.set_safe_boundary(
		"arena",
		"arena-arrival",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	var before := FileAccess.get_file_as_string(paths["1"])
	if not SaveService.has_method("fail_next_atomic_write_for_tests"):
		_remove_paths(paths)
		SaveService.restore_default_paths()
		return _expect(false, "exit failure needs deterministic write simulation")
	SaveService.fail_next_atomic_write_for_tests("after_backup")
	var result := SaveService.request_safe_action("quit")
	var after := FileAccess.get_file_as_string(paths["1"])
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not result.ok
		and not result.get("continue_exit", true)
		and not result.get("wrote", true)
		and before == after,
		"failed close/quit write must block exit and preserve the previous save",
	)


func test_pause_action_commits_then_returns_to_menu_safely() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("paused_action_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Paused", RunState.new_run_save(1, "Paused"))
	SaveService.select_slot(1)
	RunState.set_safe_boundary(
		"town",
		"town-arrival",
		GrayboxConfig.SAFE_SPAWNS["town"],
	)
	var hud := (
		load("res://scenes/graybox/hud.tscn") as PackedScene
	).instantiate()
	Engine.get_main_loop().root.add_child(hud)
	await Engine.get_main_loop().process_frame
	hud._set_pause(true)
	var result: Dictionary = hud._request_manual_save()
	var remained_paused: bool = Engine.get_main_loop().paused
	var remained_unsafe: bool = RunState.unsafe_reason() == "menu"
	hud._set_pause(false)
	hud.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		result.ok
		and bool(result.get("wrote", false))
		and remained_paused
		and remained_unsafe,
		"pause-menu save must authorize one safe snapshot and restore the menu state afterward",
	)


func test_map_and_unsafe_save_prompt_choices_are_reusable_and_write_free() -> Dictionary:
	var prompt_scene := load("res://scenes/graybox/unsafe_state_prompt.tscn") as PackedScene
	var failures: Array[String] = []
	if prompt_scene == null:
		return _expect(false, "one reusable unsafe-state prompt scene is required")
	var prompt := prompt_scene.instantiate()
	Engine.get_main_loop().root.add_child(prompt)
	await Engine.get_main_loop().process_frame
	var confirmed: Array[bool] = []
	var cancelled: Array[bool] = []
	prompt.decision_confirmed.connect(func(): confirmed.append(true))
	prompt.decision_cancelled.connect(func(): cancelled.append(true))
	prompt.show_decision("The world is changing. Return to play without saving.", "BACK", "CANCEL")
	prompt._confirm_decision()
	prompt.show_decision("The map is unavailable right now.", "BACK", "CANCEL")
	prompt._cancel_decision()
	if confirmed.size() != 1 or cancelled.size() != 1:
		failures.append("prompt confirm and cancel paths did not remain distinct")
	if prompt.visible:
		failures.append("resolved prompt did not close")
	prompt.queue_free()
	await Engine.get_main_loop().process_frame
	return _result(failures)


func test_unavailable_hud_map_request_prompts_without_pause_or_write() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("hud_map_prompt_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Map", RunState.new_run_save(1, "Map"))
	SaveService.select_slot(1)
	RunState.set_safe_boundary(
		"town",
		"town-arrival",
		GrayboxConfig.SAFE_SPAWNS["town"],
	)
	var source_before := FileAccess.get_file_as_string(paths["1"])
	var hud := (
		load("res://scenes/graybox/hud.tscn") as PackedScene
	).instantiate()
	hud.map_allowed = false
	Engine.get_main_loop().root.add_child(hud)
	await Engine.get_main_loop().process_frame
	var event := InputEventAction.new()
	event.action = "map"
	event.pressed = true
	hud._unhandled_input(event)
	await Engine.get_main_loop().process_frame
	var prompted: bool = hud.unsafe_prompt.visible
	var not_paused: bool = not Engine.get_main_loop().paused
	var unchanged := FileAccess.get_file_as_string(paths["1"]) == source_before
	hud.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		prompted and not_paused and unchanged,
		"an unavailable map request must prompt, stay write-free, and not expose a partial map",
	)


func test_sixth_slot_prompt_has_only_existing_slot_actions_and_no_write() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("sixth_prompt_test")
	_remove_paths(paths)
	for slot_id in range(1, 6):
		SaveService.create_slot(
			slot_id,
			"Slot %d" % slot_id,
			RunState.new_run_save(slot_id, "Slot %d" % slot_id),
		)
	var title := (
		load("res://scenes/graybox/title.tscn") as PackedScene
	).instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	var before := _all_slot_bytes(paths)
	title._start_new()
	title._select_campaign_item(0)
	title._confirm_campaign()
	var prompt_visible: bool = title.unsafe_prompt.visible
	var prompt_text: String = title.unsafe_prompt.message_label.text
	title.unsafe_prompt._confirm_decision()
	var resolved_to_continue: bool = (
		title.slot_panel.visible and title._panel_mode == "continue"
	)
	var after := _all_slot_bytes(paths)
	title.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		prompt_visible
		and prompt_text.contains("five")
		and prompt_text.contains("delete")
		and resolved_to_continue
		and before == after,
		"sixth-slot flow must expose reuse immediately and resolve to Continue without a write",
	)


func test_continue_restores_both_scene_directions_without_partial_state() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("bidirectional_continue_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Two Way", RunState.new_run_save(1, "Two Way"))
	SaveService.select_slot(1)
	var directions: Array[Dictionary] = [
		{
			"scene": "town",
			"checkpoint": "town-arrival",
			"spawn": GrayboxConfig.SAFE_SPAWNS["town"],
		},
		{
			"scene": "arena",
			"checkpoint": "arena-checkpoint",
			"spawn": GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
		},
	]
	var failures: Array[String] = []
	for direction in directions:
		var written := SaveService.write_safe(RunState.set_safe_boundary(
			str(direction.scene),
			str(direction.checkpoint),
			direction.spawn,
		))
		RunState.enter_unsafe_state("dialogue")
		var continued := SaveService.continue_slot(1)
		await _wait_for_transition()
		var scene_path := str(
			Engine.get_main_loop().current_scene.get_scene_file_path()
		)
		var player: Node = Engine.get_main_loop().current_scene.get_node_or_null("Player")
		var post_continue_save := SaveService.request_safe_action("save")
		if (
			not written.ok
			or not continued.ok
			or not post_continue_save.ok
			or scene_path != GrayboxConfig.scene_path(str(direction.scene))
			or player == null
			or not (player.global_position as Vector2).is_equal_approx(direction.spawn)
			or RunState.has_unsafe_state()
		):
			failures.append("Continue or immediate safe action failed for %s" % direction.scene)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _result(failures)


func _read_json(path: String) -> Dictionary:
	var parser := JSON.new()
	var data: Dictionary = {}
	if parser.parse(FileAccess.get_file_as_string(path)) == OK and parser.data is Dictionary:
		data = parser.data.duplicate(true)
	return data


func _all_slot_bytes(paths: Dictionary) -> Array[String]:
	var values: Array[String] = []
	for slot_id in range(1, SaveSchema.SLOT_COUNT + 1):
		values.append(FileAccess.get_file_as_string(str(paths[str(slot_id)])))
	return values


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
