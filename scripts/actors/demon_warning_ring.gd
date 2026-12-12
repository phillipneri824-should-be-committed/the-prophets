extends Node2D

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

const RING_RADIUS := 12.0
const RING_WIDTH := 2.0
const RING_SEGMENTS := 24

var active: bool = false
var progress: float = 0.0
var ring_color: Color = UiTheme.GOLD_BORDER


func set_warning(is_active: bool, fill_progress: float) -> void:
	var clamped := clampf(fill_progress, 0.0, 1.0)
	if active == is_active and is_equal_approx(progress, clamped):
		return
	active = is_active
	progress = clamped
	queue_redraw()


func _draw() -> void:
	if not active or progress <= 0.0:
		return
	var start_angle := -PI * 0.5
	var end_angle := start_angle + TAU * progress
	draw_arc(Vector2.ZERO, RING_RADIUS, start_angle, end_angle, RING_SEGMENTS, ring_color, RING_WIDTH, false)
