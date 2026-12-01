extends Node

## Named slots + quit auto-save under user:// (shared by pause UI and quit hook).

const MAX_SLOTS := 5
const AUTOSAVE_PATH := "user://autosave.json"
const SLOTS_DIR := "user://saves/"

var _checkpoint_id: String = "start"
var _checkpoint_position: Vector2 = Vector2(120, 616)

signal checkpoint_changed(id: String, position: Vector2)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SLOTS_DIR)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave_from_scene()


func get_checkpoint_position() -> Vector2:
	return _checkpoint_position


func get_checkpoint_id() -> String:
	return _checkpoint_id


func set_checkpoint(id: String, position: Vector2) -> void:
	_checkpoint_id = id
	_checkpoint_position = position
	checkpoint_changed.emit(id, position)


func initialize_start_checkpoint(position: Vector2, id: String = "start") -> void:
	_checkpoint_id = id
	_checkpoint_position = position


func respawn_player(player: CharacterBody2D) -> void:
	player.global_position = _checkpoint_position
	player.velocity = Vector2.ZERO


func capture_payload(player: CharacterBody2D, slot_name: String = "") -> Dictionary:
	return {
		"player_x": player.global_position.x,
		"player_y": player.global_position.y,
		"checkpoint_id": _checkpoint_id,
		"checkpoint_x": _checkpoint_position.x,
		"checkpoint_y": _checkpoint_position.y,
		"slot_display_name": slot_name,
	}


func apply_payload(player: CharacterBody2D, data: Dictionary) -> bool:
	if (
		not data.has("checkpoint_x")
		or not data.has("checkpoint_y")
		or not data.has("player_x")
		or not data.has("player_y")
	):
		return false
	_checkpoint_id = str(data.get("checkpoint_id", "start"))
	_checkpoint_position = Vector2(float(data.checkpoint_x), float(data.checkpoint_y))
	player.global_position = Vector2(float(data.player_x), float(data.player_y))
	player.velocity = Vector2.ZERO
	return true


func _write_json(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("SaveGame: failed to write %s (err %s)" % [path, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(JSON.stringify(data))
	return true


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func slot_path(index: int) -> String:
	return SLOTS_DIR + "slot_%d.json" % index


func save_to_slot(index: int, slot_name: String, player: CharacterBody2D) -> bool:
	if index < 0 or index >= MAX_SLOTS:
		push_error("SaveGame: slot index %d out of range (max %d)" % [index, MAX_SLOTS])
		return false
	var data := capture_payload(player, slot_name)
	return _write_json(slot_path(index), data)


func load_from_slot(index: int, player: CharacterBody2D) -> String:
	if index < 0 or index >= MAX_SLOTS:
		return "Invalid slot."
	var data := _read_json(slot_path(index))
	if data.is_empty():
		return "Slot %d is empty." % (index + 1)
	if not apply_payload(player, data):
		return "Slot %d save data is invalid." % (index + 1)
	return ""


func slot_exists(index: int) -> bool:
	if index < 0 or index >= MAX_SLOTS:
		return false
	return FileAccess.file_exists(slot_path(index))


func slot_display_name(index: int) -> String:
	var data := _read_json(slot_path(index))
	if data.is_empty():
		return ""
	return str(data.get("slot_display_name", ""))


func _player_from_tree() -> CharacterBody2D:
	var root := get_tree().current_scene
	if root == null:
		return null
	return root.get_node_or_null("Player") as CharacterBody2D


func autosave_from_scene() -> bool:
	var player := _player_from_tree()
	if player == null:
		return false
	return autosave(player)


func autosave(player: CharacterBody2D) -> bool:
	var data := capture_payload(player, "autosave")
	return _write_json(AUTOSAVE_PATH, data)


func continue_from_autosave(player: CharacterBody2D) -> String:
	var data := _read_json(AUTOSAVE_PATH)
	if data.is_empty():
		return "No auto-save found. Play first or save to a slot."
	if not apply_payload(player, data):
		return "Auto-save data is invalid."
	return ""


func has_autosave() -> bool:
	return FileAccess.file_exists(AUTOSAVE_PATH)