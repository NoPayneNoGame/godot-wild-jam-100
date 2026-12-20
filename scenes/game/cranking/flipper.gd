@tool

extends Node3D

@onready var flip_panel: Node3D = $FlipPanel
@onready var label: Label3D = $Label3D
@onready var audio: AudioStreamPlayer3D = $AudioStreamPlayer3D

@export_tool_button("Flip") var flip_action = _on_number_increased

var value := 0
var do_flip := false
var elapsed := 0.0

func _process(delta: float) -> void:
	if do_flip:
		elapsed += delta * 5.0
		flip_panel.rotation.x = lerp_angle(PI, 0.0, elapsed)

		if elapsed > 0.5:
			label.text = "%d" % value

		if elapsed >= 1:
			elapsed = 0
			do_flip = false
			flip_panel.rotation.x = PI
			audio.play()


func _on_number_increased():
	do_flip = true
	value = (value + 1) % 10
