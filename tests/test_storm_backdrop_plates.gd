extends RefCounted

const StormDeckBackdrop = preload("res://scripts/campaigns/jonah/storm_deck_backdrop.gd")
const ShipDeckScript = preload("res://scripts/campaigns/jonah/ship_deck.gd")

const PLATE_KEYS := ["sky_base", "clouds", "clouds_flash", "sea_far", "sea_near"]
const EXPECTED_SKY := ["StormSky", "Clouds", "CloudsFlash", "SkyFlash"]
const EXPECTED_SEA := ["FarSea", "NearSea"]


func test_plates_load_at_contract_size() -> Dictionary:
	var failed: Array[String] = []
	for key in PLATE_KEYS:
		var path: String = StormDeckBackdrop.PLATE_PATHS[key]
		if not ResourceLoader.exists(path):
			failed.append("missing %s" % path)
			continue
		var tex := load(path) as Texture2D
		if tex == null:
			failed.append("failed to load %s" % path)
			continue
		if tex.get_width() != int(StormDeckBackdrop.PLATE_SIZE.x) or tex.get_height() != int(StormDeckBackdrop.PLATE_SIZE.y):
			failed.append(
				"%s is %dx%d, expected %dx%d"
				% [path, tex.get_width(), tex.get_height(), StormDeckBackdrop.PLATE_SIZE.x, StormDeckBackdrop.PLATE_SIZE.y]
			)
	return _expect(failed.is_empty(), "plate contract failed: %s" % ", ".join(failed))


func test_clouds_flash_peak_respects_sky_band_budget() -> Dictionary:
	var ambient_peak := StormDeckBackdrop.clouds_flash_peak(0.14)
	var climax_peak := StormDeckBackdrop.clouds_flash_peak(0.18)
	var ceiling_peak := StormDeckBackdrop.clouds_flash_peak(0.20)
	var over := StormDeckBackdrop.clouds_flash_peak(0.25)
	var ok := (
		is_equal_approx(ambient_peak, 1.0)
		and climax_peak <= 0.45 + 0.001
		and climax_peak >= 0.40
		and is_equal_approx(ceiling_peak, 0.0)
		and is_equal_approx(over, 0.0)
	)
	return _expect(
		ok,
		"flash peaks ambient=%.3f climax=%.3f ceiling=%.3f over=%.3f"
		% [ambient_peak, climax_peak, ceiling_peak, over],
	)


func test_scroll_scale_and_whole_pixel_offset() -> Dictionary:
	var low := StormDeckBackdrop.scroll_scale(0.0)
	var mid := StormDeckBackdrop.scroll_scale(0.5)
	var high := StormDeckBackdrop.scroll_scale(1.0)
	var scale_ok := is_equal_approx(low, 0.5) and mid > low and is_equal_approx(high, 1.5)
	var a := StormDeckBackdrop.whole_pixel_offset(3.7)
	var b := StormDeckBackdrop.whole_pixel_offset(1264.0)
	var c := StormDeckBackdrop.whole_pixel_offset(-1.2)
	# floor(-1.2) == -2 → fposmod wraps to period-2.
	var pixel_ok := is_equal_approx(a, 3.0) and is_equal_approx(b, 0.0) and is_equal_approx(c, 1262.0)
	return _expect(scale_ok and pixel_ok, "scroll helpers failed scale_ok=%s pixel_ok=%s" % [scale_ok, pixel_ok])


func test_ship_deck_wires_plates_and_node_lists() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.record_story_flag("ship.storm_framed", true)
	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate() as Node2D
	tree.root.add_child(deck)
	await tree.process_frame

	var failed: Array[String] = []
	if deck.get_node_or_null("SeaSilhouettes") != null:
		failed.append("SeaSilhouettes still present")
	for node_name in EXPECTED_SKY + EXPECTED_SEA:
		var node := deck.get_node_or_null(node_name)
		if node == null:
			failed.append("missing node %s" % node_name)
			continue
		if not node.has_meta("backdrop_rest"):
			failed.append("%s missing backdrop_rest meta" % node_name)
			continue
		var rest: Vector2 = node.get_meta("backdrop_rest")
		if node_name == "SkyFlash":
			if not is_equal_approx(rest.x, StormDeckBackdrop.PLATE_REST.x):
				failed.append("SkyFlash rest x %s" % rest)
		elif rest != StormDeckBackdrop.PLATE_REST:
			failed.append("%s rest %s != %s" % [node_name, rest, StormDeckBackdrop.PLATE_REST])
		if node is Sprite2D:
			var sprite := node as Sprite2D
			if sprite.texture == null:
				failed.append("%s has no texture" % node_name)
			elif (
				sprite.texture.get_width() != int(StormDeckBackdrop.PLATE_SIZE.x)
				or sprite.texture.get_height() != int(StormDeckBackdrop.PLATE_SIZE.y)
			):
				failed.append("%s texture size mismatch" % node_name)

	if ShipDeckScript.BACKDROP_SKY_NODES != EXPECTED_SKY:
		failed.append("BACKDROP_SKY_NODES=%s" % str(ShipDeckScript.BACKDROP_SKY_NODES))
	if ShipDeckScript.BACKDROP_SEA_NODES != EXPECTED_SEA:
		failed.append("BACKDROP_SEA_NODES=%s" % str(ShipDeckScript.BACKDROP_SEA_NODES))
	for node_name in EXPECTED_SKY + EXPECTED_SEA:
		if deck.get_node_or_null(node_name) == null:
			failed.append("deck missing listed node %s" % node_name)

	# Advance a bit so scroll applies whole-pixel regions.
	for _i in 5:
		await tree.process_frame
	var clouds := deck.get_node_or_null("Clouds") as Sprite2D
	if clouds != null and clouds.region_enabled:
		var rect := clouds.region_rect
		if rect.size != StormDeckBackdrop.PLATE_SIZE:
			failed.append("Clouds region size %s" % rect.size)
		if rect.position.x != floorf(rect.position.x):
			failed.append("Clouds scroll not whole-pixel: %s" % rect.position.x)
	else:
		failed.append("Clouds region scroll not enabled")

	# Flash clamp during a synthetic ambient pulse.
	deck.set("_lightning_remaining", 0.35)
	deck.set("_lightning_cooldown", 5.0)
	deck.call("_update_ambient_lightning", 0.0)
	var flash := deck.get_node_or_null("CloudsFlash") as Sprite2D
	var sky := deck.get_node_or_null("SkyFlash") as ColorRect
	if flash == null or sky == null:
		failed.append("flash nodes missing during clamp check")
	else:
		var allowed := StormDeckBackdrop.clouds_flash_peak(ShipDeckScript.AMBIENT_LIGHTNING_ALPHA)
		if flash.modulate.a > allowed + 0.001:
			failed.append("CloudsFlash.a %.3f exceeds %.3f" % [flash.modulate.a, allowed])
		if sky.color.a > 0.20 + 0.001:
			failed.append("SkyFlash.a %.3f exceeds 20%%" % sky.color.a)

	deck.queue_free()
	await tree.process_frame
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(failed.is_empty(), "deck plate wiring failed: %s" % ", ".join(failed))


func _expect(condition: bool, message: String) -> Dictionary:
	if condition:
		return {"ok": true}
	return {"ok": false, "message": message}
