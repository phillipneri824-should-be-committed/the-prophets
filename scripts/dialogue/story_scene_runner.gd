class_name StorySceneRunner
extends CanvasLayer

signal scene_finished(scene_id: String)
signal scene_aborted(scene_id: String)
signal step_changed(scene_id: String, step_index: int, step_kind: String)

const SceneCatalogScript = preload("res://scripts/dialogue/scene_catalog.gd")
const EmoteChipScene = preload("res://scenes/ui/emote_chip.tscn")

const PLAYER_ACTORS := ["jonah", "player"]
const DIRS := {
	"up": Vector2.UP,
	"down": Vector2.DOWN,
	"left": Vector2.LEFT,
	"right": Vector2.RIGHT,
}
const WALK_SPEED := 48.0
const JOPPA_GATE := {
	"from_site": "gath_hepher",
	"to_site": "joppa",
	"label": "ACTIVE GATE • WEST EXIT → JOPPA",
}

@onready var panel: Panel = %DialoguePanel
@onready var speaker_label: Label = %Speaker
@onready var body_label: Label = %Body
@onready var prompt_label: Label = %Prompt
@onready var choice_list: ItemList = %ChoiceList
@onready var heaven: Control = %HeavenRoot

var _active := false
var _token := 0
var _script: Dictionary = {}
var _steps: Array = []
var _step_index := -1
var _step_kind := ""
var _pending_replies: Dictionary = {}
var _ask_key := ""
var _awaiting_advance := false
var _awaiting_choice := false
var _choice_options: Array = []
var _choice_focus := 0
var _advance_armed := true
var _owns_dialogue_lock := false
var _emotes: Array[Node] = []
var _walker: Node = null
var _town: Node = null
var _choice_confirmed := false
var _advance_requested := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = true
	panel.visible = false
	choice_list.visible = false
	choice_list.focus_mode = Control.FOCUS_NONE
	if heaven.has_method("abort"):
		heaven.abort()


func is_active() -> bool:
	return _active


func current_dialogue_id() -> String:
	return str(_script.get("id", "")) if _active else ""


func current_page_index() -> int:
	return _step_index if _active else -1


func step_kind() -> String:
	return _step_kind if _active else ""


func pending_replies() -> Dictionary:
	return _pending_replies.duplicate()


func play(scene_id: String) -> Dictionary:
	var script_data := SceneCatalogScript.require_scene(scene_id)
	if script_data.is_empty():
		return {"ok": false, "error": "Unknown story scene ID: %s" % scene_id}
	return play_script(script_data)


func play_script(script_data: Dictionary) -> Dictionary:
	if _active:
		return {"ok": false, "error": "A Story Scene is already active."}
	var steps: Variant = script_data.get("steps", [])
	if typeof(steps) != TYPE_ARRAY or (steps as Array).is_empty():
		return {"ok": false, "error": "Story scene has no steps."}
	_token += 1
	var token := _token
	_active = true
	_script = script_data.duplicate(true)
	_steps = (steps as Array).duplicate(true)
	_step_index = -1
	_step_kind = ""
	_pending_replies.clear()
	_ask_key = ""
	_awaiting_advance = false
	_awaiting_choice = false
	_choice_options = []
	_choice_focus = 0
	_advance_armed = true
	_town = get_parent()
	_set_dialogue_lock(true)
	_lock_player(true)
	_run_script(token)
	return {"ok": true, "error": ""}


func abort() -> void:
	if not _active:
		return
	var finished_id := str(_script.get("id", ""))
	_token += 1
	_stop_walk()
	_clear_emotes()
	_reset_ui()
	_pending_replies.clear()
	_active = false
	_script = {}
	_steps = []
	_step_index = -1
	_step_kind = ""
	_set_dialogue_lock(false)
	_lock_player(false)
	scene_aborted.emit(finished_id)


func _run_script(token: int) -> void:
	for i in _steps.size():
		if token != _token:
			return
		var step: Variant = _steps[i]
		if typeof(step) != TYPE_DICTIONARY:
			push_error("Story Scene step %d is invalid." % i)
			continue
		_step_index = i
		_step_kind = _kind_of(step)
		step_changed.emit(str(_script.get("id", "")), _step_index, _step_kind)
		await _run_step(step as Dictionary, i)
		if token != _token:
			return
	if token == _token:
		_finish()


func _kind_of(step: Dictionary) -> String:
	for kind in ["say", "ask", "face", "emote", "light", "heaven", "walk", "wait"]:
		if step.has(kind):
			return kind
	return ""


func _run_step(step: Dictionary, index: int) -> void:
	match _step_kind:
		"say":
			await _say(step)
		"ask":
			await _ask(step)
		"face":
			_face(step)
		"emote":
			await _emote(step)
		"light":
			await _light(step)
		"heaven":
			await _heaven_line(step, index)
		"walk":
			await _walk(step)
		"wait":
			await get_tree().create_timer(maxf(0.0, float(step.get("wait", 0.0))), true).timeout
		_:
			push_error("Story Scene unknown step: %s" % step)


func _say(step: Dictionary) -> void:
	panel.visible = true
	choice_list.visible = false
	prompt_label.visible = true
	prompt_label.text = "Enter / Space / E — next"
	speaker_label.text = _speaker_label(str(step.get("say", "")))
	body_label.text = _say_text(step)
	_awaiting_advance = true
	_advance_armed = true
	await _wait_for_advance()
	_awaiting_advance = false
	panel.visible = false


func _say_text(step: Dictionary) -> String:
	var by_reply: Variant = step.get("text_by_reply", null)
	if typeof(by_reply) == TYPE_DICTIONARY:
		var key := str((by_reply as Dictionary).get("key", ""))
		var lines: Variant = (by_reply as Dictionary).get("lines", {})
		if _pending_replies.has(key) and typeof(lines) == TYPE_DICTIONARY:
			var reply := str(_pending_replies[key])
			if (lines as Dictionary).has(reply):
				return str((lines as Dictionary)[reply])
		var stored: Dictionary = RunState.durable.get("reply_memory", {})
		if stored.has(key) and typeof(lines) == TYPE_DICTIONARY:
			var stored_reply := str(stored[key])
			if (lines as Dictionary).has(stored_reply):
				return str((lines as Dictionary)[stored_reply])
	return str(step.get("text", ""))


func _ask(step: Dictionary) -> void:
	_choice_options = []
	var replies: Variant = step.get("replies", [])
	if typeof(replies) == TYPE_ARRAY:
		for reply in replies:
			if reply is Dictionary:
				_choice_options.append((reply as Dictionary).duplicate(true))
	if _choice_options.is_empty():
		push_error("Story Scene ask step has no replies.")
		return
	_ask_key = str(step.get("remember", ""))
	_choice_focus = 0
	_awaiting_choice = true
	_advance_armed = true
	panel.visible = true
	speaker_label.text = _speaker_label(str(step.get("ask", "jonah")))
	body_label.text = ""
	_render_choice()
	await _wait_for_choice()
	_awaiting_choice = false
	_ask_key = ""
	panel.visible = false
	choice_list.visible = false


func _face(step: Dictionary) -> void:
	var actor := _actor(str(step.get("face", "")))
	var dir: Vector2 = DIRS.get(str(step.get("dir", "")), Vector2.ZERO)
	if actor != null and actor.has_method("face") and dir != Vector2.ZERO:
		actor.call("face", dir)


func _emote(step: Dictionary) -> void:
	var actor := _actor(str(step.get("emote", ""))) as Node2D
	if actor == null:
		return
	if actor.has_method("hop"):
		actor.call("hop", 4.0)
	var chip: Node2D = EmoteChipScene.instantiate()
	actor.add_child(chip)
	_emotes.append(chip)
	await chip.play(str(step.get("mark", "!")))
	_emotes.erase(chip)


func _light(step: Dictionary) -> void:
	if heaven == null:
		return
	if str(step.get("light", "")) == "out":
		await heaven.light_out()
	else:
		await heaven.light_in()


func _heaven_line(step: Dictionary, index: int) -> void:
	if heaven == null:
		return
	heaven.show_line(str(step.get("heaven", "")))
	_awaiting_advance = true
	_advance_armed = true
	await _wait_for_advance()
	_awaiting_advance = false
	var next_is_heaven := (
		index + 1 < _steps.size()
		and typeof(_steps[index + 1]) == TYPE_DICTIONARY
		and (_steps[index + 1] as Dictionary).has("heaven")
	)
	if not next_is_heaven:
		heaven.hide_balloon()


func _walk(step: Dictionary) -> void:
	var actor := _actor(str(step.get("walk", "")))
	var to: Variant = step.get("to", [])
	if (
		actor == null
		or not actor.has_method("walk_to")
		or typeof(to) != TYPE_ARRAY
		or (to as Array).size() < 2
	):
		push_error("Story Scene bad walk step: %s" % step)
		return
	var target := Vector2(float(to[0]), float(to[1]))
	var speed := float(step.get("speed", WALK_SPEED))
	_walker = actor
	var tween: Tween = actor.call("walk_to", target, speed)
	if tween != null and tween.is_valid():
		await tween.finished
	_walker = null


func _finish() -> void:
	_commit_finish_state()
	var finished_id := str(_script.get("id", ""))
	_reset_ui()
	_clear_emotes()
	_active = false
	_script = {}
	_steps = []
	_step_index = -1
	_step_kind = ""
	_pending_replies.clear()
	_set_dialogue_lock(false)
	_lock_player(false)
	scene_finished.emit(finished_id)


func _commit_finish_state() -> void:
	_commit_while_unlocked(
		func() -> Dictionary:
			var ok := true
			for key in _pending_replies:
				var remembered := SaveService.remember_reply(
					str(key),
					str(_pending_replies[key]),
				)
				ok = ok and bool(remembered.get("ok", false))
			var flag := str(_script.get("played_flag", ""))
			if not flag.is_empty():
				var flagged := SaveService.record_story_flag(flag, true)
				ok = ok and bool(flagged.get("ok", false))
			var on_finish: Variant = _script.get("on_finish", {})
			if typeof(on_finish) == TYPE_DICTIONARY:
				var finish: Dictionary = on_finish
				var charge := str(finish.get("narrative_charge", ""))
				if not charge.is_empty():
					var charged := SaveService.set_narrative_charge(charge)
					ok = ok and bool(charged.get("ok", false))
				var gate: Variant = finish.get("active_gate", {})
				if typeof(gate) == TYPE_DICTIONARY and not (gate as Dictionary).is_empty():
					var gated := SaveService.set_active_gate(gate)
					ok = ok and bool(gated.get("ok", false))
				elif typeof(gate) == TYPE_STRING and not str(gate).is_empty():
					var named := JOPPA_GATE.duplicate(true)
					named["to_site"] = str(gate)
					var gated_named := SaveService.set_active_gate(named)
					ok = ok and bool(gated_named.get("ok", false))
				var reward := str(finish.get("reward", ""))
				if not reward.is_empty():
					var granted := SaveService.grant_reward(reward)
					ok = ok and bool(granted.get("ok", false))
				if bool(finish.get("clear_chapter", false)):
					var chapter := str(_script.get("chapter", ""))
					if not chapter.is_empty():
						var pending := SaveService.record_story_flag(
							"chapter_clear_pending_%s" % chapter,
							true,
						)
						ok = ok and bool(pending.get("ok", false))
			return {"ok": ok, "changed": true, "error": ""}
	)


func _commit_while_unlocked(action: Callable) -> Dictionary:
	var held_lock := _owns_dialogue_lock
	if held_lock:
		RunState.leave_unsafe_state("dialogue")
		_owns_dialogue_lock = false
	var result: Dictionary = action.call()
	if _active:
		RunState.transient["dialogue_active"] = true
		if held_lock:
			RunState.enter_unsafe_state("dialogue")
			_owns_dialogue_lock = true
		RunState.state_changed.emit()
	return result


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if get_tree().paused:
		return
	if event.is_action_pressed("pause"):
		return
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed:
		_advance_armed = true
		return
	if key_event.echo:
		get_viewport().set_input_as_handled()
		return
	if _awaiting_choice:
		_handle_choice_input(key_event)
		get_viewport().set_input_as_handled()
		return
	if _awaiting_advance and _advance_armed and _is_advance_key(key_event):
		_advance_armed = false
		_signal_advance()
		get_viewport().set_input_as_handled()


func _handle_choice_input(key_event: InputEventKey) -> void:
	match key_event.keycode:
		KEY_UP, KEY_W:
			_move_choice_focus(-1)
		KEY_DOWN, KEY_S:
			_move_choice_focus(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
			if _advance_armed:
				_advance_armed = false
				_confirm_choice()
		_:
			pass


func _is_advance_key(key_event: InputEventKey) -> bool:
	return key_event.keycode in [
		KEY_ENTER,
		KEY_KP_ENTER,
		KEY_SPACE,
		KEY_E,
		KEY_Z,
		KEY_F,
	]


func _move_choice_focus(delta: int) -> void:
	if _choice_options.is_empty():
		return
	_choice_focus = wrapi(_choice_focus + delta, 0, _choice_options.size())
	_render_choice()


func _confirm_choice() -> void:
	if not _awaiting_choice or _choice_options.is_empty():
		return
	var option: Dictionary = _choice_options[_choice_focus]
	var choice_id := str(option.get("id", ""))
	if _ask_key.is_empty() or choice_id.is_empty():
		push_error("Story Scene choice is incomplete.")
		return
	# Store only in pending memory until scene finish (prototype rule).
	_pending_replies[_ask_key] = choice_id
	_choice_confirmed = true


func _wait_for_advance() -> void:
	_advance_requested = false
	while _active and not _advance_requested:
		await get_tree().process_frame


func _signal_advance() -> void:
	_advance_requested = true


func _wait_for_choice() -> void:
	_choice_confirmed = false
	while _active and not _choice_confirmed:
		await get_tree().process_frame


func _render_choice() -> void:
	choice_list.clear()
	choice_list.visible = true
	prompt_label.visible = true
	prompt_label.text = "Up/Down focus • Enter confirms"
	for index in range(_choice_options.size()):
		var option: Dictionary = _choice_options[index]
		var prefix := ">" if index == _choice_focus else " "
		choice_list.add_item("%s %s" % [prefix, str(option.get("label", ""))])
	if _choice_options.size() > 0:
		choice_list.select(_choice_focus)


func _actor(actor_name: String) -> Node:
	if actor_name.to_lower() in PLAYER_ACTORS:
		return _player()
	var actors: Variant = _script.get("actors", {})
	var path := actor_name
	if typeof(actors) == TYPE_DICTIONARY and (actors as Dictionary).has(actor_name):
		path = str(actors[actor_name])
	if _town == null:
		_town = get_parent()
	var node := _town.get_node_or_null(path) if _town != null and not path.is_empty() else null
	if node == null:
		push_error("Story Scene missing actor '%s' (%s)" % [actor_name, path])
	return node


func _player() -> Node:
	if _town == null:
		_town = get_parent()
	return _town.get_node_or_null("Player") if _town != null else null


func _speaker_label(who: String) -> String:
	match who.to_lower():
		"neighbour", "neighbor":
			return "Neighbour"
		"jonah", "player":
			return "Jonah"
		_:
			return who.capitalize()


func _lock_player(locked: bool) -> void:
	var player := _player()
	if player != null and player.has_method("set_controls_locked"):
		player.call("set_controls_locked", locked)


func _set_dialogue_lock(active: bool) -> void:
	if active:
		RunState.transient["dialogue_active"] = true
		if not _owns_dialogue_lock:
			RunState.enter_unsafe_state("dialogue")
			_owns_dialogue_lock = true
		RunState.state_changed.emit()
		return
	RunState.transient["dialogue_active"] = false
	if _owns_dialogue_lock:
		RunState.leave_unsafe_state("dialogue")
		_owns_dialogue_lock = false
	RunState.state_changed.emit()


func _stop_walk() -> void:
	if is_instance_valid(_walker) and _walker.has_method("stop_walk"):
		_walker.call("stop_walk")
	_walker = null


func _clear_emotes() -> void:
	for chip in _emotes:
		if is_instance_valid(chip):
			chip.queue_free()
	_emotes.clear()


func _reset_ui() -> void:
	panel.visible = false
	choice_list.visible = false
	if heaven != null and heaven.has_method("abort"):
		heaven.abort()


# Compatibility helpers used by earlier tests.
func _advance_page() -> void:
	if _awaiting_advance:
		_signal_advance()
