extends RefCounted


func test_graybox_scenes_load() -> Dictionary:
	var failures: Array[String] = []
	for path in [
		"res://scenes/graybox/title.tscn",
		"res://scenes/graybox/top_down_town.tscn",
		"res://scenes/graybox/side_scroll_arena.tscn",
		"res://scenes/campaigns/jonah/gath_hepher.tscn",
		"res://scenes/campaigns/jonah/joppa.tscn",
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


func test_detached_hud_ignores_late_save_messages() -> Dictionary:
	var scene := load("res://scenes/graybox/hud.tscn") as PackedScene
	if scene == null:
		return {"ok": false, "message": "HUD scene did not load"}
	var hud := scene.instantiate()
	Engine.get_main_loop().root.add_child(hud)
	await Engine.get_main_loop().process_frame
	Engine.get_main_loop().root.remove_child(hud)
	var accepted: bool = hud._show_message("late save")
	hud.free()
	return {
		"ok": not accepted,
		"message": "detached HUD attempted to create a tree timer",
	}
