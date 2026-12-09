@tool
extends EditorScript

## Editor-side wipe of every save slot and its recovery artifacts.
## Open this file in the Script Editor and run File > Run (Ctrl+Shift+X).
## Autoloads (SaveService, RunState) are not running inside the editor, so this
## deletes the same files SaveService.wipe_all_slots() would, directly.
## Close any running game first, or Windows may refuse to delete open files.

const STORAGE_DIRECTORY := "user://graybox_saves"


func _run() -> void:
	var removed: Array[String] = []
	var failures: Array[String] = []
	for slot_id in range(1, SaveSchema.SLOT_COUNT + 1):
		for path in _paths_for_slot(slot_id):
			if not FileAccess.file_exists(path):
				continue
			var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if error != OK:
				failures.append(path)
			else:
				removed.append(path)

	print("Wiped graybox saves under %s" % ProjectSettings.globalize_path(STORAGE_DIRECTORY))
	print("Removed %d file(s)." % removed.size())
	for path in removed:
		print("  - %s" % path)
	if not failures.is_empty():
		printerr("Could not delete: %s" % "; ".join(failures))
	elif removed.is_empty():
		print("No save artifacts were present.")


func _paths_for_slot(slot_id: int) -> Array[String]:
	var base := "%s/slot_%d" % [STORAGE_DIRECTORY, slot_id]
	return [base + ".json", base + ".tmp", base + ".previous"]
