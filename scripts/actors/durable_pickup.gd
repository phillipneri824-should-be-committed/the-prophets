extends StaticBody2D

@export_enum("item", "trophy") var pickup_type := "item"
@export var definition_id := ""

@onready var label: Label = $Label
var _acquired_label := ""


func interact() -> void:
	var result := (
		SaveService.grant_reward(definition_id)
		if pickup_type == "trophy"
		else SaveService.acquire_item(definition_id)
	)
	if bool(result.get("ok", false)):
		if bool(result.get("changed", false)):
			_acquired_label = "ACQUIRED"
		else:
			_acquired_label = "ALREADY EARNED"
		label.text = _acquired_label
