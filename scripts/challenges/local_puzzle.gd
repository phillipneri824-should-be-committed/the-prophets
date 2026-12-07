extends Node2D

const PuzzleStateScript = preload("res://scripts/challenges/puzzle_state.gd")

signal feedback_requested(text: String)

@onready var relays: Array[Area2D] = [$RelayA, $RelayB, $RelayC]
@onready var relay_visuals: Array[ColorRect] = [
	$RelayA/Visual,
	$RelayB/Visual,
	$RelayC/Visual,
]
@onready var progress_label: Label = $ProgressLabel

var _state: RefCounted
var _nearby_relay := -1
var _nearby_relays: Array[int] = []
var _last_hint_level := 0


func _ready() -> void:
	_state = PuzzleStateScript.from_dictionary(RunState.transient.get("puzzle", {}))
	_last_hint_level = _state.hint_level()
	for index in relays.size():
		relays[index].body_entered.connect(_on_relay_body_entered.bind(index))
		relays[index].body_exited.connect(_on_relay_body_exited.bind(index))
	RunState.state_changed.connect(_sync_from_run_state)
	_refresh()


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_sync_from_run_state):
		RunState.state_changed.disconnect(_sync_from_run_state)


func _process(delta: float) -> void:
	_state.advance(delta)
	RunState.transient["puzzle"] = _state.to_dictionary()
	var current_hint: int = _state.hint_level()
	if current_hint > _last_hint_level:
		_last_hint_level = current_hint
		feedback_requested.emit(_state.request_hint().text)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _nearby_relay >= 0:
		_activate_relay(_nearby_relay)
		get_viewport().set_input_as_handled()


func request_hint() -> void:
	var hint: Dictionary = _state.request_hint()
	feedback_requested.emit(str(hint.text))
	_refresh()


func reset_local_puzzle() -> void:
	_state.reset()
	_last_hint_level = 0
	RunState.update_local_puzzle(_state.to_dictionary())
	_refresh()
	feedback_requested.emit("Puzzle reset locally. Checkpoint, HP, demon, and slot progress are unchanged.")


func _activate_relay(index: int) -> void:
	if not _state.activate_switch(index):
		return
	_last_hint_level = _state.hint_level()
	RunState.update_local_puzzle(_state.to_dictionary())
	_refresh()
	feedback_requested.emit(
		"Local circuit complete. The town exit remains open."
		if _state.completed
		else "Relay %d active: %d/3." % [index + 1, _state.progress_count()]
	)


func _sync_from_run_state() -> void:
	_state = PuzzleStateScript.from_dictionary(RunState.transient.get("puzzle", {}))
	_last_hint_level = _state.hint_level()
	_refresh()


func _refresh() -> void:
	for index in relay_visuals.size():
		relay_visuals[index].color = (
			Color(0.25, 0.82, 0.54)
			if _state.progress[index]
			else Color(0.28, 0.31, 0.38)
		)
	progress_label.text = (
		"CIRCUIT COMPLETE\nR resets only this puzzle"
		if _state.completed
		else "LOCAL RELAYS %d/3\nE at relay • H hint • R reset"
		% _state.progress_count()
	)


func _on_relay_body_entered(body: Node, index: int) -> void:
	if body.is_in_group("player"):
		if not _nearby_relays.has(index):
			_nearby_relays.append(index)
		_nearby_relay = index
		relays[index].modulate = Color(1.0, 1.0, 0.65)


func _on_relay_body_exited(body: Node, index: int) -> void:
	if not body.is_in_group("player"):
		return
	_nearby_relays.erase(index)
	_nearby_relay = _nearby_relays.back() if not _nearby_relays.is_empty() else -1
	relays[index].modulate = Color.WHITE
