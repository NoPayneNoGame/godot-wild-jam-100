extends ColorRect

var counter := 0
var fader := 0.0

func _init() -> void:
	visible = true

func _process(delta: float) -> void:
	counter += 1
	if counter > 15:
		fader += delta
		color.a = lerp(1.0, 0.0, fader)

	if fader > 1.0:
		queue_free()
