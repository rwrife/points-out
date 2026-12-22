extends RefCounted
## Pure rules for Points Out. No scene or node dependencies.
##
## Directions: 0 = north (up), 1 = east, 2 = south, 3 = west.
## A tile is a Dictionary:
##   {"ports": [dir, ...]}                      straight or curve (exactly 2 ports)
##   {"ports": [stem, b0, b1], "stem": stem,
##    "state": 0 or 1}                          point; "state" picks branch b0 or b1
##   {"exit": true, "ports": [dir, ...]}        a tram entering it leaves the depot
## Leaving the grid edge along a route also counts as leaving.
## A tram is {"cell": Vector2i, "heading": dir}; it sits on a tile and moves toward `heading`.
##
## A route is valid when it reaches an exit or the grid edge without meeting another tram,
## missing track, a tile port mismatch, or looping. Sending a tram removes it and flips
## each distinct point on its route once.

const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var width := 0
var height := 0
var tiles: Dictionary = {}   ## Vector2i -> tile (current point states live in `tile.state`)
var trams: Dictionary = {}   ## id -> {"cell": Vector2i, "heading": int}

var _initial_tiles: Dictionary = {}
var _initial_trams: Dictionary = {}
var _history: Array[Dictionary] = []


func setup(w: int, h: int, tile_map: Dictionary, tram_map: Dictionary) -> void:
	width = w
	height = h
	_initial_tiles = tile_map.duplicate(true)
	_initial_trams = tram_map.duplicate(true)
	restart()


func restart() -> void:
	tiles = _initial_tiles.duplicate(true)
	trams = _initial_trams.duplicate(true)
	_history.clear()


func is_cleared() -> bool:
	return trams.is_empty()


func can_undo() -> bool:
	return not _history.is_empty()


## Returns {"ok": bool, "reason": String, "path": Array[Vector2i], "points": Array[Vector2i]}.
## `path` lists the cells entered after the tram's own cell; `points` the distinct points crossed.
func preview(tram_id) -> Dictionary:
	var result := {"ok": false, "reason": "", "path": [] as Array[Vector2i], "points": [] as Array[Vector2i]}
	if not trams.has(tram_id):
		result.reason = "no such tram"
		return result
	var tram: Dictionary = trams[tram_id]
	var cell: Vector2i = tram.cell
	var dir: int = tram.heading
	var seen := {}
	while true:
		var key := Vector3i(cell.x, cell.y, dir)
		if seen.has(key):
			result.reason = "route loops"
			return result
		seen[key] = true
		var next := cell + DIRS[dir]
		if next.x < 0 or next.y < 0 or next.x >= width or next.y >= height:
			result.ok = true
			return result
		if not tiles.has(next):
			result.reason = "no track"
			return result
		for other_id in trams:
			if other_id != tram_id and trams[other_id].cell == next:
				result.reason = "blocked by another tram"
				return result
		var tile: Dictionary = tiles[next]
		var entry := (dir + 2) % 4
		var ports: Array = tile.ports
		if not ports.has(entry):
			result.reason = "track does not connect"
			return result
		result.path.append(next)
		if tile.get("exit", false):
			result.ok = true
			return result
		if tile.has("stem"):
			if not result.points.has(next):
				result.points.append(next)
			if entry == tile.stem:
				dir = ports[1 + int(tile.state)]
			else:
				dir = tile.stem
		else:
			dir = ports[1] if ports[0] == entry else ports[0]
		cell = next
	return result


## Sends a tram if its route is valid. Returns false and changes nothing otherwise.
func send(tram_id) -> bool:
	var route := preview(tram_id)
	if not route.ok:
		return false
	_history.append({"trams": trams.duplicate(true), "points": route.points.duplicate()})
	trams.erase(tram_id)
	for cell: Vector2i in route.points:
		tiles[cell].state = 1 - int(tiles[cell].state)
	return true


func undo() -> bool:
	if _history.is_empty():
		return false
	var entry: Dictionary = _history.pop_back()
	trams = entry.trams
	for cell: Vector2i in entry.points:
		tiles[cell].state = 1 - int(tiles[cell].state)
	return true
