extends RefCounted

## Pure ship-motion math for the storm setpiece feel spike (UX setpiece plan, workstream 1).
## No nodes, no state: every function is deterministic so the headless suite can check it.
## Gameplay values (waves, HP, checkpoints) are never read or written here.

## Peak camera roll at full storm intensity, in degrees. Positive rolls the right side down.
## Kept mild on purpose: the painted deck counter-rolls the other way so the *relative*
## deck-vs-horizon tilt reads stronger than this number alone.
const MAX_ROLL_DEG := 4.0
## One slow ocean swell, in seconds.
const SWELL_PERIOD_SECONDS := 5.5
## Horizon screen tilt as a fraction of the camera roll, opposite in sign: the sea counter-rolls.
const HORIZON_COUNTER_RATIO := 0.3
## Painted deck (visual only) rotates opposite the camera by this fraction of camera roll.
## Collision stays flat; this is presentation, not physics.
const DECK_COUNTER_RATIO := 0.55
## Sit sprites this many art px above the painted planks so feet do not kiss into the boards at apex.
const FEET_CLEARANCE_PX := 1.0
## Sideways drift on the deck at full intensity during a steep lean, in art px per second.
const LIST_PUSH_PX_PER_SEC := 36.0
## A lean counts as steep once it passes this fraction of its intensity-scaled peak.
const LIST_THRESHOLD_RATIO := 0.8

## Storm intensity while a wave is live: wave 1, 2, 3.
const ACTIVE_WAVE_INTENSITY := [0.45, 0.75, 1.0]
## Storm intensity between waves, indexed by the last completed wave (0 = framing, before wave 1).
const BETWEEN_WAVE_INTENSITY := [0.25, 0.30, 0.60, 0.60]


## Target storm intensity (0 to 1) for the current beat. Wave numbers are 1-based.
static func intensity_for(wave_active: bool, wave: int) -> float:
	if wave_active:
		return ACTIVE_WAVE_INTENSITY[clampi(wave - 1, 0, ACTIVE_WAVE_INTENSITY.size() - 1)]
	return BETWEEN_WAVE_INTENSITY[clampi(wave, 0, BETWEEN_WAVE_INTENSITY.size() - 1)]


## Deck roll in degrees for a swell clock. Two sines give an uneven, non-mechanical rock.
static func roll_degrees(swell_time: float, intensity: float) -> float:
	var a := TAU * swell_time / SWELL_PERIOD_SECONDS
	var shape := (sin(a) + 0.25 * sin(a * 2.3)) / 1.25
	var amplitude := clampf(intensity, 0.0, 1.0) * MAX_ROLL_DEG
	return clampf(shape * amplitude, -MAX_ROLL_DEG, MAX_ROLL_DEG)


## World rotation (radians) for the painted deck, opposite the camera. Collision is not rotated.
static func deck_roll_radians(camera_roll_rad: float) -> float:
	return -camera_roll_rad * DECK_COUNTER_RATIO


## Where a foot at `world_pos` should sit so it matches the painted deck after the deck node
## is placed with the same pivot/rest/nudge used by ship_deck. Physics stay on the flat floor;
## apply this to sprite children only.
static func surface_follow_offset(
	world_pos: Vector2,
	deck_rot: float,
	pivot: Vector2,
	deck_rest: Vector2 = Vector2.ZERO,
	nudge: Vector2 = Vector2.ZERO,
) -> Vector2:
	var deck_pos := pivot + (deck_rest - pivot).rotated(deck_rot) + nudge
	var painted := deck_pos + (world_pos - deck_rest).rotated(deck_rot)
	# Clearance is in world-up (not deck-local) so a 1 px lift stays readable at every lean.
	return painted - world_pos + Vector2(0.0, -FEET_CLEARANCE_PX)


## Horizontal list push (art px per second) for a camera roll reading. Zero while near level.
## Timing still follows the swell apex (from camera roll magnitude), but the push direction
## matches the painted deck's lean — opposite the camera/sea — so feet slide "downhill" on the ship.
static func list_push(camera_roll_deg: float, intensity: float) -> float:
	var clamped := clampf(intensity, 0.0, 1.0)
	if clamped <= 0.0:
		return 0.0
	var steep_line := LIST_THRESHOLD_RATIO * MAX_ROLL_DEG * clamped
	if absf(camera_roll_deg) < steep_line:
		return 0.0
	# Painted deck counter-rolls the camera, so downhill is opposite the camera roll sign.
	return -signf(camera_roll_deg) * LIST_PUSH_PX_PER_SEC * clamped
