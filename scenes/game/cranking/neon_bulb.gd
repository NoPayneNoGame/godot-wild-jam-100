extends Node3D

@onready var filament: MeshInstance3D = $MeshFilament
@onready var light: OmniLight3D = $OmniLight3D

@onready var audio_on: AudioStreamPlayer3D = $AudioOn
@onready var audio_buzz: AudioStreamPlayer3D = $AudioBuzz

@export var light_loss_speed := 1.0

var filament_material: StandardMaterial3D

var light_strength := 0.0 # 0 - 1
var max_emission_strength := 4.0
var light_on := false

var previous_light_on := light_on

func _ready() -> void:
	filament_material = filament.mesh.surface_get_material(1)
	filament_material.emission_enabled = false
	light.light_energy = light_strength
	audio_on.finished.connect(_on_audio_on_finished)


func _process(delta: float) -> void:
	light_strength = clamp(light_strength - light_loss_speed * delta, 0.0, 1.0)

	if light_strength <= 0.0 and light_on:
		light_on = false
		filament_material.emission_enabled = false
	elif light_strength > 0.0 and not light_on:
		light_on = true
		filament_material.emission_enabled = true

	if light_strength > 0.05 and not previous_light_on:
		previous_light_on = light_on
		audio_on.volume_linear = 1.0
		audio_on.play(0.1)
	elif light_strength < 0.05 and previous_light_on:
		previous_light_on = light_on
		audio_buzz.stop()
		audio_on.volume_linear = 0.4
		audio_on.play(0.84)

	audio_buzz.volume_linear = light_strength

	light.light_energy = light_strength
	filament_material.emission_energy_multiplier = lerp(0.0, max_emission_strength, light_strength)

func _on_audio_on_finished():
	if light_on:
		audio_buzz.play()


func _on_generator_cranked(delta: float) -> void:
	if delta <= 0.0: return
	light_strength = clamp(light_strength + delta * 0.2, 0.0, 1.0)
