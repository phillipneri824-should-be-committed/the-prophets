class_name SaveSchema
extends RefCounted

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")
const ItemRegistry = preload("res://scripts/data/item_registry.gd")

const SCHEMA_VERSION := 3
const LEGACY_SCHEMA_VERSION := 2
## 2: the 16 px prototype baseline (decision-2026-12-10-16px-baseline). Overworld positions saved
## at 32 px are not valid in this layout, so they are refused rather than misread.
const WORLD_LAYOUT_VERSION := 2
const SLOT_COUNT := 5
const MAX_DISPLAY_NAME_LENGTH := 24
const WORLD_UNIT := "authored-pixel"
const GRAYBOX_CAMPAIGN_ID := CampaignRegistry.DEFAULT_CAMPAIGN_ID
const REQUIRED_DURABLE_FIELDS := [
	"checkpoint_id",
	"checkpoint_scene",
	"checkpoint_position",
]
const LEGACY_REHOME_ANCHORS := {
	"town-arrival": "town",
	"town:start": "town",
	"arena-arrival": "arena",
	"arena:entry": "arena",
	"arena-checkpoint": "arena",
	"campaign-complete": "complete",
	"gath_hepher-arrival": "gath_hepher",
}


static func build_save(
	scene_id: String,
	spawn: Vector2,
	durable: Dictionary,
	slot_id: int = 1,
	display_name: String = "Graybox Run",
	campaign_id: String = GRAYBOX_CAMPAIGN_ID,
	last_safe_boundary: String = "",
) -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"world_layout_version": WORLD_LAYOUT_VERSION,
		"slot_id": slot_id,
		"display_name": display_name.strip_edges(),
		"campaign_id": campaign_id,
		"saved_scene": scene_id,
		"last_safe_boundary": (
			last_safe_boundary
			if not last_safe_boundary.is_empty()
			else Time.get_datetime_string_from_system(true)
		),
		"world_unit": WORLD_UNIT,
		"scene_id": scene_id,
		"spawn_position": [float(spawn.x), float(spawn.y)],
		"durable": durable.duplicate(true),
	}


static func validate_display_name(value: Variant) -> Dictionary:
	if not value is String:
		return _failure("Enter a name for this save slot.")
	var name: String = str(value).strip_edges()
	if name.is_empty():
		return _failure("Enter a name for this save slot.")
	if name.length() > MAX_DISPLAY_NAME_LENGTH:
		return _failure(
			"Save names must be %d characters or fewer." % MAX_DISPLAY_NAME_LENGTH
		)
	return {"ok": true, "error": "", "name": name}


static func validate_save(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Save data is not an object.")
	var save: Dictionary = data
	if save.get("schema_version") != SCHEMA_VERSION:
		return _failure("Save schema version is not supported.")
	if save.get("world_layout_version") != WORLD_LAYOUT_VERSION:
		return _failure("Save world-layout version is not supported.")
	var slot_value: Variant = save.get("slot_id")
	if not slot_value is int and not slot_value is float:
		return _failure("Save slot identity is not an integer.")
	var numeric_slot_id: float = float(slot_value)
	if not is_equal_approx(numeric_slot_id, floorf(numeric_slot_id)):
		return _failure("Save slot identity is not an integer.")
	var slot_id := int(numeric_slot_id)
	if slot_id < 1 or slot_id > SLOT_COUNT:
		return _failure("Save slot identity is invalid.")
	var name_result := validate_display_name(save.get("display_name"))
	if not name_result.ok:
		return name_result
	var campaign_id: String = str(save.get("campaign_id", ""))
	var campaign := CampaignRegistry.get_campaign(campaign_id)
	if campaign.is_empty():
		return _failure("Save campaign is unknown and was preserved.")
	if not bool(campaign.available):
		return _failure("Save campaign is unavailable.")
	var timestamp_value: Variant = save.get("last_safe_boundary")
	if not timestamp_value is String:
		return _failure("Save safe-boundary timestamp is invalid.")
	var timestamp: String = timestamp_value
	if not _is_valid_timestamp(timestamp):
		return _failure("Save safe-boundary timestamp is invalid.")
	if save.get("world_unit") != WORLD_UNIT:
		return _failure("Save world-unit convention does not match.")

	var scene_id: String = str(save.get("scene_id", ""))
	if not CampaignRegistry.is_campaign_scene(campaign_id, scene_id):
		return _failure("Save scene is not playable.")
	if str(save.get("saved_scene", "")) != scene_id:
		return _failure("Saved scene metadata does not match the safe state.")
	var spawn_result := _validate_position(save.get("spawn_position"), scene_id)
	if not spawn_result.ok:
		return spawn_result

	var durable: Variant = save.get("durable")
	if not durable is Dictionary:
		return _failure("Save durable state is missing.")
	var durable_data: Dictionary = durable
	for field in REQUIRED_DURABLE_FIELDS:
		if not durable_data.has(field):
			return _failure("Save checkpoint is incomplete.")
	var checkpoint_id: String = str(durable_data.get("checkpoint_id", ""))
	var checkpoint_scene: String = str(durable_data.get("checkpoint_scene", ""))
	if (
		checkpoint_id.is_empty()
		or not CampaignRegistry.is_campaign_scene(campaign_id, checkpoint_scene)
	):
		return _failure("Save checkpoint identity is invalid.")
	var checkpoint_result := _validate_position(
		durable_data.get("checkpoint_position"), checkpoint_scene
	)
	if not checkpoint_result.ok:
		return checkpoint_result
	var registered_checkpoint := _registered_checkpoint(
		checkpoint_id,
		checkpoint_scene,
		checkpoint_result.position,
	)
	if not registered_checkpoint.ok:
		return registered_checkpoint
	if scene_id != checkpoint_scene or not spawn_result.position.is_equal_approx(
		checkpoint_result.position
	):
		return _failure("Save scene and spawn do not match its registered checkpoint.")
	var normalized_durable := durable_data.duplicate(true)
	var durable_result := _validate_durable_state(normalized_durable)
	if not durable_result.ok:
		return durable_result
	normalized_durable = durable_result.durable
	if normalized_durable.has("campaign_completed"):
		if not normalized_durable.campaign_completed is bool:
			return _failure("Save campaign-completion state is invalid.")
	else:
		normalized_durable["campaign_completed"] = false
	normalized_durable["campaign_chapter"] = str(
		normalized_durable.get(
			"campaign_chapter",
			campaign.initial_chapter,
		)
	)
	normalized_durable["campaign_state"] = str(
		normalized_durable.get(
			"campaign_state",
			campaign.initial_state.state,
		)
	)
	if normalized_durable.campaign_chapter.is_empty():
		return _failure("Save campaign chapter is invalid.")
	if normalized_durable.campaign_state.is_empty():
		return _failure("Save campaign state is invalid.")
	var completed: bool = bool(normalized_durable.campaign_completed)
	if completed != (scene_id == str(campaign.completion_scene)):
		return _failure("Save campaign-completion scene state is inconsistent.")
	var arena_arrived: Variant = normalized_durable.get("arena_arrived", false)
	if completed and (
		not arena_arrived is bool
		or not bool(arena_arrived)
	):
		return _failure("Completed Campaign save is missing its arena prerequisite.")

	return {
		"ok": true,
		"error": "",
		"slot_id": slot_id,
		"display_name": name_result.name,
		"campaign_id": campaign_id,
		"saved_scene": scene_id,
		"last_safe_boundary": timestamp,
		"scene_id": scene_id,
		"spawn_position": spawn_result.position,
		"durable": normalized_durable,
		"campaign_completed": completed,
		"campaign_display_name": str(campaign.display_name),
	}


static func resolve_save(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Save data is not an object.")
	var source: Dictionary = data
	if source.get("schema_version") == SCHEMA_VERSION:
		var rehomed := _rehome_overworld(source)
		var current := validate_save(rehomed)
		current["migrated"] = rehomed != source
		current["data"] = rehomed.duplicate(true) if current.ok else {}
		return current
	if source.get("schema_version") != LEGACY_SCHEMA_VERSION:
		return _failure("Save schema version is not supported.")
	var legacy_layout: Variant = source.get("world_layout_version")
	if legacy_layout != null and legacy_layout != 0:
		return _failure("Save world-layout version is not supported for migration.")
	var legacy_durable: Variant = source.get("durable")
	if not legacy_durable is Dictionary:
		return _failure("Legacy save checkpoint is missing and cannot be re-homed.")
	var durable: Dictionary = legacy_durable
	var checkpoint_id: String = str(durable.get("checkpoint_id", ""))
	if not LEGACY_REHOME_ANCHORS.has(checkpoint_id):
		return _failure(
			"Legacy save has no identifier-safe Safe Resume Point and was preserved."
		)
	var scene_id: String = str(LEGACY_REHOME_ANCHORS[checkpoint_id])
	var spawn: Vector2 = (
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"]
		if checkpoint_id == "arena-checkpoint"
		else GrayboxConfig.SAFE_SPAWNS[scene_id] as Vector2
	)
	var migrated := source.duplicate(true)
	migrated["schema_version"] = SCHEMA_VERSION
	migrated["world_layout_version"] = WORLD_LAYOUT_VERSION
	migrated["scene_id"] = scene_id
	migrated["saved_scene"] = scene_id
	migrated["spawn_position"] = [spawn.x, spawn.y]
	durable = migrated["durable"].duplicate(true)
	durable["checkpoint_id"] = checkpoint_id
	durable["checkpoint_scene"] = scene_id
	durable["checkpoint_position"] = [spawn.x, spawn.y]
	var legacy_arena_arrived: Variant = durable.get("arena_arrived")
	if (
		checkpoint_id == "campaign-complete"
		and durable.get("campaign_completed") == true
		and (legacy_arena_arrived == null or legacy_arena_arrived is bool)
	):
		# Legacy completion already required the arena visit.
		durable["arena_arrived"] = true
	migrated["durable"] = durable
	var validated := validate_save(migrated)
	if not validated.ok:
		return {
			"ok": false,
			"error": "Legacy save could not be migrated: %s" % str(validated.error),
		}
	validated["migrated"] = true
	validated["data"] = migrated
	return validated


static func validate_save_for_slot(data: Variant, expected_slot_id: int) -> Dictionary:
	var result := validate_save(data)
	if result.ok and int(result.slot_id) != expected_slot_id:
		return _failure("Save record does not belong to slot %d." % expected_slot_id)
	return result


## The overworld is the whole Near East map (story 2.3). Overworld saves from the greybox overworld
## (positions outside the map's site spawns) are re-homed to Joppa's return spawn on load, with the
## checkpoint moved onto the overworld too; the rest of the durable state is kept as it was.
static func _rehome_overworld(source: Dictionary) -> Dictionary:
	if str(source.get("scene_id", "")) != "overworld":
		return source
	var spawn: Variant = _as_vector(source.get("spawn_position"))
	if spawn is Vector2 and GrayboxConfig.is_safe_save_position("overworld", spawn):
		return source
	var home := GrayboxConfig.SAFE_SPAWNS["overworld"] as Vector2
	var rehomed := source.duplicate(true)
	rehomed["spawn_position"] = [home.x, home.y]
	# A save's checkpoint is on the same scene as the save, so the checkpoint moves with it.
	var durable_value: Variant = rehomed.get("durable")
	if durable_value is Dictionary:
		var durable: Dictionary = durable_value.duplicate(true)
		durable["checkpoint_id"] = "overworld-arrival"
		durable["checkpoint_scene"] = "overworld"
		durable["checkpoint_position"] = [home.x, home.y]
		rehomed["durable"] = durable
	return rehomed


static func _as_vector(value: Variant) -> Variant:
	if not value is Array or (value as Array).size() != 2:
		return null
	var pair: Array = value
	if not (pair[0] is float or pair[0] is int) or not (pair[1] is float or pair[1] is int):
		return null
	return Vector2(float(pair[0]), float(pair[1]))


static func _validate_position(value: Variant, scene_id: String) -> Dictionary:
	if not value is Array or (value as Array).size() != 2:
		return _failure("Save position is invalid.")
	var position_data: Array = value
	if not position_data[0] is float and not position_data[0] is int:
		return _failure("Save position is invalid.")
	if not position_data[1] is float and not position_data[1] is int:
		return _failure("Save position is invalid.")
	var position := Vector2(float(position_data[0]), float(position_data[1]))
	if not is_finite(position.x) or not is_finite(position.y):
		return _failure("Save position is not finite.")
	var bounds := GrayboxConfig.world_bounds(scene_id)
	if not bounds.has_point(position):
		return _failure("Save position is outside the playable %s boundary." % scene_id)
	if not GrayboxConfig.is_safe_save_position(scene_id, position):
		return _failure("Save position is not an approved safe spawn for %s." % scene_id)
	return {"ok": true, "error": "", "position": position}


static func _registered_checkpoint(
	checkpoint_id: String,
	checkpoint_scene: String,
	checkpoint_position: Vector2,
) -> Dictionary:
	if GrayboxConfig.SAFE_CHECKPOINTS.has(checkpoint_id):
		var approved_position: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS[checkpoint_id] as Vector2
		if (
			checkpoint_id.begins_with("%s-" % checkpoint_scene)
			and checkpoint_position.is_equal_approx(approved_position)
			and GrayboxConfig.is_safe_save_position(checkpoint_scene, checkpoint_position)
		):
			return {"ok": true, "error": ""}
		return _failure("Save checkpoint does not match its registered safe point.")
	if not LEGACY_REHOME_ANCHORS.has(checkpoint_id):
		# Arrival checkpoints (story 2.3): "<scene>-arrival" at the scene's approved spawn, e.g. the
		# overworld (any site's return spawn) or the blank place.
		if checkpoint_id == "%s-arrival" % checkpoint_scene and GrayboxConfig.is_safe_save_position(
			checkpoint_scene, checkpoint_position
		):
			return {"ok": true, "error": ""}
		return _failure("Save checkpoint identifier is not registered.")
	var expected_scene: String = str(LEGACY_REHOME_ANCHORS[checkpoint_id])
	var expected_position: Vector2 = (
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"]
		if checkpoint_id == "arena-checkpoint"
		else GrayboxConfig.SAFE_SPAWNS.get(expected_scene, Vector2.ZERO)
	)
	if (
		checkpoint_scene != expected_scene
		or expected_position == Vector2.ZERO
		or not checkpoint_position.is_equal_approx(expected_position)
	):
		return _failure("Save checkpoint does not match its registered safe point.")
	return {"ok": true, "error": ""}


static func _validate_durable_state(value: Dictionary) -> Dictionary:
	var durable := value.duplicate(true)
	var inventory_value: Variant = durable.get("inventory", {})
	if not inventory_value is Dictionary:
		return _failure("Save durable inventory is invalid.")
	var inventory: Dictionary = (inventory_value as Dictionary).duplicate(true)
	var optional_value: Variant = inventory.get("optional_items", [])
	if not optional_value is Array:
		return _failure("Save optional inventory is invalid.")
	var optional_items: Array = optional_value
	if optional_items.size() > ItemRegistry.OPTIONAL_CAPACITY:
		return _failure("Save optional inventory exceeds protected capacity.")
	var optional_seen: Array[String] = []
	for raw_item_id in optional_items:
		if not raw_item_id is String:
			return _failure("Save optional inventory identity is invalid.")
		var item_id: String = raw_item_id
		if optional_seen.has(item_id) or not ItemRegistry.has_kind(item_id, "optional_item"):
			return _failure("Save optional inventory contains an invalid or duplicate item.")
		optional_seen.append(item_id)

	var protected_value: Variant = inventory.get("protected_key_items", [])
	if not protected_value is Array:
		return _failure("Save protected key inventory is invalid.")
	var protected_items: Array = protected_value
	var protected_seen: Array[String] = []
	for raw_key_id in protected_items:
		if not raw_key_id is String:
			return _failure("Save protected key identity is invalid.")
		var key_id: String = raw_key_id
		if protected_seen.has(key_id) or not ItemRegistry.has_kind(key_id, "required_key"):
			return _failure("Save protected keys contain an invalid or duplicate item.")
		protected_seen.append(key_id)

	var rewards_value: Variant = durable.get("rewards", [])
	if not rewards_value is Array:
		return _failure("Save durable rewards are invalid.")
	var rewards: Array = rewards_value
	var reward_seen: Array[String] = []
	for raw_reward_id in rewards:
		if not raw_reward_id is String:
			return _failure("Save durable reward identity is invalid.")
		var reward_id: String = raw_reward_id
		if reward_seen.has(reward_id) or not ItemRegistry.has_kind(reward_id, "trophy"):
			return _failure("Save durable rewards contain an invalid or duplicate reward.")
		reward_seen.append(reward_id)

	var flags_value: Variant = durable.get("story_flags", {})
	if not flags_value is Dictionary:
		return _failure("Save story flags are invalid.")
	var flags: Dictionary = flags_value
	for flag_id in flags:
		if str(flag_id).strip_edges().is_empty() or not flags[flag_id] is bool:
			return _failure("Save story flag is invalid.")

	var replies_value: Variant = durable.get("reply_memory", {})
	if not replies_value is Dictionary:
		return _failure("Save Reply Memory is invalid.")
	var replies: Dictionary = replies_value
	for reply_id in replies:
		if (
			str(reply_id).strip_edges().is_empty()
			or not replies[reply_id] is String
			or str(replies[reply_id]).strip_edges().is_empty()
		):
			return _failure("Save Reply Memory entry is invalid.")
	if durable.has("arena_arrived") and not durable.arena_arrived is bool:
		return _failure("Save arena-arrival state is invalid.")

	durable["site"] = str(durable.get("site", ""))
	durable["narrative_charge"] = str(durable.get("narrative_charge", ""))
	var visited_value: Variant = durable.get("visited_sites", [])
	if not visited_value is Array:
		return _failure("Save visited-site list is invalid.")
	var visited_sites: Array = []
	for raw_site in visited_value:
		if not raw_site is String or str(raw_site).strip_edges().is_empty():
			return _failure("Save visited-site identity is invalid.")
		var site_id: String = raw_site
		if not visited_sites.has(site_id):
			visited_sites.append(site_id)
	durable["visited_sites"] = visited_sites
	var gate_value: Variant = durable.get("active_gate", {})
	if not gate_value is Dictionary:
		return _failure("Save Active Gate state is invalid.")
	var active_gate: Dictionary = (gate_value as Dictionary).duplicate(true)
	if not active_gate.is_empty():
		if (
			str(active_gate.get("from_site", "")).strip_edges().is_empty()
			or str(active_gate.get("to_site", "")).strip_edges().is_empty()
			or str(active_gate.get("label", "")).strip_edges().is_empty()
		):
			return _failure("Save Active Gate fields are incomplete.")
	durable["active_gate"] = active_gate

	inventory["optional_items"] = optional_seen
	inventory["protected_key_items"] = protected_seen
	durable["inventory"] = inventory
	durable["rewards"] = reward_seen
	durable["story_flags"] = flags.duplicate(true)
	durable["reply_memory"] = replies.duplicate(true)
	return {"ok": true, "error": "", "durable": durable}


static func _failure(message: String) -> Dictionary:
	return {"ok": false, "error": message}


static func _is_valid_timestamp(value: String) -> bool:
	var pattern := RegEx.new()
	pattern.compile(
		"^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])"
		+ "T([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]Z?$"
	)
	if pattern.search(value) == null:
		return false
	var date_part := value.trim_suffix("Z").split("T")[0]
	var parts := date_part.split("-")
	var year := int(parts[0])
	var month := int(parts[1])
	var day := int(parts[2])
	var days_in_month := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if month == 2 and (year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)):
		days_in_month[1] = 29
	return day <= int(days_in_month[month - 1])
