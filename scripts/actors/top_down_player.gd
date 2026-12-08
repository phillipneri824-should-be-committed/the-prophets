extends CharacterBody2D

@onready var attack_area: Area2D = $AttackArea
@onready var interaction_area: Area2D = $InteractionArea

var facing := Vector2.DOWN
var _attack_timer: float = 0.0


func _ready() -> void:
	global_position = RunState.consume_spawn("town")
	attack_area.monitoring = false


func _physics_process(_delta: float) -> void:
	if RunState.blocks_player_control():
		velocity = Vector2.ZERO
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction.normalized() * GrayboxConfig.TOP_DOWN_SPEED
	if direction != Vector2.ZERO:
		facing = Vector2(direction.x, 0.0) if absf(direction.x) > absf(direction.y) else Vector2(
			0.0, direction.y
		)
		attack_area.position = facing * 24.0 + Vector2(0, -16)
		interaction_area.position = facing * 20.0 + Vector2(0, -16)
	move_and_slide()

	if Input.is_action_just_pressed("attack"):
		_begin_attack()
	if _attack_timer > 0.0:
		_attack_timer -= _get_process_delta()
		if _attack_timer <= 0.0:
			attack_area.monitoring = false
	if Input.is_action_just_pressed("interact"):
		_interact_nearby()


func take_damage(_amount: int) -> void:
	pass


func _begin_attack() -> void:
	attack_area.monitoring = true
	_attack_timer = GrayboxConfig.ATTACK_DURATION_SECONDS


func _interact_nearby() -> void:
	for body in interaction_area.get_overlapping_bodies():
		if body.has_method("interact"):
			body.interact()
			return


func _on_attack_area_body_entered(body: Node) -> void:
	if body != self and body.has_method("receive_attack"):
		body.receive_attack(GrayboxConfig.ATTACK_DAMAGE)


func _get_process_delta() -> float:
	return get_physics_process_delta_time()
