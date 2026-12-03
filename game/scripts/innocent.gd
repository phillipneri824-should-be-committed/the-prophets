extends Area2D

## Person/animal placeholder. Same attack verb as demons yields bounce/bleat only.
## `_annoyance` is reserved for later comedy escalation (anger → stampede).

var _annoyance := 0
var _reacting := false


func react_to_hit() -> void:
	_annoyance += 1
	if _reacting:
		return
	_reacting = true

	var bang := get_node_or_null("Bang") as Label
	if bang:
		bang.visible = true
	var sprite := get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames.has_animation(&"react"):
		sprite.play(&"react")

	var base_y := position.y
	var tween := create_tween()
	tween.tween_property(self, "position:y", base_y - 9.0, 0.08)
	tween.tween_property(self, "position:y", base_y, 0.14)
	await tween.finished

	if bang:
		bang.visible = false
	if sprite != null and sprite.sprite_frames.has_animation(&"idle"):
		sprite.play(&"idle")
	_reacting = false


## Hook for later comedy chains; unused beyond counting for now.
func get_annoyance() -> int:
	return _annoyance
