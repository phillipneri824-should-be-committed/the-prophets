extends Node

## Named slots + quit auto-save under user:// (shared by pause UI and quit hook).

const MAX_SLOTS := 5
const AUTOSAVE_PATH := "user://autosave.json"
const SLOTS_DIR := "user://saves/"
## World units in saved positions. 2 = art pixels at the 640x360 internal resolution
## (docs/art-standards.md). Saves without the key were written in the old 1280x720
## units (twice as large) and are scaled by 0.5 on load.
const WORLD_UNITS_VERSION := 2
const LEGACY_UNITS_SCALE := 0.5

var _checkpoint_id: String = "start"
var _checkpoint_position: Vector2 = Vector2(60, 308)
## When true, next hub (or similar) entry skips writing autosave so Continue can apply first.
var _suppress_entry_autosave: bool = false
## Set by portals before town/overworld travel; consumed on scene _ready.
var _request_arrival_autosave: bool = false
var _has_pending_overworld_spawn: bool = false
var _pending_overworld_spawn: Vector2 = Vector2.ZERO
## True after first entry autosave or a successful Continue/slot load this run.
var _session_active: bool = false
## Durable Traveler's Blessing (move-speed); survives soft-fail and scene travel.
var _speed_blessing: bool = false
## Overworld sites the player has entered (story 5.2): id -> true. Saved as "visited_sites".
var _visited_sites: Dictionary = {}
## Guidance (hub epic C8): the charge (what the player is called to do) and the active gate (where
## the arrow points) are separate fields. Both empty by default: no charge yet, and the gate is the
## registry's active_gate. Story progress sets them in later epics. Saved as "guidance".
var _charge: String = ""
var _active_gate_override: String = ""
## The overworld site the player last entered (story 5.4): set by the site portal before travel and
## by Continue / slot load before the scene change, so the shared blank place can name itself and
## find its return spawn. Saved as "site_id".
var _current_site: String = ""
## Campaign progress (story 6.1): see Campaign for the shape. Empty = no story started (old saves).
## Saved as "campaign".
var _campaign: Dictionary = {}
## Set by start_new_campaign: the next scene entry writes the chapter-start autosave (and only it).
var _chapter_start_save_pending: bool = false
## Where autosave() writes. Always AUTOSAVE_PATH in play; smokes point it at an unwritable path to
## check the "Couldn't save" note.
var _autosave_write_path: String = AUTOSAVE_PATH
## Autosaves written this run (smokes check a new game writes exactly one).
var _autosave_writes: int = 0
## True while a story scene plays (story 6.3): the window-close autosave writes nothing then, so a
## half-played scene is never saved and Continue replays it from its start.
var _story_scene_active: bool = false
## The dock-to-deck boarding save is intentionally the last Continue save until story 7.2
## establishes a safe footing. Closing while this is set must not replace it with a deck save.
var _unfinished_boarding_handoff: bool = false
## A deck entering after the hand-off repeats the note there. `null` means no note is pending.
var _pending_boarding_save_note: Variant = null

## Campaign flag holding the chapter id whose clear is queued (story 6.4): set when a story scene
## ends with clear_chapter, consumed by the next overworld arrival (try_chapter_clear). A campaign
## flag, not session state, so a window-close save before the gate keeps it.
const CHAPTER_CLEAR_PENDING := "chapter_clear_pending"
## A cleared chapter sets the campaign flag "cleared_<chapter id>".
const CLEARED_PREFIX := "cleared_"
## Set in memory only after the replayable dock hand-off has been written. A Continue from the
## hand-off save therefore sees it unset and starts the dock talk again.
const BOARDING_COMMITTED := "boarding_committed"

## Shown on the title screen when Continue's save can't be used.
const CONTINUE_ERROR := "That save couldn't be loaded."
## Saves with no scene_path come from before towns existed: they were overworld saves.
const LEGACY_SCENE := "res://scenes/overworld.tscn"

signal checkpoint_changed(id: String, position: Vector2)
## Emitted when the charge or the active gate changes, so the overworld arrow can follow.
signal guidance_changed
## Emitted by the chapter-start autosave (and later the chapter-clear one): true = written. The
## SaveNote chip shows "Saved" or "Couldn't save".
signal save_noted(ok: bool)
## Emitted when Continue from the title fails, so a title screen still on screen can say so.
signal continue_failed(message: String)
## Emitted at the end of apply_payload (Continue, slot load), so a town's story trigger checks again
## whether its scene should play for the campaign just loaded (story 6.3).
signal payload_applied


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SLOTS_DIR)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave_from_scene()


func get_checkpoint_position() -> Vector2:
	return _checkpoint_position


func get_checkpoint_id() -> String:
	return _checkpoint_id


func set_checkpoint(id: String, position: Vector2) -> void:
	_checkpoint_id = id
	_checkpoint_position = position
	checkpoint_changed.emit(id, position)


func initialize_start_checkpoint(position: Vector2, id: String = "start") -> void:
	_checkpoint_id = id
	_checkpoint_position = position


func consume_entry_autosave_suppress() -> bool:
	var was := _suppress_entry_autosave
	_suppress_entry_autosave = false
	return was


func request_arrival_autosave() -> void:
	_request_arrival_autosave = true


func consume_arrival_autosave_request() -> bool:
	var was := _request_arrival_autosave
	_request_arrival_autosave = false
	return was


func set_pending_overworld_spawn(position: Vector2) -> void:
	_pending_overworld_spawn = position
	_has_pending_overworld_spawn = true


func consume_pending_overworld_spawn() -> Variant:
	if not _has_pending_overworld_spawn:
		return null
	_has_pending_overworld_spawn = false
	return _pending_overworld_spawn


## Hub/overworld _ready: honor Continue suppress; first boot if no autosave; arrival only when session active.
func try_entry_autosave(player: CharacterBody2D) -> void:
	if player == null:
		return
	_sync_speed_blessing_to_player(player)
	# A new game's first scene writes the chapter-start autosave instead of the entry one, so
	# exactly one write happens and it carries the campaign.
	if _chapter_start_save_pending:
		_chapter_start_save_pending = false
		consume_entry_autosave_suppress()
		consume_arrival_autosave_request()
		chapter_start_autosave(player)
		return
	if consume_entry_autosave_suppress():
		return
	var arrival := consume_arrival_autosave_request()
	if arrival and not _session_active:
		return
	if not arrival and has_autosave():
		return
	if not autosave(player):
		push_error("SaveGame: entry autosave failed (continuing without crash)")
		return
	_session_active = true


func is_speed_blessing() -> bool:
	return _speed_blessing


func grant_speed_blessing() -> void:
	_speed_blessing = true


func clear_speed_blessing() -> void:
	_speed_blessing = false


func _sync_speed_blessing_to_player(player: CharacterBody2D) -> void:
	if player == null:
		return
	if _speed_blessing:
		if player.has_method("apply_speed_blessing"):
			player.call("apply_speed_blessing")
	elif player.has_method("clear_speed_blessing"):
		player.call("clear_speed_blessing")


func mark_site_visited(id: String) -> void:
	if not id.is_empty():
		_visited_sites[id] = true


func is_site_visited(id: String) -> bool:
	return _visited_sites.has(id)


func visited_sites() -> Array:
	var ids := _visited_sites.keys()
	ids.sort()
	return ids


## "active" or "visited" (never locked, story 5.4): "visited" once the player has entered it.
func site_state(id: String) -> String:
	return SiteRegistry.state(id, _visited_sites)


func set_current_site(id: String) -> void:
	_current_site = id


func current_site() -> String:
	return _current_site


func charge() -> String:
	return _charge


func set_charge(text: String) -> void:
	if text == _charge:
		return
	_charge = text
	guidance_changed.emit()


## The site the guidance arrow points at: a story override if it is enterable, else the registry's.
func active_gate_id() -> String:
	if not _active_gate_override.is_empty() and SiteRegistry.is_enterable(_active_gate_override):
		return _active_gate_override
	return SiteRegistry.active_gate()


## Point guidance at a site ("" goes back to the registry's active gate).
func set_active_gate(id: String) -> void:
	if id == _active_gate_override:
		return
	_active_gate_override = id
	guidance_changed.emit()


## Campaign progress (story 6.1); a copy, so callers change it through the setters below.
func campaign() -> Dictionary:
	return _campaign.duplicate(true)


func is_campaign_started() -> bool:
	return Campaign.is_started(_campaign)


## "Jonah · The call", or "" when no story is started.
func campaign_label() -> String:
	return Campaign.label(_campaign)


func set_campaign_chapter(chapter_id: String) -> void:
	if not is_campaign_started():
		return
	if Campaign.chapter_name(str(_campaign.get("prophet", "")), chapter_id).is_empty():
		push_error("SaveGame: unknown chapter '%s' for %s" % [chapter_id, _campaign.get("prophet")])
		return
	_campaign["chapter"] = chapter_id


func set_campaign_flag(key: String, value: Variant = true) -> void:
	if is_campaign_started():
		(_campaign["flags"] as Dictionary)[key] = value


func campaign_flag(key: String, default: Variant = null) -> Variant:
	return (_campaign.get("flags", {}) as Dictionary).get(key, default)


func clear_campaign_flag(key: String) -> void:
	if is_campaign_started():
		(_campaign["flags"] as Dictionary).erase(key)


func is_chapter_cleared(chapter_id: String) -> bool:
	return bool(campaign_flag(CLEARED_PREFIX + chapter_id, false))


## Overworld entry (story 6.4): if a chapter clear is queued, this arrival writes the chapter-clear
## autosave (and only it: the entry and arrival requests are consumed), clears the queue, marks the
## chapter cleared and tells the SaveNote chip. Returns true when it handled the entry. A Continue or
## Load arriving here (entry suppress set) is left to try_entry_autosave: the save being loaded, not
## the campaign in memory, decides.
func try_chapter_clear(player: CharacterBody2D) -> bool:
	if player == null or _suppress_entry_autosave:
		return false
	var chapter := str(campaign_flag(CHAPTER_CLEAR_PENDING, ""))
	if chapter.is_empty():
		return false
	consume_entry_autosave_suppress()
	consume_arrival_autosave_request()
	clear_campaign_flag(CHAPTER_CLEAR_PENDING)
	set_campaign_flag(CLEARED_PREFIX + chapter, true)
	_sync_speed_blessing_to_player(player)
	var ok := autosave(player)
	if ok:
		_session_active = true
	else:
		push_error("SaveGame: chapter-clear autosave failed (play continues)")
	save_noted.emit(ok)
	return true


func set_campaign_reply(key: String, reply: String) -> void:
	if is_campaign_started():
		(_campaign["replies"] as Dictionary)[key] = reply


func campaign_reply(key: String) -> String:
	return str((_campaign.get("replies", {}) as Dictionary).get(key, ""))


## New game (story 6.1): fresh session state and campaign for the prophet, then open their home
## town, whose entry writes the chapter-start autosave. Named slots are never touched; the Continue
## save is replaced by that autosave. Returns "" or an error message.
func start_new_campaign(prophet_id: String) -> String:
	if not Campaign.has_prophet(prophet_id):
		return "Unknown prophet."
	var home := Campaign.home_site(prophet_id)
	var scene_path := SiteRegistry.scene(home)
	if not ResourceLoader.exists(scene_path):
		push_error("SaveGame: missing home scene %s" % scene_path)
		return "Couldn't start a new game."
	_campaign = Campaign.new_campaign(prophet_id)
	_visited_sites = {}
	mark_site_visited(home)
	_current_site = home
	_charge = ""
	_active_gate_override = home
	_speed_blessing = false
	_checkpoint_id = home
	_session_active = false
	_suppress_entry_autosave = false
	_request_arrival_autosave = false
	_has_pending_overworld_spawn = false
	_chapter_start_save_pending = true
	guidance_changed.emit()
	get_tree().paused = false
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		_chapter_start_save_pending = false
		push_error("SaveGame: failed to open %s (%s)" % [scene_path, error_string(err)])
		return "Couldn't start a new game."
	return ""


## The chapter-start autosave (story 6.1): writes the Continue save and tells the SaveNote chip.
## A failed write is reported, never fatal.
func chapter_start_autosave(player: CharacterBody2D) -> bool:
	var ok := autosave(player)
	if ok:
		_session_active = true
	else:
		push_error("SaveGame: chapter-start autosave failed (play continues)")
	save_noted.emit(ok)
	return ok


func respawn_player(player: CharacterBody2D) -> void:
	player.global_position = _checkpoint_position
	player.velocity = Vector2.ZERO



func _resolve_scene_path(player: CharacterBody2D) -> String:
	var scene := get_tree().current_scene
	if scene != null and not scene.scene_file_path.is_empty():
		return scene.scene_file_path
	if player == null:
		return ""
	# Prefer the outermost authored level root. Skipping the Player node itself
	# avoids capturing res://scenes/player.tscn from the instanced character.
	var found := ""
	var n: Node = player.get_parent()
	while n != null:
		if not n.scene_file_path.is_empty():
			found = n.scene_file_path
		n = n.get_parent()
	return found



func capture_payload(player: CharacterBody2D, slot_name: String = "") -> Dictionary:
	if player != null and player.has_method("is_speed_blessed") and bool(player.call("is_speed_blessed")):
		_speed_blessing = true
	return {
		"player_x": player.global_position.x,
		"player_y": player.global_position.y,
		"checkpoint_id": _checkpoint_id,
		"checkpoint_x": _checkpoint_position.x,
		"checkpoint_y": _checkpoint_position.y,
		"slot_display_name": slot_name,
		"scene_path": _resolve_scene_path(player),
		"speed_blessing": _speed_blessing,
		"world_units": WORLD_UNITS_VERSION,
		"overworld_map": WorldMap.VERSION,
		"visited_sites": visited_sites(),
		"guidance": {"charge": _charge, "active_gate": _active_gate_override},
		"site_id": _current_site,
		"campaign": _campaign.duplicate(true),
	}


func apply_payload(player: CharacterBody2D, data: Dictionary) -> bool:
	if (
		not data.has("checkpoint_x")
		or not data.has("checkpoint_y")
		or not data.has("player_x")
		or not data.has("player_y")
	):
		return false
	_checkpoint_id = str(data.get("checkpoint_id", "start"))
	var units_scale := 1.0
	if int(data.get("world_units", 1)) < WORLD_UNITS_VERSION:
		units_scale = LEGACY_UNITS_SCALE
	_checkpoint_position = Vector2(float(data.checkpoint_x), float(data.checkpoint_y)) * units_scale
	player.global_position = Vector2(float(data.player_x), float(data.player_y)) * units_scale
	# The level may re-home positions its layout no longer allows (story 5.1: the new overworld).
	var level := _level_for(player)
	if level != null and level.has_method("adjust_loaded_position"):
		player.global_position = level.call("adjust_loaded_position", player.global_position, data)
		_checkpoint_position = level.call("adjust_loaded_position", _checkpoint_position, data)
	player.velocity = Vector2.ZERO
	_speed_blessing = bool(data.get("speed_blessing", false))
	_sync_speed_blessing_to_player(player)
	# Story 5.2 keys; older saves have neither and load with defaults.
	_visited_sites = {}
	var visited: Variant = data.get("visited_sites", [])
	if visited is Array:
		for id in visited:
			_visited_sites[str(id)] = true
	var guidance: Variant = data.get("guidance", {})
	if not (guidance is Dictionary):
		guidance = {}
	_charge = str(guidance.get("charge", ""))
	_active_gate_override = str(guidance.get("active_gate", ""))
	# Story 5.4 key; older saves have none.
	_current_site = str(data.get("site_id", ""))
	# Story 6.1 key; older saves have none: no story started.
	_campaign = Campaign.from_save(data.get("campaign", {}))
	_unfinished_boarding_handoff = false
	guidance_changed.emit()
	payload_applied.emit()
	return true


func _level_for(player: CharacterBody2D) -> Node:
	var n: Node = player.get_parent()
	while n != null:
		if n.has_method("adjust_loaded_position"):
			return n
		n = n.get_parent()
	return null


func _write_json(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("SaveGame: failed to write %s (err %s)" % [path, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(JSON.stringify(data))
	return true


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	# JSON.parse() (not parse_string) so a broken save is just "unreadable", not an engine error.
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data


func slot_path(index: int) -> String:
	return SLOTS_DIR + "slot_%d.json" % index


func save_to_slot(index: int, slot_name: String, player: CharacterBody2D) -> bool:
	if index < 0 or index >= MAX_SLOTS:
		push_error("SaveGame: slot index %d out of range (max %d)" % [index, MAX_SLOTS])
		return false
	var data := capture_payload(player, slot_name)
	return _write_json(slot_path(index), data)


func load_from_slot(index: int, player: CharacterBody2D) -> String:
	if index < 0 or index >= MAX_SLOTS:
		return "Invalid slot."
	var data := _read_json(slot_path(index))
	if data.is_empty():
		return "Slot %d is empty." % (index + 1)
	var scene_err := await _ensure_scene_for_payload(data, player)
	if scene_err != "":
		return scene_err
	var target := _player_after_scene_ensure(player)
	if target == null:
		return "No player found."
	if not apply_payload(target, data):
		return "Slot %d save data is invalid." % (index + 1)
	_session_active = true
	return ""


func slot_exists(index: int) -> bool:
	if index < 0 or index >= MAX_SLOTS:
		return false
	return FileAccess.file_exists(slot_path(index))


func slot_display_name(index: int) -> String:
	var data := _read_json(slot_path(index))
	if data.is_empty():
		return ""
	return str(data.get("slot_display_name", ""))


## "Jonah · The call" for a slot whose save has a started campaign, else "".
func slot_campaign_label(index: int) -> String:
	if index < 0 or index >= MAX_SLOTS:
		return ""
	return _campaign_label_of(_read_json(slot_path(index)))


func _campaign_label_of(data: Dictionary) -> String:
	return Campaign.label(Campaign.from_save(data.get("campaign", {})))


func _player_from_tree() -> CharacterBody2D:
	var root := get_tree().current_scene
	if root == null:
		return null
	return root.get_node_or_null("Player") as CharacterBody2D


## `fallback` is untyped on purpose: after a scene change it is the old scene's freed player, and a
## freed object cannot be passed as a typed argument.
func _player_after_scene_ensure(fallback) -> CharacterBody2D:
	var from_tree := _player_from_tree()
	if from_tree != null:
		return from_tree
	if is_instance_valid(fallback):
		return fallback as CharacterBody2D
	return null


func _payload_scene_already_active(data: Dictionary, player: CharacterBody2D) -> bool:
	var scene_path := str(data.get("scene_path", ""))
	if scene_path.is_empty():
		# Older saves: apply in the current scene only.
		return true
	# The shared blank place (story 5.4) is a different place per site: reload it if the save is
	# for another site, so it names itself and its exit from the saved site.
	if scene_path == SiteRegistry.BLANK_SCENE and str(data.get("site_id", "")) != _current_site:
		return false
	var current := get_tree().current_scene
	if current != null and current.scene_file_path == scene_path:
		return true
	if player == null:
		return false
	var n: Node = player
	while n != null:
		if n.scene_file_path == scene_path:
			return true
		n = n.get_parent()
	return false


func _ensure_scene_for_payload(data: Dictionary, player: CharacterBody2D) -> String:
	if _payload_scene_already_active(data, player):
		return ""
	var scene_path := str(data.get("scene_path", ""))
	if not ResourceLoader.exists(scene_path):
		push_error("SaveGame: missing saved scene %s" % scene_path)
		return "Saved scene is missing."
	_suppress_entry_autosave = true
	# The blank place's _ready runs before apply_payload, so it needs its site id now.
	var previous_site := _current_site
	_current_site = str(data.get("site_id", ""))
	# PauseMenu may be freed with the old scene; clear pause so the new scene can run.
	get_tree().paused = false
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		_suppress_entry_autosave = false
		_current_site = previous_site
		push_error("SaveGame: failed to load scene %s (%s)" % [scene_path, error_string(err)])
		return "Failed to load saved scene."
	await get_tree().process_frame
	await get_tree().process_frame
	return ""



## Story scenes (6.3) mark themselves active while they play.
func set_story_scene_active(active: bool) -> void:
	_story_scene_active = active


func is_story_scene_active() -> bool:
	return _story_scene_active


func set_unfinished_boarding_handoff(active: bool) -> void:
	_unfinished_boarding_handoff = active


func is_unfinished_boarding_handoff() -> bool:
	return _unfinished_boarding_handoff


## The Joppa note has to survive the immediate scene change so the deck can show it.
func report_boarding_save(ok: bool) -> void:
	_pending_boarding_save_note = ok
	save_noted.emit(ok)


func consume_boarding_save_note() -> Variant:
	var result: Variant = _pending_boarding_save_note
	_pending_boarding_save_note = null
	return result


## The window-close autosave. Writes nothing while a story scene plays (story 6.3).
func autosave_from_scene() -> bool:
	if _story_scene_active or _unfinished_boarding_handoff:
		return false
	var player := _player_from_tree()
	if player == null:
		return false
	return autosave(player)


func autosave(player: CharacterBody2D) -> bool:
	var data := capture_payload(player, "autosave")
	var ok := _write_json(_autosave_write_path, data)
	if ok:
		_autosave_writes += 1
	return ok


func autosave_write_count() -> int:
	return _autosave_writes


## Smokes only: make autosave() write elsewhere ("" restores AUTOSAVE_PATH).
func set_autosave_write_path_for_test(path: String) -> void:
	_autosave_write_path = path if not path.is_empty() else AUTOSAVE_PATH


func continue_from_autosave(player: CharacterBody2D) -> String:
	var data := _read_json(AUTOSAVE_PATH)
	if data.is_empty():
		return "No auto-save found. Play first or save to a slot."
	var scene_err := await _ensure_scene_for_payload(data, player)
	if scene_err != "":
		return scene_err
	var target := _player_after_scene_ensure(player)
	if target == null:
		return "No player found."
	if not apply_payload(target, data):
		return "Auto-save data is invalid."
	_session_active = true
	return ""


func has_autosave() -> bool:
	return FileAccess.file_exists(AUTOSAVE_PATH)


## The Continue line under "Continue" on the title ("Jonah · The call"); "" for an old or unreadable
## save.
func autosave_label() -> String:
	return _campaign_label_of(_read_json(AUTOSAVE_PATH))


## Title screen (story 6.1): can Continue use the autosave? "" if so, else CONTINUE_ERROR. Reads
## only; nothing changes.
func check_autosave() -> String:
	var data := _read_json(AUTOSAVE_PATH)
	if not _payload_has_position(data):
		return CONTINUE_ERROR
	var scene_path := str(data.get("scene_path", ""))
	if scene_path.is_empty():
		scene_path = LEGACY_SCENE
	if not ResourceLoader.exists(scene_path):
		return CONTINUE_ERROR
	return ""


func _payload_has_position(data: Dictionary) -> bool:
	for key in ["player_x", "player_y", "checkpoint_x", "checkpoint_y"]:
		var t := typeof(data.get(key))
		if t != TYPE_INT and t != TYPE_FLOAT:
			return false
	return true


## Continue from the title screen (story 6.1), where no player exists yet: open the save's scene,
## then apply the save to that scene's player. Returns "" or CONTINUE_ERROR (nothing changes when
## the save can't be used).
func continue_from_title() -> String:
	var err := await _continue_from_title()
	if err != "":
		continue_failed.emit(err)
	return err


func _continue_from_title() -> String:
	var err := check_autosave()
	if err != "":
		return err
	var data := _read_json(AUTOSAVE_PATH)
	if str(data.get("scene_path", "")).is_empty():
		data["scene_path"] = LEGACY_SCENE
	_chapter_start_save_pending = false
	var scene_err := await _ensure_scene_for_payload(data, null)
	if scene_err != "":
		return CONTINUE_ERROR
	var target := _player_from_tree()
	if target == null:
		push_error("SaveGame: Continue opened %s but found no Player" % data.get("scene_path"))
		return CONTINUE_ERROR
	if not apply_payload(target, data):
		return CONTINUE_ERROR
	_session_active = true
	return ""
