extends SceneTree

## Headless smoke (story 4.3): the prophet's SpriteFrames meet the art standards; on the top-down
## plane all eight directions show the right one of four facings (walk while moving, idle when
## still, diagonals horizontal, left mirrored) in agreement with the attack facing; in side-scroll
## idle / run / jump / fall / attack play with left mirrored; collision and reach are unchanged.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_player_anim.gd

const FRAMES := "res://art/characters/player/player.tres"
## name: minimum frame count (docs/art-standards.md §5).
const REQUIRED := {
	"idle_down": 2, "walk_down": 4, "idle_up": 2, "walk_up": 4,
	"idle_right": 2, "walk_right": 4,
	"idle": 2, "run": 4, "jump": 1, "fall": 1, "attack": 3,
}
const MOVE_ACTIONS := [&"move_left", &"move_right", &"move_up", &"move_down"]
## Pressed actions -> expected [walk animation, flip_h].
const PLANE_CASES := [
	[[&"move_down"], "walk_down", false],
	[[&"move_up"], "walk_up", false],
	[[&"move_right"], "walk_right", false],
	[[&"move_left"], "walk_right", true],
	[[&"move_right", &"move_down"], "walk_right", false],
	[[&"move_left", &"move_down"], "walk_right", true],
	[[&"move_right", &"move_up"], "walk_right", false],
	[[&"move_left", &"move_up"], "walk_right", true],
]


func _initialize() -> void:
	call_deferred("_run")


func _run():
	await process_frame
	_clear_autosave()

	if not _check_frames():
		return
	if not await _check_plane():
		return
	if not await _check_side_scroll():
		return

	_release_all()
	_clear_autosave()
	print("smoke_verify_player_anim: OK (frames to standard, 8-dir plane facings, side-scroll set, shapes unchanged)")
	quit(0)


func _check_frames() -> bool:
	var frames := load(FRAMES) as SpriteFrames
	if frames == null:
		return _fail("cannot load %s" % FRAMES)
	for anim in REQUIRED:
		if not frames.has_animation(anim):
			return _fail("missing animation %s" % anim)
		var n := frames.get_frame_count(anim)
		if n < int(REQUIRED[anim]):
			return _fail("%s needs at least %d frames, has %d" % [anim, REQUIRED[anim], n])
		for i in n:
			var tex := frames.get_frame_texture(anim, i)
			if tex == null or tex.get_size() != Vector2(16, 16):
				return _fail("%s frame %d should be 16x16" % [anim, i])
	return true


func _check_plane() -> bool:
	var player := await _mount("res://scenes/overworld.tscn")
	if player == null:
		return _fail("overworld: missing Player")
	var sprite := player.get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite == null:
		return _fail("player should have an AnimatedSprite2D named Sprite")
	if player.get_node_or_null("Visual") != null:
		return _fail("placeholder Visual rect should be gone")
	if not _check_shapes(player):
		return false

	for case in PLANE_CASES:
		var actions: Array = case[0]
		_release_all()
		for a in actions:
			Input.action_press(a)
		await _frames(6)
		var label := "+".join(actions)
		if String(sprite.animation) != case[1] or sprite.flip_h != case[2]:
			return _fail(
				"plane %s: expected %s flip=%s, got %s flip=%s"
				% [label, case[1], case[2], sprite.animation, sprite.flip_h]
			)
		if not sprite.is_playing():
			return _fail("plane %s: walk should be playing" % label)
		# Drawn facing agrees with the attack facing.
		var dir: Vector2 = player.call("get_facing_dir")
		var facing: String = player.call("plane_facing_name", dir)
		if not String(sprite.animation).ends_with(facing):
			return _fail("plane %s: sprite facing %s vs attack dir %s" % [label, sprite.animation, dir])
		if (dir.x < -0.01) != sprite.flip_h:
			return _fail("plane %s: mirror should follow attack dir %s" % [label, dir])
		_release_all()
		await _frames(3)
		var idle: String = case[1].replace("walk_", "idle_")
		if String(sprite.animation) != idle or sprite.flip_h != case[2]:
			return _fail("plane %s released: expected %s, got %s" % [label, idle, sprite.animation])
		player.velocity = Vector2.ZERO
	return true


func _check_side_scroll() -> bool:
	var player := await _mount("res://scenes/adventure_stub.tscn")
	if player == null:
		return _fail("adventure_stub: missing Player")
	var sprite := player.get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite == null:
		return _fail("adventure_stub: player Sprite missing")
	if not _check_shapes(player):
		return false
	await _frames(30)
	if not player.is_on_floor():
		return _fail("adventure_stub: player should settle on the floor")
	if String(sprite.animation) != "idle":
		return _fail("side idle: expected idle, got %s" % sprite.animation)

	Input.action_press(&"move_right")
	await _frames(6)
	if String(sprite.animation) != "run" or sprite.flip_h:
		return _fail("side right: expected run unmirrored, got %s flip=%s" % [sprite.animation, sprite.flip_h])
	Input.action_release(&"move_right")
	Input.action_press(&"move_left")
	await _frames(6)
	if String(sprite.animation) != "run" or not sprite.flip_h:
		return _fail("side left: expected run mirrored, got %s flip=%s" % [sprite.animation, sprite.flip_h])
	Input.action_release(&"move_left")
	await _frames(6)
	if String(sprite.animation) != "idle" or not sprite.flip_h:
		return _fail("side stop: expected idle still facing left, got %s" % sprite.animation)

	Input.action_press(&"jump")
	await _frames(3)
	Input.action_release(&"jump")
	if String(sprite.animation) != "jump":
		return _fail("side jump: expected jump, got %s" % sprite.animation)
	var saw_fall := false
	for _i in 90:
		await physics_frame
		if String(sprite.animation) == "fall":
			saw_fall = true
		if saw_fall and player.is_on_floor():
			break
	if not saw_fall:
		return _fail("side jump: never showed fall on the way down")
	await _frames(4)
	if String(sprite.animation) != "idle":
		return _fail("side land: expected idle, got %s" % sprite.animation)

	if not bool(player.call("try_attack")):
		return _fail("side attack: try_attack should start a swing")
	await _frames(2)
	if String(sprite.animation) != "attack":
		return _fail("side attack: expected attack, got %s" % sprite.animation)
	await _frames(30)
	if String(sprite.animation) != "idle":
		return _fail("side attack end: expected idle, got %s" % sprite.animation)
	return true


## Collision body, attack box and reach stay exactly as before the sprite (C4).
func _check_shapes(player: CharacterBody2D) -> bool:
	var body := player.get_node("CollisionShape2D") as CollisionShape2D
	var body_rect := body.shape as RectangleShape2D
	if body_rect == null or body_rect.size != Vector2(14, 22) or body.position != Vector2(0, -11):
		return _fail("body collision changed: %s at %s" % [body.shape, body.position])
	var hit := player.get_node("AttackHitbox/CollisionShape2D") as CollisionShape2D
	var hit_rect := hit.shape as RectangleShape2D
	if hit_rect == null or hit_rect.size != Vector2(18, 18):
		return _fail("attack hitbox shape changed")
	if not is_equal_approx(float(player.get_script().get_script_constant_map().get("ATTACK_REACH", 0.0)), 14.0):
		return _fail("attack reach changed")
	return true


func _mount(path: String) -> CharacterBody2D:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	if change_scene_to_file(path) != OK:
		return null
	await process_frame
	await process_frame
	await physics_frame
	return current_scene.get_node_or_null("Player") as CharacterBody2D if current_scene else null


## Mounting the overworld can autosave; leave no autosave behind (same as the other suites).
func _clear_autosave() -> void:
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		return
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(autosave_path):
		DirAccess.remove_absolute(autosave_path)


func _frames(n: int) -> void:
	for _i in n:
		await physics_frame


func _release_all() -> void:
	for a in MOVE_ACTIONS:
		Input.action_release(a)
	Input.action_release(&"jump")


func _fail(msg: String) -> bool:
	_release_all()
	push_error("smoke_verify_player_anim: %s" % msg)
	quit(1)
	return false
