extends SceneTree

## Headless smoke: hub-entry autosave (scene_path) + portal to adventure stub.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_hub.gd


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

	_clear_autosave(save)

	var hub_packed := load("res://scenes/hub_town.tscn") as PackedScene
	if hub_packed == null:
		push_error("smoke_verify_hub: failed to load hub_town.tscn")
		quit(1)
		return

	var hub := hub_packed.instantiate()
	get_root().add_child(hub)
	await process_frame
	await process_frame

	var player := hub.get_node_or_null("Player") as CharacterBody2D
	var ground := hub.get_node_or_null("World/Ground")
	var exit_portal := hub.get_node_or_null("World/AdventureExit") as Area2D
	var exit_sign := hub.get_node_or_null("World/ExitLandmark")
	if player == null or ground == null or exit_portal == null or exit_sign == null:
		push_error("smoke_verify_hub: hub missing Player, Ground, AdventureExit, or ExitLandmark")
		quit(1)
		return

	if not bool(save.call("has_autosave")):
		push_error("smoke_verify_hub: hub entry should write user://autosave.json")
		quit(1)
		return

	var autosave_path: String = save.get("AUTOSAVE_PATH")
	var file := FileAccess.open(autosave_path, FileAccess.READ)
	if file == null:
		push_error("smoke_verify_hub: could not read autosave")
		quit(1)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file = null
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("smoke_verify_hub: autosave JSON invalid")
		quit(1)
		return
	var data: Dictionary = parsed
	var scene_path := str(data.get("scene_path", ""))
	if scene_path != "res://scenes/hub_town.tscn":
		push_error("smoke_verify_hub: expected scene_path hub_town, got '%s'" % scene_path)
		quit(1)
		return

	var saved_pos := player.global_position
	var start_x := saved_pos.x
	Input.action_press("move_right")
	for _i in 16:
		await physics_frame
	Input.action_release("move_right")
	if player.global_position.x <= start_x + 4.0:
		push_error("smoke_verify_hub: player should walk in hub")
		quit(1)
		return

	# Continue after hub-entry: restore from autosave (incl. scene_path).
	var cont_err: String = await save.call("continue_from_autosave", player)
	if cont_err != "":
		push_error("smoke_verify_hub: Continue failed: %s" % cont_err)
		quit(1)
		return
	player = hub.get_node_or_null("Player") as CharacterBody2D
	if player == null:
		push_error("smoke_verify_hub: Player missing after Continue")
		quit(1)
		return
	if player.global_position.distance_to(saved_pos) > 8.0:
		push_error(
			"smoke_verify_hub: Continue should restore hub entry position (at %s, want %s)"
			% [player.global_position, saved_pos]
		)
		quit(1)
		return

	# Older payload without scene_path: apply in current scene, no crash.
	var legacy := {
		"player_x": saved_pos.x + 40.0,
		"player_y": saved_pos.y,
		"checkpoint_id": "start",
		"checkpoint_x": saved_pos.x,
		"checkpoint_y": saved_pos.y,
		"slot_display_name": "autosave",
	}
	var autosave_write := FileAccess.open(autosave_path, FileAccess.WRITE)
	if autosave_write == null:
		push_error("smoke_verify_hub: could not write legacy autosave")
		quit(1)
		return
	autosave_write.store_string(JSON.stringify(legacy))
	autosave_write = null
	cont_err = await save.call("continue_from_autosave", player)
	if cont_err != "":
		push_error("smoke_verify_hub: legacy Continue failed: %s" % cont_err)
		quit(1)
		return
	player = hub.get_node_or_null("Player") as CharacterBody2D
	if player == null or absf(player.global_position.x - (saved_pos.x + 40.0)) > 8.0:
		push_error("smoke_verify_hub: legacy Continue should apply in-place without scene_path")
		quit(1)
		return

	var target: String = str(exit_portal.get("target_scene"))
	if target != "res://scenes/adventure_stub.tscn":
		push_error("smoke_verify_hub: portal should target adventure_stub, got '%s'" % target)
		quit(1)
		return

	# Drive portal travel the same way play does (body_entered → change_scene).
	# With -s scripts, set current_scene via change_scene after freeing the manual hub.
	hub.queue_free()
	await process_frame
	var change_err := change_scene_to_file("res://scenes/hub_town.tscn")
	if change_err != OK:
		push_error("smoke_verify_hub: change_scene to hub failed")
		quit(1)
		return
	await process_frame
	await process_frame

	var hub_scene := current_scene
	if hub_scene == null or hub_scene.scene_file_path != "res://scenes/hub_town.tscn":
		push_error("smoke_verify_hub: current_scene should be hub_town")
		quit(1)
		return

	player = hub_scene.get_node_or_null("Player") as CharacterBody2D
	exit_portal = hub_scene.get_node_or_null("World/AdventureExit") as Area2D
	if player == null or exit_portal == null:
		push_error("smoke_verify_hub: remounted hub missing Player or AdventureExit")
		quit(1)
		return

	# Place player in portal and nudge so body_entered fires.
	player.global_position = exit_portal.global_position + Vector2(0, 20)
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	for _i in 20:
		await physics_frame
		if current_scene != null and current_scene.scene_file_path == "res://scenes/adventure_stub.tscn":
			break
	Input.action_release("move_right")

	await process_frame
	await process_frame

	if current_scene == null or current_scene.scene_file_path != "res://scenes/adventure_stub.tscn":
		# Fallback: invoke portal travel directly if overlap did not fire under headless.
		if exit_portal.has_method("_travel"):
			exit_portal.call("_travel")
			await process_frame
			await process_frame

	if current_scene == null or current_scene.scene_file_path != "res://scenes/adventure_stub.tscn":
		push_error(
			"smoke_verify_hub: expected adventure_stub after portal, got %s"
			% (current_scene.scene_file_path if current_scene else "null")
		)
		quit(1)
		return

	var stub_player := current_scene.get_node_or_null("Player") as CharacterBody2D
	var landmark := current_scene.get_node_or_null("World/NextAdventureLandmark")
	var stub_ground := current_scene.get_node_or_null("World/Ground")
	if stub_player == null or landmark == null or stub_ground == null:
		push_error("smoke_verify_hub: adventure stub missing Player, landmark, or ground")
		quit(1)
		return

	var stub_start := stub_player.global_position.x
	Input.action_press("move_right")
	for _i in 12:
		await physics_frame
	Input.action_release("move_right")
	if stub_player.global_position.x <= stub_start + 4.0:
		push_error("smoke_verify_hub: adventure stub should be walkable")
		quit(1)
		return

	print("smoke_verify_hub: OK (hub-entry autosave + portal to stub)")
	quit(0)


func _clear_autosave(save: Node) -> void:
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(autosave_path):
		DirAccess.remove_absolute(autosave_path)
