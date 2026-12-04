extends Node

## Story scene director (story 6.3; EXPERIENCE.md Story scene, F1 steps 3–5, F3). Plays a scene
## written as data, one step at a time, in the town itself: no bars, panels or "Story" tag. Jonah is
## locked from start to end; there is no skip. Lines and replies use the town's DialogueUI (speaker
## bubbles, reply list), God's lines the HeavenBalloon. Nothing it decides is written until the end:
## the picked replies and the script's played_flag are committed to the campaign as it finishes, and
## SaveGame's window-close autosave writes nothing while it plays.
##
## Script shape (game/data/scenes/*.json):
##   {"id": "...", "prophet": "jonah", "chapter": "the_call", "played_flag": "heard_call",
##    "actors": {"neighbour": "World/Neighbour"},      # node paths from the town root
##    "steps": [
##      {"say": "neighbour", "text": "..."},            # a line in the actor's speaker bubble
##      {"face": "jonah", "dir": "up"},                  # up / down / left / right
##      {"emote": "jonah", "mark": "!"},                 # "!" or "?" with a hop, ~0.8 s
##      {"light": "in"},                                 # heaven light, ~0.6 s fade ("in" / "out")
##      {"heaven": "..."},                               # God's line in the heaven balloon
##      {"wait": 0.5},                                   # seconds (pausable)
##      {"ask": "jonah", "remember": "call_reply",       # Jonah's reply list; the picked id is
##       "replies": [{"id": "a", "label": "..."}]},      #   stored under remember at the end
##      {"walk": "jonah", "to": [96, 260]},             # walk there (pausable; 48 px/s, or "speed")
##      {"say": "neighbour", "text": "fallback",        # a line chosen by a reply picked earlier in
##       "text_by_reply": {"key": "call_reply",          #   this scene, or else the stored one
##                         "lines": {"a": "..."}}}],
##    "on_finish": {"active_gate": "joppa",             # applied with the replies at the end: point
##                  "clear_chapter": true}}             #   the arrow, queue the chapter clear (6.4)
## The actor "jonah" (or "player") is the town's Player. clear_chapter sets the campaign flag
## chapter_clear_pending to the script's chapter; the next overworld arrival writes the chapter-clear
## autosave (SaveGame.try_chapter_clear).

signal finished
signal aborted

const Emote := preload("res://scripts/emote.gd")
const DialogueTreeLoader = preload("res://scripts/dialogue_tree_loader.gd")
const REPLY_ACTION_PREFIX := "story_reply:"
const PLAYER_ACTORS := ["jonah", "player"]
const EMOTE_HOP_PX := 4.0
const WALK_SPEED := 48.0
const DIRS := {
	"up": Vector2.UP, "down": Vector2.DOWN, "left": Vector2.LEFT, "right": Vector2.RIGHT,
}

@export var dialogue_path: NodePath = ^"../DialogueUI"
@export var heaven_path: NodePath = ^"../HeavenBalloon"
@export var player_path: NodePath = ^"../Player"

var _token := 0
var _playing := false
var _script: Dictionary = {}
var _step_index := -1
var _step_kind := ""
var _ask_key := ""
## Replies picked so far (remember key -> reply id), committed only when the scene ends.
var _pending_replies: Dictionary = {}
var _emotes: Array[Node] = []
var _locked_player: Node = null
## The actor walking in a "walk" step now (stopped on abort).
var _walker: Node = null


func _ready() -> void:
	var ui := _dialogue()
	if ui != null and ui.has_signal("choice_action"):
		Signal(ui, "choice_action").connect(_on_choice_action)


func _exit_tree() -> void:
	if _playing:
		_playing = false
		SaveGame.set_story_scene_active(false)


func is_playing() -> bool:
	return _playing


## Index of the step playing now (-1 when idle). Test helper.
func current_step() -> int:
	return _step_index if _playing else -1


## "say", "face", "emote", "light", "heaven", "ask", "walk" or "wait" ("" when idle). Test helper.
func step_kind() -> String:
	return _step_kind if _playing else ""


func script_id() -> String:
	return str(_script.get("id", "")) if _playing else ""


func pending_replies() -> Dictionary:
	return _pending_replies.duplicate()


## Play a scene script from its first step to its end. Resolves when it ends or is aborted.
func play(script_data: Dictionary) -> void:
	if _playing:
		push_warning("StoryScene: %s is already playing" % _script.get("id", "?"))
		return
	var steps: Variant = script_data.get("steps", [])
	if typeof(steps) != TYPE_ARRAY or (steps as Array).is_empty():
		push_error("StoryScene: script %s has no steps" % script_data.get("id", "?"))
		return
	_token += 1
	var token := _token
	_playing = true
	_script = script_data
	_pending_replies.clear()
	_ask_key = ""
	SaveGame.set_story_scene_active(true)
	_lock_player()
	for i in (steps as Array).size():
		var step: Variant = (steps as Array)[i]
		if typeof(step) != TYPE_DICTIONARY:
			push_error("StoryScene: step %d of %s is not an object" % [i, script_data.get("id", "?")])
			continue
		_step_index = i
		_step_kind = _kind_of(step)
		await _run_step(step, (steps as Array), i)
		if token != _token:
			return
	_finish()


## Stop now: close the bubble, the balloon and the light, drop the emotes and unlock Jonah. Nothing
## the scene decided is kept (a Continue or Load mid-scene, story 6.3).
func abort() -> void:
	if not _playing:
		return
	_token += 1
	_playing = false
	_step_index = -1
	_step_kind = ""
	_ask_key = ""
	_pending_replies.clear()
	_stop_walk()
	var ui := _dialogue()
	if ui != null and bool(ui.call("is_open")):
		ui.call("close_dialogue")
	var heaven := _heaven()
	if heaven != null:
		heaven.call("abort")
	for chip in _emotes:
		if is_instance_valid(chip):
			chip.queue_free()
	_emotes.clear()
	SaveGame.set_story_scene_active(false)
	_unlock_player()
	aborted.emit()


func _finish() -> void:
	for key in _pending_replies:
		SaveGame.set_campaign_reply(str(key), str(_pending_replies[key]))
	var flag := str(_script.get("played_flag", ""))
	if not flag.is_empty():
		SaveGame.set_campaign_flag(flag, true)
	_apply_on_finish()
	_pending_replies.clear()
	_playing = false
	_step_index = -1
	_step_kind = ""
	_emotes.clear()
	SaveGame.set_story_scene_active(false)
	_unlock_player()
	finished.emit()


## The script's on_finish (story 6.4): where the arrow points next, and a queued chapter clear.
func _apply_on_finish() -> void:
	var on_finish: Variant = _script.get("on_finish", {})
	if typeof(on_finish) != TYPE_DICTIONARY:
		return
	var gate := str((on_finish as Dictionary).get("active_gate", ""))
	if not gate.is_empty():
		SaveGame.set_active_gate(gate)
	if bool((on_finish as Dictionary).get("clear_chapter", false)):
		var chapter := str(_script.get("chapter", ""))
		if not chapter.is_empty():
			SaveGame.set_campaign_flag(SaveGame.CHAPTER_CLEAR_PENDING, chapter)


func _kind_of(step: Dictionary) -> String:
	for kind in ["say", "ask", "face", "emote", "light", "heaven", "walk", "wait"]:
		if step.has(kind):
			return kind
	return ""


func _run_step(step: Dictionary, steps: Array, index: int) -> void:
	match _step_kind:
		"say":
			await _say(step)
		"ask":
			await _ask(step)
		"face":
			var actor := _actor(str(step.get("face", "")))
			var dir: Vector2 = DIRS.get(str(step.get("dir", "")), Vector2.ZERO)
			if actor != null and actor.has_method("face") and dir != Vector2.ZERO:
				actor.call("face", dir)
		"emote":
			await _emote(step)
		"light":
			var heaven := _heaven()
			if heaven != null:
				if str(step.get("light", "")) == "out":
					await heaven.call("light_out")
				else:
					await heaven.call("light_in")
		"heaven":
			await _heaven_line(step, steps, index)
		"walk":
			await _walk(step)
		"wait":
			await create_tween().tween_interval(maxf(0.0, float(step.get("wait", 0.0)))).finished
		_:
			push_error("StoryScene: unknown step %s" % step)


func _say(step: Dictionary) -> void:
	var ui := _dialogue()
	if ui == null:
		return
	var who := str(step.get("say", ""))
	var tree := {
		"start": "line",
		"nodes": {"line": {"speaker": who, "text": _say_text(step), "choices": []}},
	}
	ui.call("open_dialogue", tree, _actor(who), {"farewell": false})
	if not bool(ui.call("is_open")):
		return
	await Signal(ui, "dialogue_closed")


## A say step's line. With text_by_reply, a reply picked earlier in this scene (not yet committed)
## wins; otherwise the stored campaign reply chooses (DialogueTreeLoader.text_for), then "text".
func _say_text(step: Dictionary) -> String:
	var by_reply: Variant = step.get("text_by_reply", null)
	if typeof(by_reply) == TYPE_DICTIONARY:
		var key := str((by_reply as Dictionary).get("key", ""))
		var lines: Variant = (by_reply as Dictionary).get("lines", {})
		if _pending_replies.has(key) and typeof(lines) == TYPE_DICTIONARY:
			var reply := str(_pending_replies[key])
			if (lines as Dictionary).has(reply):
				return str((lines as Dictionary)[reply])
	return DialogueTreeLoader.text_for(step)


func _walk(step: Dictionary) -> void:
	var actor := _actor(str(step.get("walk", "")))
	var to: Variant = step.get("to", [])
	if actor == null or not actor.has_method("walk_to") or typeof(to) != TYPE_ARRAY or (to as Array).size() < 2:
		push_error("StoryScene: bad walk step %s" % step)
		return
	var target := Vector2(float(to[0]), float(to[1]))
	var tween: Tween = actor.call("walk_to", target, float(step.get("speed", WALK_SPEED)))
	_walker = actor
	if tween != null and tween.is_valid():
		await tween.finished
	_walker = null


func _stop_walk() -> void:
	if is_instance_valid(_walker) and _walker.has_method("stop_walk"):
		_walker.call("stop_walk")
	_walker = null


func _ask(step: Dictionary) -> void:
	var ui := _dialogue()
	if ui == null:
		return
	var who := str(step.get("ask", "jonah"))
	var choices: Array = []
	var replies: Variant = step.get("replies", [])
	if typeof(replies) == TYPE_ARRAY:
		for reply in replies:
			if typeof(reply) != TYPE_DICTIONARY:
				continue
			var id := str(reply.get("id", reply.get("label", "")))
			choices.append({
				"label": str(reply.get("label", "…")),
				"action": REPLY_ACTION_PREFIX + id,
				"next": DialogueTreeLoader.END_ID,
			})
	if choices.is_empty():
		push_error("StoryScene: ask step has no replies")
		return
	_ask_key = str(step.get("remember", ""))
	var tree := {"start": "ask", "nodes": {"ask": {"speaker": who, "text": "", "choices": choices}}}
	ui.call("open_dialogue", tree, _actor(who), {"farewell": false})
	if not bool(ui.call("is_open")):
		return
	var token := _token
	await Signal(ui, "dialogue_closed")
	if token == _token:
		_ask_key = ""


func _on_choice_action(action: String) -> void:
	if not _playing or not action.begins_with(REPLY_ACTION_PREFIX) or _ask_key.is_empty():
		return
	_pending_replies[_ask_key] = action.substr(REPLY_ACTION_PREFIX.length())


func _emote(step: Dictionary) -> void:
	var target := _actor(str(step.get("emote", ""))) as Node2D
	if target == null:
		return
	if target.has_method("hop"):
		target.call("hop", EMOTE_HOP_PX)
	var chip: Node2D = Emote.spawn(target, str(step.get("mark", "!")))
	_emotes.append(chip)
	await chip.call("play")
	_emotes.erase(chip)


func _heaven_line(step: Dictionary, steps: Array, index: int) -> void:
	var heaven := _heaven()
	if heaven == null:
		return
	heaven.call("show_line", str(step.get("heaven", "")))
	var token := _token
	await Signal(heaven, "line_closed")
	# Aborted while waiting: a replay owns the balloon now, so leave it alone.
	if token != _token:
		return
	# Back-to-back heaven lines keep the balloon up; anything else takes it down.
	var next_is_heaven := index + 1 < steps.size() and typeof(steps[index + 1]) == TYPE_DICTIONARY \
			and (steps[index + 1] as Dictionary).has("heaven")
	if not next_is_heaven:
		heaven.call("hide_balloon")


func _actor(actor_name: String) -> Node:
	if actor_name.to_lower() in PLAYER_ACTORS:
		return _player()
	var actors: Variant = _script.get("actors", {})
	var path := actor_name
	if typeof(actors) == TYPE_DICTIONARY and (actors as Dictionary).has(actor_name):
		path = str(actors[actor_name])
	var town := get_parent()
	var node := town.get_node_or_null(path) if town != null and not path.is_empty() else null
	if node == null:
		push_error("StoryScene: no actor '%s' (%s)" % [actor_name, path])
	return node


func _lock_player() -> void:
	var player := _player()
	if player != null and player.has_method("set_controls_locked"):
		player.call("set_controls_locked", true)
		_locked_player = player


func _unlock_player() -> void:
	if is_instance_valid(_locked_player) and _locked_player.has_method("set_controls_locked"):
		_locked_player.call("set_controls_locked", false)
	_locked_player = null


func _player() -> Node:
	return get_node_or_null(player_path)


func _dialogue() -> Node:
	return get_node_or_null(dialogue_path)


func _heaven() -> Node:
	return get_node_or_null(heaven_path)
