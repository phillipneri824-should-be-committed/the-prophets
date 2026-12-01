extends Area2D

## Clearly supernatural foe. Light hit → brief squash/flash → banished.
## Not an RPG enemy: no HP bar, score, or progression.

var _defeated := false


func receive_hit() -> void:
	if _defeated:
		return
	_defeated = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape:
		shape.set_deferred("disabled", true)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.35, 0.35), 0.1)
	tween.tween_property(self, "modulate", Color(1.4, 0.6, 1.6, 1.0), 0.08)
	tween.chain().set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	tween.tween_property(self, "scale", Vector2(0.2, 0.2), 0.12)
	await tween.finished
	queue_free()
