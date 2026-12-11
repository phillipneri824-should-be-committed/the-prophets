extends Node2D

const VillageRoutes := preload("res://scripts/campaigns/jonah/village_routes.gd")
const START_DELAY := 0.8
const CALL_SCENE_ID := "jonah_call"
const AID_SCENE_ID := "gath_hepher_sheep_aid"
const VILLAGE_BOUNDS := GrayboxConfig.GATH_HEPHER_BOUNDS
const BOARDING_GATE := {
	"from_site": "overworld",
	"to_site": "joppa",
	"label": "ACTIVE GATE • JOPPA HARBOR (BOARDING)",
}

@onready var joppa_gate_label: Label = $JoppaGate/GateLabel
@onready var joppa_gate_visual: CanvasItem = $JoppaGate/GateVisual
@onready var joppa_exit_trigger: Area2D = $JoppaGate/ExitTrigger
@onready var story_runner: Node = $StorySceneRunner
@onready var call_marker: Node = $CallMarker
@onready var stuck_sheep: Node = $StuckSheep

var _boot_token := 0
var _departing := false


func _ready() -> void:
	_apply_camera_bounds()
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
	if joppa_exit_trigger != null and not joppa_exit_trigger.body_entered.is_connected(_on_west_gate_entered):
		joppa_exit_trigger.body_entered.connect(_on_west_gate_entered)
	if stuck_sheep != null and stuck_sheep.has_signal("aid_requested"):
		if not stuck_sheep.aid_requested.is_connected(_on_aid_requested):
			stuck_sheep.aid_requested.connect(_on_aid_requested)
	_boot_token += 1
	_bind_village_routines()
	_maybe_auto_start_call(_boot_token)


## Ambient villager routines (spec-village-npc-routines): one routing table over the ground's path
## cells, shared by every villager in this village.
func _bind_village_routines() -> void:
	var ground := get_node_or_null("Ground")
	if ground == null:
		return
	# Jonah's house is not part of the ambient village: no visits, no homes.
	var buildings: Array = []
	for building in _village_nodes("village_house") + _village_nodes("village_shop"):
		if not (building as Node).is_in_group("jonahs_house"):
			buildings.append(building)
	var routes := VillageRoutes.new(ground, buildings)
	for villager in _village_nodes("village_villager"):
		villager.call("bind_routes", routes)


func _village_nodes(group: String) -> Array:
	var found: Array = []
	for node in get_tree().get_nodes_in_group(group):
		if is_ancestor_of(node):
			found.append(node)
	return found


## Village footprint (spec-gath-hepher-village-layout): 60 x 34 cells, 960 x 544 px. The player's
## camera defaults to the 640 x 360 graybox box, so the hub widens its limits to match the ground.
func _apply_camera_bounds() -> void:
	var camera := get_node_or_null("Player/Camera2D") as Camera2D
	if camera == null:
		return
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = VILLAGE_BOUNDS.x
	camera.limit_bottom = VILLAGE_BOUNDS.y


func _exit_tree() -> void:
	_boot_token += 1
	if RunState.state_changed.is_connected(_refresh_departure_gate):
		RunState.state_changed.disconnect(_refresh_departure_gate)


func on_call_reply_complete() -> void:
	_refresh_departure_gate()


func trigger_west_gate_departure() -> Dictionary:
	if _departing:
		return {"ok": false, "cleared": false, "error": "Departure already in progress."}
	if bool(RunState.transient.get("dialogue_active", false)):
		return {"ok": false, "cleared": false, "error": "Cannot depart during dialogue."}
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	if not bool(flags.get("heard_call", false)):
		return {"ok": false, "cleared": false, "error": "The west gate is closed before the call."}
	_departing = true
	var cleared_now := false
	if bool(flags.get("chapter_clear_pending_the_call", false)):
		SaveService.record_story_flag("cleared_the_call", true)
		SaveService.record_story_flag("chapter_clear_pending_the_call", false)
		SaveService.set_chapter("joppa_boarding")
		SaveService.set_active_gate(BOARDING_GATE)
		cleared_now = true
	var moved: bool = TransitionService.request(
		"overworld",
		WorldMap.return_spawn("gath_hepher"),
		true,
	)
	if not moved:
		_departing = false
		return {"ok": false, "cleared": cleared_now, "error": "Transition refused."}
	return {"ok": true, "cleared": cleared_now, "error": ""}


func _on_west_gate_entered(body: Node) -> void:
	if body == null or body.name != "Player":
		return
	trigger_west_gate_departure()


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


## The optional sheep aid (story 2.2). Offered only after the call, and only until it is done.
## Ignoring it changes nothing: the west gate and departure stay open.
func _on_aid_requested(_animal: Node) -> void:
	if story_runner == null or bool(story_runner.call("is_active")):
		return
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	if not bool(flags.get("heard_call", false)) or bool(flags.get("aided_sheep", false)):
		return
	var result: Dictionary = story_runner.call("play", AID_SCENE_ID)
	if not bool(result.get("ok", false)):
		push_error(str(result.get("error", "Failed to start the sheep aid.")))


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
	# The gate sprite is dimmed while the departure is closed (the call is not heard yet).
	joppa_gate_visual.modulate = Color.WHITE if open else Color(0.5, 0.5, 0.56, 1.0)
	if call_marker != null and call_marker.has_method("refresh"):
		call_marker.call("refresh")
