extends Node2D

## The Near East overworld for the Jonah campaign (story 2.3, whole map). The map (Map) paints the
## whole Near East and builds every registry site with its portal (scripts/map/near_east_map.gd);
## this hub places the player on the map, bounds the camera, and points the gate arrow at the
## campaign's active gate. Gath-hepher is entered through its registry portal like any site.

@onready var player: CharacterBody2D = $Player
@onready var map: Node2D = $Map
@onready var gate_arrow: CanvasLayer = $GateArrowHud
@onready var gate_arrow_label: Label = $GateArrowHud/ArrowLabel

var _entering := false


func _ready() -> void:
	if str(RunState.durable.get("site", "")) != "overworld":
		SaveService.set_site("overworld")
	# The player's body spawns at the arrival spawn (top_down_player.gd); keep it on open ground.
	player.global_position = WorldMap.safe_position(player.global_position)
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		var bounds := WorldMap.bounds_px()
		camera.limit_left = int(bounds.position.x)
		camera.limit_top = int(bounds.position.y)
		camera.limit_right = int(bounds.end.x)
		camera.limit_bottom = int(bounds.end.y)
	_refresh_gate_arrow()
	point_gate_arrow()
	if not RunState.state_changed.is_connected(_on_state_changed):
		RunState.state_changed.connect(_on_state_changed)


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_on_state_changed):
		RunState.state_changed.disconnect(_on_state_changed)


func _on_state_changed() -> void:
	_refresh_gate_arrow()
	point_gate_arrow()


func active_gate_target_site() -> String:
	var gate: Dictionary = RunState.map_guidance().get("active_gate", {})
	return str(gate.get("to_site", ""))


## The active gate's site node (Map/Sites/<PascalId>), or null when the gate is not on the map
## (the call place is inside Gath-hepher, not a site).
func active_gate_node() -> Node2D:
	return map.call("site_node", active_gate_target_site()) as Node2D


func point_gate_arrow() -> void:
	gate_arrow.call("set_gate_target", active_gate_node())


## Enter Gath-hepher directly (its registry portal does the same when the player steps in).
func enter_gath_hepher() -> Dictionary:
	if _entering:
		return {"ok": false, "error": "Already entering Gath-hepher."}
	_entering = true
	var moved: bool = TransitionService.request(
		"gath_hepher",
		GrayboxConfig.SAFE_SPAWNS["gath_hepher"],
		true,
	)
	if not moved:
		_entering = false
		return {"ok": false, "error": "Transition refused."}
	return {"ok": true, "error": ""}


func _refresh_gate_arrow() -> void:
	var gate: Dictionary = RunState.map_guidance().get("active_gate", {})
	var label := str(gate.get("label", "ACTIVE GATE"))
	if gate_arrow_label != null:
		gate_arrow_label.text = "← %s" % label
