extends CharacterBody2D

## Ambient villager (spec-village-npc-routines). Loops through its waypoints, then home, over the
## village path network. A stop on a building door is a visit: the villager takes the door, goes
## inside (hidden, no collider) for a few seconds, and walks back out. It yields to the player and
## never pushes. It moves by position, so it does not use move_and_slide. No interact(), no [E]
## prompt, no nameplate: greetings are deferred.

const VillageRoutes := preload("res://scripts/campaigns/jonah/village_routes.gd")

enum State { IDLE, WALK, PAUSE, DOOR_WAIT, INSIDE }

const SPEED := 20.0
const ARRIVE_DISTANCE := 1.5
## Body size and centre offset, matching the Collision shape in gath_hepher.tscn.
const BODY_SIZE := Vector2(10, 8)
const BODY_CENTER := Vector2(0, -4)
## Extra gap kept between this body and the player's body when yielding.
const CLEARANCE := 2.0
const REROUTE_AFTER := 1.0
const ABANDON_AFTER := 3.0
const CROWD_RADIUS := 80.0
const CROWD_LIMIT := 2
const CROWD_RETRY := 2.0
const DOOR_WAIT_LIMIT := 15.0
const PAUSE_RANGE := Vector2(3.0, 8.0)
const VISIT_RANGE := Vector2(4.0, 12.0)

@export var home: NodePath
@export var waypoints: Array[Vector2] = []

@onready var visual: AnimatedSprite2D = $Visual

var _routes: VillageRoutes
var _stops: Array[Vector2] = []
var _stop := 0
var _resume := 0
var _path := PackedVector2Array()
var _next := 0
var _state := State.IDLE
var _timer := 0.0
var _blocked := 0.0
var _rerouted := false
var _holding := false
var _door := Vector2i.ZERO
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	if visual.sprite_frames != null and visual.sprite_frames.has_animation(&"idle_down"):
		visual.play(&"idle_down")
	_rng.randomize()


func _exit_tree() -> void:
	_drop_door()


## Called by the hub once the village routes exist. Stops are the waypoints, then the home door.
func bind_routes(routes: VillageRoutes) -> void:
	var home_building := get_node_or_null(home) as Node2D
	if home_building == null or not home_building.is_in_group("village_house"):
		return
	if home_building.is_in_group("jonahs_house") or waypoints.is_empty():
		return
	var door: Vector2i = routes.door_cell_of(home_building)
	if door == routes.NO_CELL:
		return
	_routes = routes
	_stops = waypoints.duplicate()
	_stops.append(routes.center_of(door))
	_go_to(0)


func _physics_process(delta: float) -> void:
	if _routes == null or _state == State.IDLE:
		return
	if bool(RunState.transient.get("dialogue_active", false)):
		return
	match _state:
		State.WALK:
			_walk(delta)
		State.PAUSE:
			_timer -= delta
			if _timer <= 0.0:
				_go_to(_resume)
		State.DOOR_WAIT:
			_wait_for_door(delta)
		State.INSIDE:
			_timer -= delta
			if _timer <= 0.0:
				_leave_building()


func _go_to(index: int) -> void:
	_stop = index
	var target := _stops[index]
	if _crowded(target):
		_pause_for(CROWD_RETRY, index)
		return
	_path = _routes.route(global_position, target)
	if _path.is_empty():
		# Unreachable stop: skip it rather than stall.
		_pause_for(PAUSE_RANGE.x, _following(index))
		return
	_next = 0
	_blocked = 0.0
	_rerouted = false
	_state = State.WALK


func _walk(delta: float) -> void:
	if _next >= _path.size():
		_arrive()
		return
	var point := _path[_next]
	var last := _next == _path.size() - 1
	var cell: Vector2i = _routes.cell_of(point)
	if last and not _holding and _routes.building_at(cell) != null:
		if not _routes.try_reserve(cell, self):
			_door = cell
			_timer = 0.0
			_state = State.DOOR_WAIT
			return
		_holding = true
		_door = cell
	var to_point := point - global_position
	var reaching := to_point.length() <= ARRIVE_DISTANCE
	# Every move, including the final snap onto a point, is checked before it happens.
	var ahead := point if reaching else global_position + to_point.normalized() * minf(SPEED * delta, to_point.length())
	if _yielding(ahead) or _crowded(ahead):
		_blocked += delta
		if _blocked >= ABANDON_AFTER:
			_abandon()
		elif _blocked >= REROUTE_AFTER and not _rerouted:
			# Re-route, but skip the first point: it is the cell centre we may already be past.
			# Walking back to it would reset the block timer and livelock.
			_rerouted = true
			_path = _routes.route(global_position, _stops[_stop])
			_next = mini(1, maxi(_path.size() - 1, 0))
		return
	_blocked = 0.0
	_rerouted = false
	visual.flip_h = (ahead - global_position).x < 0.0
	global_position = ahead
	if reaching:
		_next += 1


func _wait_for_door(delta: float) -> void:
	_timer += delta
	if _timer >= DOOR_WAIT_LIMIT:
		_pause_for(PAUSE_RANGE.x, _following(_stop))
		return
	if _routes.try_reserve(_door, self):
		_holding = true
		_state = State.WALK


func _arrive() -> void:
	var building: Node2D = _routes.building_at(_routes.cell_of(_stops[_stop]))
	if building != null and _holding:
		_state = State.INSIDE
		_timer = _rng.randf_range(VISIT_RANGE.x, VISIT_RANGE.y)
		visible = false
		collision_layer = 0
		return
	_pause_for(_rng.randf_range(PAUSE_RANGE.x, PAUSE_RANGE.y), _following(_stop))


func _leave_building() -> void:
	# Stay inside a little longer rather than reappear into a crowd or onto the player.
	if _crowded(global_position) or _yielding(global_position):
		_timer = CROWD_RETRY
		return
	visible = true
	collision_layer = 1
	_drop_door()
	_go_to(_following(_stop))


func _abandon() -> void:
	_drop_door()
	# Carry on to the next stop straight away. Pausing here could stall in the gate approach.
	_go_to(_following(_stop))


func _drop_door() -> void:
	if _holding:
		_routes.release(_door, self)
		_holding = false


func _pause_for(seconds: float, next_stop: int) -> void:
	_state = State.PAUSE
	_timer = seconds
	_resume = next_stop


func _following(index: int) -> int:
	return (index + 1) % _stops.size()


## Yield to the player: wait while this body would overlap the player's body on the next step.
## Uses the real collision rectangles, so approaches from any side are covered. Never push.
func _yielding(next_position: Vector2) -> bool:
	var mine := Rect2(next_position + BODY_CENTER - BODY_SIZE * 0.5, BODY_SIZE).grow(CLEARANCE)
	for node in get_tree().get_nodes_in_group("player"):
		var player := node as Node2D
		if player == null or player.get_parent() != get_parent():
			continue
		var shape_node := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node == null or not (shape_node.shape is RectangleShape2D):
			continue
		var rect_shape := shape_node.shape as RectangleShape2D
		var theirs := Rect2(shape_node.global_position - rect_shape.size * 0.5, rect_shape.size)
		if mine.intersects(theirs):
			return true
	return false


## Soft cap: standing at this point must leave every outdoor villager with at most CROWD_LIMIT
## neighbours within CROWD_RADIUS. Checks the newcomer and each villager it would crowd.
func _crowded(point: Vector2) -> bool:
	var near := _outdoor_villagers_within(point, [self])
	if near.size() > CROWD_LIMIT:
		return true
	for other in near:
		var their_neighbours := _outdoor_villagers_within(other.global_position, [self, other])
		if their_neighbours.size() >= CROWD_LIMIT:
			return true
	return false


func _outdoor_villagers_within(point: Vector2, skip: Array) -> Array:
	var found: Array = []
	for node in get_tree().get_nodes_in_group("village_villager"):
		var other := node as Node2D
		if other == null or skip.has(other) or other.get_parent() != get_parent() or not other.visible:
			continue
		if other.global_position.distance_to(point) <= CROWD_RADIUS:
			found.append(other)
	return found
