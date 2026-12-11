extends Node2D

## Ambient villager (spec-gath-hepher-village-layout). Idle presence only: no nameplate, no
## interact(), no [E] prompt, no dialogue. Roles and dialogue are deferred to later story passes,
## so this node must not be wired to story_interactable.gd.

@onready var visual: AnimatedSprite2D = $Visual


func _ready() -> void:
	if visual.sprite_frames != null and visual.sprite_frames.has_animation(&"idle_down"):
		visual.play(&"idle_down")
