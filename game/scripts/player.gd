extends CharacterBody2D

const MOVE_SPEED := 220.0
const SPEED_BLESSING_MULT := 1.15
const JUMP_VELOCITY := -420.0
const ATTACK_DURATION := 0.2
const ATTACK_REACH := 28.0

var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var _facing := 1.0
var _attacking := false
var _hit_this_swing: Dictionary = {}
var _speed_blessed := false

@onready var _attack_hitbox: Area2D = $AttackHitbox
@onready var _attack_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D


func _ready() -> void:
	_attack_hitbox.monitoring = false
	_attack_shape.disabled = true
	_attack_hitbox.area_entered.connect(_on_attack_area_entered)
	_sync_attack_hitbox_pose()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += _gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var speed := get_move_speed()
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		_facing = signf(direction)
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)

	_sync_attack_hitbox_pose()

	if Input.is_action_just_pressed("attack"):
		try_attack()

	move_and_slide()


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



## Returns true if an attack swing started. False when already attacking or paused.
func try_attack() -> bool:
	if _attacking or get_tree().paused:
		return false
	_start_attack()
	return true


func _sync_attack_hitbox_pose() -> void:
	_attack_hitbox.position = Vector2(_facing * ATTACK_REACH, -22.0)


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
