extends RefCounted


func test_approved_display_and_world_unit_contract() -> Dictionary:
	var failures: Array[String] = []
	if ProjectSettings.get_setting("display/window/size/viewport_width") != 640:
		failures.append("viewport width changed")
	if ProjectSettings.get_setting("display/window/size/viewport_height") != 360:
		failures.append("viewport height changed")
	if str(ProjectSettings.get_setting("display/window/stretch/scale_mode")) != "integer":
		failures.append("scale mode is not integer")
	if int(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter")) != 0:
		failures.append("canvas texture filtering is not nearest-neighbor")
	if ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel") != true:
		failures.append("transform snapping is disabled")
	if GrayboxConfig.WORLD_TILE != 32.0:
		failures.append("world tile changed from 32 units")
	if SaveSchema.WORLD_UNIT != "authored-pixel":
		failures.append("save world-unit convention changed")
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func test_arena_has_full_width_recovery_boundaries() -> Dictionary:
	var scene := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	if scene == null:
		return {"ok": false, "message": "arena scene did not load"}
	var arena := scene.instantiate()
	var west := arena.get_node_or_null("WestWorldWall")
	var east := arena.get_node_or_null("EastWorldWall")
	arena.queue_free()
	return {
		"ok": west != null and east != null,
		"message": "arena is missing a solid world boundary",
	}
