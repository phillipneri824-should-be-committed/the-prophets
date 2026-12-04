extends SceneTree

## Headless smoke (story 6.3): the story scene player and God's call in Gath-hepher, driven with no
## person. Covers the plan's I/O matrix:
## - a test-only scene written as data (lines, emotes, light, a heaven line, a reply) plays with the
##   same rules as the call: Jonah locked, one step per press, echoes and other keys ignored, emote
##   and light steps ignore presses, no skip, Esc freezes the type-out and Resume continues the same
##   line, the window-close autosave writes nothing mid-scene, the reply is stored only at the end
##   and Jonah is unlocked
## - no campaign (or an old save) in Gath-hepher: no scene
## - Jonah's new game: the call starts after the fade-in and "Saved", plays the approved wording,
##   a same-scene Continue mid-scene stops it cleanly and replays it, the picked reply is stored,
##   survives an autosave and Continue, and the "played" flag stops a replay; the tail (story 6.4)
##   walks Jonah west and plays the neighbour's "?" and the reaction to the picked reply
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_story_scene.gd
##
## The player's own autosave is backed up first and put back at the end.

const TOWN := "res://scenes/town_gath_hepher.tscn"
## Save slot 5 is borrowed for the Load-mid-scene check and put back.
const LOAD_SLOT := 4
const NEIGHBOUR_LINE := "Morning, Jonah! Fine day in Gath-hepher."
const JONAH_LINE := "It is! Not a cloud in the sky."
const GOD_LINES := [
	"Jonah, son of Amittai.",
	"Get up and go to Nineveh, that great city. Tell them I have seen the wrong they do.",
]
const REPLIES := ["Nineveh? But they're our enemies!", "…"]
## Steps as the player sees them (the instant "face" steps never wait for a press).
const CALL_KINDS := ["say", "say", "emote", "light", "heaven", "heaven", "emote", "light", "ask",
		"walk", "emote", "say"]
const ENEMIES_REACTION := "Nineveh? Jonah, that road goes east!"

const TEST_SCRIPT := {
	"id": "test_scene",
	"prophet": "jonah",
	"chapter": "the_call",
	"played_flag": "test_played",
	"actors": {"neighbour": "World/Neighbour"},
	"steps": [
		{"say": "neighbour", "text": "A test line from the neighbour, long enough to type out slowly."},
		{"say": "jonah", "text": "A test line from Jonah, also long enough to still be typing when paused."},
		{"face": "jonah", "dir": "up"},
		{"emote": "jonah", "mark": "!"},
		{"light": "in"},
		{"heaven": "A test line from heaven."},
		{"emote": "jonah", "mark": "?"},
		{"light": "out"},
		{"ask": "jonah", "remember": "test_reply", "replies": [
			{"id": "first", "label": "The first reply."},
			{"id": "second", "label": "The second reply."},
		]},
		{"wait": 0.4},
	],
}

const FAREWELL := "Shalom and farewell"
const HUB_TREE := {
	"start": "hi",
	"nodes": {"hi": {"speaker": "Neighbour", "text": "Hello again.", "choices": [{"label": "Hello.", "next": "__end__"}]}},
}
## A slot save for another scene (Joppa), loaded mid-call to free Gath-hepher.
const JOPPA := "res://scenes/town_joppa.tscn"

var _save: Node
var _autosave_backup: Variant = null
var _campaign_backup: Dictionary = {}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	_save = get_root().get_node_or_null("SaveGame")
	if _save == null:
		_fail("SaveGame autoload missing")
		return
	_backup()
	var ok: bool = (
		await _check_no_campaign()
		and await _check_test_scene()
		and await _check_the_call()
		and await _check_load_other_scene_mid_call()
	)
	if not ok:
		return
	_restore()
	print("smoke_verify_story_scene: OK (no campaign no scene + test scene: lock, one step per press, echoes/other keys/emote/light presses ignored, no skip, pause freeze + resume (bubble, heaven line, light), window-close guard, reply stored at the end, unlock + the call: starts after Saved, approved wording, balloon top-centre, Continue and Load mid-scene abort and replay, reply stored, survives autosave + Continue, flag stops a replay + hub chat keeps the farewell + Load of another scene mid-call clears the scene flag)")
	quit(0)


# --- matrix ---

## No campaign (an old save, or Gath-hepher from the map before any story): no scene.
func _check_no_campaign() -> bool:
	_save.set("_campaign", {})
	var town := await _open_town()
	if town == null:
		return false
	await create_timer(1.3).timeout
	var director := town.get_node("StoryScene")
	if bool(director.call("is_playing")) or bool(_save.call("is_story_scene_active")):
		return _fail("no campaign: no scene should play")
	if bool((town.get_node("Player")).call("is_controls_locked")):
		return _fail("no campaign: Jonah should be free")
	return true


## The test-only scene, step by step.
func _check_test_scene() -> bool:
	var campaign := Campaign.new_campaign(Campaign.JONAH)
	(campaign["flags"] as Dictionary)["heard_call"] = true  # keep the call itself out of the way
	_save.set("_campaign", campaign)
	var town := current_scene
	var director := town.get_node("StoryScene")
	var ui := town.get_node("DialogueUI")
	var heaven := town.get_node("HeavenBalloon")
	var player := town.get_node("Player") as CharacterBody2D
	if not bool(_save.call("autosave", player)):
		return _fail("baseline autosave failed")
	var on_disk := FileAccess.get_file_as_string(_autosave_path())
	var finished := [false]
	director.connect("finished", func() -> void: finished[0] = true, CONNECT_ONE_SHOT)
	director.call("play", TEST_SCRIPT.duplicate(true))
	await process_frame

	# Lock, and the scene is active.
	if not bool(director.call("is_playing")) or not bool(player.call("is_controls_locked")):
		return _fail("play should lock Jonah")
	if not bool(_save.call("is_story_scene_active")):
		return _fail("SaveGame should know a scene is playing")
	var start := player.global_position
	Input.action_press("move_down")
	for _i in 10:
		await physics_frame
	Input.action_release("move_down")
	if player.global_position.distance_to(start) > 0.5:
		return _fail("Jonah should not walk during a scene")

	# Step 0: the neighbour's line. Echoes and other keys do nothing; one press finishes, the next
	# advances.
	if str(director.call("step_kind")) != "say" or str(ui.call("line_text")) != TEST_SCRIPT.steps[0].text:
		return _fail("step 0 should be the neighbour's line")
	if not bool(ui.call("is_typing")):
		return _fail("the line should type out")
	await _press_key(KEY_ENTER, true)  # echo
	await _press_key(KEY_X)
	await _press_key(KEY_TAB)
	if not bool(ui.call("is_typing")) or int(director.call("current_step")) != 0:
		return _fail("echoes and other keys should not finish or skip the line")
	await _press(&"ui_accept")
	if not bool(ui.call("is_line_done")) or int(director.call("current_step")) != 0:
		return _fail("the first press should finish the line, not advance")
	await _press(&"ui_accept")
	if int(director.call("current_step")) != 1:
		return _fail("the second press should advance one step (at %d)" % director.call("current_step"))

	# Step 1: Jonah's line. Esc freezes the type-out; Resume continues the same line.
	if str(ui.call("line_text")) != TEST_SCRIPT.steps[1].text:
		return _fail("step 1 should be Jonah's line")
	await create_timer(0.3).timeout
	await _press(&"pause")
	if not paused:
		return _fail("Esc should open the pause menu mid-scene")
	var shown := int(ui.get_node("LineBubble").call("visible_characters"))
	await create_timer(0.5).timeout
	if int(ui.get_node("LineBubble").call("visible_characters")) != shown or not bool(ui.call("is_typing")):
		return _fail("the type-out should freeze while paused")
	await _press(&"ui_accept")  # the menu's focus may take it; the scene must not
	if int(director.call("current_step")) != 1:
		return _fail("presses while paused should not move the scene")
	await _press(&"pause")
	if paused:
		return _fail("Esc again should resume")
	await create_timer(0.2).timeout
	if int(director.call("current_step")) != 1 or str(ui.call("line_text")) != TEST_SCRIPT.steps[1].text:
		return _fail("Resume should continue the same line")
	if int(ui.get_node("LineBubble").call("visible_characters")) <= shown and bool(ui.call("is_typing")):
		return _fail("the type-out should go on after Resume")

	# Window closed mid-scene: nothing written.
	_save.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	if bool(_save.call("autosave_from_scene")):
		return _fail("the window-close autosave should write nothing mid-scene")
	if FileAccess.get_file_as_string(_autosave_path()) != on_disk:
		return _fail("the autosave file changed mid-scene")

	await _press(&"ui_accept")
	await _press(&"ui_accept")
	# Step 2 (face) is instant; step 3 is the "!" emote: presses do nothing, the chip shows.
	if str(director.call("step_kind")) != "emote":
		return _fail("after Jonah's line the emote should play (at %s)" % director.call("step_kind"))
	if not (player.call("get_facing_dir") as Vector2).is_equal_approx(Vector2.UP):
		return _fail("the face step should turn Jonah up")
	var chip := player.get_node_or_null("Emote")
	if chip == null or str(chip.call("text")) != "!" or not bool(chip.call("is_showing")):
		return _fail("the ! emote should show over Jonah")
	for _i in 5:
		await _press(&"ui_accept")
	if str(director.call("step_kind")) != "emote":
		return _fail("presses should not cut an emote short")
	if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "light", 2.0):
		return _fail("the emote should end on its own after about 0.8 s")
	if is_instance_valid(chip):
		return _fail("the emote chip should be gone")

	# Step 4: the light fades in over ~0.6 s (no flash); presses do nothing.
	await create_timer(0.2).timeout
	var alpha := float(heaven.call("light_alpha"))
	if alpha <= 0.0 or alpha >= 0.9:
		return _fail("the light should fade in gradually (alpha %.2f after 0.2 s)" % alpha)
	# Esc mid-fade holds the light; Resume carries on.
	await _press(&"pause")
	if not paused:
		return _fail("Esc should open the pause menu during the light")
	alpha = float(heaven.call("light_alpha"))
	await create_timer(0.5).timeout
	if not is_equal_approx(float(heaven.call("light_alpha")), alpha) or str(director.call("step_kind")) != "light":
		return _fail("the light should hold while paused")
	await _press(&"pause")
	await create_timer(0.1).timeout
	if float(heaven.call("light_alpha")) <= alpha:
		return _fail("the light should go on fading in after Resume")
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	if str(director.call("step_kind")) != "light":
		return _fail("presses should not cut the light short")
	if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "heaven", 2.0):
		return _fail("the heaven line should follow the light")

	# Step 5: God's line, top-centre, tail up off the screen.
	if not bool(heaven.call("is_showing")) or str(heaven.call("line_text")) != "A test line from heaven.":
		return _fail("the heaven balloon should show the line")
	if not _balloon_in_place(heaven):
		return false
	if bool(ui.call("is_open")):
		return _fail("no speaker bubble should show with the heaven balloon")
	await _press_key(KEY_SPACE, true)  # echo
	if not bool(heaven.call("is_typing")):
		return _fail("an echo should not finish the heaven line")
	# Esc mid-type holds the heaven line; Resume continues it.
	await _press(&"pause")
	if not paused:
		return _fail("Esc should open the pause menu during a heaven line")
	var heaven_shown := int(heaven.call("visible_characters"))
	await create_timer(0.5).timeout
	if int(heaven.call("visible_characters")) != heaven_shown or not bool(heaven.call("is_typing")):
		return _fail("the heaven type-out should freeze while paused")
	await _press(&"pause")
	await create_timer(0.1).timeout
	if str(director.call("step_kind")) != "heaven" or not bool(heaven.call("is_typing")) \
			or int(heaven.call("visible_characters")) <= heaven_shown:
		return _fail("Resume should continue the same heaven line")
	await _press(&"ui_accept")
	if not bool(heaven.call("is_line_done")):
		return _fail("the first press should finish the heaven line")
	await _press(&"interact")
	if bool(heaven.call("is_showing")) or str(director.call("step_kind")) != "emote":
		return _fail("the next press should close the heaven line and go on to the ? emote")
	chip = player.get_node_or_null("Emote")
	if chip == null or str(chip.call("text")) != "?":
		return _fail("the ? emote should show")

	# Step 7: the light fades out before the reply list.
	if not await _wait_until(func() -> bool: return str(director.call("step_kind")) == "ask", 3.0):
		return _fail("the reply list should follow the light going out")
	if float(heaven.call("light_alpha")) > 0.0:
		return _fail("the light should be gone before the reply list")

	# Step 8: the reply list, no farewell; the input guard eats a mashed press.
	if not bool(ui.call("is_showing_replies")):
		return _fail("ask should show the reply list straight away")
	if ui.call("reply_labels") != ["The first reply.", "The second reply."]:
		return _fail("ask should show exactly the script's replies (no farewell), got %s" % [ui.call("reply_labels")])
	await _press(&"ui_accept")
	if not bool(ui.call("is_showing_replies")):
		return _fail("a press right as the list appears should be ignored")
	await create_timer(0.3).timeout
	await _press(&"ui_down")
	await _press(&"ui_accept")
	if str(director.call("step_kind")) != "wait":
		return _fail("picking should go on to the next step")
	# Not committed until the scene ends.
	if str(_save.call("campaign_reply", "test_reply")) != "" or _save.call("campaign_flag", "test_played") != null:
		return _fail("the reply and the flag should be stored only when the scene ends")
	if (director.call("pending_replies") as Dictionary).get("test_reply") != "second":
		return _fail("the pick should be buffered")
	if not await _wait_until(func() -> bool: return finished[0], 2.0):
		return _fail("the scene should finish")
	if str(_save.call("campaign_reply", "test_reply")) != "second" or _save.call("campaign_flag", "test_played") != true:
		return _fail("the end should store the reply and the played flag")
	if bool(player.call("is_controls_locked")) or bool(_save.call("is_story_scene_active")):
		return _fail("the end should unlock Jonah and clear the active scene")
	if not await _walks(player):
		return _fail("Jonah should walk after the scene")

	# A chat on the same DialogueUI after the scene still ends with the farewell.
	ui.call("open_dialogue", HUB_TREE.duplicate(true), "Neighbour")
	await process_frame
	var labels: Array = ui.call("reply_labels")
	ui.call("close_dialogue")
	if labels.is_empty() or labels.back() != FAREWELL:
		return _fail("a hub chat after a story scene should end with '%s', got %s" % [FAREWELL, labels])
	return true


## Jonah's new game: the call, start to reply, with a same-scene Continue in the middle.
func _check_the_call() -> bool:
	var err := str(_save.call("start_new_campaign", "jonah"))
	if err != "":
		return _fail("start_new_campaign: %s" % err)
	var town := await _wait_for_scene(TOWN)
	if town == null:
		return _fail("new game should open Gath-hepher")
	var chapter_start := FileAccess.get_file_as_string(_autosave_path())
	var director := town.get_node("StoryScene")
	var trigger := town.get_node("StoryTrigger")
	var ui := town.get_node("DialogueUI")
	var heaven := town.get_node("HeavenBalloon")
	var player := town.get_node("Player") as CharacterBody2D
	if bool(director.call("is_playing")) or not bool(trigger.call("is_pending")):
		return _fail("the call should wait for the fade-in and Saved")
	if not bool(player.call("is_controls_locked")):
		return _fail("Jonah should be held at his spawn while the call is about to start")
	if not bool(town.get_node("SaveNote").call("is_showing")):
		return _fail("the chapter-start Saved note should show first")
	if not await _wait_until(func() -> bool: return bool(director.call("is_playing")), 2.0):
		return _fail("the call should start on its own")
	if get_root().get_node_or_null("TitleFadeIn") != null:
		return _fail("the call should start after the fade-in")
	if not bool(player.call("is_controls_locked")):
		return _fail("the call should lock Jonah")

	# First run: up to God's second line, then a same-scene Continue.
	var seen := await _drive(director, ui, heaven, func() -> bool:
		return str(director.call("step_kind")) == "heaven" and str(heaven.call("line_text")) == GOD_LINES[1])
	if seen.is_empty():
		return false
	if seen.says != [NEIGHBOUR_LINE, JONAH_LINE] or seen.heaven != GOD_LINES:
		return _fail("the call's wording: %s" % [seen])
	if not _balloon_in_place(heaven):
		return false
	_save.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	if FileAccess.get_file_as_string(_autosave_path()) != chapter_start:
		return _fail("closing the window mid-call should save nothing")
	var cont := str(await _save.call("continue_from_autosave", player))
	if cont != "":
		return _fail("Continue mid-scene: %s" % cont)
	await process_frame
	if bool(director.call("is_playing")) or bool(heaven.call("is_showing")) or float(heaven.call("light_alpha")) > 0.0:
		return _fail("Continue should stop the scene cleanly (no balloon, no light)")
	if bool(ui.call("is_open")) or not bool(player.call("is_controls_locked")) or bool(_save.call("is_story_scene_active")):
		return _fail("Continue should close the bubble and hold Jonah for the replay")
	if str(_save.call("campaign_reply", "call_reply")) != "" or _save.call("campaign_flag", "heard_call") != null:
		return _fail("an aborted call should store nothing")
	if not await _wait_until(func() -> bool: return bool(director.call("is_playing")), 2.0):
		return _fail("the call should replay after Continue")

	# Slot save and Load mid-scene (borrowing slot 5): the load stops the scene and it replays.
	if not await _check_load_mid_scene(director, ui, heaven, player):
		return false

	# Second run: from the start to the reply.
	seen = await _drive(director, ui, heaven, func() -> bool: return bool(ui.call("is_showing_replies")))
	if seen.is_empty():
		return false
	if seen.kinds != CALL_KINDS.slice(0, 9):
		return _fail("the call's steps: %s" % [seen.kinds])
	if seen.says != [NEIGHBOUR_LINE, JONAH_LINE] or seen.heaven != GOD_LINES or seen.emotes != ["!", "?"]:
		return _fail("the call's wording: %s" % [seen])
	if ui.call("reply_labels") != REPLIES:
		return _fail("Jonah's replies should be %s, got %s" % [REPLIES, ui.call("reply_labels")])
	if float(heaven.call("light_alpha")) > 0.0:
		return _fail("the light should be out before the reply list")
	await create_timer(0.3).timeout
	await _press(&"ui_accept")  # "Nineveh? But they're our enemies!"
	# The tail (story 6.4): Jonah walks west, the neighbour's "?" and reaction, then the end.
	var tail := await _drive_to_end(director, ui, town.get_node("World/Neighbour"))
	if tail.is_empty():
		return false
	if seen.kinds + tail.kinds != CALL_KINDS:
		return _fail("the call's steps: %s + %s" % [seen.kinds, tail.kinds])
	if tail.says != [ENEMIES_REACTION] or tail.emotes != ["?"]:
		return _fail("the call's tail: %s" % [tail])
	if str(_save.call("campaign_reply", "call_reply")) != "enemies" or _save.call("campaign_flag", "heard_call") != true:
		return _fail("the call should store the reply and its flag")
	if bool(player.call("is_controls_locked")) or not await _walks(player):
		return _fail("Jonah should walk freely after the call")

	# The reply survives an autosave and Continue; the flag stops a replay.
	if not bool(_save.call("autosave_from_scene")):
		return _fail("the autosave after the call should write")
	_save.set("_campaign", Campaign.new_campaign(Campaign.JONAH))
	cont = str(await _save.call("continue_from_autosave", player))
	if cont != "" or str(_save.call("campaign_reply", "call_reply")) != "enemies":
		return _fail("the reply should survive autosave + Continue (%s)" % cont)
	await create_timer(1.3).timeout
	if bool(director.call("is_playing")):
		return _fail("a played call should not replay after Continue")
	town = await _open_town()
	if town == null:
		return false
	await create_timer(1.3).timeout
	if bool(town.get_node("StoryScene").call("is_playing")):
		return _fail("a played call should not replay on entering Gath-hepher")
	return true


func _check_load_mid_scene(director: Node, ui: Node, heaven: Node, player: CharacterBody2D) -> bool:
	var seen := await _drive(director, ui, heaven, func() -> bool:
		return str(director.call("step_kind")) == "heaven")
	if seen.is_empty():
		return false
	var slot_file := str(_save.call("slot_path", LOAD_SLOT))
	var slot_backup: Variant = FileAccess.get_file_as_bytes(slot_file) if FileAccess.file_exists(slot_file) else null
	var ok := await _load_mid_scene(director, ui, heaven, player)
	if slot_backup == null:
		if FileAccess.file_exists(slot_file):
			DirAccess.remove_absolute(slot_file)
	else:
		var file := FileAccess.open(slot_file, FileAccess.WRITE)
		if file != null:
			file.store_buffer(slot_backup)
	return ok


func _load_mid_scene(director: Node, ui: Node, heaven: Node, player: CharacterBody2D) -> bool:
	if not bool(_save.call("save_to_slot", LOAD_SLOT, "Slot 5", player)):
		return _fail("saving to a slot mid-scene should still work")
	var err := str(await _save.call("load_from_slot", LOAD_SLOT, player))
	if err != "":
		return _fail("Load mid-scene: %s" % err)
	await process_frame
	if bool(director.call("is_playing")) or bool(heaven.call("is_showing")) or float(heaven.call("light_alpha")) > 0.0:
		return _fail("Load should stop the scene cleanly (no balloon, no light)")
	if bool(ui.call("is_open")) or not bool(player.call("is_controls_locked")) or bool(_save.call("is_story_scene_active")):
		return _fail("Load should close the bubble and hold Jonah for the replay")
	if str(_save.call("campaign_reply", "call_reply")) != "" or _save.call("campaign_flag", "heard_call") != null:
		return _fail("a slot saved mid-scene should hold nothing from the scene")
	if not await _wait_until(func() -> bool: return bool(director.call("is_playing")), 2.0):
		return _fail("the call should replay after Load")
	return true


## Load (borrowing slot 5) of a save for another scene mid-call: Gath-hepher is freed, and with it
## the scene, so SaveGame must no longer think a scene plays (StoryScene._exit_tree).
func _check_load_other_scene_mid_call() -> bool:
	var err := str(_save.call("start_new_campaign", "jonah"))
	var town := await _wait_for_scene(TOWN)
	if err != "" or town == null:
		return _fail("a second new game should open Gath-hepher (%s)" % err)
	var director := town.get_node("StoryScene")
	if not await _wait_until(func() -> bool: return bool(director.call("is_playing")), 2.0):
		return _fail("the call should start on the second new game")
	var slot_file := str(_save.call("slot_path", LOAD_SLOT))
	var slot_backup: Variant = FileAccess.get_file_as_bytes(slot_file) if FileAccess.file_exists(slot_file) else null
	var ok := await _load_other_scene(town.get_node("Player") as CharacterBody2D, slot_file)
	if slot_backup == null:
		if FileAccess.file_exists(slot_file):
			DirAccess.remove_absolute(slot_file)
	else:
		var file := FileAccess.open(slot_file, FileAccess.WRITE)
		if file != null:
			file.store_buffer(slot_backup)
	return ok


func _load_other_scene(player: CharacterBody2D, slot_file: String) -> bool:
	if not bool(_save.call("is_story_scene_active")):
		return _fail("the call should mark a scene active before the Load")
	var payload := {
		"player_x": 120.0, "player_y": 260.0, "checkpoint_id": "joppa",
		"checkpoint_x": 120.0, "checkpoint_y": 260.0, "slot_display_name": "Slot 5",
		"scene_path": JOPPA, "world_units": 2, "site_id": "joppa",
		"campaign": Campaign.new_campaign(Campaign.JONAH),
	}
	var file := FileAccess.open(slot_file, FileAccess.WRITE)
	if file == null:
		return _fail("could not write slot 5")
	file.store_string(JSON.stringify(payload))
	file.close()
	var err := str(await _save.call("load_from_slot", LOAD_SLOT, player))
	if err != "":
		return _fail("Load of another scene mid-call: %s" % err)
	if current_scene == null or current_scene.scene_file_path != JOPPA:
		return _fail("the Load should open Joppa")
	# Asserted before any _restore(), which would clear the flag itself.
	if bool(_save.call("is_story_scene_active")):
		return _fail("leaving Gath-hepher mid-call should clear SaveGame's story-scene flag")
	if not bool(_save.call("autosave_from_scene")):
		return _fail("the window-close autosave should write again after leaving the scene")
	return true


# --- helpers ---

## Press Enter through the scene until done() is true, recording what it showed.
func _drive(director: Node, ui: Node, heaven: Node, done: Callable) -> Dictionary:
	var seen := {"kinds": [], "says": [], "heaven": [], "emotes": []}
	var last_step := -2
	var player := current_scene.get_node("Player")
	for _i in 2000:
		if not bool(director.call("is_playing")):
			_fail("the scene ended early: %s" % [seen])
			return {}
		var step := int(director.call("current_step"))
		if step != last_step:
			last_step = step
			var kind := str(director.call("step_kind"))
			seen.kinds.append(kind)
			match kind:
				"say":
					seen.says.append(str(ui.call("line_text")))
				"heaven":
					seen.heaven.append(str(heaven.call("line_text")))
				"emote":
					var chip := player.get_node_or_null("Emote")
					seen.emotes.append(str(chip.call("text")) if chip != null else "")
		if done.call():
			return seen
		await _press(&"ui_accept")
		await create_timer(0.05).timeout
	_fail("the scene did not reach its target: %s" % [seen])
	return {}


## After the reply: press Enter until the scene ends, recording the steps (the walk, the neighbour's
## emote and line). Presses during the walk and the emote do nothing.
func _drive_to_end(director: Node, ui: Node, emoter: Node) -> Dictionary:
	var seen := {"kinds": [], "says": [], "emotes": []}
	var last_step := -2
	for _i in 2000:
		if not bool(director.call("is_playing")):
			return seen
		var step := int(director.call("current_step"))
		if step != last_step:
			last_step = step
			var kind := str(director.call("step_kind"))
			seen.kinds.append(kind)
			match kind:
				"say":
					seen.says.append(str(ui.call("line_text")))
				"emote":
					var chip := emoter.get_node_or_null("Emote")
					seen.emotes.append(str(chip.call("text")) if chip != null else "")
		await _press(&"ui_accept")
		await create_timer(0.05).timeout
	_fail("the call's tail did not end: %s" % [seen])
	return {}


func _balloon_in_place(heaven: Node) -> bool:
	var rect := heaven.call("balloon_rect") as Rect2
	if not is_equal_approx(rect.size.x, 300.0) or not is_equal_approx(rect.position.y, 22.0):
		return _fail("the heaven balloon should be 300 px wide, 22 px from the top: %s" % rect)
	if absf(rect.get_center().x - 320.0) > 1.0:
		return _fail("the heaven balloon should be centred: %s" % rect)
	if (heaven.call("tail_top") as Vector2).y >= 0.0:
		return _fail("the heaven balloon's tail should go up off the screen")
	return true


func _open_town() -> Node:
	paused = false
	if change_scene_to_file(TOWN) != OK:
		_fail("could not load %s" % TOWN)
		return null
	var town := await _wait_for_scene(TOWN)
	if town == null:
		_fail("Gath-hepher did not load")
	return town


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


func _press_key(keycode: Key, echo: bool = false) -> void:
	var down := InputEventKey.new()
	down.keycode = keycode
	down.physical_keycode = keycode
	down.pressed = true
	down.echo = echo
	get_root().push_input(down)
	if not echo:
		var up := InputEventKey.new()
		up.keycode = keycode
		up.physical_keycode = keycode
		up.pressed = false
		get_root().push_input(up)
	await process_frame


func _walks(player: CharacterBody2D) -> bool:
	var start := player.global_position
	Input.action_press("move_down")
	for _i in 12:
		await physics_frame
	Input.action_release("move_down")
	return player.global_position.distance_to(start) > 4.0


func _autosave_path() -> String:
	return str(_save.get("AUTOSAVE_PATH"))


func _backup() -> void:
	_campaign_backup = _save.call("campaign")
	var path := _autosave_path()
	if FileAccess.file_exists(path):
		_autosave_backup = FileAccess.get_file_as_bytes(path)


func _restore() -> void:
	paused = false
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
	push_error("smoke_verify_story_scene: " + msg)
	if _save != null:
		_restore()
	quit(1)
	return false
