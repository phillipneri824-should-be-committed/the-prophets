extends RefCounted

const SaveSchema = preload("res://scripts/autoload/save_schema.gd")


func test_valid_safe_boundary() -> Dictionary:
	var data := SaveSchema.build_save(
		"arena",
		Vector2(96, 288),
		{
			"checkpoint_id": "arena-arrival",
			"checkpoint_scene": "arena",
			"checkpoint_position": [96.0, 288.0],
		}
	)
	return _expect(SaveSchema.validate_save(data).ok, "valid boundary should pass")


func test_rejects_unsupported_scene() -> Dictionary:
	var data := SaveSchema.build_save(
		"missing",
		Vector2.ZERO,
		{
			"checkpoint_id": "missing",
			"checkpoint_scene": "missing",
			"checkpoint_position": [0.0, 0.0],
		}
	)
	return _expect(not SaveSchema.validate_save(data).ok, "unknown scene must be rejected")


func test_rejects_non_finite_or_out_of_bounds_position() -> Dictionary:
	var data := SaveSchema.build_save(
		"arena",
		Vector2(INF, 288),
		{
			"checkpoint_id": "arena-arrival",
			"checkpoint_scene": "arena",
			"checkpoint_position": [INF, 288.0],
		}
	)
	var non_finite: bool = not SaveSchema.validate_save(data).ok

	data["spawn_position"] = [99999.0, 288.0]
	data["durable"]["checkpoint_position"] = [99999.0, 288.0]
	return _expect(
		non_finite and not SaveSchema.validate_save(data).ok,
		"unsafe positions must be rejected",
	)


func test_rejects_in_bounds_but_unsafe_spawn() -> Dictionary:
	var data := SaveSchema.build_save(
		"town",
		Vector2(176, 112),
		{
			"checkpoint_id": "town-arrival",
			"checkpoint_scene": "town",
			"checkpoint_position": [96.0, 272.0],
		}
	)
	return _expect(
		not SaveSchema.validate_save(data).ok,
		"an in-bounds collision or hazard location must not be accepted as a spawn",
	)


func test_rejects_corrupt_text() -> Dictionary:
	var parser := JSON.new()
	var error := parser.parse("{ definitely not json")
	return _expect(error != OK and parser.data == null, "corrupt JSON must fail parsing")


func test_corrupt_file_remains_unchanged_when_inspected() -> Dictionary:
	var path := "user://graybox_corrupt_test.json"
	var original := "{ definitely corrupt"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(original)
	file.close()
	var result := SaveService.inspect_save_at(path)
	var read_back := FileAccess.open(path, FileAccess.READ)
	var preserved := read_back.get_as_text() == original
	read_back.close()
	DirAccess.remove_absolute(path)
	return _expect(not result.ok and preserved, "inspection must not delete or overwrite corruption")


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message}
