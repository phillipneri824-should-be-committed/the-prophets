extends CharacterBody2D

const MOVE_SPEED := 110.0
const SPEED_BLESSING_MULT := 1.15
const JUMP_VELOCITY := -210.0
const ATTACK_DURATION := 0.2
const ATTACK_REACH := 14.0

## Overworld / hub towns: walk a top-down plane in eight directions (WASD), no gravity.
## Adventure chapters leave this off and keep side-scroller physics.
@export var top_down := false
## Open question (epic R4): jumping on map/town planes is undecided — stubbed OFF.
## When true on a top-down plane, jump plays a short cosmetic hop (no physics change).
@export var allow_plane_jump := false

var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _facing := 1.0
var _facing_dir := Vector2.RIGHT
var _hop_tween: Tween
var _attacking := false
var _hit_this_swing: Dictionary = {}
var _speed_blessed := false
## Chats and story scenes lock the controls (story 6.2): no walking, jumping, hopping or attacking.
var _controls_locked := false
## A scripted walk (story 6.4, walk_to) is moving Jonah: the walk animation plays though he is locked.
var _walk_tween: Tween

@onready var _attack_hitbox: Area2D = $AttackHitbox
@onready var _attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var _sprite: AnimatedSprite2D = get_node_or_null("Sprite") as AnimatedSprite2D


func _ready() -> void:
	_attack_hitbox.monitoring = false
	_attack_shape.disabled = true
	_attack_hitbox.area_entered.connect(_on_attack_area_entered)
	if top_down:
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_sync_attack_hitbox_pose()
	_update_animation()


func _physics_process(delta: float) -> void:
	if top_down:
		_physics_top_down()
		return

	# Lock freezes Jonah in place, including mid-jump (story 6.2). Gravity would keep a fall going.
	if _controls_locked:
		velocity = Vector2.ZERO
		move_and_slide()
		_update_animation()
		return

	if not is_on_floor():
		velocity.y += _gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var speed := get_move_speed()
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		_facing = signf(direction)
		_facing_dir = Vector2(_facing, 0.0)
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)

	_sync_attack_hitbox_pose()

	if Input.is_action_just_pressed("attack"):
		try_attack()

	move_and_slide()
	_update_animation()


func _physics_top_down() -> void:
	if _controls_locked:
		velocity = Vector2.ZERO
		_update_animation()
		return

	var speed := get_move_speed()
	# get_vector clamps to unit length, so diagonals match cardinal speed.
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir != Vector2.ZERO:
		_facing_dir = _snap_8(dir)
		if absf(dir.x) > 0.01:
			_facing = signf(dir.x)
		velocity = dir * speed
	else:
		velocity = velocity.move_toward(Vector2.ZERO, speed)

	if allow_plane_jump and Input.is_action_just_pressed("jump"):
		_plane_hop()

	_sync_attack_hitbox_pose()

	if Input.is_action_just_pressed("attack"):
		try_attack()

	move_and_slide()
	_update_animation()


## Lock or unlock the controls. Locking stops Jonah where he stands, idle (story 6.2; story 6.3
## reuses it for scenes).
func set_controls_locked(locked: bool) -> void:
	_controls_locked = locked
	if not locked:
		return
	velocity = Vector2.ZERO
	_cancel_attack()
	_update_animation()


func is_controls_locked() -> bool:
	return _controls_locked


func get_facing_dir() -> Vector2:
	return _facing_dir


## Turn to face dir and stand idle that way (story scenes, 6.3). Used while locked.
func face(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	if absf(dir.x) > 0.01:
		_facing = signf(dir.x)
	_facing_dir = _snap_8(dir) if top_down else Vector2(_facing, 0.0)
	_sync_attack_hitbox_pose()
	_update_animation()


## A small bounce of the Sprite, px high (story-scene emotes, 6.3). Visual only; works while locked.
## Returns the tween (null without a Sprite), so a caller may await its finished signal.
func hop(px: float = 4.0) -> Tween:
	var visual := get_node_or_null("Sprite") as Node2D
	if visual == null:
		return null
	if _hop_tween != null and _hop_tween.is_valid():
		_hop_tween.kill()
	var base_y := float(get_meta("_hop_base_y", visual.position.y))
	set_meta("_hop_base_y", base_y)
	visual.position.y = base_y
	_hop_tween = create_tween()
	_hop_tween.tween_property(visual, "position:y", base_y - px, 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_hop_tween.tween_property(visual, "position:y", base_y, 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	return _hop_tween


## Walk to target at speed px/s, facing the way and playing walk_* until there, then idle (story
## scenes, 6.4). Works while locked; no collision (scripted paths are kept clear). The tween is bound
## to the player, so the pause menu freezes it. Returns the tween; await its finished signal.
func walk_to(target: Vector2, speed: float = 48.0) -> Tween:
	stop_walk()
	var delta := target - global_position
	if delta.length() > 0.01:
		face(delta)
	_walk_tween = create_tween()
	_walk_tween.tween_property(self, "global_position", target, delta.length() / maxf(speed, 1.0))
	_walk_tween.tween_callback(_end_walk)
	_update_animation()
	return _walk_tween


## Stop a scripted walk where Jonah stands (a story scene aborted mid-walk).
func stop_walk() -> void:
	if _walk_tween != null and _walk_tween.is_valid():
		_walk_tween.kill()
	_end_walk()


func is_walking() -> bool:
	return _walk_tween != null and _walk_tween.is_valid() and _walk_tween.is_running()


func _end_walk() -> void:
	_walk_tween = null
	_update_animation()


static func _snap_8(dir: Vector2) -> Vector2:
	var step := PI / 4.0
	return Vector2.RIGHT.rotated(roundf(dir.angle() / step) * step)


## Drawn facing for the top-down plane (docs/art-standards.md §4): four facings, and
## diagonals show the horizontal one. Left is "right" mirrored, so this returns right/up/down.
static func plane_facing_name(dir: Vector2) -> String:
	if absf(dir.x) > 0.01:
		return "right"
	return "up" if dir.y < 0.0 else "down"


## Picks the standards-named animation from movement state. Visual only: no physics here.
func _update_animation() -> void:
	if _sprite == null:
		return
	var anim: String
	if top_down:
		var moving := velocity.length() > 1.0 or is_walking()
		anim = ("walk_" if moving else "idle_") + plane_facing_name(_facing_dir)
		_sprite.flip_h = _facing_dir.x < -0.01
	else:
		if _attacking:
			anim = "attack"
		elif _controls_locked and not is_walking():
			anim = "idle"
		elif not is_on_floor():
			anim = "jump" if velocity.y < 0.0 else "fall"
		elif absf(velocity.x) > 1.0:
			anim = "run"
		else:
			anim = "idle"
		_sprite.flip_h = _facing < 0.0
	# Restart only on a change, or if a looping animation was never started. One-shots
	# (jump, fall, attack) hold their last frame instead of replaying.
	var looping := _sprite.sprite_frames.get_animation_loop(anim)
	if _sprite.animation != StringName(anim) or (looping and not _sprite.is_playing()):
		_sprite.play(anim)


## Cosmetic hop on map planes (only when allow_plane_jump). Collision unchanged.
func _plane_hop() -> void:
	var visual := get_node_or_null("Sprite") as Node2D
	if visual == null:
		return
	if _hop_tween != null and _hop_tween.is_running():
		return
	var base_y := visual.position.y
	_hop_tween = create_tween()
	_hop_tween.tween_property(visual, "position:y", base_y - 7.0, 0.12)
	_hop_tween.tween_property(visual, "position:y", base_y, 0.12)


func get_move_speed() -> float:
	if _speed_blessed:
		return MOVE_SPEED * SPEED_BLESSING_MULT
	return MOVE_SPEED


func is_speed_blessed() -> bool:
	return _speed_blessed


func apply_speed_blessing() -> void:
	_speed_blessed = true


func clear_speed_blessing() -> void:
	_speed_blessed = false


func soft_fail_respawn() -> void:
	_cancel_attack()
	SaveGame.respawn_player(self)



## Returns true if an attack swing started. False when already attacking, locked or paused.
func try_attack() -> bool:
	if _attacking or _controls_locked or get_tree().paused:
		return false
	_start_attack()
	return true


func _sync_attack_hitbox_pose() -> void:
	if top_down:
		_attack_hitbox.position = Vector2(0.0, -11.0) + _facing_dir * ATTACK_REACH
	else:
		_attack_hitbox.position = Vector2(_facing * ATTACK_REACH, -11.0)


func _cancel_attack() -> void:
	if not _attacking:
		return
	var flash := _attack_hitbox.get_node_or_null("Visual") as CanvasItem
	_end_attack(flash)


func _start_attack() -> void:
	if get_tree().paused:
		return
	_attacking = true
	_hit_this_swing.clear()
	_sync_attack_hitbox_pose()
	_attack_shape.disabled = false
	_attack_hitbox.monitoring = true
	var flash := _attack_hitbox.get_node_or_null("Visual") as CanvasItem
	if flash:
		flash.visible = true
	# Physics needs a frame before overlapping areas are populated.
	await get_tree().physics_frame
	# Cancelled (soft-fail) or paused — do not apply hits or re-arm.
	if not _attacking:
		return
	if get_tree().paused:
		_end_attack(flash)
		return
	if is_instance_valid(_attack_hitbox):
		for area in _attack_hitbox.get_overlapping_areas():
			_apply_hit(area)
	await get_tree().create_timer(ATTACK_DURATION).timeout
	if not _attacking:
		return
	_end_attack(flash)


func _end_attack(flash: CanvasItem) -> void:
	if is_instance_valid(_attack_hitbox):
		_attack_hitbox.monitoring = false
		_attack_shape.disabled = true
		if flash and is_instance_valid(flash):
			flash.visible = false
	_hit_this_swing.clear()
	_attacking = false


func _on_attack_area_entered(area: Area2D) -> void:
	_apply_hit(area)


func _apply_hit(area: Area2D) -> void:
	if not _attacking:
		return
	if area == null or not is_instance_valid(area):
		return
	var id := area.get_instance_id()
	if _hit_this_swing.has(id):
		return
	_hit_this_swing[id] = true
	if area.has_method("receive_hit"):
		area.receive_hit()
	elif area.has_method("react_to_hit"):
		area.react_to_hit()
