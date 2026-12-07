extends StaticBody2D

@export var completion_text := "SYNTHETIC CAMPAIGN COMPLETE"


func interact() -> void:
	if not bool(RunState.durable.get("arena_arrived", false)):
		return
	SaveService.complete_campaign()
