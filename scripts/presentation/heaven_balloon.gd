class_name HeavenBalloon
extends Control

## God's voice (UX port of the prototype's heaven_balloon.gd, UX spec section 3.2): a soft light
## from the top edge and a balloon pinned top-centre with its tail going up off the screen. No
## figure, face or silhouette is ever drawn. The light fades over LIGHT_SEC and never flashes.
## The story runner owns input: advance() finishes the type-out, and the next press closes the
## line (line_closed). Pausable: the pause menu freezes the type-out, the fades and the sparkles.

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

signal line_closed

const WIDTH := 300.0
const TOP := 22.0
const BALLOON_RADIUS := 10
const BORDER_W := 2
const PAD_X := 11.0
const PAD_TOP := 7.0
const PAD_BOTTOM := 8.0
const MAX_LINES := 5
const TYPE_CPS := 30.0
const LIGHT_SEC := 0.6
const POP_SEC := 0.25
const TAIL_BASE := 10.0
const TAIL_TOP := 4.0
const BOB_PERIOD := 0.3
const TWINKLE_PERIOD := 1.2

var _light: Control
var _balloon: Control
var _glow_panel: Panel
var _outline_panel: Panel
var _body: Panel
var _text: Label
var _more: Label
var _tail: Control
var _sparkles: Control
var _font: Font
var _glow_texture: GradientTexture2D

var _typing := false
var _line_done := false
var _shown_chars := 0.0
var _anim_time := 0.0
var _pop_tween: Tween

## Light fade progress: 0 at the start of a fade, 1 when it has landed.
var _light_from := 0.0
var _light_to := 0.0
var _light_t := 1.0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_font = UiTheme.font(UiTheme.EMBOLDEN_HEAVEN)
	_build_light()
	_build_balloon()
	_light.modulate.a = 0.0
	_light.visible = false
	_balloon.visible = false


# --- light ---

## Fade the light in over LIGHT_SEC. Resolves when it is full.
func light_in() -> void:
	await _fade_light(1.0)


## Fade the light out over LIGHT_SEC. Resolves when it is gone.
func light_out() -> void:
	await _fade_light(0.0)


func is_light_on() -> bool:
	return _light.visible and _light.modulate.a > 0.0


func light_alpha() -> float:
	return _light.modulate.a if _light.visible else 0.0


func _fade_light(target: float) -> void:
	_light_from = _light.modulate.a
	_light_to = target
	_light_t = 0.0
	_light.visible = true
	# Progress is stepped in _process, so a pause freezes the fade and abort() can end it.
	while _light_t < 1.0:
		await get_tree().process_frame


func _step_light(delta: float) -> void:
	if _light_t >= 1.0:
		return
	_light_t = minf(1.0, _light_t + delta / LIGHT_SEC)
	var eased := 0.5 - 0.5 * cos(PI * _light_t)
	_light.modulate.a = lerpf(_light_from, _light_to, eased)
	if _light_t >= 1.0 and is_zero_approx(_light_to):
		_light.visible = false


# --- balloon ---

## Show God's line, typing out at TYPE_CPS. Pops the balloon in if it was hidden.
func show_line(text: String) -> void:
	_text.text = text
	_text.visible_characters = 0
	_shown_chars = 0.0
	_typing = not text.is_empty()
	_line_done = not _typing
	_more.visible = _line_done
	_layout()
	if not _balloon.visible:
		_balloon.visible = true
		_balloon.modulate.a = 0.0
		_balloon.scale = Vector2(0.9, 0.9)
		if _pop_tween != null and _pop_tween.is_valid():
			_pop_tween.kill()
		_pop_tween = create_tween().set_parallel(true)
		_pop_tween.tween_property(_balloon, "modulate:a", 1.0, POP_SEC)
		_pop_tween.tween_property(_balloon, "scale", Vector2.ONE, POP_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _line_done:
		_finish_line()


## One Enter / Space / E press: finish the type-out, or close a finished line. False when nothing is
## showing. Closing emits line_closed.
func advance() -> bool:
	if not _balloon.visible:
		return false
	if _typing:
		_finish_line()
		return true
	if _line_done:
		_line_done = false
		_more.visible = false
		line_closed.emit()
		return true
	return false


func is_showing() -> bool:
	return _balloon.visible


func is_typing() -> bool:
	return _balloon.visible and _typing


func is_line_done() -> bool:
	return _balloon.visible and _line_done


func line_text() -> String:
	return _text.text


func visible_characters() -> int:
	return _text.visible_characters


## The balloon body in screen pixels.
func balloon_rect() -> Rect2:
	return Rect2(_balloon.position, _body.size)


## The tail's top end, in screen pixels (above the screen's top edge).
func tail_top() -> Vector2:
	return _balloon.position + Vector2(_body.size.x * 0.5, -(TOP + 2.0))


func hide_balloon() -> void:
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	_balloon.visible = false
	_typing = false
	_line_done = false


## Stop at once: no balloon, no light (a scene aborted by Continue or Load).
func abort() -> void:
	hide_balloon()
	_light_t = 1.0
	_light_to = 0.0
	_light.modulate.a = 0.0
	_light.visible = false


func _finish_line() -> void:
	_typing = false
	_line_done = true
	_text.visible_characters = -1
	_more.visible = true
	_anim_time = 0.0


func _process(delta: float) -> void:
	_step_light(delta)
	if not _balloon.visible:
		return
	if _typing:
		_shown_chars += delta * TYPE_CPS
		if int(_shown_chars) >= _text.get_total_character_count():
			_finish_line()
		else:
			_text.visible_characters = int(_shown_chars)
	_anim_time += delta
	if _more.visible:
		_more.position.y = _more_base_y() + float(int(_anim_time / BOB_PERIOD) % 2)
	_sparkles.queue_redraw()


# --- building ---

func _build_light() -> void:
	_light = Control.new()
	_light.name = "Light"
	_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_light.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_light)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 0.98, 0.88, 0.72))
	gradient.set_color(1, Color(UiTheme.GOLD_GLOW, 0.0))
	gradient.add_point(0.55, Color(UiTheme.GOLD_GLOW, 0.28))
	_glow_texture = GradientTexture2D.new()
	_glow_texture.gradient = gradient
	_glow_texture.fill = GradientTexture2D.FILL_RADIAL
	_glow_texture.fill_from = Vector2(0.5, -0.06)
	_glow_texture.fill_to = Vector2(0.86, -0.06)
	_glow_texture.width = 640
	_glow_texture.height = 360
	_light.draw.connect(_draw_light)


func _draw_light() -> void:
	var rect := _light.get_rect()
	rect.position = Vector2.ZERO
	_light.draw_texture_rect(_glow_texture, rect, false)
	# Soft rays fanning down from above the top edge: brightest at the top, gone by the bottom.
	var origin := Vector2(rect.size.x * 0.5, -30.0)
	var ray_top := Color(UiTheme.GOLD_GLOW, 0.16)
	var ray_bottom := Color(UiTheme.GOLD_GLOW, 0.0)
	for i in 5:
		var spread := (float(i) - 2.0) * 0.32
		var dir := Vector2(sin(spread), cos(spread))
		var length := rect.size.y * 1.05
		var half := 6.0 + 10.0 * absf(float(i) - 2.0) * 0.5
		var side := Vector2(dir.y, -dir.x)
		var tip := origin + dir * length
		var pts := PackedVector2Array([origin - side * 2.0, origin + side * 2.0, tip + side * half, tip - side * half])
		var cols := PackedColorArray([ray_top, ray_top, ray_bottom, ray_bottom])
		_light.draw_polygon(pts, cols)


func _build_balloon() -> void:
	_balloon = Control.new()
	_balloon.name = "HeavenBalloon"
	_balloon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_balloon)

	_glow_panel = _panel(Color(UiTheme.GOLD_GLOW, 0.55), BALLOON_RADIUS + 4, 0, Color.TRANSPARENT)
	var glow_style := _glow_panel.get_theme_stylebox("panel") as StyleBoxFlat
	glow_style.set_expand_margin_all(4)
	glow_style.shadow_color = Color(UiTheme.GOLD_GLOW, 0.45)
	glow_style.shadow_size = 8
	_outline_panel = _panel(UiTheme.INK, BALLOON_RADIUS + 1, 0, Color.TRANSPARENT)
	(_outline_panel.get_theme_stylebox("panel") as StyleBoxFlat).set_expand_margin_all(1)
	_body = _panel(UiTheme.PAPER, BALLOON_RADIUS, BORDER_W, UiTheme.GOLD_BORDER)

	_text = Label.new()
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.add_theme_font_override("font", _font)
	_text.add_theme_font_size_override("font_size", 12)
	_text.add_theme_color_override("font_color", UiTheme.HEAVEN_INK)
	_text.add_theme_constant_override("line_spacing", 1)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_body.add_child(_text)

	_more = Label.new()
	_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_more.text = "▼"
	_more.add_theme_font_override("font", _font)
	_more.add_theme_font_size_override("font_size", UiTheme.SIZE_INDICATOR)
	_more.add_theme_color_override("font_color", UiTheme.GOLD_BORDER)
	_more.visible = false
	_body.add_child(_more)

	_tail = Control.new()
	_tail.name = "Tail"
	_tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tail.draw.connect(_draw_tail)
	_balloon.add_child(_tail)

	_sparkles = Control.new()
	_sparkles.name = "Sparkles"
	_sparkles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sparkles.draw.connect(_draw_sparkles)
	_balloon.add_child(_sparkles)


func _panel(bg: Color, radius: int, border: int, border_color: Color) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(radius)
	style.anti_aliasing = false
	if border > 0:
		style.border_color = border_color
		style.set_border_width_all(border)
	panel.add_theme_stylebox_override("panel", style)
	_balloon.add_child(panel)
	return panel


func _layout() -> void:
	var inner_w := WIDTH - PAD_X * 2.0
	var line_h := _font.get_height(12) + 1.0
	var wrapped := _font.get_multiline_string_size(_text.text, HORIZONTAL_ALIGNMENT_CENTER, inner_w, 12)
	var lines := maxi(1, int(roundf(wrapped.y / _font.get_height(12))))
	if lines > MAX_LINES:
		push_warning("HeavenBalloon: line runs to %d lines (max %d): %s" % [lines, MAX_LINES, _text.text])
	var inner_h := ceilf(line_h * lines)
	var size := Vector2(WIDTH, inner_h + PAD_TOP + PAD_BOTTOM)
	for panel in [_glow_panel, _outline_panel, _body]:
		(panel as Panel).position = Vector2.ZERO
		(panel as Panel).size = size
	_text.position = Vector2(PAD_X, PAD_TOP)
	_text.size = Vector2(inner_w, inner_h)
	_more.size = Vector2(8.0, _font.get_height(UiTheme.SIZE_INDICATOR))
	_more.position = Vector2(size.x - 13.0, _more_base_y())
	_tail.position = Vector2.ZERO
	_tail.size = size
	_sparkles.position = Vector2.ZERO
	_sparkles.size = size
	var view := get_viewport().get_visible_rect() if is_inside_tree() else Rect2(0, 0, 640, 360)
	_balloon.size = size
	_balloon.pivot_offset = Vector2(size.x * 0.5, 0.0)
	_balloon.position = Vector2(roundf(view.position.x + (view.size.x - size.x) * 0.5), view.position.y + TOP)
	_tail.queue_redraw()
	_light.queue_redraw()


func _more_base_y() -> float:
	return _body.size.y - _font.get_height(UiTheme.SIZE_INDICATOR) - 2.0


## The tail: tapered, paper inside gold sides, from the balloon's top up past the screen's edge.
func _draw_tail() -> void:
	var cx := roundf(_body.size.x * 0.5)
	var bottom := float(BORDER_W) + 1.0
	var top := -(TOP + 4.0)
	var pts := PackedVector2Array([
		Vector2(cx - TAIL_BASE * 0.5, bottom), Vector2(cx + TAIL_BASE * 0.5, bottom),
		Vector2(cx + TAIL_TOP * 0.5, top), Vector2(cx - TAIL_TOP * 0.5, top),
	])
	_tail.draw_colored_polygon(pts, UiTheme.PAPER)
	_tail.draw_line(Vector2(cx - TAIL_BASE * 0.5, bottom), Vector2(cx - TAIL_TOP * 0.5, top), UiTheme.GOLD_BORDER, 2.0)
	_tail.draw_line(Vector2(cx + TAIL_BASE * 0.5, bottom), Vector2(cx + TAIL_TOP * 0.5, top), UiTheme.GOLD_BORDER, 2.0)


## Two slow sparkles at the balloon's corners, twinkling in three steps, the second 0.4 s behind.
func _draw_sparkles() -> void:
	_draw_sparkle(Vector2(9.0, 7.0), _twinkle(0.0))
	_draw_sparkle(Vector2(_body.size.x - 11.0, 11.0), _twinkle(0.4))


func _twinkle(offset: float) -> float:
	var step := int(fposmod(_anim_time + offset, TWINKLE_PERIOD) / (TWINKLE_PERIOD / 3.0))
	return [1.0, 0.3, 1.0][clampi(step, 0, 2)]


func _draw_sparkle(at: Vector2, alpha: float) -> void:
	var c := Color(UiTheme.GOLD_BORDER, alpha)
	_sparkles.draw_rect(Rect2(at + Vector2(-2, 0), Vector2(5, 1)), c)
	_sparkles.draw_rect(Rect2(at + Vector2(0, -2), Vector2(1, 5)), c)
