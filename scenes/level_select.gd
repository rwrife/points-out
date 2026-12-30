extends Control
## Grid of level buttons. Solved levels show a check mark and their fewest undos.

signal chosen(path: String)
signal settings_requested

const LEVEL_DIR := "res://levels"

var progress


static func level_paths() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(LEVEL_DIR):
		if f.ends_with(".json"):
			out.append(LEVEL_DIR + "/" + f)
	out.sort()
	return out


func _ready() -> void:
	resized.connect(refresh)
	var bg := ColorRect.new()
	bg.color = Color("1d2230")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.name = "Bg"
	add_child(bg)
	move_child(bg, 0)


func refresh() -> void:
	for c in get_children():
		if c.name == "Bg":
			continue
		c.queue_free()
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	add_child(box)
	var title := Label.new()
	title.text = "Points Out - choose a level"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 28 if size.x >= 500 else 22)
	box.add_child(title)
	var grid := GridContainer.new()
	grid.columns = clampi(int((size.x - 32.0) / 80.0), 3, 8)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for p in level_paths():
		var id := p.get_file().get_basename()
		var b := Button.new()
		b.text = id + ("\n✓ %d" % progress.fewest_undos(id) if progress.is_solved(id) else "")
		b.custom_minimum_size = Vector2(64, 64)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(func(): chosen.emit(p))
		grid.add_child(b)
	var hint := Label.new()
	hint.text = "✓ n = solved with n undos at best"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)
	var reset := Button.new()
	reset.text = "Reset progress"
	reset.custom_minimum_size = Vector2(0, 48)
	reset.pressed.connect(_on_reset_pressed.bind(reset))
	box.add_child(reset)
	var gear := Button.new()
	gear.text = "Settings"
	gear.custom_minimum_size = Vector2(0, 48)
	gear.pressed.connect(func(): settings_requested.emit())
	box.add_child(gear)


## Two taps to reset: the first asks, the second wipes saved progress.
func _on_reset_pressed(button: Button) -> void:
	if button.text == "Reset progress":
		button.text = "Tap again to erase progress"
		return
	progress.reset()
	refresh()
