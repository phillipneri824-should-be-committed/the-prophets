extends RefCounted


func test_title_selector_precedes_slot_selection_and_blocks_future_campaign() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"campaign_selector_test"
	)
	_remove_paths(paths)
	var title := (
		load("res://scenes/graybox/title.tscn") as PackedScene
	).instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	title._start_new()
	var selector_visible: bool = title.campaign_panel.visible
	var slot_hidden: bool = not title.slot_panel.visible
	var future_index := -1
	for index in range(title.campaign_list.item_count):
		var entry: Dictionary = title.campaign_list.get_item_metadata(index)
		if not bool(entry.available):
			future_index = index
			break
	var selected_campaign: String = title._selected_campaign_id
	title._select_campaign_item(future_index)
	title._confirm_campaign()
	var stayed_in_selector: bool = (
		title.campaign_panel.visible and not title.slot_panel.visible
	)
	title._select_campaign_item(0)
	title._confirm_campaign()
	var reached_slot: bool = (
		not title.campaign_panel.visible
		and title.slot_panel.visible
		and title._panel_mode == "new"
	)
	title.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		selector_visible
		and slot_hidden
		and future_index >= 0
		and selected_campaign == "graybox-synthetic"
		and stayed_in_selector
		and reached_slot,
		"New Game must show campaign selection and reject future entries before slots",
	)


func test_completion_is_durable_idempotent_and_continues_at_final_state() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"campaign_completion_test"
	)
	_remove_paths(paths)
	var created := SaveService.create_slot(
		1,
		"Completed Run",
		RunState.new_run_save(1, "Completed Run"),
	)
	SaveService.select_slot(1)
	RunState.reset_new_run(1, "Completed Run")
	RunState.durable["arena_arrived"] = true
	RunState.acquire_item("synthetic-gate-key")
	var first := SaveService.complete_campaign()
	await _wait_for_transition()
	var first_durable: Dictionary = RunState.durable.duplicate(true)
	var first_inspected := SaveService.inspect_slot(1)
	var first_source := FileAccess.get_file_as_string(paths["1"])
	var second := SaveService.complete_campaign()
	await _wait_for_transition()
	var second_durable: Dictionary = RunState.durable.duplicate(true)
	var second_inspected := SaveService.inspect_slot(1)
	var second_source := FileAccess.get_file_as_string(paths["1"])
	var title_scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title := title_scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	title._open_slot_panel("continue")
	var completed_label: String = title.slot_list.get_item_text(0)
	title.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.reset_new_run()
	var continued := SaveService.continue_slot(1)
	await _wait_for_transition()
	var scene_path := str(
		Engine.get_main_loop().current_scene.get_scene_file_path()
	)
	var continued_again := SaveService.continue_slot(1)
	await _wait_for_transition()
	var repeated_scene_path := str(
		Engine.get_main_loop().current_scene.get_scene_file_path()
	)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		created.ok
		and first.ok
		and second.ok
		and first_durable == second_durable
		and first_inspected.durable == second_inspected.durable
		and first_source == second_source
		and bool(second_inspected.durable.campaign_completed)
		and (second_inspected.durable.inventory.optional_items as Array).is_empty()
		and (second_inspected.durable.rewards as Array).is_empty()
		and (second_inspected.durable.inventory.protected_key_items as Array).size() == 1
		and completed_label.contains("COMPLETED")
		and continued.ok
		and continued_again.ok
		and scene_path == GrayboxConfig.COMPLETION_SCENE
		and repeated_scene_path == GrayboxConfig.COMPLETION_SCENE,
		"completion must be stable, idempotent, durable, and safely resumable",
	)


func test_checkpoint_commit_failure_preserves_state_then_success_publishes() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"transactional_checkpoint_test"
	)
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Checkpoint Transaction",
		RunState.new_run_save(1, "Checkpoint Transaction"),
	)
	RunState.apply_save(SaveService.inspect_slot(1))
	RunState.transient["player_hp"] = 3
	RunState.enter_unsafe_state("transient-only")
	var previous_registered := RunState.registered_safe_save()
	var previous_durable := RunState.durable.duplicate(true)
	var previous_transient := RunState.transient.duplicate(true)
	var previous_checkpoint_transient := RunState._checkpoint_transient.duplicate(true)
	var previous_source := FileAccess.get_file_as_string(paths["1"])
	var checkpoint = load("res://scripts/actors/checkpoint.gd").new()
	var player := Node2D.new()
	player.add_to_group("player")
	var errors: Array[String] = []
	var state_changes := 0
	var on_error := func(message: String):
		errors.append(message)
	var on_state_changed := func():
		state_changes += 1
	SaveService.error_reported.connect(on_error)
	RunState.state_changed.connect(on_state_changed)

	SaveService.fail_next_atomic_write_for_tests("after_backup")
	checkpoint._on_body_entered(player)
	SaveService.error_reported.disconnect(on_error)
	RunState.state_changed.disconnect(on_state_changed)
	var failure_preserved := (
		RunState.registered_safe_save() == previous_registered
		and RunState.durable == previous_durable
		and RunState.transient == previous_transient
		and RunState._checkpoint_transient == previous_checkpoint_transient
		and FileAccess.get_file_as_string(paths["1"]) == previous_source
		and errors.size() == 1
		and not errors[0].is_empty()
		and state_changes == 0
	)

	var writes: Array[Dictionary] = []
	var on_written := func(path: String):
		writes.append({
			"registered": RunState.registered_safe_save(),
			"disk": JSON.parse_string(FileAccess.get_file_as_string(path)),
		})
	SaveService.save_written.connect(on_written)
	checkpoint._on_body_entered(player)
	SaveService.save_written.disconnect(on_written)
	var committed := SaveService.inspect_slot(1)
	var published := RunState.registered_safe_save()
	var write: Dictionary = writes[0] if not writes.is_empty() else {}
	checkpoint.free()
	player.free()
	_remove_paths(paths)
	SaveService.restore_default_paths()
	var failures: Array[String] = []
	if not failure_preserved:
		failures.append("failed checkpoint changed live or committed state")
	if not committed.ok:
		failures.append("successful checkpoint did not commit: %s" % committed.error)
	elif str(committed.durable.checkpoint_id) != "arena-checkpoint":
		failures.append("committed checkpoint identity was not adopted")
	if published.get("durable", {}).get("checkpoint_id", "") != "arena-checkpoint":
		failures.append("successful checkpoint was not registered")
	if RunState.transient["player_hp"] != 3:
		failures.append("successful checkpoint replaced its local snapshot")
	if RunState._checkpoint_transient != previous_transient:
		failures.append("successful checkpoint did not snapshot the accepted local state")
	if write.is_empty():
		failures.append("successful checkpoint did not emit its write")
	elif (
		write.registered.durable.checkpoint_id
			!= write.disk.durable.checkpoint_id
		or write.registered.scene_id != write.disk.scene_id
	):
		failures.append("write signal preceded boundary publication")
	return _expect(failures.is_empty(), "; ".join(failures))


func test_boundary_candidates_reject_stale_and_tampered_state_without_write() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"boundary_candidate_validation_test"
	)
	_remove_paths(paths)
	SaveService.create_slot(1, "Candidate", RunState.new_run_save(1, "Candidate"))
	RunState.apply_save(SaveService.inspect_slot(1))
	var source := FileAccess.get_file_as_string(paths["1"])
	var registered := RunState.registered_safe_save()
	var errors: Array[String] = []
	var on_error := func(message: String):
		errors.append(message)
	SaveService.error_reported.connect(on_error)

	var stale := RunState.build_safe_boundary_candidate(
		"arena",
		"arena-arrival",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	RunState.transient["player_hp"] = 3
	var stale_result := SaveService.commit_safe_boundary(stale)
	RunState.transient["player_hp"] = GrayboxConfig.STARTING_HP

	var tampered := RunState.build_safe_boundary_candidate(
		"arena",
		"arena-arrival",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	tampered["durable"]["campaign_state"] = "tampered"
	var tampered_result := SaveService.commit_safe_boundary(tampered)
	SaveService.error_reported.disconnect(on_error)
	var preserved: bool = (
		not stale_result.ok
		and not tampered_result.ok
		and errors.size() == 2
		and RunState.registered_safe_save() == registered
		and FileAccess.get_file_as_string(paths["1"]) == source
	)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		preserved,
		"stale or tampered boundary candidates must fail visibly without changing disk or live state",
	)


func test_completion_rejects_new_run_and_rolls_back_on_write_failure() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"campaign_completion_failure_test"
	)
	_remove_paths(paths)
	SaveService.create_slot(1, "Rollback", RunState.new_run_save(1, "Rollback"))
	RunState.reset_new_run(1, "Rollback")
	var before_arrival: Dictionary = SaveService.complete_campaign()
	var source_before := FileAccess.get_file_as_string(paths["1"])
	RunState.durable["arena_arrived"] = true
	RunState.acquire_item("synthetic-gate-key")
	RunState.transient["player_hp"] = 3
	var checkpoint_transient_before: Dictionary = RunState._checkpoint_transient.duplicate(true)
	FileAccess.open(paths["1"], FileAccess.WRITE).store_string("{corrupt")
	var corrupted_source := FileAccess.get_file_as_string(paths["1"])
	var failed: Dictionary = SaveService.complete_campaign()
	var source_after := FileAccess.get_file_as_string(paths["1"])
	var rolled_back := (
		not bool(RunState.durable.get("campaign_completed", false))
		and RunState.current_scene_id == "town"
		and RunState._checkpoint_transient == checkpoint_transient_before
	)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not before_arrival.ok
		and not failed.ok
		and rolled_back
		and source_before != corrupted_source
		and corrupted_source == source_after,
		"completion must require the arena and rollback live state after a failed write",
	)


func test_selector_programmatic_focus_and_cancel_preserve_campaign() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("campaign_selector_focus_test")
	_remove_paths(paths)
	var title := (
		load("res://scenes/graybox/title.tscn") as PackedScene
	).instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	title._start_new()
	var initial_selected: String = title._selected_campaign_id
	title._confirm_campaign()
	title._cancel_slot_panel()
	var restored_selected: String = title._selected_campaign_id
	var selector_visible: bool = title.campaign_panel.visible
	title.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		initial_selected == "graybox-synthetic"
		and restored_selected == initial_selected
		and selector_visible,
		"programmatic selection and cancel must preserve campaign selection",
	)


func test_completion_scene_and_action_are_available() -> Dictionary:
	var complete_scene := load(GrayboxConfig.COMPLETION_SCENE) as PackedScene
	var town_scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var failures: Array[String] = []
	if complete_scene == null:
		failures.append("stable completion scene is missing")
	if town_scene == null:
		failures.append("town scene is missing")
	else:
		var town := town_scene.instantiate()
		if town.get_node_or_null("CampaignCompletion") == null:
			failures.append("town is missing the synthetic completion action")
		town.free()
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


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
