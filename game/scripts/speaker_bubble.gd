extends Control

## Speaker bubble (story 6.2; DESIGN.md speaker-bubble and reply-list): a white rounded bubble
## over a speaker's head with its tail pointing at them. It types a line out, bobs a ▼ when the
## line is done, or holds the speaker's reply list with the ▶ cursor. Reused by every chat and,
## later, story scenes. Layout is computed here (no containers) so placement is exact.

signal line_finished

const PAPER := Color("#FFFFFF")
const INK := Color("#3F2631")
const OUTLINE := Color("#3F2631")
const REPLY_SELECTED := Color("#262B44")
const CURSOR_COLOR := Color("#0099DB")

const FONT_SIZE := 11
const EMBOLDEN := 0.35
const MAX_WIDTH := 210.0
const MIN_WIDTH := 40.0
const PAD_X := 7.0
const PAD_TOP := 4.0
const PAD_BOTTOM := 5.0
const RADIUS := 7
const TAIL := 6.0
const TAIL_HALF := 4.0
const SCREEN_MARGIN := 6.0
## How far below the head anchor the tail points when the bubble flips below the speaker
## (the anchor is 20 px above the feet; this lands just under them).
const FLIP_DROP := 22.0
const MAX_LINES := 5
const TYPE_CPS := 38.0
const CURSOR_INDENT := 9.0
const REPLY_GAP := 2.0
const BOB_PERIOD := 0.3

@onready var _body: Panel = $Body
@onready var _text: Label = $Body/Text
@onready var _replies_box: Control = $Body/Replies
@onready var _cursor: Label = $Body/Replies/Cursor
@onready var _more: Label = $Body/More
@onready var _tail: Control = $Tail

var _font: Font
var _typing := false
var _shown_chars := 0.0
var _reply_rows: Array[Label] = []
var _selected := 0
var _showing_replies := false
var _flipped := false
var _tail_x := 0.0
var _anim_time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	var base := get_theme_default_font()
	var variation := FontVariation.new()
	variation.base_font = base
	variation.variation_embolden = EMBOLDEN
	_font = variation

	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = OUTLINE
	style.set_border_width_all(1)
	style.set_corner_radius_all(RADIUS)
	style.anti_aliasing = false
	_body.add_theme_stylebox_override("panel", style)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE

	for label in [_text, _cursor, _more]:
		_style_label(label)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Wrap once on the whole line so words never jump lines while typing.
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_cursor.text = "▶"
	_cursor.add_theme_color_override("font_color", CURSOR_COLOR)
	_cursor.add_theme_font_size_override("font_size", 7)
	_more.text = "▼"
	_more.add_theme_font_size_override("font_size", 7)
	_tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tail.draw.connect(_draw_tail)
	visible = false


func _style_label(label: Label) -> void:
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", INK)
	label.add_theme_constant_override("line_spacing", 0)


## Start typing a line. It shows letter by letter at TYPE_CPS until finished or finish_line().
func show_line(text: String) -> void:
	_clear_replies()
	_showing_replies = false
	_text.visible = true
	_text.text = text
	_text.visible_characters = 0
	_shown_chars = 0.0
	_typing = not text.is_empty()
	_more.visible = false
	_layout_line()
	visible = true
	if not _typing:
		finish_line()


## Show the whole line at once and the ▼.
func finish_line() -> void:
	_typing = false
	_text.visible_characters = -1
	_more.visible = true
	_anim_time = 0.0
	line_finished.emit()


func is_typing() -> bool:
	return visible and _typing


func is_line_finished() -> bool:
	return visible and not _showing_replies and not _typing


func line_text() -> String:
	return _text.text


func visible_characters() -> int:
	return _text.visible_characters


## Show a reply list in this bubble with the ▶ cursor on the first option.
func show_replies(labels: Array) -> void:
	_typing = false
	_showing_replies = true
	_text.visible = false
	_more.visible = false
	_clear_replies()
	for label_text in labels:
		var row := Label.new()
		_style_label(row)
		row.text = str(label_text)
		row.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		row.clip_text = true
		_replies_box.add_child(row)
		_reply_rows.append(row)
	_selected = 0
	_layout_replies()
	_paint_selection()
	visible = true


func is_showing_replies() -> bool:
	return visible and _showing_replies


func reply_labels() -> Array[String]:
	var out: Array[String] = []
	for row in _reply_rows:
		out.append(row.text)
	return out


func selected_reply() -> int:
	return _selected


## Move the cursor by step, wrapping at both ends.
func move_selection(step: int) -> void:
	if _reply_rows.is_empty():
		return
	_selected = posmod(_selected + step, _reply_rows.size())
	_paint_selection()


func hide_bubble() -> void:
	visible = false
	_typing = false
	_showing_replies = false
	_clear_replies()


## The bubble body in screen (canvas) pixels, tail excluded.
func bubble_rect() -> Rect2:
	return Rect2(position, _body.size)


func is_flipped() -> bool:
	return _flipped


## The tail tip in screen pixels.
func tail_tip() -> Vector2:
	var y := -TAIL if _flipped else _body.size.y + TAIL
	return position + Vector2(_tail_x, y)


## Put the bubble over anchor (a point just above the speaker's head, in screen pixels), kept
## SCREEN_MARGIN inside viewport_rect. The tail slides to keep pointing at the speaker; near the
## top the bubble flips below them with the tail pointing up.
func place(anchor: Vector2, viewport_rect: Rect2) -> void:
	var size_now := _body.size
	var left_min := viewport_rect.position.x + SCREEN_MARGIN
	var left_max := viewport_rect.end.x - SCREEN_MARGIN - size_now.x
	var left := clampf(anchor.x - size_now.x * 0.5, left_min, maxf(left_min, left_max))
	var top := anchor.y - TAIL - size_now.y
	_flipped = top < viewport_rect.position.y + SCREEN_MARGIN
	if _flipped:
		top = anchor.y + FLIP_DROP + TAIL
		top = minf(top, viewport_rect.end.y - SCREEN_MARGIN - size_now.y)
	position = Vector2(roundf(left), roundf(top))
	var tail_min := float(RADIUS) + TAIL_HALF
	var tail_max := maxf(tail_min, size_now.x - float(RADIUS) - TAIL_HALF)
	_tail_x = roundf(clampf(anchor.x - position.x, tail_min, tail_max))
	_tail.queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	if _typing:
		_shown_chars += delta * TYPE_CPS
		var total := _text.get_total_character_count()
		if int(_shown_chars) >= total:
			finish_line()
		else:
			_text.visible_characters = int(_shown_chars)
	_anim_time += delta
	var phase := int(_anim_time / BOB_PERIOD) % 2
	if _more.visible:
		_more.position.y = _more_base_y() + float(phase)
	if _showing_replies and not _reply_rows.is_empty():
		_cursor.position.x = float(phase)


func _layout_line() -> void:
	var text := _text.text
	var natural := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x + 1.0
	var inner_w := clampf(ceilf(natural), MIN_WIDTH - PAD_X * 2.0, MAX_WIDTH - PAD_X * 2.0)
	var wrapped := _font.get_multiline_string_size(
		text, HORIZONTAL_ALIGNMENT_LEFT, inner_w, FONT_SIZE
	)
	var line_h := _font.get_height(FONT_SIZE)
	var lines := maxi(1, int(roundf(wrapped.y / line_h)))
	if lines > MAX_LINES:
		push_warning("SpeakerBubble: line runs to %d lines (max %d): %s" % [lines, MAX_LINES, text])
	var inner_h := line_h * lines
	_text.position = Vector2(PAD_X, PAD_TOP)
	_text.size = Vector2(inner_w, inner_h)
	_body.size = Vector2(inner_w + PAD_X * 2.0, inner_h + PAD_TOP + PAD_BOTTOM)
	_body.position = Vector2.ZERO
	_place_more()


func _layout_replies() -> void:
	var line_h := _font.get_height(FONT_SIZE)
	var widest := 0.0
	for row in _reply_rows:
		widest = maxf(widest, _font.get_string_size(row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x + 1.0)
	var inner_w := clampf(ceilf(widest + CURSOR_INDENT), MIN_WIDTH - PAD_X * 2.0, MAX_WIDTH - PAD_X * 2.0)
	var y := 0.0
	for row in _reply_rows:
		row.position = Vector2(CURSOR_INDENT, y)
		row.size = Vector2(inner_w - CURSOR_INDENT, line_h)
		y += line_h + REPLY_GAP
	var inner_h := maxf(line_h, y - REPLY_GAP)
	_replies_box.position = Vector2(PAD_X, PAD_TOP)
	_replies_box.size = Vector2(inner_w, inner_h)
	_body.size = Vector2(inner_w + PAD_X * 2.0, inner_h + PAD_TOP + PAD_BOTTOM)
	_body.position = Vector2.ZERO


func _paint_selection() -> void:
	for i in _reply_rows.size():
		var row := _reply_rows[i]
		row.add_theme_color_override("font_color", REPLY_SELECTED if i == _selected else INK)
	_cursor.visible = not _reply_rows.is_empty()
	if _cursor.visible:
		var row := _reply_rows[_selected]
		var cursor_h := _font.get_height(7)
		_cursor.size = Vector2(CURSOR_INDENT, cursor_h)
		_cursor.position = Vector2(0.0, row.position.y + roundf((row.size.y - cursor_h) * 0.5))
		_replies_box.move_child(_cursor, -1)


func _place_more() -> void:
	var more_h := _font.get_height(7)
	_more.size = Vector2(8.0, more_h)
	_more.position = Vector2(_body.size.x - 9.0, _more_base_y())


func _more_base_y() -> float:
	return _body.size.y - _font.get_height(7) - 1.0


func _clear_replies() -> void:
	for row in _reply_rows:
		row.queue_free()
	_reply_rows.clear()
	if _cursor != null:
		_cursor.visible = false


## The tail: a small paper triangle over the bubble's border, outlined on its two outer sides.
func _draw_tail() -> void:
	if not visible:
		return
	var x := _tail_x
	var points: PackedVector2Array
	var base_y: float
	var tip: Vector2
	if _flipped:
		base_y = 1.0
		tip = Vector2(x, -TAIL)
	else:
		base_y = _body.size.y - 1.0
		tip = Vector2(x, _body.size.y + TAIL)
	points = PackedVector2Array([Vector2(x - TAIL_HALF, base_y), Vector2(x + TAIL_HALF + 1.0, base_y), tip + Vector2(0.5, 0.0)])
	_tail.draw_colored_polygon(points, PAPER)
	var edge_y := base_y + (0.5 if not _flipped else -0.5)
	_tail.draw_line(Vector2(x - TAIL_HALF, edge_y), tip, OUTLINE, 1.0)
	_tail.draw_line(Vector2(x + TAIL_HALF + 1.0, edge_y), tip + Vector2(1.0, 0.0), OUTLINE, 1.0)
