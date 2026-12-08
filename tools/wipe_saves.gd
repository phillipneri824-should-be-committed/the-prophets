extends SceneTree

## Headless wipe of every named save slot and its recovery artifacts.
## Prefer tools/wipe_saves.ps1 on Windows; this script is the Godot-side fallback.
## Usage:
##   godot --headless --path . --script res://tools/wipe_saves.gd


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var save_service := root.get_node_or_null("SaveService")
	if save_service == null:
		printerr("SaveService autoload was unavailable; wipe aborted.")
		quit(1)
		return
	if not save_service.has_method("wipe_all_slots"):
		printerr("SaveService.wipe_all_slots is missing; wipe aborted.")
		quit(1)
		return

	var result: Dictionary = save_service.wipe_all_slots()
	var removed: Array = result.get("removed", [])
	var directory: String = ProjectSettings.globalize_path("user://graybox_saves")
	print("Wiped graybox saves under %s" % directory)
	print("Removed %d file(s)." % int(result.get("removed_count", removed.size())))
	for path in removed:
		print("  - %s" % path)
	if not bool(result.get("ok", false)):
		printerr(str(result.get("error", "Wipe failed.")))
		quit(1)
		return
	if removed.is_empty():
		print("No save artifacts were present.")
	quit(0)
