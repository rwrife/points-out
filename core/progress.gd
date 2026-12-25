extends RefCounted
## Saved progress: {level id: {"solved": bool, "fewest_undos": int}} in a local JSON file.

const PATH := "user://progress.json"

var data: Dictionary = {}
var path := PATH


func _init(p: String = PATH) -> void:
	path = p
	load_from_disk()


func load_from_disk() -> void:
	data = {}
	if not FileAccess.file_exists(path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return
	var parsed = json.data
	if typeof(parsed) == TYPE_DICTIONARY:
		for id in parsed:
			var e = parsed[id]
			if typeof(e) == TYPE_DICTIONARY and e.get("solved", false) == true:
				data[str(id)] = {"solved": true, "fewest_undos": int(e.get("fewest_undos", 0))}


func is_solved(id: String) -> bool:
	return data.has(id)


func fewest_undos(id: String) -> int:
	return data[id].fewest_undos if data.has(id) else -1


func record(id: String, undos: int) -> void:
	if not data.has(id) or undos < data[id].fewest_undos:
		data[id] = {"solved": true, "fewest_undos": undos}
	save()


func reset() -> void:
	data = {}
	save()


func save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))
