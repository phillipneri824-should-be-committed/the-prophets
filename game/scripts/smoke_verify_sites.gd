extends SceneTree

## Headless smoke for the overworld site registry (stories 5.2, 5.4):
## - every site is built from res://data/sites.json (marker, label, portal); none is ever locked
## - a site with no scene of its own opens the shared blank place, named for the site, whose exit
##   returns beside that site's marker; a save there comes back to the same site
## - the gate arrow follows guidance's active gate; charge and active gate are separate fields
## - changing the registry (active gate, a new row) is all it takes to change the map
## - visited state survives autosave, a named slot and Continue; saves without it load defaults
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_sites.gd

const OVERWORLD := "res://scenes/overworld.tscn"
const SLOT := 4

## The player's own slot file is put back afterwards (the slot test borrows it).
var _slot_backup: Variant = null


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		return _fail("SaveGame autoload missing")
	var slot_path := str(save.call("slot_path", SLOT))
	if FileAccess.file_exists(slot_path):
		_slot_backup = FileAccess.get_file_as_bytes(slot_path)
	_clear_files(save)

	if not _check_registry():
		return
	if not await _check_scene_from_registry(save):
		return
	if not await _check_guidance(save):
		return
	if not await _check_blank_site(save):
		return
	if not await _check_blank_site_saves(save):
		return
	if not await _check_registry_edit(save):
		return
	if not await _check_visited_saves(save):
		return

	_clear_files(save)
	_restore_slot()
	print("smoke_verify_sites: OK (every site has a portal, blank place names itself and returns beside its site, arrow follows the gate, visited and site saves)")
	quit(0)


func _check_registry() -> bool:
	var ids := SiteRegistry.ids()
	if ids.size() < 15:
		return _fail("registry has only %d sites" % ids.size())
	for id in ids:
		var sid := str(id)
		if SiteRegistry.display_name(sid).is_empty():
			return _fail("site %s has no name" % sid)
		var row := SiteRegistry.row(sid)
		if row.has("state") or row.has("not_yet"):
			return _fail("site %s still has a state or not_yet key" % sid)
		if not SiteRegistry.is_enterable(sid):
			return _fail("site %s cannot be entered" % sid)
		var own := str(row.get("scene", ""))
		var want := own if not own.is_empty() else SiteRegistry.BLANK_SCENE
		if SiteRegistry.scene(sid) != want:
			return _fail("site %s opens %s, expected %s" % [sid, SiteRegistry.scene(sid), want])
		if SiteRegistry.state(sid) != SiteRegistry.ACTIVE:
			return _fail("site %s reads '%s', expected active" % [sid, SiteRegistry.state(sid)])
		if SiteRegistry.state(sid, {sid: true}) != SiteRegistry.VISITED:
			return _fail("an entered site %s should read as visited" % sid)
		if WorldMap.site(sid).is_empty():
			return _fail("site %s is not placed in map.json: rerun the generator" % sid)
	if SiteRegistry.data().has("not_yet"):
		return _fail("the registry should have no file-level not_yet")
	if SiteRegistry.scene("joppa") != "res://scenes/town_joppa.tscn" \
			or SiteRegistry.scene("jerusalem") != "res://scenes/town_jerusalem.tscn":
		return _fail("Joppa and Jerusalem keep their own towns")
	if SiteRegistry.scene("gath_hepher") != "res://scenes/town_gath_hepher.tscn":
		return _fail("Gath-hepher opens its own town (story 6.1)")
	for id in ["nineveh", "tyre", "babylon"]:
		if SiteRegistry.scene(id) != SiteRegistry.BLANK_SCENE:
			return _fail("%s should open the blank place" % id)
	if SiteRegistry.state("no_such_site") != "":
		return _fail("an unknown id should have no state")
	if not SiteRegistry.is_enterable(SiteRegistry.active_gate()):
		return _fail("registry active_gate '%s' is not enterable" % SiteRegistry.active_gate())
	return true


func _check_scene_from_registry(save: Node) -> bool:
	if not await _mount_overworld():
		return false
	var sites := current_scene.get_node_or_null("World/Map/Sites")
	if sites == null:
		return _fail("overworld has no World/Map/Sites")
	if sites.get_child_count() != SiteRegistry.ids().size():
		return _fail("expected %d site nodes, found %d" % [SiteRegistry.ids().size(), sites.get_child_count()])
	for id in SiteRegistry.ids():
		var sid := str(id)
		var node := sites.get_node_or_null(sid.to_pascal_case()) as Node2D
		if node == null:
			return _fail("no node for site %s" % sid)
		var label := node.get_node_or_null("Label") as Label
		if node.get_node_or_null("Marker") == null or label == null:
			return _fail("site %s needs a marker and a label" % sid)
		if label.text != SiteRegistry.display_name(sid):
			return _fail("site %s label reads '%s'" % [sid, label.text])
		var portal := node.get_node_or_null("Portal") as Area2D
		if portal == null or node.get_node_or_null("NotYet") != null:
			return _fail("site %s should have a portal and no not-yet area" % sid)
		if str(portal.get("target_scene")) != SiteRegistry.scene(sid):
			return _fail("site %s portal goes to the wrong scene" % sid)
		if str(portal.get("site_id")) != sid:
			return _fail("site %s portal does not carry its site id" % sid)
		if str(node.get_meta("site_state", "")) == "locked":
			return _fail("site %s reads as locked" % sid)
	if current_scene.get_node_or_null("World/Gates") != null:
		return _fail("hand-wired World/Gates should be gone")
	if _arrow_target() != sites.get_node("GathHepher"):
		return _fail("gate arrow should point at the registry's active gate (Gath-hepher)")
	if str(save.call("charge")) != "":
		return _fail("charge should start empty")
	return true


func _check_guidance(save: Node) -> bool:
	var sites := current_scene.get_node("World/Map/Sites")
	save.call("set_active_gate", "joppa")
	if _arrow_target() != sites.get_node("Joppa"):
		return _fail("arrow should follow a new active gate (Joppa)")
	save.call("set_charge", "smoke charge")
	if str(save.call("active_gate_id")) != "joppa" or _arrow_target() != sites.get_node("Joppa"):
		return _fail("setting the charge must not move the active gate")
	save.call("set_active_gate", "nineveh")
	if str(save.call("active_gate_id")) != "nineveh" or _arrow_target() != sites.get_node("Nineveh"):
		return _fail("Nineveh can be entered now, so it can be the active gate")
	save.call("set_active_gate", "no_such_site")
	if str(save.call("active_gate_id")) != SiteRegistry.active_gate():
		return _fail("an unknown site cannot be the active gate; guidance falls back to the registry")
	save.call("set_active_gate", "")
	save.call("set_charge", "")
	if _arrow_target() != sites.get_node("GathHepher"):
		return _fail("clearing the override should point back at the registry gate")
	return true


## Walk onto Tyre: the blank place named "Tyre"; Tyre visited; its exit goes back beside Tyre.
func _check_blank_site(save: Node) -> bool:
	_clear_files(save)
	if not await _mount_overworld():
		return false
	var site := current_scene.get_node("World/Map/Sites/Tyre") as Node2D
	var player := _player()
	# Let the portals arm, then stand on Tyre's marker.
	await create_timer(0.5).timeout
	player.global_position = site.global_position
	for _i in 10:
		await physics_frame
	await process_frame
	await process_frame
	if current_scene == null or current_scene.scene_file_path != SiteRegistry.BLANK_SCENE:
		return _fail("walking onto Tyre should open the blank place (in %s)"
			% (current_scene.scene_file_path if current_scene != null else "nothing"))
	if not bool(save.call("is_site_visited", "tyre")):
		return _fail("entering Tyre should mark it visited")
	if not await _check_blank_named("Tyre", "tyre"):
		return false
	var blank := current_scene
	for path in ["World/OverworldExit", "Player", "PauseMenu"]:
		if blank.get_node_or_null(path) == null:
			return _fail("blank place is missing %s" % path)
	for child in blank.get_node("World").get_children():
		if child.name not in ["TopWall", "BottomWall", "LeftWall", "RightWall", "SiteName",
				"OverworldLandmark", "OverworldExit"]:
			return _fail("blank place should be empty, found World/%s" % child.name)
	var auto := _read_json(str(save.get("AUTOSAVE_PATH")))
	if str(auto.get("site_id", "")) != "tyre" or str(auto.get("scene_path", "")) != SiteRegistry.BLANK_SCENE:
		return _fail("arrival autosave should record the blank place for Tyre (%s)" % auto)
	# Walkable: the player moves.
	var bp := _player()
	var start := bp.global_position
	Input.action_press("move_right")
	for _i in 20:
		await physics_frame
	Input.action_release("move_right")
	if bp.global_position.distance_to(start) < 10.0:
		return _fail("player should be able to walk in the blank place")
	# Leave by the exit: back on the map beside Tyre, with an arrival autosave.
	DirAccess.remove_absolute(str(save.get("AUTOSAVE_PATH")))
	var exit := blank.get_node("World/OverworldExit") as Area2D
	bp.global_position = exit.global_position
	for _i in 30:
		await physics_frame
	await process_frame
	await process_frame
	if current_scene == null or current_scene.scene_file_path != OVERWORLD:
		return _fail("the blank place exit should go back to the map")
	var back := _player().global_position
	var want := WorldMap.return_spawn("tyre")
	if back.distance_to(want) > 2.0:
		return _fail("should return beside Tyre (%s), got %s" % [want, back])
	if back.distance_to(WorldMap.site_position("tyre")) > 64.0:
		return _fail("return spot %s is not beside Tyre's marker" % back)
	if not FileAccess.file_exists(str(save.get("AUTOSAVE_PATH"))):
		return _fail("returning to the map should write the arrival autosave")
	return true


## Save in the blank place for Babylon, then Continue and a slot load from elsewhere.
func _check_blank_site_saves(save: Node) -> bool:
	if not await _mount_overworld():
		return false
	var portal := current_scene.get_node("World/Map/Sites/Babylon/Portal") as Area2D
	portal.call("_travel")
	await process_frame
	await process_frame
	await process_frame
	if current_scene == null or current_scene.scene_file_path != SiteRegistry.BLANK_SCENE:
		return _fail("Babylon portal should open the blank place")
	if not await _check_blank_named("Babylon", "babylon"):
		return false
	var spot := Vector2(400, 330)
	_player().global_position = spot
	if not bool(save.call("save_to_slot", SLOT, "babylon", _player())):
		return _fail("could not save a slot in the blank place")
	if not bool(save.call("autosave", _player())):
		return _fail("could not autosave in the blank place")
	# Continue from the map: back in the blank place named Babylon, at the saved spot.
	if not await _mount_overworld():
		return false
	save.call("set_current_site", "joppa")
	var err: String = await save.call("continue_from_autosave", _player())
	if err != "":
		return _fail("Continue into the blank place failed: %s" % err)
	if not await _check_blank_named("Babylon", "babylon"):
		return false
	if _player().global_position.distance_to(spot) > 1.0:
		return _fail("Continue should load the saved spot, got %s" % _player().global_position)
	# From inside the blank place for another site, a slot load for Babylon renames it.
	save.call("set_current_site", "tyre")
	if change_scene_to_file(SiteRegistry.BLANK_SCENE) != OK:
		return _fail("could not open the blank place")
	await process_frame
	await process_frame
	if not await _check_blank_named("Tyre", "tyre"):
		return false
	err = await save.call("load_from_slot", SLOT, _player())
	if err != "":
		return _fail("slot load into the blank place failed: %s" % err)
	if not await _check_blank_named("Babylon", "babylon"):
		return false
	if _player().global_position.distance_to(spot) > 1.0:
		return _fail("slot load should load the saved spot, got %s" % _player().global_position)
	# A save naming no known site: "Somewhere", and the exit goes to Joppa.
	var odd := _read_json(str(save.call("slot_path", SLOT)))
	odd["site_id"] = "atlantis"
	_write_json(str(save.get("AUTOSAVE_PATH")), odd)
	if not await _mount_overworld():
		return false
	err = await save.call("continue_from_autosave", _player())
	if err != "":
		return _fail("Continue with an unknown site failed: %s" % err)
	if current_scene.scene_file_path != SiteRegistry.BLANK_SCENE:
		return _fail("unknown-site save should still load the blank place")
	var name_label := current_scene.get_node("World/SiteName") as Label
	if name_label.text != "Somewhere":
		return _fail("unknown site should read 'Somewhere', got '%s'" % name_label.text)
	var exit := current_scene.get_node("World/OverworldExit")
	if Vector2(exit.get("pending_overworld_spawn")) != WorldMap.return_spawn("joppa"):
		return _fail("unknown site exit should return to Joppa's spawn")
	_clear_files(save)
	return true


func _check_blank_named(display: String, id: String) -> bool:
	var label := current_scene.get_node_or_null("World/SiteName") as Label
	if label == null or label.text != display:
		return _fail("blank place should show '%s' (got '%s')" % [display, label.text if label != null else "no label"])
	if str(current_scene.call("site_id")) != id:
		return _fail("blank place should be for %s" % id)
	var exit := current_scene.get_node("World/OverworldExit")
	if not bool(exit.get("use_pending_overworld_spawn")) \
			or Vector2(exit.get("pending_overworld_spawn")) != WorldMap.return_spawn(id):
		return _fail("blank place exit should return beside %s" % display)
	return true


func _check_registry_edit(save: Node) -> bool:
	var edited: Dictionary = SiteRegistry.data().duplicate(true)
	edited["active_gate"] = "joppa"
	var rows: Array = edited["sites"]
	rows.append({"id": "smoke_well", "name": "Smoke Well", "lon": 35.0, "lat": 31.9, "group": "major",
		"marker": "town"})
	SiteRegistry.use_data(edited)
	var ok := await _mount_overworld()
	if ok:
		var well := current_scene.get_node_or_null("World/Map/Sites/SmokeWell") as Node2D
		if _arrow_target() != current_scene.get_node("World/Map/Sites/Joppa"):
			ok = _fail("arrow should follow active_gate changed in the registry")
		elif well == null or well.get_node_or_null("Portal") == null:
			ok = _fail("a new registry row should appear with a portal")
		elif str(well.get_node("Portal").get("target_scene")) != SiteRegistry.BLANK_SCENE:
			ok = _fail("a new row with no scene should open the blank place")
		elif (well.get_node("Label") as Label).text != "Smoke Well":
			ok = _fail("new site label should come from the registry")
		elif not WorldMap.is_clear(WorldMap.site_cell("smoke_well")):
			ok = _fail("an unplaced row should snap to open ground")
		elif not WorldMap.is_standable(WorldMap.return_spawn("smoke_well")):
			ok = _fail("an unplaced row should get a standable return spawn")
	SiteRegistry.reload()
	return ok


func _check_visited_saves(save: Node) -> bool:
	_clear_files(save)
	if not await _mount_overworld():
		return false
	if bool(save.call("is_site_visited", "joppa")):
		return _fail("Joppa should not start visited")
	var portal := current_scene.get_node("World/Map/Sites/Joppa/Portal") as Area2D
	var player := _player()
	player.global_position = portal.global_position
	portal.call("_travel")
	await process_frame
	await process_frame
	await process_frame
	if current_scene == null or current_scene.scene_file_path != SiteRegistry.scene("joppa"):
		return _fail("Joppa portal should enter Joppa")
	if not bool(save.call("is_site_visited", "joppa")):
		return _fail("entering Joppa should mark it visited")
	var auto := _read_json(str(save.get("AUTOSAVE_PATH")))
	if not ("joppa" in (auto.get("visited_sites", []) as Array)):
		return _fail("arrival autosave should record Joppa as visited (%s)" % auto.get("visited_sites"))
	if not (auto.get("guidance", null) is Dictionary):
		return _fail("autosave should carry the guidance fields")

	# Back on the map, Joppa reads as visited.
	if not await _mount_overworld():
		return false
	var joppa := current_scene.get_node("World/Map/Sites/Joppa")
	if str(joppa.get_meta("site_state", "")) != SiteRegistry.VISITED:
		return _fail("Joppa should read as visited on the map")

	# Named slot round trip.
	save.call("set_charge", "slot charge")
	if not bool(save.call("save_to_slot", SLOT, "smoke", _player())):
		return _fail("could not save slot")
	var slot := _read_json(str(save.call("slot_path", SLOT)))
	if not ("joppa" in (slot.get("visited_sites", []) as Array)):
		return _fail("named slot should record visited sites")
	# Forget everything by loading a save from before story 5.2.
	var legacy: Dictionary = slot.duplicate(true)
	legacy.erase("visited_sites")
	legacy.erase("guidance")
	legacy.erase("site_id")
	_write_json(str(save.get("AUTOSAVE_PATH")), legacy)
	var err: String = await save.call("continue_from_autosave", _player())
	if err != "":
		return _fail("Continue from a save without the new keys failed: %s" % err)
	if bool(save.call("is_site_visited", "joppa")) or str(save.call("charge")) != "":
		return _fail("a save without the new keys should load default site state and guidance")
	if str(save.call("active_gate_id")) != SiteRegistry.active_gate():
		return _fail("default guidance should use the registry gate")
	if current_scene.scene_file_path != str(legacy.get("scene_path", "")) \
			or _player().global_position.distance_to(
				Vector2(float(legacy.player_x), float(legacy.player_y))) > 1.0:
		return _fail("a save without site_id should load where it was saved")
	if str(save.call("current_site")) != "":
		return _fail("a save without site_id should leave no current site")
	err = await save.call("load_from_slot", SLOT, _player())
	if err != "":
		return _fail("slot load failed: %s" % err)
	if not bool(save.call("is_site_visited", "joppa")) or str(save.call("charge")) != "slot charge":
		return _fail("slot load should restore visited state and the charge")
	save.call("set_charge", "")
	return true


func _mount_overworld() -> bool:
	if change_scene_to_file(OVERWORLD) != OK:
		return _fail("could not load the overworld")
	await process_frame
	await process_frame
	await physics_frame
	if current_scene == null or current_scene.scene_file_path != OVERWORLD or _player() == null:
		return _fail("overworld did not mount")
	return true


func _player() -> CharacterBody2D:
	return current_scene.get_node_or_null("Player") as CharacterBody2D


func _arrow_target() -> Node2D:
	var hud := current_scene.get_node_or_null("GateArrowHud")
	if hud == null:
		return null
	return hud.call("gate_target") as Node2D


func _read_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _write_json(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))


func _clear_files(save: Node) -> void:
	for path in [str(save.get("AUTOSAVE_PATH")), str(save.call("slot_path", SLOT))]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _restore_slot() -> void:
	var save := get_root().get_node_or_null("SaveGame")
	if save == null or _slot_backup == null:
		return
	var f := FileAccess.open(str(save.call("slot_path", SLOT)), FileAccess.WRITE)
	if f != null:
		f.store_buffer(_slot_backup as PackedByteArray)


func _fail(msg: String) -> bool:
	push_error("smoke_verify_sites: " + msg)
	_restore_slot()
	quit(1)
	return false
