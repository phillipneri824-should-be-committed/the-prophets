extends SceneTree

## Headless smoke (story 6.4): the call's tail and the chapter clear, driven with no person. Covers
## the plan's I/O matrix:
## - no talk to the neighbour before the call (flag unset) or during it (Jonah locked)
## - each reply: Jonah faces left and walks ~24 px west (short of the gate), the neighbour's "?" and
##   the reaction line for that reply; nothing is committed until the end; then Jonah is unlocked
##   with the reply, heard_call, the arrow on Joppa and the chapter clear queued
## - leaving by the west gate: one write (the chapter-clear autosave), "Saved", the arrow node is
##   Joppa, the queue cleared and cleared_the_call set; a later arrival writes the ordinary arrival
##   autosave with no chip
## - window close after the scene, before the gate, then Continue from the title: no replay, the
##   queue survives, and leaving still clears
## - Continue after the clear: "Jonah · The call" and the arrow on Joppa; back in Gath-hepher the call
##   does not replay and the neighbour's line matches the reply, ending with the farewell
## - Continue mid-walk: the walk stops, nothing is committed, the call replays
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_run_for_joppa.gd
##
## The player's own autosave is backed up first and put back at the end.

const TOWN := "res://scenes/town_gath_hepher.tscn"
const OVERWORLD := "res://scenes/overworld.tscn"
const FAREWELL := "Shalom and farewell"
const LABEL := "Jonah · The call"
const WALK_END := Vector2(96.0, 260.0)
## The west gate's right edge (World/OverworldExit at x 50, 48 wide).
const GATE_RIGHT := 74.0
const NEIGHBOUR_SPOT := Vector2(140.0, 262.0)
const REACTIONS := {
	"enemies": "Nineveh? Jonah, that road goes east!",
	"silent": "Jonah? Where are you off to in such a hurry?",
}
const TALK_LINES := {
	"enemies": "You shouted about Nineveh, then ran off west. Joppa is the other way!",
	"silent": "You went so quiet this morning, Jonah. Then off you ran!",
}

var _save: Node
var _autosave_backup: Variant = null
var _campaign_backup: Dictionary = {}
var _notes: Array = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	_save = get_root().get_node_or_null("SaveGame")
	if _save == null:
		_fail("SaveGame autoload missing")
		return
	_backup()
	_save.connect("save_noted", func(ok: bool) -> void: _notes.append(ok))
	var ok: bool = (
		await _check_no_talk_before_call()
		and await _check_reply("enemies", false)
		and await _check_reply("silent", true)
		and await _check_abort_mid_walk()
	)
	if not ok:
		return
	_restore()
	print("smoke_verify_run_for_joppa: OK (no talk before or during the call + each reply: walk west short of the gate, neighbour ? and reaction, committed at the end, unlock, arrow Joppa, clear queued + gate: one write, Saved, arrow node Joppa, cleared + later arrival no chip + window close then Continue: no replay, still clears + Continue after clear: label and arrow + neighbour line per reply with farewell + Continue mid-walk replays)")
	quit(0)


# --- matrix ---

## Gath-hepher with a campaign past the call's chapter but no heard_call: no scene, no talk.
func _check_no_talk_before_call() -> bool:
	var campaign := Campaign.new_campaign(Campaign.JONAH)
	campaign["chapter"] = "ship_and_storm"  # keeps the call from starting
	_save.set("_campaign", campaign)
	var town := await _open(TOWN)
	if town == null:
		return false
	var neighbour := town.get_node("World/Neighbour")
	var player := town.get_node("Player") as CharacterBody2D
	player.global_position = NEIGHBOUR_SPOT
	await create_timer(0.3).timeout
	if bool(neighbour.call("can_talk")) or (neighbour.get_node("Prompt") as CanvasItem).visible:
		return _fail("the neighbour should not be talkable before the call")
	await _press(&"interact")
	if bool(town.get_node("DialogueUI").call("is_open")):
		return _fail("interact before the call should open no chat")
	return true


## One playthrough with `reply`. With close_first, the window is closed after the scene and the game
## continued from the title before Jonah leaves.
func _check_reply(reply: String, close_first: bool) -> bool:
	var town := await _new_game()
	if town == null:
		return false
	var director := town.get_node("StoryScene")
	var ui := town.get_node("DialogueUI")
	var neighbour := town.get_node("World/Neighbour")
	var player := town.get_node("Player") as CharacterBody2D

	# During the call: Jonah locked, the neighbour not talkable.
	if bool(neighbour.call("can_talk")):
		return _fail("the neighbour should not be talkable during the call")
	if not await _to_replies(director, ui):
		return false
	await create_timer(0.3).timeout
	if reply == "silent":
		await _press(&"ui_down")
	await _press(&"ui_accept")

	# The walk west.
	if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "walk", 1.0):
		return _fail("%s: the walk should follow the reply (at %s)" % [reply, director.call("step_kind")])
	if not bool(player.call("is_walking")) or not (player.call("get_facing_dir") as Vector2).is_equal_approx(Vector2.LEFT):
		return _fail("%s: Jonah should face left and walk" % reply)
	if not str((player.get_node("Sprite") as AnimatedSprite2D).animation).begins_with("walk_"):
		return _fail("%s: the walk should play a walk animation" % reply)
	if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "emote", 2.0):
		return _fail("%s: the neighbour's emote should follow the walk" % reply)
	if player.global_position.distance_to(WALK_END) > 0.5 or player.global_position.x <= GATE_RIGHT:
		return _fail("%s: Jonah should stop at %s, short of the gate (at %s)" % [reply, WALK_END, player.global_position])
	if not str((player.get_node("Sprite") as AnimatedSprite2D).animation).begins_with("idle_"):
		return _fail("%s: Jonah should stand idle after the walk" % reply)
	var chip := neighbour.get_node_or_null("Emote")
	if chip == null or str(chip.call("text")) != "?":
		return _fail("%s: the neighbour should show ?" % reply)

	# The reaction line; nothing committed yet.
	if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "say", 2.0):
		return _fail("%s: the reaction should follow the emote" % reply)
	if str(ui.call("line_text")) != REACTIONS[reply]:
		return _fail("%s: reaction line %s" % [reply, ui.call("line_text")])
	if str(_save.call("campaign_reply", "call_reply")) != "" or _save.call("campaign_flag", "heard_call") != null \
			or _save.call("campaign_flag", "chapter_clear_pending") != null or str(_save.call("active_gate_id")) != "gath_hepher":
		return _fail("%s: nothing should be committed before the end" % reply)
	if not bool(player.call("is_controls_locked")):
		return _fail("%s: Jonah should stay locked through the reaction" % reply)
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	if not await _wait_until(func() -> bool: return not bool(director.call("is_playing")), 1.0):
		return _fail("%s: the call should end after the reaction" % reply)

	# The end state.
	if bool(player.call("is_controls_locked")):
		return _fail("%s: Jonah should be unlocked" % reply)
	if not _end_state_ok(reply, true):
		return false
	if str(_save.call("campaign_label")) != LABEL:
		return _fail("%s: the label should stay %s" % [reply, LABEL])

	if close_first:
		town = await _close_and_continue(reply)
		if town == null:
			return false
		player = town.get_node("Player") as CharacterBody2D

	# Leave by the west gate: the chapter-clear autosave.
	var writes := int(_save.call("autosave_write_count"))
	_notes.clear()
	var map := await _walk_to_map(player)
	if map == null:
		return _fail("%s: leaving west should open the overworld" % reply)
	if int(_save.call("autosave_write_count")) != writes + 1:
		return _fail("%s: the arrival should write once, wrote %d" % [reply, int(_save.call("autosave_write_count")) - writes])
	if _notes != [true] or not bool(map.get_node("SaveNote").call("is_showing")) or str(map.get_node("SaveNote").call("text")) != "Saved":
		return _fail("%s: the chapter clear should show Saved (notes %s)" % [reply, _notes])
	if not _arrow_on_joppa(map):
		return _fail("%s: the arrow should point at Joppa" % reply)
	if not _end_state_ok(reply, false):
		return false
	var disk := _disk_campaign()
	if not bool((disk.get("flags", {}) as Dictionary).get("cleared_the_call", false)) \
			or (disk.get("flags", {}) as Dictionary).has("chapter_clear_pending"):
		return _fail("%s: the autosave should hold the clear: %s" % [reply, disk])

	# Back into Gath-hepher (a site entry), then out again: an ordinary arrival, no chip.
	town = await _enter_town()
	if town == null:
		return false
	await create_timer(1.2).timeout
	if bool(town.get_node("StoryScene").call("is_playing")):
		return _fail("%s: the call should not replay" % reply)
	writes = int(_save.call("autosave_write_count"))
	_notes.clear()
	map = await _walk_to_map(town.get_node("Player") as CharacterBody2D)
	if map == null:
		return _fail("%s: leaving west again should open the overworld" % reply)
	if int(_save.call("autosave_write_count")) != writes + 1 or not _notes.is_empty():
		return _fail("%s: a later arrival should write the ordinary autosave with no chip (notes %s)" % [reply, _notes])
	await create_timer(0.1).timeout
	if bool(map.get_node("SaveNote").call("is_showing")):
		return _fail("%s: no Saved chip on a later arrival" % reply)

	# Quit and Continue from the title: the label, the arrow, then the neighbour's line.
	_save.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	map = await _continue_from_title(OVERWORLD)
	if map == null:
		return _fail("%s: Continue after the clear should open the overworld" % reply)
	if str(_save.call("autosave_label")) != LABEL or str(_save.call("campaign_label")) != LABEL:
		return _fail("%s: Continue should show %s" % [reply, LABEL])
	if not _arrow_on_joppa(map):
		return _fail("%s: after Continue the arrow should still point at Joppa" % reply)
	town = await _enter_town()
	if town == null:
		return false
	await create_timer(1.2).timeout
	if bool(town.get_node("StoryScene").call("is_playing")):
		return _fail("%s: the call should not replay after Continue" % reply)
	return await _talk_to_neighbour(town, reply)


## Continue (from the chapter-start autosave) while Jonah walks: the walk stops, nothing is kept,
## and the call replays.
func _check_abort_mid_walk() -> bool:
	var town := await _new_game()
	if town == null:
		return false
	var director := town.get_node("StoryScene")
	var ui := town.get_node("DialogueUI")
	var player := town.get_node("Player") as CharacterBody2D
	if not await _to_replies(director, ui):
		return false
	await create_timer(0.3).timeout
	await _press(&"ui_accept")
	if not await _wait_until(func() -> bool: return bool(player.call("is_walking")), 1.0):
		return _fail("abort: the walk should start")
	await create_timer(0.15).timeout
	var cont := str(await _save.call("continue_from_autosave", player))
	if cont != "":
		return _fail("abort: Continue mid-walk: %s" % cont)
	await process_frame
	if bool(director.call("is_playing")) or bool(player.call("is_walking")) or not bool(player.call("is_controls_locked")):
		return _fail("abort: Continue should stop the scene and the walk and hold Jonah for the replay")
	var at := player.global_position
	await create_timer(0.3).timeout
	if player.global_position.distance_to(at) > 0.5:
		return _fail("abort: Jonah should not keep walking after the abort")
	if str(_save.call("campaign_reply", "call_reply")) != "" or _save.call("campaign_flag", "heard_call") != null \
			or _save.call("campaign_flag", "chapter_clear_pending") != null or str(_save.call("active_gate_id")) != "gath_hepher":
		return _fail("abort: nothing from the scene should be kept")
	if not await _wait_until(func() -> bool: return bool(director.call("is_playing")), 2.0):
		return _fail("abort: the call should replay")
	return true


# --- steps ---

func _end_state_ok(reply: String, pending: bool) -> bool:
	if str(_save.call("campaign_reply", "call_reply")) != reply or _save.call("campaign_flag", "heard_call") != true:
		return _fail("%s: the reply and heard_call should be stored" % reply)
	if str(_save.call("active_gate_id")) != "joppa":
		return _fail("%s: the arrow should be set to Joppa (got %s)" % [reply, _save.call("active_gate_id")])
	var queued: Variant = _save.call("campaign_flag", "chapter_clear_pending")
	if pending:
		if queued != "the_call" or bool(_save.call("is_chapter_cleared", "the_call")):
			return _fail("%s: the chapter clear should be queued, not done (%s)" % [reply, queued])
	else:
		if queued != null or not bool(_save.call("is_chapter_cleared", "the_call")):
			return _fail("%s: the chapter clear should be done and the queue empty (%s)" % [reply, queued])
	if str(_save.call("campaign").get("chapter", "")) != "the_call":
		return _fail("%s: the chapter should stay the_call" % reply)
	return true


## Window close after the scene, then a fresh launch's Continue: Gath-hepher, the queue kept, no
## replay.
func _close_and_continue(reply: String) -> Node:
	_save.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var disk := _disk_campaign()
	if str((disk.get("flags", {}) as Dictionary).get("chapter_clear_pending", "")) != "the_call":
		_fail("%s: the window-close save should hold the queued clear: %s" % [reply, disk])
		return null
	var town := await _continue_from_title(TOWN)
	if town == null:
		_fail("%s: Continue should open Gath-hepher" % reply)
		return null
	await create_timer(1.2).timeout
	if bool(town.get_node("StoryScene").call("is_playing")):
		_fail("%s: the call should not replay after Continue" % reply)
		return null
	if not _end_state_ok(reply, true):
		return null
	return town


func _talk_to_neighbour(town: Node, reply: String) -> bool:
	var neighbour := town.get_node("World/Neighbour")
	var ui := town.get_node("DialogueUI")
	var player := town.get_node("Player") as CharacterBody2D
	player.global_position = NEIGHBOUR_SPOT
	if not await _wait_until(func() -> bool: return (neighbour.get_node("Prompt") as CanvasItem).visible, 1.0):
		return _fail("%s: the talk prompt should show near the neighbour after the call" % reply)
	await _press(&"interact")
	if not bool(ui.call("is_open")):
		return _fail("%s: interact should open the neighbour's chat" % reply)
	if str(ui.call("line_text")) != TALK_LINES[reply]:
		return _fail("%s: the neighbour should say %s, got %s" % [reply, TALK_LINES[reply], ui.call("line_text")])
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	if ui.call("reply_labels") != [FAREWELL]:
		return _fail("%s: the chat should end with only the farewell, got %s" % [reply, ui.call("reply_labels")])
	await create_timer(0.3).timeout
	await _press(&"ui_accept")
	if bool(ui.call("is_open")) or bool(player.call("is_controls_locked")):
		return _fail("%s: the farewell should close the chat" % reply)
	return true


func _new_game() -> Node:
	paused = false
	var err := str(_save.call("start_new_campaign", "jonah"))
	if err != "":
		_fail("start_new_campaign: %s" % err)
		return null
	var town := await _wait_for_scene(TOWN)
	if town == null:
		_fail("a new game should open Gath-hepher")
		return null
	var director := town.get_node("StoryScene")
	if not await _wait_until(func() -> bool: return bool(director.call("is_playing")), 2.0):
		_fail("the call should start")
		return null
	return town


## Press Enter through the call until Jonah's reply list shows.
func _to_replies(director: Node, ui: Node) -> bool:
	for _i in 2000:
		if not bool(director.call("is_playing")):
			return _fail("the call ended before the replies")
		if bool(ui.call("is_showing_replies")):
			return true
		await _press(&"ui_accept")
		await create_timer(0.05).timeout
	return _fail("the call never reached the replies")


## Walk Jonah west until the overworld opens.
func _walk_to_map(player: CharacterBody2D) -> Node:
	Input.action_press("move_left")
	var map: Node = null
	for _i in 300:
		await physics_frame
		if current_scene != null and current_scene.scene_file_path == OVERWORLD and current_scene.is_node_ready():
			map = current_scene
			break
	Input.action_release("move_left")
	if map == null:
		return null
	await process_frame
	return map


## Enter Gath-hepher from the map the way its site portal does.
func _enter_town() -> Node:
	_save.call("mark_site_visited", "gath_hepher")
	_save.call("set_current_site", "gath_hepher")
	_save.call("request_arrival_autosave")
	var town := await _open(TOWN)
	if town == null:
		return null
	# Clear of the gate's spawn bounce, like a real arrival.
	await create_timer(0.5).timeout
	return town


## A fresh launch: nothing in memory, then Continue from the title.
func _continue_from_title(expect_scene: String) -> Node:
	paused = false
	_save.set("_campaign", {})
	_save.call("set_active_gate", "")
	_save.set("_session_active", false)
	if change_scene_to_file("res://scenes/title_screen.tscn") != OK:
		_fail("could not open the title screen")
		return null
	await process_frame
	await process_frame
	var err := str(await _save.call("continue_from_title"))
	if err != "":
		_fail("continue_from_title: %s" % err)
		return null
	var scene := await _wait_for_scene(expect_scene)
	return scene


func _arrow_on_joppa(map: Node) -> bool:
	var target := map.get_node("GateArrowHud").call("gate_target") as Node2D
	var node := map.call("active_gate_node") as Node2D
	return target != null and target == node and String(target.name) == "Joppa"


func _disk_campaign() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_autosave_path()))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var campaign: Variant = (parsed as Dictionary).get("campaign", {})
	return campaign if campaign is Dictionary else {}


# --- helpers ---

func _open(path: String) -> Node:
	paused = false
	if change_scene_to_file(path) != OK:
		_fail("could not load %s" % path)
		return null
	var scene := await _wait_for_scene(path)
	if scene == null:
		_fail("%s did not load" % path)
	return scene


func _wait_for_scene(path: String) -> Node:
	for _i in 120:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == path and current_scene.is_node_ready():
			await process_frame
			return current_scene
	return null


func _wait_until(cond: Callable, timeout_sec: float) -> bool:
	var left := timeout_sec
	while left > 0.0:
		if cond.call():
			return true
		await create_timer(0.05).timeout
		left -= 0.05
	return bool(cond.call())


func _press(action: StringName) -> void:
	for pressed in [true, false]:
		var ev := InputEventAction.new()
		ev.action = action
		ev.pressed = pressed
		get_root().push_input(ev)
	await process_frame


func _autosave_path() -> String:
	return str(_save.get("AUTOSAVE_PATH"))


func _backup() -> void:
	_campaign_backup = _save.call("campaign")
	var path := _autosave_path()
	if FileAccess.file_exists(path):
		_autosave_backup = FileAccess.get_file_as_bytes(path)


func _restore() -> void:
	paused = false
	Input.action_release("move_left")
	_save.set("_campaign", _campaign_backup)
	_save.call("set_story_scene_active", false)
	var path := _autosave_path()
	if _autosave_backup == null:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_buffer(_autosave_backup)


func _fail(msg: String) -> bool:
	push_error("smoke_verify_run_for_joppa: " + msg)
	if _save != null:
		_restore()
	quit(1)
	return false
