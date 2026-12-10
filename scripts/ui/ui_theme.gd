extends RefCounted

## Shared storybook look ported from the prototype (UX spec: _bmad-output/planning-artifacts/
## ux-port-prototype-ui.md, section 2). Palette, font variations, outlined labels and paper-card
## StyleBoxes live here so every screen pulls from one source. Pure static helpers: no state.

const PAPER := Color("#FFFFFF")
const INK := Color("#3F2631")
const SELECTED := Color("#262B44")
const CURSOR := Color("#0099DB")
const MUTED := Color("#5A6988")
const GOLD_BORDER := Color("#FDBE53")
const GOLD_GLOW := Color("#FEE761")
const HEAVEN_INK := Color("#763B36")
const NAMETAG_TEXT := Color("#CCE5F2")
const PROMPT_TEXT := Color("#F2F2A6")

const EMBOLDEN_DIALOGUE := 0.35
const EMBOLDEN_HEAVEN := 0.5

const RADIUS := 7
const OUTLINE_TITLE := 5
const OUTLINE_HEADING := 3
const OUTLINE_WORLD := 3

const SIZE_TITLE := 34
const SIZE_HEADING := 16
const SIZE_CARD_TITLE := 13
const SIZE_BODY := 11
const SIZE_TAGLINE := 10
const SIZE_WORLD := 8
const SIZE_INDICATOR := 7


## A FontVariation on Godot's fallback font, emboldened so the 11-12 px text stays legible.
static func font(embolden: float = EMBOLDEN_DIALOGUE) -> Font:
	var variation := FontVariation.new()
	variation.base_font = ThemeDB.fallback_font
	variation.variation_embolden = embolden
	return variation


## Paper card used for menus, confirm dialogs and speech bubbles: white fill, ink border,
## a 2 px bottom lip for tactile depth (the prototype's StyleBoxFlat_paper).
static func paper_card(bottom_lip: int = 2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = INK
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = bottom_lip
	style.set_corner_radius_all(RADIUS)
	style.content_margin_left = 10.0
	style.content_margin_top = 6.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 7.0
	style.anti_aliasing = false
	return style


## A flat, square-cornered panel in a single colour (status chips, dim overlays).
static func flat_panel(color: Color, radius: int = 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = 5.0
	style.content_margin_top = 2.0
	style.content_margin_right = 5.0
	style.content_margin_bottom = 2.0
	style.anti_aliasing = false
	return style


## Gives a modal panel (pause menu, unsafe-state prompt) the paper-card skin.
static func style_panel(panel: Control) -> void:
	panel.add_theme_stylebox_override("panel", paper_card())


## The dark save chip: SELECTED fill, small radius, the prototype's 5/2 px padding.
static func style_chip(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override("panel", flat_panel(SELECTED, 3))


## Sets a Label's size and colour without touching its outline or alignment.
static func style_text(label: Label, size: int, color: Color) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)


## A Label in the outlined storybook style (title, headings, tagline, text over the backdrop).
static func style_outlined(label: Label, size: int, color: Color, outline: int) -> void:
	style_text(label, size, color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", outline)


## An ItemList sitting on a paper card: transparent panel and focus ring, ink rows, and a
## cyan-tinted selected row with a cyan accent bar.
static func style_list(list: ItemList) -> void:
	list.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	list.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	list.add_theme_stylebox_override("selected", _row_box(Color(CURSOR, 0.18), CURSOR))
	list.add_theme_stylebox_override("selected_focus", _row_box(Color(CURSOR, 0.3), CURSOR))
	list.add_theme_color_override("font_color", INK)
	list.add_theme_color_override("font_selected_color", SELECTED)
	list.add_theme_font_size_override("font_size", SIZE_BODY)


## A line field on a paper card: ink text, and the cyan border while it has focus.
static func style_field(edit: LineEdit) -> void:
	edit.add_theme_stylebox_override("normal", _button_box(PAPER, INK, 1))
	edit.add_theme_stylebox_override("focus", _button_box(PAPER, CURSOR, 2))
	edit.add_theme_color_override("font_color", INK)
	edit.add_theme_color_override("font_placeholder_color", MUTED)
	edit.add_theme_color_override("caret_color", CURSOR)
	edit.add_theme_font_size_override("font_size", SIZE_BODY)


static func _row_box(fill: Color, accent: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = accent
	style.border_width_left = 2
	style.anti_aliasing = false
	return style


## A menu button in the paper style: ink text on paper, with the ▶ cyan border on hover and focus,
## so keyboard focus is visible on the card.
static func style_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _button_box(PAPER, INK, 1))
	button.add_theme_stylebox_override("hover", _button_box(PAPER, CURSOR, 2))
	button.add_theme_stylebox_override("focus", _button_box(PAPER, CURSOR, 2))
	button.add_theme_stylebox_override("pressed", _button_box(SELECTED, SELECTED, 1))
	button.add_theme_stylebox_override("disabled", _button_box(Color(0.9, 0.9, 0.92), MUTED, 1))
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", SELECTED)
	button.add_theme_color_override("font_focus_color", SELECTED)
	button.add_theme_color_override("font_pressed_color", PAPER)
	button.add_theme_color_override("font_disabled_color", MUTED)
	button.add_theme_font_size_override("font_size", SIZE_BODY)


static func _button_box(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(RADIUS)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 3.0
	style.anti_aliasing = false
	return style


## A world-space label (nameplate, interact prompt): 8 px, centred, with the ink outline that keeps
## it readable over 16 px tiles. The prototype uses the default font here, not a variation.
static func style_world_label(label: Label, color: Color) -> void:
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", SIZE_WORLD)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", OUTLINE_WORLD)


## A Label styled as the prototype does: fill colour, optional ink outline, given size.
static func label(text: String, size: int, color: Color, outline: int = 0) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if outline > 0:
		label.add_theme_color_override("font_outline_color", INK)
		label.add_theme_constant_override("outline_size", outline)
	return label
