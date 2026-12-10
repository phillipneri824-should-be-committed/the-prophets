extends RefCounted

const SceneCatalog = preload("res://scripts/dialogue/scene_catalog.gd")
const StorySceneRunnerScene = preload("res://scenes/ui/story_scene_runner.tscn")
const MapSafety = preload("res://scripts/ui/map_safety.gd")


func test_jonah_campaign_starts_at_gath_hepher_call() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("jonah_start_gath")
	_remove_paths(paths)
	var save := RunState.new_run_save(1, "Jonah Child", "jonah")
	var created := SaveService.create_slot(1, "Jonah Child", save)
	var validated := SaveSchema.validate_save(save)
	RunState.reset_new_run(1, "Jonah Child", "jonah")
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		created.ok
		and validated.ok
		and str(save.scene_id) == "gath_hepher"
		and str(save.durable.campaign_chapter) == "the_call"
		and str(save.durable.site) == "gath_hepher"
		and str(save.durable.narrative_charge) == ""
		and str(RunState.current_scene_id) == "gath_hepher"
		and GrayboxConfig.scene_path("gath_hepher") == GrayboxConfig.GATH_HEPHER_SCENE,
		"Jonah new runs must open at Gath-hepher / the_call",
	)


func test_scene_catalog_loads_prototype_jonah_call() -> Dictionary:
	SceneCatalog.reload()
	var scene := SceneCatalog.get_scene("jonah_call")
	var steps: Array = scene.get("steps", [])
	var has_ask := false
	var reply_ids: Array[String] = []
	for step in steps:
		if typeof(step) == TYPE_DICTIONARY and (step as Dictionary).has("ask"):
			has_ask = true
			for reply in (step as Dictionary).get("replies", []):
				if reply is Dictionary:
					reply_ids.append(str(reply.id))
	return _expect(
		SceneCatalog.has_id("jonah_call")
		and not SceneCatalog.has_id("dlg.gath.not_real")
		and has_ask
		and reply_ids.has("enemies")
		and reply_ids.has("silent")
		and not reply_ids.has("reply.guard-duty"),
		"prototype jonah_call must expose enemies/silent replies only",
	)


func test_story_scene_advances_and_blocks_map() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("jonah_dialogue_pages")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Dialogue Child",
		RunState.new_run_save(1, "Dialogue Child", "jonah"),
	)
	RunState.reset_new_run(1, "Dialogue Child", "jonah")
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	# Cancel auto-start delay race by aborting then replaying controlled.
	var runner: Node = hub.get_node("StorySceneRunner")
	if bool(runner.is_active()):
		runner.abort()
		await Engine.get_main_loop().process_frame
	var started: Dictionary = runner.play("jonah_call")
	await Engine.get_main_loop().process_frame
	var kind0: String = str(runner.step_kind())
	runner._advance_page()
	await _wait_frames(3)
	var kind1: String = str(runner.step_kind())
	var map_blocked: Dictionary = MapSafety.evaluate({
		"scene_id": "gath_hepher",
		"map_allowed": true,
		"safe_scene_ids": ["gath_hepher"],
		"transitioning": false,
		"world_paused": false,
		"pause_visible": false,
		"dialogue_active": RunState.transient.get("dialogue_active", false),
		"modal_active": false,
		"interaction_active": false,
	})
	Engine.get_main_loop().paused = true
	var paused_kind: String = str(runner.step_kind())
	_press_key(runner, KEY_ENTER)
	await Engine.get_main_loop().process_frame
	var kind_while_paused: String = str(runner.step_kind())
	Engine.get_main_loop().paused = false
	runner.abort()
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.reset_new_run()
	return _expect(
		bool(started.get("ok", false))
		and kind0 != ""
		and kind1 != ""
		and not bool(map_blocked.ok)
		and paused_kind == kind_while_paused,
		"Story Scene must advance, block map, and freeze while paused",
	)


func test_reply_memory_enemies_and_silent_both_open_joppa() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("jonah_reply_memory")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Reply Child",
		RunState.new_run_save(1, "Reply Child", "jonah"),
	)
	var enemies_result := await _play_call_choosing("enemies")
	var silent_result := await _play_call_choosing("silent")
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.reset_new_run()
	return _expect(
		bool(enemies_result.ok)
		and bool(silent_result.ok)
		and str(enemies_result.reply) == "enemies"
		and str(silent_result.reply) == "silent"
		and str(enemies_result.gate) == "joppa"
		and str(silent_result.gate) == "joppa"
		and str(enemies_result.charge) == "nineveh_warning"
		and str(silent_result.charge) == "nineveh_warning"
		and bool(enemies_result.heard_call)
		and bool(silent_result.heard_call),
		"both prototype replies must flee to Joppa (enemies=%s silent=%s)"
		% [enemies_result, silent_result],
	)


func test_abort_does_not_commit_reply() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("jonah_abort_reply")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Abort Child",
		RunState.new_run_save(1, "Abort Child", "jonah"),
	)
	RunState.reset_new_run(1, "Abort Child", "jonah")
	var hub := _spawn_hub()
	await _wait_frames(2)
	var runner: Node = hub.get_node("StorySceneRunner")
	if bool(runner.is_active()):
		runner.abort()
		await Engine.get_main_loop().process_frame
	runner.play("jonah_call")
	await _wait_frames(2)
	# Drive to ask and select, then abort before finish commits.
	await _drive_to_ask_and_choose(runner, 0)
	var pending: Dictionary = runner.pending_replies()
	runner.abort()
	await Engine.get_main_loop().process_frame
	var replies: Dictionary = RunState.durable.get("reply_memory", {})
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.reset_new_run()
	return _expect(
		str(pending.get("call_reply", "")) == "enemies"
		and not replies.has("call_reply")
		and not bool(flags.get("heard_call", false)),
		"abort must keep unfinished call_reply out of durable save",
	)


func test_call_staging_has_no_god_figure() -> Dictionary:
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var runner: Node = hub.get_node("StorySceneRunner")
	if bool(runner.is_active()):
		runner.abort()
		await Engine.get_main_loop().process_frame
	runner.play("jonah_call")
	await _wait_frames(2)
	# Advance into heaven steps.
	for _i in range(8):
		_press_key(runner, KEY_ENTER)
		await _wait_frames(2)
		if str(runner.step_kind()) == "heaven":
			break
	var heaven_visible := false
	var heaven := runner.get_node_or_null("HeavenRoot/HeavenBalloon")
	if heaven != null:
		heaven_visible = bool(heaven.visible)
	var forbidden := _find_forbidden_god_nodes(hub)
	runner.abort()
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		forbidden.is_empty(),
		"call staging must never spawn a God figure: %s (heaven=%s)"
		% [", ".join(forbidden), heaven_visible],
	)


func test_neighbor_line_differs_by_reply() -> Dictionary:
	RunState.reset_new_run(1, "Neighbor Lines", "jonah")
	RunState.durable["reply_memory"] = {"call_reply": "enemies"}
	RunState.durable["story_flags"] = {"heard_call": true}
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var neighbor: Node = hub.get_node("Neighbor")
	var enemies_line: String = str(neighbor.neighbor_line_for_tests())
	RunState.durable["reply_memory"] = {"call_reply": "silent"}
	var silent_line: String = str(neighbor.neighbor_line_for_tests())
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.reset_new_run()
	return _expect(
		enemies_line != silent_line
		and enemies_line.contains("Nineveh")
		and silent_line.contains("quiet"),
		"neighbour hub lines must differ by call_reply",
	)


func test_gath_hepher_auto_starts_call() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("jonah_auto_start")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Auto Child",
		RunState.new_run_save(1, "Auto Child", "jonah"),
	)
	RunState.reset_new_run(1, "Auto Child", "jonah")
	var hub := _spawn_hub()
	# Hub START_DELAY is 0.8s.
	await Engine.get_main_loop().create_timer(1.0).timeout
	var runner: Node = hub.get_node("StorySceneRunner")
	var active := bool(runner.is_active())
	var scene_id := str(runner.current_dialogue_id())
	runner.abort()
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.reset_new_run()
	return _expect(
		active and scene_id == "jonah_call",
		"Gath-hepher must auto-start jonah_call after entry delay",
	)


func test_synthetic_campaign_still_completes_regression() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("synthetic_still_works")
	_remove_paths(paths)
	var save := RunState.new_run_save(1, "Synthetic Still", "graybox-synthetic")
	var created := SaveService.create_slot(1, "Synthetic Still", save)
	RunState.reset_new_run(1, "Synthetic Still", "graybox-synthetic")
	RunState.set_safe_boundary(
		"arena",
		"arena-arrival",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	var keyed := SaveService.acquire_item("synthetic-gate-key")
	var completion := SaveService.complete_campaign()
	await _wait_for_transition()
	var scene_id := str(RunState.current_scene_id)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		created.ok and keyed.ok and completion.ok and scene_id == "complete",
		"synthetic graybox-synthetic campaign must still complete",
	)


func test_gath_hepher_scene_loads() -> Dictionary:
	RunState.clear_unsafe_states()
	Engine.get_main_loop().paused = false
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var ok := (
		hub.has_node("Neighbor")
		and hub.has_node("CallMarker")
		and hub.has_node("StorySceneRunner")
		and hub.has_node("StorySceneRunner/HeavenRoot")
	)
	var runner: Node = hub.get_node("StorySceneRunner")
	if bool(runner.is_active()):
		runner.abort()
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(ok, "Gath-hepher hub must include neighbour, marker, runner, heaven")


func _play_call_choosing(choice_id: String) -> Dictionary:
	RunState.reset_new_run(1, "Reply Child", "jonah")
	var hub := _spawn_hub()
	await _wait_frames(2)
	var runner: Node = hub.get_node("StorySceneRunner")
	if bool(runner.is_active()):
		runner.abort()
		await Engine.get_main_loop().process_frame
	var started: Dictionary = runner.play("jonah_call")
	await _wait_frames(2)
	var focus := 0 if choice_id == "enemies" else 1
	var reached_ask := await _drive_to_ask_and_choose(runner, focus)
	# Finish remaining steps (walk/emote/neighbour say). Timed steps need wall-clock time.
	for _i in range(200):
		if not bool(runner.is_active()):
			break
		var kind := str(runner.step_kind())
		if kind in ["say", "heaven"]:
			_press_key(runner, KEY_ENTER)
			await _wait_frames(2)
		else:
			await Engine.get_main_loop().create_timer(0.05).timeout
	var replies: Dictionary = RunState.durable.get("reply_memory", {})
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	var gate: Dictionary = RunState.map_guidance().get("active_gate", {})
	var still_active := bool(runner.is_active())
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	return {
		"ok": bool(started.get("ok", false)) and reached_ask and not still_active,
		"reply": str(replies.get("call_reply", "")),
		"gate": str(gate.get("to_site", "")),
		"charge": str(RunState.durable.get("narrative_charge", "")),
		"heard_call": bool(flags.get("heard_call", false)),
		"reached_ask": reached_ask,
		"still_active": still_active,
	}


func _drive_to_ask_and_choose(runner: Node, focus_index: int) -> bool:
	for _i in range(400):
		if not bool(runner.is_active()):
			return false
		if str(runner.step_kind()) == "ask":
			break
		var kind := str(runner.step_kind())
		if kind in ["say", "heaven"]:
			_press_key(runner, KEY_ENTER)
			await _wait_frames(2)
		elif kind in ["light", "emote", "walk", "wait", "face", ""]:
			# Timed presentation steps; give them wall-clock time.
			await Engine.get_main_loop().create_timer(0.05).timeout
		else:
			await _wait_frames(2)
	if str(runner.step_kind()) != "ask":
		return false
	# The reply list ignores presses for CHOICE_GUARD_SEC after it appears (prototype rule).
	await Engine.get_main_loop().create_timer(0.3).timeout
	for _j in range(focus_index):
		_press_key(runner, KEY_DOWN)
		await _wait_frames(1)
	_press_key(runner, KEY_ENTER)
	await _wait_frames(4)
	return str(runner.pending_replies().get("call_reply", "")) != ""


func _spawn_hub() -> Node:
	var scene := load(GrayboxConfig.GATH_HEPHER_SCENE) as PackedScene
	var hub := scene.instantiate()
	Engine.get_main_loop().root.add_child(hub)
	return hub


func _press_key(runner: Node, keycode: int) -> void:
	var pressed := InputEventKey.new()
	pressed.pressed = true
	pressed.echo = false
	pressed.keycode = keycode
	runner._unhandled_input(pressed)
	var released := InputEventKey.new()
	released.pressed = false
	released.echo = false
	released.keycode = keycode
	runner._unhandled_input(released)


func _find_forbidden_god_nodes(root: Node) -> Array[String]:
	var found: Array[String] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		var name_lower := str(node.name).to_lower()
		if (
			name_lower.contains("god_figure")
			or name_lower.contains("godavatar")
			or name_lower == "god"
			or name_lower.begins_with("lord_body")
		):
			found.append(str(node.get_path()))
		for child in node.get_children():
			stack.append(child)
	return found


func _wait_frames(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop()
	for _i in range(count):
		await tree.process_frame


func _wait_for_transition() -> void:
	var tree: SceneTree = Engine.get_main_loop()
	for _i in range(20):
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
