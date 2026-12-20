extends Label

@export var show_time_as_24h := true

var rev_text := "0"
var time_text := "0"

func _on_generator_revolutions_changed(num: int) -> void:
	rev_text = "%d" % num
	update_text()


func _on_day_night_manager_time_of_day_changed(time: float) -> void:
	var minutes = floor((time - floor(time)) * 60)

	if show_time_as_24h:
		time_text = "%02.0f:%02.0f" % [floor(time), minutes]
	else:
		var ampm = "pm" if time > 12.0 else "am"
		time_text = "%02.0f:%02.0f%s" % [floor(time - 12 if time > 13 else time), minutes, ampm]

	update_text()

func update_text() -> void:
	text = "%s\n%s" % [rev_text, time_text]

