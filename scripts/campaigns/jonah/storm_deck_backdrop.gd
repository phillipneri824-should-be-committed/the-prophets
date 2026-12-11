extends Node2D

## Procedural pixel-art storm sky and rolling far-sea backdrop for `ship_deck.tscn` (UX §5.2, §5.4).
## Draws strictly behind the deck and combat band; sea motion runs at ~0.6 cycles per 2 s.

const DECK_WIDTH := 864.0
## Sky and sea extend past the deck so a rolled camera never shows the edge of the backdrop.
const BLEED := 200.0
const SKY_BOTTOM_Y := 196.0
const SEA_BOTTOM_Y := 360.0

const SKY_TOP := Color("#132638")
const SKY_MID := Color("#1D3B53")
const SKY_HORIZON := Color("#264B66")
const CLOUD_DARK := Color("#183044")
const CLOUD_LIGHT := Color("#2B4F6B")

const SEA_TROUGH := Color("#1D3B53")
const SEA_MID := Color("#2B536E")
const SEA_CREST := Color("#88B5C3")
const SEA_FOAM := Color("#E0F9FE")

var _sea_phase := 0.0


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	# ~0.6 cycles per 2 s (UX §5.4: slow background motion, 0.5-1 cycle per 2 s).
	_sea_phase = fmod(_sea_phase + delta * 1.9, TAU)
	queue_redraw()


func _draw() -> void:
	_draw_sky()
	_draw_clouds()
	_draw_far_sea()


func _draw_sky() -> void:
	# Stepped 3-band storm-navy gradient (no smooth banding artifacts at integer scale).
	var width := DECK_WIDTH + 2.0 * BLEED
	draw_rect(Rect2(-BLEED, 0, width, 136), SKY_TOP)
	draw_rect(Rect2(-BLEED, 136, width, 36), SKY_MID)
	draw_rect(Rect2(-BLEED, 172, width, 24), SKY_HORIZON)


func _draw_clouds() -> void:
	# Low storm cloud silhouettes sitting in the visible upper sky band (y = 144..186).
	var cloud_specs := [
		[24.0, 148.0, 112.0, 14.0],
		[168.0, 156.0, 96.0, 12.0],
		[312.0, 144.0, 136.0, 16.0],
		[488.0, 154.0, 108.0, 12.0],
		[636.0, 146.0, 128.0, 15.0],
		[780.0, 158.0, 84.0, 10.0],
	]
	for spec in cloud_specs:
		var x: float = spec[0]
		var y: float = spec[1]
		var w: float = spec[2]
		var h: float = spec[3]
		draw_rect(Rect2(x, y, w, h), CLOUD_DARK)
		draw_rect(Rect2(x + 8.0, y - 4.0, w - 16.0, 6.0), CLOUD_DARK)
		draw_rect(Rect2(x + 12.0, y + h - 3.0, w - 24.0, 3.0), CLOUD_LIGHT)


func _draw_far_sea() -> void:
	# Base deep trough below the horizon.
	var width := DECK_WIDTH + 2.0 * BLEED
	draw_rect(Rect2(-BLEED, SKY_BOTTOM_Y, width, SEA_BOTTOM_Y - SKY_BOTTOM_Y), SEA_TROUGH)

	# Horizon swell band.
	draw_rect(Rect2(-BLEED, 196, width, 18), SEA_MID)

	# Three slow-scrolling pixel wave rows (strictly background; deck covers y >= 268).
	_draw_wave_row(200.0, 36.0, 2.0, 1.0, SEA_CREST, true)
	_draw_wave_row(218.0, 48.0, 3.0, -0.7, SEA_MID, false)
	_draw_wave_row(234.0, 56.0, 3.0, 1.3, SEA_CREST, true)


func _draw_wave_row(
	base_y: float,
	wavelength: float,
	amplitude: float,
	speed_dir: float,
	crest_color: Color,
	with_foam: bool
) -> void:
	var step := 8.0
	var x := -BLEED
	while x < DECK_WIDTH + BLEED:
		var angle := (x / wavelength) * TAU + _sea_phase * speed_dir
		var dy := roundf(sin(angle) * amplitude)
		var y := base_y + dy
		draw_rect(Rect2(x, y, step, 3.0), crest_color)
		if with_foam and dy <= -amplitude + 0.5:
			draw_rect(Rect2(x + 1.0, y - 1.0, step - 2.0, 1.0), SEA_FOAM)
		x += step
