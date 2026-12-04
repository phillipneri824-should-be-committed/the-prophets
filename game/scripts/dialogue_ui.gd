extends CanvasLayer

## Conversations in speaker bubbles (story 6.2; EXPERIENCE.md Speaker bubble, Reply list, F4).
## Each step: the speaker's line types out in a bubble over their head, then ▼, then Jonah's
## replies in his own bubble with "Shalom and farewell" last. Jonah is locked while a chat is open
## and the tree is never paused, so Esc's pause menu freezes the chat where it is.

const DialogueTreeLoader = preload("res://scripts/dialogue_tree_loader.gd")

signal dialogue_closed
signal choice_action(action: String)

enum Phase { NONE, TYPING, LINE_DONE, REPLIES }

const FAREWELL_LABEL := "Shalom and farewell"
## Replies a step may carry besides the farewell (the list holds 2 to 4 options).
const MAX_OWN_REPLIES := 3
const MAX_REPLIES := 4
## Presses this soon after the reply list appears are ignored, so a mashed key picks nothing.
const REPLY_GUARD_SEC := 0.25
## The bubble points at a spot this far above the speaker's origin (their feet).
const HEAD_OFFSET := Vector2(0, -20)
const PLAYER_SPEAKERS := ["jonah", "player"]

## Hub chats end with "Shalom and farewell"; story scenes (6.3) may turn it off.
@export var add_farewell := true

@onready var _line_bubble: Control = %LineBubble
@onready var _reply_bubble: Control = %ReplyBubble

var _open := false
var _tree: Dictionary = {}
var _current_node: String = ""
var _phase := Phase.NONE
var _replies: Array[Dictionary] = []
var _guard_left := 0.0
var _default_speaker: Node2D = null
var _line_speaker: Node2D = null
var _locked_player: Node = null
## add_farewell for the chat open now (open_dialogue's options may turn it off, story 6.3).
var _farewell := true


func _ready() -> void:
	visible = false


func is_open() -> bool:
	return _open


## Open a chat. default_speaker is the speaking Node2D (the NPC) or just a name; the bubble
## anchors on the node, and on Jonah when there is none. options: {"farewell": false} leaves
## "Shalom and farewell" off this chat (story scenes, 6.3).
func open_dialogue(tree: Dictionary, default_speaker: Variant = null, options: Dictionary = {}) -> void:
	if tree.is_empty():
		push_error("DialogueUI: empty tree")
		return
	var start_id := str(tree.get("start", ""))
	if start_id.is_empty() or DialogueTreeLoader.node_for(tree, start_id).is_empty():
		push_error("DialogueUI: invalid start node")
		return
	_tree = tree.duplicate(true)
	_farewell = bool(options.get("farewell", add_farewell))
	_default_speaker = default_speaker as Node2D if default_speaker is Node2D else null
	_open = true
	visible = true
	_lock_player()
	_show_node(start_id)


func close_dialogue() -> void:
	if not _open:
		return
	_open = false
	visible = false
	_tree.clear()
	_current_node = ""
	_phase = Phase.NONE
	_replies.clear()
	_line_bubble.call("hide_bubble")
	_reply_bubble.call("hide_bubble")
	_default_speaker = null
	_line_speaker = null
	_unlock_player()
	dialogue_closed.emit()


func get_current_node_id() -> String:
	return _current_node


## Pick reply `index` of the current step (the farewell counts, last). Skips the pace and the input
## guard: tests and scripted callers use it.
func choose_option_by_index(index: int) -> bool:
	if not _open or index < 0 or index >= _replies.size():
		return false
	_pick(index)
	return true


## Act as one Enter or Space press: finish the line, show the replies, or pick the selected reply.
## Returns false when the press is ignored (closed, or within the reply-list input guard).
func advance() -> bool:
	if not _open:
		return false
	match _phase:
		Phase.TYPING:
			_line_bubble.call("finish_line")
			_phase = Phase.LINE_DONE
			return true
		Phase.LINE_DONE:
			_show_replies()
			return true
		Phase.REPLIES:
			if _guard_left > 0.0:
				return false
			_pick(int(_reply_bubble.call("selected_reply")))
			return true
	return false


func is_typing() -> bool:
	return _open and _phase == Phase.TYPING


func is_line_done() -> bool:
	return _open and _phase == Phase.LINE_DONE


func is_showing_replies() -> bool:
	return _open and _phase == Phase.REPLIES


func reply_labels() -> Array[String]:
	var out: Array[String] = []
	for reply in _replies:
		out.append(str(reply.get("label", "")))
	return out


func selected_reply() -> int:
	return int(_reply_bubble.call("selected_reply")) if _phase == Phase.REPLIES else -1


## The bubble showing now (the speaker's line, or Jonah's replies), in screen pixels.
func bubble_rect() -> Rect2:
	return active_bubble().call("bubble_rect")


func active_bubble() -> Control:
	return _reply_bubble if _phase == Phase.REPLIES else _line_bubble


func line_text() -> String:
	return str(_line_bubble.call("line_text"))


func _process(delta: float) -> void:
	if not _open:
		return
	if _guard_left > 0.0:
		_guard_left = maxf(0.0, _guard_left - delta)
	if _phase == Phase.TYPING and not bool(_line_bubble.call("is_typing")):
		_phase = Phase.LINE_DONE
	_place_bubbles()


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	var accept := event.is_action_pressed("ui_accept") or event.is_action_pressed("interact")
	var up := event.is_action_pressed("ui_up") or event.is_action_pressed("move_up")
	var down := event.is_action_pressed("ui_down") or event.is_action_pressed("move_down")
	if not (accept or up or down):
		return
	get_viewport().set_input_as_handled()
	if event.is_echo():
		return
	if accept:
		advance()
	elif _phase == Phase.REPLIES and _guard_left <= 0.0:
		_reply_bubble.call("move_selection", -1 if up else 1)


func _show_node(node_id: String) -> void:
	_current_node = node_id
	var node := DialogueTreeLoader.node_for(_tree, node_id)
	if node.is_empty():
		push_error("DialogueUI: missing node %s — closing" % node_id)
		close_dialogue()
		return
	var choices: Variant = node.get("choices", [])
	if typeof(choices) != TYPE_ARRAY:
		push_error("DialogueUI: node %s choices is not an array — closing" % node_id)
		close_dialogue()
		return
	_replies = _replies_for(node_id, choices)
	_line_speaker = _speaker_for(node)
	_reply_bubble.call("hide_bubble")
	var text := DialogueTreeLoader.text_for(node)
	# No line: straight to the replies, input guard and all (a story scene's "ask", 6.3).
	if text.is_empty() and not _replies.is_empty():
		_show_replies()
		return
	_line_bubble.call("show_line", text)
	_phase = Phase.TYPING if bool(_line_bubble.call("is_typing")) else Phase.LINE_DONE
	_place_bubbles()


func _replies_for(node_id: String, choices: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for choice in choices:
		if typeof(choice) != TYPE_DICTIONARY:
			continue
		out.append(choice)
	var own_max := MAX_OWN_REPLIES if _farewell else MAX_REPLIES
	if out.size() > own_max:
		push_error("DialogueUI: node %s has %d replies; showing the first %d" % [node_id, out.size(), own_max])
		out.resize(own_max)
	if _farewell:
		out.append({"label": FAREWELL_LABEL, "next": DialogueTreeLoader.END_ID})
	return out


func _show_replies() -> void:
	if _replies.is_empty():
		close_dialogue()
		return
	var labels: Array = []
	for reply in _replies:
		labels.append(str(reply.get("label", "…")))
	_line_bubble.call("hide_bubble")
	_reply_bubble.call("show_replies", labels)
	_phase = Phase.REPLIES
	_guard_left = REPLY_GUARD_SEC
	_place_bubbles()


func _pick(index: int) -> void:
	var reply: Dictionary = _replies[index]
	var label := str(reply.get("label", ""))
	var remember := str(reply.get("remember", ""))
	if not remember.is_empty():
		var value := str(reply.get("id", label))
		SaveGame.set_campaign_reply(remember, value)
	var action := str(reply.get("action", ""))
	if not action.is_empty():
		choice_action.emit(action)
	if not _open:
		return
	var resolved := DialogueTreeLoader.resolve_next(_tree, str(reply.get("next", DialogueTreeLoader.END_ID)))
	if resolved == DialogueTreeLoader.END_ID:
		close_dialogue()
		return
	_show_node(resolved)


func _speaker_for(node: Dictionary) -> Node2D:
	var name_text := str(node.get("speaker", "")).strip_edges()
	if name_text.to_lower() in PLAYER_SPEAKERS:
		return _find_player() as Node2D
	if is_instance_valid(_default_speaker):
		return _default_speaker
	return _find_player() as Node2D


func _place_bubbles() -> void:
	var rect := get_viewport().get_visible_rect()
	if _phase == Phase.REPLIES:
		_reply_bubble.call("place", _anchor_for(_find_player() as Node2D, rect), rect)
	elif _phase != Phase.NONE:
		var speaker := _line_speaker if is_instance_valid(_line_speaker) else null
		_line_bubble.call("place", _anchor_for(speaker, rect), rect)


func _anchor_for(speaker: Node2D, rect: Rect2) -> Vector2:
	if speaker == null or not speaker.is_inside_tree():
		return rect.get_center()
	return speaker.get_global_transform_with_canvas().origin + HEAD_OFFSET


func _lock_player() -> void:
	var player := _find_player()
	if player != null and player.has_method("set_controls_locked"):
		# Already locked by someone else (a story scene): leave it, so close won't unlock him.
		if player.has_method("is_controls_locked") and bool(player.call("is_controls_locked")):
			return
		player.call("set_controls_locked", true)
		_locked_player = player


func _unlock_player() -> void:
	if is_instance_valid(_locked_player) and _locked_player.has_method("set_controls_locked"):
		_locked_player.call("set_controls_locked", false)
	_locked_player = null


func _find_player() -> Node:
	var parent := get_parent()
	if parent != null:
		var sibling := parent.get_node_or_null("Player")
		if sibling != null:
			return sibling
	if not is_inside_tree():
		return null
	var scene := get_tree().current_scene
	if scene != null:
		return scene.get_node_or_null("Player")
	return null
