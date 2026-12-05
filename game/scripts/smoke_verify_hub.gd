extends SceneTree

## Headless smoke: overworld, towns, gate arrow, autosave/Continue, adventure stub exit.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_hub.gd
##
## The player's own autosave and slot files are backed up first and put back at the end.


func _save() -> Node:
	return get_root().get_node_or_null("SaveGame")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame

	var save := _save()
	if save == null:
		push_error("smoke_verify_hub: SaveGame autoload missing")
		quit(1)
		return

	_backup_files(save)
	_clear_autosave(save)

	var ok: bool = (
		await _smoke_overworld_boot(save)
		and await _smoke_joppa_round_trip(save)
		and await _smoke_jerusalem_round_trip(save)
		and await _smoke_continue_and_legacy(save)
		and await _smoke_adventure_portal(save)
	)
	# The player's own autosave and slots go back as they were, pass or fail (a failing step has
	# already called quit(1); the tree only quits at the end of the frame, after this).
	_restore_files()
	if not ok:
		return

	print("smoke_verify_hub: OK (overworld, towns, arrow, autosave, adventure stub)")
	quit(0)


var _backup: Dictionary = {}


func _backup_files(save: Node) -> void:
	var paths: Array = [str(save.get("AUTOSAVE_PATH"))]
	for i in int(save.get("MAX_SLOTS")) + 1:  # covers 0- and 1-based slot numbers
		paths.append(str(save.call("slot_path", i)))
	for path in paths:
		_backup[path] = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else null


func _restore_files() -> void:
	for path in _backup:
		if _backup[path] == null:
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
		else:
			var f := FileAccess.open(path, FileAccess.WRITE)
			if f != null:
				f.store_string(_backup[path])


func _smoke_overworld_boot(save: Node) -> bool:
	var ow_packed := load("res://scenes/overworld.tscn") as PackedScene
	if ow_packed == null:
		push_error("smoke_verify_hub: failed to load overworld.tscn")
		quit(1)
		return false

	var ow := ow_packed.instantiate()
	get_root().add_child(ow)
	await process_frame
	await process_frame

	if ow.scene_file_path != "res://scenes/overworld.tscn":
		push_error("smoke_verify_hub: overworld scene path missing on instance")
		quit(1)
		return false

	var player := ow.get_node_or_null("Player") as CharacterBody2D
	if player == null:
		push_error("smoke_verify_hub: overworld missing Player")
		quit(1)
		return false

	if not bool(save.call("has_autosave")):
		push_error("smoke_verify_hub: overworld entry should write autosave")
		quit(1)
		return false

	var data := _read_autosave(save)
	if str(data.get("scene_path", "")) != "res://scenes/overworld.tscn":
		push_error("smoke_verify_hub: expected overworld scene_path in autosave")
		quit(1)
		return false

	var hud := ow.get_node_or_null("GateArrowHud")
	var arrow := ow.get_node_or_null("GateArrowHud/Margin/Arrow") as CanvasItem
	if hud == null or arrow == null:
		push_error("smoke_verify_hub: missing gate arrow HUD")
		quit(1)
		return false
	if not arrow.visible:
		push_error("smoke_verify_hub: gate arrow should be visible on overworld")
		quit(1)
		return false

	var start_x := player.global_position.x
	Input.action_press("move_right")
	for _i in 12:
		await physics_frame
	Input.action_release("move_right")
	if player.global_position.x <= start_x + 4.0:
		push_error("smoke_verify_hub: player should walk on overworld")
		quit(1)
		return false

	ow.set_meta("smoke_player_pos", player.global_position)
	ow.set_meta("smoke_saved", true)
	return true


func _smoke_joppa_round_trip(save: Node) -> bool:
	var ow := _find_overworld()
	if ow == null:
		push_error("smoke_verify_hub: no overworld for Joppa test")
		quit(1)
		return false

	# Portals use change_scene_to_file; free the manually mounted overworld first.
	ow.queue_free()
	await process_frame

	var mount_err := change_scene_to_file("res://scenes/overworld.tscn")
	if mount_err != OK:
		push_error("smoke_verify_hub: mount overworld for portal test failed")
		quit(1)
		return false
	await process_frame
	await process_frame

	ow = current_scene
	var player := ow.get_node_or_null("Player") as CharacterBody2D
	var portal := ow.get_node_or_null("World/Map/Sites/Joppa/Portal") as Area2D
	if player == null or portal == null:
		push_error("smoke_verify_hub: missing Joppa portal or player")
		quit(1)
		return false

	_portal_travel(portal, player)
	await process_frame
	await process_frame

	if current_scene == null or not _is_town_scene(current_scene.scene_file_path):
		push_error("smoke_verify_hub: expected town after Joppa enter")
		quit(1)
		return false

	if current_scene.get_node_or_null("GateArrowHud") != null:
		push_error("smoke_verify_hub: gate arrow should be absent in town")
		quit(1)
		return false

	var town_path := current_scene.scene_file_path
	player = current_scene.get_node_or_null("Player") as CharacterBody2D
	var data := _read_autosave(save)
	if str(data.get("scene_path", "")) != town_path:
		push_error("smoke_verify_hub: town entry should update scene_path")
		quit(1)
		return false

	var back := current_scene.get_node_or_null("World/OverworldExit") as Area2D
	if back == null:
		push_error("smoke_verify_hub: town missing OverworldExit")
		quit(1)
		return false

	_portal_travel(back, player)
	await process_frame
	await process_frame

	if current_scene == null or current_scene.scene_file_path != "res://scenes/overworld.tscn":
		push_error("smoke_verify_hub: expected overworld after town exit")
		quit(1)
		return false

	player = current_scene.get_node_or_null("Player") as CharacterBody2D
	if player == null or player.global_position.distance_to(WorldMap.return_spawn("joppa")) > 24.0:
		push_error(
			"smoke_verify_hub: should return near Joppa marker (pos=%s)"
			% player.global_position
		)
		quit(1)
		return false

	arrow_visible_or_fail(current_scene)
	current_scene.set_meta("smoke_joppa_ok", true)
	return true


func _smoke_jerusalem_round_trip(save: Node) -> bool:
	if current_scene == null or current_scene.scene_file_path != "res://scenes/overworld.tscn":
		push_error("smoke_verify_hub: need overworld for Jerusalem test")
		quit(1)
		return false

	var player := current_scene.get_node_or_null("Player") as CharacterBody2D
	var portal := current_scene.get_node_or_null("World/Map/Sites/Jerusalem/Portal") as Area2D
	if player == null or portal == null:
		push_error("smoke_verify_hub: missing Jerusalem portal")
		quit(1)
		return false

	_portal_travel(portal, player)
	await process_frame
	await process_frame

	if current_scene == null or current_scene.scene_file_path != "res://scenes/town_jerusalem.tscn":
		push_error("smoke_verify_hub: expected town_jerusalem")
		quit(1)
		return false

	player = current_scene.get_node_or_null("Player") as CharacterBody2D
	var back := current_scene.get_node_or_null("World/OverworldExit") as Area2D
	_portal_travel(back, player)
	await process_frame
	await process_frame

	player = current_scene.get_node_or_null("Player") if current_scene else null
	if current_scene == null or current_scene.scene_file_path != "res://scenes/overworld.tscn":
		push_error("smoke_verify_hub: expected overworld after Jerusalem")
		quit(1)
		return false
	player = current_scene.get_node_or_null("Player") as CharacterBody2D
	if player == null or player.global_position.distance_to(WorldMap.return_spawn("jerusalem")) > 24.0:
		push_error("smoke_verify_hub: should return near Jerusalem marker")
		quit(1)
		return false

	return true


func _smoke_continue_and_legacy(save: Node) -> bool:
	var player := current_scene.get_node_or_null("Player") as CharacterBody2D
	if player == null:
		push_error("smoke_verify_hub: no player for Continue test")
		quit(1)
		return false

	var saved_pos := player.global_position
	var cont_err: String = await save.call("continue_from_autosave", player)
	if cont_err != "":
		push_error("smoke_verify_hub: Continue failed: %s" % cont_err)
		quit(1)
		return false

	player = current_scene.get_node_or_null("Player") as CharacterBody2D
	if player == null or player.global_position.distance_to(saved_pos) > 12.0:
		push_error("smoke_verify_hub: Continue should restore position")
		quit(1)
		return false

	var autosave_path: String = save.get("AUTOSAVE_PATH")
	# Legacy save: no scene_path, no world_units and no overworld_map. Its position belongs to
	# the old two-town overworld, so Continue must re-home the player at Joppa (story 5.1, R6).
	var legacy := {
		"player_x": (saved_pos.x + 20.0) * 2.0,
		"player_y": saved_pos.y * 2.0,
		"checkpoint_id": "overworld",
		"checkpoint_x": saved_pos.x * 2.0,
		"checkpoint_y": saved_pos.y * 2.0,
		"slot_display_name": "autosave",
	}
	var w := FileAccess.open(autosave_path, FileAccess.WRITE)
	if w == null:
		push_error("smoke_verify_hub: could not write legacy autosave")
		quit(1)
		return false
	w.store_string(JSON.stringify(legacy))
	w = null

	cont_err = await save.call("continue_from_autosave", player)
	if cont_err != "":
		push_error("smoke_verify_hub: legacy Continue failed: %s" % cont_err)
		quit(1)
		return false
	player = current_scene.get_node_or_null("Player") as CharacterBody2D
	if player == null or player.global_position.distance_to(WorldMap.return_spawn("joppa")) > 1.0:
		push_error("smoke_verify_hub: legacy overworld Continue should land at Joppa's safe spawn")
		quit(1)
		return false

	# A current save whose position now falls in the sea loads on open ground nearby.
	var wet := save.call("capture_payload", player) as Dictionary
	var sea := WorldMap.site_position("joppa") + Vector2(-WorldMap.TILE * 6, 0)
	if WorldMap.is_standable(sea):
		push_error("smoke_verify_hub: expected the sea west of Joppa to be blocked")
		quit(1)
		return false
	wet["player_x"] = sea.x
	wet["player_y"] = sea.y
	w = FileAccess.open(autosave_path, FileAccess.WRITE)
	w.store_string(JSON.stringify(wet))
	w = null
	cont_err = await save.call("continue_from_autosave", player)
	player = current_scene.get_node_or_null("Player") as CharacterBody2D
	if (
		cont_err != ""
		or player == null
		or not WorldMap.is_standable(player.global_position)
		or player.global_position.distance_to(sea) > WorldMap.TILE * 12
	):
		push_error("smoke_verify_hub: a save in the sea should load on nearby open ground")
		quit(1)
		return false

	return true


func _smoke_adventure_portal(save: Node) -> bool:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame

	var err := change_scene_to_file("res://scenes/town_joppa.tscn")
	if err != OK:
		push_error("smoke_verify_hub: change_scene to town_joppa failed")
		quit(1)
		return false
	await process_frame
	await process_frame

	var hub_scene := current_scene
	if hub_scene == null:
		push_error("smoke_verify_hub: town_joppa not current")
		quit(1)
		return false

	var player := hub_scene.get_node_or_null("Player") as CharacterBody2D
	var exit_portal := hub_scene.get_node_or_null("World/AdventureExit") as Area2D
	if player == null or exit_portal == null:
		push_error("smoke_verify_hub: town missing adventure exit")
		quit(1)
		return false

	if str(exit_portal.get("target_scene")) != "res://scenes/adventure_stub.tscn":
		push_error("smoke_verify_hub: adventure portal target wrong")
		quit(1)
		return false

	player.global_position = exit_portal.global_position + Vector2(0, 10)
	_portal_travel(exit_portal, player)
	await process_frame
	await process_frame

	if current_scene == null or current_scene.scene_file_path != "res://scenes/adventure_stub.tscn":
		push_error("smoke_verify_hub: expected adventure_stub")
		quit(1)
		return false

	var stub_player := current_scene.get_node_or_null("Player") as CharacterBody2D
	if stub_player == null:
		push_error("smoke_verify_hub: stub missing player")
		quit(1)
		return false

	var sx := stub_player.global_position.x
	Input.action_press("move_right")
	for _i in 10:
		await physics_frame
	Input.action_release("move_right")
	if stub_player.global_position.x <= sx + 4.0:
		push_error("smoke_verify_hub: adventure stub should be walkable")
		quit(1)
		return false

	return true


func arrow_visible_or_fail(scene: Node) -> void:
	var arrow := scene.get_node_or_null("GateArrowHud/Margin/Arrow") as CanvasItem
	if arrow == null or not arrow.visible:
		push_error("smoke_verify_hub: gate arrow should show on overworld return")
		quit(1)


func _portal_travel(portal: Area2D, player: CharacterBody2D) -> void:
	player.global_position = portal.global_position
	player.velocity = Vector2.ZERO
	if portal.has_method("_travel"):
		portal.call("_travel")


func _find_overworld() -> Node:
	for child in get_root().get_children():
		if child.scene_file_path == "res://scenes/overworld.tscn":
			return child
	if current_scene != null and current_scene.scene_file_path == "res://scenes/overworld.tscn":
		return current_scene
	return null


func _is_town_scene(path: String) -> bool:
	return path == "res://scenes/town_joppa.tscn" or path == "res://scenes/town_jerusalem.tscn"


func _read_autosave(save: Node) -> Dictionary:
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	var file := FileAccess.open(autosave_path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func _clear_autosave(save: Node) -> void:
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(autosave_path):
		DirAccess.remove_absolute(autosave_path)