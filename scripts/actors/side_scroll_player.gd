extends CharacterBody2D

const PlayerCombatStateScript = preload("res://scripts/actors/player_combat_state.gd")
const PlayerAttackStateScript = preload("res://scripts/actors/player_attack_state.gd")

const ONE_WAY_LAYER := 3
const ONE_WAY_LAYER_BIT := 1 << (ONE_WAY_LAYER - 1)
const CLIMB_GROUP := "climb_ladders"
const CLIMB_SPEED := 70.0
const CLIMB_REGRAB_SECONDS := 0.25
const DROP_THROUGH_SECONDS := 0.2

@onready var attack_area: Area2D = $AttackArea
@onready var visual: AnimatedSprite2D = $Visual

## Camera zoom (decision 2026-12-10, camera rule): 1.5x in side-scroll chapters, as in towns.
@export var camera_zoom := 1.5

## Extra sideways velocity from a ship's list. Set by the storm deck each frame; 0 everywhere else.
var list_push := 0.0
var facing := 1.0
var _attack_state := PlayerAttackStateScript.new()
var _hit_targets: Dictionary = {}  # instance_id -> true, one hit per target per swing
var _combat: RefCounted
var _hit_tween: Tween
var _climbing := false
var _regrab_block := 0.0
var _drop_timer := 0.0
var _one_way_solid := true


func _ready() -> void:
	var scene_id := RunState.current_scene_id
	if scene_id.is_empty():
		scene_id = "arena"
	global_position = RunState.consume_spawn(scene_id)
	attack_area.monitoring = false
	attack_area.position.x = facing * GrayboxConfig.ATTACK_REACH_PX * 0.5
	set_collision_mask_value(ONE_WAY_LAYER, true)
	var cam := get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.zoom = Vector2.ONE * camera_zoom
		var bounds := GrayboxConfig.world_bounds(scene_id)
		cam.limit_left = int(bounds.position.x)
		cam.limit_top = int(bounds.position.y)
		cam.limit_right = int(bounds.end.x)
		cam.limit_bottom = int(bounds.end.y)
	_sync_combat_from_run_state()
	RunState.state_changed.connect(_sync_combat_from_run_state)
	_update_animation()


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_sync_combat_from_run_state):
		RunState.state_changed.disconnect(_sync_combat_from_run_state)


func _is_control_blocked() -> bool:
	return (
		RunState.blocks_player_control()
		or bool(RunState.transient.get("dialogue_active", false))
	)


func _physics_process(delta: float) -> void:
	_tick_restore_grace(delta)
	_drop_timer = maxf(0.0, _drop_timer - delta)
	if _is_control_blocked():
		_attack_state.cancel()
		attack_area.monitoring = false
		_climbing = false
		velocity = Vector2.ZERO
		_set_one_way_solid(true)
		_update_animation()
		return
	var direction := Input.get_axis("move_left", "move_right")
	var up := Input.is_action_pressed("move_up")
	var down := Input.is_action_pressed("move_down")
	_update_climb_state(delta, direction, up, down)
	if _climbing:
		velocity = Vector2(0.0, _climb_axis(up, down) * CLIMB_SPEED)
		if Input.is_action_just_pressed("jump"):
			_climbing = false
			_regrab_block = CLIMB_REGRAB_SECONDS
			velocity.y = GrayboxConfig.SIDE_SCROLL_JUMP_VELOCITY
	else:
		_apply_gravity(delta)
		velocity.x = direction * GrayboxConfig.SIDE_SCROLL_SPEED + list_push
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = GrayboxConfig.SIDE_SCROLL_JUMP_VELOCITY
		if Input.is_action_just_pressed("move_down") and is_on_floor() and _standing_on_one_way():
			_drop_timer = DROP_THROUGH_SECONDS
	if direction != 0.0 and _attack_state.can_turn():
		facing = signf(direction)
		attack_area.position.x = facing * GrayboxConfig.ATTACK_REACH_PX * 0.5
	if Input.is_action_just_pressed("attack") and _attack_state.request_attack():
		_hit_targets.clear()
	_attack_state.advance(delta)
	attack_area.monitoring = _attack_state.hitbox_active()
	_combat.advance(delta)
	RunState.transient["protection_remaining"] = _combat.protection_remaining
	# One-way platforms are passed through while climbing and during a drop-through.
	_set_one_way_solid(not _climbing and _drop_timer <= 0.0)
	move_and_slide()
	_update_animation()


## Starts and ends a climb. Climbing needs a ladder under the feet and no sideways input.
## Stepping sideways or jumping lets go; reaching the top or the bottom ends it on its own.
func _update_climb_state(delta: float, horizontal: float, up: bool, down: bool) -> void:
	_regrab_block = maxf(0.0, _regrab_block - delta)
	var ladder := _ladder_at_feet()
	if _climbing:
		var leave := ladder == null or horizontal != 0.0
		if not leave and is_on_floor() and not up and ladder.at_bottom(global_position):
			leave = true
		if leave:
			_climbing = false
		return
	if ladder == null or _regrab_block > 0.0 or horizontal != 0.0:
		return
	if up or (down and not ladder.at_bottom(global_position)):
		_climbing = true


func _ladder_at_feet() -> Node:
	for ladder in get_tree().get_nodes_in_group(CLIMB_GROUP):
		if ladder.has_method("covers") and ladder.covers(global_position):
			return ladder
	return null


func _climb_axis(up: bool, down: bool) -> float:
	return (1.0 if down else 0.0) - (1.0 if up else 0.0)


func _standing_on_one_way() -> bool:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var body := hit.get_collider() as CollisionObject2D
		if body != null and (body.collision_layer & ONE_WAY_LAYER_BIT) != 0 and hit.get_normal().y < -0.5:
			return true
	return false


func _set_one_way_solid(solid: bool) -> void:
	if _one_way_solid == solid:
		return
	_one_way_solid = solid
	set_collision_mask_value(ONE_WAY_LAYER, solid)


## Storm restore grace (E3-S02, §6.7): no damage while it runs. It is game time, so it does not tick
## while paused (physics does not run when the tree is paused).
func is_restore_grace_active() -> bool:
	return float(RunState.transient.get("restore_grace_remaining", 0.0)) > 0.0


func _tick_restore_grace(delta: float) -> void:
	if not is_restore_grace_active():
		return
	RunState.transient["restore_grace_remaining"] = maxf(
		0.0, float(RunState.transient["restore_grace_remaining"]) - delta
	)


func take_damage(amount: int) -> void:
	if is_restore_grace_active():
		return
	_combat.hp = int(RunState.transient.get("player_hp", _combat.hp))
	_combat.protection_remaining = float(
		RunState.transient.get("protection_remaining", _combat.protection_remaining)
	)
	var outcome: Dictionary = _combat.receive_hit(amount)
	if not outcome.damaged:
		return
	RunState.transient["player_hp"] = _combat.hp
	RunState.transient["protection_remaining"] = _combat.protection_remaining
	_play_hit_feedback()
	RunState.state_changed.emit()
	if outcome.defeated:
		RunState.recover_at_checkpoint()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GrayboxConfig.SIDE_SCROLL_GRAVITY * delta
	else:
		velocity.y = maxf(velocity.y, 0.0)


func _on_attack_area_body_entered(body: Node) -> void:
	if body == self or not body.has_method("receive_attack"):
		return
	var key := body.get_instance_id()
	if _hit_targets.has(key):
		return
	_hit_targets[key] = true
	body.receive_attack(GrayboxConfig.ATTACK_DAMAGE)


func _sync_combat_from_run_state() -> void:
	_combat = PlayerCombatStateScript.new(
		int(RunState.transient.get("player_hp", GrayboxConfig.STARTING_HP))
	)
	_combat.protection_remaining = float(
		RunState.transient.get("protection_remaining", 0.0)
	)
	visual.modulate = Color.WHITE


func _play_hit_feedback() -> void:
	if _hit_tween != null:
		_hit_tween.kill()
	_hit_tween = create_tween()
	_hit_tween.tween_property(visual, "modulate", Color(1.0, 0.45, 0.45), 0.08)
	_hit_tween.tween_property(visual, "modulate", Color.WHITE, 0.1)


func _update_animation() -> void:
	if visual == null or visual.sprite_frames == null:
		return
	var anim: String
	if _attack_state.phase != PlayerAttackStateScript.Phase.IDLE:
		anim = "attack"
	elif _is_control_blocked():
		anim = "idle"
	elif _climbing:
		# Donkey Kong-style: always face up the ladder (back-view), never left/right.
		anim = "walk_up" if absf(velocity.y) > 1.0 else "idle_up"
	elif not is_on_floor():
		anim = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 1.0:
		anim = "run"
	else:
		anim = "idle"
	if _climbing:
		visual.flip_h = false
	else:
		visual.flip_h = facing < 0.0
	var looping := visual.sprite_frames.get_animation_loop(anim)
	if visual.animation != StringName(anim) or (looping and not visual.is_playing()):
		visual.play(anim)
