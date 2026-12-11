extends Node2D

const DialogueCatalogScript = preload("res://scripts/dialogue/dialogue_catalog.gd")

@onready var exit_portal: Area2D = $ExitPortal
@onready var name_label: Label = $NameLabel
@onready var gangplank_trigger: Area2D = $GangplankTrigger
@onready var boarding_layer: CanvasLayer = $BoardingDialogueLayer
@onready var boarding_speaker: Label = $BoardingDialogueLayer/Panel/VBox/Speaker
@onready var boarding_text: Label = $BoardingDialogueLayer/Panel/VBox/Text

var _boarding_active := false
var _transitioning := false


func _ready() -> void:
	name_label.text = "JOPPA"
	var home := WorldMap.return_spawn("joppa")
	exit_portal.set("target_spawn", home)
	boarding_layer.visible = false


func _exit_tree() -> void:
	if _boarding_active:
		_boarding_active = false
		if bool(RunState.transient.get("dialogue_active", false)):
			RunState.transient["dialogue_active"] = false
		RunState.leave_unsafe_state("dialogue")


func _unhandled_input(event: InputEvent) -> void:
	if not _boarding_active or _transitioning:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action("ui_accept") or event.is_action("interact"):
			get_viewport().set_input_as_handled()
			complete_boarding_page()


func _on_gangplank_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	start_boarding()


func start_boarding() -> void:
	if _boarding_active or _transitioning or TransitionService.is_transitioning():
		return
	var entry := DialogueCatalogScript.require_entry("dlg.ship.boarding")
	if entry.is_empty():
		return
	var pages: Array = entry.get("pages", [])
	if pages.is_empty():
		return
	var page: Dictionary = pages[0]
	_boarding_active = true
	boarding_speaker.text = str(page.get("speaker", "Captain"))
	boarding_text.text = str(page.get("text", ""))
	boarding_layer.visible = true
	RunState.transient["dialogue_active"] = true
	RunState.enter_unsafe_state("dialogue")


func complete_boarding_page() -> void:
	if not _boarding_active or _transitioning:
		return
	_boarding_active = false
	_transitioning = true
	boarding_layer.visible = false
	RunState.transient["dialogue_active"] = false
	RunState.leave_unsafe_state("dialogue")
	var prev_durable := RunState.durable.duplicate(true)
	RunState.set_chapter("ship_storm")
	RunState.set_site("ship_deck")
	var cp0_pos: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS["ship_deck-cp0"]
	var candidate := RunState.build_safe_boundary_candidate(
		"ship_deck",
		"ship_deck-cp0",
		cp0_pos,
		true,
	)
	var commit_result: Dictionary = SaveService.commit_safe_boundary(candidate)
	if not bool(commit_result.get("ok", false)):
		RunState.rollback_durable(prev_durable)
		_transitioning = false
		return
	if not TransitionService.request("ship_deck", cp0_pos, false):
		_transitioning = false
