extends Control

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")

@onready var title_button: Button = %TitleButton
@onready var summary_label: Label = %SummaryLabel


func _ready() -> void:
	title_button.pressed.connect(_return_to_title)
	var campaign_name := (
		RunState.selected_campaign_name
		if not RunState.selected_campaign_name.is_empty()
		else CampaignRegistry.display_name(RunState.selected_campaign_id)
	)
	summary_label.text = (
		"%s\n\nCompletion saved for %s."
		% [
			campaign_name,
			RunState.selected_slot_name,
		]
	)
	title_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.echo:
		if event.keycode in [
			KEY_ENTER,
			KEY_KP_ENTER,
			KEY_SPACE,
			KEY_ESCAPE,
		]:
			_return_to_title()
			get_viewport().set_input_as_handled()


func _return_to_title() -> void:
	var result := SaveService.request_safe_action("return_to_title")
	if not result.ok:
		summary_label.text = str(
			result.get(
				"prompt",
				"Return to title was blocked. Nothing was saved.",
			)
		)
		return
	get_tree().change_scene_to_file("res://scenes/graybox/title.tscn")
