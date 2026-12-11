extends RefCounted

## Village routing (spec-village-npc-routines). A* over the ground's path cells, one occupant per
## door, and each building's door cell: the nearest path cell to its origin + 8 px, searched out to
## DOOR_SEARCH cells. Villagers move by position, so buildings and villagers never need to collide.

const CELL := 16
const DOOR_OFFSET := Vector2(0, 8)
const DOOR_SEARCH := 2
const NO_CELL := Vector2i(-1, -1)

var _astar := AStarGrid2D.new()
var _building_at_door: Dictionary = {}  # Vector2i door cell -> Node2D
var _door_of_building: Dictionary = {}  # Node2D -> Vector2i door cell
var _occupants: Dictionary = {}  # Vector2i door cell -> Node


func _init(ground: Node, buildings: Array) -> void:
	var columns := int(ground.get("columns"))
	var rows := int(ground.get("rows"))
	_astar.region = Rect2i(0, 0, columns, rows)
	_astar.cell_size = Vector2(CELL, CELL)
	_astar.offset = Vector2(CELL, CELL) * 0.5
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_astar.update()
	for y in rows:
		for x in columns:
			var cell := Vector2i(x, y)
			_astar.set_point_solid(cell, not bool(ground.call("is_path_cell", cell)))
	for building in buildings:
		var node := building as Node2D
		if node == null:
			continue
		var door := _find_door(node)
		if door != NO_CELL:
			_door_of_building[node] = door
			_building_at_door[door] = node


## The door cell for a building, or NO_CELL if no walkable cell is close enough.
func door_cell_of(building: Node2D) -> Vector2i:
	return _door_of_building.get(building, NO_CELL)


## The building whose door is at this cell, or null.
func building_at(cell: Vector2i) -> Node2D:
	return _building_at_door.get(cell, null) as Node2D


func cell_of(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).floor())


func center_of(cell: Vector2i) -> Vector2:
	return Vector2(cell) * CELL + Vector2.ONE * (CELL * 0.5)


## Path points (cell centres) from one position to another. Empty when either end is off the path.
func route(from: Vector2, to: Vector2) -> PackedVector2Array:
	var start := cell_of(from)
	var goal := cell_of(to)
	if not _astar.is_in_boundsv(start) or not _astar.is_in_boundsv(goal):
		return PackedVector2Array()
	if _astar.is_point_solid(start) or _astar.is_point_solid(goal):
		return PackedVector2Array()
	return _astar.get_point_path(start, goal)


## One occupant per door. Re-reserving a door you already hold succeeds.
func try_reserve(cell: Vector2i, who: Node) -> bool:
	var holder: Variant = _occupants.get(cell)
	if holder != null and holder != who and is_instance_valid(holder):
		return false
	_occupants[cell] = who
	return true


func release(cell: Vector2i, who: Node) -> void:
	if _occupants.get(cell) == who:
		_occupants.erase(cell)


## The walkable cell nearest the origin by Manhattan distance, so orthogonal neighbours win over
## diagonals at the same radius.
func _find_door(building: Node2D) -> Vector2i:
	var origin := cell_of(building.global_position + DOOR_OFFSET)
	var best := NO_CELL
	var best_distance := -1
	for dy in range(-DOOR_SEARCH, DOOR_SEARCH + 1):
		for dx in range(-DOOR_SEARCH, DOOR_SEARCH + 1):
			var cell := origin + Vector2i(dx, dy)
			if not _astar.is_in_boundsv(cell) or _astar.is_point_solid(cell):
				continue
			var distance := absi(dx) + absi(dy)
			if best_distance < 0 or distance < best_distance:
				best_distance = distance
				best = cell
	return best
