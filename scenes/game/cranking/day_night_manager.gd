extends Node

signal time_of_day_changed(time: float)

@export var env: WorldEnvironment
@export var curve: Curve
@export var audio: AudioStreamPlayer3D

@export var time_of_day_hours := 16.0
@export_range(0.0, 2.0, 0.05) var time_speed := 0.1

var hours_in_a_day := 24.0
var brightest_time := 12.0

var sun_energy_min := 0.05
var sun_energy_max := 3.0

var last_hour := -1.0

func _ready() -> void:
	assert(is_instance_valid(env), "No WorldEnvironment set on DayNightManager")
	time_of_day_hours = GameState.get_time_of_day()
	# breakpoint

func _process(delta: float) -> void:
	time_of_day_hours += time_speed * delta
	if time_of_day_hours > hours_in_a_day:
		time_of_day_hours -= hours_in_a_day

	if time_of_day_hours > 20.0 and not audio.playing:
		audio.play()

	if time_of_day_hours > 20.0 and time_of_day_hours < 21.0:
		audio.unit_size = clamp(lerp(0.1, 10.0, time_of_day_hours - 20), 0.1, 10)

	if time_of_day_hours < 4 and time_of_day_hours > 3 and audio.playing:
		audio.unit_size = clamp(lerp(0.1, 10.0, 4.0 - time_of_day_hours), 0.1, 10)
		if audio.unit_size <= 0.1:
			audio.stop()

	time_of_day_changed.emit(time_of_day_hours)
	GameState.set_time_of_day(time_of_day_hours)

	var day_percent = 1.0 - (absf(brightest_time - time_of_day_hours) / brightest_time)
	var light_percent = curve.sample(day_percent)

	if last_hour != floor(time_of_day_hours):
		print("%d: %.2f, %.2f" % [floor(time_of_day_hours), day_percent, light_percent])
		last_hour = floor(time_of_day_hours)

	env.environment.background_energy_multiplier = lerpf(sun_energy_min, sun_energy_max, light_percent)
