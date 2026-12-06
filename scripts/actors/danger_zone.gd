extends Area2D

@export var damage := 1
var _damage_timer := 0.0


func _physics_process(delta: float) -> void:
	_damage_timer = maxf(0.0, _damage_timer - delta)
	if _damage_timer > 0.0:
		return
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(damage)
			_damage_timer = 0.65


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		_damage_timer = 0.65
