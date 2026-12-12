extends SceneTree

## Headless wipe of playtest save slots (user://graybox_saves).
## Also removes a leftover root autosave if present.
## Usage:
##   Godot --headless --path . --script res://tools/playtest/wipe_saves.gd
##
## Note: as the main --script, autoload globals are not compile-time identifiers.
## Resolve them from /root at runtime.


func _initialize() -> void:
	var save_service: Node = root.get_node("SaveService")
	save_service.call("restore_default_paths")
	var wiped: Dictionary = save_service.call("wipe_all_slots")
	var extras: Array[String] = []
	for extra in ["user://graybox_autosave.json", "user://autosave.json"]:
		if FileAccess.file_exists(extra):
			var abs_path := ProjectSettings.globalize_path(extra)
			if DirAccess.remove_absolute(abs_path) == OK:
				extras.append(extra)
			else:
				push_error("Could not remove %s" % extra)
				quit(1)
				return
	print(
		"WIPED ok=%s removed_slots=%s extras=%s"
		% [str(wiped.get("ok", false)), str(wiped.get("removed_count", 0)), ",".join(extras)]
	)
	if not bool(wiped.get("ok", false)):
		push_error(str(wiped.get("error", "wipe failed")))
		quit(1)
		return
	quit(0)
