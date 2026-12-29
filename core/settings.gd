extends RefCounted
## User settings saved in user://settings.json. Sound mutes the Master bus.

const PATH := "user://settings.json"

var sound := true
var reduced_motion := false
var path := PATH


func _init(p: String = PATH) -> void:
	path = p
	var json := JSON.new()
	if FileAccess.file_exists(path) and json.parse(FileAccess.get_file_as_string(path)) == OK \
			and typeof(json.data) == TYPE_DICTIONARY:
		sound = json.data.get("sound", true) == true
		reduced_motion = json.data.get("reduced_motion", false) == true


func save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"sound": sound, "reduced_motion": reduced_motion}))


func apply() -> void:
	AudioServer.set_bus_mute(0, not sound)
