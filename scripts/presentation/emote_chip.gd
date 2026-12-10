extends Node2D

## Emote chip (ported from the prototype's emote.gd): "!" or "?" in a small white paper bubble
## over a character's head. Pops in with a 4 px hop, holds about 0.8 s, then frees itself.
## Pausable so the pause menu freezes it.

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

const FONT_SIZE := 11
const EMBOLDEN := 0.6
const RADIUS := 3
const PAD := Vector2(3, 1)
## The chip's bottom sits this far above the character's origin (their feet): just over the head.
const HEAD_GAP := 20.0
const HOP_PX := 4.0
const POP_SEC := 0.2
const HOLD_SEC := 0.8

var _mark := "!"
var _variation: FontVariation
var _chip: Panel
var _label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	z_index = 60
	z_as_relative = false
	_variation = FontVariation.new()
	_variation.base_font = ThemeDB.fallback_font
	_variation.variation_embolden = EMBOLDEN
	_chip = Panel.new()
	_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiTheme.PAPER
	style.border_color = UiTheme.INK
	style.set_border_width_all(1)
	style.set_corner_radius_all(RADIUS)
	style.anti_aliasing = false
	_chip.add_theme_stylebox_override("panel", style)
	add_child(_chip)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_override("font", _variation)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", UiTheme.INK)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_chip.add_child(_label)
	visible = false


func play(mark: String) -> void:
	_mark = mark
	_label.text = mark
	var text_size := _variation.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE)
	var line_h := _variation.get_height(FONT_SIZE)
	var size := Vector2(ceilf(text_size.x) + PAD.x * 2.0 + 2.0, ceilf(line_h) + PAD.y * 2.0)
	_chip.size = size
	_chip.position = Vector2(-roundf(size.x * 0.5), -HEAD_GAP - size.y)
	_label.position = Vector2.ZERO
	_label.size = size
	_chip.pivot_offset = Vector2(size.x * 0.5, size.y)
	visible = true
	_chip.scale = Vector2(0.4, 0.4)
	var base_y := position.y
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_chip, "scale", Vector2.ONE, POP_SEC).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", base_y - HOP_PX, POP_SEC * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(self, "position:y", base_y, POP_SEC * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.chain().tween_interval(HOLD_SEC)
	await tween.finished
	visible = false
	queue_free()


func text() -> String:
	return _mark
