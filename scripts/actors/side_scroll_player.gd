extends CharacterBody2D

@onready var attack_area: Area2D = $AttackArea

var facing := 1.0
var _attack_timer := 0.0
var _invulnerability_timer := 0.0


func _ready() -> void:
	global_position = RunState.consume_spawn("arena")
	attack_area.monitoring = false
	RunState.transient["player_hp"] = GrayboxConfig.STARTING_HP


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * GrayboxConfig.SIDE_SCROLL_SPEED
	if direction != 0.0:
		facing = signf(direction)
		attack_area.position.x = facing * 24.0
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = GrayboxConfig.SIDE_SCROLL_JUMP_VELOCITY
	if Input.is_action_just_pressed("attack"):
		attack_area.monitoring = true
		_attack_timer = GrayboxConfig.ATTACK_DURATION_SECONDS
	_update_attack(delta)
	_invulnerability_timer = maxf(0.0, _invulnerability_timer - delta)
	move_and_slide()


func take_damage(amount: int) -> void:
	if _invulnerability_timer > 0.0:
		return
	_invulnerability_timer = 0.65
	RunState.transient["player_hp"] = maxi(0, int(RunState.transient["player_hp"]) - amount)
	RunState.state_changed.emit()
	if RunState.transient["player_hp"] == 0:
		RunState.recover_at_checkpoint()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GrayboxConfig.SIDE_SCROLL_GRAVITY * delta
	else:
		velocity.y = maxf(velocity.y, 0.0)


func _update_attack(delta: float) -> void:
	if _attack_timer <= 0.0:
		return
	_attack_timer -= delta
	if _attack_timer <= 0.0:
		attack_area.monitoring = false


func _on_attack_area_body_entered(body: Node) -> void:
	if body != self and body.has_method("receive_attack"):
		body.receive_attack(GrayboxConfig.ATTACK_DAMAGE)
