extends Control

signal line_closed

@onready var light: ColorRect = $HeavenLight
@onready var balloon: Panel = $HeavenBalloon
@onready var body: Label = $HeavenBalloon/HeavenBody


func _ready() -> void:
	visible = true
	light.modulate.a = 0.0
	balloon.visible = false
	body.text = ""


func light_in() -> void:
	var tween := create_tween()
	tween.tween_property(light, "modulate:a", 0.7, 0.2)
	await tween.finished


func light_out() -> void:
	var tween := create_tween()
	tween.tween_property(light, "modulate:a", 0.0, 0.2)
	await tween.finished


func show_line(text: String) -> void:
	balloon.visible = true
	body.text = text


func hide_balloon() -> void:
	balloon.visible = false
	body.text = ""


func abort() -> void:
	hide_balloon()
	light.modulate.a = 0.0


func advance_line() -> void:
	line_closed.emit()
