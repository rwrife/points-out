extends SceneTree
## Level generator used to author levels/002..030. Not part of the game.
##   godot --headless --path . -s tools/gen_levels.gd
## Builds boards from horizontal rows joined by diverter points (stem W, branches E and S) and
## merge points below them, places trams heading east or west, and keeps boards that the solver
## proves solvable but where order matters. Levels 002-003 are hand-written and not generated.

const GameState := preload("res://core/game_state.gd")
const Solver := preload("res://core/solver.gd")
const Loader := preload("res://core/level_loader.gd")


func _build(rng: RandomNumberGenerator, rows: int, w: int, ntrams: int) -> Dictionary:
	var tiles := {}
	var plain: Array[Vector2i] = []
	for r in rows:
		for x in w:
			tiles[Vector2i(x, r)] = {"ports": [3, 1]}
	for r in rows - 1:
		var cx := rng.randi_range(1, w - 2)
		if rng.randf() < 0.85:
			tiles[Vector2i(cx, r)] = {"ports": [3, 1, 2], "stem": 3, "state": rng.randi_range(0, 1)}
			tiles[Vector2i(cx, r + 1)] = {"ports": [1, 3, 0], "stem": 1, "state": rng.randi_range(0, 1)}
	for cell: Vector2i in tiles:
		if not tiles[cell].has("stem"):
			plain.append(cell)
	if plain.size() < ntrams:
		return {}
	var trams := {}
	var names := "abcdefgh"
	for i in ntrams:
		var j := rng.randi_range(0, plain.size() - 1)
		trams[names[i]] = {"cell": plain[j], "heading": 1 if rng.randf() < 0.5 else 3}
		plain.remove_at(j)
	return {"tiles": tiles, "trams": trams}


func _win_rate(g: GameState, rng: RandomNumberGenerator) -> float:
	var wins := 0
	for _i in 40:
		g.restart()
		while true:
			var ok: Array = []
			for id in g.trams:
				if g.preview(id).ok:
					ok.append(id)
			if ok.is_empty():
				break
			g.send(ok[rng.randi_range(0, ok.size() - 1)])
		if g.is_cleared():
			wins += 1
	g.restart()
	return wins / 40.0


func _unused_greedy(g: GameState) -> bool:
	g.restart()
	var ok := true
	while not g.is_cleared() and ok:
		ok = false
		var ids := g.trams.keys()
		ids.sort()
		for id in ids:
			if g.send(id):
				ok = true
				break
	var cleared := g.is_cleared()
	g.restart()
	return cleared


func _blocked_count(g: GameState) -> int:
	var n := 0
	for id in g.trams:
		if not g.preview(id).ok:
			n += 1
	return n


func _to_json(id: String, w: int, h: int, tiles: Dictionary, trams: Dictionary) -> String:
	var t: Array = []
	var cells := tiles.keys()
	cells.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	for c: Vector2i in cells:
		var e := {"x": c.x, "y": c.y, "ports": tiles[c].ports}
		if tiles[c].has("stem"):
			e.stem = tiles[c].stem
			e.state = tiles[c].state
		t.append(e)
	var m: Array = []
	for k in trams:
		m.append({"id": k, "x": trams[k].cell.x, "y": trams[k].cell.y, "heading": trams[k].heading})
	return JSON.stringify({"version": 1, "id": id, "width": w, "height": h, "tiles": t, "trams": m}, "  ")


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261224
	var cands: Array = []
	var seen := {}
	for attempt in 120000:
		var rows := rng.randi_range(2, 3)
		var w := rng.randi_range(4, 6)
		var n := rng.randi_range(2, 8)
		var b := _build(rng, rows, w, n)
		if b.is_empty():
			continue
		var g := GameState.new()
		g.setup(w, rows, b.tiles, b.trams)
		if _blocked_count(g) == 0:
			continue
		var s := Solver.solve(g)
		if not s.solvable:
			continue
		var text := _to_json("x", w, rows, b.tiles, b.trams)
		if seen.has(text):
			continue
		seen[text] = true
		cands.append({"n": n, "rate": _win_rate(g, rng), "w": w, "h": rows,
			"tiles": b.tiles, "trams": b.trams})
	print("candidates: ", cands.size())
	# Early levels: forgiving (random play usually wins). Later levels: random play usually fails,
	# ordered by tram count, then by how rarely random play wins.
	var easy := cands.filter(func(c): return c.rate >= 0.5 and c.rate < 1.0 and c.n >= 2 and c.n <= 5)
	var hard := cands.filter(func(c): return c.rate <= 0.6 and c.n >= 4)
	easy.sort_custom(func(a, b): return a.n < b.n or (a.n == b.n and a.rate > b.rate))
	hard.sort_custom(func(a, b): return a.n < b.n or (a.n == b.n and a.rate > b.rate))
	print("easy: ", easy.size(), " hard: ", hard.size())
	var picked: Array = []
	for i in 5:
		picked.append(easy[int(float(i) * (easy.size() - 1) / 4.0)])
	for i in 22:
		picked.append(hard[int(float(i) * (hard.size() - 1) / 21.0)])
	DirAccess.make_dir_recursive_absolute("res://levels")
	for i in picked.size():
		var id := "%03d" % (i + 4)
		var c = picked[i]
		var f := FileAccess.open("res://levels/%s.json" % id, FileAccess.WRITE)
		f.store_string(_to_json(id, c.w, c.h, c.tiles, c.trams) + "\n")
		print(id, " trams=", c.n, " size=", c.w, "x", c.h, " winrate=", c.rate)
	quit(0)
