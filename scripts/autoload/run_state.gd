extends Node

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")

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
var selected_campaign_name: String = ""
var _checkpoint_transient: Dictionary = {}
var _unsafe_states: Array[String] = []
var _registered_safe_save: Dictionary = {}


func _ready() -> void:
	reset_new_run()


func reset_new_run(
	slot_id: int = 0,
	display_name: String = "",
	campaign_id: String = CampaignRegistry.DEFAULT_CAMPAIGN_ID,
) -> void:
	selected_slot_id = slot_id
	selected_slot_name = display_name.strip_edges()
	var campaign := CampaignRegistry.get_campaign(campaign_id)
	if slot_id > 0 and (campaign.is_empty() or not bool(campaign.available)):
		last_error = "Cannot start an unavailable campaign."
		return
	selected_campaign_id = campaign_id if slot_id > 0 else ""
	selected_campaign_name = (
		str(campaign.display_name) if slot_id > 0 else ""
	)
	durable = _initial_durable(campaign_id)
	transient = RunStateLogic.fresh_transient()
	_checkpoint_transient = transient.duplicate(true)
	_unsafe_states.clear()
	current_scene_id = str(campaign.start_scene) if slot_id > 0 else "town"
	pending_spawn = GrayboxConfig.SAFE_SPAWNS.get(current_scene_id, Vector2(96, 272))
	_registered_safe_save = {}
	if selected_slot_id > 0:
		_register_safe_save()
	last_error = ""
	state_changed.emit()


func new_run_save(
	slot_id: int,
	display_name: String,
	campaign_id: String = CampaignRegistry.DEFAULT_CAMPAIGN_ID,
) -> Dictionary:
	var campaign := CampaignRegistry.get_campaign(campaign_id)
	if campaign.is_empty() or not bool(campaign.available):
		return {}
	var start_scene: String = str(campaign.start_scene)
	return SaveSchema.build_save(
		start_scene,
		GrayboxConfig.SAFE_SPAWNS[start_scene],
		_initial_durable(campaign_id),
		slot_id,
		display_name,
		campaign_id,
	)


func select_slot(
	slot_id: int,
	display_name: String,
	campaign_id: String = CampaignRegistry.DEFAULT_CAMPAIGN_ID,
) -> bool:
	if slot_id < 1 or slot_id > SaveSchema.SLOT_COUNT:
		last_error = "Save slot identity is invalid."
		return false
	var campaign := CampaignRegistry.get_campaign(campaign_id)
	if campaign.is_empty() or not bool(campaign.available):
		last_error = "Save campaign is unavailable."
		return false
	selected_slot_id = slot_id
	selected_slot_name = display_name.strip_edges()
	selected_campaign_id = campaign_id
	selected_campaign_name = str(campaign.display_name)
	last_error = ""
	state_changed.emit()
	return true


func clear_selected_slot() -> void:
	selected_slot_id = 0
	selected_slot_name = ""
	selected_campaign_id = ""
	selected_campaign_name = ""
	_unsafe_states.clear()
	_registered_safe_save = {}


func set_safe_boundary(
	scene_id: String,
	checkpoint_id: String,
	spawn: Vector2,
	reset_local_state: bool = true,
) -> Dictionary:
	current_scene_id = scene_id
	pending_spawn = spawn
	durable["checkpoint_id"] = checkpoint_id
	durable["checkpoint_scene"] = scene_id
	durable["checkpoint_position"] = [float(spawn.x), float(spawn.y)]
	if scene_id == "arena":
		durable["arena_arrived"] = true
	if reset_local_state:
		transient = RunStateLogic.fresh_transient()
	_checkpoint_transient = transient.duplicate(true)
	_unsafe_states.erase("transient-only")
	state_changed.emit()
	_register_safe_save()
	return registered_safe_save()


func apply_save(save: Dictionary) -> bool:
	var slot_id := int(save.get("slot_id", 0))
	var display_name: String = str(save.get("display_name", ""))
	var campaign_id: String = str(save.get("campaign_id", ""))
	if not select_slot(slot_id, display_name, campaign_id):
		return false
	current_scene_id = str(save.get("scene_id", "town"))
	pending_spawn = save["spawn_position"]
	durable = save["durable"].duplicate(true)
	transient = RunStateLogic.fresh_transient()
	_checkpoint_transient = transient.duplicate(true)
	clear_unsafe_states()
	_register_safe_save()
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


func registered_safe_save() -> Dictionary:
	return _registered_safe_save.duplicate(true)


func has_registered_safe_boundary() -> bool:
	return not _registered_safe_save.is_empty()


func enter_unsafe_state(reason: String) -> void:
	if reason.is_empty() or _unsafe_states.has(reason):
		return
	_unsafe_states.append(reason)
	state_changed.emit()


func leave_unsafe_state(reason: String) -> void:
	_unsafe_states.erase(reason)
	state_changed.emit()


func clear_unsafe_states() -> void:
	_unsafe_states.clear()
	state_changed.emit()


func has_unsafe_state() -> bool:
	return not _unsafe_states.is_empty()


func unsafe_reason() -> String:
	return str(_unsafe_states[0]) if not _unsafe_states.is_empty() else ""


func is_registered_safe_save(data: Dictionary) -> bool:
	return (
		not _registered_safe_save.is_empty()
		and data == _registered_safe_save
	)


func complete_campaign() -> Dictionary:
	var campaign := CampaignRegistry.get_campaign(selected_campaign_id)
	if campaign.is_empty() or not bool(campaign.available):
		return {"ok": false, "error": "No playable campaign is selected."}
	if selected_slot_id <= 0:
		return {"ok": false, "error": "Select a named save slot before completing."}
	if not bool(durable.get("arena_arrived", false)):
		return {
			"ok": false,
			"error": "Visit the side-scroll proving scene before completing.",
		}
	var completion_scene: String = str(campaign.completion_scene)
	var changed: bool = not bool(durable.get("campaign_completed", false))
	var previous_durable := durable.duplicate(true)
	var previous_scene_id := current_scene_id
	var previous_spawn := pending_spawn
	if changed:
		durable["campaign_completed"] = true
		durable["campaign_state"] = "completed"
		durable["checkpoint_id"] = "campaign-complete"
		durable["checkpoint_scene"] = completion_scene
		durable["checkpoint_position"] = [
			GrayboxConfig.SAFE_SPAWNS[completion_scene].x,
			GrayboxConfig.SAFE_SPAWNS[completion_scene].y,
		]
	current_scene_id = completion_scene
	pending_spawn = GrayboxConfig.SAFE_SPAWNS[completion_scene]
	_checkpoint_transient = transient.duplicate(true)
	_register_safe_save()
	state_changed.emit()
	return {
		"ok": true,
		"changed": changed,
		"save": registered_safe_save(),
		"previous_durable": previous_durable,
		"previous_scene_id": previous_scene_id,
		"previous_spawn": previous_spawn,
		"error": "",
	}


func rollback_campaign_completion(previous: Dictionary) -> void:
	durable = previous["durable"].duplicate(true)
	current_scene_id = str(previous["scene_id"])
	pending_spawn = previous["spawn"]
	_register_safe_save()
	state_changed.emit()


func recover_at_checkpoint() -> void:
	var recovery := RunStateLogic.recover(durable, _checkpoint_transient, transient)
	durable = recovery.durable
	transient = recovery.transient
	_unsafe_states.erase("transient-only")
	current_scene_id = str(durable["checkpoint_scene"])
	var checkpoint: Array = durable["checkpoint_position"]
	pending_spawn = Vector2(float(checkpoint[0]), float(checkpoint[1]))
	state_changed.emit()
	recovery_started.emit()
	TransitionService.request_checkpoint_recovery(current_scene_id, pending_spawn)


func update_local_puzzle(state: Dictionary) -> void:
	transient["puzzle"] = state.duplicate(true)
	enter_unsafe_state("transient-only")
	state_changed.emit()


func reset_local_puzzle() -> Dictionary:
	var fresh: Dictionary = RunStateLogic.fresh_transient()
	var puzzle: Dictionary = fresh["puzzle"]
	transient["puzzle"] = puzzle.duplicate(true)
	state_changed.emit()
	return transient["puzzle"].duplicate(true)


func update_local_combat(player_hp: int, demon_hp: int, protection_remaining: float) -> void:
	transient["player_hp"] = clampi(player_hp, 0, GrayboxConfig.STARTING_HP)
	transient["demon_hp"] = maxi(0, demon_hp)
	transient["protection_remaining"] = maxf(0.0, protection_remaining)
	enter_unsafe_state("transient-only")
	state_changed.emit()


func consume_spawn(default_scene_id: String) -> Vector2:
	var spawn := pending_spawn
	pending_spawn = Vector2.ZERO
	return spawn if spawn != Vector2.ZERO else GrayboxConfig.SAFE_SPAWNS.get(
		default_scene_id, Vector2(96, 272)
	)


func _register_safe_save() -> void:
	var save := build_save()
	_registered_safe_save = {}
	if SaveSchema.validate_save(save).ok:
		_registered_safe_save = save


func _initial_durable(campaign_id: String) -> Dictionary:
	var campaign := CampaignRegistry.get_campaign(campaign_id)
	if campaign.is_empty():
		return {}
	var initial: Dictionary = (campaign.initial_state as Dictionary).duplicate(true)
	var state: String = str(initial.get("state", "active"))
	initial.erase("state")
	initial["campaign_chapter"] = str(campaign.initial_chapter)
	initial["campaign_state"] = state
	initial["campaign_completed"] = false
	return initial
