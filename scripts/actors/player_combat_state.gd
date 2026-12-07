class_name PlayerCombatState
extends RefCounted

var hp: int
var protection_remaining: float = 0.0


func _init(starting_hp: int = GrayboxConfig.STARTING_HP) -> void:
	hp = clampi(starting_hp, 0, GrayboxConfig.STARTING_HP)


func advance(delta: float) -> void:
	var remaining := protection_remaining - maxf(0.0, delta)
	protection_remaining = 0.0 if remaining <= 0.000001 else remaining


func receive_hit(_damage: int = GrayboxConfig.PLAYER_HIT_DAMAGE) -> Dictionary:
	if hp <= 0 or protection_remaining > 0.0:
		return {
			"damaged": false,
			"defeated": hp <= 0,
		}
	hp = maxi(0, hp - GrayboxConfig.PLAYER_HIT_DAMAGE)
	protection_remaining = GrayboxConfig.POST_HIT_PROTECTION_SECONDS
	return {
		"damaged": true,
		"defeated": hp == 0,
	}
