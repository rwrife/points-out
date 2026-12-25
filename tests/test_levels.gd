extends "res://tests/test_case.gd"

const Loader := preload("res://core/level_loader.gd")
const Solver := preload("res://core/solver.gd")
const GameState := preload("res://core/game_state.gd")


## Fails CI if any shipped level is malformed or unsolvable.
func test_all_levels_load_and_are_solvable() -> void:
	var files := DirAccess.get_files_at("res://levels")
	var count := 0
	for f in files:
		if not f.ends_with(".json"):
			continue
		count += 1
		var r := Loader.load_file("res://levels/" + f)
		if not r.ok:
			check(false, r.error)
			continue
		check(Solver.solve(r.state).solvable, "level %s is unsolvable" % f)
	check(count > 0, "no levels found")


func test_sample_level_needs_order() -> void:
	var r := Loader.load_file("res://levels/001.json")
	check(r.ok, "sample loads")
	var s := Solver.solve(r.state)
	check(s.solvable and s.moves == ["b", "a"], "solution is b then a, got %s" % str(s.moves))


func test_unsolvable_detected() -> void:
	var g := GameState.new()
	# Two trams facing each other on one track: neither can leave.
	g.setup(2, 1, {Vector2i(0, 0): {"ports": [3, 1]}, Vector2i(1, 0): {"ports": [3, 1]}},
		{"a": {"cell": Vector2i(0, 0), "heading": 1}, "b": {"cell": Vector2i(1, 0), "heading": 3}})
	check(not Solver.solve(g).solvable, "should be unsolvable")


func test_malformed_levels_rejected() -> void:
	var bad := {
		"not json": "{",
		"wrong version": '{"version":2}',
		"no trams": '{"version":1,"id":"x","width":1,"height":1,"tiles":[],"trams":[]}',
		"tile off board": '{"version":1,"id":"x","width":1,"height":1,"tiles":[{"x":3,"y":0,"ports":[0,2]}],"trams":[]}',
		"bad port": '{"version":1,"id":"x","width":1,"height":1,"tiles":[{"x":0,"y":0,"ports":[0,9]}],"trams":[]}',
		"tram off track": '{"version":1,"id":"x","width":2,"height":1,"tiles":[{"x":0,"y":0,"ports":[1,3]}],"trams":[{"id":"a","x":1,"y":0,"heading":1}]}',
	}
	for name in bad:
		var r := Loader.parse(bad[name])
		check(not r.ok and r.error != "", "%s should be rejected with a message" % name)


func test_thirty_levels_in_order() -> void:
	for i in range(1, 31):
		check(FileAccess.file_exists("res://levels/%03d.json" % i), "level %03d is missing" % i)
		var r := Loader.load_file("res://levels/%03d.json" % i)
		check(r.ok and r.id == "%03d" % i, "level %03d id matches file name" % i)


func test_teaching_levels_need_the_right_order() -> void:
	var expected := {"001": ["b", "a"], "002": ["a", "b"], "003": ["c", "b", "a"]}
	for id in expected:
		var s := Solver.solve(Loader.load_file("res://levels/%s.json" % id).state)
		check(s.solvable and s.moves == expected[id], "level %s solution %s" % [id, str(s.moves)])
