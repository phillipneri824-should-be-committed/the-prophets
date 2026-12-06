class_name SaveSchema
extends RefCounted

const SCHEMA_VERSION := 1
const WORLD_UNIT := "authored-pixel"
const REQUIRED_DURABLE_FIELDS := [
	"checkpoint_id",
	"checkpoint_scene",
	"checkpoint_position",
]


static func build_save(scene_id: String, spawn: Vector2, durable: Dictionary) -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"world_unit": WORLD_UNIT,
		"scene_id": scene_id,
		"spawn_position": [float(spawn.x), float(spawn.y)],
		"durable": durable.duplicate(true),
	}


static func validate_save(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Save data is not an object.")
	var save: Dictionary = data
	if save.get("schema_version") != SCHEMA_VERSION:
		return _failure("Save schema version is not supported.")
	if save.get("world_unit") != WORLD_UNIT:
		return _failure("Save world-unit convention does not match.")

	var scene_id: String = str(save.get("scene_id", ""))
	if not scene_id in ["town", "arena"]:
		return _failure("Save scene is not playable.")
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
	if checkpoint_id.is_empty() or not checkpoint_scene in ["town", "arena"]:
		return _failure("Save checkpoint identity is invalid.")
	var checkpoint_result := _validate_position(
		durable_data.get("checkpoint_position"), checkpoint_scene
	)
	if not checkpoint_result.ok:
		return checkpoint_result

	return {
		"ok": true,
		"error": "",
		"scene_id": scene_id,
		"spawn_position": spawn_result.position,
		"durable": durable_data.duplicate(true),
	}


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
	var bounds := Rect2(Vector2.ZERO, Vector2(GrayboxConfig.VIEWPORT_SIZE))
	if not bounds.has_point(position):
		return _failure("Save position is outside the playable %s boundary." % scene_id)
	if not GrayboxConfig.is_safe_save_position(scene_id, position):
		return _failure("Save position is not an approved safe spawn for %s." % scene_id)
	return {"ok": true, "error": "", "position": position}


static func _failure(message: String) -> Dictionary:
	return {"ok": false, "error": message}
