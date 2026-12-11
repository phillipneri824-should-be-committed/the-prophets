extends RefCounted

## Ported prototype look (UX spec section 2): the shared palette, fonts, paper cards and the
## global theme scale that the storybook UI is sized against.

const UiTheme = preload("res://scripts/ui/ui_theme.gd")


func test_theme_scale_matches_the_prototype() -> Dictionary:
	var scale := float(ProjectSettings.get_setting("gui/theme/default_theme_scale", 1.0))
	return {
		"ok": is_equal_approx(scale, 0.5),
		"message": "gui/theme/default_theme_scale is %s, expected 0.5" % scale,
	}


func test_palette_matches_the_prototype_tokens() -> Dictionary:
	var expected := {
		"PAPER": [UiTheme.PAPER, Color("#FFFFFF")],
		"INK": [UiTheme.INK, Color("#3F2631")],
		"SELECTED": [UiTheme.SELECTED, Color("#262B44")],
		"CURSOR": [UiTheme.CURSOR, Color("#0099DB")],
		"GOLD_BORDER": [UiTheme.GOLD_BORDER, Color("#FDBE53")],
		"GOLD_GLOW": [UiTheme.GOLD_GLOW, Color("#FEE761")],
		"HEAVEN_INK": [UiTheme.HEAVEN_INK, Color("#763B36")],
	}
	var failures: Array[String] = []
	for token in expected:
		var pair: Array = expected[token]
		if not (pair[0] as Color).is_equal_approx(pair[1]):
			failures.append("%s drifted from the prototype" % token)
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_dialogue_font_is_emboldened_fallback_variation() -> Dictionary:
	var face := UiTheme.font(UiTheme.EMBOLDEN_DIALOGUE)
	var ok := face is FontVariation and is_equal_approx(
		(face as FontVariation).variation_embolden, UiTheme.EMBOLDEN_DIALOGUE
	)
	return {"ok": ok, "message": "dialogue font is not an emboldened FontVariation"}


func test_paper_card_has_prototype_radius_and_bottom_lip() -> Dictionary:
	var style := UiTheme.paper_card()
	var ok := (
		style.corner_radius_top_left == UiTheme.RADIUS
		and style.corner_radius_bottom_right == UiTheme.RADIUS
		and style.border_width_bottom == 2
		and style.border_width_left == 1
		and style.bg_color.is_equal_approx(UiTheme.PAPER)
	)
	return {"ok": ok, "message": "paper card geometry drifted from the prototype"}


func test_label_helper_applies_size_colour_and_outline() -> Dictionary:
	var label := UiTheme.label("The Prophets", UiTheme.SIZE_TITLE, UiTheme.PAPER, UiTheme.OUTLINE_TITLE)
	var ok := (
		label.get_theme_font_size("font_size") == UiTheme.SIZE_TITLE
		and label.get_theme_constant("outline_size") == UiTheme.OUTLINE_TITLE
		and label.get_theme_color("font_outline_color").is_equal_approx(UiTheme.INK)
	)
	label.free()
	return {"ok": ok, "message": "label helper did not apply size, colour and outline"}


func test_title_screen_wears_the_storybook_skin() -> Dictionary:
	var scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title := scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame

	var failures: Array[String] = []
	var ground := title.get_node("Backdrop/Ground") as TileMapLayer
	if ground == null or ground.get_used_cells().size() < 900:
		failures.append("title backdrop is not painted with the Gath-hepher ground")
	var dim := title.get_node("Dim") as ColorRect
	if dim == null or not is_equal_approx(dim.color.a, 0.55):
		failures.append("title backdrop is not dimmed by the 55% SELECTED layer")
	var heading := title.get_node("MainMenu/Heading") as Label
	if heading == null or heading.get_theme_font_size("font_size") != UiTheme.SIZE_TITLE:
		failures.append("title heading is not the 34 px outlined title")
	var card := title.get_node("MainMenu/MenuCard") as Panel
	var card_box: StyleBoxFlat = null
	if card != null:
		card_box = card.get_theme_stylebox("panel") as StyleBoxFlat
	if card_box == null or card_box.corner_radius_top_left != UiTheme.RADIUS:
		failures.append("main menu is not on a paper card")
	var new_button: Button = title.new_button
	var focus_box := new_button.get_theme_stylebox("focus") as StyleBoxFlat
	if focus_box == null or not focus_box.border_color.is_equal_approx(UiTheme.CURSOR):
		failures.append("menu buttons do not show the cyan CURSOR focus border")

	title.queue_free()
	await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_whole_map_panel_wears_the_storybook_skin() -> Dictionary:
	RunState.clear_unsafe_states()
	RunState.reset_new_run(1, "Map Skin", "jonah")
	var scene := load(GrayboxConfig.OVERWORLD_SCENE) as PackedScene
	var overworld := scene.instantiate()
	Engine.get_main_loop().root.add_child(overworld)
	await Engine.get_main_loop().process_frame
	RunState.current_scene_id = "overworld"

	var failures: Array[String] = []
	var hud: Node = overworld.get_node("HUD")
	var map_panel := hud.get_node("MapPanel") as Panel
	var panel_box := map_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if (
		panel_box == null
		or not panel_box.bg_color.is_equal_approx(UiTheme.PAPER)
		or not panel_box.border_color.is_equal_approx(UiTheme.INK)
		or panel_box.corner_radius_top_left != UiTheme.RADIUS
		or panel_box.border_width_bottom != 2
	):
		failures.append("MapPanel does not wear the storybook paper-card StyleBox")

	var opened: Dictionary = hud.call("_set_map", true)
	await Engine.get_main_loop().process_frame
	if not bool(opened.get("allowed", false)):
		failures.append("MapPanel failed to open on the overworld")
	var dimmer := hud.get_node("PauseDimmer") as ColorRect
	if dimmer == null or not dimmer.visible:
		failures.append("PauseDimmer is not visible while the whole map is open")
	var whole_map := map_panel.get_node("WholeMap") as WholeMapView
	if whole_map == null or not whole_map.visible:
		failures.append("WholeMap is not visible inside MapPanel")
	else:
		var legend := whole_map.get_node("Legend") as Label
		if legend == null or not legend.get_theme_color("font_color").is_equal_approx(UiTheme.INK):
			failures.append("WholeMap legend is not ink on paper")
		if whole_map.placement_misses() != 0:
			failures.append("WholeMap had %d label placement misses" % whole_map.placement_misses())

	hud.call("_set_map", false)
	if dimmer != null and dimmer.visible:
		failures.append("PauseDimmer stayed visible after closing the whole map")

	Engine.get_main_loop().paused = false
	overworld.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.reset_new_run()
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}
