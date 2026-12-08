extends SceneTree

const PERFORMANCE_SECONDS := 600.0
const DEFAULT_DURATION_SECONDS := 1800.0
const MAX_TRANSITION_MILLISECONDS := 2000.0
const TARGET_FPS := 60.0

var _started_milliseconds := 0
var _duration_seconds := DEFAULT_DURATION_SECONDS
var _evidence_path := "res://_bmad-output/test-artifacts/nfr/epic1-proving-loop.json"
var _sampling_performance := true
var _mixed_frame_seconds: Array[float] = []
var _transition_milliseconds: Array[float] = []
var _map_milliseconds: Array[float] = []
var _errors: Array[String] = []
var _cycles := 0
var _run_state: Node
var _save_service: Node
var _transition_service: Node


func _initialize() -> void:
	_parse_arguments()
	_run.call_deferred()


func _process(delta: float) -> bool:
	if _started_milliseconds == 0:
		return false
	var elapsed := (Time.get_ticks_msec() - _started_milliseconds) / 1000.0
	if _sampling_performance and elapsed <= PERFORMANCE_SECONDS and not paused:
		_mixed_frame_seconds.append(delta)
	return false


func _parse_arguments() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--duration-seconds="):
			_duration_seconds = maxf(
				float(argument.trim_prefix("--duration-seconds=")),
				1.0,
			)
		elif argument.begins_with("--evidence="):
			_evidence_path = argument.trim_prefix("--evidence=")


func _run() -> void:
	_run_state = root.get_node("/root/RunState")
	_save_service = root.get_node("/root/SaveService")
	_transition_service = root.get_node("/root/TransitionService")
	_started_milliseconds = Time.get_ticks_msec()
	var paths: Dictionary = _save_service.configure_slot_paths_for_tests(
		"epic1_nfr_validation"
	)
	_remove_paths(paths)
	_save_service.error_reported.connect(_capture_error)
	while _elapsed_seconds() < _duration_seconds:
		var started := await _exercise_playthrough()
		if not started:
			break
		_cycles += 1
		if _elapsed_seconds() < _duration_seconds:
			_save_service.delete_slot(1)
	_sampling_performance = false
	_save_service.error_reported.disconnect(_capture_error)
	var report := _build_report(paths)
	_write_report(report)
	_remove_paths(paths)
	_save_service.restore_default_paths()
	quit(
		0
		if bool(report.correctness_pass) and bool(report.performance_pass)
		else 1
	)


func _exercise_playthrough() -> bool:
	var created: Dictionary = _save_service.create_slot(
		1,
		"NFR Run",
		_run_state.new_run_save(1, "NFR Run"),
	)
	if not created.ok:
		_errors.append("Could not create NFR slot: %s" % created.error)
		return false
	_run_state.reset_new_run(1, "NFR Run")

	if not await _transition_and_measure(
		"town",
		GrayboxConfig.SAFE_SPAWNS["town"],
	):
		return false
	await _exercise_input("town")
	if not _exercise_map():
		return false

	if not await _transition_and_measure(
		"arena",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	):
		return false
	await _exercise_input("arena")
	if not _exercise_puzzle():
		return false
	if not _commit_checkpoint():
		return false
	if not _save_service.acquire_item("synthetic-gate-key").ok:
		_errors.append("Could not acquire the required synthetic key.")
		return false
	if not await _exercise_recovery_and_continue():
		return false
	var completed: Dictionary = _save_service.complete_campaign()
	await _wait_for_transition()
	if not completed.ok:
		_errors.append("Campaign completion failed: %s" % completed.error)
		return false
	var inspected: Dictionary = _save_service.inspect_slot(1)
	if not inspected.ok or not bool(inspected.campaign_completed):
		_errors.append("Completed Campaign was not persisted in its selected slot.")
		return false
	return not _run_state.has_unsafe_state()


func _transition_and_measure(scene_id: String, spawn: Vector2) -> bool:
	var started := Time.get_ticks_msec()
	var requested: bool = _transition_service.request(scene_id, spawn)
	if not requested:
		_errors.append("Transition to %s was refused." % scene_id)
		return false
	await _wait_for_transition()
	var elapsed := Time.get_ticks_msec() - started
	_transition_milliseconds.append(float(elapsed))
	if elapsed > MAX_TRANSITION_MILLISECONDS:
		_errors.append(
			"Transition to %s exceeded 2000 ms: %d ms." % [scene_id, elapsed]
		)
		return false
	return true


func _exercise_input(scene_id: String) -> void:
	var action := "move_right"
	Input.action_press(action)
	await _frames(24)
	Input.action_release(action)
	if scene_id == "arena":
		Input.action_press("jump")
		await _frames(2)
		Input.action_release("jump")
		await _frames(18)
		Input.action_press("attack")
		await _frames(2)
		Input.action_release("attack")
		await _frames(12)


func _exercise_map() -> bool:
	var scene := current_scene
	if scene == null:
		_errors.append("Town scene was unavailable during map exercise.")
		return false
	var hud := scene.get_node_or_null("HUD")
	if hud == null:
		_errors.append("Town HUD was unavailable during map exercise.")
		return false
	var started := Time.get_ticks_msec()
	var opened: Dictionary = hud._set_map(true)
	RenderingServer.force_sync()
	hud._set_map(false)
	_map_milliseconds.append(float(Time.get_ticks_msec() - started))
	return bool(opened.ok) and not paused and not _run_state.has_unsafe_state()


func _exercise_puzzle() -> bool:
	var scene := current_scene
	if scene == null:
		return false
	var puzzle := scene.get_node_or_null("LocalPuzzle")
	if puzzle == null:
		_errors.append("Arena puzzle was unavailable during the proving loop.")
		return false
	puzzle.request_hint()
	puzzle.reset_local_puzzle()
	return true


func _commit_checkpoint() -> bool:
	var candidate: Dictionary = _run_state.build_safe_boundary_candidate(
		"arena",
		"arena-checkpoint",
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
		false,
	)
	var committed: Dictionary = _save_service.commit_safe_boundary(candidate)
	if not committed.ok:
		_errors.append("Arena checkpoint save failed: %s" % committed.error)
		return false
	return true


func _exercise_recovery_and_continue() -> bool:
	_run_state.transient["player_hp"] = 0
	_run_state.recover_at_checkpoint()
	await _wait_for_transition()
	if int(_run_state.transient.get("player_hp", 0)) != GrayboxConfig.STARTING_HP:
		_errors.append("Checkpoint recovery did not restore playable HP.")
		return false
	_run_state.reset_new_run()
	var continued: Dictionary = _save_service.continue_slot(1)
	await _wait_for_transition()
	if not continued.ok or current_scene == null:
		_errors.append("Continue did not return to a playable scene.")
		return false
	return not _run_state.has_unsafe_state()


func _wait_for_transition() -> void:
	for _frame in range(600):
		await process_frame
		if not _transition_service.is_transitioning():
			return
	_errors.append("Transition did not finish within its 10-second guard.")


func _frames(count: int) -> void:
	for _frame in range(count):
		await process_frame


func _elapsed_seconds() -> float:
	return (Time.get_ticks_msec() - _started_milliseconds) / 1000.0


func _build_report(paths: Dictionary) -> Dictionary:
	var mixed_times := _mixed_frame_seconds.duplicate()
	mixed_times.sort()
	var average_frame := _average(mixed_times)
	var slowest_frame: float = (
		mixed_times[-1] if not mixed_times.is_empty() else 0.0
	)
	var p95_frame := _percentile(mixed_times, 0.95)
	var average_fps := 1.0 / average_frame if average_frame > 0.0 else 0.0
	var inspected: Dictionary = _save_service.inspect_slot(1)
	var transition_max := _maximum(_transition_milliseconds)
	var map_max := _maximum(_map_milliseconds)
	var has_valid_final_save: bool = (
		inspected.ok
		and bool(inspected.campaign_completed)
		and not _run_state.has_unsafe_state()
	)
	return {
		"duration_seconds": _elapsed_seconds(),
		"requested_duration_seconds": _duration_seconds,
		"cycles_completed": _cycles,
		"mixed_sample_seconds": minf(_elapsed_seconds(), PERFORMANCE_SECONDS),
		"mixed_frame_count": mixed_times.size(),
		"average_fps": average_fps,
		"p95_frame_ms": p95_frame * 1000.0,
		"max_frame_ms": slowest_frame * 1000.0,
		"target_fps": TARGET_FPS,
		"performance_pass": average_fps >= TARGET_FPS,
		"transition_samples": _transition_milliseconds.size(),
		"transition_p95_ms": _percentile_ms(_transition_milliseconds, 0.95),
		"transition_max_ms": transition_max,
		"transition_pass": transition_max <= MAX_TRANSITION_MILLISECONDS,
		"map_samples": _map_milliseconds.size(),
		"map_p95_ms": _percentile_ms(_map_milliseconds, 0.95),
		"map_max_ms": map_max,
		"map_pass": map_max <= MAX_TRANSITION_MILLISECONDS,
		"slot_path": str(paths.get("1", "")),
		"final_save_valid": has_valid_final_save,
		"unsafe_state": _run_state.has_unsafe_state(),
		"error_count": _errors.size(),
		"errors": _errors,
		"correctness_pass": (
			_errors.is_empty()
			and has_valid_final_save
			and transition_max <= MAX_TRANSITION_MILLISECONDS
			and map_max <= MAX_TRANSITION_MILLISECONDS
		),
	}


func _write_report(report: Dictionary) -> void:
	var directory := _evidence_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(directory)
	var file := FileAccess.open(_evidence_path, FileAccess.WRITE)
	if file == null:
		_errors.append("Could not write NFR evidence to %s." % _evidence_path)
		return
	file.store_string(JSON.stringify(report, "  "))
	file.close()
	print("EPIC1_NFR_EVIDENCE %s" % JSON.stringify(report))


func _average(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value in values:
		total += value
	return total / values.size()


func _percentile(values: Array[float], ratio: float) -> float:
	if values.is_empty():
		return 0.0
	var index := mini(int(ceilf(values.size() * ratio)) - 1, values.size() - 1)
	return values[maxi(index, 0)]


func _percentile_ms(values: Array[float], ratio: float) -> float:
	var sorted := values.duplicate()
	sorted.sort()
	return _percentile(sorted, ratio)


func _maximum(values: Array[float]) -> float:
	var maximum := 0.0
	for value in values:
		maximum = maxf(maximum, value)
	return maximum


func _capture_error(message: String) -> void:
	_errors.append(message)


func _remove_paths(paths: Dictionary) -> void:
	var unique: Array[String] = []
	for key in paths:
		var path: String = str(paths[key])
		if unique.has(path):
			continue
		unique.append(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	if paths.has("directory"):
		DirAccess.remove_absolute(str(paths["directory"]))
