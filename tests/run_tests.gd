extends SceneTree
## Runs every `test_*` method in `res://tests/test_*.gd`; exits 1 on any failure.
##   godot --headless --path . -s tests/run_tests.gd

const TestCase := preload("res://tests/test_case.gd")


## Counts engine and script errors, which would otherwise not affect the exit code.
class ErrorCounter extends Logger:
	var count := 0

	func _log_error(_function: String, _file: String, _line: int, _code: String,
			_rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			count += 1


func _init() -> void:
	var errors := ErrorCounter.new()
	OS.add_logger(errors)

	var ran := 0
	var failed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not (file.begins_with("test_") and file.ends_with(".gd")) or file == "test_case.gd":
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			printerr("FAIL %s: script did not load" % file)
			failed += 1
			continue
		for method in script.get_script_method_list():
			var method_name: String = method.name
			if not method_name.begins_with("test_"):
				continue
			var test: TestCase = script.new()
			var errors_before := errors.count
			test.call(method_name)
			ran += 1
			if errors.count > errors_before:
				test.failures.append("raised a script or engine error")
			if not test.failures.is_empty():
				failed += 1
				printerr("FAIL %s %s: %s" % [file, method_name, "; ".join(test.failures)])

	print("Ran %d tests, %d failed" % [ran, failed])
	OS.remove_logger(errors)
	quit(1 if failed > 0 or ran == 0 else 0)
