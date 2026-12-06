extends RefCounted


func test_graybox_scenes_load() -> Dictionary:
	var failures: Array[String] = []
	for path in [
		"res://scenes/graybox/title.tscn",
		"res://scenes/graybox/top_down_town.tscn",
		"res://scenes/graybox/side_scroll_arena.tscn",
	]:
		var scene := load(path) as PackedScene
		if scene == null:
			failures.append("%s is not a PackedScene" % path)
			continue
		var instance := scene.instantiate()
		Engine.get_main_loop().root.add_child(instance)
		await Engine.get_main_loop().process_frame
		instance.queue_free()
		await Engine.get_main_loop().process_frame
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}
