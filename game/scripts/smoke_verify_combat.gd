extends SceneTree

## Headless smoke: light attack hits demon (defeat) and innocent (react, still present).
## Story 4.5: both read without labels: the demon's sprite carries the reserved demon accents,
## friendly sprites never do; demon plays hit then defeat, innocent plays react.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_combat.gd

## Reserved demon accents (docs/art-standards.md §6): magenta, acid green, ember red.
const DEMON_ACCENTS := ["d176d0", "43e1b3", "69ffd4", "e84537", "ff706d"]
const FRIENDLY_SHEETS := [
	"res://art/characters/innocents/sheep.png",
	"res://art/characters/npcs/harbor_friend.png",
	"res://art/characters/player/player.png",
]
const DEMON_SHEET := "res://art/characters/demons/imp.png"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not InputMap.has_action(&"attack"):
		push_error("smoke_verify_combat: InputMap missing action attack")
		quit(1)
		return

	var packed := load("res://scenes/sample_space.tscn") as PackedScene
	if packed == null:
		push_error("smoke_verify_combat: failed to load sample_space.tscn")
		quit(1)
		return

	var root := packed.instantiate()
	get_root().add_child(root)
	await process_frame
	await process_frame

	var player := root.get_node_or_null("Player") as CharacterBody2D
	var demon := root.get_node_or_null("World/Demon") as Area2D
	var innocent := root.get_node_or_null("World/Innocent") as Area2D
	var fail_pit := root.get_node_or_null("World/FailPit") as Area2D
	var checkpoint := root.get_node_or_null("World/CheckpointMid") as Area2D
	if player == null or demon == null or innocent == null:
		push_error("smoke_verify_combat: missing Player, Demon, or Innocent")
		quit(1)
		return
	if fail_pit == null or checkpoint == null:
		push_error("smoke_verify_combat: FailPit / CheckpointMid must remain")
		quit(1)
		return

	if not demon.has_method("receive_hit"):
		push_error("smoke_verify_combat: Demon missing receive_hit")
		quit(1)
		return
	if not innocent.has_method("react_to_hit"):
		push_error("smoke_verify_combat: Innocent missing react_to_hit")
		quit(1)
		return

	# Visual read without labels (story 4.5, C2): sprites, animations and reserved accents.
	var visual_error := _check_visuals(demon, innocent)
	if visual_error != "":
		push_error("smoke_verify_combat: %s" % visual_error)
		quit(1)
		return
	var demon_sprite := demon.get_node("Sprite") as AnimatedSprite2D
	var innocent_sprite := innocent.get_node("Sprite") as AnimatedSprite2D

	# Pause during attack: try_attack ignored while tree paused; resume safe.
	player.global_position = Vector2(305, 250)
	player.velocity = Vector2.ZERO
	paused = true
	var started_while_paused: bool = bool(player.call("try_attack"))
	paused = false
	await physics_frame
	if started_while_paused:
		push_error("smoke_verify_combat: try_attack must refuse while paused")
		quit(1)
		return
	if not is_instance_valid(demon) or demon.get_parent() == null:
		push_error("smoke_verify_combat: attack while paused must not defeat demon")
		quit(1)
		return

	# Face right toward Platform B targets and walk near the demon.
	player.global_position = Vector2(305, 250)
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	for _i in 8:
		await physics_frame
	Input.action_release("move_right")
	await physics_frame

	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	# Attack window + hit flash + defeat puff.
	var demon_anims := {}
	for _i in 36:
		await physics_frame
		if is_instance_valid(demon_sprite):
			demon_anims[String(demon_sprite.animation)] = true
	if not (demon_anims.has("hit") and demon_anims.has("defeat")):
		push_error("smoke_verify_combat: demon should play hit then defeat (saw %s)" % demon_anims.keys())
		quit(1)
		return

	if is_instance_valid(demon) and demon.get_parent() != null:
		push_error("smoke_verify_combat: demon should be defeated/banished after hit")
		quit(1)
		return

	if not is_instance_valid(innocent) or innocent.get_parent() == null:
		push_error("smoke_verify_combat: innocent must still be present after combat")
		quit(1)
		return

	# Hit the innocent with the same attack verb.
	player.global_position = Vector2(375, 250)
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	for _i in 6:
		await physics_frame
	Input.action_release("move_right")
	await physics_frame

	var annoyance_before: int = int(innocent.call("get_annoyance"))
	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	var innocent_anims := {}
	for _i in 24:
		await physics_frame
		innocent_anims[String(innocent_sprite.animation)] = true
	if not innocent_anims.has("react") or innocent_anims.has("defeat") or innocent_anims.has("hit"):
		push_error("smoke_verify_combat: innocent should play only react (saw %s)" % innocent_anims.keys())
		quit(1)
		return
	if String(innocent_sprite.animation) != "idle":
		push_error("smoke_verify_combat: innocent should return to idle after react")
		quit(1)
		return

	if not is_instance_valid(innocent) or innocent.get_parent() == null:
		push_error("smoke_verify_combat: innocent must not be removed by attack")
		quit(1)
		return
	var annoyance_after: int = int(innocent.call("get_annoyance"))
	if annoyance_after <= annoyance_before:
		push_error("smoke_verify_combat: innocent should react_to_hit (annoyance hook)")
		quit(1)
		return

	# Soft-fail during an active swing must cancel the hitbox (no post-respawn hits).
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		push_error("smoke_verify_combat: SaveGame missing")
		quit(1)
		return
	var demon_scene := load("res://scenes/demon.tscn") as PackedScene
	var world := root.get_node("World")
	var mid_demon := demon_scene.instantiate() as Area2D
	mid_demon.name = "DemonSoftFail"
	world.add_child(mid_demon)
	# At checkpoint: only reachable by a live hitbox that teleports with the player.
	mid_demon.global_position = Vector2(350, 255)
	save.call("set_checkpoint", "combat_cp", Vector2(360, 255))
	# Start swing far from the demon so the only risk is post-respawn overlap.
	player.global_position = Vector2(490, 250)
	player.velocity = Vector2.ZERO
	player.set("_facing", -1.0)
	if not bool(player.call("try_attack")):
		push_error("smoke_verify_combat: expected attack to start before soft-fail")
		quit(1)
		return
	await physics_frame
	if not is_instance_valid(mid_demon) or mid_demon.get_parent() == null:
		push_error("smoke_verify_combat: pre-respawn swing must not reach checkpoint demon")
		quit(1)
		return
	player.call("soft_fail_respawn")
	await physics_frame
	var hitbox := player.get_node_or_null("AttackHitbox") as Area2D
	var hit_shape := player.get_node_or_null("AttackHitbox/CollisionShape2D") as CollisionShape2D
	if hitbox == null or hitbox.monitoring or (hit_shape != null and not hit_shape.disabled):
		push_error("smoke_verify_combat: soft-fail must cancel attack hitbox")
		quit(1)
		return
	if bool(player.get("_attacking")):
		push_error("smoke_verify_combat: soft-fail must clear _attacking")
		quit(1)
		return
	for _i in 20:
		await physics_frame
	if not is_instance_valid(mid_demon) or mid_demon.get_parent() == null:
		push_error("smoke_verify_combat: cancelled swing must not defeat demon at checkpoint")
		quit(1)
		return

	player.global_position = Vector2(450, 360)
	player.velocity = Vector2.ZERO
	for _i in 8:
		await physics_frame
	var cp_pos: Vector2 = save.call("get_checkpoint_position")
	if player.global_position.distance_to(cp_pos) > 8.0:
		push_error(
			"smoke_verify_combat: soft-fail respawn broken after combat (got %s)"
			% player.global_position
		)
		quit(1)
		return

	print("smoke_verify_combat: OK (demon defeat + innocent react + soft-fail intact)")
	quit(0)


## Returns "" when both read correctly without labels, else the problem.
func _check_visuals(demon: Area2D, innocent: Area2D) -> String:
	for node in [demon, innocent]:
		if node.get_node_or_null("Sign") != null:
			return "%s should read without a text label" % node.name
		for child in node.get_children():
			if child is ColorRect:
				return "%s still has placeholder rect %s" % [node.name, child.name]
	var ds := demon.get_node_or_null("Sprite") as AnimatedSprite2D
	if ds == null:
		return "Demon needs an AnimatedSprite2D"
	for anim in ["idle", "hit", "defeat"]:
		if not ds.sprite_frames.has_animation(anim):
			return "Demon missing %s animation" % anim
	if ds.sprite_frames.get_frame_count(&"idle") < 2 or ds.sprite_frames.get_frame_count(&"defeat") < 3:
		return "Demon idle needs 2+ frames and defeat 3+"
	var frame_size := ds.sprite_frames.get_frame_texture(&"idle", 0).get_size()
	if frame_size.x < 24 or frame_size.y < 24 or frame_size.x > 32 or frame_size.y > 32:
		return "Demon frame should be 24-32 px per side (got %s)" % frame_size
	var isp := innocent.get_node_or_null("Sprite") as AnimatedSprite2D
	if isp == null or not isp.sprite_frames.has_animation(&"idle") or not isp.sprite_frames.has_animation(&"react"):
		return "Innocent needs an AnimatedSprite2D with idle and react"
	if isp.sprite_frames.has_animation(&"defeat") or isp.sprite_frames.has_animation(&"hit"):
		return "Innocent must not have demon-style hit/defeat animations"
	if _accents_in(DEMON_SHEET).size() < 2:
		return "Demon sheet should use the reserved demon accents"
	for path in FRIENDLY_SHEETS:
		var found := _accents_in(path)
		if not found.is_empty():
			return "%s uses reserved demon accents %s" % [path, found]
	return ""


func _accents_in(path: String) -> Array:
	var tex := load(path) as Texture2D
	if tex == null:
		return ["<missing %s>" % path]
	var img := tex.get_image()
	var found := {}
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var hex := c.to_html(false).to_lower()
			if hex in DEMON_ACCENTS:
				found[hex] = true
	return found.keys()
