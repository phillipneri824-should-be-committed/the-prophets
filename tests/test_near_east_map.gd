extends RefCounted

## The Near East whole map (story 2.3): the 16 px generated world, every registry site placed and
## portalled, travel smoke targets, the overworld save rules, the shared blank place, and the
## whole-map picture inside the HUD's map panel.


func test_map_is_the_16px_near_east_world() -> Dictionary:
	var data := WorldMap.data()
	var size := WorldMap.size_cells()
	var ok := (
		int(data.get("tile_px", 0)) == WorldMap.TILE
		and WorldMap.TILE == int(GrayboxConfig.WORLD_TILE)
		and size == Vector2i(384, 340)
		and WorldMap.bounds_px().size == GrayboxConfig.OVERWORLD_BOUNDS
		and WorldMap.ground_image() != null
		and WorldMap.relief_image() != null
		and WorldMap.overview_image() != null
		and WorldMap.terrain_tileset() != null
		and WorldMap.terrain_tileset().get_source_count() == 4
	)
	return _expect(ok, "map.json, terrain images, and the 4-source terrain TileSet must match the 16 px overworld")


func test_joppa_spawn_is_open_ground_and_matches_config() -> Dictionary:
	var home := WorldMap.return_spawn("joppa")
	var ok := (
		home.is_equal_approx(GrayboxConfig.SAFE_SPAWNS["overworld"])
		and WorldMap.is_standable(home)
		and WorldMap.is_site_spawn(home)
		and WorldMap.safe_position(home).is_equal_approx(home)
	)
	return _expect(ok, "Joppa's return spawn must be on open ground and equal the configured overworld spawn")


func test_travel_smoke_targets() -> Dictionary:
	var travel: Dictionary = WorldMap.data().get("travel_seconds_at_walk_speed", {})
	var jerusalem := float(travel.get("joppa_jerusalem_s", 999.0))
	var nineveh := float(travel.get("joppa_nineveh_s", 999.0))
	return _expect(
		jerusalem <= 30.0 and nineveh <= 180.0 and jerusalem > 0.0,
		"Joppa to Jerusalem must be walkable in 30 s or less, Joppa to Nineveh in 180 s or less (got %s, %s)" % [jerusalem, nineveh],
	)


func test_every_registry_site_is_placed_and_portalled() -> Dictionary:
	RunState.clear_unsafe_states()
	RunState.reset_new_run(1, "Map Sites", "jonah")
	var overworld := _spawn_scene(GrayboxConfig.OVERWORLD_SCENE)
	await Engine.get_main_loop().process_frame
	var ids := SiteRegistry.ids()
	var problems: Array[String] = []
	var sites := overworld.get_node("Map/Sites")
	if sites.get_child_count() != ids.size():
		problems.append("sites %d != registry %d" % [sites.get_child_count(), ids.size()])
	for id in ids:
		var sid := str(id)
		var site := overworld.get_node_or_null("Map/Sites/%s" % sid.to_pascal_case())
		if site == null:
			problems.append("no node for %s" % sid)
			continue
		var portal := site.get_node_or_null("Portal")
		if portal == null:
			problems.append("no portal for %s" % sid)
			continue
		if str(portal.get("target_scene_id")) != SiteRegistry.scene_id(sid):
			problems.append("wrong target for %s" % sid)
		if str(portal.get("site_id")) != sid:
			problems.append("wrong site_id for %s" % sid)
		if not WorldMap.is_standable(WorldMap.return_spawn(sid)):
			problems.append("%s return spawn is blocked" % sid)
	overworld.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.reset_new_run()
	return _expect(problems.is_empty(), "every site must be placed, portalled, and returnable: %s" % str(problems))


func test_blocked_terrain_and_edges() -> Dictionary:
	var sea := WorldMap.lon_lat_to_cell(Vector2(33.0, 33.6))
	var ok := (
		WorldMap.is_blocked(sea)
		and WorldMap.is_blocked(Vector2i(-1, 0))
		and WorldMap.is_blocked(Vector2i(WorldMap.size_cells().x, 0))
		and not WorldMap.is_standable(Vector2(-200, -200))
	)
	return _expect(ok, "sea and map edges must block walking")


func test_legacy_overworld_spawn_is_rehomed() -> Dictionary:
	var save := RunState.new_run_save(1, "Rehome", "jonah")
	save["scene_id"] = "overworld"
	save["saved_scene"] = "overworld"
	save["spawn_position"] = [360.0, 180.0]
	var result := SaveSchema.resolve_save(save)
	var home := GrayboxConfig.SAFE_SPAWNS["overworld"] as Vector2
	var spawn: Array = []
	if result.get("ok", false):
		spawn = (result.get("data") as Dictionary).get("spawn_position", [])
	var ok := (
		bool(result.get("ok", false))
		and spawn.size() == 2
		and is_equal_approx(float(spawn[0]), home.x)
		and is_equal_approx(float(spawn[1]), home.y)
	)
	return _expect(ok, "an old greybox overworld spawn must be re-homed to Joppa's return spawn: %s" % str(result.get("error", "")))


func test_overworld_arrival_at_a_site_spawn_saves() -> Dictionary:
	var durable := RunState.new_run_save(1, "Arrival", "jonah").get("durable", {}) as Dictionary
	var spawn := WorldMap.return_spawn("tyre")
	durable = durable.duplicate(true)
	durable["checkpoint_id"] = "overworld-arrival"
	durable["checkpoint_scene"] = "overworld"
	durable["checkpoint_position"] = [spawn.x, spawn.y]
	var save := SaveSchema.build_save("overworld", spawn, durable, 1, "Arrival", "jonah")
	var result := SaveSchema.validate_save(save)
	return _expect(
		bool(result.get("ok", false)),
		"an overworld arrival at a site's return spawn must validate: %s" % str(result.get("error", "")),
	)


func test_site_scene_ids_and_blank_place() -> Dictionary:
	var ok := (
		SiteRegistry.scene_id("gath_hepher") == "gath_hepher"
		and SiteRegistry.scene_id("tyre") == SiteRegistry.BLANK_SCENE_ID
		and GrayboxConfig.scene_path(SiteRegistry.BLANK_SCENE_ID) == GrayboxConfig.BLANK_SITE_SCENE
		and GrayboxConfig.scene_id_from_path(GrayboxConfig.BLANK_SITE_SCENE) == "blank_site"
		and SiteRegistry.state("tyre", ["tyre"]) == SiteRegistry.VISITED
		and SiteRegistry.state("tyre") == SiteRegistry.ACTIVE
	)
	return _expect(ok, "sites must open their own place or the shared blank place, with active/visited states")


func test_whole_map_view_names_every_site() -> Dictionary:
	var view := WholeMapView.new()
	view.size = Vector2(520, 280)
	Engine.get_main_loop().root.add_child(view)
	view.refresh(Vector2.ZERO, false, "gath_hepher", "joppa", "legend")
	var missing: Array[String] = []
	for id in WorldMap.site_ids():
		if view.site_label(str(id)) == null:
			missing.append(str(id))
	view.queue_free()
	return _expect(missing.is_empty(), "the whole-map picture must name every site: missing %s" % str(missing))


func test_hud_map_shows_the_whole_map_on_the_overworld() -> Dictionary:
	RunState.clear_unsafe_states()
	RunState.reset_new_run(1, "Map Picture", "jonah")
	var overworld := _spawn_scene(GrayboxConfig.OVERWORLD_SCENE)
	await Engine.get_main_loop().process_frame
	RunState.current_scene_id = "overworld"
	var hud := overworld.get_node("HUD")
	var opened := bool(hud.call("_set_map", true).get("allowed", false))
	var picture := hud.get_node("MapPanel/WholeMap") as Control
	var sites_text := hud.get_node("MapPanel/Sites") as Label
	var shown := opened and picture.visible and not sites_text.visible
	hud.call("_set_map", false)
	var restored := not picture.visible and sites_text.visible
	get_tree_paused_reset()
	overworld.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.reset_new_run()
	return _expect(shown and restored, "M on the overworld must show the whole-map picture, and close back to the text panel")


func get_tree_paused_reset() -> void:
	var tree: SceneTree = Engine.get_main_loop()
	tree.paused = false


func _spawn_scene(path: String) -> Node:
	var scene := load(path) as PackedScene
	var instance := scene.instantiate()
	Engine.get_main_loop().root.add_child(instance)
	return instance


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
