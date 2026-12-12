extends CharacterBody2D

const FRIENDLY_FRAMES := preload("res://art/characters/innocents/sheep.tres")
const DEMON_FRAMES := preload("res://art/characters/demons/imp.tres")
const DemonAttackStateScript = preload("res://scripts/actors/demon_attack_state.gd")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")

const PIP_SIZE := Vector2(3.0, 3.0)
const PIP_GAP := 2.0

signal reacted(is_innocent: bool)

@export_enum("innocent", "demon") var target_kind: String = "innocent"
@export var starting_hp: int = 2
@export var hit_inert: bool = false
@export var attacks_enabled: bool = false
@export var warning_duration: float = GrayboxConfig.DEMON_WARNING_SECONDS
## The Epic 1 arena Demon shares `RunState.transient["demon_hp"]`. Storm Demons keep their own HP.
@export var persists_hp_to_run_state: bool = true
@onready var visual: AnimatedSprite2D = $Visual
@onready var status_label: Label = $Status
@onready var warning_ring: Node2D = $WarningRing
@onready var contact_area: Area2D = $ContactArea
@onready var hp_pips: Node2D = $HpPips

var _state: TargetState
var _attack_state: RefCounted
var _hit_player_this_attack := false
var _reaction_tween: Tween
var _defeat_started := false
var _owns_interaction_lock := false
## Extra sideways velocity from a ship's list. Set by the storm deck each frame; 0 elsewhere.
var list_push := 0.0


func _ready() -> void:
	visual.sprite_frames = DEMON_FRAMES if target_kind == "demon" else FRIENDLY_FRAMES
	visual.offset = Vector2(0, -16) if target_kind == "demon" else Vector2(0, -8)
	if visual.sprite_frames.has_animation(&"idle"):
		visual.play(&"idle")
	var kind := TargetState.Kind.INNOCENT
	if target_kind == "demon":
		kind = TargetState.Kind.DEMON
	_state = TargetState.new(kind, starting_hp)
	_attack_state = DemonAttackStateScript.new(warning_duration)
	contact_area.monitoring = false
	_build_hp_pips()
	_sync_from_run_state()
	RunState.state_changed.connect(_sync_from_run_state)
	_update_status()


func _exit_tree() -> void:
	_release_interaction_lock()
	if RunState.state_changed.is_connected(_sync_from_run_state):
		RunState.state_changed.disconnect(_sync_from_run_state)


func _physics_process(delta: float) -> void:
	_update_demon_attack(delta)
	_apply_list_push(delta)


## Storm list slide: same downhill rate as Jonah. Needs collision_mask on world geometry
## (storm deck sets mask = 1 on crew and wave Demons). Arena targets keep mask 0 and never slide.
func _apply_list_push(delta: float) -> void:
	if _defeat_started or absf(list_push) < 0.001:
		velocity.x = 0.0
		return
	velocity.x = list_push
	if not is_on_floor():
		velocity.y += GrayboxConfig.SIDE_SCROLL_GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()


func _update_demon_attack(delta: float) -> void:
	if target_kind != "demon" or not attacks_enabled or _defeat_started:
		if _attack_state != null and _attack_state.phase != DemonAttackStateScript.Phase.IDLE:
			_attack_state.cancel()
		contact_area.monitoring = false
		warning_ring.set_warning(false, 0.0)
		return
	# No new warning during the storm restore grace (§6.7). A pending warning is cancelled and
	# starts again after the grace.
	var grace := float(RunState.transient.get("restore_grace_remaining", 0.0))
	if RunState.blocks_player_control() or bool(RunState.transient.get("dialogue_active", false)) or grace > 0.0:
		_attack_state.cancel()
		contact_area.monitoring = false
		warning_ring.set_warning(false, 0.0)
		return
	if _attack_state.phase == DemonAttackStateScript.Phase.IDLE:
		_attack_state.request_attack()
		_hit_player_this_attack = false
	_attack_state.advance(delta)
	warning_ring.set_warning(_attack_state.is_warning(), _attack_state.warning_progress())
	var active: bool = _attack_state.hitbox_active()
	contact_area.monitoring = active
	if active and not _hit_player_this_attack:
		for body in contact_area.get_overlapping_bodies():
			_try_damage_player(body)


func receive_attack(damage: int) -> Dictionary:
	if hit_inert:
		return {"damaged": false, "reacted": false, "defeated": false}
	var result := _state.receive_attack(damage)
	if not result.reacted:
		return result
	reacted.emit(target_kind == "innocent")
	_play_reaction()
	if target_kind == "demon" and persists_hp_to_run_state:
		RunState.transient["demon_hp"] = _state.hp
		RunState.state_changed.emit()
	_update_status()
	if result.defeated:
		_run_defeat()
	return result


func interact() -> void:
	_play_reaction()
	if target_kind == "innocent":
		status_label.text = "harmless neighbor"
	if not bool(RunState.transient.get("interaction_active", false)):
		RunState.transient["interaction_active"] = true
		_owns_interaction_lock = true
	if _reaction_tween != null:
		await _reaction_tween.finished
	_release_interaction_lock()


func _on_contact_area_body_entered(body: Node) -> void:
	if not attacks_enabled or _defeat_started or _attack_state == null or not _attack_state.hitbox_active():
		return
	_try_damage_player(body)


func _try_damage_player(body: Node) -> void:
	if _hit_player_this_attack or body == self or not body.has_method("take_damage"):
		return
	_hit_player_this_attack = true
	body.take_damage(GrayboxConfig.PLAYER_HIT_DAMAGE)


func _play_reaction() -> void:
	if _reaction_tween != null:
		_reaction_tween.kill()
	_reaction_tween = create_tween()
	_reaction_tween.tween_property(visual, "position:y", visual.position.y - 5.0, 0.06)
	_reaction_tween.tween_property(visual, "position:y", visual.position.y, 0.08)


func _release_interaction_lock() -> void:
	if not _owns_interaction_lock:
		return
	RunState.transient["interaction_active"] = false
	_owns_interaction_lock = false


func _run_defeat() -> void:
	if _defeat_started:
		return
	_defeat_started = true
	if _attack_state != null:
		_attack_state.cancel()
	contact_area.monitoring = false
	warning_ring.set_warning(false, 0.0)
	hp_pips.visible = false
	collision_layer = 0
	collision_mask = 0
	var tween := create_tween()
	tween.tween_property(visual, "scale", Vector2(0.2, 0.0), 0.18)
	tween.tween_callback(queue_free)


func _build_hp_pips() -> void:
	for child in hp_pips.get_children():
		child.queue_free()
	if target_kind != "demon":
		hp_pips.visible = false
		return
	var count := maxi(0, starting_hp)
	var total_width := count * PIP_SIZE.x + maxi(0, count - 1) * PIP_GAP
	var start_x := -total_width * 0.5
	for i in range(count):
		var pip := ColorRect.new()
		pip.name = "Pip%d" % i
		pip.size = PIP_SIZE
		pip.position = Vector2(start_x + i * (PIP_SIZE.x + PIP_GAP), 0.0)
		pip.color = UiTheme.GOLD_GLOW
		hp_pips.add_child(pip)
	hp_pips.visible = count > 0


func _update_status() -> void:
	if target_kind == "innocent":
		status_label.visible = true
		status_label.text = "INNOCENT\n(no damage)"
		hp_pips.visible = false
		return
	status_label.visible = false
	status_label.text = ""
	if _defeat_started:
		hp_pips.visible = false
		return
	var children := hp_pips.get_children()
	for i in range(children.size()):
		var pip := children[i] as ColorRect
		if pip != null:
			pip.color = UiTheme.GOLD_GLOW if i < _state.hp else UiTheme.INK
	hp_pips.visible = children.size() > 0


## True once the Demon has been banished (or is playing its banish animation).
func is_banished() -> bool:
	return _defeat_started


func _sync_from_run_state() -> void:
	if target_kind != "demon" or _state == null or not persists_hp_to_run_state:
		return
	_state.hp = maxi(0, int(RunState.transient.get("demon_hp", starting_hp)))
	_state.is_defeated = _state.hp == 0
	_update_status()
	if _state.is_defeated:
		_run_defeat()
