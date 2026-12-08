extends RefCounted

const ItemRegistry = preload("res://scripts/data/item_registry.gd")
const RunStateLogic = preload("res://scripts/autoload/run_state_logic.gd")
const PuzzleState = preload("res://scripts/challenges/puzzle_state.gd")


func test_full_optional_bag_accepts_protected_required_key() -> Dictionary:
	var durable := RunStateLogic.fresh_durable({
		"checkpoint_id": "town-arrival",
		"checkpoint_scene": "town",
		"checkpoint_position": [96.0, 272.0],
	})
	var first := RunStateLogic.acquire_item(durable, "synthetic-town-token")
	var second := RunStateLogic.acquire_item(first.durable, "synthetic-arena-token")
	var before_key: Dictionary = second.durable
	var overflow := RunStateLogic.acquire_item(before_key, "synthetic-spare-token")
	var keyed := RunStateLogic.acquire_item(before_key, ItemRegistry.REQUIRED_COMPLETION_KEY)
	var optional: Array = keyed.durable.inventory.optional_items
	var protected: Array = keyed.durable.inventory.protected_key_items
	return _expect(
		first.ok
		and second.ok
		and not overflow.ok
		and keyed.ok
		and optional.size() == ItemRegistry.OPTIONAL_CAPACITY
		and protected == [ItemRegistry.REQUIRED_COMPLETION_KEY],
		"a full optional bag must preserve all protected required-key acquisition",
	)


func test_durable_records_are_idempotent_and_validated() -> Dictionary:
	var durable := RunStateLogic.fresh_durable({})
	var reward := RunStateLogic.grant_reward(durable, "synthetic-keepsake-trophy")
	var duplicate_reward := RunStateLogic.grant_reward(
		reward.durable,
		"synthetic-keepsake-trophy",
	)
	var flag := RunStateLogic.record_flag(reward.durable, "neighbor_helped")
	var duplicate_flag := RunStateLogic.record_flag(flag.durable, "neighbor_helped")
	var reply := RunStateLogic.remember_reply(
		flag.durable,
		"harbor_choice",
		"offer_help",
	)
	var duplicate_reply := RunStateLogic.remember_reply(
		reply.durable,
		"harbor_choice",
		"offer_help",
	)
	return _expect(
		reward.ok
		and flag.ok
		and reply.ok
		and duplicate_reward.ok
		and duplicate_flag.ok
		and duplicate_reply.ok
		and not duplicate_reward.changed
		and not duplicate_flag.changed
		and not duplicate_reply.changed
		and (reply.durable.rewards as Array).size() == 1
		and bool(reply.durable.story_flags.neighbor_helped)
		and str(reply.durable.reply_memory.harbor_choice) == "offer_help",
		"durable rewards, flags, and replies must be stable and idempotent",
	)


func test_checkpoint_recovery_preserves_durable_extensions() -> Dictionary:
	var durable := RunStateLogic.fresh_durable({
		"checkpoint_id": "arena-checkpoint",
		"checkpoint_scene": "arena",
		"checkpoint_position": [272.0, 288.0],
		"inventory": {
			"optional_items": ["synthetic-town-token"],
			"protected_key_items": ["synthetic-gate-key"],
		},
		"rewards": ["synthetic-keepsake-trophy"],
		"story_flags": {"neighbor_helped": true},
		"reply_memory": {"harbor_choice": "offer_help"},
	})
	var checkpoint_transient := RunStateLogic.fresh_transient()
	checkpoint_transient["player_hp"] = 7
	checkpoint_transient["puzzle"] = PuzzleState.new(3).to_dictionary()
	var live := checkpoint_transient.duplicate(true)
	live["player_hp"] = 0
	live["demon_hp"] = 0
	var puzzle: Dictionary = live["puzzle"]
	puzzle["completed"] = true
	live["puzzle"] = puzzle
	var recovered := RunStateLogic.recover(durable, checkpoint_transient, live)
	return _expect(
		recovered.durable == durable
		and recovered.transient == checkpoint_transient
		and (recovered.durable.inventory.protected_key_items as Array).size() == 1
		and (recovered.durable.rewards as Array).size() == 1
		and bool(recovered.durable.story_flags.neighbor_helped)
		and str(recovered.durable.reply_memory.harbor_choice) == "offer_help",
		"Checkpoint recovery must preserve all durable progress while restoring local challenge state",
	)


func test_save_schema_rejects_misclassified_and_excess_inventory() -> Dictionary:
	var save := SaveSchema.build_save(
		"town",
		GrayboxConfig.SAFE_SPAWNS["town"],
		{
			"checkpoint_id": "town-arrival",
			"checkpoint_scene": "town",
			"checkpoint_position": [96.0, 272.0],
		},
	)
	var missing_defaults := SaveSchema.validate_save(save)
	save.durable["inventory"] = {
		"optional_items": ["synthetic-gate-key"],
		"protected_key_items": [],
	}
	var misclassified := SaveSchema.validate_save(save)
	save.durable["inventory"] = {
		"optional_items": [
			"synthetic-town-token",
			"synthetic-arena-token",
			"synthetic-spare-token",
		],
		"protected_key_items": [ItemRegistry.REQUIRED_COMPLETION_KEY],
	}
	var excess := SaveSchema.validate_save(save)
	var completed_legacy := SaveSchema.build_save(
		"complete",
		GrayboxConfig.SAFE_SPAWNS["complete"],
		{
			"checkpoint_id": "campaign-complete",
			"checkpoint_scene": "complete",
			"checkpoint_position": [
				GrayboxConfig.SAFE_SPAWNS["complete"].x,
				GrayboxConfig.SAFE_SPAWNS["complete"].y,
			],
			"arena_arrived": true,
			"campaign_completed": true,
		},
	)
	var grandfathered := SaveSchema.validate_save(completed_legacy)
	var missing_arena := completed_legacy.duplicate(true)
	missing_arena["durable"].erase("arena_arrived")
	var invalid_completed := SaveSchema.validate_save(missing_arena)
	return _expect(
		missing_defaults.ok
		and (missing_defaults.durable.inventory.optional_items as Array).is_empty()
		and (missing_defaults.durable.story_flags as Dictionary).is_empty()
		and not misclassified.ok
		and not excess.ok
		and grandfathered.ok
		and (grandfathered.durable.inventory.protected_key_items as Array).is_empty()
		and not invalid_completed.ok,
		"save validation must default absent state and reject class/capacity violations",
	)


func test_named_slot_round_trip_preserves_durable_shared_state() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"durable_shared_state_round_trip"
	)
	_remove_paths(paths)
	RunState.reset_new_run(1, "Durable Run")
	var created_first := SaveService.create_slot(
		1,
		"Durable Run",
		RunState.new_run_save(1, "Durable Run"),
	)
	var token := SaveService.acquire_item("synthetic-town-token")
	var second_token := SaveService.acquire_item("synthetic-arena-token")
	var overflow := SaveService.acquire_item("synthetic-spare-token")
	var key := SaveService.acquire_item(ItemRegistry.REQUIRED_COMPLETION_KEY)
	var reward := SaveService.grant_reward("synthetic-keepsake-trophy")
	var flag := SaveService.record_story_flag("neighbor_helped")
	var reply := SaveService.remember_reply("harbor_choice", "offer_help")
	var safe_save := SaveService.request_safe_action("save")
	var first_saved: Dictionary = SaveService.inspect_slot(1)
	RunState.reset_new_run(2, "Neighbor Run")
	var created_second := SaveService.create_slot(
		2,
		"Neighbor Run",
		RunState.new_run_save(2, "Neighbor Run"),
	)
	var second_saved: Dictionary = SaveService.inspect_slot(2)
	RunState.reset_new_run()
	var continued := SaveService.continue_slot(1)
	await _wait_for_transition()
	var post_continue := SaveService.record_story_flag("continued")
	var durable_after_continue: Dictionary = SaveService.inspect_slot(1).durable
	RunState.recover_at_checkpoint()
	await _wait_for_transition()
	var post_recovery := SaveService.remember_reply("recovery_check", "survived")
	var durable_after_recovery: Dictionary = SaveService.inspect_slot(1).durable
	var neighbor_unchanged: Dictionary = SaveService.inspect_slot(2)
	var restored := RunState.durable.duplicate(true)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		created_first.ok
		and token.ok
		and second_token.ok
		and not overflow.ok
		and key.ok
		and reward.ok
		and flag.ok
		and reply.ok
		and safe_save.ok
		and first_saved.ok
		and str(first_saved.durable.reply_memory.harbor_choice) == "offer_help"
		and created_second.ok
		and continued.ok
		and post_continue.ok
		and post_recovery.ok
		and bool(durable_after_continue.story_flags.continued)
		and str(durable_after_recovery.reply_memory.recovery_check) == "survived"
		and restored.inventory == durable_after_recovery.inventory
		and restored.rewards == durable_after_recovery.rewards
		and restored.story_flags == durable_after_recovery.story_flags
		and restored.reply_memory == durable_after_recovery.reply_memory
		and (
			restored.inventory.optional_items as Array
		).size() == ItemRegistry.OPTIONAL_CAPACITY
		and (
			restored.inventory.protected_key_items as Array
		) == [ItemRegistry.REQUIRED_COMPLETION_KEY]
		and second_saved == neighbor_unchanged
		and not (second_saved.durable.inventory.optional_items as Array).has(
			"synthetic-town-token"
		),
		"named-slot Continue must round-trip every durable field without cross-slot contamination",
	)


func test_failed_durable_write_rolls_back_live_state() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"durable_shared_state_rollback"
	)
	_remove_paths(paths)
	RunState.reset_new_run(1, "Rollback Run")
	var created := SaveService.create_slot(
		1,
		"Rollback Run",
		RunState.new_run_save(1, "Rollback Run"),
	)
	var before := RunState.durable.duplicate(true)
	var registered_before := RunState.registered_safe_save()
	FileAccess.open(paths["1"], FileAccess.WRITE).store_string("{corrupt")
	var corrupt_source := FileAccess.get_file_as_string(paths["1"])
	var failed := SaveService.grant_reward("synthetic-keepsake-trophy")
	var after := RunState.durable.duplicate(true)
	var registered_after := RunState.registered_safe_save()
	var source_after := FileAccess.get_file_as_string(paths["1"])
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		created.ok
		and not failed.ok
		and before == after
		and registered_before == registered_after
		and corrupt_source == source_after,
		"a failed durable save must roll live state back and preserve the prior disk artifact",
	)


func test_synthetic_scene_exposes_optional_and_protected_fixtures() -> Dictionary:
	var town := (
		load("res://scenes/graybox/top_down_town.tscn") as PackedScene
	).instantiate()
	var optional_a := town.get_node_or_null("OptionalItemA")
	var optional_b := town.get_node_or_null("OptionalItemB")
	var trophy := town.get_node_or_null("OptionalTrophy")
	var key := town.get_node_or_null("RequiredKey")
	var key_id := str(key.definition_id) if key != null else ""
	var fixtures_present := (
		optional_a != null
		and optional_b != null
		and trophy != null
		and key != null
	)
	town.free()
	return _expect(
		fixtures_present
		and key_id == ItemRegistry.REQUIRED_COMPLETION_KEY,
		"synthetic town must expose optional and protected-key keyboard acquisition fixtures",
	)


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
