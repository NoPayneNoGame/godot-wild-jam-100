class_name Gear extends Node3D

@export var gear_ratio: float
@export var linked_gear: Gear

func rotate_linked(delta: float) -> void:
	var ratio_rotation = delta * 1.0 / gear_ratio
	rotate_z(ratio_rotation)
	if is_instance_valid(linked_gear):
		linked_gear.rotate_linked(-ratio_rotation)
