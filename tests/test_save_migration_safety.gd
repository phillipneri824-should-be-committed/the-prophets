extends RefCounted


func test_supported_legacy_save_rehomes_by_identifier_atomically() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("legacy_migration_test")
	_remove_paths(paths)
	DirAccess.make_dir_recursive_absolute(paths["directory"])
	SaveService.create_slot(2, "Healthy", RunState.new_run_save(2, "Healthy"))
	var healthy_before := FileAccess.get_file_as_string(paths["2"])
	var anchors := [
		{"id": "town-arrival", "scene": "town", "spawn": GrayboxConfig.SAFE_SPAWNS["town"]},
		{"id": "town:start", "scene": "town", "spawn": GrayboxConfig.SAFE_SPAWNS["town"]},
		{"id": "arena-arrival", "scene": "arena", "spawn": GrayboxConfig.SAFE_SPAWNS["arena"]},
		{"id": "arena:entry", "scene": "arena", "spawn": GrayboxConfig.SAFE_SPAWNS["arena"]},
		{
			"id": "arena-checkpoint",
			"scene": "arena",
			"spawn": GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
		},
		{
			"id": "campaign-complete",
			"scene": "complete",
			"spawn": GrayboxConfig.SAFE_SPAWNS["complete"],
		},
	]
	var failures: Array[String] = []
	for anchor in anchors:
		var legacy := RunState.new_run_save(1, "Legacy")
		legacy["schema_version"] = SaveSchema.SCHEMA_VERSION - 1
		legacy.erase("world_layout_version")
		legacy["scene_id"] = "town"
		legacy["saved_scene"] = "town"
		legacy["spawn_position"] = [11.0, 13.0]
		legacy["durable"]["checkpoint_id"] = str(anchor.id)
		legacy["durable"]["checkpoint_scene"] = "town"
		legacy["durable"]["checkpoint_position"] = [19.0, 23.0]
		legacy["durable"]["campaign_completed"] = str(anchor.id) == "campaign-complete"
		_write_json(paths["1"], legacy)
		var recovered := SaveService.recover_slot(1)
		var inspected := SaveService.inspect_slot(1)
		var migrated := _read_json(paths["1"])
		if (
			not recovered.ok
			or not inspected.ok
			or int(migrated.get("schema_version", -1)) != SaveSchema.SCHEMA_VERSION
			or int(migrated.get("world_layout_version", -1)) != SaveSchema.WORLD_LAYOUT_VERSION
			or inspected.scene_id != str(anchor.scene)
			or not (inspected.spawn_position as Vector2).is_equal_approx(anchor.spawn)
			or (
				str(anchor.id) == "campaign-complete"
				and not bool(inspected.get("durable", {}).get("arena_arrived", false))
			)
		):
			failures.append("legacy anchor %s did not migrate safely" % str(anchor.id))
	var healthy_after := FileAccess.get_file_as_string(paths["2"])
	_remove_paths(paths)
	SaveService.restore_default_paths()
	if healthy_before != healthy_after:
		failures.append("legacy migration changed the healthy neighboring slot")
	return _result(failures)


func test_failed_migration_preserves_every_slot_artifact_byte() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("failed_migration_test")
	_remove_paths(paths)
	DirAccess.make_dir_recursive_absolute(paths["directory"])
	var source := '{"schema_version":999,"slot_id":1,"display_name":"Future"}'
	var staged := '{"schema_version":2,"slot_id":1,"display_name":"Staged"}'
	var backup := '{"schema_version":2,"slot_id":1,"display_name":"Backup"}'
	_write_text(paths["1"], source)
	_write_text(paths["temporary_1"], staged)
	_write_text(paths["previous_1"], backup)
	var before := _artifact_snapshot(paths, 1)
	var result := SaveService.recover_slot(1)
	var after := _artifact_snapshot(paths, 1)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not result.ok and before == after,
		"failed migration must preserve source, temporary, and previous artifacts exactly",
	)


func test_mixed_slot_recovery_preserves_failed_and_unrelated_slots() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("mixed_migration_test")
	_remove_paths(paths)
	DirAccess.make_dir_recursive_absolute(paths["directory"])
	SaveService.create_slot(1, "Current", RunState.new_run_save(1, "Current"))
	var current_before := FileAccess.get_file_as_string(paths["1"])
	var legacy := RunState.new_run_save(2, "Legacy")
	legacy["schema_version"] = SaveSchema.SCHEMA_VERSION - 1
	legacy.erase("world_layout_version")
	legacy["spawn_position"] = [7.0, 9.0]
	_write_json(paths["2"], legacy)
	_write_text(paths["3"], "{broken")
	var broken_before := FileAccess.get_file_as_string(paths["3"])
	var results := SaveService.recover_all_slots()
	var entries := SaveService.list_slots()
	var current_after := FileAccess.get_file_as_string(paths["1"])
	var broken_after := FileAccess.get_file_as_string(paths["3"])
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not results.ok
		and entries[0].status == "valid"
		and entries[1].status == "valid"
		and entries[2].status == "unavailable"
		and current_before == current_after
		and broken_before == broken_after,
		"mixed recovery must migrate one slot without touching healthy or corrupt neighbors",
	)


func test_partial_commit_failure_restores_previous_slot_and_preserves_neighbors() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("partial_write_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Write Test", RunState.new_run_save(1, "Write Test"))
	SaveService.create_slot(2, "Neighbor", RunState.new_run_save(2, "Neighbor"))
	SaveService.select_slot(1)
	RunState.set_safe_boundary(
		"arena",
		"arena-checkpoint",
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
	)
	var primary_before := FileAccess.get_file_as_string(paths["1"])
	var neighbor_before := FileAccess.get_file_as_string(paths["2"])
	if not SaveService.has_method("fail_next_atomic_write_for_tests"):
		_remove_paths(paths)
		SaveService.restore_default_paths()
		return _expect(false, "save service needs deterministic atomic-failure coverage")
	var failures: Array[String] = []
	for stage in ["open_temp", "after_stage", "after_backup", "before_final_rename"]:
		SaveService.fail_next_atomic_write_for_tests(stage)
		var attempted := SaveService.write_safe(RunState.registered_safe_save())
		if (
			attempted.ok
			or FileAccess.get_file_as_string(paths["1"]) != primary_before
			or FileAccess.get_file_as_string(paths["2"]) != neighbor_before
			or FileAccess.file_exists(paths["temporary_1"])
		):
			failures.append("atomic failure at %s did not restore the slot" % stage)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _result(failures)


func test_failed_legacy_migration_write_restores_all_original_artifacts() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("legacy_write_failure_test")
	_remove_paths(paths)
	DirAccess.make_dir_recursive_absolute(paths["directory"])
	var legacy := RunState.new_run_save(1, "Legacy")
	legacy["schema_version"] = SaveSchema.SCHEMA_VERSION - 1
	legacy.erase("world_layout_version")
	legacy["spawn_position"] = [4.0, 5.0]
	_write_json(paths["1"], legacy)
	_write_text(paths["temporary_1"], '{"slot_id":1,"artifact":"temporary"}')
	_write_text(paths["previous_1"], '{"slot_id":1,"artifact":"previous"}')
	var before := _artifact_snapshot(paths, 1)
	SaveService.fail_next_atomic_write_for_tests("after_backup")
	var migrated := SaveService.recover_slot(1)
	var after := _artifact_snapshot(paths, 1)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not migrated.ok and before == after,
		"a failed legacy conversion must restore committed, temporary, and previous bytes",
	)


func test_failed_normal_write_restores_stale_recovery_artifacts() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("normal_write_artifacts_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Artifacts", RunState.new_run_save(1, "Artifacts"))
	SaveService.select_slot(1)
	_write_text(paths["temporary_1"], '{"temporary":"keep"}')
	_write_text(paths["previous_1"], '{"previous":"keep"}')
	var before := _artifact_snapshot(paths, 1)
	RunState.set_safe_boundary(
		"town",
		"town-arrival",
		GrayboxConfig.SAFE_SPAWNS["town"],
	)
	SaveService.fail_next_atomic_write_for_tests("after_backup")
	var result := SaveService.write_safe(RunState.registered_safe_save())
	var after := _artifact_snapshot(paths, 1)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not result.ok and before == after,
		"a failed normal write must preserve pre-existing recovery artifacts byte-for-byte",
	)


func test_current_records_require_explicit_versions() -> Dictionary:
	var data := RunState.new_run_save(1, "Versions")
	var without_layout := data.duplicate(true)
	without_layout.erase("world_layout_version")
	var unsupported_layout := data.duplicate(true)
	unsupported_layout["world_layout_version"] = SaveSchema.WORLD_LAYOUT_VERSION + 1
	return _expect(
		SaveSchema.validate_save(data).ok
		and not SaveSchema.validate_save(without_layout).ok
		and not SaveSchema.validate_save(unsupported_layout).ok,
		"current records must carry exact schema and world-layout versions",
	)


func test_current_records_require_one_registered_checkpoint_tuple() -> Dictionary:
	var unknown := RunState.new_run_save(1, "Unknown Checkpoint")
	unknown["durable"]["checkpoint_id"] = "unregistered"
	var inconsistent := RunState.new_run_save(1, "Inconsistent Checkpoint")
	inconsistent["scene_id"] = "arena"
	inconsistent["saved_scene"] = "arena"
	inconsistent["spawn_position"] = [96.0, 288.0]
	return _expect(
		not SaveSchema.validate_save(unknown).ok
		and not SaveSchema.validate_save(inconsistent).ok,
		"current saves must bind one registered checkpoint to one scene and safe spawn",
	)


func _write_json(path: String, data: Dictionary) -> void:
	_write_text(path, JSON.stringify(data))


func _write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _read_json(path: String) -> Dictionary:
	var parser := JSON.new()
	var result: Dictionary = {}
	if parser.parse(FileAccess.get_file_as_string(path)) == OK and parser.data is Dictionary:
		result = parser.data.duplicate(true)
	return result


func _artifact_snapshot(paths: Dictionary, slot_id: int) -> Dictionary:
	return {
		"save": FileAccess.get_file_as_string(str(paths[str(slot_id)])),
		"temporary": FileAccess.get_file_as_string(str(paths["temporary_%d" % slot_id])),
		"previous": FileAccess.get_file_as_string(str(paths["previous_%d" % slot_id])),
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


func _result(failures: Array[String]) -> Dictionary:
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}
