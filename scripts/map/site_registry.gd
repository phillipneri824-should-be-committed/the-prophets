@tool
class_name SiteRegistry
extends RefCounted

## The Near East site registry (story 2.3 whole map; ported from the prototype's story 5.2): every
## map site is one row of res://scripts/data/sites.json: id, display name, lon/lat, group, marker
## and, for a built place, its scene id.
##
## Placement on the map lives in WorldMap (map.json, written by the generator from these rows).
## A row the generator has not placed yet still shows: WorldMap warps its lon/lat at run time.
##
## No site is ever locked (story 5.4): every site can be entered. A row with a `scene` opens that
## place (gath_hepher); any other row opens the shared blank place (BLANK_SCENE_ID). States:
## "visited" once the player has entered the site (RunState.durable visited_sites), else "active".

const DATA_PATH := "res://scripts/data/sites.json"
const ACTIVE := "active"
const VISITED := "visited"
## Where a site with no place of its own opens (story 5.4): one shared, empty, walkable place.
const BLANK_SCENE_ID := "blank_site"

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


## Swap in registry data (tests and tools). reload() goes back to the file.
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
	_rows = {}
	_ids = []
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


static func marker(id: String) -> String:
	return str(row(id).get("marker", "town"))


static func lon_lat(id: String) -> Vector2:
	var r := row(id)
	return Vector2(float(r.get("lon", 0.0)), float(r.get("lat", 0.0)))


## Scene id for the site: its own place if the row names one, else the shared blank place.
static func scene_id(id: String) -> String:
	var own := str(row(id).get("scene", ""))
	return own if not own.is_empty() else BLANK_SCENE_ID


## Effective state given the ids the player has visited. "" for an unknown id.
static func state(id: String, visited: Array = []) -> String:
	if not has_site(id):
		return ""
	return VISITED if visited.has(id) else ACTIVE
