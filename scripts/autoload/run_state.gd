extends Node

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")
const ItemRegistry = preload("res://scripts/data/item_registry.gd")

signal state_changed
signal recovery_started

var durable: Dictionary = {}
var transient: Dictionary = {}
var current_scene_id: String = "town"
var pending_spawn: Vector2 = Vector2.ZERO
var safe_resume_position: Vector2 = Vector2.ZERO
var last_error: String = ""
var selected_slot_id: int = 0
var selected_slot_name: String = ""
var selected_campaign_id: String = ""
var selected_campaign_name: String = ""
var show_graybox_overlays: bool = true
var _checkpoint_transient: Dictionary = {}
## In-session storm checkpoints (CP1, CP2). Never written to disk (D13): a quit before CP3 resumes
## at the disk Safe Resume Point. Cleared whenever a disk boundary is adopted or a save is applied.
var _local_checkpoint: Dictionary = {}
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
	_local_checkpoint = {}
	_unsafe_states.clear()
	current_scene_id = str(campaign.start_scene) if slot_id > 0 else "town"
	pending_spawn = GrayboxConfig.SAFE_SPAWNS.get(current_scene_id, Vector2(96, 272))
	safe_resume_position = pending_spawn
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
	_local_checkpoint = {}


## Records an in-session storm checkpoint (CP1/CP2). The disk Safe Resume Point is untouched.
func set_local_checkpoint(
	checkpoint_id: String,
	scene_id: String,
	spawn: Vector2,
	local_transient: Dictionary,
) -> bool:
	if not GrayboxConfig.SAFE_CHECKPOINTS.has(checkpoint_id):
		return false
	if not (GrayboxConfig.SAFE_CHECKPOINTS[checkpoint_id] as Vector2).is_equal_approx(spawn):
		return false
	if not checkpoint_id.begins_with("%s-" % scene_id):
		return false
	if not GrayboxConfig.is_safe_save_position(scene_id, spawn):
		return false
	_local_checkpoint = {
		"checkpoint_id": checkpoint_id,
		"scene_id": scene_id,
		"spawn": spawn,
		"transient": local_transient.duplicate(true),
	}
	state_changed.emit()
	return true


func local_checkpoint_id() -> String:
	return str(_local_checkpoint.get("checkpoint_id", ""))


func set_safe_boundary(
	scene_id: String,
	checkpoint_id: String,
	spawn: Vector2,
	reset_local_state: bool = true,
) -> Dictionary:
	var candidate := build_safe_boundary_candidate(
		scene_id,
		checkpoint_id,
		spawn,
		reset_local_state,
	)
	_adopt_safe_boundary(candidate)
	_register_safe_save()
	return registered_safe_save()


func build_safe_boundary_candidate(
	scene_id: String,
	checkpoint_id: String,
	spawn: Vector2,
	reset_local_state: bool = true,
) -> Dictionary:
	var candidate_durable := durable.duplicate(true)
	candidate_durable["checkpoint_id"] = checkpoint_id
	candidate_durable["checkpoint_scene"] = scene_id
	candidate_durable["checkpoint_position"] = [float(spawn.x), float(spawn.y)]
	if scene_id == "arena":
		candidate_durable["arena_arrived"] = true
	var candidate_transient: Dictionary = (
		RunStateLogic.fresh_transient()
		if reset_local_state
		else transient.duplicate(true)
	)
	var save := SaveSchema.build_save(
		scene_id,
		spawn,
		candidate_durable,
		selected_slot_id,
		selected_slot_name,
		selected_campaign_id,
	)
	return {
		"ok": true,
		"source_scene_id": current_scene_id,
		"source_pending_spawn": pending_spawn,
		"source_safe_resume_position": safe_resume_position,
		"source_durable": durable.duplicate(true),
		"source_transient": transient.duplicate(true),
		"source_checkpoint_transient": _checkpoint_transient.duplicate(true),
		"source_registered_safe_save": _registered_safe_save.duplicate(true),
		"scene_id": scene_id,
		"checkpoint_id": checkpoint_id,
		"spawn": spawn,
		"reset_local_state": reset_local_state,
		"durable": candidate_durable,
		"transient": candidate_transient,
		"checkpoint_transient": candidate_transient.duplicate(true),
		"save": save,
	}


func validate_safe_boundary_candidate(candidate: Variant) -> Dictionary:
	if not candidate is Dictionary:
		return {"ok": false, "error": "Safe Resume Point candidate is invalid."}
	var data: Dictionary = candidate
	if (
		not data.get("ok", false) is bool
		or not bool(data.get("ok", false))
		or not data.get("source_scene_id") is String
		or not data.get("source_pending_spawn") is Vector2
		or not data.get("source_safe_resume_position") is Vector2
		or not data.get("source_durable") is Dictionary
		or not data.get("source_transient") is Dictionary
		or not data.get("source_checkpoint_transient") is Dictionary
		or not data.get("source_registered_safe_save") is Dictionary
		or not data.get("scene_id") is String
		or not data.get("checkpoint_id") is String
		or not data.get("spawn") is Vector2
		or not data.get("reset_local_state") is bool
		or not data.get("durable") is Dictionary
		or not data.get("transient") is Dictionary
		or not data.get("checkpoint_transient") is Dictionary
		or not data.get("save") is Dictionary
	):
		return {"ok": false, "error": "Safe Resume Point candidate is incomplete."}
	if (
		str(data["source_scene_id"]) != current_scene_id
		or data["source_pending_spawn"] != pending_spawn
		or data["source_safe_resume_position"] != safe_resume_position
		or data["source_durable"] != durable
		or data["source_transient"] != transient
		or data["source_checkpoint_transient"] != _checkpoint_transient
		or data["source_registered_safe_save"] != _registered_safe_save
	):
		return {
			"ok": false,
			"error": "Safe Resume Point candidate is stale; the previous boundary was preserved.",
		}
	var expected_durable: Dictionary = (
		data["source_durable"] as Dictionary
	).duplicate(true)
	expected_durable["checkpoint_id"] = str(data["checkpoint_id"])
	expected_durable["checkpoint_scene"] = str(data["scene_id"])
	expected_durable["checkpoint_position"] = [
		float((data["spawn"] as Vector2).x),
		float((data["spawn"] as Vector2).y),
	]
	if str(data["scene_id"]) == "arena":
		expected_durable["arena_arrived"] = true
	var expected_transient: Dictionary = (
		RunStateLogic.fresh_transient()
		if bool(data["reset_local_state"])
		else (data["source_transient"] as Dictionary).duplicate(true)
	)
	if (
		data["durable"] != expected_durable
		or data["transient"] != expected_transient
		or data["checkpoint_transient"] != expected_transient
	):
		return {
			"ok": false,
			"error": "Safe Resume Point candidate contains unrelated state changes.",
		}
	var save: Dictionary = data["save"]
	var expected := SaveSchema.build_save(
		str(data["scene_id"]),
		data["spawn"],
		data["durable"],
		selected_slot_id,
		selected_slot_name,
		selected_campaign_id,
		str(save.get("last_safe_boundary", "")),
	)
	if save != expected:
		return {
			"ok": false,
			"error": "Safe Resume Point candidate does not match its boundary state.",
		}
	return SaveSchema.validate_save_for_slot(save, selected_slot_id)


func publish_safe_boundary(candidate: Variant) -> Dictionary:
	var validation := validate_safe_boundary_candidate(candidate)
	if not validation.ok:
		return {}
	_adopt_safe_boundary(candidate as Dictionary)
	return registered_safe_save()


func _adopt_safe_boundary(candidate: Dictionary) -> void:
	var data: Dictionary = candidate
	current_scene_id = str(data["scene_id"])
	pending_spawn = data["spawn"]
	safe_resume_position = data["spawn"]
	durable = (data["durable"] as Dictionary).duplicate(true)
	transient = (data["transient"] as Dictionary).duplicate(true)
	_checkpoint_transient = (
		data["checkpoint_transient"] as Dictionary
	).duplicate(true)
	_local_checkpoint = {}
	_unsafe_states.erase("transient-only")
	_registered_safe_save = (data["save"] as Dictionary).duplicate(true)
	state_changed.emit()


func apply_save(save: Dictionary) -> bool:
	var slot_id := int(save.get("slot_id", 0))
	var display_name: String = str(save.get("display_name", ""))
	var campaign_id: String = str(save.get("campaign_id", ""))
	if not select_slot(slot_id, display_name, campaign_id):
		return false
	current_scene_id = str(save.get("scene_id", "town"))
	pending_spawn = save["spawn_position"]
	safe_resume_position = save["spawn_position"]
	durable = save["durable"].duplicate(true)
	transient = RunStateLogic.fresh_transient()
	transient["restore_grace_remaining"] = RunStateLogic.restore_grace_for(current_scene_id)
	_checkpoint_transient = transient.duplicate(true)
	_local_checkpoint = {}
	clear_unsafe_states()
	_register_safe_save()
	last_error = ""
	state_changed.emit()
	return true


func build_save() -> Dictionary:
	return SaveSchema.build_save(
		current_scene_id,
		safe_resume_position,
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


func has_only_unsafe_states(allowed: Array[String]) -> bool:
	for reason in _unsafe_states:
		if not allowed.has(reason):
			return false
	return true


func blocks_player_control() -> bool:
	# transient-only marks live combat/puzzle divergence for save safety.
	# It must not freeze movement or action keys mid-play.
	for reason in _unsafe_states:
		if reason != "transient-only":
			return true
	return false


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
	if not has_required_key(ItemRegistry.REQUIRED_COMPLETION_KEY):
		return {
			"ok": false,
			"error": "Acquire the protected synthetic gate key before completing.",
		}
	var completion_scene: String = str(campaign.completion_scene)
	var changed: bool = not bool(durable.get("campaign_completed", false))
	var previous_durable := durable.duplicate(true)
	var previous_scene_id := current_scene_id
	var previous_spawn := pending_spawn
	var previous_safe_resume_position := safe_resume_position
	var previous_checkpoint_transient := _checkpoint_transient.duplicate(true)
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
	safe_resume_position = pending_spawn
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
		"previous_safe_resume_position": previous_safe_resume_position,
		"previous_checkpoint_transient": previous_checkpoint_transient,
		"error": "",
	}


func rollback_campaign_completion(previous: Dictionary) -> void:
	durable = previous["durable"].duplicate(true)
	current_scene_id = str(previous["scene_id"])
	pending_spawn = previous["spawn"]
	var safe_position: Variant = previous.get("safe_resume_position", previous["spawn"])
	if safe_position is Vector2:
		safe_resume_position = safe_position
	var checkpoint_snapshot: Variant = previous.get(
		"checkpoint_transient",
		_checkpoint_transient,
	)
	if checkpoint_snapshot is Dictionary:
		_checkpoint_transient = (checkpoint_snapshot as Dictionary).duplicate(true)
	_register_safe_save()
	state_changed.emit()


func acquire_item(item_id: String) -> Dictionary:
	return _apply_durable_mutation(RunStateLogic.acquire_item(durable, item_id))


func grant_reward(reward_id: String) -> Dictionary:
	return _apply_durable_mutation(RunStateLogic.grant_reward(durable, reward_id))


func record_story_flag(flag_id: String, value: bool = true) -> Dictionary:
	return _apply_durable_mutation(
		RunStateLogic.record_flag(durable, flag_id, value)
	)


func remember_reply(reply_id: String, choice_id: String) -> Dictionary:
	return _apply_durable_mutation(
		RunStateLogic.remember_reply(durable, reply_id, choice_id)
	)


func set_site(site_id: String) -> Dictionary:
	return _apply_durable_mutation(RunStateLogic.set_site(durable, site_id))


func set_narrative_charge(charge_id: String) -> Dictionary:
	return _apply_durable_mutation(
		RunStateLogic.set_narrative_charge(durable, charge_id)
	)


func set_active_gate(gate: Dictionary) -> Dictionary:
	return _apply_durable_mutation(RunStateLogic.set_active_gate(durable, gate))


func set_chapter(chapter_id: String) -> Dictionary:
	return _apply_durable_mutation(RunStateLogic.set_chapter(durable, chapter_id))


func map_guidance() -> Dictionary:
	var campaign := CampaignRegistry.get_campaign(selected_campaign_id)
	if campaign.is_empty():
		campaign = CampaignRegistry.get_campaign(CampaignRegistry.DEFAULT_CAMPAIGN_ID)
	var guidance: Dictionary = (campaign.get("map_guidance", {}) as Dictionary).duplicate(true)
	var runtime_gate: Variant = durable.get("active_gate", {})
	if runtime_gate is Dictionary and not (runtime_gate as Dictionary).is_empty():
		guidance["active_gate"] = (runtime_gate as Dictionary).duplicate(true)
	return guidance


func has_required_key(item_id: String) -> bool:
	return RunStateLogic.has_item(durable, item_id, "required_key")


func rollback_durable(previous: Dictionary) -> void:
	durable = previous.duplicate(true)
	if not _registered_safe_save.is_empty():
		_registered_safe_save["durable"] = durable.duplicate(true)
	state_changed.emit()


func recover_at_checkpoint() -> void:
	if not _local_checkpoint.is_empty():
		var local := RunStateLogic.local_recovery(_local_checkpoint)
		transient = local.transient
		current_scene_id = str(local.scene_id)
		pending_spawn = local.spawn
		safe_resume_position = pending_spawn
	else:
		var recovery := RunStateLogic.recover(durable, _checkpoint_transient, transient)
		durable = recovery.durable
		transient = recovery.transient
		transient["restore_grace_remaining"] = RunStateLogic.restore_grace_for(
			str(durable["checkpoint_scene"])
		)
		current_scene_id = str(durable["checkpoint_scene"])
		var checkpoint: Array = durable["checkpoint_position"]
		pending_spawn = Vector2(float(checkpoint[0]), float(checkpoint[1]))
		safe_resume_position = pending_spawn
	_unsafe_states.erase("transient-only")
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
	return RunStateLogic.fresh_durable(initial)


func _apply_durable_mutation(mutation: Dictionary) -> Dictionary:
	if not bool(mutation.get("ok", false)):
		return mutation
	var previous_durable := durable.duplicate(true)
	durable = (mutation.durable as Dictionary).duplicate(true)
	if bool(mutation.changed) and not _registered_safe_save.is_empty():
		_registered_safe_save["durable"] = durable.duplicate(true)
	state_changed.emit()
	return {
		"ok": true,
		"changed": bool(mutation.changed),
		"previous_durable": previous_durable,
		"save": registered_safe_save(),
		"error": "",
	}
