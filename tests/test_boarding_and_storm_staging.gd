extends RefCounted

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")
const DialogueCatalogScript = preload("res://scripts/dialogue/dialogue_catalog.gd")


func test_config_registry_and_bounds() -> Dictionary:
	var ok := (
		GrayboxConfig.SHIP_DECK_BOUNDS == Vector2i(864, 360)
		and GrayboxConfig.world_bounds("ship_deck") == Rect2(Vector2.ZERO, Vector2(864, 360))
		and GrayboxConfig.scene_path("ship_deck") == GrayboxConfig.SHIP_DECK_SCENE
		and GrayboxConfig.scene_id_from_path(GrayboxConfig.SHIP_DECK_SCENE) == "ship_deck"
		and GrayboxConfig.scene_path("great_fish") == GrayboxConfig.GREAT_FISH_SCENE
		and GrayboxConfig.scene_id_from_path(GrayboxConfig.GREAT_FISH_SCENE) == "great_fish"
		and CampaignRegistry.is_campaign_scene("jonah", "ship_deck")
		and CampaignRegistry.is_campaign_scene("jonah", "great_fish")
		and int(RunStateLogic.FRESH_TRANSIENT.get("demon_hp", 0)) == 2
		and RunStateLogic.FRESH_TRANSIENT.has("storm")
		and int((RunStateLogic.FRESH_TRANSIENT["storm"] as Dictionary).get("wave", -1)) == 0
	)
	return {"ok": ok, "message": "Config, registry, or transient storm defaults failed."}


func test_save_schema_ship_deck_checkpoints() -> Dictionary:
	for cp_id in ["ship_deck-cp0", "ship_deck-cp1", "ship_deck-cp2", "ship_deck-cp3"]:
		var pos: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS[cp_id]
		var durable := RunStateLogic.fresh_durable({
			"checkpoint_id": cp_id,
			"checkpoint_scene": "ship_deck",
			"checkpoint_position": [pos.x, pos.y],
			"campaign_chapter": "ship_storm",
			"campaign_state": "active",
			"site": "ship_deck",
		})
		var save := SaveSchema.build_save("ship_deck", pos, durable, 1, "Jonah", "jonah")
		var res := SaveSchema.validate_save(save)
		if not res.ok:
			return {"ok": false, "message": "Expected %s to validate: %s" % [cp_id, str(res.error)]}

	var cp3_pos: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS["ship_deck-cp3"]
	if cp3_pos.x < 640.0 or cp3_pos.x >= 864.0:
		return {"ok": false, "message": "Expected cp3 x in [640, 864), got %s" % cp3_pos}

	var bad_pos := Vector2(900.0, 288.0)
	var bad_durable := RunStateLogic.fresh_durable({
		"checkpoint_id": "ship_deck-cp0",
		"checkpoint_scene": "ship_deck",
		"checkpoint_position": [bad_pos.x, bad_pos.y],
		"campaign_chapter": "ship_storm",
		"campaign_state": "active",
	})
	var bad_save := SaveSchema.build_save("ship_deck", bad_pos, bad_durable, 1, "Jonah", "jonah")
	if SaveSchema.validate_save(bad_save).ok:
		return {"ok": false, "message": "Expected out-of-bounds ship_deck position to fail."}

	var unreg_durable := RunStateLogic.fresh_durable({
		"checkpoint_id": "ship_deck-cp99",
		"checkpoint_scene": "ship_deck",
		"checkpoint_position": [224.0, 288.0],
		"campaign_chapter": "ship_storm",
		"campaign_state": "active",
	})
	var unreg_save := SaveSchema.build_save("ship_deck", Vector2(224, 288), unreg_durable, 1, "Jonah", "jonah")
	if SaveSchema.validate_save(unreg_save).ok:
		return {"ok": false, "message": "Expected unregistered ship_deck checkpoint to fail."}

	return {"ok": true, "message": ""}


func test_hit_inert_sailor_ignores_attack() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var packed := load("res://scenes/graybox/target_actor.tscn") as PackedScene
	var sailor := packed.instantiate()
	sailor.set("target_kind", "innocent")
	sailor.set("hit_inert", true)
	tree.root.add_child(sailor)
	var reacted_count := [0]
	sailor.connect("reacted", func(_is_innocent: bool): reacted_count[0] += 1)
	var outcome: Dictionary = sailor.call("receive_attack", 1)
	sailor.queue_free()
	await tree.process_frame
	var ok: bool = (
		not bool(outcome.get("damaged", true))
		and not bool(outcome.get("reacted", true))
		and not bool(outcome.get("defeated", true))
		and int(reacted_count[0]) == 0
	)
	return {"ok": ok, "message": "hit_inert sailor reacted to receive_attack."}


func test_dialogue_catalog_ship_storm_copy() -> Dictionary:
	DialogueCatalogScript.reload()
	if not DialogueCatalogScript.has_id("dlg.ship.boarding"):
		return {"ok": false, "message": "Missing dlg.ship.boarding"}
	if not DialogueCatalogScript.has_id("dlg.ship.storm_escalation.1"):
		return {"ok": false, "message": "Missing dlg.ship.storm_escalation.1"}
	var entry := DialogueCatalogScript.get_entry("dlg.ship.storm_escalation.1")
	var pages: Array = entry.get("pages", [])
	if pages.is_empty():
		return {"ok": false, "message": "dlg.ship.storm_escalation.1 has no pages"}
	var text := str((pages[0] as Dictionary).get("text", ""))
	if text.find("Lord") == -1:
		return {"ok": false, "message": "Storm framing must credit the Lord with sending the storm."}
	if text.to_lower().find("demon") != -1 and text.to_lower().find("sent the storm") != -1:
		return {"ok": false, "message": "Demons must never be credited with causing the storm."}
	return {"ok": true, "message": ""}


func test_joppa_boarding_smoke() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var paths := SaveService.configure_slot_paths_for_tests("joppa_boarding_smoke")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Jonah",
		RunState.new_run_save(1, "Jonah", "jonah"),
	)
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.current_scene_id = "joppa"
	var packed := load("res://scenes/campaigns/jonah/joppa.tscn") as PackedScene
	var joppa := packed.instantiate()
	tree.root.add_child(joppa)
	await tree.process_frame

	var exit_portal := joppa.get_node_or_null("ExitPortal")
	var has_exit_portal := exit_portal != null
	var exit_target := str(exit_portal.get("target_scene_id")) if exit_portal != null else ""
	var has_gangplank := joppa.get_node_or_null("GangplankTrigger") != null
	var has_captain := joppa.get_node_or_null("Crew/Captain") != null
	var sailors := 0
	for child in joppa.get_node("Crew").get_children():
		if child.is_in_group("protected_sailors"):
			sailors += 1

	joppa.call("start_boarding")
	var locked_during_page := (
		bool(RunState.transient.get("dialogue_active", false))
		and RunState.blocks_player_control()
	)
	joppa.call("complete_boarding_page")
	var unlocked_after := not bool(RunState.transient.get("dialogue_active", true))
	var chapter := str(RunState.durable.get("campaign_chapter", ""))
	var site := str(RunState.durable.get("site", ""))
	var cp_id := str(RunState.durable.get("checkpoint_id", ""))

	await _wait_for_transition()
	if is_instance_valid(joppa):
		joppa.queue_free()
	if tree.current_scene != null:
		tree.current_scene.queue_free()
	await tree.process_frame
	RunState.leave_unsafe_state("transition")
	RunState.clear_unsafe_states()
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.reset_new_run()

	var ok := (
		has_exit_portal
		and exit_target == "overworld"
		and has_gangplank
		and has_captain
		and sailors >= 4
		and locked_during_page
		and unlocked_after
		and chapter == "ship_storm"
		and site == "ship_deck"
		and cp_id == "ship_deck-cp0"
	)
	return {
		"ok": ok,
		"message": "Joppa boarding smoke failed: sailors=%d locked=%s unlocked=%s chapter=%s site=%s cp=%s"
			% [sailors, locked_during_page, unlocked_after, chapter, site, cp_id],
	}


func test_ship_deck_staging_smoke() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var paths := SaveService.configure_slot_paths_for_tests("ship_deck_staging_smoke")
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Jonah",
		RunState.new_run_save(1, "Jonah", "jonah"),
	)
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.current_scene_id = "ship_deck"
	var packed := load("res://scenes/campaigns/jonah/ship_deck.tscn") as PackedScene
	var deck := packed.instantiate()
	tree.root.add_child(deck)
	await tree.process_frame

	var hud := deck.get_node_or_null("HUD")
	var hint_btn := hud.get_node_or_null("HintButton") as Control if hud != null else null
	var locked_on_arrival := bool(RunState.transient.get("dialogue_active", false))
	var blocked_during_framing := RunState.blocks_player_control()

	var protected_count := 0
	var all_hit_inert_and_near := true
	for name in ["Captain", "Sailor1", "Sailor2", "Sailor3"]:
		var n := deck.get_node_or_null(name) as Node2D
		if n != null:
			protected_count += 1
			if not bool(n.get("hit_inert")) or n.position.x >= 224.0:
				all_hit_inert_and_near = false

	var rain_clear_of_combat_band := true
	for drop in deck.get_node("RainLayer").get_children():
		if drop is Control and (drop as Control).offset_bottom > 240.0:
			rain_clear_of_combat_band = false

	deck.call("complete_storm_framing_page")
	var flag_set := bool((RunState.durable.get("story_flags", {}) as Dictionary).get("ship.storm_framed", false))
	var unlocked_after := not bool(RunState.transient.get("dialogue_active", true))
	var unblocked_after_framing := not RunState.blocks_player_control()
	var loaded := SaveService.inspect_slot(1)
	var disk_flag_set := bool(
		(loaded.get("durable", {}).get("story_flags", {}) as Dictionary).get("ship.storm_framed", false)
	)

	var ok := (
		hud != null
		and not bool(hud.get("map_allowed"))
		and hint_btn != null
		and not hint_btn.visible
		and locked_on_arrival
		and blocked_during_framing
		and protected_count == 4
		and all_hit_inert_and_near
		and rain_clear_of_combat_band
		and flag_set
		and disk_flag_set
		and unlocked_after
		and unblocked_after_framing
	)
	deck.queue_free()
	await tree.process_frame
	RunState.clear_unsafe_states()
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.reset_new_run()
	return {"ok": ok, "message": "ship_deck staging smoke check failed."}


func _wait_for_transition() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for _i in range(30):
		if not TransitionService.is_transitioning():
			break
		await tree.process_frame
	await tree.process_frame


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
