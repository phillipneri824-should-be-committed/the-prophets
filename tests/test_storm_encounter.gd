extends RefCounted

const TARGET_SCENE := "res://scenes/graybox/target_actor.tscn"
const PLAYER_SCENE := "res://scenes/graybox/side_scroll_player.tscn"


func test_wave_table_is_two_three_four_with_tiered_hp() -> Dictionary:
	var waves: Array = GrayboxConfig.STORM_WAVES
	var ok := (
		waves.size() == 3
		and (waves[0]["spawn_x"] as Array).size() == 2
		and (waves[1]["spawn_x"] as Array).size() == 3
		and (waves[2]["spawn_x"] as Array).size() == 4
		and int(waves[0]["hp"]) == 1
		and int(waves[1]["hp"]) == 2
		and int(waves[2]["hp"]) == 2
	)
	return _expect(ok, "storm waves must be 2/3/4 Demons with HP tiers 1/2/2 (D3)")


func test_storm_checkpoints_are_registered_and_safe() -> Dictionary:
	var ok := true
	for wave in [1, 2, 3]:
		var cp_id := str(GrayboxConfig.STORM_CHECKPOINT_IDS[wave])
		if not GrayboxConfig.SAFE_CHECKPOINTS.has(cp_id):
			ok = false
			continue
		var pos: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS[cp_id]
		if not GrayboxConfig.is_safe_save_position("ship_deck", pos):
			ok = false
	var cp3: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS["ship_deck-cp3"]
	ok = ok and cp3.x >= 640.0 and cp3.x < 864.0
	return _expect(ok, "CP1-CP3 must be registered, safe, and inside the deck bounds")


func test_completed_waves_prefers_durable_cp3_flag() -> Dictionary:
	var durable_cp3 := {"story_flags": {"ship.cp3_reached": true}}
	var durable_none := {"story_flags": {}}
	var transient_wave_two := {"storm": {"wave": 2, "demons": [], "rescued": true}}
	var transient_overflow := {"storm": {"wave": 9, "demons": [], "rescued": true}}
	var ok := (
		RunStateLogic.storm_waves_completed(durable_cp3, {}) == 3
		and RunStateLogic.storm_waves_completed(durable_none, transient_wave_two) == 2
		and RunStateLogic.storm_waves_completed(durable_none, transient_overflow) == 3
		and RunStateLogic.storm_waves_completed(durable_none, {}) == 0
	)
	return _expect(ok, "completed waves must come from the CP3 flag, else clamped transient wave")


func test_local_recovery_grants_grace_only_on_the_deck() -> Dictionary:
	var cp1: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS["ship_deck-cp1"]
	var deck := RunStateLogic.local_recovery({
		"scene_id": "ship_deck",
		"spawn": cp1,
		"transient": {
			"player_hp": 8,
			"protection_remaining": 1.2,
			"storm": {"wave": 1, "demons": [], "rescued": true},
		},
	})
	var arena := RunStateLogic.local_recovery({
		"scene_id": "arena",
		"spawn": Vector2(96, 288),
		"transient": {"player_hp": 8, "protection_remaining": 0.0},
	})
	var deck_transient: Dictionary = deck["transient"]
	var arena_transient: Dictionary = arena["transient"]
	var deck_storm: Dictionary = deck_transient["storm"]
	var ok: bool = (
		str(deck["scene_id"]) == "ship_deck"
		and deck["spawn"] == cp1
		and int(deck_transient["player_hp"]) == 8
		and is_equal_approx(float(deck_transient["protection_remaining"]), 0.0)
		and is_equal_approx(float(deck_transient["restore_grace_remaining"]), GrayboxConfig.STORM_RESTORE_GRACE_SECONDS)
		and bool(deck_storm["rescued"])
		and is_equal_approx(float(arena_transient["restore_grace_remaining"]), 0.0)
	)
	return _expect(ok, "CP1/CP2 recovery must restore full HP, clear protection, and grant grace on the deck only")


func test_local_checkpoint_leaves_disk_save_untouched() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("storm_encounter_local")
	_remove_paths(paths)
	SaveService.create_slot(1, "Jonah", RunState.new_run_save(1, "Jonah", "jonah"))
	RunState.reset_new_run(1, "Jonah", "jonah")
	var disk_before := FileAccess.get_file_as_string(SaveService.slot_path(1))

	var cp1: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS["ship_deck-cp1"]
	var local := RunStateLogic.fresh_transient()
	local["storm"] = {"wave": 1, "demons": [], "rescued": true}
	var recorded := RunState.set_local_checkpoint("ship_deck-cp1", "ship_deck", cp1, local)
	var disk_after := FileAccess.get_file_as_string(SaveService.slot_path(1))

	var wrong_scene_refused := not RunState.set_local_checkpoint("ship_deck-cp1", "arena", cp1, local)
	var wrong_position_refused := not RunState.set_local_checkpoint(
		"ship_deck-cp2", "ship_deck", cp1, local
	)
	var local_id := RunState.local_checkpoint_id()

	RunState.apply_save(SaveService.inspect_slot(1))
	var cleared_on_load := RunState.local_checkpoint_id() == ""

	RunState.reset_new_run()
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		recorded
		and disk_before == disk_after
		and wrong_scene_refused
		and wrong_position_refused
		and local_id == "ship_deck-cp1"
		and cleared_on_load,
		"CP1 must be recorded in-session only, refused for mismatched scene/position, and cleared when a save loads",
	)


func test_restore_grace_blocks_damage_then_expires() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var prev_hp: Variant = RunState.transient.get("player_hp", 8)
	var prev_grace: Variant = RunState.transient.get("restore_grace_remaining", 0.0)
	RunState.transient["player_hp"] = 5
	RunState.transient["restore_grace_remaining"] = GrayboxConfig.STORM_RESTORE_GRACE_SECONDS
	var player := (load(PLAYER_SCENE) as PackedScene).instantiate()
	tree.root.add_child(player)

	player.take_damage(1)
	var blocked_hp := int(RunState.transient["player_hp"])
	var grace_active: bool = player.is_restore_grace_active()

	RunState.transient["restore_grace_remaining"] = 0.0
	player.take_damage(1)
	var damaged_hp := int(RunState.transient["player_hp"])

	player.free()
	RunState.transient["player_hp"] = prev_hp
	RunState.transient["restore_grace_remaining"] = prev_grace
	return _expect(
		blocked_hp == 5 and grace_active and damaged_hp == 4,
		"restore grace must block damage while active and allow it after expiry",
	)


func test_storm_demons_keep_their_own_hp() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var prev_demon_hp: Variant = RunState.transient.get("demon_hp", 2)
	RunState.transient["demon_hp"] = 7
	var packed := load(TARGET_SCENE) as PackedScene
	var first := packed.instantiate()
	var second := packed.instantiate()
	for demon in [first, second]:
		demon.set("target_kind", "demon")
		demon.set("starting_hp", 2)
		demon.set("persists_hp_to_run_state", false)
	tree.root.add_child(first)
	tree.root.add_child(second)

	var first_state = first.get("_state")
	first_state._next_attack_ms = 0
	first.receive_attack(1)
	var first_hp: int = first.get("_state").hp
	var second_hp: int = second.get("_state").hp
	var shared_untouched := int(RunState.transient["demon_hp"]) == 7

	first.free()
	second.free()
	RunState.transient["demon_hp"] = prev_demon_hp
	return _expect(
		first_hp == 1 and second_hp == 2 and shared_untouched,
		"storm Demons must keep their own HP and leave RunState demon_hp alone",
	)


func test_storm_wave_flow_runs_rescue_locals_and_disk_cp3() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var paths := SaveService.configure_slot_paths_for_tests("storm_encounter_flow")
	_remove_paths(paths)
	SaveService.create_slot(1, "Jonah", RunState.new_run_save(1, "Jonah", "jonah"))
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.current_scene_id = "ship_deck"
	var deck := (load("res://scenes/campaigns/jonah/ship_deck.tscn") as PackedScene).instantiate()
	tree.root.add_child(deck)
	await tree.process_frame
	var demons: Node = deck.get_node("Demons")
	var checks := {}

	checks["framing_open"] = str(deck.get("_page_id")) == "dlg.ship.storm_escalation.1"
	deck.call("complete_storm_framing_page")
	checks["wave1_is_two"] = demons.get_child_count() == 2

	await _defeat_all(tree, demons)
	checks["rescue_opens"] = str(deck.get("_page_id")) == "dlg.ship.rescue"
	var disk_before_cp1 := FileAccess.get_file_as_string(SaveService.slot_path(1))
	deck.call("complete_storm_framing_page")
	checks["cp1_local"] = RunState.local_checkpoint_id() == "ship_deck-cp1"
	checks["cp1_not_on_disk"] = FileAccess.get_file_as_string(SaveService.slot_path(1)) == disk_before_cp1
	checks["escalation2_opens"] = str(deck.get("_page_id")) == "dlg.ship.storm_escalation.2"
	deck.call("complete_storm_framing_page")
	checks["wave2_is_three"] = demons.get_child_count() == 3

	await _defeat_all(tree, demons)
	checks["cp2_local"] = RunState.local_checkpoint_id() == "ship_deck-cp2"
	checks["escalation3_opens"] = str(deck.get("_page_id")) == "dlg.ship.storm_escalation.3"
	deck.call("complete_storm_framing_page")
	checks["wave3_is_four"] = demons.get_child_count() == 4

	await _defeat_all(tree, demons)
	var loaded := SaveService.inspect_slot(1)
	var disk_flags: Dictionary = loaded.get("durable", {}).get("story_flags", {})
	checks["cp3_on_disk"] = str(loaded.get("durable", {}).get("checkpoint_id", "")) == "ship_deck-cp3"
	checks["cp3_flags_durable"] = bool(disk_flags.get("ship.cp3_reached", false)) and bool(disk_flags.get("ship.rescue_done", false))
	checks["waves_done"] = RunStateLogic.storm_waves_completed(RunState.durable, RunState.transient) == 3
	checks["local_cleared_at_cp3"] = RunState.local_checkpoint_id() == ""

	deck.queue_free()
	await tree.process_frame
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
		"storm flow failed checks: %s" % ", ".join(failed),
	)


func _defeat_all(tree: SceneTree, demons: Node) -> void:
	for demon in demons.get_children():
		var state = demon.get("_state")
		for _hit in range(2):
			state._next_attack_ms = 0
			demon.receive_attack(1)
	await tree.create_timer(0.3).timeout


func test_demon_contact_area_detects_the_player_layer() -> Dictionary:
	var demon := (load(TARGET_SCENE) as PackedScene).instantiate()
	var player := (load(PLAYER_SCENE) as PackedScene).instantiate() as CharacterBody2D
	var contact := demon.get_node("ContactArea") as Area2D
	var player_layer: int = player.collision_layer
	var ok := (contact.collision_mask & player_layer) != 0
	demon.free()
	player.free()
	return _expect(
		ok,
		"Demon ContactArea mask must include the player's collision layer or Demons never hit Jonah",
	)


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
