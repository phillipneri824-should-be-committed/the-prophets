extends RefCounted

## Painted storm backdrop helpers for `ship_deck` (plates under `art/backdrops/storm/`).
## Procedural `_draw()` sky/sea retired — plates own the look.

const PLATE_SIZE := Vector2(1264, 560)
const PLATE_REST := Vector2(-200, -120)
const PLATE_PATHS := {
	"sky_base": "res://art/backdrops/storm/storm_sky_base.png",
	"clouds": "res://art/backdrops/storm/storm_clouds.png",
	"clouds_flash": "res://art/backdrops/storm/storm_clouds_flash.png",
	"sea_far": "res://art/backdrops/storm/storm_sea_far.png",
	"sea_near": "res://art/backdrops/storm/storm_sea_near.png",
}

## Cloud / far / near base scroll rates (px/s) before intensity scale.
const CLOUD_SCROLL_PX_PER_SEC := 3.0
const FAR_SEA_SCROLL_PX_PER_SEC := 6.0
const NEAR_SEA_SCROLL_PX_PER_SEC := 12.0


## Cap for `CloudsFlash.modulate.a` given current white `SkyFlash` alpha (≤ 20% sky-band rule).
static func clouds_flash_peak(sky_flash_alpha: float) -> float:
	return clampf((0.20 - sky_flash_alpha) * 22.0, 0.0, 1.0)


## Intensity curve: ×0.5 at intensity 0 → ×1.5 at intensity 1.
static func scroll_scale(storm_intensity: float) -> float:
	return lerpf(0.5, 1.5, clampf(storm_intensity, 0.0, 1.0))


## Whole-pixel wrap into `[0, period)`.
static func whole_pixel_offset(scroll: float, period: float = PLATE_SIZE.x) -> float:
	var wrapped := fposmod(floorf(scroll), period)
	return wrapped


## Apply a horizontal region scroll to a plate Sprite2D (texture_repeat must be enabled).
static func apply_region_scroll(sprite: Sprite2D, scroll_x: float) -> void:
	if sprite == null:
		return
	var x := whole_pixel_offset(scroll_x)
	sprite.region_enabled = true
	sprite.region_rect = Rect2(x, 0.0, PLATE_SIZE.x, PLATE_SIZE.y)
