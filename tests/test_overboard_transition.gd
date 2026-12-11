extends RefCounted

const DialogueCatalogScript = preload("res://scripts/dialogue/dialogue_catalog.gd")


func test_overboard_dialogue_exists_and_has_no_choices() -> Dictionary:
	if not DialogueCatalogScript.has_id("dlg.ship.overboard"):
		return _expect(false, "Missing dlg.ship.overboard in DialogueCatalog")
	var entry := DialogueCatalogScript.get_entry("dlg.ship.overboard")
	var pages: Array = entry.get("pages", [])
	if pages.is_empty():
		return _expect(false, "dlg.ship.overboard must have at least one page")
	var has_choices := entry.has("choices")
	var text := ""
	for page in pages:
		if page is Dictionary:
			if page.has("choices"):
				has_choices = true
			text += str(page.get("text", "")).to_lower()
	var non_gory := text.find("blood") == -1 and text.find("gore") == -1 and text.find("wound") == -1
	return _expect(
		not has_choices and non_gory,
		"dlg.ship.overboard must be forced (no choices) and non-gory",
	)


func test_great_fish_stub_scene_loads() -> Dictionary:
	var packed := load(GrayboxConfig.GREAT_FISH_SCENE) as PackedScene
	if packed == null:
		return _expect(false, "Could not load great_fish stub scene")
	var tree := Engine.get_main_loop() as SceneTree
	var fish := packed.instantiate()
	tree.root.add_child(fish)
	await tree.process_frame
	var ok := fish.get_node_or_null("Player") != null and fish.get_node_or_null("HUD") != null
	fish.queue_free()
	await tree.process_frame
	return _expect(ok, "great_fish stub scene must load with Player and HUD")


func test_overboard_climax_runs_forced_sequence_and_saves_fish_boundary() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var paths := SaveService.configure_slot_paths_for_tests("overboard_climax")
	_remove_paths(paths)
	SaveService.create_slot(1, "Jonah", RunState.new_run_save(1, "Jonah", "jonah"))
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.current_scene_id = "ship_deck"
	RunState.record_story_flag("ship.storm_framed", true)
	RunState.record_story_flag("ship.rescue_done", true)
	RunState.record_story_flag("ship.cp3_reached", true)
	var cp3_pos: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS["ship_deck-cp3"]
	SaveService.commit_safe_boundary(
		RunState.build_safe_boundary_candidate("ship_deck", "ship_deck-cp3", cp3_pos, true)
	)

	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate()
	tree.root.add_child(deck)
	await tree.process_frame

	var checks := {}
	# Step 1: Forced climax starts automatically at CP3 in HOLD, locking controls/unsafe state.
	checks["starts_in_hold"] = int(deck.get("_climax_phase")) == 1
	checks["unsafe_during_hold"] = RunState.has_unsafe_state()

	# Step 2: After 1.0 s hold, Captain line dlg.ship.overboard opens with no choice UI.
	deck.call("advance_overboard_climax", 1.0)
	checks["dialogue_opens"] = str(deck.get("_page_id")) == "dlg.ship.overboard"
	var mid_disk := SaveService.inspect_slot(1)
	checks["continue_during_climax_is_cp3"] = str(mid_disk.get("durable", {}).get("checkpoint_id", "")) == "ship_deck-cp3"

	# Step 3: Completing page enters STORM_PEAK with sky-band brighten <= 20%.
	deck.call("complete_storm_framing_page")
	checks["enters_storm_peak"] = int(deck.get("_climax_phase")) == 3
	var sky_flash := deck.get_node("SkyFlash") as ColorRect
	checks["sky_flash_under_20pct"] = sky_flash.color.a > 0.0 and sky_flash.color.a <= 0.20

	# Step 4: After 1.0 s peak, THROW starts with Jonah's fall animation moving off the rail edge.
	deck.call("advance_overboard_climax", 1.0)
	checks["enters_throw"] = int(deck.get("_climax_phase")) == 4
	var player := deck.get_node("Player") as Node2D
	var visual := player.get_node("Visual") as AnimatedSprite2D
	checks["jonah_plays_fall"] = visual.animation == &"fall"
	deck.call("advance_overboard_climax", 0.8)
	checks["jonah_off_rail"] = player.position.x > 864.0

	# Step 5: WATER_FADE dims to #1D3B53 over 1.0 s, then Step 6 commits great_fish boundary.
	checks["enters_water_fade"] = int(deck.get("_climax_phase")) == 5
	deck.call("advance_overboard_climax", 0.5)
	var water_fade := deck.get_node("WaterFadeLayer/WaterFade") as ColorRect
	checks["water_fade_blue"] = water_fade.color.a > 0.4 and is_equal_approx(water_fade.color.r, 0.114)
	deck.call("advance_overboard_climax", 0.5)
	checks["climax_done"] = int(deck.get("_climax_phase")) == 6

	# Step 6: Disk save is now atomically at great_fish boundary (E3-S03-AC02).
	var fish_disk := SaveService.inspect_slot(1)
	var fish_durable: Dictionary = fish_disk.get("durable", {})
	checks["fish_save_ok"] = bool(fish_disk.get("ok", false))
	checks["fish_scene_on_disk"] = str(fish_durable.get("checkpoint_scene", "")) == "great_fish"
	checks["fish_checkpoint_on_disk"] = str(fish_durable.get("checkpoint_id", "")) == "great_fish-arrival"
	checks["fish_chapter_on_disk"] = str(fish_durable.get("campaign_chapter", "")) == "great_fish"

	deck.queue_free()
	await tree.process_frame
	await tree.process_frame
	TransitionService.set("_busy", false)
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	_remove_paths(paths)
	SaveService.restore_default_paths()

	var failed: Array[String] = []
	for key in checks:
		if not bool(checks[key]):
			failed.append(str(key))
	return _expect(
		failed.is_empty(),
		"overboard climax failed checks: %s" % ", ".join(failed),
	)


func test_pause_freezes_overboard_climax() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.record_story_flag("ship.storm_framed", true)
	RunState.record_story_flag("ship.cp3_reached", true)
	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate()
	tree.root.add_child(deck)
	await tree.process_frame
	var timer_before: float = float(deck.get("_climax_timer"))
	tree.paused = true
	deck.call("_process", 0.5)
	var timer_after: float = float(deck.get("_climax_timer"))
	tree.paused = false
	deck.queue_free()
	await tree.process_frame
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		is_equal_approx(timer_before, timer_after),
		"pause must freeze overboard climax timer and animation",
	)


func _remove_paths(paths: Dictionary) -> void:
	for path in paths.values():
		var file_path := str(path)
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(file_path)


func _expect(condition: bool, message: String) -> Dictionary:
	if condition:
		return {"ok": true}
	return {"ok": false, "message": message}
