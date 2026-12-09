extends RefCounted

const MapSafety = preload("res://scripts/ui/map_safety.gd")


func test_west_gate_blocked_before_call() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("departure_before_call")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Before Call",
		RunState.new_run_save(1, "Before Call", "jonah"),
	)
	RunState.reset_new_run(1, "Before Call", "jonah")
	var hub := _spawn_scene(GrayboxConfig.GATH_HEPHER_SCENE)
	await Engine.get_main_loop().process_frame
	var result: Dictionary = hub.trigger_west_gate_departure()
	var scene_after := str(RunState.current_scene_id)
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.reset_new_run()
	return _expect(
		not bool(result.get("ok", false))
		and not bool(result.get("cleared", false))
		and scene_after == "gath_hepher",
		"west gate must stay closed before heard_call",
	)


func test_west_gate_clears_chapter_and_hands_off_to_boarding() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("departure_chapter_clear")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Depart Child",
		RunState.new_run_save(1, "Depart Child", "jonah"),
	)
	RunState.reset_new_run(1, "Depart Child", "jonah")
	SaveService.remember_reply("call_reply", "enemies")
	SaveService.record_story_flag("heard_call", true)
	SaveService.record_story_flag("chapter_clear_pending_the_call", true)
	SaveService.set_narrative_charge("nineveh_warning")
	var hub := _spawn_scene(GrayboxConfig.GATH_HEPHER_SCENE)
	await Engine.get_main_loop().process_frame
	var depart: Dictionary = hub.trigger_west_gate_departure()
	await _wait_for_transition()
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	var gate: Dictionary = RunState.map_guidance().get("active_gate", {})
	var chapter := str(RunState.durable.get("campaign_chapter", ""))
	var scene_id := str(RunState.current_scene_id)
	var completed := bool(RunState.durable.get("completed", false))
	var loaded: Dictionary = SaveService.inspect_slot(1)
	var disk_flags: Dictionary = loaded.get("durable", {}).get("story_flags", {})
	if is_instance_valid(hub):
		hub.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		bool(depart.get("ok", false))
		and bool(depart.get("cleared", false))
		and scene_id == "overworld"
		and chapter == "joppa_boarding"
		and not completed
		and str(gate.get("to_site", "")) == "joppa"
		and bool(flags.get("cleared_the_call", false))
		and not bool(flags.get("chapter_clear_pending_the_call", false))
		and bool(disk_flags.get("cleared_the_call", false)),
		"leaving west after call must clear chapter, save, and hand off to joppa_boarding on overworld",
	)


func test_return_to_gath_hepher_does_not_replay_or_reclear() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("departure_return")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Return Child",
		RunState.new_run_save(1, "Return Child", "jonah"),
	)
	RunState.reset_new_run(1, "Return Child", "jonah")
	SaveService.record_story_flag("heard_call", true)
	SaveService.record_story_flag("cleared_the_call", true)
	SaveService.record_story_flag("chapter_clear_pending_the_call", false)
	SaveService.set_chapter("joppa_boarding")
	var hub := _spawn_scene(GrayboxConfig.GATH_HEPHER_SCENE)
	await Engine.get_main_loop().create_timer(1.0).timeout
	var runner: Node = hub.get_node("StorySceneRunner")
	var replayed := bool(runner.is_active())
	var second_depart: Dictionary = hub.trigger_west_gate_departure()
	await _wait_for_transition()
	if is_instance_valid(hub):
		hub.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		not replayed
		and bool(second_depart.get("ok", false))
		and not bool(second_depart.get("cleared", false)),
		"returning to Gath-hepher must not replay call or re-clear chapter",
	)


func test_map_safety_blocks_unsafe_states_and_allows_safe_hubs() -> Dictionary:
	var safe_gath := MapSafety.evaluate({
		"scene_id": "gath_hepher",
		"map_allowed": true,
		"safe_scene_ids": ["gath_hepher", "overworld"],
		"transitioning": false,
		"world_paused": false,
		"pause_visible": false,
		"dialogue_active": false,
		"modal_active": false,
		"interaction_active": false,
	})
	var safe_overworld := MapSafety.evaluate({
		"scene_id": "overworld",
		"map_allowed": true,
		"safe_scene_ids": ["gath_hepher", "overworld"],
		"transitioning": false,
		"world_paused": false,
		"pause_visible": false,
		"dialogue_active": false,
		"modal_active": false,
		"interaction_active": false,
	})
	var blocked_dialogue := MapSafety.evaluate({
		"scene_id": "gath_hepher",
		"map_allowed": true,
		"safe_scene_ids": ["gath_hepher", "overworld"],
		"dialogue_active": true,
	})
	var blocked_pause := MapSafety.evaluate({
		"scene_id": "overworld",
		"map_allowed": true,
		"safe_scene_ids": ["gath_hepher", "overworld"],
		"pause_visible": true,
	})
	var blocked_interaction := MapSafety.evaluate({
		"scene_id": "gath_hepher",
		"map_allowed": true,
		"safe_scene_ids": ["gath_hepher", "overworld"],
		"interaction_active": true,
	})
	var blocked_adventure := MapSafety.evaluate({
		"scene_id": "arena",
		"map_allowed": false,
		"safe_scene_ids": ["gath_hepher", "overworld"],
	})
	return _expect(
		bool(safe_gath.ok)
		and bool(safe_overworld.ok)
		and not bool(blocked_dialogue.ok)
		and not bool(blocked_pause.ok)
		and not bool(blocked_interaction.ok)
		and not bool(blocked_adventure.ok),
		"map must open in safe hubs and stay unavailable during dialogue/pause/interaction/adventure",
	)


func test_overworld_scene_loads_with_portals_and_arrow() -> Dictionary:
	RunState.clear_unsafe_states()
	RunState.reset_new_run(1, "Overworld Smoke", "jonah")
	var overworld := _spawn_scene(GrayboxConfig.OVERWORLD_SCENE)
	await Engine.get_main_loop().process_frame
	var ok := (
		overworld.has_node("Map/Sites/GathHepher/Portal")
		and overworld.has_node("Map/Sites/Joppa/Portal")
		and overworld.has_node("GateArrowHud/ArrowLabel")
		and overworld.has_node("Player")
	)
	overworld.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.reset_new_run()
	return _expect(ok, "overworld scene must include the Near East map with site portals, arrow HUD, and player")


func _spawn_scene(path: String) -> Node:
	var scene := load(path) as PackedScene
	var instance := scene.instantiate()
	Engine.get_main_loop().root.add_child(instance)
	return instance


func _wait_for_transition() -> void:
	var tree: SceneTree = Engine.get_main_loop()
	for _i in range(30):
		if not TransitionService.is_transitioning():
			break
		await tree.process_frame
	await tree.process_frame


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}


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
