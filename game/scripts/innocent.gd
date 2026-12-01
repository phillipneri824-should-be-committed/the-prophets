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

	var base_y := position.y
	var tween := create_tween()
	tween.tween_property(self, "position:y", base_y - 18.0, 0.08)
	tween.tween_property(self, "position:y", base_y, 0.14)
	await tween.finished

	if bang:
		bang.visible = false
	_reacting = false


## Hook for later comedy chains; unused beyond counting for now.
func get_annoyance() -> int:
	return _annoyance
