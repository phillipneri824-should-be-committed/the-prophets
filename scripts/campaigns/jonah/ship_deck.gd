extends Node2D

const DialogueCatalogScript = preload("res://scripts/dialogue/dialogue_catalog.gd")
const HARBOR_FRAMES := preload("res://art/characters/npcs/harbor_friend.tres")

## Combat band at actors' feet (3 tiles = 48 art px above floor y=288) kept clear of rain/spray.
const COMBAT_BAND_TOP_Y := 240.0

@onready var deck_visual: Node2D = $DeckVisual
@onready var far_sea: ColorRect = $FarSea
@onready var rain_layer: Node2D = $RainLayer
@onready var hud: CanvasLayer = $HUD
@onready var storm_dialogue_layer: CanvasLayer = $StormDialogueLayer
@onready var storm_speaker: Label = $StormDialogueLayer/Panel/VBox/Speaker
@onready var storm_text: Label = $StormDialogueLayer/Panel/VBox/Text

var _bob_time := 0.0
var _framing_active := false
var _deck_base_y := 0.0
var _sea_base_y := 0.0


func _ready() -> void:
	_deck_base_y = deck_visual.position.y
	_sea_base_y = far_sea.position.y
	storm_dialogue_layer.visible = false
	_configure_hud()
	_configure_protected_crew()
	_configure_actor_outlines()
	_trigger_storm_framing_if_needed()


func _exit_tree() -> void:
	if _framing_active:
		_framing_active = false
		if bool(RunState.transient.get("dialogue_active", false)):
			RunState.transient["dialogue_active"] = false
		RunState.leave_unsafe_state("dialogue")


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_bob_time += delta
	# Pixel-safe 1 px vertical bob (never rotate pixel art, no screen shake, no strobing).
	var bob_px := roundf(sin(_bob_time * 2.2))
	deck_visual.position.y = _deck_base_y + bob_px
	far_sea.position.y = _sea_base_y - bob_px


func _unhandled_input(event: InputEvent) -> void:
	if not _framing_active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action("ui_accept") or event.is_action("interact"):
			get_viewport().set_input_as_handled()
			complete_storm_framing_page()


func complete_storm_framing_page() -> void:
	if not _framing_active:
		return
	_framing_active = false
	storm_dialogue_layer.visible = false
	RunState.transient["dialogue_active"] = false
	RunState.leave_unsafe_state("dialogue")
	if RunState.selected_slot_id > 0 and SaveService.has_save(RunState.selected_slot_id):
		SaveService.record_story_flag("ship.storm_framed", true)
	else:
		RunState.record_story_flag("ship.storm_framed", true)
	RunState.state_changed.emit()


func _configure_hud() -> void:
	if hud == null:
		return
	hud.set("map_allowed", false)
	var hint_btn := hud.get_node_or_null("HintButton") as Control
	if hint_btn != null:
		hint_btn.visible = false
	var reset_btn := hud.get_node_or_null("ResetPuzzleButton") as Control
	if reset_btn != null:
		reset_btn.visible = false


func _configure_protected_crew() -> void:
	for node in get_tree().get_nodes_in_group("protected_sailors"):
		if not is_ancestor_of(node):
			continue
		var visual := node.get_node_or_null("Visual") as AnimatedSprite2D
		if visual != null:
			visual.sprite_frames = HARBOR_FRAMES
			visual.offset = Vector2(0, -8)
			if HARBOR_FRAMES.has_animation(&"idle_down"):
				visual.play(&"idle_down")
		var status := node.get_node_or_null("Status") as Label
		if status != null:
			status.visible = false


func _configure_actor_outlines() -> void:
	for actor_name in ["Captain", "Sailor1", "Sailor2", "Sailor3", "Player"]:
		var actor := get_node_or_null(actor_name)
		if actor == null:
			continue
		var outline := actor.get_node_or_null("InkOutline")
		if outline != null:
			actor.move_child(outline, 0)


func _trigger_storm_framing_if_needed() -> void:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	if bool(flags.get("ship.storm_framed", false)):
		return
	var entry := DialogueCatalogScript.require_entry("dlg.ship.storm_escalation.1")
	if entry.is_empty():
		return
	var pages: Array = entry.get("pages", [])
	if pages.is_empty():
		return
	var page: Dictionary = pages[0]
	_framing_active = true
	storm_speaker.text = str(page.get("speaker", "Captain"))
	storm_text.text = str(page.get("text", ""))
	storm_dialogue_layer.visible = true
	RunState.transient["dialogue_active"] = true
	RunState.enter_unsafe_state("dialogue")
