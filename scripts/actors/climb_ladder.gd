extends Node2D

## A climbable zone (mast, ratlines). The player climbs while his feet are inside it.
## Feet count as inside for top < y <= bottom, so leaving at the top lands him on the platform
## above, and the bottom is where he steps back onto the deck.

const CLIMB_GROUP := "climb_ladders"

## Zone size in art px. The node's position is the top-left corner.
@export var rect_size := Vector2(24.0, 218.0)


func _ready() -> void:
	add_to_group(CLIMB_GROUP)


func top_y() -> float:
	return global_position.y


func bottom_y() -> float:
	return global_position.y + rect_size.y


func covers(feet: Vector2) -> bool:
	return (
		feet.x >= global_position.x
		and feet.x <= global_position.x + rect_size.x
		and feet.y > top_y()
		and feet.y <= bottom_y()
	)


func at_bottom(feet: Vector2) -> bool:
	return feet.y >= bottom_y() - 0.5
