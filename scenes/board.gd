extends Control
## Draws a level and lets the player play it by mouse/touch or keyboard.
## Tap a tram to preview its route, tap it again (or press Enter) to send it.
## Keys: arrows or Tab = choose tram, Enter = send, U = undo, R = restart.
## Point settings: the branch in use is drawn thick with an arrow; the other is thin.

const GameState := preload("res://core/game_state.gd")
const Loader := preload("res://core/level_loader.gd")
signal cleared(level_id: String, undos: int)
signal menu_requested
const TOP := 72.0
const BOTTOM := 88.0

var state: GameState
var level_id := ""
var selected = null   ## tram id or null
var status := ""
var undos := 0
var _label: Label


func _ready() -> void:
	_label = Label.new()
	_label.position = Vector2(16, 12)
	_label.add_theme_font_size_override("font_size", 20)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.size = Vector2(300, 56)
	add_child(_label)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_top = -BOTTOM + 12
	row.offset_bottom = -12
	row.offset_left = 16
	row.offset_right = -16
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	for spec in [["Send", send_selected], ["Undo", undo], ["Restart", restart], ["Menu", func(): menu_requested.emit()]]:
		var b := Button.new()
		b.text = spec[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 64)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(spec[1])
		row.add_child(b)
	resized.connect(func():
		_label.size = Vector2(maxf(100.0, size.x - 32.0), TOP - 16.0)
		queue_redraw())


func load_level(path: String) -> bool:
	var r := Loader.load_file(path)
	if not r.ok:
		status = r.error
		_refresh()
		return false
	state = r.state
	level_id = r.id
	selected = null
	status = "Pick a tram."
	undos = 0
	_refresh()
	return true


# --- actions -----------------------------------------------------------------

func select(id) -> void:
	if state == null or not state.trams.has(id):
		return
	selected = id
	var route := state.preview(id)
	status = "Route clear. Send it." if route.ok else "Blocked: %s." % route.reason
	_refresh()


func send_selected() -> bool:
	if state == null or selected == null:
		return false
	if not state.send(selected):
		status = "Blocked: %s." % state.preview(selected).reason
		_refresh()
		return false
	selected = null
	status = "Level cleared!" if state.is_cleared() else "Departed. Points flipped."
	if state.is_cleared():
		cleared.emit(level_id, undos)
	_refresh()
	return true


func undo() -> void:
	if state != null and state.undo():
		selected = null
		undos += 1
		status = "Undone."
		_refresh()


func restart() -> void:
	if state != null:
		state.restart()
		selected = null
		undos = 0
		status = "Restarted."
		_refresh()


func _cycle(step: int) -> void:
	if state == null or state.trams.is_empty():
		return
	var ids := state.trams.keys()
	ids.sort()
	var i := ids.find(selected)
	select(ids[(i + step + ids.size()) % ids.size()] if i >= 0 else ids[0])


# --- input -------------------------------------------------------------------

func tram_at(pos: Vector2):
	if state == null:
		return null
	var cell := cell_at(pos)
	for id in state.trams:
		if state.trams[id].cell == cell:
			return id
	return null


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var id = tram_at(event.position)
		if id == null:
			return
		if id == selected:
			send_selected()
		else:
			select(id)


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_LEFT, KEY_UP: _cycle(-1)
		KEY_RIGHT, KEY_DOWN, KEY_TAB: _cycle(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: send_selected()
		KEY_U: undo()
		KEY_R: restart()
		KEY_ESCAPE: menu_requested.emit()
		_: return
	if is_inside_tree():
		get_viewport().set_input_as_handled()


# --- layout and drawing --------------------------------------------------------

func cell_size() -> float:
	if state == null:
		return 1.0
	return maxf(8.0, minf((size.x - 32.0) / state.width, (size.y - TOP - BOTTOM) / state.height))


func _origin() -> Vector2:
	var s := cell_size()
	return Vector2((size.x - s * state.width) / 2.0, TOP + (size.y - TOP - BOTTOM - s * state.height) / 2.0)


func cell_at(pos: Vector2) -> Vector2i:
	var p := (pos - _origin()) / cell_size()
	return Vector2i(floori(p.x), floori(p.y))


func cell_center(cell: Vector2i) -> Vector2:
	return _origin() + (Vector2(cell) + Vector2(0.5, 0.5)) * cell_size()


func _refresh() -> void:
	if _label != null:
		_label.text = ("Level %s   " % level_id if level_id != "" else "") + status
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("1d2230"))
	if state == null:
		return
	var s := cell_size()
	for y in state.height:
		for x in state.width:
			draw_rect(Rect2(_origin() + Vector2(x, y) * s, Vector2(s, s)).grow(-1), Color("272d3f"))
	for cell: Vector2i in state.tiles:
		_draw_tile(cell, state.tiles[cell], s)
	if selected != null:
		_draw_preview(s)
	for id in state.trams:
		_draw_tram(id, state.trams[id], s)


func _draw_tile(cell: Vector2i, tile: Dictionary, s: float) -> void:
	var c := cell_center(cell)
	var rail := Color("9aa3b8")
	var dim := Color("5b6377")
	if tile.has("stem"):
		var set_dir: int = tile.ports[1 + int(tile.state)]
		for p in tile.ports:
			if p == tile.stem or p == set_dir:
				draw_line(c, c + Vector2(GameState.DIRS[p]) * s * 0.5, rail, s * 0.14)
			else:
				draw_line(c, c + Vector2(GameState.DIRS[p]) * s * 0.5, dim, s * 0.05)
		# arrow marking the branch in use, so the setting never relies on colour
		var d := Vector2(GameState.DIRS[set_dir])
		var tip := c + d * s * 0.3
		var side := Vector2(-d.y, d.x) * s * 0.1
		draw_colored_polygon(PackedVector2Array([tip, c + d * s * 0.12 + side, c + d * s * 0.12 - side]), Color("ffd166"))
	else:
		for p in tile.ports:
			draw_line(c, c + Vector2(GameState.DIRS[p]) * s * 0.5, rail, s * 0.14)
	if tile.get("exit", false):
		draw_rect(Rect2(c - Vector2(s, s) * 0.18, Vector2(s, s) * 0.36), Color("4cc38a"))
		draw_rect(Rect2(c - Vector2(s, s) * 0.18, Vector2(s, s) * 0.36), Color("1d2230"), false, 2.0)


func _draw_preview(s: float) -> void:
	var route := state.preview(selected)
	var pts := PackedVector2Array([cell_center(state.trams[selected].cell)])
	for cell: Vector2i in route.path:
		pts.append(cell_center(cell))
	if pts.size() > 1:
		draw_polyline(pts, Color("4cc38a") if route.ok else Color("e5604d"), s * 0.07)
	if not route.ok:
		var tip := pts[pts.size() - 1]
		var r := s * 0.12
		draw_line(tip - Vector2(r, r), tip + Vector2(r, r), Color("e5604d"), s * 0.07)
		draw_line(tip - Vector2(r, -r), tip + Vector2(r, -r), Color("e5604d"), s * 0.07)


func _draw_tram(id, tram: Dictionary, s: float) -> void:
	var c := cell_center(tram.cell)
	var half := Vector2(s, s) * 0.27
	draw_rect(Rect2(c - half, half * 2), Color("e8eaf0"))
	if id == selected:
		draw_rect(Rect2(c - half, half * 2).grow(s * 0.05), Color("ffd166"), false, maxf(3.0, s * 0.05))
	var d := Vector2(GameState.DIRS[tram.heading])
	var side := Vector2(-d.y, d.x) * s * 0.1
	var tip := c + d * s * 0.22
	draw_colored_polygon(PackedVector2Array([tip, c + d * s * 0.04 + side, c + d * s * 0.04 - side]), Color("e5604d"))
	var font := ThemeDB.fallback_font
	draw_string(font, c - d * s * 0.1 + Vector2(-s * 0.06, s * 0.07), str(id).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, int(s * 0.22), Color("1d2230"))
