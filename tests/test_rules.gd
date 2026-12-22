extends "res://tests/test_case.gd"

const GameState := preload("res://core/game_state.gd")
const N := 0
const E := 1
const S := 2
const W := 3


func _straight_h() -> Dictionary:
	return {"ports": [W, E]}


## Row of 4 cells. Tram "a" at x=0 heads east over a point at x=1 (stem W, branches E and S).
## Branch E continues to the edge; branch S leads to an exit tile below.
func _point_board(state: int) -> GameState:
	var g := GameState.new()
	g.setup(4, 2, {
		Vector2i(0, 0): _straight_h(),
		Vector2i(1, 0): {"ports": [W, E, S], "stem": W, "state": state},
		Vector2i(2, 0): _straight_h(),
		Vector2i(3, 0): _straight_h(),
		Vector2i(1, 1): {"ports": [N], "exit": true},
	}, {"a": {"cell": Vector2i(0, 0), "heading": E}})
	return g


func test_send_leaves_and_flips_point() -> void:
	var g := _point_board(0)
	check(g.send("a"), "route should be valid")
	check(g.is_cleared(), "tram should have left")
	check(g.tiles[Vector2i(1, 0)].state == 1, "point should flip")


func test_state_selects_branch() -> void:
	var p0 := _point_board(0).preview("a")
	check(p0.path.back() == Vector2i(3, 0), "state 0 goes east")
	var p1 := _point_board(1).preview("a")
	check(p1.path.back() == Vector2i(1, 1), "state 1 goes south to exit")


func test_blocked_route_refused_without_change() -> void:
	var g := GameState.new()
	g.setup(3, 1, {
		Vector2i(0, 0): _straight_h(), Vector2i(1, 0): _straight_h(), Vector2i(2, 0): _straight_h(),
	}, {"a": {"cell": Vector2i(0, 0), "heading": E}, "b": {"cell": Vector2i(1, 0), "heading": E}})
	check(not g.send("a"), "a is blocked by b")
	check(g.trams.size() == 2, "no tram removed")
	check(not g.can_undo(), "nothing to undo")
	check(g.send("b"), "b is free")
	check(g.send("a"), "a is free after b left")


func test_missing_track_and_mismatch_refused() -> void:
	var g := GameState.new()
	g.setup(3, 1, {Vector2i(0, 0): _straight_h(), Vector2i(2, 0): {"ports": [N, S]}},
		{"a": {"cell": Vector2i(0, 0), "heading": E}})
	check(g.preview("a").reason == "no track", "gap in track")
	g.tiles[Vector2i(1, 0)] = {"ports": [N, S]}
	check(g.preview("a").reason == "track does not connect", "port mismatch")


func test_loop_refused() -> void:
	var g := GameState.new()
	# 2x2 ring of curves; the tram circles forever.
	g.setup(2, 2, {
		Vector2i(0, 0): {"ports": [E, S]}, Vector2i(1, 0): {"ports": [W, S]},
		Vector2i(1, 1): {"ports": [N, W]}, Vector2i(0, 1): {"ports": [N, E]},
	}, {"a": {"cell": Vector2i(0, 0), "heading": E}})
	check(g.preview("a").reason == "route loops", "loop detected")


func test_undo_restores_trams_and_points() -> void:
	var g := _point_board(0)
	g.send("a")
	check(g.undo(), "undo succeeds")
	check(g.trams.has("a") and g.trams.a.cell == Vector2i(0, 0), "tram restored")
	check(g.tiles[Vector2i(1, 0)].state == 0, "point restored")
	check(not g.undo(), "nothing more to undo")


func test_restart_resets_everything() -> void:
	var g := _point_board(0)
	g.send("a")
	g.restart()
	check(g.trams.has("a") and g.tiles[Vector2i(1, 0)].state == 0 and not g.can_undo(), "reset")


func test_flip_changes_later_route() -> void:
	# b sits ahead of a. When b crosses the point it flips, so a is rerouted south.
	var g := GameState.new()
	g.setup(5, 2, {
		Vector2i(0, 0): _straight_h(), Vector2i(1, 0): _straight_h(),
		Vector2i(2, 0): {"ports": [W, E, S], "stem": W, "state": 0},
		Vector2i(3, 0): _straight_h(), Vector2i(4, 0): _straight_h(),
		Vector2i(2, 1): {"ports": [N], "exit": true},
	}, {"a": {"cell": Vector2i(0, 0), "heading": E}, "b": {"cell": Vector2i(1, 0), "heading": E}})
	check(g.preview("a").reason == "blocked by another tram", "b sits on a's path")
	check(g.send("b"), "b leaves east")
	check(g.tiles[Vector2i(2, 0)].state == 1, "point flipped by b")
	var route := g.preview("a")
	check(route.ok and route.path.back() == Vector2i(2, 1), "a now routes south")
