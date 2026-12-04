@tool
class_name SiteRegistry
extends RefCounted

## The overworld site registry (story 5.2): every map site is one row of res://data/sites.json:
## id, display name, lon/lat, group, marker and, for a built place, its scene; plus the active
## gate the guidance arrow points at.
##
## Placement on the map lives in WorldMap (map.json, written by the generator from these rows).
## A row the generator has not placed yet still shows: WorldMap warps its lon/lat at run time.
##
## No site is ever locked (story 5.4): every site can be entered at any time. A row with a
## `scene` opens that place (Joppa, Jerusalem); any other row opens the shared blank place
## (BLANK_SCENE), which names itself from SaveGame.current_site(). States: "active" (not entered
## yet) and "visited" (entered at least once; earned in play, saved by SaveGame).

const DATA_PATH := "res://data/sites.json"
const ACTIVE := "active"
const VISITED := "visited"
## Where a site with no scene of its own opens (story 5.4): one shared, empty, walkable place.
const BLANK_SCENE := "res://scenes/blank_site.tscn"
const MARKER_FRAMES := {"town": 0, "city": 1, "port": 2}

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


## Scene path for the site: its own scene if the row names one, else the shared blank place.
static func scene(id: String) -> String:
	var own := str(row(id).get("scene", ""))
	return own if not own.is_empty() else BLANK_SCENE


## Effective state given the ids the player has visited (SaveGame keeps that set): "visited" once
## entered, else "active". "" for an id the registry does not know. No site is ever locked.
static func state(id: String, visited: Dictionary = {}) -> String:
	if not has_site(id):
		return ""
	return VISITED if visited.has(id) else ACTIVE


## A registry site whose scene (own or the blank place) exists: a portal is built for it.
static func is_enterable(id: String) -> bool:
	return has_site(id) and ResourceLoader.exists(scene(id))


## The registry's active gate: the site the guidance arrow points at by default.
static func active_gate() -> String:
	return str(data().get("active_gate", ""))
