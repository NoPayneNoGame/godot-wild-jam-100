extends Node3D

signal revolutions_changed(num: int)
signal cranked(delta: float)

var grabbed_handle: CrankHandle

func _on_crank_handle_clicked(handle: CrankHandle) -> void:
	if not grabbed_handle:
		handle.grab()
		grabbed_handle = handle

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("click") and grabbed_handle:
	# if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
	# 	if grabbed_handle and !event.pressed:
		grabbed_handle.drop()
		grabbed_handle = null

func _on_crank_handle_revolutions_changed(num: int) -> void:
	GameState.set_revolutions(num)
	revolutions_changed.emit(num)

func _on_crank_handle_cranked(delta: float) -> void:
	cranked.emit(delta)
