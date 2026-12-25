extends "res://tests/test_case.gd"

const Board := preload("res://scenes/board.gd")


func _board() -> Control:
	var b: Control = Board.new()
	b.size = Vector2(800, 600)
	b.load_level("res://levels/001.json")
	return b


func test_blocked_tram_cannot_be_sent() -> void:
	var b := _board()
	b.select("a")
	check(not b.send_selected(), "a is blocked by b")
	check(b.state.trams.size() == 2, "nothing changed")
	b.free()


func test_send_undo_restart() -> void:
	var b := _board()
	b.select("b")
	check(b.send_selected(), "b can leave")
	check(b.state.trams.size() == 1, "b gone")
	b.undo()
	check(b.state.trams.size() == 2, "undo restores")
	b.select("b")
	b.send_selected()
	b.select("a")
	check(b.send_selected() and b.state.is_cleared(), "a leaves after b; level cleared")
	b.restart()
	check(b.state.trams.size() == 2, "restart restores")
	b.free()


func test_click_hits_tram_cell() -> void:
	var b := _board()
	var pos: Vector2 = b.cell_center(Vector2i(1, 0))
	check(b.tram_at(pos) == "b", "click on b's cell finds b")
	check(b.tram_at(Vector2(2, 2)) == null, "empty area finds nothing")
	b.free()


func test_keyboard_cycle_selects_trams() -> void:
	var b := _board()
	b._cycle(1)
	check(b.selected == "a", "first cycle picks a")
	b._cycle(1)
	check(b.selected == "b", "second cycle picks b")
	b.free()


func test_clearing_emits_signal_with_undo_count() -> void:
	var b := _board()
	var got := []
	b.cleared.connect(func(id, u): got.append([id, u]))
	b.select("b")
	b.send_selected()
	b.undo()
	b.select("b")
	b.send_selected()
	b.select("a")
	b.send_selected()
	check(got == [["001", 1]], "cleared once with 1 undo, got %s" % str(got))
	b.free()
