extends Camera2D

@export_range(0.0, 5.0) var shake_strength := 1.5
@export var shake_speed := 18.0

@onready var normal_offset := offset
@onready var knob = %ChaosKnob

var shake_amount := 0.0
var shake_time := 0.0


func _process(delta: float) -> void:
	var target := clampf((knob.value - 8) / 3.0, 0.0, 1.0)
	shake_amount = move_toward(shake_amount, target, delta * 5.0)
	shake_time += delta * shake_speed
	offset = normal_offset + Vector2(
		sin(shake_time) * cos(shake_time * 0.7),
		sin(shake_time * 1.3) * cos(shake_time * 0.9)
	) * shake_amount * shake_strength
