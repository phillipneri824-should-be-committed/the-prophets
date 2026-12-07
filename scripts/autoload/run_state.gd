extends Node

signal state_changed
signal recovery_started

var durable: Dictionary = {}
var transient: Dictionary = {}
var current_scene_id: String = "town"
var pending_spawn: Vector2 = Vector2.ZERO
var last_error: String = ""
var selected_slot_id: int = 0
var selected_slot_name: String = ""
var selected_campaign_id: String = ""


func _ready() -> void:
	reset_new_run()


func reset_new_run(slot_id: int = 0, display_name: String = "") -> void:
	selected_slot_id = slot_id
	selected_slot_name = display_name.strip_edges()
	selected_campaign_id = (
		SaveSchema.GRAYBOX_CAMPAIGN_ID if slot_id > 0 else ""
	)
	durable = {
		"checkpoint_id": "town-arrival",
		"checkpoint_scene": "town",
		"checkpoint_position": [96.0, 272.0],
		"arena_arrived": false,
	}
	transient = RunStateLogic.FRESH_TRANSIENT.duplicate(true)
	current_scene_id = "town"
	pending_spawn = GrayboxConfig.SAFE_SPAWNS["town"]
	last_error = ""
	state_changed.emit()


func new_run_save(slot_id: int, display_name: String) -> Dictionary:
	return SaveSchema.build_save(
		"town",
		GrayboxConfig.SAFE_SPAWNS["town"],
		{
			"checkpoint_id": "town-arrival",
			"checkpoint_scene": "town",
			"checkpoint_position": [96.0, 272.0],
			"arena_arrived": false,
		},
		slot_id,
		display_name,
		SaveSchema.GRAYBOX_CAMPAIGN_ID,
	)


func select_slot(slot_id: int, display_name: String) -> bool:
	if slot_id < 1 or slot_id > SaveSchema.SLOT_COUNT:
		last_error = "Save slot identity is invalid."
		return false
	selected_slot_id = slot_id
	selected_slot_name = display_name.strip_edges()
	selected_campaign_id = SaveSchema.GRAYBOX_CAMPAIGN_ID
	last_error = ""
	state_changed.emit()
	return true


func clear_selected_slot() -> void:
	selected_slot_id = 0
	selected_slot_name = ""
	selected_campaign_id = ""


func set_safe_boundary(scene_id: String, checkpoint_id: String, spawn: Vector2) -> Dictionary:
	current_scene_id = scene_id
	pending_spawn = spawn
	durable["checkpoint_id"] = checkpoint_id
	durable["checkpoint_scene"] = scene_id
	durable["checkpoint_position"] = [float(spawn.x), float(spawn.y)]
	if scene_id == "arena":
		durable["arena_arrived"] = true
	transient = RunStateLogic.FRESH_TRANSIENT.duplicate(true)
	state_changed.emit()
	return build_save()


func apply_save(save: Dictionary) -> bool:
	var slot_id := int(save.get("slot_id", 0))
	var display_name: String = str(save.get("display_name", ""))
	if not select_slot(slot_id, display_name):
		return false
	current_scene_id = str(save.get("scene_id", "town"))
	pending_spawn = save["spawn_position"]
	durable = save["durable"].duplicate(true)
	transient = RunStateLogic.FRESH_TRANSIENT.duplicate(true)
	last_error = ""
	state_changed.emit()
	return true


func build_save() -> Dictionary:
	return SaveSchema.build_save(
		current_scene_id,
		pending_spawn,
		durable,
		selected_slot_id,
		selected_slot_name,
		selected_campaign_id,
	)


func recover_at_checkpoint() -> void:
	var recovery := RunStateLogic.recover(durable, transient)
	durable = recovery.durable
	transient = recovery.transient
	current_scene_id = str(durable["checkpoint_scene"])
	var checkpoint: Array = durable["checkpoint_position"]
	pending_spawn = Vector2(float(checkpoint[0]), float(checkpoint[1]))
	recovery_started.emit()
	TransitionService.request_checkpoint_recovery(current_scene_id, pending_spawn)


func consume_spawn(default_scene_id: String) -> Vector2:
	var spawn := pending_spawn
	pending_spawn = Vector2.ZERO
	return spawn if spawn != Vector2.ZERO else GrayboxConfig.SAFE_SPAWNS.get(
		default_scene_id, Vector2(96, 272)
	)
