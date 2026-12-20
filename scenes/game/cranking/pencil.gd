extends Area3D

@onready var full_pencil: CSGCylinder3D = $"CSGCombiner3D/Full Pencil"
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var starting_location := Vector3(0, 1.6, 3.7)
var target_location := Vector3(0, 0.963, 1.43)

var final_location := Vector3(2.36, 1.3, 2.5)
var final_rotation := Vector3(deg_to_rad(41.7), deg_to_rad(-59.9), deg_to_rad(44.0))

var perform := false
var sharpened := false

var rotation_percent := 0.0
var translation_percent := 0.0

func _ready() -> void:
	global_position = starting_location
	global_rotation = Vector3.ZERO

func _physics_process(delta: float) -> void:
	if perform and not sharpened:
		if rotation_percent < 1.0:
			rotation_percent += delta
			rotation.x = lerp_angle(0, -PI / 2, rotation_percent)
		elif translation_percent < 1.0:
			translation_percent += delta
			global_position = lerp(starting_location, target_location, translation_percent)
		else:
			sharpen()
			perform = false
	elif perform and sharpened:
		if translation_percent > 0.0:
			translation_percent -= delta
			global_position = lerp(final_location, target_location, translation_percent)

			rotation_percent -= delta
			rotation.x = lerp_angle(final_rotation.x, -PI / 2, rotation_percent)
			rotation.y = lerp_angle(final_rotation.y, 0, rotation_percent)
			rotation.z = lerp_angle(final_rotation.z, 0, rotation_percent)
		else:
			perform = false

		# var target_transform := Transform3D.IDENTITY
		# if not sharpened:
		# 	# target_transform = target_transform.translated(target_location)
		# 	target_transform = target_transform.rotated(Vector3.RIGHT, -PI / 2)
		# else:
		# 	target_transform = target_transform.translated(starting_location)

		# # if not global_transform.is_equal_approx(target_transform):
		# if not global_transform.is_equal_approx(target_transform):
		# 	global_transform = global_transform.interpolate_with(target_transform, delta)
		# else:
		# 	sharpen()
		# 	sharpened = not sharpened
		# 	perform = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inspect"):
		anim_player.play("inspect")
		print("inspect pressed ", global_position)

func sharpen() -> void:
	full_pencil.hide()
	sharpened = true


func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			perform = true
