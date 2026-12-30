extends "res://tests/test_case.gd"

const Board := preload("res://scenes/board.gd")
const SIZES := [Vector2(360, 740), Vector2(740, 360), Vector2(1280, 720)]


## Every level's grid must fit between the status line and the button row at phone and desktop sizes,
## with cells big enough to tap.
func test_every_level_fits_and_is_tappable() -> void:
	for sz in SIZES:
		var b: Control = Board.new()
		b.size = sz
		for i in range(1, 31):
			b.load_level("res://levels/%03d.json" % i)
			var s: float = b.cell_size()
			var o: Vector2 = b.cell_center(Vector2i(0, 0)) - Vector2(s, s) / 2.0
			var end: Vector2 = o + Vector2(s * b.state.width, s * b.state.height)
			check(o.x >= 0 and o.y >= Board.TOP - 1 and end.x <= sz.x + 1 and end.y <= sz.y - Board.BOTTOM + 1,
				"level %d overflows at %s" % [i, str(sz)])
			check(s >= 40.0, "level %d cells %.0fpx too small at %s" % [i, s, str(sz)])
		b.free()


func test_escape_requests_menu() -> void:
	var b: Control = Board.new()
	b.size = Vector2(800, 600)
	var hit := []
	b.menu_requested.connect(func(): hit.append(1))
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	b._unhandled_key_input(ev)
	check(hit.size() == 1, "escape opens menu")
	b.free()
