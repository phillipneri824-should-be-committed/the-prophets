extends RefCounted

## Village greetings (spec-village-greetings). One test per acceptance criterion.

const VILLAGER := preload("res://scripts/campaigns/jonah/village_villager.gd")
const CROSSING_STEPS := 170  # a little over GREET_SECONDS at 60 physics frames per second


func test_pre_call_villager_has_no_prompt_and_ignores_e() -> Dictionary:
	RunState.reset_new_run()
	var hub := _spawn_hub()
	await _frames(3)
	var villager := hub.get_node("VillagerMarket") as Node2D
	var player := hub.get_node("Player") as Node2D
	if not await _place_in_reach(player, villager):
		return await _finish(hub, false, "setup: villager not in reach")
	await _process_frames(2)  # labels update in _process
	var prompt_hidden := not (villager.get_node("Prompt") as Label).visible
	player.call("_interact_nearby")
	await _process_frames(2)
	var greeted := int(villager.get("_state")) == VILLAGER.State.GREET
	var speech_hidden := not (villager.get_node("Speech") as Label).visible
	return await _finish(hub, prompt_hidden and not greeted and speech_hidden,
		"pre-Call: prompt_hidden=%s greeted=%s speech_hidden=%s" % [prompt_hidden, greeted, speech_hidden])


func test_nearest_villager_prompts_greets_and_resumes_its_stop() -> Dictionary:
	RunState.reset_new_run()
	_set_heard_call()
	var hub := _spawn_hub()
	await _frames(3)
	var near := hub.get_node("VillagerMarket") as Node2D
	var far := hub.get_node("Villager05") as Node2D
	var player := hub.get_node("Player") as Node2D
	# Both villagers sit in Jonah's reach; the nearer one (VillagerMarket) must win.
	far.global_position = near.global_position + Vector2(8, 0)
	if not await _place_in_reach(player, near):
		return await _finish(hub, false, "setup: villager not in reach")
	await _process_frames(2)  # labels update in _process
	var far_in_reach := (player.get_node("InteractionArea") as Area2D).get_overlapping_bodies().has(far)
	if not far_in_reach:
		return await _finish(hub, false, "setup: second villager not in reach, so the test proves nothing")
	var is_target: bool = player.call("greet_target") == near
	var near_prompt := (near.get_node("Prompt") as Label).visible
	var far_prompt := (far.get_node("Prompt") as Label).visible
	var expected_stop := int(near.get("_resume")) if int(near.get("_state")) == VILLAGER.State.PAUSE else int(near.get("_stop"))
	player.call("_interact_nearby")
	await _process_frames(2)
	var greeting := int(near.get("_state")) == VILLAGER.State.GREET
	var far_quiet := int(far.get("_state")) != VILLAGER.State.GREET
	var speech_shown := (near.get_node("Speech") as Label).visible
	var line := (near.get_node("Speech") as Label).text
	var line_in_pool := VILLAGER.GREET_LINES.has(line)
	await _frames(CROSSING_STEPS)
	var resumed := int(near.get("_state")) != VILLAGER.State.GREET
	var same_stop := int(near.get("_stop")) == expected_stop
	var speech_hidden := not (near.get_node("Speech") as Label).visible
	var ok := is_target and near_prompt and not far_prompt and greeting and far_quiet and speech_shown \
		and line_in_pool and resumed and same_stop and speech_hidden
	return await _finish(hub, ok,
		("nearest: target=%s near_prompt=%s far_prompt=%s greeting=%s far_quiet=%s speech_shown=%s "
		+ "line_ok=%s resumed=%s same_stop=%s speech_hidden=%s") % [
			is_target, near_prompt, far_prompt, greeting, far_quiet, speech_shown,
			line_in_pool, resumed, same_stop, speech_hidden])


func test_story_interactable_in_reach_takes_e_and_villager_stays_quiet() -> Dictionary:
	RunState.reset_new_run()
	_set_heard_call()
	var hub := _spawn_hub()
	await _frames(3)
	var villager := hub.get_node("VillagerMarket") as Node2D
	var neighbour := hub.get_node("Neighbor") as Node2D
	var player := hub.get_node("Player") as Node2D
	# Put the Neighbour on the villager so both sit in Jonah's reach.
	neighbour.global_position = villager.global_position
	if not await _place_in_reach(player, villager):
		return await _finish(hub, false, "setup: villager not in reach")
	await _process_frames(2)  # labels update in _process
	var no_villager_target: bool = player.call("greet_target") == null
	var prompt_hidden := not (villager.get_node("Prompt") as Label).visible
	player.call("_interact_nearby")
	var neighbour_answered: bool = bool(neighbour.get("_busy"))
	var villager_quiet := int(villager.get("_state")) != VILLAGER.State.GREET
	return await _finish(hub, no_villager_target and prompt_hidden and neighbour_answered and villager_quiet,
		"Neighbour in reach: no_villager_target=%s prompt_hidden=%s neighbour_answered=%s villager_quiet=%s" % [
			no_villager_target, prompt_hidden, neighbour_answered, villager_quiet])


func test_no_op_landmark_in_reach_does_not_block_greetings() -> Dictionary:
	RunState.reset_new_run()
	_set_heard_call()
	var hub := _spawn_hub()
	await _frames(3)
	var villager := hub.get_node("VillagerMarket") as Node2D
	var marker := hub.get_node("CallMarker") as Node2D
	var player := hub.get_node("Player") as Node2D
	# The call marker is a landmark with a no-op interact(). It must not take E from the villager.
	marker.global_position = villager.global_position
	if not await _place_in_reach(player, villager):
		return await _finish(hub, false, "setup: villager not in reach")
	await _process_frames(2)
	var marker_in_reach := (player.get_node("InteractionArea") as Area2D).get_overlapping_bodies().has(marker)
	if not marker_in_reach:
		return await _finish(hub, false, "setup: landmark not in reach, so the test proves nothing")
	var target_ok: bool = player.call("greet_target") == villager
	var prompt_shown := (villager.get_node("Prompt") as Label).visible
	player.call("_interact_nearby")
	await _process_frames(2)
	var greeting := int(villager.get("_state")) == VILLAGER.State.GREET
	return await _finish(hub, target_ok and prompt_shown and greeting,
		"landmark in reach: target=%s prompt=%s greeting=%s" % [target_ok, prompt_shown, greeting])


func test_only_outdoor_walking_or_pausing_villagers_are_talkable() -> Dictionary:
	RunState.reset_new_run()
	_set_heard_call()
	var hub := _spawn_hub()
	await _frames(2)
	var villager := hub.get_node("VillagerMarket") as Node2D
	var problems: Array[String] = []
	if not bool(villager.call("can_greet")):
		problems.append("walking villager on the road should be talkable")
	villager.set("_state", VILLAGER.State.PAUSE)
	if not bool(villager.call("can_greet")):
		problems.append("pausing villager on the road should be talkable")
	for state in [VILLAGER.State.INSIDE, VILLAGER.State.DOOR_WAIT, VILLAGER.State.IDLE, VILLAGER.State.GREET]:
		villager.set("_state", state)
		if bool(villager.call("can_greet")):
			problems.append("state %d should not be talkable" % state)
		villager.call("interact")
		if int(villager.get("_state")) == VILLAGER.State.GREET and state != VILLAGER.State.GREET:
			problems.append("E greeted from state %d" % state)
	villager.set("_state", VILLAGER.State.WALK)
	villager.set("_holding", true)
	if bool(villager.call("can_greet")):
		problems.append("villager holding a door should not be talkable")
	villager.set("_holding", false)
	villager.global_position = Vector2(100, 256)  # street cell (6, 16): the gate approach
	if bool(villager.call("can_greet")):
		problems.append("gate approach should not be talkable")
	return await _finish(hub, problems.is_empty(), "talkable rules: %s" % [problems])


func test_dialogue_blocks_e_and_greetings_write_no_durable_state() -> Dictionary:
	RunState.reset_new_run()
	_set_heard_call()
	var hub := _spawn_hub()
	await _frames(2)
	var villager := hub.get_node("VillagerMarket") as Node2D
	var snapshot := RunState.durable.duplicate(true)
	RunState.transient["dialogue_active"] = true
	var blocked_during_chat := not bool(villager.call("can_greet"))
	villager.call("interact")
	var stayed_quiet := int(villager.get("_state")) != VILLAGER.State.GREET
	RunState.transient["dialogue_active"] = false
	villager.call("interact")
	var greeted := int(villager.get("_state")) == VILLAGER.State.GREET
	await _frames(CROSSING_STEPS)
	var durable_unchanged := RunState.durable == snapshot
	return await _finish(hub, blocked_during_chat and stayed_quiet and greeted and durable_unchanged,
		"blocked=%s quiet=%s greeted=%s durable_unchanged=%s" % [
			blocked_during_chat, stayed_quiet, greeted, durable_unchanged])


func test_pool_has_ten_lines_and_never_repeats_back_to_back() -> Dictionary:
	RunState.reset_new_run()
	var hub := _spawn_hub()
	await _frames(2)
	var villager := hub.get_node("VillagerMarket")
	var pool_size: int = VILLAGER.GREET_LINES.size()
	var repeated := false
	var previous := ""
	for _i in 300:
		var line: String = villager.call("_pick_line")
		if line == previous:
			repeated = true
		previous = line
	return await _finish(hub, pool_size == 10 and not repeated,
		"pool size %d (expected 10), back-to-back repeat=%s" % [pool_size, repeated])


## Places Jonah so the target's body centre sits in his interaction area, with routines held still.
func _place_in_reach(player: Node2D, target: Node2D) -> bool:
	RunState.transient["dialogue_active"] = true
	var area := player.get_node("InteractionArea") as Area2D
	player.global_position = target.global_position + Vector2(0, -4) - area.position
	await _frames(3)
	RunState.transient["dialogue_active"] = false
	return area.get_overlapping_bodies().has(target)


## Sets heard_call straight into the durable state the villagers read (no save commit in tests).
func _set_heard_call() -> void:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	flags["heard_call"] = true
	RunState.durable["story_flags"] = flags


func _spawn_hub() -> Node:
	var scene := load(GrayboxConfig.GATH_HEPHER_SCENE) as PackedScene
	var hub := scene.instantiate()
	Engine.get_main_loop().root.add_child(hub)
	return hub


func _frames(count: int) -> void:
	for _i in count:
		await Engine.get_main_loop().physics_frame


func _process_frames(count: int) -> void:
	for _i in count:
		await Engine.get_main_loop().process_frame


## Frees the hub and waits a frame, so the next test never shares the tree with it.
func _finish(hub: Node, ok: bool, message: String) -> Dictionary:
	_cleanup(hub)
	await _process_frames(1)
	return {"ok": ok, "message": "" if ok else message}


func _cleanup(hub: Node) -> void:
	if hub.has_node("StorySceneRunner"):
		var runner: Node = hub.get_node("StorySceneRunner")
		if bool(runner.is_active()):
			runner.abort()
	hub.queue_free()
	RunState.transient["dialogue_active"] = false
	RunState.reset_new_run()
