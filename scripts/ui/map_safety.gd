class_name MapSafety
extends RefCounted


static func evaluate(context: Dictionary) -> Dictionary:
	if bool(context.get("transitioning", false)):
		return _reject("Map unavailable during a scene transition.")
	if bool(context.get("world_paused", false)) or bool(context.get("pause_visible", false)):
		return _reject("Map unavailable while the game is paused.")
	if bool(context.get("dialogue_active", false)):
		return _reject("Map unavailable during dialogue.")
	if bool(context.get("modal_active", false)):
		return _reject("Map unavailable while a modal menu is open.")
	if bool(context.get("interaction_active", false)):
		return _reject("Map unavailable during an active interaction.")
	var safe_scene_ids: Array = context.get("safe_scene_ids", [])
	var scene_id: String = str(context.get("scene_id", ""))
	if not bool(context.get("map_allowed", false)):
		return _reject(
			"Map unavailable during active adventure play. Return to the safe town."
		)
	if not safe_scene_ids.has(scene_id):
		return _reject(
			"Whole map is only available on the overworld. Local guidance remains active."
		)
	return {
		"ok": true,
		"allowed": true,
		"reason": "",
	}


static func _reject(reason: String) -> Dictionary:
	return {
		"ok": false,
		"allowed": false,
		"reason": reason,
	}
