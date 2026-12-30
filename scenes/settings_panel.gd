extends Control
## Sound toggle, reduced motion toggle and reset progress (two taps).

signal closed

var settings
var progress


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
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	var title := Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 28 if size.x >= 500 else 22)
	box.add_child(title)
	box.add_child(_toggle("Sound", settings.sound, func(on: bool):
		settings.sound = on
		settings.save()
		settings.apply()))
	box.add_child(_toggle("Reduced motion", settings.reduced_motion, func(on: bool):
		settings.reduced_motion = on
		settings.save()))
	var reset := Button.new()
	reset.text = "Reset progress"
	reset.custom_minimum_size = Vector2(0, 56)
	reset.pressed.connect(_on_reset_pressed.bind(reset))
	box.add_child(reset)
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(0, 56)
	back.pressed.connect(func(): closed.emit())
	box.add_child(back)


func _toggle(label: String, value: bool, on_change: Callable) -> CheckButton:
	var t := CheckButton.new()
	t.text = label
	t.button_pressed = value
	t.custom_minimum_size = Vector2(0, 56)
	t.add_theme_font_size_override("font_size", 22)
	t.toggled.connect(on_change)
	return t


func _on_reset_pressed(button: Button) -> void:
	if button.text == "Reset progress":
		button.text = "Tap again to erase progress"
		return
	progress.reset()
	button.text = "Progress erased"
