@tool
extends Node3D

signal increased_ones
signal increased_tens
signal increased_hundreds
signal increased_thousands
signal increased_tenthousands


@export_tool_button("Flip") var flip_action = _do_flip

var value = 0

func _do_flip():
	_on_number_go_up(value + 1)

func _on_number_go_up(num: int):
	value = num
	print(value)
	increased_ones.emit()
	if value % 10 == 0:
		increased_tens.emit()
	if value % 100 == 0:
		increased_hundreds.emit()
	if value % 1000 == 0:
		increased_thousands.emit()
	if value % 10000 == 0:
		increased_tenthousands.emit()
