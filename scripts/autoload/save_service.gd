extends Node

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")

signal error_reported(message: String)
signal save_written(path: String)
signal slots_changed

const DEFAULT_STORAGE_DIRECTORY := "user://graybox_saves"

var _storage_directory := DEFAULT_STORAGE_DIRECTORY


func _ready() -> void:
	recover_all_slots()


func slot_path(slot_id: int) -> String:
	return "%s/slot_%d.json" % [_storage_directory, slot_id]


func temporary_path(slot_id: int) -> String:
	return "%s/slot_%d.tmp" % [_storage_directory, slot_id]


func previous_path(slot_id: int) -> String:
	return "%s/slot_%d.previous" % [_storage_directory, slot_id]


func list_slots() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for slot_id in range(1, SaveSchema.SLOT_COUNT + 1):
		entries.append(_slot_entry(slot_id))
	return entries


func first_available_slot_id() -> int:
	for entry in list_slots():
		if entry.status == "empty":
			return int(entry.slot_id)
	return 0


func has_save(slot_id: int = 0) -> bool:
	var resolved_id := _resolve_slot_id(slot_id)
	return resolved_id > 0 and inspect_slot(resolved_id).ok


func inspect_save_at(path: String) -> Dictionary:
	return _load_path(path)


func inspect_save(slot_id: int = 0) -> Dictionary:
	return inspect_slot(slot_id)


func inspect_slot(slot_id: int = 0) -> Dictionary:
	var resolved_id := _resolve_slot_id(slot_id)
	if resolved_id == 0:
		return {"ok": false, "error": "Select a save slot first."}
	var result := _load_path(slot_path(resolved_id))
	if result.ok and int(result.slot_id) != resolved_id:
		return {
			"ok": false,
			"error": "Slot record identity does not match its stable file.",
		}
	return result


func create_slot(
	slot_id: int,
	display_name: String,
	initial_save: Dictionary = {},
) -> Dictionary:
	if slot_id < 1 or slot_id > SaveSchema.SLOT_COUNT:
		return _report(
			"All five save slots are in use. Continue or delete an existing slot."
		)
	var entry := _slot_entry(slot_id)
	if entry.status != "empty":
		return _report("That save slot is occupied. Choose an empty slot.")
	var name_result := SaveSchema.validate_display_name(display_name)
	if not name_result.ok:
		return _report(name_result.error)
	var data := initial_save.duplicate(true)
	if data.is_empty():
		data = RunState.new_run_save(slot_id, name_result.name)
	if data.is_empty():
		return _report("Select an available campaign before creating a slot.")
	data["slot_id"] = slot_id
	data["display_name"] = name_result.name
	data["saved_scene"] = str(data.get("scene_id", "town"))
	data["last_safe_boundary"] = str(
		data.get(
			"last_safe_boundary",
			Time.get_datetime_string_from_system(true),
		)
	)
	var result := _write_atomic(slot_id, data, true)
	if result.ok:
		RunState.select_slot(
			slot_id,
			name_result.name,
			str(data.get("campaign_id", CampaignRegistry.DEFAULT_CAMPAIGN_ID)),
		)
		slots_changed.emit()
	return result


func rename_slot(slot_id: int, display_name: String) -> Dictionary:
	var name_result := SaveSchema.validate_display_name(display_name)
	if not name_result.ok:
		return _report(name_result.error)
	var inspected := inspect_slot(slot_id)
	if not inspected.ok:
		return _report("Only a readable occupied slot can be renamed.")
	var raw := _load_raw_save(slot_path(slot_id))
	if raw.is_empty():
		return _report("The save slot could not be updated.")
	raw["display_name"] = name_result.name
	var result := _write_atomic(slot_id, raw, false)
	if result.ok:
		if RunState.selected_slot_id == slot_id:
			RunState.select_slot(
				slot_id,
				name_result.name,
				str(raw.get("campaign_id", CampaignRegistry.DEFAULT_CAMPAIGN_ID)),
			)
		slots_changed.emit()
	return result


func select_slot(slot_id: int) -> Dictionary:
	var inspected := inspect_slot(slot_id)
	if not inspected.ok:
		return _report(inspected.error)
	if not RunState.select_slot(
		slot_id,
		str(inspected.display_name),
		str(inspected.campaign_id),
	):
		return _report(RunState.last_error)
	return inspected


func continue_run(slot_id: int = 0) -> Dictionary:
	return continue_slot(_resolve_slot_id(slot_id))


func continue_slot(slot_id: int) -> Dictionary:
	var loaded := inspect_slot(slot_id)
	if not loaded.ok:
		return _report(loaded.error)
	if not RunState.apply_save(loaded):
		return _report(RunState.last_error)
	TransitionService.request(
		str(loaded["scene_id"]),
		loaded["spawn_position"],
		false,
	)
	return loaded


func complete_campaign() -> Dictionary:
	var completion := RunState.complete_campaign()
	if not completion.ok:
		return _report(str(completion.error))
	var inspected := inspect_slot(RunState.selected_slot_id)
	if completion.changed or not inspected.ok or not bool(inspected.campaign_completed):
		var written := write_safe(completion.save)
		if not written.ok:
			RunState.rollback_campaign_completion({
				"durable": completion.previous_durable,
				"scene_id": completion.previous_scene_id,
				"spawn": completion.previous_spawn,
				"safe_resume_position": completion.previous_safe_resume_position,
				"checkpoint_transient": completion.previous_checkpoint_transient,
			})
			return written
		slots_changed.emit()
	TransitionService.request(
		str(RunState.current_scene_id),
		RunState.pending_spawn,
		false,
	)
	return completion


func acquire_item(item_id: String) -> Dictionary:
	return _commit_durable_mutation(RunState.acquire_item(item_id))


func grant_reward(reward_id: String) -> Dictionary:
	return _commit_durable_mutation(RunState.grant_reward(reward_id))


func record_story_flag(flag_id: String, value: bool = true) -> Dictionary:
	return _commit_durable_mutation(
		RunState.record_story_flag(flag_id, value)
	)


func remember_reply(reply_id: String, choice_id: String) -> Dictionary:
	return _commit_durable_mutation(
		RunState.remember_reply(reply_id, choice_id)
	)


func write_safe(data: Dictionary) -> Dictionary:
	var slot_id := _resolve_slot_id(int(data.get("slot_id", 0)))
	if slot_id == 0:
		return _report("Autosave refused because no named slot is selected.")
	if RunState.selected_slot_id != slot_id:
		return _report("Autosave refused because the save belongs to another slot.")
	return _write_atomic(slot_id, data, false)


func delete_slot(slot_id: int) -> Dictionary:
	if slot_id < 1 or slot_id > SaveSchema.SLOT_COUNT:
		return _report("That save slot identity is invalid.")
	var paths := _paths_for_slot(slot_id)
	var removed_any := false
	for path in [paths[1], paths[2], paths[0]]:
		if FileAccess.file_exists(path):
			var error := DirAccess.remove_absolute(path)
			if error != OK:
				return _report("The selected save slot could not be fully deleted.")
			removed_any = true
	if not removed_any and _slot_entry(slot_id).status == "empty":
		return _report("That save slot is already empty.")
	if RunState.selected_slot_id == slot_id:
		RunState.clear_selected_slot()
	slots_changed.emit()
	return {"ok": true, "error": ""}


func delete_transient_only() -> void:
	if RunState.selected_slot_id > 0:
		_remove_if_present(temporary_path(RunState.selected_slot_id))
		recover_slot(RunState.selected_slot_id)


func recover_all_slots() -> Dictionary:
	var errors: Array[String] = []
	for slot_id in range(1, SaveSchema.SLOT_COUNT + 1):
		var result := recover_slot(slot_id)
		if not result.ok:
			errors.append("Slot %d: %s" % [slot_id, result.error])
	return {
		"ok": errors.is_empty(),
		"error": "; ".join(errors),
	}


func recover_interrupted_write() -> Dictionary:
	if RunState.selected_slot_id == 0:
		return recover_all_slots()
	return recover_slot(RunState.selected_slot_id)


func recover_slot(slot_id: int) -> Dictionary:
	var save_path := slot_path(slot_id)
	var temp_path := temporary_path(slot_id)
	var prior_path := previous_path(slot_id)
	if FileAccess.file_exists(save_path):
		var committed := _load_path(save_path)
		if not committed.ok:
			return _report(committed.error)
		if int(committed.slot_id) != slot_id:
			return _report(
				"Slot %d contains a save for another slot identity; recovery files were preserved."
				% slot_id
			)
		_remove_if_present(temp_path)
		_remove_if_present(prior_path)
		return {"ok": true, "error": ""}
	if FileAccess.file_exists(prior_path):
		var previous := _load_path(prior_path)
		if not previous.ok or not previous.has("slot_id") or int(previous.slot_id) != slot_id:
			return _report("Slot %d recovery backup is unreadable and was preserved." % slot_id)
		var restore_error := DirAccess.rename_absolute(prior_path, save_path)
		if restore_error != OK:
			return _report("Slot %d recovery backup could not be restored." % slot_id)
		_remove_if_present(temp_path)
		return {"ok": true, "error": ""}
	if FileAccess.file_exists(temp_path):
		var staged := _load_path(temp_path)
		if not staged.ok or int(staged.slot_id) != slot_id:
			return _report("Slot %d interrupted autosave is unreadable and was preserved." % slot_id)
		var commit_error := DirAccess.rename_absolute(temp_path, save_path)
		if commit_error != OK:
			return _report("Slot %d interrupted autosave could not be committed." % slot_id)
	return {"ok": true, "error": ""}


func configure_paths_for_tests(name: String) -> Dictionary:
	_storage_directory = "user://%s" % name
	_ensure_directory()
	RunState.select_slot(1, "Test Run")
	var snapshot := path_snapshot()
	snapshot["1"] = slot_path(1)
	return snapshot


func configure_slot_paths_for_tests(name: String) -> Dictionary:
	_storage_directory = "user://%s" % name
	_ensure_directory()
	RunState.clear_selected_slot()
	var paths: Dictionary = {"directory": _storage_directory}
	for slot_id in range(1, SaveSchema.SLOT_COUNT + 1):
		paths[str(slot_id)] = slot_path(slot_id)
		paths["temporary_%d" % slot_id] = temporary_path(slot_id)
		paths["previous_%d" % slot_id] = previous_path(slot_id)
	paths["1"] = slot_path(1)
	return paths


func restore_default_paths() -> void:
	_storage_directory = DEFAULT_STORAGE_DIRECTORY
	RunState.clear_selected_slot()


func path_snapshot() -> Dictionary:
	return {
		"save": slot_path(1),
		"temporary": temporary_path(1),
		"previous": previous_path(1),
	}


func _write_atomic(slot_id: int, data: Dictionary, creating: bool) -> Dictionary:
	var recovery := recover_slot(slot_id)
	if not recovery.ok:
		return recovery
	var validation := SaveSchema.validate_save_for_slot(data, slot_id)
	if not validation.ok:
		return _report("Refused to save unsafe state: %s" % validation.error)
	var save_path := slot_path(slot_id)
	if FileAccess.file_exists(save_path):
		var existing := inspect_slot(slot_id)
		if not existing.ok:
			return _report(
				"Existing unreadable slot was preserved. Delete it explicitly before reuse."
			)
		if creating:
			return _report("That save slot is occupied. Choose an empty slot.")
	elif not creating and not FileAccess.file_exists(save_path):
		return _report("Cannot autosave before the selected named slot exists.")

	_ensure_directory()
	var temp_path := temporary_path(slot_id)
	var prior_path := previous_path(slot_id)
	_remove_if_present(temp_path)
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return _report("Could not open the slot temporary file.")
	file.store_string(JSON.stringify(data, "  "))
	file.flush()
	file.close()
	var staged := _load_path(temp_path)
	if not staged.ok:
		_remove_if_present(temp_path)
		return _report("Slot autosave validation failed; the previous save was preserved.")
	_remove_if_present(prior_path)

	var moved_previous := false
	if FileAccess.file_exists(save_path):
		var backup_error := DirAccess.rename_absolute(save_path, prior_path)
		if backup_error != OK:
			_remove_if_present(temp_path)
			return _report("Could not protect the previous slot save; it was preserved.")
		moved_previous = true
	var rename_error := DirAccess.rename_absolute(temp_path, save_path)
	if rename_error != OK:
		if moved_previous:
			var rollback_error := DirAccess.rename_absolute(prior_path, save_path)
			if rollback_error != OK:
				return _report(
					"Slot save commit failed and rollback is recoverable from its backup."
				)
		_remove_if_present(temp_path)
		return _report("Slot save could not be committed; the previous save was restored.")
	_remove_if_present(prior_path)
	save_written.emit(save_path)
	return {"ok": true, "error": ""}


func _commit_durable_mutation(mutation: Dictionary) -> Dictionary:
	if not bool(mutation.get("ok", false)):
		return _report(str(mutation.get("error", "Durable state change was refused.")))
	if not bool(mutation.get("changed", false)):
		return mutation
	var written := write_safe(mutation.save)
	if not written.ok:
		RunState.rollback_durable(mutation.previous_durable)
		return written
	return mutation


func _slot_entry(slot_id: int) -> Dictionary:
	var save_path := slot_path(slot_id)
	var artifacts_exist := (
		FileAccess.file_exists(save_path)
		or FileAccess.file_exists(temporary_path(slot_id))
		or FileAccess.file_exists(previous_path(slot_id))
	)
	if not artifacts_exist:
		return {
			"slot_id": slot_id,
			"status": "empty",
			"display_name": "Empty Slot",
			"campaign_id": "",
			"saved_scene": "",
			"last_safe_boundary": "",
			"campaign_display_name": "",
			"campaign_completed": false,
			"error": "",
		}
	var recovery := recover_slot(slot_id)
	var inspected := inspect_slot(slot_id)
	if not inspected.ok or not recovery.ok:
		var raw := _load_raw_save(save_path)
		var raw_name := str(raw.get("display_name", "Unavailable Slot"))
		var raw_campaign_id := str(raw.get("campaign_id", ""))
		var raw_durable: Dictionary = (
			raw.get("durable", {}) if raw.get("durable", {}) is Dictionary else {}
		)
		return {
			"slot_id": slot_id,
			"status": "unavailable",
			"display_name": raw_name if not raw_name.strip_edges().is_empty() else "Unavailable Slot",
			"campaign_id": raw_campaign_id,
			"saved_scene": "",
			"last_safe_boundary": "",
			"campaign_display_name": CampaignRegistry.display_name(raw_campaign_id),
			"campaign_completed": bool(raw_durable.get("campaign_completed", false)),
			"error": inspected.error if not inspected.error.is_empty() else recovery.error,
		}
	return {
		"slot_id": slot_id,
		"status": "valid",
		"display_name": inspected.display_name,
		"campaign_id": inspected.campaign_id,
		"saved_scene": inspected.saved_scene,
		"last_safe_boundary": inspected.last_safe_boundary,
		"campaign_display_name": inspected.campaign_display_name,
		"campaign_completed": inspected.campaign_completed,
		"error": "",
	}


func _paths_for_slot(slot_id: int) -> Array[String]:
	return [
		slot_path(slot_id),
		temporary_path(slot_id),
		previous_path(slot_id),
	]


func _load_raw_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var source := file.get_as_text()
	file.close()
	var parser := JSON.new()
	return parser.data.duplicate(true) if parser.parse(source) == OK and parser.data is Dictionary else {}


func _load_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "No save is available for this slot."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "Slot save could not be read."}
	var source := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(source) != OK:
		return {
			"ok": false,
			"error": "Slot save is unreadable or malformed; it was preserved.",
		}
	return SaveSchema.validate_save(parser.data)


func _resolve_slot_id(slot_id: int) -> int:
	return slot_id if slot_id > 0 else RunState.selected_slot_id


func _remove_if_present(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _report(message: String) -> Dictionary:
	RunState.last_error = message
	error_reported.emit(message)
	return {"ok": false, "error": message}


func _ensure_directory() -> void:
	DirAccess.make_dir_recursive_absolute(_storage_directory)
