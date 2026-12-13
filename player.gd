extends CharacterBody2D

signal died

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

@export_group("Animation")
@export_range(1.0, 30.0) var walk_max_fps := 12.0
@export_range(1.0, 3000.0) var walk_speed_cap := 700.0
@export_range(1.0, 30.0) var run_max_fps := 16.0

@export_group("Footsteps")
@export_range(0.05, 1.0) var step_interval := 0.35

@onready var knob = %ChaosKnob
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var normal_sprite_scale := sprite.scale
@onready var normal_sprite_position := sprite.position
@onready var respawn_position := global_position

var coyote_time_left := 0.0
var jump_buffer_left := 0.0
var squash_tween: Tween
var highest_air_position := 0.0
var platform_drop_time := 0.0
var step_time := 0.0
var dead := false


func _ready() -> void:
	highest_air_position = global_position.y
	sprite.play("Idle")


func _physics_process(delta: float) -> void:
	if dead:
		velocity.y = minf(velocity.y + gravity * 1.5 * delta, max_fall_speed)
		move_and_slide()
		return

	var was_on_floor := is_on_floor()
	if was_on_floor:
		highest_air_position = global_position.y
	else:
		highest_air_position = minf(highest_air_position, global_position.y)
	apply_knob_settings(knob.value)
	update_jump_timers(delta)
	update_platform_drop(delta)
	move_horizontal(delta)
	apply_gravity(delta)
	try_jump()
	var landing_speed := velocity.y
	move_and_slide()
	check_spikes()
	if dead:
		return
	update_animation()
	update_footsteps(delta)
	if not was_on_floor and is_on_floor() and landing_speed > 0.0:
		$LandingSound.play()
		var fall_height := maxf(global_position.y - highest_air_position, 0.0)
		var chaos := clampf((knob.value - 1.0) / 10.0, 0.0, 1.0)
		var impact := clampf(landing_speed / 2000.0, 0.0, 1.0)
		var height_amount := clampf(fall_height / 450.0, 0.0, 1.0)
		var squash := minf(0.06 + height_amount * 0.1 + impact * 0.12 + chaos * 0.12, 0.38)
		play_squash(Vector2(1.0 + squash, 1.0 - squash))


func check_spikes() -> void:
	for index in get_slide_collision_count():
		var collision := get_slide_collision(index)
		var layer := PhysicsServer2D.body_get_collision_layer(collision.get_collider_rid())
		if layer & 4:
			die()
			return


func update_footsteps(delta: float) -> void:
	var movement_speed := absf(get_real_velocity().x)
	if not is_on_floor() or movement_speed < 10.0:
		step_time = 0.0
		$FootstepSound.stop()
		return
	step_time += delta
	var interval := step_interval / sqrt(movement_speed / walk_speed_cap)
	if step_time >= interval:
		step_time = 0.0
		$FootstepSound.play()


func die() -> void:
	if dead:
		return
	dead = true
	velocity.x = 0.0
	step_time = 0.0
	$FootstepSound.stop()
	platform_drop_time = 0.0
	set_collision_mask_value(2, true)
	if squash_tween != null:
		squash_tween.kill()
	set_sprite_shape(Vector2.ONE)
	sprite.speed_scale = 1.0
	sprite.play("Death")
	$DeathSound.play()
	died.emit()
	await sprite.animation_finished
	sprite.hide()
	set_physics_process(false)
	await get_tree().create_timer(0.2, false, true).timeout
	respawn()


func respawn() -> void:
	global_position = respawn_position
	velocity = Vector2.ZERO
	coyote_time_left = 0.0
	jump_buffer_left = 0.0
	platform_drop_time = 0.0
	highest_air_position = global_position.y
	set_collision_mask_value(2, true)
	sprite.play("Idle")
	sprite.show()
	reset_physics_interpolation()
	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
	dead = false
	set_physics_process(true)


func update_platform_drop(delta: float) -> void:
	platform_drop_time = maxf(platform_drop_time - delta, 0.0)
	if Input.is_action_pressed("move_down"):
		platform_drop_time = 0.25
		if is_on_floor():
			for index in get_slide_collision_count():
				var collision := get_slide_collision(index)
				var layer := PhysicsServer2D.body_get_collision_layer(collision.get_collider_rid())
				if collision.get_normal().dot(up_direction) > 0.7 and layer & 2:
					velocity.y = maxf(velocity.y, 60.0)
					coyote_time_left = 0.0
					jump_buffer_left = 0.0
	set_collision_mask_value(2, platform_drop_time <= 0.0)


func play_squash(shape: Vector2) -> void:
	if squash_tween != null:
		squash_tween.kill()
	set_sprite_shape(shape)
	var duration := lerpf(0.18, 0.3, clampf(absf(shape.y - 1.0) / 0.38, 0.0, 1.0))
	squash_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	squash_tween.tween_method(set_sprite_shape, shape, Vector2.ONE, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_sprite_shape(shape: Vector2) -> void:
	sprite.scale = normal_sprite_scale * shape
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var foot_height := sprite.offset.y + texture.get_height() * 0.5
	sprite.position = normal_sprite_position
	sprite.position.y += foot_height * (normal_sprite_scale.y - sprite.scale.y)


func update_animation() -> void:
	if not is_on_floor():
		sprite.speed_scale = 1.0
		sprite.play("Jump")
		return

	var movement_speed := absf(velocity.x)
	if movement_speed < 10.0:
		sprite.speed_scale = 1.0
		sprite.play("Idle")
		return

	if movement_speed >= walk_speed_cap:
		var run_amount := clampf((movement_speed - walk_speed_cap) / walk_speed_cap, 0.0, 1.0)
		var run_fps := lerpf(minf(10.0, run_max_fps), run_max_fps, run_amount)
		sprite.speed_scale = run_fps / sprite.sprite_frames.get_animation_speed("Running")
		sprite.play("Running")
		return

	var walk_amount := clampf(movement_speed / walk_speed_cap, 0.0, 1.0)
	var walk_fps := lerpf(minf(4.0, walk_max_fps), walk_max_fps, walk_amount)
	sprite.speed_scale = walk_fps / sprite.sprite_frames.get_animation_speed("Walk")
	sprite.play("Walk")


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
		$JumpSound.play()
		jump_buffer_left = 0.0
		coyote_time_left = 0.0
		var jump_height := jump_strength * jump_strength / (2.0 * gravity)
		var chaos := clampf((knob.value - 1.0) / 10.0, 0.0, 1.0)
		var stretch := minf(0.1 + clampf(jump_height / 450.0, 0.0, 1.0) * 0.1 + chaos * 0.12, 0.32)
		play_squash(Vector2(1.0 - stretch * 0.65, 1.0 + stretch))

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
