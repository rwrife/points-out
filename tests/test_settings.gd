extends "res://tests/test_case.gd"

const Settings := preload("res://core/settings.gd")
const Progress := preload("res://core/progress.gd")
const SettingsPanel := preload("res://scenes/settings_panel.gd")
const T := "user://test_settings.json"
const P := "user://test_settings_progress.json"


func _clean() -> void:
	for f in [T, P]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func test_settings_persist_and_default() -> void:
	_clean()
	var s := Settings.new(T)
	check(s.sound and not s.reduced_motion, "defaults")
	s.sound = false
	s.reduced_motion = true
	s.save()
	var r := Settings.new(T)
	check(not r.sound and r.reduced_motion, "reloaded")
	_clean()


func test_sound_toggle_mutes_master_bus() -> void:
	var s := Settings.new(T)
	s.sound = false
	s.apply()
	check(AudioServer.is_bus_mute(0), "muted")
	s.sound = true
	s.apply()
	check(not AudioServer.is_bus_mute(0), "unmuted")
	_clean()


func test_panel_toggle_and_reset() -> void:
	_clean()
	var p := Progress.new(P)
	p.record("001", 0)
	var panel := SettingsPanel.new()
	panel.settings = Settings.new(T)
	panel.progress = p
	panel.refresh()
	var toggles := panel.find_children("*", "CheckButton", true, false)
	toggles[0].button_pressed = false
	check(not panel.settings.sound, "sound toggle applied")
	var btn: Button
	for n in panel.find_children("*", "Button", true, false):
		if n.text == "Reset progress":
			btn = n
	panel._on_reset_pressed(btn)
	check(p.is_solved("001"), "first tap only asks")
	panel._on_reset_pressed(btn)
	check(not p.is_solved("001"), "second tap erases")
	panel.settings.sound = true
	panel.settings.apply()
	panel.free()
	_clean()
