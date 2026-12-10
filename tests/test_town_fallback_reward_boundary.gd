extends RefCounted


func test_town_and_site_hubs_refuse_whole_map_but_keep_local_guidance() -> Dictionary:
	RunState.clear_unsafe_states()
	RunState.reset_new_run(1, "Town Map Boundary", "jonah")
	RunState.current_scene_id = "gath_hepher"
	var gath := _spawn_scene(GrayboxConfig.GATH_HEPHER_SCENE)
	await Engine.get_main_loop().process_frame
	var gath_hud: Node = gath.get_node("HUD")
	var gath_gate_before: Dictionary = RunState.map_guidance().get("active_gate", {})
	var gath_decision: Dictionary = gath_hud.call("_set_map", true)
	var gath_ok: bool = (
		not bool(gath_decision.get("ok", false))
		and not gath_hud.map_panel.visible
		and not Engine.get_main_loop().paused
		and not gath_gate_before.is_empty()
		and RunState.map_guidance().get("active_gate", {}) == gath_gate_before
	)
	gath.queue_free()
	await Engine.get_main_loop().process_frame

	RunState.durable["site"] = "tyre"
	RunState.current_scene_id = "blank_site"
	var blank := _spawn_scene(GrayboxConfig.BLANK_SITE_SCENE)
	await Engine.get_main_loop().process_frame
	var blank_hud: Node = blank.get_node("HUD")
	var blank_gate_before: Dictionary = RunState.map_guidance().get("active_gate", {})
	var blank_decision: Dictionary = blank_hud.call("_set_map", true)
	var blank_ok: bool = (
		not bool(blank_decision.get("ok", false))
		and not blank_hud.map_panel.visible
		and not Engine.get_main_loop().paused
		and not blank_gate_before.is_empty()
		and RunState.map_guidance().get("active_gate", {}) == blank_gate_before
	)
	blank.queue_free()
	await Engine.get_main_loop().process_frame

	RunState.current_scene_id = "overworld"
	var overworld := _spawn_scene(GrayboxConfig.OVERWORLD_SCENE)
	await Engine.get_main_loop().process_frame
	var ow_hud: Node = overworld.get_node("HUD")
	var ow_decision: Dictionary = ow_hud.call("_set_map", true)
	var ow_ok: bool = bool(ow_decision.get("ok", false)) and bool(ow_hud.map_panel.visible)
	ow_hud.call("_set_map", false)
	Engine.get_main_loop().paused = false
	overworld.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		gath_ok and blank_ok and ow_ok,
		"town/site hubs must refuse whole map while keeping local guidance, and overworld must still open it",
	)


func test_fallback_site_round_trip_preserves_name_exit_return_and_chapter_state() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("fallback_site_round_trip")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Fallback Child",
		RunState.new_run_save(1, "Fallback Child", "jonah"),
	)
	RunState.reset_new_run(1, "Fallback Child", "jonah")
	SaveService.record_story_flag("heard_call", true)
	SaveService.record_story_flag("cleared_the_call", true)
	SaveService.record_story_flag("chapter_clear_pending_the_call", false)
	SaveService.set_chapter("joppa_boarding")
	SaveService.set_site("tyre")
	RunState.current_scene_id = "blank_site"

	var blank := _spawn_scene(GrayboxConfig.BLANK_SITE_SCENE)
	await Engine.get_main_loop().process_frame
	var name_label: Label = blank.get_node("NameLabel")
	var exit_portal: Area2D = blank.get_node("ExitPortal")
	var expected_return: Vector2 = WorldMap.return_spawn("tyre")
	var target_spawn: Vector2 = exit_portal.get("target_spawn")
	var site_ok := (
		name_label.text == SiteRegistry.display_name("tyre")
		and str(exit_portal.get("target_scene_id")) == "overworld"
		and target_spawn.is_equal_approx(expected_return)
		and WorldMap.is_standable(target_spawn)
		and WorldMap.is_site_spawn(target_spawn)
		and str(RunState.durable.get("campaign_chapter", "")) == "joppa_boarding"
	)
	var moved: bool = TransitionService.request("overworld", target_spawn, true)
	await _wait_for_transition()
	var after_exit_ok := (
		moved
		and str(RunState.current_scene_id) == "overworld"
		and str(RunState.durable.get("campaign_chapter", "")) == "joppa_boarding"
		and bool((RunState.durable.get("story_flags", {}) as Dictionary).get("cleared_the_call", false))
	)
	if is_instance_valid(blank):
		blank.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		site_ok and after_exit_ok,
		"fallback site must show its name, offer a safe marker-side return exit, and preserve chapter state",
	)


func test_chapter_optional_rewards_stay_within_two_trophy_non_required_boundary() -> Dictionary:
	var jonah_rewards := ItemRegistry.rewards_for_campaign("jonah")
	var none_required := true
	for reward in jonah_rewards:
		var kind := str(reward.get("kind", ""))
		if kind == "required_key":
			none_required = false
	var count_ok := jonah_rewards.size() <= ItemRegistry.MAX_CHAPTER_REWARDS
	return _expect(
		count_ok and none_required,
		"Jonah chapter must have at most %d optional trophies/cosmetics and none required (found %d)" % [
			ItemRegistry.MAX_CHAPTER_REWARDS,
			jonah_rewards.size(),
		],
	)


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
