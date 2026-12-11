extends CharacterBody2D

## Camera zoom for this view (decision 2026-12-10, camera rule): 1.5x in towns and side-scroll
## chapters; the overworld instance overrides it to 1.0x so the Near East reads as a larger map.
@export var camera_zoom := 1.5

@onready var attack_area: Area2D = $AttackArea
@onready var interaction_area: Area2D = $InteractionArea
@onready var visual: AnimatedSprite2D = $Visual

var facing := Vector2.DOWN
var _attack_timer: float = 0.0
var _controls_locked := false
var _walk_tween: Tween


func _ready() -> void:
	global_position = RunState.consume_spawn(RunState.current_scene_id)
	attack_area.monitoring = false
	var cam := get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.zoom = Vector2.ONE * camera_zoom
	_update_animation()


func _physics_process(_delta: float) -> void:
	if (
		_controls_locked
		or RunState.blocks_player_control()
		or bool(RunState.transient.get("dialogue_active", false))
	):
		if _walk_tween == null or not _walk_tween.is_running():
			velocity = Vector2.ZERO
		_update_animation()
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction.normalized() * GrayboxConfig.TOP_DOWN_SPEED
	if direction != Vector2.ZERO:
		face(direction)
		attack_area.position = facing * 24.0 + Vector2(0, -16)
		interaction_area.position = facing * 20.0 + Vector2(0, -16)
	move_and_slide()
	_update_animation()

	if Input.is_action_just_pressed("attack"):
		_begin_attack()
	if _attack_timer > 0.0:
		_attack_timer -= _get_process_delta()
		if _attack_timer <= 0.0:
			attack_area.monitoring = false
	if Input.is_action_just_pressed("interact"):
		_interact_nearby()


func set_controls_locked(locked: bool) -> void:
	_controls_locked = locked
	if locked:
		velocity = Vector2.ZERO
	_update_animation()


func face(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	facing = (
		Vector2(direction.x, 0.0)
		if absf(direction.x) > absf(direction.y)
		else Vector2(0.0, direction.y)
	)
	_update_animation()


func hop(amount: float = 4.0) -> void:
	if visual == null:
		return
	var base_y := visual.position.y
	var tween := create_tween()
	tween.tween_property(visual, "position:y", base_y - amount, 0.08)
	tween.tween_property(visual, "position:y", base_y, 0.1)


func walk_to(target: Vector2, speed: float = 48.0) -> Tween:
	stop_walk()
	var distance := global_position.distance_to(target)
	var duration := distance / maxf(speed, 1.0)
	if duration <= 0.0:
		global_position = target
		return null
	face(target - global_position)
	_walk_tween = create_tween()
	_walk_tween.tween_property(self, "global_position", target, duration)
	_walk_tween.tween_callback(_on_walk_finished)
	_update_animation()
	return _walk_tween


func stop_walk() -> void:
	if _walk_tween != null and _walk_tween.is_valid():
		_walk_tween.kill()
	_walk_tween = null
	velocity = Vector2.ZERO
	_update_animation()


func _on_walk_finished() -> void:
	_walk_tween = null
	_update_animation()


static func _plane_facing_name(dir: Vector2) -> String:
	if absf(dir.x) > 0.01:
		return "right"
	return "up" if dir.y < 0.0 else "down"


func _update_animation() -> void:
	if visual == null or visual.sprite_frames == null:
		return
	var walking := _walk_tween != null and _walk_tween.is_valid() and _walk_tween.is_running()
	var moving := velocity.length() > 1.0 or walking
	var anim := ("walk_" if moving else "idle_") + _plane_facing_name(facing)
	visual.flip_h = facing.x < -0.01
	var looping := visual.sprite_frames.get_animation_loop(anim)
	if visual.animation != StringName(anim) or (looping and not visual.is_playing()):
		visual.play(anim)


func take_damage(_amount: int) -> void:
	pass


func _begin_attack() -> void:
	attack_area.monitoring = true
	_attack_timer = GrayboxConfig.ATTACK_DURATION_SECONDS


func _interact_nearby() -> void:
	# Story interactables in reach take E first. Ambient villagers only answer when none does.
	for body in interaction_area.get_overlapping_bodies():
		if _takes_e(body):
			body.interact()
			return
	var greeter := greet_target()
	if greeter != null:
		greeter.interact()


## A story interactable that would act on E. Villagers are not story interactables, and an
## interactable that reports it cannot act (can_interact() false) does not take E from them.
func _takes_e(body: Node) -> bool:
	if not body.has_method("interact") or body.is_in_group("village_villager"):
		return false
	return not body.has_method("can_interact") or bool(body.call("can_interact"))


## The nearest villager that can greet Jonah right now. Null when a story interactable is in reach,
## because that one takes E. Villagers call this too, so the prompt and the E press always agree.
func greet_target() -> Node:
	# Same gates as _physics_process: no E while controls are locked or a chat is open.
	if _controls_locked or RunState.blocks_player_control() or bool(RunState.transient.get("dialogue_active", false)):
		return null
	var best: Node = null
	var best_distance := INF
	for body in interaction_area.get_overlapping_bodies():
		if _takes_e(body):
			return null
		if not body.is_in_group("village_villager") or not body.has_method("can_greet") or not bool(body.call("can_greet")):
			continue
		var distance := (body as Node2D).global_position.distance_squared_to(global_position)
		if distance < best_distance:
			best_distance = distance
			best = body
	return best


func _on_attack_area_body_entered(body: Node) -> void:
	if body != self and body.has_method("receive_attack"):
		body.receive_attack(GrayboxConfig.ATTACK_DAMAGE)


func _get_process_delta() -> float:
	return get_physics_process_delta_time()
