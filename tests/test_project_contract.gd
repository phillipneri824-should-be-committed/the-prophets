extends RefCounted


const DIRECTIONAL_BINDINGS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
}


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
	if GrayboxConfig.WORLD_TILE != 16.0:
		failures.append("world tile is not the 16 px prototype baseline")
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


func test_directional_actions_bind_wasd_and_arrows() -> Dictionary:
	var failures: Array[String] = []
	for action in DIRECTIONAL_BINDINGS:
		if not InputMap.has_action(action):
			failures.append("%s action is missing" % action)
			continue
		for expected_key in DIRECTIONAL_BINDINGS[action]:
			var found := false
			for input_event in InputMap.action_get_events(action):
				if input_event is InputEventKey and input_event.keycode == expected_key:
					found = true
					break
			if not found:
				failures.append(
					"%s is missing %s" % [action, OS.get_keycode_string(expected_key)]
				)
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func test_injected_wasd_and_arrows_activate_directional_actions_equally() -> Dictionary:
	var failures: Array[String] = []
	for action in DIRECTIONAL_BINDINGS:
		var wasd_strength := await _inject_key_strength(action, DIRECTIONAL_BINDINGS[action][0])
		var arrow_strength := await _inject_key_strength(action, DIRECTIONAL_BINDINGS[action][1])
		if not is_equal_approx(wasd_strength, 1.0):
			failures.append(
				"%s WASD key %s did not activate"
				% [action, OS.get_keycode_string(DIRECTIONAL_BINDINGS[action][0])]
			)
		if not is_equal_approx(arrow_strength, 1.0):
			failures.append(
				"%s arrow key %s did not activate"
				% [action, OS.get_keycode_string(DIRECTIONAL_BINDINGS[action][1])]
			)
		if not is_equal_approx(wasd_strength, arrow_strength):
			failures.append(
				"%s strength differs: %s=%f, arrow=%f"
				% [
					action,
					OS.get_keycode_string(DIRECTIONAL_BINDINGS[action][0]),
					wasd_strength,
					arrow_strength,
				]
			)
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func test_attack_binds_z_and_f_but_not_j() -> Dictionary:
	var keycodes: Array[Key] = []
	for input_event in InputMap.action_get_events("attack"):
		if input_event is InputEventKey:
			keycodes.append((input_event as InputEventKey).keycode)
	var missing := keycodes.has(KEY_Z) == false or keycodes.has(KEY_F) == false
	return {
		"ok": not missing and not keycodes.has(KEY_J),
		"message": "attack must bind Z/F and exclude J",
	}


func test_puzzle_controls_bind_h_and_r() -> Dictionary:
	var failures: Array[String] = []
	for contract in [
		{"action": "hint", "key": KEY_H},
		{"action": "puzzle_reset", "key": KEY_R},
	]:
		var found := false
		for input_event in InputMap.action_get_events(contract.action):
			if input_event is InputEventKey and input_event.keycode == contract.key:
				found = true
				break
		if not found:
			failures.append("%s is not bound to %s" % [
				contract.action,
				OS.get_keycode_string(contract.key),
			])
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures),
	}


func test_title_keyboard_navigation_skips_disabled_continue_and_activates() -> Dictionary:
	var scene := load("res://scenes/graybox/title.tscn") as PackedScene
	if scene == null:
		return {"ok": false, "message": "title scene did not load"}
	var title := scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame

	var new_button: Button = title.get_node("MainMenu/NewButton")
	var continue_button: Button = title.get_node("MainMenu/ContinueButton")
	var activations := {"new": 0, "continue": 0}
	new_button.pressed.disconnect(title._start_new)
	continue_button.pressed.disconnect(title._continue)
	new_button.pressed.connect(func() -> void: activations["new"] += 1)
	continue_button.pressed.connect(func() -> void: activations["continue"] += 1)

	continue_button.disabled = true
	var failures: Array[String] = []
	await _inject_key(KEY_DOWN)
	if title.get_viewport().gui_get_focus_owner() != new_button:
		failures.append("disabled Continue participated in keyboard navigation")

	await _inject_key(KEY_SPACE)
	if activations["new"] != 1:
		failures.append("Space did not activate focused New Game exactly once")

	continue_button.disabled = false
	await _inject_key(KEY_RIGHT)
	if title.get_viewport().gui_get_focus_owner() != continue_button:
		failures.append("arrow navigation did not focus enabled Continue")
	await _inject_key(KEY_ENTER)
	if activations["continue"] != 1:
		failures.append("Enter did not activate focused Continue exactly once")

	title.queue_free()
	await Engine.get_main_loop().process_frame
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func test_arena_has_persistent_objective_and_controls_guidance() -> Dictionary:
	var scene := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	if scene == null:
		return {"ok": false, "message": "arena scene did not load"}
	var arena := scene.instantiate()
	var guide := arena.get_node_or_null("Guidance")
	if guide == null:
		arena.queue_free()
		return {"ok": false, "message": "arena guidance is missing"}
	var text := str(guide.text).to_lower()
	arena.queue_free()
	var required_terms := [
		"wasd",
		"arrow",
		"attack",
		"checkpoint",
		"gap",
		"town",
	]
	var failures: Array[String] = []
	for term in required_terms:
		if not text.contains(term):
			failures.append("arena guidance does not mention %s" % term)
	return {
		"ok": failures.is_empty(),
		"message": "; ".join(failures) if not failures.is_empty() else "",
	}


func _inject_key(keycode: Key) -> void:
	Input.parse_input_event(_key_event(keycode))
	await Engine.get_main_loop().process_frame
	var released := _key_event(keycode)
	released.pressed = false
	Input.parse_input_event(released)
	await Engine.get_main_loop().process_frame


func _inject_key_strength(action: String, keycode: Key) -> float:
	Input.parse_input_event(_key_event(keycode))
	await Engine.get_main_loop().process_frame
	var strength := Input.get_action_strength(action)
	var released := _key_event(keycode)
	released.pressed = false
	Input.parse_input_event(released)
	await Engine.get_main_loop().process_frame
	return strength


func _key_event(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event
