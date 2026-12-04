extends SceneTree

## Headless smoke: remembered replies (story 6.2, AC8) with an inline test tree.
## - with no campaign started a "remember" reply stores nothing and the dependent line falls back
## - with a campaign, picking stores the reply's id (or its label) in campaign.replies
## - the reply survives autosave + Continue, and a line with text_by_reply shows the matching text
## - a step with more than 3 own replies shows the first 3 plus "Shalom and farewell"
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_bubble_replies.gd

const TOWN := "res://scenes/town_joppa.tscn"
const FAREWELL := "Shalom and farewell"
const KEY := "call_reply"
const REFUSE_LINE := "You look cross… where are you off to?"
const QUIET_LINE := "You've gone quiet… where are you off to?"
const FALLBACK_LINE := "Safe travels, Jonah."

const TEST_TREE := {
	"start": "ask",
	"nodes": {
		"ask": {
			"speaker": "Neighbour",
			"text": "Morning, Jonah! Where are you off to?",
			"choices": [
				{"label": "Nineveh? But they're our enemies!", "next": "react", "remember": KEY, "id": "refuse"},
				{"label": "…", "next": "react", "remember": KEY},
			],
		},
		"react": {
			"speaker": "Neighbour",
			"text": FALLBACK_LINE,
			"text_by_reply": {"key": KEY, "lines": {"refuse": REFUSE_LINE, "…": QUIET_LINE}},
			"choices": [],
		},
		"many": {
			"speaker": "Neighbour",
			"text": "So many roads.",
			"choices": [
				{"label": "North.", "next": "__end__"},
				{"label": "South.", "next": "__end__"},
				{"label": "East.", "next": "__end__"},
				{"label": "West.", "next": "__end__"},
				{"label": "Up.", "next": "__end__"},
			],
		},
	},
}

var _autosave_backup: Variant = null
var _campaign_backup: Dictionary = {}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		_fail("SaveGame autoload missing")
		return
	_backup(save)
	if change_scene_to_file(TOWN) != OK:
		_fail("could not load %s" % TOWN)
		return
	await process_frame
	await process_frame
	var ui := current_scene.get_node_or_null("DialogueUI")
	var player := current_scene.get_node_or_null("Player") as CharacterBody2D
	if ui == null or player == null:
		_fail("town missing DialogueUI or Player")
		return

	# No campaign started: nothing is stored, the dependent line falls back.
	save.set("_campaign", {})
	if not await _pick_and_react(ui, 0, FALLBACK_LINE):
		return
	if str(save.call("campaign_reply", KEY)) != "":
		_fail("no campaign started: the reply must not be stored")
		return

	# Campaign started: the id is stored; a reply without an id stores its label.
	save.set("_campaign", Campaign.new_campaign(Campaign.JONAH))
	if not await _pick_and_react(ui, 1, QUIET_LINE):
		return
	if str(save.call("campaign_reply", KEY)) != "…":
		_fail("a reply without an id should store its label")
		return
	if not await _pick_and_react(ui, 0, REFUSE_LINE):
		return
	if str(save.call("campaign_reply", KEY)) != "refuse":
		_fail("the reply's id should be stored, got '%s'" % save.call("campaign_reply", KEY))
		return

	# Save, forget, Continue: the reply comes back and the line still matches it.
	if not bool(save.call("autosave", player)):
		_fail("autosave failed")
		return
	save.set("_campaign", Campaign.new_campaign(Campaign.JONAH))
	if str(save.call("campaign_reply", KEY)) != "":
		_fail("reset campaign should have no reply")
		return
	var err := str(await save.call("continue_from_autosave", player))
	if err != "":
		_fail("continue_from_autosave: %s" % err)
		return
	if str((save.call("campaign") as Dictionary).get("replies", {}).get(KEY, "")) != "refuse":
		_fail("Continue should restore campaign.replies[%s]" % KEY)
		return
	var react_tree := TEST_TREE.duplicate(true)
	react_tree["start"] = "react"
	ui.call("open_dialogue", react_tree, "Neighbour")
	await process_frame
	if str(ui.call("line_text")) != REFUSE_LINE:
		_fail("after Continue the line should match the stored reply, got '%s'" % ui.call("line_text"))
		return
	ui.call("close_dialogue")

	# More than 3 own replies: the first 3 plus the farewell.
	var many_tree := TEST_TREE.duplicate(true)
	many_tree["start"] = "many"
	ui.call("open_dialogue", many_tree, "Neighbour")
	await process_frame
	ui.call("advance")
	ui.call("advance")
	var labels: Array = ui.call("reply_labels")
	if labels != ["North.", "South.", "East.", FAREWELL]:
		_fail("a long reply list should show the first 3 plus the farewell, got %s" % [labels])
		return
	if not bool(ui.call("is_showing_replies")):
		_fail("advance should reach the reply list")
		return
	ui.call("close_dialogue")
	if bool(player.call("is_controls_locked")):
		_fail("Jonah should be unlocked after the test chats")
		return

	_restore(save)
	print("smoke_verify_bubble_replies: OK (no campaign stores nothing + id/label stored + survives Continue + dependent line + 3 + farewell)")
	quit(0)


## Open the test tree, pick reply `index` on "ask", then check the next line reads `expected`.
func _pick_and_react(ui: Node, index: int, expected: String) -> bool:
	ui.call("open_dialogue", TEST_TREE.duplicate(true), "Neighbour")
	await process_frame
	var labels: Array = ui.call("reply_labels")
	if labels.size() != 3 or labels.back() != FAREWELL:
		return _fail("ask should offer two replies plus the farewell, got %s" % [labels])
	if not bool(ui.call("choose_option_by_index", index)):
		return _fail("could not pick reply %d" % index)
	await process_frame
	if str(ui.call("get_current_node_id")) != "react":
		return _fail("picking should go to react")
	if str(ui.call("line_text")) != expected:
		return _fail("react line should be '%s', got '%s'" % [expected, ui.call("line_text")])
	ui.call("close_dialogue")
	await process_frame
	return true


func _backup(save: Node) -> void:
	_campaign_backup = save.call("campaign")
	var path := str(save.get("AUTOSAVE_PATH"))
	if FileAccess.file_exists(path):
		_autosave_backup = FileAccess.get_file_as_bytes(path)


func _restore(save: Node) -> void:
	save.set("_campaign", _campaign_backup)
	var path := str(save.get("AUTOSAVE_PATH"))
	if _autosave_backup == null:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_buffer(_autosave_backup)


func _fail(msg: String) -> bool:
	push_error("smoke_verify_bubble_replies: " + msg)
	var save := get_root().get_node_or_null("SaveGame")
	if save != null:
		_restore(save)
	quit(1)
	return false
