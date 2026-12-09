class_name SceneCatalog
extends RefCounted

const SCENE_PATHS := [
	"res://scripts/data/scenes/jonah_call.json",
	"res://scripts/data/scenes/gath_hepher_sheep_aid.json",
]

static var _entries: Dictionary = {}
static var _loaded := false


static func reload() -> void:
	_entries.clear()
	_loaded = false
	_ensure_loaded()


static func has_id(scene_id: String) -> bool:
	_ensure_loaded()
	return _entries.has(scene_id)


static func get_scene(scene_id: String) -> Dictionary:
	_ensure_loaded()
	if not _entries.has(scene_id):
		push_error("Unknown story scene ID: %s" % scene_id)
		return {}
	return (_entries[scene_id] as Dictionary).duplicate(true)


static func require_scene(scene_id: String) -> Dictionary:
	var entry := get_scene(scene_id)
	if entry.is_empty():
		push_error("Story scene catalog missing required ID: %s" % scene_id)
	return entry


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	for path in SCENE_PATHS:
		_load_scene_file(path)


static func _load_scene_file(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open story scene: %s" % path)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Story scene is not an object: %s" % path)
		return
	var data: Dictionary = (parsed as Dictionary).duplicate(true)
	var scene_id := str(data.get("id", ""))
	if scene_id.is_empty():
		push_error("Story scene missing id: %s" % path)
		return
	if not data.get("steps", []) is Array or (data["steps"] as Array).is_empty():
		push_error("Story scene has no steps: %s" % scene_id)
		return
	_entries[scene_id] = data
