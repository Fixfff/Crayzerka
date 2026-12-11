extends CharacterBody2D

@export_group("Movement")
@export var speed := 1100.0
@export var acceleration := 850.0
@export var air_acceleration := 650.0
@export var braking := 1600.0
@export var air_braking := 180.0
@export var turn_multiplier := 2.5

@export_group("Jump")
@export var jump_strength := 780.0
@export var gravity := 2200.0
@export var max_fall_speed := 1250.0
@onready var knob = %ChaosKnob
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var coyote_time_left := 0.0
var jump_buffer_left := 0.0


func _ready() -> void:
	sprite.play()


func _physics_process(delta: float) -> void:
	apply_knob_settings(knob.value)
	update_jump_timers(delta)
	move_horizontal(delta)
	apply_gravity(delta)
	try_jump()
	move_and_slide()
	print(knob.value)


func update_jump_timers(delta: float) -> void:
	if is_on_floor():
		coyote_time_left = 0.1
	else:
		coyote_time_left = maxf(coyote_time_left - delta, 0.0)

	jump_buffer_left = maxf(jump_buffer_left - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_left = 0.12


func move_horizontal(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		sprite.flip_h = direction < 0.0

	var target_speed := direction * speed
	var acceleration_rate := acceleration

	if not is_on_floor():
		acceleration_rate = air_acceleration

	if direction == 0.0:
		acceleration_rate = braking
		if not is_on_floor():
			acceleration_rate = air_braking
	elif direction * velocity.x < 0.0:
		acceleration_rate *= turn_multiplier

	velocity.x = move_toward(velocity.x, target_speed, acceleration_rate * delta)


func apply_gravity(delta: float) -> void:
	if is_on_floor():
		return

	var current_gravity := gravity
	if velocity.y > 0.0:
		current_gravity *= 1.5
	if Input.is_action_pressed("move_down"):
		current_gravity *= 2.0

	velocity.y = minf(velocity.y + current_gravity * delta, max_fall_speed)


func try_jump() -> void:
	if jump_buffer_left > 0.0 and coyote_time_left > 0.0:
		velocity.y = -jump_strength
		jump_buffer_left = 0.0
		coyote_time_left = 0.0

	if not Input.is_action_pressed("jump"):
		velocity.y = maxf(velocity.y, -jump_strength * 0.5)


func apply_knob_settings(knob_value: int) -> void:
	speed = 350.0
	acceleration = 1800.0
	air_acceleration = 1600.0
	braking = 2200.0
	air_braking = 900.0
	turn_multiplier = 2.8
	jump_strength = 980.0
	gravity = 1600.0
	max_fall_speed = 900.0

	if knob_value >= 2:
		speed = 450.0
		braking = 2100.0
		air_braking = 750.0
		jump_strength = 960.0
		gravity = 1700.0
	if knob_value >= 3:
		speed = 560.0
		acceleration = 1900.0
		braking = 1950.0
		air_braking = 600.0
		turn_multiplier = 2.5
		jump_strength = 920.0
		gravity = 1800.0
		max_fall_speed = 1000.0
	if knob_value >= 4:
		speed = 700.0
		acceleration = 2000.0
		air_acceleration = 1500.0
		braking = 1800.0
		air_braking = 450.0
		turn_multiplier = 2.2
		jump_strength = 850.0
		gravity = 1950.0
		max_fall_speed = 1100.0
	if knob_value >= 5:
		speed = 850.0
		acceleration = 1600.0
		air_acceleration = 1200.0
		braking = 1600.0
		air_braking = 300.0
		turn_multiplier = 2.0
		jump_strength = 756.0
		gravity = 2100.0
		max_fall_speed = 1250.0
	if knob_value >= 6:
		speed = 1050.0
		acceleration = 1200.0
		air_acceleration = 1000.0
		braking = 1400.0
		air_braking = 220.0
		turn_multiplier = 1.8
		jump_strength = 819.0
		gravity = 2250.0
		max_fall_speed = 1400.0
	if knob_value >= 7:
		speed = 1250.0
		acceleration = 1000.0
		air_acceleration = 850.0
		braking = 1200.0
		air_braking = 160.0
		turn_multiplier = 1.6
		jump_strength = 892.5
		gravity = 2450.0
		max_fall_speed = 1600.0
	if knob_value >= 8:
		speed = 1500.0
		acceleration = 850.0
		air_acceleration = 700.0
		braking = 1000.0
		air_braking = 110.0
		turn_multiplier = 1.4
		jump_strength = 976.5
		gravity = 2650.0
		max_fall_speed = 1800.0
	if knob_value >= 9:
		speed = 1750.0
		acceleration = 750.0
		air_acceleration = 600.0
		braking = 800.0
		air_braking = 75.0
		turn_multiplier = 1.2
		jump_strength = 1071.0
		gravity = 2900.0
		max_fall_speed = 2000.0
	if knob_value >= 10:
		speed = 2050.0
		acceleration = 650.0
		air_acceleration = 500.0
		braking = 600.0
		air_braking = 50.0
		turn_multiplier = 1.0
		jump_strength = 1186.5
		gravity = 3150.0
		max_fall_speed = 2200.0
	if knob_value >= 11:
		speed = 2400.0
		acceleration = 600.0
		air_acceleration = 450.0
		braking = 450.0
		air_braking = 30.0
		turn_multiplier = 0.8
		jump_strength = 1312.5
		gravity = 3400.0
		max_fall_speed = 2400.0
