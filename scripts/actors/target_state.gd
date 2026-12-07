class_name TargetState
extends RefCounted

enum Kind { INNOCENT, DEMON }

var kind: Kind
var hp: int
var is_defeated := false
var _next_attack_ms: int = 0


func _init(target_kind: Kind = Kind.DEMON, starting_hp: int = 2) -> void:
	kind = target_kind
	hp = starting_hp


func receive_attack(damage: int, now_ms: int = -1) -> Dictionary:
	if is_defeated:
		return {"reacted": false, "damaged": false, "defeated": false}
	var now := Time.get_ticks_msec() if now_ms < 0 else now_ms
	if now < _next_attack_ms:
		return {"reacted": false, "damaged": false, "defeated": false}
	_next_attack_ms = now + int(GrayboxConfig.ATTACK_COOLDOWN_SECONDS * 1000.0)
	if kind == Kind.INNOCENT:
		return {"reacted": true, "damaged": false, "defeated": false}

	hp = maxi(0, hp - maxi(1, damage))
	is_defeated = hp == 0
	return {"reacted": true, "damaged": true, "defeated": is_defeated}
