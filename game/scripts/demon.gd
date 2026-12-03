extends Area2D

## Clearly supernatural foe. Light hit → hit flash → defeat puff → banished.
## Not an RPG enemy: no HP bar, score, or progression.

var _defeated := false

@onready var _sprite: AnimatedSprite2D = get_node_or_null("Sprite") as AnimatedSprite2D


func receive_hit() -> void:
	if _defeated:
		return
	_defeated = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", true)

	if _sprite != null and _sprite.sprite_frames.has_animation(&"hit") \
			and _sprite.sprite_frames.has_animation(&"defeat"):
		# Hit flash, then a puff of smoke (story 4.5: never gore).
		_sprite.play(&"hit")
		await _sprite.animation_finished
		_sprite.play(&"defeat")
		await _sprite.animation_finished
	else:
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(self, "scale", Vector2(1.35, 0.35), 0.1)
		tween.tween_property(self, "modulate:a", 0.0, 0.2)
		await tween.finished
	queue_free()


func is_defeated() -> bool:
	return _defeated
