extends Node2D

const START_DELAY := 0.8
const CALL_SCENE_ID := "jonah_call"

@onready var joppa_gate_label: Label = $JoppaGate/GateLabel
@onready var joppa_gate_visual: ColorRect = $JoppaGate/GateVisual
@onready var story_runner: Node = $StorySceneRunner
@onready var call_marker: Node = $CallMarker

var _boot_token := 0


func _ready() -> void:
	_refresh_departure_gate()
	if not RunState.state_changed.is_connected(_refresh_departure_gate):
		RunState.state_changed.connect(_refresh_departure_gate)
	if str(RunState.durable.get("site", "")) != "gath_hepher":
		SaveService.set_site("gath_hepher")
	if story_runner != null:
		if story_runner.has_signal("scene_finished"):
			story_runner.scene_finished.connect(_on_call_finished)
		if story_runner.has_signal("scene_aborted"):
			story_runner.scene_aborted.connect(_on_call_aborted)
	_boot_token += 1
	_maybe_auto_start_call(_boot_token)


func _exit_tree() -> void:
	_boot_token += 1
	if RunState.state_changed.is_connected(_refresh_departure_gate):
		RunState.state_changed.disconnect(_refresh_departure_gate)


func on_call_reply_complete() -> void:
	_refresh_departure_gate()


func _maybe_auto_start_call(token: int) -> void:
	await get_tree().create_timer(START_DELAY).timeout
	if token != _boot_token or not is_inside_tree():
		return
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	if bool(flags.get("heard_call", false)):
		_refresh_departure_gate()
		return
	if story_runner == null or bool(story_runner.call("is_active")):
		return
	var result: Dictionary = story_runner.call("play", CALL_SCENE_ID)
	if not bool(result.get("ok", false)):
		push_error(str(result.get("error", "Failed to auto-start Jonah call.")))


func _on_call_finished(_scene_id: String) -> void:
	_refresh_departure_gate()
	if call_marker != null and call_marker.has_method("refresh"):
		call_marker.call("refresh")


func _on_call_aborted(_scene_id: String) -> void:
	_refresh_departure_gate()


func _refresh_departure_gate() -> void:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	var open := bool(flags.get("heard_call", false))
	joppa_gate_label.text = "JOPPA →" if open else "GATE CLOSED"
	joppa_gate_visual.color = (
		Color(0.72, 0.5, 0.2, 1.0) if open else Color(0.35, 0.35, 0.4, 1.0)
	)
	if call_marker != null and call_marker.has_method("refresh"):
		call_marker.call("refresh")
