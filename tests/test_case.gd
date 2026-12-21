extends RefCounted
## Base class for headless tests. Subclasses add methods named `test_*`.

var failures: PackedStringArray = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
