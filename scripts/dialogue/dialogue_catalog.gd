class_name DialogueCatalog
extends RefCounted

const CATALOG_PATHS := [
	"res://scripts/data/dialogue/gath_hepher.json",
	"res://scripts/data/dialogue/ship_storm.json",
]

static var _entries: Dictionary = {}
static var _loaded := false


static func reload() -> void:
	_entries.clear()
	_loaded = false
	_ensure_loaded()


static func has_id(dialogue_id: String) -> bool:
	_ensure_loaded()
	return _entries.has(dialogue_id)


static func get_entry(dialogue_id: String) -> Dictionary:
	_ensure_loaded()
	if not _entries.has(dialogue_id):
		var message := "Unknown dialogue ID: %s" % dialogue_id
		# Development builds must fail explicitly; never silently invent lines.
		push_error(message)
		return {}
	return (_entries[dialogue_id] as Dictionary).duplicate(true)


static func require_entry(dialogue_id: String) -> Dictionary:
	var entry := get_entry(dialogue_id)
	if entry.is_empty():
		push_error("Dialogue catalog missing required ID: %s" % dialogue_id)
	return entry


static func all_ids() -> Array[String]:
	_ensure_loaded()
	var ids: Array[String] = []
	for key in _entries.keys():
		ids.append(str(key))
	ids.sort()
	return ids


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	for path in CATALOG_PATHS:
		_load_catalog_file(path)


static func _load_catalog_file(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open dialogue catalog: %s" % path)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Dialogue catalog is not an object: %s" % path)
		return
	var catalog: Dictionary = parsed
	for dialogue_id in catalog.keys():
		var entry: Variant = catalog[dialogue_id]
		if not entry is Dictionary:
			push_error("Dialogue entry is invalid: %s" % dialogue_id)
			continue
		var data: Dictionary = (entry as Dictionary).duplicate(true)
		data["id"] = str(dialogue_id)
		_entries[str(dialogue_id)] = data
