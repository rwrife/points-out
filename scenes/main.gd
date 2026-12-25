extends Control
## Switches between level select and the board, and records progress.

const Progress := preload("res://core/progress.gd")
const Board := preload("res://scenes/board.gd")
const LevelSelect := preload("res://scenes/level_select.gd")

var progress := Progress.new()
var select: Control
var board: Control


func _ready() -> void:
	select = LevelSelect.new()
	select.progress = progress
	select.set_anchors_preset(Control.PRESET_FULL_RECT)
	select.chosen.connect(_play)
	add_child(select)
	board = Board.new()
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.cleared.connect(func(id: String, undos: int): progress.record(id, undos))
	board.menu_requested.connect(show_select)
	add_child(board)
	show_select()


func show_select() -> void:
	board.visible = false
	select.visible = true
	select.refresh()


func _play(path: String) -> void:
	if board.load_level(path):
		select.visible = false
		board.visible = true
