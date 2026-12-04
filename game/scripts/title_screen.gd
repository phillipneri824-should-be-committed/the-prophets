extends Node2D

## Title screen (story 6.1, EXPERIENCE.md S1/S12): the game boots here. Gath-hepher's tiles sit
## dimmed behind the game title, the tagline and a menu with the ▶ cursor: "Continue" (only when a
## save exists, with the saved prophet and chapter under it) and "New game". New game opens prophet
## selection: one open card per built prophet (Campaign.PROPHETS). Starting over an existing
## Continue save asks first, with No selected. Esc goes back to the title.
##
## The backdrop is the town tile layer only: no player, no gameplay nodes and no autosave. Keyboard
## only: Up/Down (and Left/Right on cards) move, Enter or Space picks, Esc goes back.

## Read by town_tiles.gd (Tiles' parent) to paint Gath-hepher's look.
var town_id := "gath_hepher"

const INK := Color("#3F2631")
const SELECTED := Color("#262B44")
const CURSOR := Color("#0099DB")
const PAPER := Color("#FFFFFF")
const MUTED := Color("#5A6988")
const FADE_SEC := 0.5

const TITLE := "title"
const SELECT := "select"
const CONFIRM := "confirm"
const BUSY := "busy"

const CONTINUE := "continue"
const NEW_GAME := "new_game"
const NO := "no"
const YES := "yes"

@onready var _title: Control = $UI/Title
@onready var _items: VBoxContainer = $UI/Title/Menu/Items
@onready var _message: Label = $UI/Title/Message
@onready var _confirm: Control = $UI/Confirm
@onready var _options: HBoxContainer = $UI/Confirm/Panel/VBox/Options
@onready var _select: Control = $UI/Select
@onready var _cards: HBoxContainer = $UI/Select/Cards
@onready var _fade: ColorRect = $UI/Fade

var _screen := TITLE
var _sel := 0
var _menu: Array = []
var _chosen_prophet := ""


func _ready() -> void:
	get_tree().paused = false
	_fade.color.a = 0.0
	SaveGame.continue_failed.connect(_on_continue_failed)
	_show_title()


# --- queries (smokes) ---

func screen() -> String:
	return _screen


## Ids of what the current screen offers, in order: menu items, prophet ids or no/yes.
func options() -> Array:
	match _screen:
		TITLE:
			return _menu.duplicate()
		SELECT:
			return Campaign.prophet_ids()
		CONFIRM:
			return [NO, YES]
	return []


func selected() -> int:
	return _sel


func selected_id() -> String:
	var opts := options()
	return str(opts[_sel]) if _sel >= 0 and _sel < opts.size() else ""


func message() -> String:
	return _message.text


## The second line under Continue ("Jonah · The call"), or "" when there is none.
func continue_label() -> String:
	return SaveGame.autosave_label() if _menu.has(CONTINUE) else ""


# --- input ---

func _unhandled_input(event: InputEvent) -> void:
	if _screen == BUSY:
		return
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_left"):
		_move(-1)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_right"):
		_move(1)
	elif event.is_action_pressed("ui_accept"):
		_pick()
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		if _screen != TITLE:
			_show_title()
	else:
		return
	get_viewport().set_input_as_handled()


func _move(step: int) -> void:
	var count := options().size()
	if count <= 0:
		return
	_sel = wrapi(_sel + step, 0, count)
	_render()


func _pick() -> void:
	var id := selected_id()
	match _screen:
		TITLE:
			if id == CONTINUE:
				_continue()
			elif id == NEW_GAME:
				_show_select()
		SELECT:
			_chosen_prophet = id
			if SaveGame.has_autosave():
				_show_confirm()
			else:
				_start(id)
		CONFIRM:
			if id == YES:
				_start(_chosen_prophet)
			else:
				_show_title()


# --- screens ---

func _show_title() -> void:
	_screen = TITLE
	_menu = [NEW_GAME]
	if SaveGame.has_autosave():
		_menu.push_front(CONTINUE)
	_sel = 0
	_render()


func _show_select() -> void:
	_screen = SELECT
	_sel = 0
	_message.text = ""
	_render()


func _show_confirm() -> void:
	_screen = CONFIRM
	_sel = 0  # No
	_render()


func _render() -> void:
	_title.visible = _screen == TITLE or _screen == BUSY
	_select.visible = _screen == SELECT
	_confirm.visible = _screen == CONFIRM
	match _screen:
		TITLE:
			_render_menu()
		SELECT:
			_render_cards()
		CONFIRM:
			_render_options()


func _render_menu() -> void:
	_clear(_items)
	for i in _menu.size():
		var id := str(_menu[i])
		var sub := ""
		if id == CONTINUE:
			sub = SaveGame.autosave_label()
		_items.add_child(_menu_item("Continue" if id == CONTINUE else "New game", sub, i == _sel))


func _render_options() -> void:
	_clear(_options)
	_options.add_child(_menu_item("No", "", _sel == 0))
	_options.add_child(_menu_item("Yes", "", _sel == 1))


func _render_cards() -> void:
	_clear(_cards)
	var ids := Campaign.prophet_ids()
	for i in ids.size():
		_cards.add_child(_card(str(ids[i]), i == _sel))


## One menu row: ▶ cursor column, the label and an optional smaller second line.
func _menu_item(text: String, sub: String, selected: bool) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var cursor := _label("▶" if selected else "", 8, CURSOR)
	cursor.custom_minimum_size = Vector2(9, 0)
	cursor.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	row.add_child(cursor)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.add_child(_label(text, 11, SELECTED if selected else INK))
	if not sub.is_empty():
		var small := _label(sub, 8, SELECTED if selected else INK)
		small.modulate.a = 0.8
		col.add_child(small)
	row.add_child(col)
	return row


## One prophet card: sprite, name and chapter count. Open, never locked, no hook line.
func _card(prophet_id: String, selected: bool) -> Control:
	var card := PanelContainer.new()
	card.name = "Card_%s" % prophet_id
	card.custom_minimum_size = Vector2(120, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = CURSOR if selected else INK
	style.set_border_width_all(2 if selected else 1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 9
	card.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = _portrait(prophet_id)
	portrait.custom_minimum_size = Vector2(48, 48)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(portrait)
	var name_label := _label(Campaign.prophet_name(prophet_id), 13, INK)
	name_label.name = "Name"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(name_label)
	var chapters := _label("%d chapters" % Campaign.chapter_count(prophet_id), 8, MUTED)
	chapters.name = "Chapters"
	chapters.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(chapters)
	card.add_child(col)
	return card


## The prophet's standing frame (facing down) from their SpriteFrames.
func _portrait(prophet_id: String) -> Texture2D:
	var frames := load(str(Campaign.prophet(prophet_id).get("sprite", ""))) as SpriteFrames
	if frames == null:
		return null
	for anim in [&"idle_down", &"idle", &"idle_right"]:
		if frames.has_animation(anim) and frames.get_frame_count(anim) > 0:
			return frames.get_frame_texture(anim, 0)
	return null


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _clear(box: Node) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


# --- actions ---

func _continue() -> void:
	var err := SaveGame.check_autosave()
	if err != "":
		_message.text = err
		return
	_message.text = ""
	_screen = BUSY
	await _fade_out()
	_add_fade_in()
	# Not awaited: the title is freed by the scene change, so the load finishes on the SaveGame
	# autoload. A late failure comes back through continue_failed while the title still exists.
	SaveGame.continue_from_title()


func _on_continue_failed(err: String) -> void:
	_fade.color.a = 0.0
	_show_title()
	_message.text = err


func _start(prophet_id: String) -> void:
	_message.text = ""
	_screen = BUSY
	_title.visible = true
	_select.visible = false
	_confirm.visible = false
	await _fade_out()
	_add_fade_in()
	var err := SaveGame.start_new_campaign(prophet_id)
	if err != "":
		_fade.color.a = 0.0
		_show_title()
		_message.text = err


func _fade_out() -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, FADE_SEC)
	await tween.finished


## A full-screen cover on the root that outlives this scene and fades away over the next scene.
func _add_fade_in() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TitleFadeIn"
	layer.layer = 120
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var cover := ColorRect.new()
	cover.color = _fade.color
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(cover)
	get_tree().root.add_child(layer)
	var tween := layer.create_tween()
	tween.tween_interval(0.1)
	tween.tween_property(cover, "color:a", 0.0, FADE_SEC)
	tween.tween_callback(layer.queue_free)
