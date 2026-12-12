extends RefCounted

const StormDeckVariation = preload("res://scripts/campaigns/jonah/storm_deck_variation.gd")


func test_presets_are_distinct_and_clear_of_combat_band() -> Dictionary:
	var failed: Array[String] = []
	for i in StormDeckVariation.PRESET_COUNT:
		if not StormDeckVariation.is_clear_of_combat_band(i):
			failed.append("preset %d intrudes on combat band" % i)
	for i in StormDeckVariation.PRESET_COUNT:
		if not StormDeckVariation.is_visible_in_play(i):
			failed.append("preset %d is hidden above the play view or under the HUD" % i)
	for i in StormDeckVariation.PRESET_COUNT:
		for j in range(i + 1, StormDeckVariation.PRESET_COUNT):
			var a: Array = StormDeckVariation.PRESETS[i]["rain"]
			var b: Array = StormDeckVariation.PRESETS[j]["rain"]
			if a == b:
				failed.append("presets %d and %d have identical rain" % [i, j])
	return _expect(failed.is_empty(), "variation presets failed: %s" % ", ".join(failed))


func test_seed_chooses_presets_deterministically_and_covers_all() -> Dictionary:
	var seen := {}
	for seed_value in range(100):
		var first := StormDeckVariation.preset_for_seed(seed_value)
		if first != StormDeckVariation.preset_for_seed(seed_value):
			return _expect(false, "seed %d chose different presets on repeat" % seed_value)
		if first < 0 or first >= StormDeckVariation.PRESET_COUNT:
			return _expect(false, "seed %d chose out-of-range preset %d" % [seed_value, first])
		seen[first] = true
	return _expect(
		seen.size() == StormDeckVariation.PRESET_COUNT,
		"seeds 0..99 must reach every preset; saw %d" % seen.size(),
	)


func test_applied_nodes_clear_combat_band_and_keep_crew_and_waves_stable() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.record_story_flag("ship.storm_framed", true)
	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate() as Node2D
	tree.root.add_child(deck)
	await tree.process_frame

	var before := _stable_snapshot(deck)
	var failed: Array[String] = []
	for preset in StormDeckVariation.PRESET_COUNT:
		StormDeckVariation.apply(deck, preset)
		if not _visible_dressing_clear_of_combat_band(deck):
			failed.append("preset %d draws dressing into the combat band" % preset)
		if deck.get_node_or_null("SeaSilhouettes") != null:
			failed.append("preset %d left SeaSilhouettes in the tree" % preset)
		if _stable_snapshot(deck) != before:
			failed.append("preset %d changed waves, checkpoints, or crew" % preset)

	deck.queue_free()
	await tree.process_frame
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(failed.is_empty(), "deck variation failed: %s" % ", ".join(failed))


func _stable_snapshot(deck: Node2D) -> Dictionary:
	var crew := {}
	for node_name in ["Captain", "Sailor1", "Sailor2", "Sailor3", "Player", "CheckpointCP0"]:
		var node := deck.get_node_or_null(node_name) as Node2D
		crew[node_name] = node.position if node != null else Vector2.INF
	var checkpoints := {}
	for cp_id in ["ship_deck-cp0", "ship_deck-cp1", "ship_deck-cp2", "ship_deck-cp3"]:
		checkpoints[cp_id] = GrayboxConfig.SAFE_CHECKPOINTS[cp_id]
	return {
		"waves": GrayboxConfig.STORM_WAVES.duplicate(true),
		"checkpoints": checkpoints,
		"crew": crew,
		"demons": deck.get_node("Demons").get_child_count(),
	}


func _visible_dressing_clear_of_combat_band(deck: Node2D) -> bool:
	var dressing: Array = []
	dressing.append_array(deck.get_node("RainLayer").get_children())
	for item in dressing:
		var rect := item as ColorRect
		if rect == null or not rect.visible:
			continue
		if rect.offset_bottom >= StormDeckVariation.COMBAT_BAND_TOP_Y:
			return false
	return true


func _expect(condition: bool, message: String) -> Dictionary:
	if condition:
		return {"ok": true}
	return {"ok": false, "message": message}
