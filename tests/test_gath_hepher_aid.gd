extends RefCounted

## Story 2.2: optional sheep aid and remembered reply. Drives the real Gath-hepher hub and Story Scene
## runner. The aid must never cost route, story or objective access, commits only on finish, and
## grants its one trophy only once.

const SceneCatalog = preload("res://scripts/dialogue/scene_catalog.gd")
const AID_SCENE := "gath_hepher_sheep_aid"
const AID_TROPHY := "jonah-sheep-aid-trophy"


func test_aid_scene_is_catalogued_and_sub_minute() -> Dictionary:
	SceneCatalog.reload()
	var scene := SceneCatalog.get_scene(AID_SCENE)
	var steps: Array = scene.get("steps", [])
	var waits := 0
	var says := 0
	for step in steps:
		if typeof(step) != TYPE_DICTIONARY:
			continue
		if (step as Dictionary).has("wait"):
			waits += 1
		if (step as Dictionary).has("say"):
			says += 1
	var on_finish: Dictionary = scene.get("on_finish", {})
	var actors: Dictionary = scene.get("actors", {})
	return _expect(
		SceneCatalog.has_id(AID_SCENE)
		and str(scene.get("played_flag", "")) == "aided_sheep"
		and str(on_finish.get("reward", "")) == AID_TROPHY
		and str(actors.get("sheep", "")) == "StuckSheep"
		and waits == 0
		and says <= 6,
		"aid must be a catalogued, wait-free, short scene (says=%d waits=%d)" % [says, waits],
	)


func test_sheep_is_inert_before_the_call() -> Dictionary:
	var paths := _setup("aid_inert_before_call")
	var hub := _spawn_hub()
	await _wait_frames(2)
	var runner: Node = hub.get_node("StorySceneRunner")
	var sheep: Node = hub.get_node("StuckSheep")
	# Interact before the auto-started call (0.8 s delay) can begin.
	sheep.interact()
	await _wait_frames(2)
	var active := bool(runner.is_active())
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	hub.queue_free()
	await _wait_frames(1)
	_teardown(paths)
	return _expect(
		not active
		and not bool(flags.get("aided_sheep", false))
		and (RunState.durable.get("rewards", []) as Array).is_empty(),
		"sheep must do nothing before the call",
	)


func test_completing_aid_grants_one_trophy_and_keeps_route() -> Dictionary:
	var paths := _setup("aid_complete_route")
	SaveService.record_story_flag("heard_call", true)
	var replies_before: Dictionary = (RunState.durable.get("reply_memory", {}) as Dictionary).duplicate(true)
	var hub := _spawn_hub()
	await _wait_frames(2)
	var completed := await _complete_aid(hub)
	var rewards: Array = RunState.durable.get("rewards", [])
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	var replies_after: Dictionary = RunState.durable.get("reply_memory", {})
	# Route: the west gate still departs after the aid.
	var depart: Dictionary = hub.trigger_west_gate_departure()
	await _wait_for_transition()
	var scene_id := str(RunState.current_scene_id)
	if is_instance_valid(hub):
		hub.queue_free()
	await _wait_frames(1)
	_teardown(paths)
	return _expect(
		completed
		and rewards.count(AID_TROPHY) == 1
		and bool(flags.get("aided_sheep", false))
		and bool(flags.get("heard_call", false))
		and replies_after == replies_before
		and bool(depart.get("ok", false))
		and scene_id == "overworld",
		"completing the aid must grant one trophy and still allow departure (scene=%s rewards=%s)"
		% [scene_id, rewards],
	)


func test_ignoring_aid_keeps_route_and_grants_nothing() -> Dictionary:
	var paths := _setup("aid_ignored_route")
	SaveService.record_story_flag("heard_call", true)
	var hub := _spawn_hub()
	await _wait_frames(2)
	# Never interact with the sheep: the hub must still allow the west gate.
	var depart: Dictionary = hub.trigger_west_gate_departure()
	await _wait_for_transition()
	var scene_id := str(RunState.current_scene_id)
	var rewards: Array = RunState.durable.get("rewards", [])
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	if is_instance_valid(hub):
		hub.queue_free()
	await _wait_frames(1)
	_teardown(paths)
	return _expect(
		bool(depart.get("ok", false))
		and scene_id == "overworld"
		and rewards.is_empty()
		and not bool(flags.get("aided_sheep", false)),
		"ignoring the sheep must cost nothing and keep the west gate open",
	)


func test_abort_mid_aid_commits_nothing() -> Dictionary:
	var paths := _setup("aid_abort")
	SaveService.record_story_flag("heard_call", true)
	var hub := _spawn_hub()
	await _wait_frames(2)
	var runner: Node = hub.get_node("StorySceneRunner")
	hub.get_node("StuckSheep").interact()
	await _wait_frames(2)
	var started := bool(runner.is_active())
	# Advance once, then abort before the scene finishes.
	if str(runner.step_kind()) == "say":
		_press_key(runner, KEY_ENTER)
		await _wait_frames(2)
	runner.abort()
	await _wait_frames(2)
	var rewards: Array = RunState.durable.get("rewards", [])
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	var committed := bool(flags.get("aided_sheep", false)) or not rewards.is_empty()
	# The sheep can be tried again afterwards (the aid was never finished).
	hub.get_node("StuckSheep").interact()
	await _wait_frames(2)
	var replayable := bool(runner.is_active())
	runner.abort()
	if is_instance_valid(hub):
		hub.queue_free()
	await _wait_frames(1)
	_teardown(paths)
	return _expect(
		started and not committed and replayable,
		"aborting the aid must commit no reward or flag and leave it replayable",
	)


func test_aid_never_replays_or_double_grants() -> Dictionary:
	var paths := _setup("aid_no_double")
	SaveService.record_story_flag("heard_call", true)
	var hub := _spawn_hub()
	await _wait_frames(2)
	var completed := await _complete_aid(hub)
	var runner: Node = hub.get_node("StorySceneRunner")
	hub.get_node("StuckSheep").interact()
	await _wait_frames(2)
	var replayed := bool(runner.is_active())
	if replayed:
		runner.abort()
	var rewards: Array = RunState.durable.get("rewards", [])
	if is_instance_valid(hub):
		hub.queue_free()
	await _wait_frames(1)
	_teardown(paths)
	return _expect(
		completed and not replayed and rewards.count(AID_TROPHY) == 1,
		"a finished aid must not replay or grant its trophy twice",
	)


func test_neighbour_line_still_reflects_reply_after_aid() -> Dictionary:
	var paths := _setup("aid_reply_memory")
	SaveService.record_story_flag("heard_call", true)
	SaveService.remember_reply("call_reply", "silent")
	var hub := _spawn_hub()
	await _wait_frames(2)
	var completed := await _complete_aid(hub)
	var neighbor: Node = hub.get_node("Neighbor")
	var line: String = str(neighbor.neighbor_line_for_tests())
	var replies: Dictionary = RunState.durable.get("reply_memory", {})
	if is_instance_valid(hub):
		hub.queue_free()
	await _wait_frames(1)
	_teardown(paths)
	return _expect(
		completed
		and str(replies.get("call_reply", "")) == "silent"
		and line.contains("quiet"),
		"neighbour line must still reflect call_reply after the aid (line=%s)" % line,
	)


func test_aid_trophy_is_valid_in_saves_and_under_ceiling() -> Dictionary:
	var save := RunState.new_run_save(1, "Trophy Child", "jonah")
	var durable: Dictionary = save.durable
	durable["rewards"] = [AID_TROPHY]
	var validated := SaveSchema.validate_save(save)
	var jonah_trophies := 0
	for reward in durable["rewards"]:
		if str(reward).begins_with("jonah-"):
			jonah_trophies += 1
	return _expect(
		ItemRegistry.has_kind(AID_TROPHY, "trophy")
		and validated.ok
		and jonah_trophies <= 2,
		"the aid trophy must be a valid save reward and within the chapter ceiling",
	)


func _complete_aid(hub: Node) -> bool:
	var runner: Node = hub.get_node("StorySceneRunner")
	if bool(runner.is_active()):
		runner.abort()
		await _wait_frames(2)
	hub.get_node("StuckSheep").interact()
	await _wait_frames(2)
	var started := bool(runner.is_active()) and str(runner.current_dialogue_id()) == AID_SCENE
	var tree: SceneTree = Engine.get_main_loop()
	# Walk and emote steps run on wall-clock time; say steps need an advance keypress.
	for _i in range(600):
		if not bool(runner.is_active()):
			break
		if str(runner.step_kind()) == "say":
			_press_key(runner, KEY_ENTER)
			await _wait_frames(2)
		else:
			await tree.create_timer(0.05).timeout
	return started and not bool(runner.is_active())


func _setup(name: String) -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(name)
	_remove_paths(paths)
	SaveService.create_slot(1, name, RunState.new_run_save(1, name, "jonah"))
	RunState.reset_new_run(1, name, "jonah")
	return paths


func _teardown(paths: Dictionary) -> void:
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()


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
