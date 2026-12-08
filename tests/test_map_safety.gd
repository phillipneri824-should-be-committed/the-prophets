extends RefCounted


func test_safe_top_down_context_is_allowed() -> Dictionary:
	var policy = _policy()
	if policy == null:
		return _missing_policy()
	var result: Dictionary = policy.evaluate(_safe_context())
	return _expect(
		result.allowed and result.reason.is_empty(),
		"the safe top-down town state must permit the whole map",
	)


func test_every_unsafe_context_is_rejected() -> Dictionary:
	var policy = _policy()
	if policy == null:
		return _missing_policy()
	var cases := [
		{"key": "map_allowed", "value": false},
		{"key": "scene_id", "value": "arena"},
		{"key": "transitioning", "value": true},
		{"key": "world_paused", "value": true},
		{"key": "pause_visible", "value": true},
		{"key": "dialogue_active", "value": true},
		{"key": "modal_active", "value": true},
		{"key": "interaction_active", "value": true},
	]
	var failures: Array[String] = []
	for case in cases:
		var context := _safe_context()
		context[str(case.key)] = case.value
		var result: Dictionary = policy.evaluate(context)
		if bool(result.allowed) or str(result.reason).is_empty():
			failures.append("unsafe case %s was not rejected" % case.key)
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func test_campaign_registry_owns_map_sites_and_active_gate() -> Dictionary:
	var campaign := CampaignRegistry.get_campaign(CampaignRegistry.DEFAULT_CAMPAIGN_ID)
	var guidance: Dictionary = campaign.get("map_guidance", {})
	var sites: Array = guidance.get("sites", [])
	var active_gate: Dictionary = guidance.get("active_gate", {})
	return _expect(
		str(guidance.get("title", "")).contains("WHOLE MAP")
		and (guidance.get("safe_scene_ids", []) as Array).has("town")
		and sites.size() >= 2
		and str(sites[0].name).contains("TOWN")
		and str(sites[1].name).contains("ARENA")
		and str(active_gate.from_site) == "town"
		and str(active_gate.to_site) == "arena",
		"synthetic map guidance must register current sites and the Active Gate",
	)


func test_safe_map_pauses_renders_guidance_and_preserves_run_state() -> Dictionary:
	RunState.reset_new_run(1, "Map State")
	var scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var town := scene.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var hud: Node = town.get_node("HUD")
	var before := _run_snapshot()
	var result: Dictionary = hud._set_map(true)
	var current: Label = hud.get_node("MapPanel/CurrentLocation")
	var sites: Label = hud.get_node("MapPanel/Sites")
	var gate: Label = hud.get_node("MapPanel/ActiveGate")
	var legend: Label = hud.get_node("MapPanel/Legend")
	var paused: bool = Engine.get_main_loop().paused
	var display: String = "\n".join(
		[current.text, sites.text, gate.text, legend.text]
	)
	var open_preserved := _run_snapshot() == before
	hud._set_map(false)
	var closed_preserved := _run_snapshot() == before
	var resumed: bool = not Engine.get_main_loop().paused
	town.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		result.ok
		and paused
		and resumed
		and open_preserved
		and closed_preserved
		and display.contains("TOWN")
		and display.contains("ARENA")
		and display.contains("[YOU]")
		and display.contains("[S]")
		and display.contains("[GATE]")
		and display.contains("ACTIVE GATE")
		and display.contains("NO FAST TRAVEL"),
		"safe map must pause, expose complete non-color guidance, then resume without state drift",
	)


func test_map_obeys_shared_unsafe_state_and_blocks_safe_exit() -> Dictionary:
	RunState.reset_new_run(1, "Map Safety")
	var scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var town := scene.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var hud: Node = town.get_node("HUD")
	RunState.enter_unsafe_state("dialogue")
	var blocked: Dictionary = hud._set_map(true)
	var preserved: bool = RunState.unsafe_reason() == "dialogue"
	RunState.leave_unsafe_state("dialogue")
	var opened: Dictionary = hud._set_map(true)
	var map_unsafe: bool = RunState.unsafe_reason() == "map"
	var exit_result: Dictionary = SaveService.request_safe_action("close")
	hud._set_map(false)
	var cleared: bool = not RunState.has_unsafe_state()
	town.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		not blocked.ok
		and preserved
		and opened.ok
		and map_unsafe
		and not exit_result.ok
		and not exit_result.wrote
		and cleared,
		"map must respect existing unsafe states and block exit until it closes",
	)


func test_dialogue_modal_and_interaction_rejections_preserve_state() -> Dictionary:
	RunState.reset_new_run(1, "Blocked Map")
	var scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var town := scene.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var hud: Node = town.get_node("HUD")
	var failures: Array[String] = []
	for blocker in ["dialogue_active", "modal_active", "interaction_active"]:
		RunState.transient[blocker] = true
		var before := _run_snapshot()
		var result: Dictionary = hud._set_map(true)
		if bool(result.get("ok", false)) or hud.map_panel.visible:
			failures.append("%s did not block the map" % blocker)
		if _run_snapshot() != before:
			failures.append("%s rejection changed run state" % blocker)
		RunState.transient[blocker] = false
	town.queue_free()
	await Engine.get_main_loop().process_frame
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func test_pause_and_arena_rejections_never_change_state_or_scene() -> Dictionary:
	RunState.reset_new_run(1, "Unsafe Map")
	var town_scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var town := town_scene.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var town_hud: Node = town.get_node("HUD")
	var before_pause := _run_snapshot()
	town_hud._set_pause(true)
	town_hud._set_map(false)
	var pause_result: Dictionary = town_hud._set_map(true)
	var pause_preserved: bool = (
		not bool(pause_result.ok)
		and Engine.get_main_loop().paused
		and town_hud.pause_panel.visible
		and not town_hud.map_panel.visible
		and _run_snapshot() == before_pause
	)
	town_hud._set_pause(false)
	town.queue_free()
	await Engine.get_main_loop().process_frame

	var arena_scene := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	var arena := arena_scene.instantiate()
	Engine.get_main_loop().root.add_child(arena)
	await Engine.get_main_loop().process_frame
	var arena_hud: Node = arena.get_node("HUD")
	var before_arena := _run_snapshot()
	var scene_before := RunState.current_scene_id
	var arena_result: Dictionary = arena_hud._set_map(true)
	var arena_preserved: bool = (
		not bool(arena_result.ok)
		and not arena_hud.map_panel.visible
		and RunState.current_scene_id == scene_before
		and _run_snapshot() == before_arena
	)
	arena.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		pause_preserved and arena_preserved,
		"pause and active-adventure rejections must preserve scene and run state",
	)


func test_real_town_interaction_blocks_map_until_reaction_finishes() -> Dictionary:
	RunState.reset_new_run(1, "Interaction Map")
	var scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var town := scene.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var hud: Node = town.get_node("HUD")
	var neighbor: Node = town.get_node("Innocent")
	neighbor.interact()
	await Engine.get_main_loop().process_frame
	var blocked: Dictionary = hud._set_map(true)
	var blocked_while_active: bool = (
		not bool(blocked.ok)
		and not hud.map_panel.visible
		and bool(RunState.transient.interaction_active)
	)
	await Engine.get_main_loop().create_timer(0.2).timeout
	var released: bool = not bool(RunState.transient.interaction_active)
	town.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		blocked_while_active and released,
		"an actual top-down interaction must own and then release the map blocker",
	)


func test_map_open_and_reject_do_not_write_selected_save() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("map_preservation_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Map Disk", RunState.new_run_save(1, "Map Disk"))
	SaveService.select_slot(1)
	var source_before := FileAccess.get_file_as_string(paths["1"])
	var scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var town := scene.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var hud: Node = town.get_node("HUD")
	hud._set_map(true)
	hud._set_map(false)
	RunState.transient["interaction_active"] = true
	hud._set_map(true)
	RunState.transient["interaction_active"] = false
	var source_after := FileAccess.get_file_as_string(paths["1"])
	var selected_after := RunState.selected_slot_id
	town.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		source_before == source_after and selected_after == 1,
		"map preservation failed: disk_equal=%s selected_slot=%d" % [
			source_before == source_after,
			selected_after,
		],
	)


func test_escape_closes_only_the_open_map() -> Dictionary:
	RunState.reset_new_run(1, "Map Close")
	var scene := load(GrayboxConfig.TOWN_SCENE) as PackedScene
	var town := scene.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var hud: Node = town.get_node("HUD")
	hud._set_map(true)
	var event := InputEventAction.new()
	event.action = "pause"
	event.pressed = true
	hud._unhandled_input(event)
	var close_ok: bool = (
		not hud.map_panel.visible
		and not hud.pause_panel.visible
		and not Engine.get_main_loop().paused
	)
	town.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(close_ok, "Escape must close an open map without opening pause")


func _policy() -> Variant:
	var script: Script = load("res://scripts/ui/map_safety.gd")
	if script == null:
		return null
	return script


func _missing_policy() -> Dictionary:
	return {"ok": false, "message": "map safety policy did not load"}


func _safe_context() -> Dictionary:
	return {
		"scene_id": "town",
		"map_allowed": true,
		"safe_scene_ids": ["town"],
		"transitioning": false,
		"world_paused": false,
		"pause_visible": false,
		"dialogue_active": false,
		"modal_active": false,
		"interaction_active": false,
	}


func _run_snapshot() -> Dictionary:
	return {
		"durable": RunState.durable.duplicate(true),
		"transient": RunState.transient.duplicate(true),
		"scene": RunState.current_scene_id,
		"spawn": RunState.pending_spawn,
		"slot_id": RunState.selected_slot_id,
		"slot_name": RunState.selected_slot_name,
		"campaign_id": RunState.selected_campaign_id,
		"campaign_name": RunState.selected_campaign_name,
	}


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
