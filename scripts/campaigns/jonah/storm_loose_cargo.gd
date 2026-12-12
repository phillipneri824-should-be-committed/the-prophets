extends CharacterBody2D

## Sliding crate / barrel for the storm deck. List nudge is cargo-only friction + a 1D convoy:
## while the downhill sign holds, contacting pieces share the slowest member's rate. On reverse,
## pairs peel apart (native rates + temporary collision exceptions) until they separate, then may
## couple again on a fresh hit. Not rigid-body physics.

const BarrelFaceScript = preload("res://scripts/campaigns/jonah/storm_barrel_face.gd")

const INK := Color("#3F2631")
const RAIL_WOOD := Color("#9A744F")
const DECK_TIMBER := Color("#C77857")
const DECK_SEAM := Color("#83553E")
## End-on barrel radius (matches storm_barrel_face). Rotation ≈ distance/radius (rolling without slip).
const BARREL_RADIUS_PX := 7.0
const BARREL_ROLL_PER_PX := 1.0 / BARREL_RADIUS_PX

## Native slide vs Jonah's list_push. Barrels scream across the deck; crates ≈ sticky.
const BARREL_SLIDE_SCALE := 2.5
const CRATE_SLIDE_SCALE := 0.25
## Crates need a stronger lean before they budge (art px/s of raw list_push).
const CRATE_MIN_ABS_PUSH := 14.0
## Barrel inertia (feel, not rigid body): catch the list quickly, coast a long way when it eases.
const BARREL_ACCEL_PX_PER_SEC2 := 320.0
const BARREL_DECEL_PX_PER_SEC2 := 28.0
## Contact slop so pieces that kiss still couple.
const TOUCH_SLOP_PX := 1.5
const WALL_PROBE_PX := 2.0

enum Kind { CRATE, BARREL }

## Raw downhill push from ship_deck (Jonah's rate). Native/convoy rates are derived from this.
var list_push := 0.0
## Target horizontal rate after friction + convoy. Barrels ease toward this; crates snap.
var slide_rate := 0.0
var kind: int = Kind.CRATE

var _visual: Node2D
var _half_width := 7.0
## Barrel coasting speed (crates unused). Survives brief zero list so they keep rolling.
var _coast_x := 0.0

## Last nonzero list-nudge sign. Used to detect apex reverses.
static var _last_nudge_sign := 0.0
## Pairs that must run at native rates (and pass through each other) until they no longer touch.
static var _peeling_pairs: Dictionary = {}


static func create(cargo_kind: int, floor_y: float) -> CharacterBody2D:
	var cargo := CharacterBody2D.new()
	cargo.set_script(load("res://scripts/campaigns/jonah/storm_loose_cargo.gd") as Script)
	cargo.kind = cargo_kind
	cargo.position = Vector2(0.0, floor_y)
	return cargo


## Friction-scaled rate for one piece before convoy coupling.
static func native_slide_rate_for(kind_value: int, push: float) -> float:
	if absf(push) < 0.001:
		return 0.0
	if kind_value == Kind.CRATE:
		if absf(push) < CRATE_MIN_ABS_PUSH:
			return 0.0
		return push * CRATE_SLIDE_SCALE
	return push * BARREL_SLIDE_SCALE


## Slowest absolute native wins; sign follows the shared list nudge.
static func convoy_rate(natives: Array) -> float:
	if natives.is_empty():
		return 0.0
	var min_abs := INF
	var nudge_sign := 0.0
	for value in natives:
		var rate := float(value)
		min_abs = minf(min_abs, absf(rate))
		if nudge_sign == 0.0 and absf(rate) >= 0.001:
			nudge_sign = signf(rate)
	if min_abs == INF:
		return 0.0
	return nudge_sign * min_abs


## Assign slide_rate on every loose piece: native friction, then slowest-wins in contact groups.
## World wall pins count as rate 0. Nudge reverses peel current contacts until they separate.
static func apply_convoy_rates(pieces: Array) -> void:
	if pieces.is_empty():
		return
	var push_sign := _shared_push_sign(pieces)
	if push_sign != 0.0 and _last_nudge_sign != 0.0 and push_sign != _last_nudge_sign:
		_begin_peel_for_touching(pieces)
	if push_sign != 0.0:
		_last_nudge_sign = push_sign
	_clear_peels_that_separated()

	var natives: Dictionary = {}
	for piece in pieces:
		var body := piece as CharacterBody2D
		if body == null:
			continue
		var native := native_slide_rate_for(int(body.get("kind")), float(body.get("list_push")))
		if absf(native) >= 0.001 and body.call("is_wall_blocked_along", signf(native)):
			native = 0.0
		natives[body] = native

	var parent: Dictionary = {}
	for body in natives.keys():
		parent[body] = body

	var bodies: Array = natives.keys()
	for i in range(bodies.size()):
		for j in range(i + 1, bodies.size()):
			var a: CharacterBody2D = bodies[i]
			var b: CharacterBody2D = bodies[j]
			if bool(a.call("touches_cargo", b)) and not is_peeling_pair(a, b):
				_union(parent, a, b)

	var groups: Dictionary = {}
	for body in bodies:
		var root: Variant = _find(parent, body)
		if not groups.has(root):
			groups[root] = []
		(groups[root] as Array).append(body)

	for root in groups.keys():
		var members: Array = groups[root]
		var member_natives: Array = []
		for member in members:
			member_natives.append(natives[member])
		var rate := convoy_rate(member_natives)
		# Prefer the live list_push sign so a zero-native crate in a group still faces downhill.
		if push_sign != 0.0 and absf(rate) >= 0.001:
			rate = push_sign * absf(rate)
		elif push_sign != 0.0 and rate == 0.0:
			rate = 0.0
		for member in members:
			member.set("slide_rate", rate)


static func reset_convoy_state() -> void:
	_last_nudge_sign = 0.0
	for key in _peeling_pairs.keys():
		var pair: Array = _peeling_pairs[key]
		if pair.size() >= 2 and is_instance_valid(pair[0]) and is_instance_valid(pair[1]):
			(pair[0] as CharacterBody2D).remove_collision_exception_with(pair[1])
			(pair[1] as CharacterBody2D).remove_collision_exception_with(pair[0])
	_peeling_pairs.clear()


static func _shared_push_sign(pieces: Array) -> float:
	for piece in pieces:
		var push := float(piece.get("list_push"))
		if absf(push) >= 0.001:
			return signf(push)
	return 0.0


static func _pair_key(a: Object, b: Object) -> String:
	var id_a := a.get_instance_id()
	var id_b := b.get_instance_id()
	return "%d:%d" % [mini(id_a, id_b), maxi(id_a, id_b)]


static func is_peeling_pair(a: Object, b: Object) -> bool:
	return _peeling_pairs.has(_pair_key(a, b))


static func _begin_peel_for_touching(pieces: Array) -> void:
	for i in range(pieces.size()):
		var a := pieces[i] as CharacterBody2D
		if a == null:
			continue
		for j in range(i + 1, pieces.size()):
			var b := pieces[j] as CharacterBody2D
			if b == null:
				continue
			if not bool(a.call("touches_cargo", b)):
				continue
			var key := _pair_key(a, b)
			if _peeling_pairs.has(key):
				continue
			a.add_collision_exception_with(b)
			b.add_collision_exception_with(a)
			_peeling_pairs[key] = [a, b]


static func _clear_peels_that_separated() -> void:
	var done: Array[String] = []
	for key in _peeling_pairs.keys():
		var pair: Array = _peeling_pairs[key]
		var a: CharacterBody2D = pair[0] if pair.size() > 0 else null
		var b: CharacterBody2D = pair[1] if pair.size() > 1 else null
		var still_touching := (
			is_instance_valid(a)
			and is_instance_valid(b)
			and bool(a.call("touches_cargo", b))
		)
		if still_touching:
			continue
		if is_instance_valid(a) and is_instance_valid(b):
			a.remove_collision_exception_with(b)
			b.remove_collision_exception_with(a)
		done.append(str(key))
	for key in done:
		_peeling_pairs.erase(key)


static func _find(parent: Dictionary, node: Variant) -> Variant:
	while parent[node] != node:
		parent[node] = parent[parent[node]]
		node = parent[node]
	return node


static func _union(parent: Dictionary, a: Variant, b: Variant) -> void:
	var root_a: Variant = _find(parent, a)
	var root_b: Variant = _find(parent, b)
	if root_a != root_b:
		parent[root_a] = root_b


func _ready() -> void:
	add_to_group("storm_loose")
	# Layer 1 = world + blockers so Jonah (mask 1) and other actors cannot clip through.
	collision_layer = 1
	collision_mask = 1
	_half_width = BARREL_RADIUS_PX if kind == Kind.BARREL else 7.0
	_build_visual()
	_build_collision()


func _physics_process(delta: float) -> void:
	if kind == Kind.BARREL:
		_coast_x = integrate_barrel_coast(_coast_x, slide_rate, delta)
		velocity.x = _coast_x
	else:
		_coast_x = slide_rate
		velocity.x = slide_rate
	if not is_on_floor():
		velocity.y += GrayboxConfig.SIDE_SCROLL_GRAVITY * delta
	else:
		velocity.y = 0.0
	var before_x := global_position.x
	move_and_slide()
	# Hard stop against a real wall kills coast so they don't grind forever.
	if kind == Kind.BARREL and absf(_coast_x) >= 0.001 and is_wall_blocked_along(signf(_coast_x)):
		_coast_x = 0.0
		velocity.x = 0.0
	if kind == Kind.BARREL and _visual != null:
		_visual.rotation += (global_position.x - before_x) * BARREL_ROLL_PER_PX


## Speeds up briskly with the list; slows / reverses lazily so barrels keep rolling further.
static func integrate_barrel_coast(current: float, target: float, delta: float) -> float:
	var same_dir := absf(current) < 0.001 or signf(current) == signf(target) or absf(target) < 0.001
	var speeding_up := same_dir and absf(target) > absf(current) + 0.1
	var rate := BARREL_ACCEL_PX_PER_SEC2 if speeding_up else BARREL_DECEL_PX_PER_SEC2
	return move_toward(current, target, rate * delta)


func native_slide_rate(push: float = list_push) -> float:
	return native_slide_rate_for(kind, push)


func touches_cargo(other: CharacterBody2D) -> bool:
	if other == null or other == self:
		return false
	var other_half := 7.0
	if other.get("kind") != null:
		other_half = BARREL_RADIUS_PX if int(other.get("kind")) == Kind.BARREL else 7.0
	elif other.get("_half_width") != null:
		other_half = float(other.get("_half_width"))
	if absf(global_position.y - other.global_position.y) > 24.0:
		return false
	return absf(global_position.x - other.global_position.x) <= (_half_width + other_half + TOUCH_SLOP_PX)


## True only when a side wall / rail stops the probe. Floor recovery and other storm_loose
## bodies are ignored so crate jams stay convoy logic and floor contact does not pin everyone.
func is_wall_blocked_along(dir_sign: float) -> bool:
	if absf(dir_sign) < 0.001:
		return false
	var hit := move_and_collide(Vector2(dir_sign * WALL_PROBE_PX, 0.0), true, 0.08, false)
	if hit == null:
		return false
	var collider := hit.get_collider()
	if collider is Node and (collider as Node).is_in_group("storm_loose"):
		return false
	return absf(hit.get_normal().x) > 0.5


func _build_visual() -> void:
	_visual = Node2D.new()
	_visual.name = "Visual"
	add_child(_visual)
	if kind == Kind.BARREL:
		# Tipped / rolling: lid faces the camera; Visual origin at barrel center so spin doesn't orbit.
		_visual.position = Vector2(0.0, -BARREL_RADIUS_PX)
		var face := Node2D.new()
		face.set_script(BarrelFaceScript)
		_visual.add_child(face)
		face.queue_redraw()
	else:
		_add_rect(_visual, Rect2(-8.0, -16.0, 16.0, 16.0), INK)
		_add_rect(_visual, Rect2(-7.0, -15.0, 14.0, 14.0), RAIL_WOOD)
		_add_rect(_visual, Rect2(-5.0, -13.0, 10.0, 10.0), DECK_TIMBER)
		_add_rect(_visual, Rect2(-7.0, -9.0, 14.0, 2.0), DECK_SEAM)


func _build_collision() -> void:
	var shape := CollisionShape2D.new()
	shape.name = "Collision"
	if kind == Kind.BARREL:
		# Round-ish footprint for a barrel lying on its side / rolling on the lid axis.
		var circle := CircleShape2D.new()
		circle.radius = BARREL_RADIUS_PX
		shape.shape = circle
		shape.position = Vector2(0.0, -BARREL_RADIUS_PX)
	else:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(14.0, 14.0)
		shape.position = Vector2(0.0, -7.0)
		shape.shape = rect
	add_child(shape)


func _add_rect(parent: Node2D, rect: Rect2, color: Color) -> void:
	var fill := ColorRect.new()
	fill.position = rect.position
	fill.size = rect.size
	fill.color = color
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(fill)
