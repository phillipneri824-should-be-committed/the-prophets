extends Node2D

const HOLD_SECONDS := 0.25
const HOP_PX := 4.0

@onready var label: Label = $Label


func play(mark: String) -> void:
	label.text = mark
	visible = true
	var base_y := position.y
	var tween := create_tween()
	tween.tween_property(self, "position:y", base_y - HOP_PX, 0.08)
	tween.tween_property(self, "position:y", base_y, 0.1)
	tween.tween_interval(HOLD_SECONDS)
	await tween.finished
	queue_free()
