extends RefCounted
## Exhaustive search over (trams remaining, point states) using GameState send/undo.
## Every solution takes one move per tram, so the first one found is as short as any.

const GameState := preload("res://core/game_state.gd")


## Returns {"solvable": bool, "moves": Array (tram ids in send order), "states": int}.
static func solve(state: GameState) -> Dictionary:
	state.restart()
	var visited := {}
	var moves: Array = []
	var found := _search(state, visited, moves)
	state.restart()
	return {"solvable": found, "moves": moves if found else [], "states": visited.size()}


static func _key(state: GameState) -> String:
	var ids := state.trams.keys()
	ids.sort()
	var points: Array = []
	for cell: Vector2i in state.tiles:
		if state.tiles[cell].has("stem"):
			points.append("%d,%d=%d" % [cell.x, cell.y, state.tiles[cell].state])
	points.sort()
	return ",".join(ids) + "|" + ";".join(points)


static func _search(state: GameState, visited: Dictionary, moves: Array) -> bool:
	if state.is_cleared():
		return true
	var key := _key(state)
	if visited.has(key):
		return false
	visited[key] = true
	var ids := state.trams.keys()
	ids.sort()
	for id in ids:
		if state.send(id):
			moves.append(id)
			if _search(state, visited, moves):
				return true
			moves.pop_back()
			state.undo()
	return false
