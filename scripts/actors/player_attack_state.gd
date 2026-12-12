class_name PlayerAttackState
extends RefCounted

enum Phase {
	IDLE,
	STARTUP,
	ACTIVE,
	RECOVERY,
}

const _PHASE_EPS := 1e-6

var phase: int = Phase.IDLE
var _phase_remaining: float = 0.0


func request_attack() -> bool:
	if phase != Phase.IDLE:
		return false
	phase = Phase.STARTUP
	_phase_remaining = GrayboxConfig.ATTACK_STARTUP_SECONDS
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


func hitbox_active() -> bool:
	return phase == Phase.ACTIVE


## Facing may change only between swings, so the hit zone cannot sweep mid-swing.
func can_turn() -> bool:
	return phase == Phase.IDLE


## Drop any swing in progress (control lock, dialogue, scene exit).
func cancel() -> void:
	phase = Phase.IDLE
	_phase_remaining = 0.0


## Movement is allowed in all phases (walking and jumping are never gated by attacking
## in the side-scroll player; only attack input is gated until IDLE).
func can_move() -> bool:
	return true


func _advance_phase() -> void:
	match phase:
		Phase.STARTUP:
			phase = Phase.ACTIVE
			_phase_remaining = GrayboxConfig.ATTACK_ACTIVE_SECONDS
		Phase.ACTIVE:
			phase = Phase.RECOVERY
			_phase_remaining = GrayboxConfig.ATTACK_RECOVERY_SECONDS
		Phase.RECOVERY:
			phase = Phase.IDLE
			_phase_remaining = 0.0
