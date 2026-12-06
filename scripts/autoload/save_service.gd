extends Node

signal error_reported(message: String)
signal save_written(path: String)

const DEFAULT_SAVE_PATH := "user://graybox_autosave.json"
const DEFAULT_TEMP_PATH := "user://graybox_autosave.tmp"
const DEFAULT_PREVIOUS_PATH := "user://graybox_autosave.previous"

var _save_path := DEFAULT_SAVE_PATH
var _temp_path := DEFAULT_TEMP_PATH
var _previous_path := DEFAULT_PREVIOUS_PATH


func _ready() -> void:
	recover_interrupted_write()

func has_save() -> bool:
	return FileAccess.file_exists(_save_path)


func inspect_save() -> Dictionary:
	return _load_path(_save_path)


func inspect_save_at(path: String) -> Dictionary:
	return _load_path(path)


func continue_run() -> Dictionary:
	var loaded := inspect_save()
	if not loaded.ok:
		RunState.last_error = loaded.error
		error_reported.emit(loaded.error)
		return loaded
	RunState.apply_save(loaded)
	TransitionService.request(
		str(loaded["scene_id"]),
		loaded["spawn_position"],
		false,
	)
	return loaded


func write_safe(data: Dictionary) -> Dictionary:
	var recovery := recover_interrupted_write()
	if not recovery.ok:
		return recovery
	var validation := SaveSchema.validate_save(data)
	if not validation.ok:
		return _report("Refused to save unsafe state: %s" % validation.error)
	if has_save():
		var existing := _load_path(_save_path)
		if not existing.ok:
			return _report(
				"Existing unreadable save was preserved. Fix or remove it before saving."
			)

	var text := JSON.stringify(data, "  ")
	_remove_if_present(_temp_path)
	var file := FileAccess.open(_temp_path, FileAccess.WRITE)
	if file == null:
		return _report("Could not open the autosave temporary file.")
	file.store_string(text)
	file.flush()
	file.close()

	var staged := _load_path(_temp_path)
	if not staged.ok:
		_remove_if_present(_temp_path)
		return _report("Autosave validation failed; the previous save was preserved.")

	var moved_previous := false
	if has_save():
		var backup_error := DirAccess.rename_absolute(_save_path, _previous_path)
		if backup_error != OK:
			_remove_if_present(_temp_path)
			return _report("Could not protect the previous autosave; it was preserved.")
		moved_previous = true

	var rename_error := DirAccess.rename_absolute(_temp_path, _save_path)
	if rename_error != OK:
		if moved_previous:
			var rollback_error := DirAccess.rename_absolute(_previous_path, _save_path)
			if rollback_error != OK:
				return _report(
					"Autosave commit failed and rollback is recoverable from the backup file."
				)
		_remove_if_present(_temp_path)
		return _report("Autosave could not be committed; the previous save was restored.")

	_remove_if_present(_previous_path)
	save_written.emit(_save_path)
	return {"ok": true, "error": ""}


func delete_transient_only() -> void:
	_remove_if_present(_temp_path)
	recover_interrupted_write()


func recover_interrupted_write() -> Dictionary:
	if has_save():
		_remove_if_present(_temp_path)
		_remove_if_present(_previous_path)
		return {"ok": true, "error": ""}

	if FileAccess.file_exists(_previous_path):
		var previous := _load_path(_previous_path)
		if not previous.ok:
			return _report("An interrupted autosave backup is unreadable and was preserved.")
		var restore_error := DirAccess.rename_absolute(_previous_path, _save_path)
		if restore_error != OK:
			return _report("An interrupted autosave backup could not be restored.")
		_remove_if_present(_temp_path)
		return {"ok": true, "error": ""}

	if FileAccess.file_exists(_temp_path):
		var staged := _load_path(_temp_path)
		if not staged.ok:
			return _report("An interrupted autosave is unreadable and was preserved.")
		var commit_error := DirAccess.rename_absolute(_temp_path, _save_path)
		if commit_error != OK:
			return _report("An interrupted autosave could not be committed.")
	return {"ok": true, "error": ""}


func configure_paths_for_tests(name: String) -> Dictionary:
	_save_path = "user://%s.json" % name
	_temp_path = "user://%s.tmp" % name
	_previous_path = "user://%s.previous" % name
	return path_snapshot()


func restore_default_paths() -> void:
	_save_path = DEFAULT_SAVE_PATH
	_temp_path = DEFAULT_TEMP_PATH
	_previous_path = DEFAULT_PREVIOUS_PATH


func path_snapshot() -> Dictionary:
	return {
		"save": _save_path,
		"temporary": _temp_path,
		"previous": _previous_path,
	}


func _load_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "No autosave is available yet."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "Autosave could not be read."}
	var source := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(source) != OK:
		return {"ok": false, "error": "Autosave is unreadable or malformed; it was preserved."}
	return SaveSchema.validate_save(parser.data)


func _remove_if_present(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _report(message: String) -> Dictionary:
	RunState.last_error = message
	error_reported.emit(message)
	return {"ok": false, "error": message}
