extends "res://tests/test_case.gd"

const Progress := preload("res://core/progress.gd")
const LevelSelect := preload("res://scenes/level_select.gd")
const T := "user://test_progress.json"


func _clean() -> void:
	if FileAccess.file_exists(T):
		DirAccess.remove_absolute(T)


func test_record_persists_and_keeps_best() -> void:
	_clean()
	var p := Progress.new(T)
	check(not p.is_solved("001"), "starts unsolved")
	p.record("001", 3)
	p.record("001", 5)
	check(Progress.new(T).fewest_undos("001") == 3, "persisted, keeps fewest")
	p.record("001", 1)
	check(Progress.new(T).fewest_undos("001") == 1, "improves")
	_clean()


func test_reset_clears() -> void:
	_clean()
	var p := Progress.new(T)
	p.record("001", 0)
	p.reset()
	check(not Progress.new(T).is_solved("001"), "reset persisted")
	_clean()


func test_corrupt_file_ignored() -> void:
	var f := FileAccess.open(T, FileAccess.WRITE)
	f.store_string("not json")
	f.close()
	check(Progress.new(T).data.is_empty(), "corrupt file gives empty progress")
	_clean()


func test_level_select_lists_levels() -> void:
	check(LevelSelect.level_paths().size() >= 1, "levels listed")
