extends SceneTree

## Headless smoke: soft-fail respawn + save/load round-trip.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_saves.gd


func _save() -> Node:
	return get_root().get_node_or_null("SaveGame")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame

	var save := _save()
	if save == null:
		push_error("smoke_verify_saves: SaveGame autoload missing")
		quit(1)
		return

	if int(save.get("MAX_SLOTS")) != 5:
		push_error("smoke_verify_saves: expected 5 slots")
		quit(1)
		return

	_clear_user_saves(save)

	var packed := load("res://scenes/sample_space.tscn") as PackedScene
	if packed == null:
		push_error("smoke_verify_saves: failed to load sample_space.tscn")
		quit(1)
		return

	var root := packed.instantiate()
	get_root().add_child(root)
	await process_frame
	await process_frame

	var player := root.get_node_or_null("Player") as CharacterBody2D
	var checkpoint := root.get_node_or_null("World/CheckpointMid") as Area2D
	var fail_pit := root.get_node_or_null("World/FailPit") as Area2D
	if player == null or checkpoint == null or fail_pit == null:
		push_error("smoke_verify_saves: missing Player, CheckpointMid, or FailPit")
		quit(1)
		return

	var spawn := player.global_position
	save.call("initialize_start_checkpoint", spawn)

	# Walk into checkpoint (body_entered; teleport alone does not fire it).
	player.global_position = Vector2(290, 245)
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	for _i in 36:
		await physics_frame
	Input.action_release("move_right")
	await physics_frame
	if not checkpoint.overlaps_body(player):
		push_error("smoke_verify_saves: player should overlap checkpoint area")
		quit(1)
		return
	var expected_cp: Vector2 = checkpoint.call("respawn_position")
	var cp_pos: Vector2 = save.call("get_checkpoint_position")
	if cp_pos.distance_to(expected_cp) > 8.0:
		push_error(
			"smoke_verify_saves: checkpoint not registered (still at %s)" % cp_pos
		)
		quit(1)
		return

	# Enter kill pit in the gap under the platforms (no continuous ground there).
	player.global_position = Vector2(450, 360)
	player.velocity = Vector2.ZERO
	for _i in 6:
		await physics_frame
	if player.global_position.distance_to(cp_pos) > 12.0:
		push_error(
			"smoke_verify_saves: soft-fail respawn expected near checkpoint, got %s"
			% player.global_position
		)
		quit(1)
		return
	if player.velocity.length_squared() > 0.01:
		push_error("smoke_verify_saves: velocity should be cleared on respawn")
		quit(1)
		return

	player.global_position = Vector2(450, 200)
	save.call("set_checkpoint", "test_cp", Vector2(440, 190))
	var saved_pos := player.global_position
	if not bool(save.call("save_to_slot", 0, "Smoke Test", player)):
		push_error("smoke_verify_saves: save_to_slot failed")
		quit(1)
		return

	player.global_position = spawn
	save.call("initialize_start_checkpoint", spawn)
	var err: String = str(await save.call("load_from_slot", 0, player))
	if err != "":
		push_error("smoke_verify_saves: load_from_slot: %s" % err)
		quit(1)
		return
	if player.global_position.distance_to(saved_pos) > 4.0:
		push_error("smoke_verify_saves: loaded position mismatch")
		quit(1)
		return

	if not bool(save.call("autosave", player)):
		push_error("smoke_verify_saves: autosave failed")
		quit(1)
		return
	if not bool(save.call("has_autosave")):
		push_error("smoke_verify_saves: autosave file missing")
		quit(1)
		return

	player.global_position = spawn
	save.call("initialize_start_checkpoint", spawn)
	err = str(await save.call("continue_from_autosave", player))
	if err != "":
		push_error("smoke_verify_saves: continue_from_autosave: %s" % err)
		quit(1)
		return
	if player.global_position.distance_to(saved_pos) > 4.0:
		push_error("smoke_verify_saves: continue did not restore autosave position")
		quit(1)
		return


	if bool(save.call("save_to_slot", 99, "bad", player)):
		push_error("smoke_verify_saves: should refuse slot index 99")
		quit(1)
		return

	print("smoke_verify_saves: OK (soft-fail + save round-trip)")
	quit(0)


func _clear_user_saves(save: Node) -> void:
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(autosave_path):
		DirAccess.remove_absolute(autosave_path)
	var max_slots: int = int(save.get("MAX_SLOTS"))
	for i in max_slots:
		var p: String = save.call("slot_path", i)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)