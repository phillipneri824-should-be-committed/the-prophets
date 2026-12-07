extends RefCounted


func test_continue_round_trip_reloads_safe_spawn() -> Dictionary:
	var paths := SaveService.configure_paths_for_tests("graybox_continue_test")
	_remove_paths(paths)
	var save := RunState.set_safe_boundary(
		"arena",
		"arena-checkpoint",
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
	)
	var created := SaveService.create_slot(1, "Continue Test", save)
	RunState.reset_new_run()
	var continued := SaveService.continue_run(1)
	await _wait_for_transition()
	var player: Node = Engine.get_main_loop().current_scene.get_node_or_null("Player")
	var restored_safe_spawn: bool = (
		player != null
		and player.global_position.is_equal_approx(
			GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"]
		)
	)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return {
		"ok": created.ok and continued.ok and restored_safe_spawn,
		"message": (
			"write, Continue, or safe-spawn restoration failed"
			if not (created.ok and continued.ok and restored_safe_spawn)
			else ""
		),
	}


func test_recovers_previous_save_after_interrupted_commit() -> Dictionary:
	var paths := SaveService.configure_paths_for_tests("graybox_recovery_test")
	_remove_paths(paths)
	var save := SaveSchema.build_save(
		"arena",
		GrayboxConfig.SAFE_SPAWNS["arena"],
		{
			"checkpoint_id": "arena-arrival",
			"checkpoint_scene": "arena",
			"checkpoint_position": [96.0, 288.0],
		}
	)
	var file := FileAccess.open(paths.previous, FileAccess.WRITE)
	file.store_string(JSON.stringify(save))
	file.close()

	var recovered := SaveService.recover_interrupted_write()
	var inspected := SaveService.inspect_save()
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return {
		"ok": recovered.ok and inspected.ok and SaveSchema.validate_save(save).ok,
		"message": (
			"interrupted-write recovery did not restore the last valid save"
			if not (recovered.ok and inspected.ok)
			else ""
		),
	}


func _wait_for_transition() -> void:
	for _frame in range(20):
		await Engine.get_main_loop().process_frame
		if not TransitionService.is_transitioning():
			return


func _remove_paths(paths: Dictionary) -> void:
	for key in ["save", "temporary", "previous"]:
		var path: String = paths[key]
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
