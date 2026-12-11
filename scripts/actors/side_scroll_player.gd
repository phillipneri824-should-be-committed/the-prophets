extends CharacterBody2D

const PlayerCombatStateScript = preload("res://scripts/actors/player_combat_state.gd")
const PlayerAttackStateScript = preload("res://scripts/actors/player_attack_state.gd")

@onready var attack_area: Area2D = $AttackArea
@onready var visual: AnimatedSprite2D = $Visual

## Camera zoom (decision 2026-12-10, camera rule): 1.5x in side-scroll chapters, as in towns.
@export var camera_zoom := 1.5

var facing := 1.0
var _attack_state := PlayerAttackStateScript.new()
var _hit_targets: Dictionary = {}  # instance_id -> true, one hit per target per swing
var _combat: RefCounted
var _hit_tween: Tween


func _ready() -> void:
	var scene_id := RunState.current_scene_id
	if scene_id.is_empty():
		scene_id = "arena"
	global_position = RunState.consume_spawn(scene_id)
	attack_area.monitoring = false
	attack_area.position.x = facing * GrayboxConfig.ATTACK_REACH_PX * 0.5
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
	if _is_control_blocked():
		_attack_state.cancel()
		attack_area.monitoring = false
		velocity = Vector2.ZERO
		_update_animation()
		return
	_apply_gravity(delta)
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * GrayboxConfig.SIDE_SCROLL_SPEED
	if direction != 0.0 and _attack_state.can_turn():
		facing = signf(direction)
		attack_area.position.x = facing * GrayboxConfig.ATTACK_REACH_PX * 0.5
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = GrayboxConfig.SIDE_SCROLL_JUMP_VELOCITY
	if Input.is_action_just_pressed("attack") and _attack_state.request_attack():
		_hit_targets.clear()
	_attack_state.advance(delta)
	attack_area.monitoring = _attack_state.hitbox_active()
	_combat.advance(delta)
	RunState.transient["protection_remaining"] = _combat.protection_remaining
	move_and_slide()
	_update_animation()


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
	elif not is_on_floor():
		anim = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 1.0:
		anim = "run"
	else:
		anim = "idle"
	visual.flip_h = facing < 0.0
	var looping := visual.sprite_frames.get_animation_loop(anim)
	if visual.animation != StringName(anim) or (looping and not visual.is_playing()):
		visual.play(anim)
