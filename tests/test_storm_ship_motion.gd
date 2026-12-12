extends RefCounted

const StormShipMotion = preload("res://scripts/campaigns/jonah/storm_ship_motion.gd")
const ClimbLadderScript = preload("res://scripts/actors/climb_ladder.gd")
const SHIP_SCENE := "res://scenes/campaigns/jonah/ship_deck.tscn"
const ONE_WAY_BIT := 1 << 2
const FLOOR_Y := 288.0
const MAST_X := 432.0


func test_roll_is_bounded_scales_with_intensity_and_stays_level_at_zero() -> Dictionary:
	var max_at_zero := 0.0
	var max_at_full := 0.0
	var max_at_half := 0.0
	for step in range(0, 1200):
		var t := float(step) * 0.05
		max_at_zero = maxf(max_at_zero, absf(StormShipMotion.roll_degrees(t, 0.0)))
		var full := StormShipMotion.roll_degrees(t, 1.0)
		max_at_full = maxf(max_at_full, absf(full))
		max_at_half = maxf(max_at_half, absf(StormShipMotion.roll_degrees(t, 0.5)))
	var ok: bool = (
		max_at_zero == 0.0
		and max_at_full <= StormShipMotion.MAX_ROLL_DEG + 0.001
		and max_at_full > StormShipMotion.MAX_ROLL_DEG * 0.85
		and max_at_half < max_at_full
	)
	return _expect(ok, "roll must be level at zero intensity, bounded by MAX_ROLL_DEG, and grow with intensity")


func test_deck_counter_rolls_opposite_the_camera() -> Dictionary:
	var forward := deg_to_rad(StormShipMotion.MAX_ROLL_DEG)
	var deck := StormShipMotion.deck_roll_radians(forward)
	var ok: bool = (
		deck < 0.0
		and is_equal_approx(deck, -forward * StormShipMotion.DECK_COUNTER_RATIO)
		and StormShipMotion.deck_roll_radians(0.0) == 0.0
		and StormShipMotion.deck_roll_radians(-forward) > 0.0
	)
	return _expect(ok, "painted deck must counter-roll opposite the camera and stay level when the camera is level")


func test_surface_follow_keeps_feet_on_the_painted_deck() -> Dictionary:
	var pivot := Vector2(432.0, 180.0)
	var feet := Vector2(224.0, FLOOR_Y)
	var lift := Vector2(0.0, -StormShipMotion.FEET_CLEARANCE_PX)
	var level := StormShipMotion.surface_follow_offset(feet, 0.0, pivot)
	var bobbed := StormShipMotion.surface_follow_offset(feet, 0.0, pivot, Vector2.ZERO, Vector2(0.0, 1.0))
	var tilted := StormShipMotion.surface_follow_offset(feet, deg_to_rad(2.0), pivot)
	var far := StormShipMotion.surface_follow_offset(Vector2(800.0, FLOOR_Y), deg_to_rad(2.0), pivot)
	var ok: bool = (
		level == lift
		and bobbed == Vector2(0.0, 1.0) + lift
		and tilted != lift
		and absf(far.y) > absf(tilted.y)
	)
	return _expect(
		ok,
		"surface follow must be zero when level, match bob, and grow farther from the midship pivot",
	)


func test_list_push_follows_the_deck_lean_not_the_camera() -> Dictionary:
	var intensity := 0.25
	var steep_line := StormShipMotion.LIST_THRESHOLD_RATIO * StormShipMotion.MAX_ROLL_DEG * intensity
	var shy := steep_line * 0.5
	var past := minf(StormShipMotion.MAX_ROLL_DEG, steep_line + 0.5)
	var ok: bool = (
		StormShipMotion.list_push(0.0, 1.0) == 0.0
		# Camera roll positive → painted deck leans the other way → push negative (downhill on deck).
		and StormShipMotion.list_push(StormShipMotion.MAX_ROLL_DEG, 1.0) == -StormShipMotion.LIST_PUSH_PX_PER_SEC
		and StormShipMotion.list_push(-StormShipMotion.MAX_ROLL_DEG, 1.0) == StormShipMotion.LIST_PUSH_PX_PER_SEC
		and StormShipMotion.list_push(3.0, 0.0) == 0.0
		and StormShipMotion.list_push(shy, intensity) == 0.0
		and StormShipMotion.list_push(past, intensity) < 0.0
	)
	return _expect(ok, "list push must slide downhill on the painted deck, stay zero when level, and need a steep lean")


func test_cargo_friction_and_convoy_slowest_wins() -> Dictionary:
	var StormLooseCargo = preload("res://scripts/campaigns/jonah/storm_loose_cargo.gd")
	StormLooseCargo.reset_convoy_state()
	var full := StormShipMotion.LIST_PUSH_PX_PER_SEC
	var barrel := StormLooseCargo.native_slide_rate_for(StormLooseCargo.Kind.BARREL, full)
	var crate := StormLooseCargo.native_slide_rate_for(StormLooseCargo.Kind.CRATE, full)
	var crate_shy := StormLooseCargo.native_slide_rate_for(
		StormLooseCargo.Kind.CRATE, StormLooseCargo.CRATE_MIN_ABS_PUSH * 0.5
	)
	var coupled := StormLooseCargo.convoy_rate([barrel, crate])
	var jammed := StormLooseCargo.convoy_rate([barrel, 0.0])
	var flipped := StormLooseCargo.convoy_rate([-barrel, -crate])
	var coasting := StormLooseCargo.integrate_barrel_coast(barrel, 0.0, 0.25)
	var ok: bool = (
		is_equal_approx(barrel, full * StormLooseCargo.BARREL_SLIDE_SCALE)
		and barrel > full
		and crate > 0.0
		and crate < barrel
		and is_equal_approx(crate_shy, 0.0)
		and is_equal_approx(coupled, crate)
		and is_equal_approx(jammed, 0.0)
		and is_equal_approx(flipped, -crate)
		and coasting > 0.0
		and coasting < barrel
	)
	return _expect(
		ok,
		"barrels must outrun Jonah, coast when the list eases, crates stay sticky, and convoys take the slowest rate",
	)


func test_cargo_peels_apart_when_list_nudge_reverses() -> Dictionary:
	var StormLooseCargo = preload("res://scripts/campaigns/jonah/storm_loose_cargo.gd")
	StormLooseCargo.reset_convoy_state()
	var tree := Engine.get_main_loop() as SceneTree
	var barrel: CharacterBody2D = StormLooseCargo.create(StormLooseCargo.Kind.BARREL, FLOOR_Y)
	var crate: CharacterBody2D = StormLooseCargo.create(StormLooseCargo.Kind.CRATE, FLOOR_Y)
	tree.root.add_child(barrel)
	tree.root.add_child(crate)
	barrel.position = Vector2(200.0, FLOOR_Y)
	crate.position = Vector2(214.0, FLOOR_Y)
	await tree.physics_frame

	var push := StormShipMotion.LIST_PUSH_PX_PER_SEC
	barrel.set("list_push", push)
	crate.set("list_push", push)
	StormLooseCargo.apply_convoy_rates([barrel, crate])
	var coupled := is_equal_approx(float(barrel.get("slide_rate")), float(crate.get("slide_rate")))
	var coupled_at_crate := is_equal_approx(
		float(barrel.get("slide_rate")),
		StormLooseCargo.native_slide_rate_for(StormLooseCargo.Kind.CRATE, push)
	)

	barrel.set("list_push", -push)
	crate.set("list_push", -push)
	StormLooseCargo.apply_convoy_rates([barrel, crate])
	var barrel_native := StormLooseCargo.native_slide_rate_for(StormLooseCargo.Kind.BARREL, -push)
	var crate_native := StormLooseCargo.native_slide_rate_for(StormLooseCargo.Kind.CRATE, -push)
	var peeled := (
		is_equal_approx(float(barrel.get("slide_rate")), barrel_native)
		and is_equal_approx(float(crate.get("slide_rate")), crate_native)
		and absf(float(barrel.get("slide_rate"))) > absf(float(crate.get("slide_rate")))
		and StormLooseCargo.is_peeling_pair(barrel, crate)
	)

	# Once they separate, peel clears and a fresh touch can couple again.
	crate.position.x = 400.0
	StormLooseCargo.apply_convoy_rates([barrel, crate])
	var peel_cleared := not StormLooseCargo.is_peeling_pair(barrel, crate)

	barrel.queue_free()
	crate.queue_free()
	await tree.process_frame
	StormLooseCargo.reset_convoy_state()
	return _expect(
		coupled and coupled_at_crate and peeled and peel_cleared,
		"on nudge reverse, touching cargo must peel to native rates until separated",
	)


func test_loose_cargo_clutters_the_deck_and_slides_with_the_list() -> Dictionary:
	var StormLooseCargo = preload("res://scripts/campaigns/jonah/storm_loose_cargo.gd")
	StormLooseCargo.reset_convoy_state()
	var tree := Engine.get_main_loop() as SceneTree
	var paths := SaveService.configure_slot_paths_for_tests("storm_cargo_chaos")
	_remove_paths(paths)
	RunState.clear_unsafe_states()
	RunState.transient["dialogue_active"] = false
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.record_story_flag("ship.storm_framed", true)
	RunState.current_scene_id = "ship_deck"
	RunState.transient["restore_grace_remaining"] = 999.0
	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate() as Node2D
	tree.root.add_child(deck)
	await tree.process_frame
	if bool(deck.get("_framing_active")):
		deck.call("complete_storm_framing_page")
		await tree.process_frame

	var cargo_root := deck.get_node_or_null("LooseCargo") as Node2D
	var pieces: Array[Node2D] = []
	if cargo_root != null:
		for child in cargo_root.get_children():
			if child is CharacterBody2D and child.is_in_group("storm_loose"):
				pieces.append(child as Node2D)
	var expected_count: int = (deck.get("LOOSE_CARGO_LAYOUT") as Array).size()
	var starts: Array[float] = []
	for piece in pieces:
		starts.append(piece.position.x)

	var expected_push := StormShipMotion.list_push(StormShipMotion.MAX_ROLL_DEG, 1.0)
	deck.set_process(false)
	for _i in range(12):
		deck.call("_apply_list_nudge", expected_push, 0.05)
		await tree.physics_frame

	var moved := 0
	var raw_push_ok := true
	var slide_rates_ok := true
	var saw_crate := false
	var saw_barrel := false
	for i in pieces.size():
		var piece := pieces[i]
		if absf(piece.position.x - starts[i]) > 0.5:
			moved += 1
		if not is_equal_approx(float(piece.get("list_push")), expected_push):
			raw_push_ok = false
		var slide := float(piece.get("slide_rate"))
		var k := int(piece.get("kind"))
		if k == 0:
			saw_crate = true
			# Crate native is 0.25× push unless jammed in a zero convoy.
			if absf(slide) > absf(expected_push) * 0.26 + 0.01:
				slide_rates_ok = false
		elif k == 1:
			saw_barrel = true
			# Barrel alone can outrun Jonah; coupled to a crate it may be slower.
			if absf(slide) > absf(expected_push) * StormLooseCargo.BARREL_SLIDE_SCALE + 0.01:
				slide_rates_ok = false
	# Layout starts clear of Demon spawn bands (pieces may slide into them during combat — that's the chaos).
	var clear_of_spawns := true
	for start_x in starts:
		for wave in GrayboxConfig.STORM_WAVES:
			for x in wave["spawn_x"]:
				if absf(start_x - float(x)) < 16.0:
					clear_of_spawns = false

	var ok := (
		pieces.size() == expected_count
		and pieces.size() >= 10
		and moved >= int(pieces.size() * 0.5)
		and raw_push_ok
		and slide_rates_ok
		and clear_of_spawns
		and saw_crate
		and saw_barrel
	)
	var detail := "count=%d moved=%d raw=%s slide=%s clear=%s kinds=%s/%s" % [
		pieces.size(),
		moved,
		str(raw_push_ok),
		str(slide_rates_ok),
		str(clear_of_spawns),
		str(saw_crate),
		str(saw_barrel),
	]
	deck.queue_free()
	await tree.process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	StormLooseCargo.reset_convoy_state()
	return _expect(
		ok,
		"storm deck must spawn 10+ friction-scaled crates/barrels clear of Demon spawns that slide with the list (%s)" % detail,
	)


func test_list_nudge_reaches_crew_demons_and_loose_props() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var paths := SaveService.configure_slot_paths_for_tests("storm_list_nudge_loose")
	_remove_paths(paths)
	RunState.clear_unsafe_states()
	RunState.transient["dialogue_active"] = false
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.record_story_flag("ship.storm_framed", true)
	RunState.current_scene_id = "ship_deck"
	RunState.transient["restore_grace_remaining"] = 999.0
	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate() as Node2D
	tree.root.add_child(deck)
	await tree.process_frame
	if bool(deck.get("_framing_active")):
		deck.call("complete_storm_framing_page")
		await tree.process_frame

	var player := deck.get_node("Player") as CharacterBody2D
	var captain := deck.get_node("Captain") as CharacterBody2D
	var sailor := deck.get_node("Sailor1") as CharacterBody2D
	deck.call("_spawn_wave", 2)
	await tree.process_frame
	var demon: CharacterBody2D = null
	for child in deck.get_node("Demons").get_children():
		if child is CharacterBody2D:
			demon = child as CharacterBody2D
			break
	var loose := Node2D.new()
	loose.name = "LooseCrate"
	loose.position = Vector2(400.0, FLOOR_Y)
	loose.add_to_group("storm_loose")
	deck.add_child(loose)
	var loose_start_x := loose.position.x
	var captain_start_x := captain.position.x
	var demon_start_x := demon.position.x if demon != null else 0.0
	var expected_push := StormShipMotion.list_push(StormShipMotion.MAX_ROLL_DEG, 1.0)

	# Freeze deck _process so swell motion cannot overwrite the forced list_push mid-assert.
	deck.set_process(false)
	for _i in range(12):
		deck.call("_apply_list_nudge", expected_push, 0.05)
		await tree.physics_frame

	var player_push := float(player.get("list_push"))
	var captain_push := float(captain.get("list_push"))
	var sailor_push := float(sailor.get("list_push"))
	var demon_push := float(demon.get("list_push")) if demon != null else 0.0
	var same_push: bool = (
		is_equal_approx(player_push, expected_push)
		and is_equal_approx(captain_push, expected_push)
		and is_equal_approx(sailor_push, expected_push)
		and demon != null
		and is_equal_approx(demon_push, expected_push)
	)
	var captain_moved := absf(captain.position.x - captain_start_x) > 0.5
	var demon_moved := demon != null and absf(demon.position.x - demon_start_x) > 0.5
	var loose_moved := absf(loose.position.x - loose_start_x) > 0.5
	var crew_mask_ok := (
		(captain.collision_mask & 1) != 0
		and (sailor.collision_mask & 1) != 0
		and demon != null
		and (demon.collision_mask & 1) != 0
	)

	# Locked pages hold footing even at peak lean.
	deck.set_process(true)
	deck.set("_framing_active", true)
	deck.set("_intensity", 1.0)
	deck.set("_roll_deg", StormShipMotion.MAX_ROLL_DEG)
	deck.set("_climax_phase", 0)
	deck.call("_update_storm_motion", 0.05, 0.0)
	var held_during_page := is_equal_approx(float(player.get("list_push")), 0.0)

	var detail := (
		"same_push=%s pushes p/c/s/d=%.1f/%.1f/%.1f/%.1f expected=%.1f | moved c/d/l=%s/%s/%s | mask_ok=%s | held=%s"
	) % [
		str(same_push),
		player_push,
		captain_push,
		sailor_push,
		demon_push,
		expected_push,
		str(captain_moved),
		str(demon_moved),
		str(loose_moved),
		str(crew_mask_ok),
		str(held_during_page),
	]

	deck.queue_free()
	await tree.process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		same_push and captain_moved and demon_moved and loose_moved and crew_mask_ok and held_during_page,
		"list nudge must share Jonah's push with crew/Demons, slide storm_loose props, enable world collision, and hold on locked pages (%s)" % detail,
	)


func test_intensity_builds_through_the_waves() -> Dictionary:
	var framing := StormShipMotion.intensity_for(false, 0)
	var wave_one := StormShipMotion.intensity_for(true, 1)
	var wave_two := StormShipMotion.intensity_for(true, 2)
	var wave_three := StormShipMotion.intensity_for(true, 3)
	var rescue := StormShipMotion.intensity_for(false, 1)
	var ok: bool = (
		framing < wave_one
		and rescue < wave_two
		and wave_one < wave_two
		and wave_two < wave_three
		and is_equal_approx(wave_three, 1.0)
		and framing >= 0.0
	)
	return _expect(ok, "storm intensity must rise wave by wave, peak at wave 3, and sit lower between waves")


func test_ladder_covers_feet_inside_its_zone_only() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var ladder := Node2D.new()
	ladder.set_script(ClimbLadderScript)
	ladder.set("rect_size", Vector2(24.0, 218.0))
	tree.root.add_child(ladder)
	ladder.position = Vector2(420.0, 70.0)
	var ok: bool = (
		ladder.call("covers", Vector2(432.0, 200.0))
		and ladder.call("covers", Vector2(432.0, FLOOR_Y))
		and not ladder.call("covers", Vector2(432.0, 70.0))
		and not ladder.call("covers", Vector2(432.0, FLOOR_Y + 1.0))
		and not ladder.call("covers", Vector2(400.0, 200.0))
		and bool(ladder.call("at_bottom", Vector2(432.0, FLOOR_Y)))
		and not bool(ladder.call("at_bottom", Vector2(432.0, 200.0)))
	)
	tree.root.remove_child(ladder)
	ladder.free()
	return _expect(ok, "ladder must cover feet from just above its top down to its bottom, and nothing else")


func test_ship_geometry_is_climbable_and_on_one_way_layer() -> Dictionary:
	var packed := load(SHIP_SCENE) as PackedScene
	var ship := packed.instantiate() as Node2D
	var jump_apex := 210.0 * 210.0 / (2.0 * 490.0)
	var quarterdeck := ship.get_node("Quarterdeck") as Node2D
	var yardarm := ship.get_node("Yardarm") as Node2D
	var crows_nest := ship.get_node("CrowsNest") as Node2D
	var ladder := ship.get_node("MastLadder") as Node2D
	var quarter_top := quarterdeck.position.y - 6.0
	var yard_top := yardarm.position.y - 3.0
	var nest_top := crows_nest.position.y - 3.0
	var ladder_x := ladder.position.x
	var ladder_top := ladder.position.y
	var ladder_bottom := ladder.position.y + float(ladder.get("rect_size").y)
	var ok: bool = (
		(FLOOR_Y - quarter_top) < jump_apex - 5.0
		and is_equal_approx(yard_top, 158.0)
		and is_equal_approx(nest_top, ladder_top)
		and is_equal_approx(ladder_bottom, FLOOR_Y)
		and ladder_x <= MAST_X and MAST_X <= ladder_x + float(ladder.get("rect_size").x)
		and _is_one_way(quarterdeck)
		and _is_one_way(yardarm)
		and _is_one_way(crows_nest)
	)
	ship.free()
	return _expect(
		ok,
		"quarterdeck must be jumpable, the mast ladder must run from the deck to the crow's nest, and platforms must be one-way",
	)


func test_jonah_climbs_the_mast_and_stands_on_the_crows_nest() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var paths := SaveService.configure_slot_paths_for_tests("storm_mast_climb")
	_remove_paths(paths)
	for action in ["move_up", "move_down", "move_left", "move_right", "jump"]:
		if InputMap.has_action(action):
			Input.action_release(action)
	RunState.clear_unsafe_states()
	RunState.transient["dialogue_active"] = false
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.record_story_flag("ship.storm_framed", true)
	RunState.current_scene_id = "ship_deck"
	RunState.transient["restore_grace_remaining"] = 999.0
	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate() as Node2D
	tree.root.add_child(deck)
	await tree.process_frame
	# Framing must never lock the climb probe; dismiss if a page somehow opened.
	if bool(deck.get("_framing_active")):
		deck.call("complete_storm_framing_page")
		await tree.process_frame
	var player := deck.get_node("Player") as CharacterBody2D
	player.position = Vector2(MAST_X, FLOOR_Y)
	for _i in range(8):
		await tree.physics_frame

	# Face left before the climb so we can prove climbing clears left/right flip.
	player.set("facing", -1.0)
	var visual := player.get_node("Visual") as AnimatedSprite2D
	visual.flip_h = true
	Input.action_press("move_up")
	var saw_climb_up_facing := false
	for _i in range(480):
		await tree.physics_frame
		if bool(player.get("_climbing")) and visual != null:
			var climb_anim := str(visual.animation)
			if (
				not visual.flip_h
				and (climb_anim == "walk_up" or climb_anim == "idle_up")
			):
				saw_climb_up_facing = true
		if player.position.y <= 70.0:
			break
	for _i in range(40):
		await tree.physics_frame
	Input.action_release("move_up")
	for _i in range(60):
		await tree.physics_frame

	var final_y: float = player.position.y
	var on_floor: bool = player.is_on_floor()
	var reached_top := final_y <= 72.0
	var on_nest := on_floor and absf(final_y - 70.0) < 1.5
	var on_nest_x := absf(player.position.x - MAST_X) < 16.0

	deck.queue_free()
	await tree.process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(
		reached_top and on_nest and on_nest_x and saw_climb_up_facing,
		"holding up on the mast must climb facing up (Donkey Kong), land on the crow's nest (y=%.2f, floor=%s, up_facing=%s)"
		% [final_y, str(on_floor), str(saw_climb_up_facing)],
	)


func test_no_climb_without_a_ladder_under_the_feet() -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	RunState.reset_new_run(1, "Jonah", "jonah")
	RunState.record_story_flag("ship.storm_framed", true)
	RunState.current_scene_id = "ship_deck"
	RunState.transient["restore_grace_remaining"] = 999.0
	var deck := (load(GrayboxConfig.SHIP_DECK_SCENE) as PackedScene).instantiate() as Node2D
	tree.root.add_child(deck)
	await tree.process_frame
	var player := deck.get_node("Player") as CharacterBody2D
	player.position = Vector2(300.0, FLOOR_Y)
	await tree.physics_frame

	Input.action_press("move_up")
	for _i in range(60):
		await tree.physics_frame
	Input.action_release("move_up")

	var final_y: float = player.position.y
	var stayed_on_deck := absf(final_y - FLOOR_Y) < 0.5
	deck.queue_free()
	await tree.process_frame
	RunState.clear_unsafe_states()
	RunState.reset_new_run()
	return _expect(stayed_on_deck, "pressing up away from a ladder must not climb (y=%.2f)" % final_y)


func test_forecastle_is_a_jumpable_one_way_bow_clear_of_storm_spawns() -> Dictionary:
	var packed := load(SHIP_SCENE) as PackedScene
	var ship := packed.instantiate() as Node2D
	var forecastle := ship.get_node("Forecastle") as Node2D
	var left := forecastle.position.x - 24.0
	var right := forecastle.position.x + 24.0
	var top := forecastle.position.y - 6.0
	var jump_apex := 210.0 * 210.0 / (2.0 * 490.0)
	var spawns_clear := true
	for wave in GrayboxConfig.STORM_WAVES:
		for x in wave["spawn_x"]:
			# Demons are about 16 px wide, so keep an 8 px margin either side of the footprint.
			if float(x) > left - 8.0 and float(x) < right + 8.0:
				spawns_clear = false
	var ok: bool = (
		_is_one_way(forecastle)
		and is_equal_approx(left, 800.0)
		and is_equal_approx(right, 848.0)
		and (FLOOR_Y - top) < jump_apex - 5.0
		and spawns_clear
	)
	ship.free()
	return _expect(
		ok,
		"forecastle must be a jumpable one-way platform at x 800..848 with no storm Demon spawning under it",
	)


func _remove_paths(paths: Dictionary) -> void:
	var unique: Array[String] = []
	for key in paths:
		var path: String = str(paths[key])
		if unique.has(path):
			continue
		unique.append(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	if paths.has("directory"):
		DirAccess.remove_absolute(str(paths["directory"]))


func _is_one_way(platform: Node2D) -> bool:
	var body := platform as StaticBody2D
	if body == null or (body.collision_layer & ONE_WAY_BIT) == 0:
		return false
	var shape := platform.get_node_or_null("Collision") as CollisionShape2D
	return shape != null and shape.one_way_collision


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
