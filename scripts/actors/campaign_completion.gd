extends StaticBody2D

@export var completion_text := "SYNTHETIC CAMPAIGN COMPLETE"


func interact() -> void:
	SaveService.complete_campaign()
