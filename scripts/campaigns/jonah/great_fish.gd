extends Node2D

## Stub great_fish scene (E3-S03 / D11): reuses the blank_site layout with no puzzles so the
## fish-entry atomic save boundary runs end-to-end before Epic 4 replaces it.

@onready var name_label: Label = $NameLabel


func _ready() -> void:
	name_label.text = "THE GREAT FISH"
