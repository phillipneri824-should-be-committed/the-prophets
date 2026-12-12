extends Node2D

const DialogueCatalogScript = preload("res://scripts/dialogue/dialogue_catalog.gd")
const StormDeckVariationScript = preload("res://scripts/campaigns/jonah/storm_deck_variation.gd")
const StormDeckBackdrop = preload("res://scripts/campaigns/jonah/storm_deck_backdrop.gd")
const StormShipMotion = preload("res://scripts/campaigns/jonah/storm_ship_motion.gd")
const StormLooseCargo = preload("res://scripts/campaigns/jonah/storm_loose_cargo.gd")
const HARBOR_FRAMES := preload("res://art/characters/npcs/harbor_friend.tres")
const TARGET_SCENE := preload("res://scenes/graybox/target_actor.tscn")

const FRAMING_ENTRY_ID := "dlg.ship.storm_escalation.1"
const RESCUE_ENTRY_ID := "dlg.ship.rescue"
const OVERBOARD_ENTRY_ID := "dlg.ship.overboard"
const FRAMED_FLAG := "ship.storm_framed"
const RESCUE_FLAG := "ship.rescue_done"
const CP3_FLAG := "ship.cp3_reached"
const DECK_SCENE_ID := "ship_deck"
const FISH_SCENE_ID := "great_fish"
const DECK_FLOOR_Y := 288.0

## Overboard climax timings (UX §8, E3-S03): forced sequence, non-gory, no player choice.
const OVERBOARD_HOLD_SECONDS := 1.0
const OVERBOARD_PEAK_SECONDS := 1.0
const OVERBOARD_THROW_SECONDS := 0.8
const OVERBOARD_FADE_SECONDS := 1.0
const SKY_BRIGHTEN_ALPHA := 0.18
const RAIL_EXIT_X := 896.0
const RAIL_EXIT_Y := 348.0

## Pivot for the sea and sky counter-roll: the middle of the deck, at the waterline.
const BACKDROP_PIVOT := Vector2(432.0, 180.0)
const STORM_INTENSITY_EASE_PER_SEC := 0.5
const STORM_LEVEL_OUT_DEG_PER_SEC := 12.0
## Backdrop nodes that counter-roll. Sea nodes also take the 1 px sea bob; sky nodes do not.
const BACKDROP_SKY_NODES := ["StormSky", "Clouds", "CloudsFlash", "SkyFlash"]
const BACKDROP_SEA_NODES := ["FarSea", "NearSea"]
const BACKDROP_REST_META := "backdrop_rest"
## Painted ship only (no collision). Rocks opposite the camera so the deck-vs-sea split reads harder.
## `BelowDeck` greybox hull fill is hidden — painted sea plates own the water behind the ship.
const DECK_VISUAL_NODES := ["DeckVisual"]
## Actor children whose local position tracks the painted deck (physics body stays flat).
const DECK_FOLLOW_VISUALS := ["Visual", "WarningRing"]
const DECK_FOLLOW_META := "deck_follow_bases"
## Loose cargo / props that should take the same list nudge (CharacterBody2D or plain Node2D).
const STORM_LOOSE_GROUP := "storm_loose"
## World-geometry collision bit so list-sliding actors stop at walls and the floor.
const WORLD_COLLISION_MASK := 1
## Fixed cargo clutter for the feel spike. X positions keep clear of Demon spawn_x bands and the mast ladder.
## kind: 0 = crate, 1 = barrel (StormLooseCargo.Kind).
const LOOSE_CARGO_LAYOUT := [
	{"x": 48.0, "kind": 0},
	{"x": 96.0, "kind": 1},
	{"x": 260.0, "kind": 0},
	{"x": 308.0, "kind": 1},
	{"x": 356.0, "kind": 0},
	{"x": 400.0, "kind": 1},
	{"x": 472.0, "kind": 0},
	{"x": 512.0, "kind": 1},
	{"x": 580.0, "kind": 0},
	{"x": 668.0, "kind": 1},
	{"x": 716.0, "kind": 0},
	{"x": 796.0, "kind": 1},
	{"x": 832.0, "kind": 0},
]

enum ClimaxPhase { NONE, HOLD, DIALOGUE, STORM_PEAK, THROW, WATER_FADE, DONE }

## Combat band at actors' feet (3 tiles = 48 art px above floor y=288) kept clear of rain/spray.
const COMBAT_BAND_TOP_Y := 240.0
## Ambient storm lightning (UX §5.4: never faster than 1 event per 4 s, never above 20% alpha).
const AMBIENT_LIGHTNING_INTERVAL := 5.0
const AMBIENT_LIGHTNING_DURATION := 0.35
const AMBIENT_LIGHTNING_ALPHA := 0.14
const RAIN_FALL_SPEED := 52.0

@onready var deck_visual: Node2D = $DeckVisual
@onready var sky_flash: ColorRect = $SkyFlash
@onready var clouds_flash: Sprite2D = $CloudsFlash
@onready var clouds_sprite: Sprite2D = $Clouds
@onready var far_sea_sprite: Sprite2D = $FarSea
@onready var near_sea_sprite: Sprite2D = $NearSea
@onready var water_fade: ColorRect = $WaterFadeLayer/WaterFade
@onready var player: CharacterBody2D = $Player
@onready var rain_layer: Node2D = $RainLayer
@onready var hud: CanvasLayer = $HUD
@onready var storm_dialogue_layer: CanvasLayer = $StormDialogueLayer
@onready var storm_speaker: Label = $StormDialogueLayer/Panel/VBox/Speaker
@onready var storm_text: Label = $StormDialogueLayer/Panel/VBox/Text
@onready var demons_root: Node2D = $Demons
var _loose_cargo_root: Node2D

var _bob_time := 0.0
var _swell_time := 0.0
var _intensity := 0.25
var _roll_deg := 0.0
var _camera: Camera2D
## True while any locked storm page (framing, escalation, rescue, overboard) is open.
var _framing_active := false
var _page_id := ""
var _page_on_complete := Callable()
var _deck_base_y := 0.0
var _wave_active := false
var _current_wave := 0
var _climax_phase: int = ClimaxPhase.NONE
var _climax_timer := 0.0
var _throw_start_pos := Vector2.ZERO
var _climax_locked := false
var _lightning_cooldown := 2.8
var _lightning_remaining := 0.0
var _cloud_scroll := 0.0
var _far_sea_scroll := 0.0
var _near_sea_scroll := 0.0


func _ready() -> void:
	_deck_base_y = deck_visual.position.y
	_camera = player.get_node_or_null("Camera2D") as Camera2D
	_cache_backdrop_rests()
	_set_clouds_flash_alpha(0.0)
	storm_dialogue_layer.visible = false
	_configure_hud()
	_configure_protected_crew()
	_spawn_loose_cargo()
	_apply_storm_deck_variation()
	_begin_storm_flow()


func _exit_tree() -> void:
	if _framing_active or _climax_locked:
		_framing_active = false
		_climax_locked = false
		if bool(RunState.transient.get("dialogue_active", false)):
			RunState.transient["dialogue_active"] = false
		RunState.leave_unsafe_state("dialogue")


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_bob_time += delta
	# Pixel-safe 1 px vertical bob (no screen shake, no strobing). Deck rotation is applied in motion.
	var bob_px := roundf(sin(_bob_time * 2.2))
	_update_rain(delta)
	_update_backdrop_scroll(delta)
	_update_storm_motion(delta, bob_px)
	if _climax_phase != ClimaxPhase.NONE:
		advance_overboard_climax(delta)
		return
	_update_ambient_lightning(delta)
	if _wave_active and _living_demon_count() == 0:
		_on_wave_cleared(_current_wave)


## Rocking ship (setpiece spike): mild camera roll, painted deck counter-rolls the other way,
## sea/sky counter-roll with the horizon, and steep leans push footing sideways.
## Physics and collision stay flat — deck tilt is presentation only.
func _update_storm_motion(delta: float, bob_px: float) -> void:
	var climaxing := _climax_phase != ClimaxPhase.NONE
	var levelling := (
		_climax_phase == ClimaxPhase.THROW
		or _climax_phase == ClimaxPhase.WATER_FADE
		or _climax_phase == ClimaxPhase.DONE
	)
	if levelling:
		_roll_deg = move_toward(_roll_deg, 0.0, STORM_LEVEL_OUT_DEG_PER_SEC * delta)
	elif not climaxing:
		_swell_time += delta
		var target := StormShipMotion.intensity_for(_wave_active, _current_wave)
		_intensity = move_toward(_intensity, target, STORM_INTENSITY_EASE_PER_SEC * delta)
		_roll_deg = StormShipMotion.roll_degrees(_swell_time, _intensity)
	# HOLD, DIALOGUE, and STORM_PEAK keep the current tilt (UX §8).
	var roll_rad := deg_to_rad(_roll_deg)
	if _camera != null:
		_camera.rotation = roll_rad
	_apply_deck_roll(roll_rad, bob_px)
	_apply_backdrop_roll(roll_rad, bob_px)
	# Locked pages and climax hold footing (matches Jonah's control lock). Live deck gets the nudge.
	var push := 0.0
	if not climaxing and not _framing_active:
		push = StormShipMotion.list_push(_roll_deg, _intensity)
	_apply_list_nudge(push, delta)


## Painted deck and hull fill rock opposite the camera about `BACKDROP_PIVOT`. Collision is untouched.
## Actor sprites get a matching local nudge so feet do not clip through the tilting planks.
func _apply_deck_roll(camera_roll_rad: float, bob_px: float) -> void:
	var deck_rot := StormShipMotion.deck_roll_radians(camera_roll_rad)
	var bob := Vector2(0.0, bob_px)
	var deck_rest := Vector2(0.0, _deck_base_y)
	for node_name in DECK_VISUAL_NODES:
		var node := get_node_or_null(node_name)
		var base := Vector2.ZERO
		if node_name == "DeckVisual":
			base = deck_rest
		_place_about_pivot(node, base, deck_rot, bob)
	for actor in _deck_follow_actors():
		var offset := StormShipMotion.surface_follow_offset(
			actor.global_position,
			deck_rot,
			BACKDROP_PIVOT,
			deck_rest,
			bob,
		)
		_nudge_actor_deck_visuals(actor, offset)


func _deck_follow_actors() -> Array[Node2D]:
	var actors: Array[Node2D] = []
	if player != null:
		actors.append(player)
	for node in get_tree().get_nodes_in_group("protected_sailors"):
		if node is Node2D and is_ancestor_of(node):
			actors.append(node as Node2D)
	if demons_root != null:
		for child in demons_root.get_children():
			if child is Node2D:
				actors.append(child as Node2D)
	for node in get_tree().get_nodes_in_group(STORM_LOOSE_GROUP):
		if node is Node2D and is_ancestor_of(node) and not actors.has(node):
			actors.append(node as Node2D)
	return actors


## Same downhill list push as Jonah for crew and Demons. Loose cargo gets the raw push, then
## friction + slowest-wins convoy (see StormLooseCargo.apply_convoy_rates).
## CharacterBody2Ds drive themselves; plain Node2Ds translate here.
func _apply_list_nudge(push: float, delta: float) -> void:
	var cargo_pieces: Array = []
	for actor in _deck_follow_actors():
		if actor is CharacterBody2D:
			actor.set("list_push", push)
			if actor.is_in_group(STORM_LOOSE_GROUP):
				cargo_pieces.append(actor)
			continue
		if absf(push) >= 0.001:
			actor.position.x += push * delta
	if not cargo_pieces.is_empty():
		StormLooseCargo.apply_convoy_rates(cargo_pieces)


func _nudge_actor_deck_visuals(actor: Node2D, offset: Vector2) -> void:
	if not actor.has_meta(DECK_FOLLOW_META):
		var bases := {}
		for visual_name in DECK_FOLLOW_VISUALS:
			var node := actor.get_node_or_null(visual_name)
			if node is Node2D:
				bases[visual_name] = (node as Node2D).position
			elif node is Control:
				var control := node as Control
				bases[visual_name] = Vector2(control.offset_left, control.offset_top)
		actor.set_meta(DECK_FOLLOW_META, bases)
	var bases: Dictionary = actor.get_meta(DECK_FOLLOW_META)
	for visual_name in bases.keys():
		var node := actor.get_node_or_null(str(visual_name))
		if node == null:
			continue
		var rest: Vector2 = bases[visual_name]
		if node is Node2D:
			(node as Node2D).position = rest + offset
		elif node is Control:
			(node as Control).position = rest + offset


## Places the sky and sea so they rotate about `BACKDROP_PIVOT`. The world turns by
## (1 + ratio) x camera roll, so on screen the horizon tilts opposite the deck.
func _apply_backdrop_roll(camera_roll_rad: float, bob_px: float) -> void:
	var world_rot := camera_roll_rad * (1.0 + StormShipMotion.HORIZON_COUNTER_RATIO)
	for node_name in BACKDROP_SKY_NODES:
		_place_about_pivot(get_node_or_null(node_name), Vector2.ZERO, world_rot, Vector2.ZERO)
	for node_name in BACKDROP_SEA_NODES:
		_place_about_pivot(get_node_or_null(node_name), Vector2.ZERO, world_rot, Vector2(0.0, -bob_px))


func _cache_backdrop_rests() -> void:
	for node_name in BACKDROP_SKY_NODES + BACKDROP_SEA_NODES:
		var node := get_node_or_null(node_name)
		if node == null or node.has_meta(BACKDROP_REST_META):
			continue
		if node is Control:
			var control := node as Control
			node.set_meta(BACKDROP_REST_META, Vector2(control.offset_left, control.offset_top))
		elif node is Node2D:
			node.set_meta(BACKDROP_REST_META, (node as Node2D).position)


## Rotates one node about the pivot. Controls use offset top-left; Sprite2D uses cached rest.
func _place_about_pivot(node: Node, base: Vector2, world_rot: float, nudge: Vector2) -> void:
	if node == null:
		return
	var rest := base
	if base == Vector2.ZERO:
		if node.has_meta(BACKDROP_REST_META):
			rest = node.get_meta(BACKDROP_REST_META) as Vector2
		elif node is Control:
			var control := node as Control
			rest = Vector2(control.offset_left, control.offset_top)
	node.set("rotation", world_rot)
	node.set("position", BACKDROP_PIVOT + (rest - BACKDROP_PIVOT).rotated(world_rot) + nudge)


func _update_backdrop_scroll(delta: float) -> void:
	var scale := StormDeckBackdrop.scroll_scale(_intensity)
	_cloud_scroll += StormDeckBackdrop.CLOUD_SCROLL_PX_PER_SEC * scale * delta
	_far_sea_scroll += StormDeckBackdrop.FAR_SEA_SCROLL_PX_PER_SEC * scale * delta
	_near_sea_scroll += StormDeckBackdrop.NEAR_SEA_SCROLL_PX_PER_SEC * scale * delta
	StormDeckBackdrop.apply_region_scroll(clouds_sprite, _cloud_scroll)
	StormDeckBackdrop.apply_region_scroll(clouds_flash, _cloud_scroll)
	StormDeckBackdrop.apply_region_scroll(far_sea_sprite, _far_sea_scroll)
	StormDeckBackdrop.apply_region_scroll(near_sea_sprite, _near_sea_scroll)


func _set_clouds_flash_alpha(alpha: float) -> void:
	if clouds_flash == null:
		return
	var color := clouds_flash.modulate
	color.a = clampf(alpha, 0.0, 1.0)
	clouds_flash.modulate = color


## Drives CloudsFlash beside SkyFlash for one lightning pulse (ratio 1 → 0).
func _sync_clouds_flash_with_sky(sky_flash_alpha_peak: float, ratio: float) -> void:
	var peak := StormDeckBackdrop.clouds_flash_peak(sky_flash_alpha_peak)
	_set_clouds_flash_alpha(peak * clampf(ratio, 0.0, 1.0))


func _update_rain(delta: float) -> void:
	if rain_layer == null:
		return
	var min_y: float = StormDeckVariationScript.VISIBLE_TOP_Y
	var max_top_y: float = COMBAT_BAND_TOP_Y - StormDeckVariationScript.RAIN_DROP_SIZE.y - 2.0
	var span := maxf(1.0, max_top_y - min_y)
	for child in rain_layer.get_children():
		var drop := child as ColorRect
		if drop == null or not drop.visible:
			continue
		var next_top := drop.offset_top + RAIN_FALL_SPEED * delta
		if next_top > max_top_y:
			next_top = min_y + fmod(next_top - min_y, span)
		drop.offset_top = next_top
		drop.offset_bottom = next_top + StormDeckVariationScript.RAIN_DROP_SIZE.y


func _update_ambient_lightning(delta: float) -> void:
	if sky_flash == null:
		return
	if _lightning_remaining > 0.0:
		_lightning_remaining = maxf(0.0, _lightning_remaining - delta)
		var ratio := _lightning_remaining / AMBIENT_LIGHTNING_DURATION
		sky_flash.color = Color(1.0, 1.0, 1.0, AMBIENT_LIGHTNING_ALPHA * ratio)
		_sync_clouds_flash_with_sky(AMBIENT_LIGHTNING_ALPHA, ratio)
		return
	_set_clouds_flash_alpha(0.0)
	_lightning_cooldown -= delta
	if _lightning_cooldown <= 0.0:
		_lightning_cooldown = AMBIENT_LIGHTNING_INTERVAL
		_lightning_remaining = AMBIENT_LIGHTNING_DURATION
		sky_flash.color = Color(1.0, 1.0, 1.0, AMBIENT_LIGHTNING_ALPHA)
		_sync_clouds_flash_with_sky(AMBIENT_LIGHTNING_ALPHA, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if not _framing_active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action("ui_accept") or event.is_action("interact"):
			get_viewport().set_input_as_handled()
			complete_storm_framing_page()


## Closes the open locked storm page (framing, escalation, or rescue) and runs its follow-up.
func complete_storm_framing_page() -> void:
	if not _framing_active:
		return
	var completed_id := _page_id
	var on_complete := _page_on_complete
	_framing_active = false
	_page_id = ""
	_page_on_complete = Callable()
	storm_dialogue_layer.visible = false
	if not _climax_locked:
		RunState.transient["dialogue_active"] = false
		RunState.leave_unsafe_state("dialogue")
	if completed_id == FRAMING_ENTRY_ID:
		if RunState.selected_slot_id > 0 and SaveService.has_save(RunState.selected_slot_id):
			SaveService.record_story_flag(FRAMED_FLAG, true)
		else:
			RunState.record_story_flag(FRAMED_FLAG, true)
	RunState.state_changed.emit()
	if on_complete.is_valid():
		on_complete.call()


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
		# List slide needs world collision (arena innocents stay mask 0 / stationary).
		if node is CollisionObject2D:
			(node as CollisionObject2D).collision_mask = WORLD_COLLISION_MASK
		var visual := node.get_node_or_null("Visual") as AnimatedSprite2D
		if visual != null:
			visual.sprite_frames = HARBOR_FRAMES
			visual.offset = Vector2(0, -8)
			if HARBOR_FRAMES.has_animation(&"idle_down"):
				visual.play(&"idle_down")
		var status := node.get_node_or_null("Status") as Label
		if status != null:
			status.visible = false


## Sliding crates/barrels that take the list nudge and clutter combat (cargo chaos feel spike).
func _spawn_loose_cargo() -> void:
	_loose_cargo_root = get_node_or_null("LooseCargo") as Node2D
	if _loose_cargo_root == null:
		_loose_cargo_root = Node2D.new()
		_loose_cargo_root.name = "LooseCargo"
		add_child(_loose_cargo_root)
		# Sit above DeckVisual so cargo reads on the planks, under actors when possible.
		var deck_node := get_node_or_null("DeckVisual")
		if deck_node != null:
			move_child(_loose_cargo_root, deck_node.get_index() + 1)
	for entry in LOOSE_CARGO_LAYOUT:
		var cargo: CharacterBody2D = StormLooseCargo.create(int(entry["kind"]), DECK_FLOOR_Y)
		cargo.position.x = float(entry["x"])
		_loose_cargo_root.add_child(cargo)


## Bounded deck dressing (E3-S04-AC02): one seeded preset per deck entry. Dressing only.
func _apply_storm_deck_variation() -> void:
	var variation_seed := randi()
	StormDeckVariationScript.apply(self, StormDeckVariationScript.preset_for_seed(variation_seed))


## Opening beat: framing page first (once), then the storm waves.
func _begin_storm_flow() -> void:
	if _is_framed():
		_start_next_wave()
		return
	if not _show_page(FRAMING_ENTRY_ID, _start_next_wave):
		_start_next_wave()


func _is_framed() -> bool:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	return bool(flags.get(FRAMED_FLAG, false))


## Opens a locked page (dialogue layer) for one dialogue entry. Returns false if the entry is missing.
func _show_page(dialogue_id: String, on_complete: Callable) -> bool:
	var entry := DialogueCatalogScript.require_entry(dialogue_id)
	if entry.is_empty():
		return false
	var pages: Array = entry.get("pages", [])
	if pages.is_empty():
		return false
	var page: Dictionary = pages[0]
	_framing_active = true
	_page_id = dialogue_id
	_page_on_complete = on_complete
	storm_speaker.text = str(page.get("speaker", "Captain"))
	storm_text.text = str(page.get("text", ""))
	storm_dialogue_layer.visible = true
	RunState.transient["dialogue_active"] = true
	RunState.enter_unsafe_state("dialogue")
	return true


func _start_next_wave() -> void:
	if _wave_active or _framing_active or _climax_phase != ClimaxPhase.NONE:
		return
	var done := RunStateLogic.storm_waves_completed(RunState.durable, RunState.transient)
	if done >= GrayboxConfig.STORM_WAVES.size():
		_start_overboard_climax()
		return
	var next := done + 1
	if next == 1:
		_spawn_wave(1)
		return
	if _show_page("dlg.ship.storm_escalation.%d" % next, _spawn_wave.bind(next)):
		return
	_spawn_wave(next)


func _spawn_wave(wave_number: int) -> void:
	var spec: Dictionary = GrayboxConfig.STORM_WAVES[wave_number - 1]
	for x in spec["spawn_x"]:
		var demon := TARGET_SCENE.instantiate() as Node2D
		demon.set("target_kind", "demon")
		demon.set("starting_hp", int(spec["hp"]))
		demon.set("attacks_enabled", true)
		demon.set("persists_hp_to_run_state", false)
		demon.position = Vector2(float(x), DECK_FLOOR_Y)
		if demon is CollisionObject2D:
			(demon as CollisionObject2D).collision_mask = WORLD_COLLISION_MASK
		demons_root.add_child(demon)
	_current_wave = wave_number
	_wave_active = true


func _living_demon_count() -> int:
	var count := 0
	for demon in demons_root.get_children():
		if is_instance_valid(demon) and not demon.is_queued_for_deletion() and not demon.is_banished():
			count += 1
	return count


func _on_wave_cleared(wave_number: int) -> void:
	_wave_active = false
	_set_storm_state(wave_number, _storm_rescued())
	if wave_number == 1:
		# Rescue interlude (one action). Its checkpoint (CP1) is recorded after the action, so a
		# later failure never replays the rescue.
		if not _show_page(RESCUE_ENTRY_ID, _on_rescue_complete):
			_on_rescue_complete()
		return
	if wave_number == GrayboxConfig.STORM_WAVES.size():
		_commit_final_checkpoint()
		_start_overboard_climax()
		return
	_record_local_checkpoint(wave_number)
	_start_next_wave()


func _on_rescue_complete() -> void:
	_set_storm_state(1, true)
	_record_local_checkpoint(1)
	_start_next_wave()


## CP1 and CP2: in-session local snapshots, full HP (D2). Not written to disk (D13).
func _record_local_checkpoint(wave_number: int) -> void:
	var local := RunStateLogic.fresh_transient()
	local["player_hp"] = GrayboxConfig.STARTING_HP
	local["storm"] = {"wave": wave_number, "demons": [], "rescued": _storm_rescued()}
	var cp_id := str(GrayboxConfig.STORM_CHECKPOINT_IDS[wave_number])
	var spawn: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS[cp_id]
	RunState.set_local_checkpoint(cp_id, DECK_SCENE_ID, spawn, local)


## CP3: atomic Safe Resume Point on disk (D9), with the durable rescue and CP3 flags.
func _commit_final_checkpoint() -> void:
	RunState.record_story_flag(RESCUE_FLAG, true)
	RunState.record_story_flag(CP3_FLAG, true)
	var spawn: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS["ship_deck-cp3"]
	var candidate := RunState.build_safe_boundary_candidate(
		DECK_SCENE_ID,
		"ship_deck-cp3",
		spawn,
		true,
	)
	SaveService.commit_safe_boundary(candidate)
	RunState.state_changed.emit()


func _storm_rescued() -> bool:
	var storm: Dictionary = RunState.transient.get("storm", {})
	return bool(storm.get("rescued", false))


func _set_storm_state(wave_number: int, rescued: bool) -> void:
	RunState.transient["storm"] = {"wave": wave_number, "demons": [], "rescued": rescued}
	RunState.state_changed.emit()


## Step 1 of the forced overboard climax (E3-S03 / UX §8): hold 1.0 s with controls locked.
func _start_overboard_climax() -> void:
	if _climax_phase != ClimaxPhase.NONE:
		return
	_climax_phase = ClimaxPhase.HOLD
	_climax_timer = 0.0
	_climax_locked = true
	RunState.transient["dialogue_active"] = true
	RunState.enter_unsafe_state("dialogue")


## Steps the forced overboard climax forward by `delta` seconds (game time; paused when tree paused).
func advance_overboard_climax(delta: float) -> void:
	if _climax_phase == ClimaxPhase.NONE or _climax_phase == ClimaxPhase.DONE:
		return
	match _climax_phase:
		ClimaxPhase.HOLD:
			_climax_timer += delta
			if _climax_timer >= OVERBOARD_HOLD_SECONDS:
				_climax_phase = ClimaxPhase.DIALOGUE
				_climax_timer = 0.0
				if not _show_page(OVERBOARD_ENTRY_ID, _on_overboard_page_complete):
					_on_overboard_page_complete()
		ClimaxPhase.DIALOGUE:
			pass
		ClimaxPhase.STORM_PEAK:
			_climax_timer += delta
			var peak_ratio := clampf(1.0 - (_climax_timer / OVERBOARD_PEAK_SECONDS), 0.0, 1.0)
			if sky_flash != null:
				sky_flash.color = Color(1.0, 1.0, 1.0, SKY_BRIGHTEN_ALPHA * peak_ratio)
			_sync_clouds_flash_with_sky(SKY_BRIGHTEN_ALPHA, peak_ratio)
			if _climax_timer >= OVERBOARD_PEAK_SECONDS:
				if sky_flash != null:
					sky_flash.color = Color(1.0, 1.0, 1.0, 0.0)
				_set_clouds_flash_alpha(0.0)
				_begin_throw()
		ClimaxPhase.THROW:
			_climax_timer += delta
			var t := clampf(_climax_timer / OVERBOARD_THROW_SECONDS, 0.0, 1.0)
			if player != null:
				player.position = _throw_start_pos.lerp(Vector2(RAIL_EXIT_X, RAIL_EXIT_Y), t)
			if _climax_timer >= OVERBOARD_THROW_SECONDS:
				_climax_phase = ClimaxPhase.WATER_FADE
				_climax_timer = 0.0
		ClimaxPhase.WATER_FADE:
			_climax_timer += delta
			var fade_alpha := clampf(_climax_timer / OVERBOARD_FADE_SECONDS, 0.0, 1.0)
			if water_fade != null:
				water_fade.color = Color(0.114, 0.231, 0.325, fade_alpha)
			if _climax_timer >= OVERBOARD_FADE_SECONDS:
				_climax_phase = ClimaxPhase.DONE
				_commit_fish_entry_boundary()


func _on_overboard_page_complete() -> void:
	_climax_phase = ClimaxPhase.STORM_PEAK
	_climax_timer = 0.0
	if sky_flash != null:
		sky_flash.color = Color(1.0, 1.0, 1.0, SKY_BRIGHTEN_ALPHA)
	_sync_clouds_flash_with_sky(SKY_BRIGHTEN_ALPHA, 1.0)


func _begin_throw() -> void:
	_climax_phase = ClimaxPhase.THROW
	_climax_timer = 0.0
	if player != null:
		player.set_physics_process(false)
		_throw_start_pos = player.position
		var visual := player.get_node_or_null("Visual") as AnimatedSprite2D
		if visual != null and visual.sprite_frames != null and visual.sprite_frames.has_animation(&"fall"):
			visual.play(&"fall")


## Step 6: atomic fish-entry save boundary (`chapter=great_fish`) and transition to `great_fish`.
func _commit_fish_entry_boundary() -> void:
	_climax_locked = false
	RunState.transient["dialogue_active"] = false
	RunState.leave_unsafe_state("dialogue")
	var prev_durable := RunState.durable.duplicate(true)
	RunState.set_chapter(FISH_SCENE_ID)
	RunState.set_site(FISH_SCENE_ID)
	var fish_spawn: Vector2 = GrayboxConfig.SAFE_SPAWNS[FISH_SCENE_ID]
	var candidate := RunState.build_safe_boundary_candidate(
		FISH_SCENE_ID,
		"%s-arrival" % FISH_SCENE_ID,
		fish_spawn,
		true,
	)
	var commit_result: Dictionary = SaveService.commit_safe_boundary(candidate)
	if not bool(commit_result.get("ok", false)):
		RunState.rollback_durable(prev_durable)
		return
	TransitionService.request(FISH_SCENE_ID, fish_spawn, false)
