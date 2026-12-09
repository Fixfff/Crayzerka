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

var coyote_time_left := 0.0
var jump_buffer_left := 0.0


func _physics_process(delta: float) -> void:
	update_jump_timers(delta)
	move_horizontal(delta)
	apply_gravity(delta)
	try_jump()
	move_and_slide()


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
