extends RefCounted
## Loads versioned JSON levels into a GameState. See levels/001.json for the format.
## Directions: 0 north, 1 east, 2 south, 3 west. A point has ports [stem, branch0, branch1].

const GameState := preload("res://core/game_state.gd")
const VERSION := 1


## Returns {"ok": true, "id": String, "state": GameState} or {"ok": false, "error": String}.
static func parse(text: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK:
		return _fail("invalid JSON at line %d: %s" % [json.get_error_line(), json.get_error_message()])
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY:
		return _fail("level must be a JSON object")
	if not _is_int(data.get("version")) or int(data.version) != VERSION:
		return _fail("unsupported version %s (expected %d)" % [str(data.get("version")), VERSION])
	for key in ["id"]:
		if typeof(data.get(key)) != TYPE_STRING or data[key] == "":
			return _fail("'%s' must be a non-empty string" % key)
	for key in ["width", "height"]:
		if not _is_int(data.get(key)) or int(data[key]) < 1 or int(data[key]) > 32:
			return _fail("'%s' must be an integer from 1 to 32" % key)
	var w := int(data.width)
	var h := int(data.height)
	if typeof(data.get("tiles")) != TYPE_ARRAY or typeof(data.get("trams")) != TYPE_ARRAY:
		return _fail("'tiles' and 'trams' must be arrays")

	var tiles := {}
	for t in data.tiles:
		if typeof(t) != TYPE_DICTIONARY or not _is_int(t.get("x")) or not _is_int(t.get("y")):
			return _fail("each tile needs integer x and y")
		var cell := Vector2i(int(t.x), int(t.y))
		var where := "tile (%d,%d)" % [cell.x, cell.y]
		if cell.x < 0 or cell.y < 0 or cell.x >= w or cell.y >= h:
			return _fail("%s is outside the board" % where)
		if tiles.has(cell):
			return _fail("%s is defined twice" % where)
		if typeof(t.get("ports")) != TYPE_ARRAY:
			return _fail("%s needs a ports array" % where)
		var ports: Array = []
		for p in t.ports:
			if not _is_int(p) or int(p) < 0 or int(p) > 3 or ports.has(int(p)):
				return _fail("%s has an invalid or repeated port" % where)
			ports.append(int(p))
		var tile := {"ports": ports}
		if t.get("exit", false) == true:
			if ports.size() != 1:
				return _fail("%s: an exit needs exactly 1 port" % where)
			tile.exit = true
		elif t.has("stem"):
			if ports.size() != 3 or not _is_int(t.stem) or int(t.stem) != ports[0]:
				return _fail("%s: a point needs 3 ports and stem equal to the first" % where)
			if not _is_int(t.get("state")) or int(t.state) < 0 or int(t.state) > 1:
				return _fail("%s: point state must be 0 or 1" % where)
			tile.stem = int(t.stem)
			tile.state = int(t.state)
		elif ports.size() != 2:
			return _fail("%s: track needs exactly 2 ports" % where)
		tiles[cell] = tile

	var trams := {}
	for m in data.trams:
		if typeof(m) != TYPE_DICTIONARY or typeof(m.get("id")) != TYPE_STRING or m.id == "":
			return _fail("each tram needs a string id")
		if trams.has(m.id):
			return _fail("tram '%s' is defined twice" % m.id)
		if not _is_int(m.get("x")) or not _is_int(m.get("y")) or not _is_int(m.get("heading")):
			return _fail("tram '%s' needs integer x, y and heading" % m.id)
		var c := Vector2i(int(m.x), int(m.y))
		if not tiles.has(c):
			return _fail("tram '%s' is not on a tile" % m.id)
		if int(m.heading) < 0 or int(m.heading) > 3:
			return _fail("tram '%s' has an invalid heading" % m.id)
		for other in trams.values():
			if other.cell == c:
				return _fail("tram '%s' shares a cell with another tram" % m.id)
		trams[m.id] = {"cell": c, "heading": int(m.heading)}
	if trams.is_empty():
		return _fail("level has no trams")

	var state := GameState.new()
	state.setup(w, h, tiles, trams)
	return {"ok": true, "id": data.id, "state": state}


static func load_file(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _fail("cannot open %s" % path)
	var result := parse(file.get_as_text())
	if not result.ok:
		result.error = "%s: %s" % [path, result.error]
	return result


static func _fail(message: String) -> Dictionary:
	return {"ok": false, "error": message}


static func _is_int(v) -> bool:
	return (typeof(v) == TYPE_INT) or (typeof(v) == TYPE_FLOAT and v == floor(v))
