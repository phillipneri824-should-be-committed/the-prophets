extends Node

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")

signal error_reported(message: String)
signal save_written(path: String)
signal slots_changed
signal exit_blocked(message: String, action: String)

const DEFAULT_STORAGE_DIRECTORY := "user://graybox_saves"

var _storage_directory := DEFAULT_STORAGE_DIRECTORY
var _next_atomic_failure_stage := ""
var _safe_action_running := false


func _ready() -> void:
	recover_all_slots()


func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_CLOSE_REQUEST:
		return
	var current := get_tree().current_scene
	if (
		current != null
		and current.get_scene_file_path() == "res://scenes/graybox/title.tscn"
	):
		get_tree().quit()
		return
	var result := request_safe_action("close")
	if bool(result.get("continue_exit", false)):
		get_tree().quit()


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
	var recovery := recover_slot(slot_id)
	if not recovery.ok:
		return recovery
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


func set_site(site_id: String) -> Dictionary:
	return _commit_durable_mutation(RunState.set_site(site_id))


func set_narrative_charge(charge_id: String) -> Dictionary:
	return _commit_durable_mutation(RunState.set_narrative_charge(charge_id))


func set_active_gate(gate: Dictionary) -> Dictionary:
	return _commit_durable_mutation(RunState.set_active_gate(gate))


func set_chapter(chapter_id: String) -> Dictionary:
	return _commit_durable_mutation(RunState.set_chapter(chapter_id))


func write_safe(data: Dictionary) -> Dictionary:
	var slot_id := _resolve_slot_id(int(data.get("slot_id", 0)))
	if slot_id == 0:
		return _report("Autosave refused because no named slot is selected.")
	if RunState.selected_slot_id != slot_id:
		return _report("Autosave refused because the save belongs to another slot.")
	if RunState.has_unsafe_state():
		return _blocked_safe_action(
			RunState.unsafe_reason(),
			"Autosave was cancelled because the game is in %s." % RunState.unsafe_reason(),
		)
	if not RunState.is_registered_safe_save(data):
		return _blocked_safe_action(
			"partial-state",
			"Autosave was cancelled. Finish the current action at a Safe Resume Point first.",
		)
	return _write_atomic(slot_id, data, false)


func commit_safe_boundary(candidate: Variant) -> Dictionary:
	var validation := RunState.validate_safe_boundary_candidate(candidate)
	if not validation.ok:
		return _report(str(validation.error))
	var data: Dictionary = candidate
	var save: Dictionary = data["save"]
	var slot_id := _resolve_slot_id(int(save.get("slot_id", 0)))
	if slot_id == 0:
		return _report("Autosave refused because no named slot is selected.")
	if RunState.selected_slot_id != slot_id:
		return _report("Autosave refused because the save belongs to another slot.")
	if not RunState.has_only_unsafe_states(["transition", "transient-only"]):
		return _blocked_safe_action(
			RunState.unsafe_reason(),
			"Autosave was cancelled because the game is in %s." % RunState.unsafe_reason(),
		)
	var written := _write_atomic(slot_id, save, false, false)
	if not written.ok:
		return written
	var published := RunState.publish_safe_boundary(candidate)
	if published.is_empty():
		return _report(
			"Slot save committed, but its Safe Resume Point could not be published."
		)
	save_written.emit(slot_path(slot_id))
	return {"ok": true, "error": "", "wrote": true, "save": published}


func request_safe_action(action: String) -> Dictionary:
	if _safe_action_running:
		return _blocked_safe_action(
			"busy",
			"Please wait for the current save request to finish, then try again.",
		)
	_safe_action_running = true
	var result := {"ok": false, "error": "", "wrote": false, "continue_exit": false}
	if action == "map":
		if RunState.has_unsafe_state():
			result["prompt"] = _unsafe_action_prompt(action, RunState.unsafe_reason())
			result["error"] = str(result["prompt"])
			_safe_action_running = false
			exit_blocked.emit(str(result["prompt"]), action)
			return result
		result = {
			"ok": true,
			"error": "",
			"prompt": "",
			"wrote": false,
			"continue_exit": false,
		}
		_safe_action_running = false
		return result
	if not action in ["save", "return_to_title", "close", "quit"]:
		result = _blocked_safe_action(
			"action",
			"This action is unavailable. Return to play and try again.",
		)
		_safe_action_running = false
		return result
	# These actions write the registered Safe Resume Point, not live combat/puzzle
	# divergence. transient-only must not freeze return-to-title / safe exit.
	if RunState.has_unsafe_state() and not RunState.has_only_unsafe_states(["transient-only"]):
		result["prompt"] = _unsafe_action_prompt(action, RunState.unsafe_reason())
		result["error"] = str(result["prompt"])
		_safe_action_running = false
		exit_blocked.emit(str(result["prompt"]), action)
		return result
	if not RunState.has_registered_safe_boundary():
		result = _blocked_safe_action(
			"boundary",
			"No Safe Resume Point is available yet. Return to play without closing.",
		)
		_safe_action_running = false
		return result
	if RunState.has_only_unsafe_states(["transient-only"]):
		RunState.leave_unsafe_state("transient-only")
	var written := write_safe(RunState.registered_safe_save())
	_safe_action_running = false
	if not written.ok:
		return {
			"ok": false,
			"error": str(written.error),
			"prompt": "%s Exit was blocked so the previous save stays safe." % str(
				written.error
			),
			"wrote": false,
			"continue_exit": false,
		}
	return {
		"ok": true,
		"error": "",
		"prompt": "",
		"wrote": true,
		"continue_exit": action != "save",
	}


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


func wipe_all_slots() -> Dictionary:
	var removed: Array[String] = []
	var failures: Array[String] = []
	for slot_id in range(1, SaveSchema.SLOT_COUNT + 1):
		for path in _paths_for_slot(slot_id):
			if not FileAccess.file_exists(path):
				continue
			var absolute_path := ProjectSettings.globalize_path(path)
			var error := DirAccess.remove_absolute(absolute_path)
			if error != OK:
				failures.append(path)
			else:
				removed.append(path)
	RunState.clear_selected_slot()
	slots_changed.emit()
	return {
		"ok": failures.is_empty(),
		"error": (
			""
			if failures.is_empty()
			else "Could not delete: %s" % "; ".join(failures)
		),
		"removed": removed,
		"removed_count": removed.size(),
	}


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
		if bool(committed.get("migrated", false)):
			var migration := _commit_atomic(
				slot_id,
				committed.data.duplicate(true),
				false,
			)
			if not migration.ok:
				return migration
		else:
			_remove_if_present(temp_path)
			_remove_if_present(prior_path)
		return {"ok": true, "error": ""}
	if FileAccess.file_exists(prior_path):
		var previous := _load_path(prior_path)
		if not previous.ok or not previous.has("slot_id") or int(previous.slot_id) != slot_id:
			return _report("Slot %d recovery backup is unreadable and was preserved." % slot_id)
		var restore := _commit_atomic(
			slot_id,
			previous.data.duplicate(true),
			true,
		)
		if not restore.ok:
			return restore
		return {"ok": true, "error": ""}
	if FileAccess.file_exists(temp_path):
		var staged := _load_path(temp_path)
		if not staged.ok or int(staged.slot_id) != slot_id:
			return _report("Slot %d interrupted autosave is unreadable and was preserved." % slot_id)
		var commit := _commit_atomic(slot_id, staged.data.duplicate(true), true)
		if not commit.ok:
			return commit
	return {"ok": true, "error": ""}


func fail_next_atomic_write_for_tests(stage: String) -> void:
	_next_atomic_failure_stage = stage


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


func _write_atomic(
	slot_id: int,
	data: Dictionary,
	creating: bool,
	announce: bool = true,
) -> Dictionary:
	var save_path := slot_path(slot_id)
	if FileAccess.file_exists(save_path):
		var committed := _load_path(save_path)
		if not committed.ok:
			return _report(committed.error)
		if int(committed.slot_id) != slot_id:
			return _report(
				"Existing slot identity was preserved; this write did not target a mismatched slot."
			)
	else:
		var recovery := recover_slot(slot_id)
		if not recovery.ok:
			return recovery
	return _commit_atomic(slot_id, data, creating, announce)


func _commit_atomic(
	slot_id: int,
	data: Dictionary,
	creating: bool,
	announce: bool = true,
) -> Dictionary:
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
	var artifact_snapshot := _snapshot_slot_artifacts(slot_id)
	_remove_if_present(temp_path)
	if _consume_atomic_failure("open_temp"):
		return _report(
			"Could not open the slot temporary file."
			if _restore_slot_artifacts(slot_id, artifact_snapshot)
			else "Slot rollback failed while opening the temporary file."
		)
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return _report(
			"Could not open the slot temporary file."
			if _restore_slot_artifacts(slot_id, artifact_snapshot)
			else "Slot rollback failed while creating the temporary file; recovery artifacts were preserved."
		)
	file.store_string(JSON.stringify(data, "  "))
	file.flush()
	file.close()
	var staged := _load_path(temp_path)
	if not staged.ok:
		return _report(
			"Slot autosave validation failed; the previous save was preserved."
			if _restore_slot_artifacts(slot_id, artifact_snapshot)
			else "Slot rollback failed after staged validation; recovery artifacts were preserved."
		)
	if _consume_atomic_failure("after_stage"):
		return _report(
			"Simulated slot staging failure; the previous save was restored."
			if _restore_slot_artifacts(slot_id, artifact_snapshot)
			else "Slot rollback failed after staging; recovery artifacts were preserved."
		)
	_remove_if_present(prior_path)

	var moved_previous := false
	if FileAccess.file_exists(save_path):
		var backup_error := DirAccess.rename_absolute(save_path, prior_path)
		if backup_error != OK:
			return _report(
				"Could not protect the previous slot save; it was preserved."
				if _restore_slot_artifacts(slot_id, artifact_snapshot)
				else "Slot rollback failed while protecting the previous save."
			)
		moved_previous = true
	if _consume_atomic_failure("after_backup"):
		return _report(
			"Simulated slot commit failure; the previous save was restored."
			if _restore_slot_artifacts(slot_id, artifact_snapshot)
			else "Slot rollback failed after backup; recovery artifacts were preserved."
		)
	if _consume_atomic_failure("before_final_rename"):
		return _report(
			"Simulated slot final-rename failure; the previous save was restored."
			if _restore_slot_artifacts(slot_id, artifact_snapshot)
			else "Slot rollback failed before the final rename."
		)
	var rename_error := DirAccess.rename_absolute(temp_path, save_path)
	if rename_error != OK:
		if moved_previous:
			var rollback_error := DirAccess.rename_absolute(prior_path, save_path)
			if rollback_error != OK:
				return _report(
					"Slot save commit failed and rollback is recoverable from its backup."
					if _restore_slot_artifacts(slot_id, artifact_snapshot)
					else "Slot save commit and rollback both failed; recovery artifacts were preserved."
				)
		return _report(
			"Slot save could not be committed; the previous save was restored."
			if _restore_slot_artifacts(slot_id, artifact_snapshot)
			else "Slot save commit failed and automatic rollback was incomplete."
		)
	_remove_if_present(prior_path)
	_remove_if_present(temp_path)
	if announce:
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
	return SaveSchema.resolve_save(parser.data)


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


func _snapshot_slot_artifacts(slot_id: int) -> Dictionary:
	var snapshot: Dictionary = {}
	for path in _paths_for_slot(slot_id):
		snapshot[path] = (
			FileAccess.get_file_as_string(path)
			if FileAccess.file_exists(path)
			else null
		)
	return snapshot


func _restore_slot_artifacts(slot_id: int, snapshot: Dictionary) -> bool:
	_ensure_directory()
	var restored := true
	for path in _paths_for_slot(slot_id):
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			restored = false
			continue
		var content: Variant = snapshot.get(path)
		if content == null:
			continue
		var file := FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			restored = false
			continue
		file.store_string(str(content))
		file.flush()
		file.close()
		if FileAccess.get_file_as_string(path) != str(content):
			restored = false
	return restored


func _blocked_safe_action(reason: String, message: String) -> Dictionary:
	_report(message)
	exit_blocked.emit(message, reason)
	return {
		"ok": false,
		"error": message,
		"prompt": message,
		"wrote": false,
		"continue_exit": false,
	}


func _unsafe_action_prompt(action: String, reason: String) -> String:
	var readable_action := action.replace("_", " ")
	return (
		"%s cannot run during %s. Nothing was saved. Go back or cancel safely."
		% [readable_action.capitalize(), reason.replace("-", " ")]
	)


func _consume_atomic_failure(stage: String) -> bool:
	if _next_atomic_failure_stage != stage:
		return false
	_next_atomic_failure_stage = ""
	return true
