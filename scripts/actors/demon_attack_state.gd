class_name DemonAttackState
extends RefCounted

enum Phase {
	IDLE,
	WARNING,
	ACTIVE,
	COOLDOWN,
}

const _PHASE_EPS := 1e-6

var phase: int = Phase.IDLE
var warning_duration: float = GrayboxConfig.DEMON_WARNING_SECONDS
var active_duration: float = GrayboxConfig.DEMON_ACTIVE_SECONDS
var cooldown_duration: float = GrayboxConfig.DEMON_COOLDOWN_SECONDS
var _phase_remaining: float = 0.0


func _init(
	p_warning_duration: float = GrayboxConfig.DEMON_WARNING_SECONDS,
	p_active_duration: float = GrayboxConfig.DEMON_ACTIVE_SECONDS,
	p_cooldown_duration: float = GrayboxConfig.DEMON_COOLDOWN_SECONDS,
) -> void:
	warning_duration = clampf(
		p_warning_duration,
		GrayboxConfig.DEMON_WARNING_MIN_SECONDS,
		GrayboxConfig.DEMON_WARNING_MAX_SECONDS,
	)
	active_duration = maxf(0.0, p_active_duration)
	cooldown_duration = maxf(0.0, p_cooldown_duration)


func request_attack() -> bool:
	if phase != Phase.IDLE:
		return false
	phase = Phase.WARNING
	_phase_remaining = warning_duration
	return true


func advance(delta: float) -> void:
	if delta <= 0.0 or phase == Phase.IDLE:
		return
	var remaining := delta
	while remaining > 0.0 and phase != Phase.IDLE:
		if remaining + _PHASE_EPS < _phase_remaining:
			_phase_remaining -= remaining
			return
		remaining = maxf(0.0, remaining - _phase_remaining)
		_advance_phase()


func is_warning() -> bool:
	return phase == Phase.WARNING


func warning_progress() -> float:
	if phase != Phase.WARNING or warning_duration <= 0.0:
		return 0.0
	return clampf(1.0 - (_phase_remaining / warning_duration), 0.0, 1.0)


func hitbox_active() -> bool:
	return phase == Phase.ACTIVE


func cancel() -> void:
	phase = Phase.IDLE
	_phase_remaining = 0.0


func _advance_phase() -> void:
	match phase:
		Phase.WARNING:
			phase = Phase.ACTIVE
			_phase_remaining = active_duration
		Phase.ACTIVE:
			phase = Phase.COOLDOWN
			_phase_remaining = cooldown_duration
		Phase.COOLDOWN:
			phase = Phase.IDLE
			_phase_remaining = 0.0
