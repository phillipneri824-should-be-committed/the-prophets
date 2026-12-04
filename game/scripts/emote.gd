extends Node2D

## Emote chip (story 6.3; DESIGN.md emote, EXPERIENCE.md Emote): "!" or "?" in a small white chip
## over a character's head. It pops in with a 4 px hop, holds about 0.8 s, then goes. Spawned as a
## child of the character, so it follows them; its tweens are bound to it, so the pause menu
## freezes it and a scene change frees it.
##   var chip := Emote.spawn(jonah, "!")
##   await chip.play()

const PAPER := Color("#FFFFFF")
const INK := Color("#3F2631")
const OUTLINE := Color("#3F2631")
const FONT_SIZE := 11
const EMBOLDEN := 0.6
const RADIUS := 3
const PAD := Vector2(3, 1)
## The chip's bottom sits this far above the character's origin (their feet): just over the head.
const HEAD_GAP := 20.0
const HOP_PX := 4.0
const POP_SEC := 0.2
const HOLD_SEC := 0.8

signal done

var mark := "!"
var _chip: Panel
var _label: Label
var _played := false


## A new chip over target (not yet playing). Call play() and await it.
static func spawn(target: Node2D, mark_text: String) -> Node2D:
	var chip: Node2D = load("res://scripts/emote.gd").new()
	chip.name = "Emote"
	chip.mark = mark_text
	target.add_child(chip)
	return chip


func _ready() -> void:
	z_index = 60
	z_as_relative = false
	var variation := FontVariation.new()
	variation.base_font = ThemeDB.fallback_font
	variation.variation_embolden = EMBOLDEN
	_chip = Panel.new()
	_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = OUTLINE
	style.set_border_width_all(1)
	style.set_corner_radius_all(RADIUS)
	style.anti_aliasing = false
	_chip.add_theme_stylebox_override("panel", style)
	add_child(_chip)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_override("font", variation)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", INK)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.text = mark
	_chip.add_child(_label)
	var text_size := variation.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE)
	var line_h := variation.get_height(FONT_SIZE)
	var size := Vector2(ceilf(text_size.x) + PAD.x * 2.0 + 2.0, ceilf(line_h) + PAD.y * 2.0)
	_chip.size = size
	_chip.position = Vector2(-roundf(size.x * 0.5), -HEAD_GAP - size.y)
	_label.position = Vector2.ZERO
	_label.size = size
	_chip.pivot_offset = Vector2(size.x * 0.5, size.y)
	visible = false


## Pop in with the hop, hold, then go. Resolves when the chip is gone.
func play() -> void:
	if _played:
		return
	_played = true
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
	done.emit()
	queue_free()


func is_showing() -> bool:
	return visible


func text() -> String:
	return mark
