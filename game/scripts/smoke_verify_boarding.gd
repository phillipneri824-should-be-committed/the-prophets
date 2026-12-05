extends SceneTree

## Headless smoke (story 7.1): Joppa's cleared-call gate, boarding choices, replay hand-off,
## pause behavior, save failure, Continue label and the bare side-scrolling deck.

const TOWN := "res://scenes/town_joppa.tscn"
const DECK := "res://scenes/ship_deck.tscn"
const SAILOR_LINE := "This ship is bound for Tarshish. Coming aboard?"
const REPLIES := ["Yes. Far from Nineveh.", "I need to get away.", "…"]
const REPLY_IDS := ["far", "away", "silent"]
const LABEL := "Jonah · The ship"

var _save: Node
var _autosave_backup: Variant = null
var _campaign_backup: Dictionary = {}
var _write_path_backup := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	_save = get_root().get_node_or_null("SaveGame")
	if _save == null:
		return _fail("SaveGame autoload missing")
	_backup()
	var ok: bool = (
		await _check_pre_clear_gate()
		and await _check_replies()
		and await _check_failed_save()
	)
	if not ok:
		return
	_restore()
	print("smoke_verify_boarding: OK (call-clear gate + sailor line + all three converging replies, Jonah lock and pause, ship chapter/label, replayable dock save and Continue reset, nonfatal failed save note, bare playable side-scrolling deck)")
	quit(0)


func _check_pre_clear_gate() -> bool:
	_set_campaign(false)
	var town := await _open_town()
	if town == null:
		return false
	var trigger := town.get_node("BoardingTrigger")
	var portal := town.get_node("World/AdventureExit") as Area2D
	if bool(trigger.call("should_play")):
		return _fail("pre-clear: the boarding scene should be gated")
	if not portal.monitoring:
		return _fail("pre-clear: the existing adventure route should remain usable")
	# Directly deliver the dock overlap: unlike the real generic portal, this cannot travel the
	# test away before it inspects the trigger.
	town.get_node("BoardingTrigger").call("_on_body_entered", town.get_node("Player"))
	await process_frame
	if bool(town.get_node("StoryScene").call("is_playing")):
		return _fail("pre-clear: reaching the ship must not start a scene")
	return true


func _check_replies() -> bool:
	for i in REPLIES.size():
		_set_campaign(true)
		# The call's remembered answer must not affect the dock lines.
		_save.call("set_campaign_reply", "call_reply", "enemies" if i == 0 else "silent")
		var town := await _open_town()
		if town == null:
			return false
		var director := town.get_node("StoryScene")
		var ui := town.get_node("DialogueUI")
		var player := town.get_node("Player") as CharacterBody2D
		if not await _enter_dock(town):
			return false
		if str(ui.call("line_text")) != SAILOR_LINE:
			return _fail("%d: sailor line should be %s, got %s" % [i, SAILOR_LINE, ui.call("line_text")])
		if not bool(player.call("is_controls_locked")):
			return _fail("%d: boarding should lock Jonah" % i)

		# The same pause path as other story scenes freezes the step at its current position.
		if i == 0:
			await create_timer(0.15).timeout
			await _press(&"pause")
			if not paused:
				return _fail("pause: Esc should open the pause menu during boarding")
			var shown := int(ui.get_node("LineBubble").call("visible_characters"))
			await create_timer(0.25).timeout
			if int(ui.get_node("LineBubble").call("visible_characters")) != shown \
					or int(director.call("current_step")) != 0:
				return _fail("pause: the boarding line should not advance")
			await _press(&"pause")

		if not await _to_replies(director, ui):
			return false
		if ui.call("reply_labels") != REPLIES:
			return _fail("%d: replies should be %s, got %s" % [i, REPLIES, ui.call("reply_labels")])
		await create_timer(0.3).timeout
		for _j in i:
			await _press(&"ui_down")
		await _press(&"ui_accept")
		if not await _wait_until(func() -> bool:
			return str(director.call("step_kind")) == "say" and str(ui.call("line_text")) == REPLIES[i],
			2.0):
			return _fail("%d: Jonah's selected reply should appear in his bubble" % i)
		if str(_save.call("campaign_reply", "boarding_reply")) != "":
			return _fail("%d: Jonah's choice should remain pending until the scene ends" % i)
		await _press(&"ui_accept")
		await _press(&"ui_accept")

		var deck := await _wait_for_scene(DECK, 180)
		if deck == null:
			return _fail("%d: boarding should open the deck" % i)
		if str(_save.call("campaign_label")) != LABEL:
			return _fail("%d: campaign label should be %s" % [i, LABEL])
		if str(_save.call("campaign").get("chapter", "")) != "ship_and_storm":
			return _fail("%d: all replies should enter ship_and_storm" % i)
		if not bool(_save.call("campaign_flag", "boarding_committed")):
			return _fail("%d: running game should mark boarding committed" % i)
		if str(_save.call("campaign_reply", "boarding_reply")) != REPLY_IDS[i]:
			return _fail("%d: the completed dock choice should be the only stored reply" % i)
		var disk := _disk_payload()
		if str(disk.get("scene_path", "")) != TOWN \
				or str((disk.get("campaign", {}) as Dictionary).get("chapter", "")) != "ship_and_storm":
			return _fail("%d: hand-off save should be ship chapter in Joppa: %s" % [i, disk])
		var disk_flags := (disk.get("campaign", {}) as Dictionary).get("flags", {}) as Dictionary
		if disk_flags.has("boarding_committed"):
			return _fail("%d: hand-off save must not commit boarding" % i)
		if str(_save.call("autosave_label")) != LABEL:
			return _fail("%d: Continue should show %s" % [i, LABEL])
		if not bool(deck.get_node("SaveNote").call("is_showing")):
			return _fail("%d: the hand-off save note should show on deck" % i)
		var disk_text := FileAccess.get_file_as_string(_save.get("AUTOSAVE_PATH"))
		_save.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		if FileAccess.get_file_as_string(_save.get("AUTOSAVE_PATH")) != disk_text:
			return _fail("%d: closing before safe footing should keep the dock hand-off save" % i)
		var deck_player := deck.get_node("Player") as CharacterBody2D
		if bool(deck_player.get("top_down")):
			return _fail("%d: deck should be a side-scroller" % i)
		var x := deck_player.global_position.x
		Input.action_press("move_right")
		await _physics_frames(5)
		Input.action_release("move_right")
		if deck_player.global_position.x <= x + 2.0:
			return _fail("%d: bare deck should remain playable" % i)

		# Continue restores the ship chapter at Joppa and replays the dock talk from its start.
		var err := str(await _save.call("continue_from_autosave", deck_player))
		if err != "":
			return _fail("%d: Continue from deck: %s" % [i, err])
		town = await _wait_for_scene(TOWN, 180)
		if town == null:
			return false
		director = town.get_node("StoryScene")
		ui = town.get_node("DialogueUI")
		if not await _wait_until(func() -> bool: return bool(director.call("is_playing")), 2.0):
			return _fail("%d: Continue should replay the dock talk" % i)
		if int(director.call("current_step")) != 0 or str(ui.call("line_text")) != SAILOR_LINE:
			return _fail("%d: Continue should replay from the sailor's first line" % i)
		if str(_save.call("campaign_label")) != LABEL:
			return _fail("%d: replay should retain the ship label" % i)
		if not bool((town.get_node("Player")).call("is_controls_locked")):
			return _fail("%d: replay should lock Jonah" % i)
		# Pick a different reply in the replay, then leave while Jonah's bubble is open. The
		# completed choice remains, while this partial replay choice is never committed.
		if not await _to_replies(director, ui):
			return false
		if not bool(ui.call("choose_option_by_index", (i + 1) % REPLIES.size())):
			return _fail("%d: replay should select a different reply" % i)
		if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "say" and str(ui.call("line_text")) == REPLIES[(i + 1) % REPLIES.size()], 2.0):
			return _fail("%d: replay should echo the newly selected reply" % i)
		director.call("abort")
		if str(_save.call("campaign_reply", "boarding_reply")) != REPLY_IDS[i]:
			return _fail("%d: an aborted replay should not replace the completed reply" % i)
	return true


func _check_failed_save() -> bool:
	_set_campaign(true)
	var town := await _open_town()
	if town == null:
		return false
	_save.call("set_autosave_write_path_for_test", "user://no_such_dir/nope/autosave.json")
	if not await _enter_dock(town):
		_save.call("set_autosave_write_path_for_test", "")
		return false
	var ui := town.get_node("DialogueUI")
	var director := town.get_node("StoryScene")
	if not await _to_replies(director, ui):
		_save.call("set_autosave_write_path_for_test", "")
		return false
	await create_timer(0.3).timeout
	await _press(&"ui_accept")
	if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "say" and str(ui.call("line_text")) == REPLIES[0], 2.0):
		return _fail("failed save: Jonah's reply should appear before boarding")
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	var deck := await _wait_for_scene(DECK, 180)
	_save.call("set_autosave_write_path_for_test", "")
	if deck == null:
		return _fail("failed save: Jonah should still enter the deck")
	var note := deck.get_node("SaveNote")
	if not bool(note.call("is_showing")) or str(note.call("text")) != "Couldn't save":
		return _fail("failed save: the deck should show Couldn't save")
	var player := deck.get_node("Player") as CharacterBody2D
	var x := player.global_position.x
	Input.action_press("move_right")
	await _physics_frames(5)
	Input.action_release("move_right")
	return not (player.global_position.x <= x + 2.0) or _fail("failed save: deck should stay playable")


func _set_campaign(cleared: bool) -> void:
	paused = false
	Input.action_release("move_right")
	_save.call("set_unfinished_boarding_handoff", false)
	_save.call("consume_boarding_save_note")
	var campaign := Campaign.new_campaign(Campaign.JONAH)
	if cleared:
		(campaign["flags"] as Dictionary)["cleared_the_call"] = true
	_save.set("_campaign", campaign)


func _open_town() -> Node:
	paused = false
	_save.set("_suppress_entry_autosave", true)
	if change_scene_to_file(TOWN) != OK:
		return _fail_node("could not open Joppa")
	var town := await _wait_for_scene(TOWN, 180)
	if town == null:
		return _fail_node("Joppa did not load")
	return town


func _enter_dock(town: Node) -> bool:
	var player := town.get_node("Player") as CharacterBody2D
	var trigger := town.get_node("BoardingTrigger") as Area2D
	player.global_position = trigger.global_position
	await physics_frame
	await physics_frame
	return await _wait_until(func() -> bool:
		return bool((town.get_node("StoryScene")).call("is_playing")), 2.0) \
		or _fail("enter dock: the scene did not start")


func _to_replies(director: Node, ui: Node) -> bool:
	for _i in 300:
		if not bool(director.call("is_playing")):
			return _fail("scene ended before Jonah's replies")
		if bool(ui.call("is_showing_replies")):
			return true
		await _press(&"ui_accept")
		await create_timer(0.04).timeout
	return _fail("scene never showed Jonah's replies")


func _press(action: StringName) -> void:
	for pressed in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		get_root().push_input(event)
	await process_frame


func _physics_frames(count: int) -> void:
	for _i in count:
		await physics_frame


func _wait_for_scene(path: String, frames: int = 120) -> Node:
	for _i in frames:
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


func _disk_payload() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(_save.get("AUTOSAVE_PATH")))
	return parsed as Dictionary if parsed is Dictionary else {}


func _backup() -> void:
	_campaign_backup = _save.call("campaign")
	_write_path_backup = str(_save.get("_autosave_write_path"))
	var path: String = _save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(path):
		_autosave_backup = FileAccess.get_file_as_bytes(path)


func _restore() -> void:
	paused = false
	Input.action_release("move_right")
	_save.set("_campaign", _campaign_backup)
	_save.set("_story_scene_active", false)
	_save.set("_unfinished_boarding_handoff", false)
	_save.call("set_autosave_write_path_for_test", _write_path_backup)
	_save.call("consume_boarding_save_note")
	var path: String = _save.get("AUTOSAVE_PATH")
	if _autosave_backup == null:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_buffer(_autosave_backup)


func _fail_node(message: String) -> Node:
	_fail(message)
	return null


func _fail(message: String) -> bool:
	push_error("smoke_verify_boarding: " + message)
	_restore()
	quit(1)
	return false
