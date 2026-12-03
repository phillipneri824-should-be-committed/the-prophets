extends SceneTree

## Headless smoke for the squashed Near East overworld (story 5.1):
## the map paints from its data, every required site is placed in the right relative position,
## sea / open desert / mountains block, spawns stand on open ground, the player stops at the coast,
## and the walking routes meet the R4 calibration (Joppa -> Nineveh bends north round the desert).
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_world_map.gd

const REQUIRED_SITES := [
	"gath_hepher", "joppa", "jerusalem", "nineveh",
	"tyre", "sidon", "damascus", "samaria", "bethel", "jericho", "hebron", "beersheba", "gaza",
	"memphis", "babylon",
]
const REQUIRED_LABELS := [
	"the Great Sea", "toward Tarshish", "Nile", "Sinai", "Negev", "Sea of Galilee", "Jordan",
	"Dead Sea", "Lebanon", "Hermon", "Judean hills", "Syrian Desert", "Arabian Desert",
	"Euphrates", "Tigris", "Zagros", "Persian Gulf",
]
const WALK_SPEED := 110.0
const PROPHETS := 3
## Atlas coords in prophets_terrain that must block: deep, dunes, coast and open sea.
const BLOCKING_GROUND := [
	Vector2i(1, 0), Vector2i(3, 0),
	Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2),
	Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3),
	Vector2i(3, 1), Vector2i(4, 1), Vector2i(3, 2), Vector2i(4, 2),
]
const BLOCKING_RELIEF := [Vector2i(5, 0), Vector2i(6, 0)]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		return _fail("SaveGame autoload missing")
	_clear_autosave(save)

	if not _check_data():
		return
	if not _check_relative_positions():
		return
	if not _check_blocking_tiles():
		return
	if not await _check_scene():
		return
	if not _check_routes():
		return

	_clear_autosave(save)
	print("smoke_verify_world_map: OK (painted, sites placed, terrain blocks, routes calibrated)")
	quit(0)


func _check_data() -> bool:
	var size := WorldMap.size_cells()
	if size.x < 100 or size.y < 100:
		return _fail("map too small: %s" % size)
	for id in REQUIRED_SITES:
		var s := WorldMap.site(id)
		if s.is_empty():
			return _fail("missing site %s" % id)
		if str(s.get("label", "")).is_empty():
			return _fail("site %s has no label" % id)
		if not WorldMap.is_clear(Vector2i(int(s.tile[0]), int(s.tile[1]))):
			return _fail("site %s marker sits on blocked ground" % id)
		var spawn := WorldMap.return_spawn(id)
		if not WorldMap.is_standable(spawn):
			return _fail("site %s return spawn is not standable (%s)" % [id, spawn])
		# The player's 14 x 22 body at the return spawn must not touch the 32 x 32 portal.
		var body := Rect2(spawn - Vector2(7, 22), Vector2(14, 22))
		var portal := Rect2(WorldMap.site_position(id) - Vector2(16, 16), Vector2(32, 32))
		if body.grow(2.0).intersects(portal):
			return _fail("site %s return spawn overlaps its portal" % id)
	var texts := []
	for entry in WorldMap.data().get("labels", []):
		texts.append(str((entry as Dictionary).text))
	for want in REQUIRED_LABELS:
		var found := false
		for t in texts:
			if want in str(t):
				found = true
		if not found:
			return _fail("missing region label %s" % want)
	return true


func _check_relative_positions() -> bool:
	var p := {}
	for id in REQUIRED_SITES:
		p[id] = WorldMap.site_position(id)
	# [a, relation, b]: a is <relation> of b.
	var rules := [
		["joppa", "west", "jerusalem"],
		["gaza", "south", "joppa"],
		["gaza", "west", "hebron"],
		["beersheba", "south", "hebron"],
		["hebron", "south", "jerusalem"],
		["bethel", "north", "jerusalem"],
		["samaria", "north", "bethel"],
		["gath_hepher", "north", "samaria"],
		["jericho", "east", "jerusalem"],
		["tyre", "north", "gath_hepher"],
		["sidon", "north", "tyre"],
		["damascus", "east", "sidon"],
		["damascus", "east", "gath_hepher"],
		["memphis", "west", "gaza"],
		["memphis", "south", "beersheba"],
		["nineveh", "east", "damascus"],
		["nineveh", "north", "damascus"],
		["babylon", "south", "nineveh"],
		["babylon", "east", "damascus"],
	]
	for r in rules:
		var a: Vector2 = p[r[0]]
		var b: Vector2 = p[r[2]]
		var ok := false
		match str(r[1]):
			"west": ok = a.x < b.x
			"east": ok = a.x > b.x
			"north": ok = a.y < b.y
			"south": ok = a.y > b.y
		if not ok:
			return _fail("%s should be %s of %s (%s vs %s)" % [r[0], r[1], r[2], a, b])
	# Tarshish is a sea edge: the map's west edge at Joppa's latitude is sea.
	var row := int(WorldMap.site(&"joppa").tile[1])
	if not WorldMap.is_blocked(Vector2i(0, row)):
		return _fail("west edge at Joppa's latitude should be sea (toward Tarshish)")
	return true


## Every cell drawn as sea, coast, dunes or mountains is flagged blocking; roads never are.
func _check_blocking_tiles() -> bool:
	var ground := WorldMap.ground_image()
	var relief := WorldMap.relief_image()
	var size := WorldMap.size_cells()
	var counts := {"sea": 0, "dunes": 0, "mountain": 0, "road": 0}
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			var g := ground.get_pixel(x, y)
			var r := relief.get_pixel(x, y)
			var g_src := (g.r8 & 0x7F) - 1
			var g_at := Vector2i(g.g8, g.b8)
			var must_block := false
			if g_src == PROPHETS and g_at in BLOCKING_GROUND:
				must_block = true
				counts["dunes" if g_at == Vector2i(3, 0) else "sea"] += 1
			if r.r8 - 1 == PROPHETS and Vector2i(r.g8, r.b8) in BLOCKING_RELIEF:
				must_block = true
				counts["mountain"] += 1
			if must_block and not WorldMap.is_blocked(cell):
				return _fail("cell %s is drawn as blocking terrain but walkable" % cell)
			if g_src == 0 and g_at == Vector2i(1, 2):
				counts["road"] += 1
				if WorldMap.is_blocked(cell):
					return _fail("road cell %s is blocked" % cell)
	for k in counts:
		if counts[k] < 50:
			return _fail("too little %s on the map (%d cells)" % [k, counts[k]])
	return true


func _check_scene() -> bool:
	if change_scene_to_file("res://scenes/overworld.tscn") != OK:
		return _fail("cannot load overworld")
	await process_frame
	await process_frame
	await physics_frame
	var ow := current_scene
	var map := ow.get_node_or_null("World/Map")
	if map == null:
		return _fail("overworld missing World/Map")
	var size := WorldMap.size_cells()
	if int(map.call("painted_cells")) < size.x * size.y:
		return _fail("ground not fully painted (%d cells)" % int(map.call("painted_cells")))
	var rects := int(map.call("blocker_rect_count"))
	if rects < 5 or rects > 8000:
		return _fail("unexpected blocker rect count %d" % rects)
	for id in REQUIRED_SITES:
		var node := ow.get_node_or_null("World/Map/Sites/%s" % str(id).to_pascal_case())
		if node == null or node.get_node_or_null("Label") == null:
			return _fail("site %s has no marker or label in the scene" % id)
	for pair in [["Joppa", "joppa"], ["Jerusalem", "jerusalem"]]:
		var portal := ow.get_node_or_null("World/%sEnter" % pair[0]) as Node2D
		var marker := ow.get_node_or_null("World/Gates/%sMarker" % pair[0]) as Node2D
		var want := WorldMap.site_position(pair[1])
		if portal == null or marker == null:
			return _fail("missing %s gate nodes" % pair[0])
		if portal.global_position != want or marker.global_position != want:
			return _fail("%s gate not on its site" % pair[0])

	var player := ow.get_node_or_null("Player") as CharacterBody2D
	if player == null or player.global_position.distance_to(WorldMap.return_spawn("joppa")) > 1.0:
		return _fail("overworld should start at Joppa's spawn")
	# Walk west from Joppa for three seconds: the coast must stop the player on dry land.
	Input.action_press("move_left")
	for _i in 180:
		await physics_frame
	Input.action_release("move_left")
	if not WorldMap.is_standable(player.global_position):
		return _fail("player walked into the sea (%s)" % player.global_position)
	if player.global_position.x < WorldMap.site_position("joppa").x - WorldMap.TILE * 6:
		return _fail("player walked too far west of Joppa (%s)" % player.global_position)
	return true


## Walking time over open ground with the player's 2 x 2 clearance (8 directions, Dijkstra).
func _check_routes() -> bool:
	var size := WorldMap.size_cells()
	var clear := PackedByteArray()
	clear.resize(size.x * size.y)
	for y in size.y:
		for x in size.x:
			clear[y * size.x + x] = 1 if WorldMap.is_clear(Vector2i(x, y)) else 0

	var jj := _route(clear, size, "joppa", "jerusalem")
	var jn := _route(clear, size, "joppa", "nineveh")
	if jj.is_empty() or jn.is_empty():
		return _fail("no walkable route from Joppa (to Jerusalem: %s, to Nineveh: %s)" % [
			not jj.is_empty(), not jn.is_empty()])
	var jj_s := float(jj.cost) * WorldMap.TILE / WALK_SPEED
	var jn_s := float(jn.cost) * WorldMap.TILE / WALK_SPEED
	print("smoke_verify_world_map: Joppa->Jerusalem %.1f s, Joppa->Nineveh %.1f s" % [jj_s, jn_s])
	if jj_s > 30.0:
		return _fail("Joppa -> Jerusalem should be well under a minute (%.1f s)" % jj_s)
	if jn_s > 180.0:
		return _fail("Joppa -> Nineveh should be a few minutes at most (%.1f s)" % jn_s)
	# The desert blocks the straight line: the route reaches north of Damascus.
	var damascus_y := WorldMap.site_position("damascus").y / WorldMap.TILE
	if float(jn.min_y) >= damascus_y:
		return _fail("Joppa -> Nineveh should bend north round the desert")
	return true


func _route(clear: PackedByteArray, size: Vector2i, from_id: String, to_id: String) -> Dictionary:
	var a: Array = WorldMap.site(from_id).tile
	var b: Array = WorldMap.site(to_id).tile
	var start := int(a[1]) * size.x + int(a[0])
	var goal := int(b[1]) * size.x + int(b[0])
	var dist := PackedFloat64Array()
	dist.resize(size.x * size.y)
	dist.fill(INF)
	var parent := PackedInt32Array()
	parent.resize(size.x * size.y)
	parent.fill(-1)
	dist[start] = 0.0
	var heap := _Heap.new()
	heap.push(0.0, start)
	var steps := [Vector3i(1, 0, 10), Vector3i(-1, 0, 10), Vector3i(0, 1, 10), Vector3i(0, -1, 10),
		Vector3i(1, 1, 14), Vector3i(1, -1, 14), Vector3i(-1, 1, 14), Vector3i(-1, -1, 14)]
	while not heap.empty():
		var top := heap.pop()
		var d: float = top[0]
		var i: int = top[1]
		if i == goal:
			break
		if d > dist[i]:
			continue
		var x := i % size.x
		var y := i / size.x
		for s: Vector3i in steps:
			var nx: int = x + s.x
			var ny: int = y + s.y
			if nx < 0 or ny < 0 or nx >= size.x or ny >= size.y:
				continue
			var ni := ny * size.x + nx
			if clear[ni] == 0:
				continue
			if s.x != 0 and s.y != 0 and (clear[y * size.x + nx] == 0 or clear[ny * size.x + x] == 0):
				continue
			var nd: float = d + s.z / 10.0
			if nd < dist[ni]:
				dist[ni] = nd
				parent[ni] = i
				heap.push(nd, ni)
	if dist[goal] == INF:
		return {}
	var min_y := size.y
	var j := goal
	while j != -1:
		min_y = mini(min_y, j / size.x)
		j = parent[j]
	return {"cost": dist[goal], "min_y": min_y}


class _Heap:
	var _keys: Array[float] = []
	var _vals: Array[int] = []

	func empty() -> bool:
		return _keys.is_empty()

	func push(k: float, v: int) -> void:
		_keys.append(k)
		_vals.append(v)
		var i := _keys.size() - 1
		while i > 0:
			var p := (i - 1) / 2
			if _keys[p] <= _keys[i]:
				break
			_swap(i, p)
			i = p

	func pop() -> Array:
		var out := [_keys[0], _vals[0]]
		var last := _keys.size() - 1
		_swap(0, last)
		_keys.pop_back()
		_vals.pop_back()
		var i := 0
		var n := _keys.size()
		while true:
			var l := 2 * i + 1
			var r := l + 1
			var m := i
			if l < n and _keys[l] < _keys[m]:
				m = l
			if r < n and _keys[r] < _keys[m]:
				m = r
			if m == i:
				break
			_swap(i, m)
			i = m
		return out

	func _swap(a: int, b: int) -> void:
		var tk := _keys[a]
		_keys[a] = _keys[b]
		_keys[b] = tk
		var tv := _vals[a]
		_vals[a] = _vals[b]
		_vals[b] = tv


func _clear_autosave(save: Node) -> void:
	var path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fail(msg: String) -> bool:
	push_error("smoke_verify_world_map: " + msg)
	quit(1)
	return false
