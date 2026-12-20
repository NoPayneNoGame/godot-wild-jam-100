# @tool
extends Node3D

@export_range(0.0, 24.0, 0.05) var time: float

@onready var hour_hand: Node3D = $Face/HourHand
@onready var minute_hand: Node3D = $Face/MinuteHand

# func _ready() -> void:
# 	var inspector = EditorInterface.get_inspector()
# 	inspector.property_edited.connect(
# 		func(prop):
# 			match prop:
# 				"time":
# 					update_hands()
# 	)

func fract(n: float) -> float:
	return n - floor(n)

func update_hands() -> void:
	hour_hand.rotation_degrees.z = -(time / 12.0) * 360.0
	minute_hand.rotation_degrees.z = -fract(time) * 360.0


func _on_day_night_manager_time_of_day_changed(changed_time: float) -> void:
	time = changed_time
	update_hands()
