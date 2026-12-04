extends SceneTree

## Headless smoke (story 6.1): the title screen, prophet selection, Jonah's new game in Gath-hepher,
## campaign progress through slots and Continue, the Saved / Couldn't save note, and old and
## unreadable saves. Covers the plan's I/O matrix.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_title.gd
##
## The player's own autosave and slot files are backed up first and put back at the end.

const TITLE_SCENE := "res://scenes/title_screen.tscn"
const GATH_HEPHER := "res://scenes/town_gath_hepher.tscn"
const OVERWORLD := "res://scenes/overworld.tscn"
const JERUSALEM := "res://scenes/town_jerusalem.tscn"
const LABEL := "Jonah · The call"
const CONTINUE_ERROR := "That save couldn't be loaded."
const CONFIRM_TEXT := "Start a new game? Your Continue save will be replaced. Saves in your slots are kept."
## An autosave written by the baseline build (de09461), before campaign progress existed.
const BASELINE_SAVE := '{"checkpoint_id":"jerusalem","checkpoint_x":120.0,"checkpoint_y":260.0,"guidance":{"active_gate":"","charge":""},"overworld_map":2,"player_x":333.0,"player_y":222.0,"scene_path":"res://scenes/town_jerusalem.tscn","site_id":"","slot_display_name":"autosave","speed_blessing":false,"visited_sites":[],"world_units":2}'
const SENTINEL_SLOT := 4

var _save: Node
var _backup: Dictionary = {}
var _notes: Array = []


func _initialize() -> void:
	call_deferred("_run")


func _run():
	await process_frame
	_save = get_root().get_node_or_null("SaveGame")
	if _save == null:
		return _fail("SaveGame autoload missing")
	if str(ProjectSettings.get_setting("application/run/main_scene")) != TITLE_SCENE:
		return _fail("the game should boot to the title screen")
	_backup_files()
	_save.save_noted.connect(func(ok: bool) -> void: _notes.append(ok))

	var ok: bool = (
		await _check_first_launch()
		and await _check_new_game()
		and await _check_map_round_trip()
		and await _check_slot_round_trip()
		and await _check_has_save_title()
		and await _check_new_game_over_save()
		and await _check_old_save()
		and await _check_pre_towns_save()
		and await _check_unreadable_save()
		and await _check_save_fails()
	)
	_restore_files()
	if not ok:
		return
	print("smoke_verify_title: OK (title, prophet card, new game in Gath-hepher, Saved note, map round trip, campaign slots + Continue, confirm, old and unreadable saves, Couldn't save)")
	quit(0)


# --- I/O matrix ---

## First launch: no autosave, New game only and selected. Prophet selection shows one open Jonah
## card. Esc goes back.
func _check_first_launch() -> bool:
	_remove(_autosave_path())
	var title := await _open_title()
	if title == null:
		return false
	if title.call("options") != ["new_game"] or int(title.call("selected")) != 0:
		return _fail("with no save the title should offer New game only, selected (got %s)" % [title.call("options")])
	var tagline := title.get_node("UI/Title/Tagline") as Label
	if tagline.text != "walk with the called":
		return _fail("tagline reads '%s'" % tagline.text)
	if not _menu_texts(title).has("New game") or _menu_texts(title).has("Continue"):
		return _fail("title menu should show New game and no Continue")
	if not _has_cursor_on(title.get_node("UI/Title/Menu/Items"), "New game"):
		return _fail("the ▶ cursor should sit on New game")
	if (title.get_node("Tiles/Ground") as TileMapLayer).get_used_cells().is_empty():
		return _fail("the Gath-hepher backdrop should be painted")
	if title.get_node_or_null("Player") != null or _save.call("has_autosave"):
		return _fail("the title backdrop must not hold a player or autosave")

	await _press(&"ui_accept")
	if str(title.call("screen")) != "select" or title.call("options") != ["jonah"]:
		return _fail("New game should open prophet selection with only Jonah")
	var cards := title.get_node("UI/Select/Cards")
	if cards.get_child_count() != 1:
		return _fail("expected exactly one prophet card")
	var card := cards.get_child(0)
	var name_label := card.find_child("Name", true, false) as Label
	var chapters := card.find_child("Chapters", true, false) as Label
	var portrait := card.find_child("Portrait", true, false) as TextureRect
	if name_label == null or name_label.text != "Jonah":
		return _fail("card should name Jonah")
	if chapters == null or chapters.text != "5 chapters":
		return _fail("card should show 5 chapters")
	if portrait == null or portrait.texture == null:
		return _fail("card should show Jonah's sprite")
	var label_count := card.find_children("*", "Label", true, false).size()
	if label_count != 2:
		return _fail("card should carry only name and chapters (no hook, no lock), found %d labels" % label_count)

	await _press(&"ui_cancel")
	if str(title.call("screen")) != "title":
		return _fail("Esc on prophet selection should go back to the title")
	return true


## New game, no save: fade into Gath-hepher, campaign Jonah / The call, exactly one autosave with
## the campaign, "Saved" for about a second, a quiet walkable town.
func _check_new_game() -> bool:
	var title := current_scene
	var sentinel := _write_sentinel_slot()
	var writes := int(_save.call("autosave_write_count"))
	_notes.clear()
	await _press(&"ui_accept")  # New game
	await _press(&"ui_accept")  # Jonah (no save: no confirm)
	var town := await _wait_for_scene(GATH_HEPHER)
	if town == null:
		return _fail("Jonah's new game should open Gath-hepher (title was %s)" % title)
	var campaign := _save.call("campaign") as Dictionary
	if campaign != {"prophet": "jonah", "chapter": "the_call", "flags": {}, "replies": {}}:
		return _fail("new game campaign is %s" % campaign)
	if str(_save.call("campaign_label")) != LABEL:
		return _fail("campaign label should read '%s'" % LABEL)
	if int(_save.call("autosave_write_count")) - writes != 1 or _notes != [true]:
		return _fail("new game should write exactly one autosave (writes %d, notes %s)" % [int(_save.call("autosave_write_count")) - writes, _notes])
	var data := _read(_autosave_path())
	if str(data.get("scene_path", "")) != GATH_HEPHER or (data.get("campaign", {}) as Dictionary).get("prophet") != "jonah":
		return _fail("chapter-start autosave should carry Gath-hepher and the campaign: %s" % data)
	if str(_save.call("active_gate_id")) != "gath_hepher":
		return _fail("new game guidance should point at Gath-hepher")
	if FileAccess.get_file_as_string(_save.call("slot_path", SENTINEL_SLOT)) != sentinel:
		return _fail("new game must not touch named slots")

	var note := town.get_node_or_null("SaveNote")
	if note == null or not bool(note.call("is_showing")) or str(note.call("text")) != "Saved":
		return _fail("the Saved note should show after the chapter-start autosave")
	await create_timer(1.4).timeout
	if bool(note.call("is_showing")):
		return _fail("the Saved note should go after about a second")
	if get_root().get_node_or_null("TitleFadeIn") != null:
		return _fail("the fade-in cover should be gone")

	# Quiet home town: hub layout, no Harbor Friend, odd job, blessing or adventure exit.
	for path in ["World/HarborFriend", "World/AdventureExit", "HubOddJob", "HubUpgrade", "World/Campfire/InteractZone"]:
		if town.get_node_or_null(path) != null:
			return _fail("Gath-hepher should have no %s" % path)
	for path in ["World/OverworldExit", "World/Campfire", "World/SupplyCrate", "World/TentA", "PauseMenu", "DialogueUI"]:
		if town.get_node_or_null(path) == null:
			return _fail("Gath-hepher should keep %s" % path)
	if (town.get_node("World/HubSign") as Label).text != "Gath-hepher":
		return _fail("Gath-hepher's sign")
	# Story 6.3: the call starts on its own once the town has faded in and saved. Its own smoke
	# (smoke_verify_story_scene) plays it through; here it is stopped so the town checks go on.
	var story := town.get_node_or_null("StoryScene")
	if story == null or not bool(story.call("is_playing")):
		return _fail("the call should be playing after the fade-in and Saved")
	story.call("abort")
	if not await _walks(town.get_node("Player") as CharacterBody2D):
		return _fail("the player should walk Gath-hepher")
	return true


## West gate -> the map beside the Gath-hepher marker; the marker enters the town again.
func _check_map_round_trip() -> bool:
	var town := current_scene
	_portal_travel(town.get_node("World/OverworldExit") as Area2D, town.get_node("Player") as CharacterBody2D)
	var ow := await _wait_for_scene(OVERWORLD)
	if ow == null:
		return _fail("Gath-hepher's west gate should return to the map")
	var player := ow.get_node("Player") as CharacterBody2D
	if player.global_position.distance_to(WorldMap.return_spawn("gath_hepher")) > 24.0:
		return _fail("should land beside the Gath-hepher marker (pos %s)" % player.global_position)
	if ow.call("active_gate_node") != ow.get_node("World/Map/Sites/GathHepher"):
		return _fail("the arrow should point at Gath-hepher")
	if ow.get_node_or_null("SaveNote") == null:
		return _fail("the overworld should carry the SaveNote")
	_portal_travel(ow.get_node("World/Map/Sites/GathHepher/Portal") as Area2D, player)
	if await _wait_for_scene(GATH_HEPHER) == null:
		return _fail("walking onto the Gath-hepher marker should enter the town")
	if str(_save.call("campaign_label")) != LABEL:
		return _fail("travel should keep the campaign")
	return true


## A Jonah save in a named slot brings back prophet, chapter, flags, replies and guidance, and the
## slot label names them.
func _check_slot_round_trip() -> bool:
	_write_sentinel_slot()
	var player := current_scene.get_node("Player") as CharacterBody2D
	_save.call("set_campaign_flag", "met_neighbour", true)
	_save.call("set_campaign_reply", "the_call", "but_nineveh")
	_save.call("set_charge", "Go to Nineveh")
	_save.call("set_active_gate", "joppa")
	var saved_campaign := _save.call("campaign") as Dictionary
	if not bool(_save.call("save_to_slot", 0, "Slot 1", player)):
		return _fail("save to slot 0 failed")
	_save.call("set_campaign_reply", "the_call", "other")
	_save.call("set_campaign_flag", "met_neighbour", false)
	_save.call("set_campaign_chapter", "nineveh")
	_save.call("set_charge", "")
	_save.call("set_active_gate", "")
	var err: String = await _save.call("load_from_slot", 0, player)
	if err != "":
		return _fail("slot load failed: %s" % err)
	if _save.call("campaign") != saved_campaign:
		return _fail("slot load should restore the campaign (%s vs %s)" % [_save.call("campaign"), saved_campaign])
	if str(_save.call("campaign_reply", "the_call")) != "but_nineveh" or _save.call("campaign_flag", "met_neighbour") != true:
		return _fail("slot load should restore replies and flags")
	if str(_save.call("charge")) != "Go to Nineveh" or str(_save.call("active_gate_id")) != "joppa":
		return _fail("slot load should restore guidance")
	if str(_save.call("slot_campaign_label", 0)) != LABEL:
		return _fail("slot campaign label should read '%s'" % LABEL)
	var menu := current_scene.get_node("PauseMenu")
	menu.call("_open_menu")
	var slot_label := menu.get_node("MenuPanel/Margin/VBox/SlotRow0/SlotLabel") as Label
	var text := slot_label.text
	var sentinel_text := (menu.get_node("MenuPanel/Margin/VBox/SlotRow%d/SlotLabel" % SENTINEL_SLOT) as Label).text
	menu.call("_close_menu")
	if not text.contains(LABEL):
		return _fail("pause menu slot label should name '%s' (got '%s')" % [LABEL, text])
	if not sentinel_text.contains("sentinel") or sentinel_text.contains(LABEL):
		return _fail("a slot without a campaign should show its display name (got '%s')" % sentinel_text)
	_save.call("set_charge", "")
	_save.call("set_active_gate", "gath_hepher")
	_save.call("autosave_from_scene")
	return true


## Has save: Continue first, labelled "Jonah · The call"; Continue lands where it was saved.
func _check_has_save_title() -> bool:
	var player := current_scene.get_node("Player") as CharacterBody2D
	player.global_position = Vector2(300, 330)
	_save.call("autosave", player)
	var title := await _open_title()
	if title == null:
		return false
	if title.call("options") != ["continue", "new_game"] or int(title.call("selected")) != 0:
		return _fail("with a save the title should offer Continue first, selected")
	if str(title.call("continue_label")) != LABEL or not _menu_texts(title).has(LABEL):
		return _fail("Continue should carry '%s' under it" % LABEL)
	await _press(&"ui_down")
	if int(title.call("selected")) != 1 or not _has_cursor_on(title.get_node("UI/Title/Menu/Items"), "New game"):
		return _fail("Down should move the ▶ cursor to New game")
	await _press(&"ui_up")
	_save.call("set_campaign_chapter", "nineveh")  # changed after the save: Continue must undo it
	await _press(&"ui_accept")
	var town := await _wait_for_scene(GATH_HEPHER)
	if town == null:
		return _fail("Continue should open the saved scene")
	if (town.get_node("Player") as Node2D).global_position.distance_to(Vector2(300, 330)) > 1.0:
		return _fail("Continue should land where it was saved")
	if str(_save.call("campaign_label")) != LABEL or str(_save.call("campaign_reply", "the_call")) != "but_nineveh":
		return _fail("Continue should restore campaign progress")
	return true


## New game over a save: confirm with No selected; No keeps the save; Yes starts over and keeps
## the slots. Esc on the prompt goes back.
func _check_new_game_over_save() -> bool:
	var before := FileAccess.get_file_as_string(_autosave_path())
	var sentinel := _write_sentinel_slot()
	var slot0 := FileAccess.get_file_as_string(_save.call("slot_path", 0))
	var title := await _open_title()
	if title == null:
		return false
	await _press(&"ui_down")
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	if str(title.call("screen")) != "confirm" or str(title.call("selected_id")) != "no":
		return _fail("New game over a save should ask first, with No selected")
	if (title.get_node("UI/Confirm/Panel/VBox/Text") as Label).text != CONFIRM_TEXT:
		return _fail("confirm prompt text")
	await _press(&"ui_cancel")
	if str(title.call("screen")) != "title":
		return _fail("Esc on the confirm prompt should go back to the title")
	await _press(&"ui_down")
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	await _press(&"ui_accept")  # No
	if str(title.call("screen")) != "title" or current_scene != title:
		return _fail("No should return to the title")
	if FileAccess.get_file_as_string(_autosave_path()) != before:
		return _fail("No must leave the save untouched")

	await _press(&"ui_down")
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	await _press(&"ui_right")
	if str(title.call("selected_id")) != "yes":
		return _fail("the cursor should move to Yes")
	await _press(&"ui_accept")  # Yes
	if await _wait_for_scene(GATH_HEPHER) == null:
		return _fail("Yes should start Jonah's new game")
	if _save.call("campaign") != {"prophet": "jonah", "chapter": "the_call", "flags": {}, "replies": {}}:
		return _fail("Yes should start a fresh campaign")
	if FileAccess.get_file_as_string(_autosave_path()) == before:
		return _fail("Yes should replace the Continue save")
	if FileAccess.get_file_as_string(_save.call("slot_path", SENTINEL_SLOT)) != sentinel \
			or FileAccess.get_file_as_string(_save.call("slot_path", 0)) != slot0:
		return _fail("Yes must keep the named slots")
	return true


## A save from the baseline build: Continue shows no second line, loads into its saved scene with
## the story not started, and the arrow points to Gath-hepher.
func _check_old_save() -> bool:
	_write(_autosave_path(), BASELINE_SAVE)
	var title := await _open_title()
	if title == null:
		return false
	if title.call("options") != ["continue", "new_game"] or str(title.call("continue_label")) != "":
		return _fail("an old save shows Continue with no second line")
	await _press(&"ui_accept")
	var town := await _wait_for_scene(JERUSALEM)
	if town == null:
		return _fail("an old save should land in its saved scene (Jerusalem)")
	if (town.get_node("Player") as Node2D).global_position.distance_to(Vector2(333, 222)) > 1.0:
		return _fail("an old save should land where it was saved")
	if bool(_save.call("is_campaign_started")) or str(_save.call("campaign_label")) != "":
		return _fail("an old save has Jonah's story not started")
	if str(_save.call("active_gate_id")) != "gath_hepher":
		return _fail("an old save's arrow should point to Gath-hepher")
	return true


## A save from before towns existed (position only: no scene_path, world_units or overworld_map,
## like smoke_verify_hub's legacy fixture): Continue opens the overworld, which re-homes it at
## Joppa's safe spawn; no story started and no error.
func _check_pre_towns_save() -> bool:
	_write(_autosave_path(), JSON.stringify({
		"player_x": 900.0, "player_y": 700.0,
		"checkpoint_id": "overworld", "checkpoint_x": 900.0, "checkpoint_y": 700.0,
		"slot_display_name": "autosave",
	}))
	var failures := []
	var on_fail := func(msg: String) -> void: failures.append(msg)
	_save.continue_failed.connect(on_fail)
	var title := await _open_title()
	if title == null:
		_save.continue_failed.disconnect(on_fail)
		return false
	if title.call("options") != ["continue", "new_game"] or str(title.call("continue_label")) != "":
		_save.continue_failed.disconnect(on_fail)
		return _fail("a pre-towns save shows Continue with no second line")
	await _press(&"ui_accept")
	if str(title.call("message")) != "":
		_save.continue_failed.disconnect(on_fail)
		return _fail("a pre-towns save should not show a title message")
	var ow := await _wait_for_scene(OVERWORLD)
	_save.continue_failed.disconnect(on_fail)
	if ow == null or not failures.is_empty():
		return _fail("a pre-towns save should Continue onto the overworld (failures %s)" % [failures])
	if (ow.get_node("Player") as Node2D).global_position.distance_to(WorldMap.return_spawn("joppa")) > 1.0:
		return _fail("a pre-towns save should land at Joppa's safe spawn")
	if bool(_save.call("is_campaign_started")):
		return _fail("a pre-towns save has Jonah's story not started")
	return true


## Unreadable save (bad JSON, or no position): Continue shows the message, nothing changes, and
## New game still works.
func _check_unreadable_save() -> bool:
	for bad in ["{not json", '{"scene_path": "res://scenes/town_joppa.tscn"}',
			'{"player_x": null, "player_y": 2, "checkpoint_x": 1, "checkpoint_y": 2, "scene_path": "res://scenes/town_joppa.tscn"}']:
		_write(_autosave_path(), bad)
		var title := await _open_title()
		if title == null:
			return false
		if title.call("options") != ["continue", "new_game"]:
			return _fail("an unreadable save still shows Continue")
		await _press(&"ui_accept")
		await create_timer(0.8).timeout
		if current_scene != title or str(title.call("message")) != CONTINUE_ERROR:
			return _fail("an unreadable save should show '%s' and stay on the title" % CONTINUE_ERROR)
		await _press(&"ui_down")
		await _press(&"ui_accept")
		if str(title.call("screen")) != "select":
			return _fail("New game should still work after a bad Continue")
	return true


## Autosave write fails at chapter start: "Couldn't save", play continues.
func _check_save_fails() -> bool:
	_save.call("set_autosave_write_path_for_test", "user://no_such_dir/nope/autosave.json")
	_notes.clear()
	var err := str(_save.call("start_new_campaign", "jonah"))
	var town := await _wait_for_scene(GATH_HEPHER)
	_save.call("set_autosave_write_path_for_test", "")
	if err != "" or town == null:
		return _fail("new game should still open Gath-hepher when the save fails")
	var note := town.get_node("SaveNote")
	if _notes != [false] or not bool(note.call("is_showing")) or str(note.call("text")) != "Couldn't save":
		return _fail("a failed chapter-start save should show Couldn't save")
	# Jonah is held until the call starts (story 6.4); stop it, as above, so the walk check runs.
	var story := town.get_node("StoryScene")
	for _i in 60:
		if bool(story.call("is_playing")):
			break
		await create_timer(0.05).timeout
	story.call("abort")
	if not await _walks(town.get_node("Player") as CharacterBody2D):
		return _fail("play should continue after a failed save")
	return true


# --- helpers ---

func _open_title() -> Node:
	paused = false
	if change_scene_to_file(TITLE_SCENE) != OK:
		_fail("could not open the title scene")
		return null
	var title := await _wait_for_scene(TITLE_SCENE)
	if title == null:
		_fail("title scene did not load")
	return title


func _wait_for_scene(path: String) -> Node:
	for _i in 120:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == path and current_scene.is_node_ready():
			await process_frame
			return current_scene
	return null


func _press(action: StringName) -> void:
	for pressed in [true, false]:
		var ev := InputEventAction.new()
		ev.action = action
		ev.pressed = pressed
		get_root().push_input(ev)
	await process_frame


func _walks(player: CharacterBody2D) -> bool:
	var start := player.global_position
	Input.action_press("move_down")
	for _i in 12:
		await physics_frame
	Input.action_release("move_down")
	return player.global_position.distance_to(start) > 4.0


func _portal_travel(portal: Area2D, player: CharacterBody2D) -> void:
	player.global_position = portal.global_position
	player.velocity = Vector2.ZERO
	portal.call("_travel")


func _menu_texts(title: Node) -> Array:
	var out := []
	for label in title.get_node("UI/Title/Menu/Items").find_children("*", "Label", true, false):
		out.append((label as Label).text)
	return out


## True when the row holding `text` is the one with the ▶ cursor.
func _has_cursor_on(box: Node, text: String) -> bool:
	for row in box.get_children():
		var labels := row.find_children("*", "Label", true, false)
		var texts := labels.map(func(l): return (l as Label).text)
		if texts.has(text):
			return texts.has("▶")
	return false


func _autosave_path() -> String:
	return str(_save.get("AUTOSAVE_PATH"))


func _write_sentinel_slot() -> String:
	var path := str(_save.call("slot_path", SENTINEL_SLOT))
	var text := '{"slot_display_name": "sentinel", "player_x": 1, "player_y": 2, "checkpoint_x": 1, "checkpoint_y": 2}'
	_write(path, text)
	return text


func _read(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _backup_files() -> void:
	var paths := [_autosave_path()]
	for i in int(_save.get("MAX_SLOTS")):
		paths.append(str(_save.call("slot_path", i)))
	for path in paths:
		_backup[path] = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else null


func _restore_files() -> void:
	for path in _backup:
		if _backup[path] == null:
			_remove(path)
		else:
			_write(path, _backup[path])


func _fail(msg: String) -> bool:
	push_error("smoke_verify_title: " + msg)
	_restore_files()
	quit(1)
	return false
