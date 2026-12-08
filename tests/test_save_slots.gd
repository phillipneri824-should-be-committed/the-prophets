extends RefCounted


func test_five_stable_slots_are_independent_and_named() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("five_slot_test")
	_remove_paths(paths)
	var failures: Array[String] = []
	var slots := SaveService.list_slots()
	if slots.size() != 5:
		failures.append("slot list must always contain five identities")
	for slot_id in range(1, 6):
		var created := SaveService.create_slot(
			slot_id,
			"Prophet %d" % slot_id,
			RunState.new_run_save(slot_id, "Prophet %d" % slot_id),
		)
		if not created.ok:
			failures.append("slot %d could not be created: %s" % [slot_id, created.error])
	var after_create := SaveService.list_slots()
	for slot_id in range(1, 6):
		var entry: Dictionary = after_create[slot_id - 1]
		if entry.status != "valid" or entry.display_name != "Prophet %d" % slot_id:
			failures.append("slot %d did not retain its stable identity and name" % slot_id)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _result(failures)


func test_sixth_slot_is_refused_without_overwrite() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("full_slot_test")
	_remove_paths(paths)
	for slot_id in range(1, 6):
		SaveService.create_slot(
			slot_id,
			"Slot %d" % slot_id,
			RunState.new_run_save(slot_id, "Slot %d" % slot_id),
		)
	var before := FileAccess.get_file_as_string(paths["1"])
	var refused := SaveService.create_slot(6, "Six", RunState.new_run_save(6, "Six"))
	var after := FileAccess.get_file_as_string(paths["1"])
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not refused.ok and before == after,
		"a sixth slot must be refused without changing any existing slot",
	)


func test_blank_and_overlong_names_keep_all_existing_slots_untouched() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("invalid_name_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "Existing", RunState.new_run_save(1, "Existing"))
	var before := FileAccess.get_file_as_string(paths["1"])
	var blank := SaveService.create_slot(2, "   ", RunState.new_run_save(2, "   "))
	var too_long := SaveService.create_slot(
		2,
		"abcdefghijklmnopqrstuvwxyz",
		RunState.new_run_save(2, "abcdefghijklmnopqrstuvwxyz"),
	)
	var after := FileAccess.get_file_as_string(paths["1"])
	var rejected_slot := SaveService.list_slots()[1]
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not blank.ok
		and not too_long.ok
		and before == after
		and rejected_slot.status == "empty",
		"invalid names must remain in the field without writing a slot",
	)


func test_corrupt_slot_is_preserved_and_other_slots_continue() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("corrupt_slot_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "One", RunState.new_run_save(1, "One"))
	SaveService.create_slot(2, "Two", RunState.new_run_save(2, "Two"))
	var corrupt_path: String = paths["2"]
	var file := FileAccess.open(corrupt_path, FileAccess.WRITE)
	file.store_string("{broken")
	file.close()

	var listed := SaveService.list_slots()
	var inspected := SaveService.continue_slot(2)
	var other := SaveService.continue_slot(1)
	await _wait_for_transition()
	var read_back := FileAccess.open(corrupt_path, FileAccess.READ)
	var preserved := read_back.get_as_text() == "{broken"
	read_back.close()
	var failures: Array[String] = []
	if listed[1].status != "unavailable":
		failures.append("corrupt slot was not labeled unavailable")
	if inspected.ok:
		failures.append("corrupt slot unexpectedly continued")
	if not other.ok:
		failures.append("valid neighboring slot could not continue")
	if not preserved:
		failures.append("corrupt slot was modified")
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _result(failures)


func test_atomic_recovery_and_autosave_are_slot_scoped() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("slot_recovery_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "One", RunState.new_run_save(1, "One"))
	SaveService.create_slot(2, "Two", RunState.new_run_save(2, "Two"))
	var slot_two_before := FileAccess.get_file_as_string(paths["2"])
	RunState.select_slot(1, "One")
	var staged := RunState.set_safe_boundary(
		"arena",
		"arena-checkpoint",
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
	)
	FileAccess.open(paths["temporary_1"], FileAccess.WRITE).store_string(JSON.stringify(staged))
	DirAccess.rename_absolute(paths["1"], paths["previous_1"])
	var recovered := SaveService.recover_slot(1)
	var inspected := SaveService.inspect_slot(1)
	var written := SaveService.write_safe(RunState.set_safe_boundary(
		"town",
		"town-arrival",
		GrayboxConfig.SAFE_SPAWNS["town"],
	))
	var slot_two_after := FileAccess.get_file_as_string(paths["2"])
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		recovered.ok
		and inspected.ok
		and written.ok
		and slot_two_before == slot_two_after,
		"recovery and autosave must only mutate the selected slot",
	)


func test_rename_preserves_slot_identity_and_corrupt_slot_can_be_deleted() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("rename_delete_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "One", RunState.new_run_save(1, "One"))
	SaveService.create_slot(2, "Two", RunState.new_run_save(2, "Two"))
	var renamed := SaveService.rename_slot(1, "Renamed")
	var renamed_entry := SaveService.list_slots()[0]
	var neighbor_before := FileAccess.get_file_as_string(paths["2"])
	var file := FileAccess.open(paths["2"], FileAccess.WRITE)
	file.store_string("not json")
	file.close()
	var unavailable := SaveService.list_slots()[1]
	var deleted := SaveService.delete_slot(2)
	var neighbor_after_delete := SaveService.list_slots()[1]
	var primary_preserved := SaveService.inspect_slot(1)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		renamed.ok
		and renamed_entry.status == "valid"
		and renamed_entry.slot_id == 1
		and renamed_entry.display_name == "Renamed"
		and unavailable.status == "unavailable"
		and deleted.ok
		and neighbor_after_delete.status == "empty"
		and primary_preserved.ok
		and neighbor_before != "",
		"rename and corrupt-slot deletion must preserve all other identities",
	)


func test_delete_only_removes_selected_slot_and_focuses_fallback() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("delete_slot_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "One", RunState.new_run_save(1, "One"))
	SaveService.create_slot(2, "Two", RunState.new_run_save(2, "Two"))
	var neighbor_before := FileAccess.get_file_as_string(paths["2"])
	var deleted := SaveService.delete_slot(1)
	var slots := SaveService.list_slots()
	var neighbor_preserved := (
		FileAccess.file_exists(paths["2"])
		and FileAccess.get_file_as_string(paths["2"]) == neighbor_before
	)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		deleted.ok
		and slots[0].status == "empty"
		and slots[1].status == "valid"
		and neighbor_preserved,
		"deletion must isolate the requested slot",
	)


func test_wipe_all_slots_removes_every_artifact_and_clears_selection() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("wipe_all_slots_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "One", RunState.new_run_save(1, "One"))
	SaveService.create_slot(2, "Two", RunState.new_run_save(2, "Two"))
	RunState.select_slot(1, "One")
	FileAccess.open(paths["temporary_1"], FileAccess.WRITE).store_string("{}")
	FileAccess.open(paths["previous_2"], FileAccess.WRITE).store_string("{}")
	var wiped := SaveService.wipe_all_slots()
	var slots := SaveService.list_slots()
	var artifacts_gone := (
		not FileAccess.file_exists(paths["1"])
		and not FileAccess.file_exists(paths["2"])
		and not FileAccess.file_exists(paths["temporary_1"])
		and not FileAccess.file_exists(paths["previous_2"])
	)
	var selection_cleared := RunState.selected_slot_id == 0
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		wiped.ok
		and int(wiped.removed_count) >= 4
		and artifacts_gone
		and selection_cleared
		and slots[0].status == "empty"
		and slots[1].status == "empty",
		"wipe_all_slots must remove every slot artifact and clear selection",
	)


func test_run_state_routes_safe_boundary_to_selected_slot() -> Dictionary:
	RunState.select_slot(4, "Fourth")
	var save := RunState.set_safe_boundary(
		"arena",
		"arena-arrival",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	return _expect(
		save.slot_id == 4
		and save.display_name == "Fourth"
		and save.campaign_id == SaveSchema.GRAYBOX_CAMPAIGN_ID
		and save.saved_scene == "arena",
		"run-state boundaries must carry the selected slot metadata",
	)


func test_mismatched_committed_slot_preserves_recovery_artifacts() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("slot_identity_test")
	_remove_paths(paths)
	DirAccess.make_dir_recursive_absolute(paths["directory"])
	var slot_one := RunState.new_run_save(1, "One")
	var slot_two := RunState.new_run_save(2, "Two")
	var committed := FileAccess.open(paths["1"], FileAccess.WRITE)
	committed.store_string(JSON.stringify(slot_two))
	committed.close()
	var backup := FileAccess.open(paths["previous_1"], FileAccess.WRITE)
	backup.store_string(JSON.stringify(slot_one))
	backup.close()

	var recovery := SaveService.recover_slot(1)
	var backup_preserved := FileAccess.file_exists(paths["previous_1"])
	var inspected := SaveService.inspect_slot(1)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not recovery.ok and not inspected.ok and backup_preserved,
		"slot identity mismatch must preserve recovery artifacts",
	)


func test_rejects_coerced_slot_id_and_unparseable_timestamp() -> Dictionary:
	var coerced_slot := RunState.new_run_save(1, "One")
	coerced_slot["slot_id"] = 1.9
	var invalid_timestamp := RunState.new_run_save(1, "One")
	invalid_timestamp["last_safe_boundary"] = "not-a-time"
	var impossible_date := RunState.new_run_save(1, "One")
	impossible_date["last_safe_boundary"] = "2026-02-31T12:00:00"
	return _expect(
		not SaveSchema.validate_save(coerced_slot).ok
		and not SaveSchema.validate_save(invalid_timestamp).ok
		and not SaveSchema.validate_save(impossible_date).ok,
		"metadata must preserve strict types and a parseable timestamp",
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


func _result(failures: Array[String]) -> Dictionary:
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}
