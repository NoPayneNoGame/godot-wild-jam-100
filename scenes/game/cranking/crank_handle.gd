class_name CrankHandle extends Node3D

signal clicked(object: CrankHandle)
signal revolutions_changed(num: int)
signal cranked(delta: float)

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D
@onready var grab_area: Area3D = $GrabArea

@export var crank_speed := 1.0
@export var linked_gear: Gear
@export var audio: AudioStreamPlayer3D

var grabbed := false
var first_input := true
var input_offset := Vector3.ZERO

var revolutions := 0
var backwards_rotation := 0.0
var backwards_threshold := -0.5

var global_xz: Vector3:
	get(): return Vector3(global_position.x, 0, global_position.z)

func _ready() -> void:
	grab_area.input_event.connect(_on_input_event)
	grab_area.mouse_entered.connect(_on_mouse_entered)
	grab_area.mouse_exited.connect(_on_mouse_exited)

	var saved_revs = GameState.get_revolutions()
	for i in range(saved_revs):
		revolutions_changed.emit(i)
	revolutions = saved_revs

func _physics_process(delta: float) -> void:
	if grabbed:
		var rev_percent := rotation_degrees.z / 360.0
		audio.play(rev_percent * 2.72)
		move_part(delta)

	if rotation_degrees.z > 360.0:
		rotation_degrees.z -= 360.0
		revolutions += 1
		revolutions_changed.emit(revolutions)

func move_part(delta) -> void:
	var plane := Plane(global_xz.normalized(), global_xz)
	# DebugDraw3D.draw_plane(plane)

	var mouse_pos := get_mouse_position(plane)

	if first_input:
		input_offset = global_position - mouse_pos
		first_input = false

	# DebugDraw3D.draw_sphere(mouse_pos)

	var direction := global_position.direction_to(mouse_pos).normalized()
	var angle_to := atan2(direction.y, direction.x) + PI / 2

	var pre_update_z := rotation.z
	rotation.z = lerp_angle(rotation.z, angle_to, delta * crank_speed)
	var rotation_delta := rotation.z - pre_update_z

	if rotation_delta < 0.0:
		backwards_rotation += rotation_delta
	elif backwards_rotation < backwards_threshold:
		backwards_rotation = 0

	if backwards_rotation < backwards_threshold:
		rotation.z = pre_update_z
		rotation_delta = 0

	if rotation_delta <= 0:
		audio.stop()

	if is_instance_valid(linked_gear):
		linked_gear.rotate_linked(rotation_delta)
	cranked.emit(rotation_delta)

func get_mouse_position(plane: Plane) -> Vector3:
	var vp := get_viewport()
	var camera := vp.get_camera_3d()
	if not is_instance_valid(camera): return Vector3.INF

	var mouse_screen_pos := vp.get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_screen_pos)
	var ray_normal := camera.project_ray_normal(mouse_screen_pos)

	var intersection = plane.intersects_ray(ray_origin, ray_normal)
	if intersection == null: return Vector3.INF

	return intersection as Vector3

func grab() -> void:
	grabbed = true

func drop() -> void:
	grabbed = false
	first_input = true
	audio.stop()

func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event.is_action_pressed("click"):
		clicked.emit(self)
	# if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
	# 	if event.pressed:

func _on_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func _on_mouse_exited() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
