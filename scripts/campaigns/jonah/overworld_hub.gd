extends Node2D

@onready var gate_arrow_label: Label = $GateArrowHud/ArrowLabel
@onready var gath_portal: Area2D = $GathHepherPortal
@onready var joppa_marker: Area2D = $JoppaHarbor

var _entering := false


func _ready() -> void:
	if str(RunState.durable.get("site", "")) != "overworld":
		SaveService.set_site("overworld")
	_refresh_gate_arrow()
	if not RunState.state_changed.is_connected(_refresh_gate_arrow):
		RunState.state_changed.connect(_refresh_gate_arrow)
	if gath_portal != null and not gath_portal.body_entered.is_connected(_on_gath_portal_entered):
		gath_portal.body_entered.connect(_on_gath_portal_entered)


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_refresh_gate_arrow):
		RunState.state_changed.disconnect(_refresh_gate_arrow)


func active_gate_target_site() -> String:
	var gate: Dictionary = RunState.map_guidance().get("active_gate", {})
	return str(gate.get("to_site", ""))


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


func _on_gath_portal_entered(body: Node) -> void:
	if body == null or body.name != "Player":
		return
	enter_gath_hepher()


func _refresh_gate_arrow() -> void:
	var gate: Dictionary = RunState.map_guidance().get("active_gate", {})
	var label := str(gate.get("label", "ACTIVE GATE • JOPPA HARBOR (BOARDING)"))
	if gate_arrow_label != null:
		gate_arrow_label.text = "← %s" % label
