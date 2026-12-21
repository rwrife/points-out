extends "res://tests/test_case.gd"


func test_main_scene_instantiates() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var scene: PackedScene = load(path)
	check(scene != null, "main scene %s did not load" % path)
	var node := scene.instantiate()
	check(node != null, "main scene did not instantiate")
	node.free()
