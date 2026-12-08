class_name PuzzleState
extends RefCounted

var progress: Array[bool] = []
var no_progress_elapsed: float = 0.0
var completed: bool = false


func _init(switch_count: int = GrayboxConfig.PUZZLE_SWITCH_COUNT) -> void:
	progress.resize(maxi(1, switch_count))
	progress.fill(false)


func advance(delta: float) -> void:
	if not completed:
		no_progress_elapsed += maxf(0.0, delta)


func hint_level() -> int:
	var level := 0
	for threshold in GrayboxConfig.HINT_THRESHOLDS_SECONDS:
		if no_progress_elapsed + 0.0000001 >= float(threshold):
			level += 1
	return level


func request_hint() -> Dictionary:
	var level: int = maxi(1, hint_level())
	var hints := [
		"Context: the three dark relays form one local circuit.",
		"Direction: walk to each marked relay and press E while nearby.",
		"Explicit: press E at relays 1, 2, and 3; activate each marked relay in any order.",
	]
	return {
		"level": level,
		"text": hints[level - 1],
		"penalty": false,
	}


func activate_switch(index: int) -> bool:
	if index < 0 or index >= progress.size() or progress[index] or completed:
		return false
	progress[index] = true
	no_progress_elapsed = 0.0
	completed = progress.all(func(value: bool) -> bool: return value)
	return true


func progress_count() -> int:
	return progress.count(true)


func reset() -> void:
	progress.fill(false)
	no_progress_elapsed = 0.0
	completed = false


func to_dictionary() -> Dictionary:
	return {
		"progress": progress.duplicate(),
		"no_progress_elapsed": no_progress_elapsed,
		"completed": completed,
	}


static func from_dictionary(data: Dictionary) -> RefCounted:
	var raw_progress: Array = data.get("progress", [])
	var state: RefCounted = load("res://scripts/challenges/puzzle_state.gd").new(
		maxi(raw_progress.size(), GrayboxConfig.PUZZLE_SWITCH_COUNT)
	)
	for index in range(mini(state.progress.size(), raw_progress.size())):
		state.progress[index] = bool(raw_progress[index])
	state.no_progress_elapsed = maxf(0.0, float(data.get("no_progress_elapsed", 0.0)))
	state.completed = bool(data.get("completed", false))
	return state
