extends SceneTree
## Captures real frames of the running game. Needs a display (not --headless).
##   godot --path . --resolution 1280x720 -s tools/screenshot.gd -- docs/screenshots/desktop
## Writes <prefix>-select.png, <prefix>-board.png, <prefix>-settings.png.

var _prefix := "docs/screenshots/shot"


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_prefix = args[0]
	_run()


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _save(name: String) -> void:
	await _frames(3)
	var img := root.get_texture().get_image()
	var err := img.save_png("%s-%s.png" % [_prefix, name])
	print("saved %s-%s.png %s err=%d" % [_prefix, name, img.get_size(), err])


func _run() -> void:
	var main: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	await _save("select")
	main._play("res://levels/003.json")
	main.board.select("b")
	await _save("board")
	main.show_settings()
	await _save("settings")
	quit(0)
