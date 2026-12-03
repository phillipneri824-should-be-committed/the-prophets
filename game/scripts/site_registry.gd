@tool
class_name SiteRegistry
extends RefCounted

## The overworld site registry (story 5.2): every map site is one row of res://data/sites.json:
## id, display name, lon/lat, group, marker, scene (if enterable) and default state, plus the
## active gate the guidance arrow points at and the friendly "not yet" line for locked sites.
##
## Placement on the map lives in WorldMap (map.json, written by the generator from these rows).
## A row the generator has not placed yet still shows: WorldMap warps its lon/lat at run time.
##
## States: "active" (enterable), "locked" (shows its name and "not yet"), "visited" (active and
## entered at least once; earned in play, saved by SaveGame). No unlocking rules yet: story
## progress unlocks sites in later epics.

const DATA_PATH := "res://data/sites.json"
const ACTIVE := "active"
const LOCKED := "locked"
const VISITED := "visited"
const MARKER_FRAMES := {"town": 0, "city": 1, "port": 2}
const DEFAULT_NOT_YET := "Not yet! The road to {name} opens later."

static var _data: Dictionary = {}
static var _rows: Dictionary = {}
static var _ids: Array = []


static func data() -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			use_data(parsed)
		else:
			push_error("SiteRegistry: cannot read %s" % DATA_PATH)
	return _data


## Swap in registry data (smokes and tools). reload() goes back to the file.
static func use_data(d: Dictionary) -> void:
	_data = d
	_rows = {}
	_ids = []
	for entry in d.get("sites", []):
		var row := entry as Dictionary
		var id := str(row.get("id", ""))
		if id.is_empty() or _rows.has(id):
			push_error("SiteRegistry: missing or duplicate site id %s" % id)
			continue
		_rows[id] = row
		_ids.append(id)


static func reload() -> void:
	_data = {}
	data()


static func ids() -> Array:
	data()
	return _ids.duplicate()


static func has_site(id: String) -> bool:
	data()
	return _rows.has(id)


static func row(id: String) -> Dictionary:
	data()
	return _rows.get(id, {})


static func display_name(id: String) -> String:
	return str(row(id).get("name", id.capitalize()))


static func group(id: String) -> String:
	return str(row(id).get("group", ""))


static func marker_frame(id: String) -> int:
	return int(MARKER_FRAMES.get(str(row(id).get("marker", "town")), 0))


static func lon_lat(id: String) -> Vector2:
	var r := row(id)
	return Vector2(float(r.get("lon", 0.0)), float(r.get("lat", 0.0)))


## Scene path for an enterable site, else "".
static func scene(id: String) -> String:
	return str(row(id).get("scene", ""))


static func default_state(id: String) -> String:
	var s := str(row(id).get("state", LOCKED))
	return s if s in [ACTIVE, LOCKED] else LOCKED


## Effective state given the ids the player has visited (SaveGame keeps that set).
static func state(id: String, visited: Dictionary = {}) -> String:
	if not has_site(id) or default_state(id) == LOCKED or not is_enterable(id):
		return LOCKED
	return VISITED if visited.has(id) else ACTIVE


## Active by data and has a scene that exists: a portal is built for it.
static func is_enterable(id: String) -> bool:
	if default_state(id) != ACTIVE:
		return false
	var path := scene(id)
	return not path.is_empty() and ResourceLoader.exists(path)


static func not_yet_text(id: String) -> String:
	var line := str(row(id).get("not_yet", data().get("not_yet", DEFAULT_NOT_YET)))
	return line.format({"name": display_name(id)})


## The registry's active gate: the site the guidance arrow points at by default.
static func active_gate() -> String:
	return str(data().get("active_gate", ""))
