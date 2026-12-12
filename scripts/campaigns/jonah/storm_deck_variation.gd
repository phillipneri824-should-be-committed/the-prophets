extends RefCounted

## Bounded storm deck variation (E3-S04-AC02, story 3-4c). A seeded choice of three presets that
## changes only far-sea silhouettes and rain placement. Wave counts, Demon HP tiers, Checkpoint
## positions, and protected crew positions are never read or written here.

const PRESET_COUNT := 3
## Top of the 3-tile combat band at actors' feet (UX §5.3). Nothing varied may reach this line.
const COMBAT_BAND_TOP_Y := 240.0
## Top of the band the player can actually see: the camera frames the deck from about y=144, and
## the HUD bar covers roughly the first 15 art px. Dressing above this line is invisible in play.
const VISIBLE_TOP_Y := 168.0
const RAIN_DROP_SIZE := Vector2(2, 18)
## Darker than the far-sea fill (#88B4C4) so the silhouettes read in play.
const SILHOUETTE_COLOR := Color(0.31, 0.47, 0.56, 1.0)

const PRESETS := [
	{
		"rain": [Vector2(96, 176), Vector2(248, 196), Vector2(416, 170), Vector2(612, 206), Vector2(760, 184)],
		"silhouettes": [Rect2(0, 196, 190, 10), Rect2(300, 206, 220, 8), Rect2(640, 192, 224, 12)],
	},
	{
		"rain": [Vector2(140, 172), Vector2(300, 210), Vector2(470, 188), Vector2(560, 176), Vector2(690, 200)],
		"silhouettes": [Rect2(120, 210, 160, 10), Rect2(420, 200, 240, 12), Rect2(720, 214, 144, 8)],
	},
	{
		"rain": [Vector2(60, 204), Vector2(200, 172), Vector2(350, 214), Vector2(520, 186), Vector2(820, 196)],
		"silhouettes": [Rect2(40, 222, 140, 8), Rect2(260, 196, 200, 12), Rect2(560, 212, 300, 10)],
	},
]


## Seeded, deterministic choice of preset. The same seed always yields the same preset.
static func preset_for_seed(seed_value: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng.randi_range(0, PRESET_COUNT - 1)


## Applies a preset to the deck's rain drops and far-sea silhouettes. Touches no gameplay nodes.
static func apply(deck: Node2D, preset_index: int) -> void:
	var preset: Dictionary = PRESETS[clampi(preset_index, 0, PRESET_COUNT - 1)]
	_apply_rain(deck, preset["rain"])
	_apply_silhouettes(deck, preset["silhouettes"])


static func _apply_rain(deck: Node2D, positions: Array) -> void:
	var rain_layer := deck.get_node_or_null("RainLayer")
	if rain_layer == null:
		return
	var drops := rain_layer.get_children()
	for i in drops.size():
		var drop := drops[i] as ColorRect
		if drop == null:
			continue
		if i >= positions.size():
			drop.visible = false
			continue
		var pos: Vector2 = positions[i]
		drop.visible = true
		drop.offset_left = pos.x
		drop.offset_top = pos.y
		drop.offset_right = pos.x + RAIN_DROP_SIZE.x
		drop.offset_bottom = pos.y + RAIN_DROP_SIZE.y


static func _apply_silhouettes(deck: Node2D, rects: Array) -> void:
	var sea := deck.get_node_or_null("SeaSilhouettes") as Node2D
	if sea == null:
		sea = Node2D.new()
		sea.name = "SeaSilhouettes"
		deck.add_child(sea)
		var far_sea := deck.get_node_or_null("FarSea")
		if far_sea != null:
			deck.move_child(sea, far_sea.get_index() + 1)
	for i in rects.size():
		var shape: ColorRect = null
		if i < sea.get_child_count():
			shape = sea.get_child(i) as ColorRect
		if shape == null:
			shape = ColorRect.new()
			shape.color = SILHOUETTE_COLOR
			shape.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sea.add_child(shape)
		var rect: Rect2 = rects[i]
		shape.visible = true
		shape.offset_left = rect.position.x
		shape.offset_top = rect.position.y
		shape.offset_right = rect.end.x
		shape.offset_bottom = rect.end.y
	for i in range(rects.size(), sea.get_child_count()):
		(sea.get_child(i) as CanvasItem).visible = false


## True when every rain drop and silhouette in the preset stays above the combat band.
static func is_clear_of_combat_band(preset_index: int) -> bool:
	var preset: Dictionary = PRESETS[preset_index]
	for pos in preset["rain"]:
		if (pos as Vector2).y + RAIN_DROP_SIZE.y >= COMBAT_BAND_TOP_Y:
			return false
	for rect in preset["silhouettes"]:
		if (rect as Rect2).end.y >= COMBAT_BAND_TOP_Y:
			return false
	return true


## True when every rain drop and silhouette in the preset sits in the band the player can see.
static func is_visible_in_play(preset_index: int) -> bool:
	var preset: Dictionary = PRESETS[preset_index]
	for pos in preset["rain"]:
		if (pos as Vector2).y < VISIBLE_TOP_Y:
			return false
	for rect in preset["silhouettes"]:
		if (rect as Rect2).position.y < VISIBLE_TOP_Y:
			return false
	return true
