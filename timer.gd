extends Node2D

@export_group("Display")
@export var display: Sprite2D
@export_enum("Minutes and seconds", "Total seconds") var display_mode := 0

@export_group("Position")
@export var stick_to_top_right := true
@export var screen_margin := Vector2(16, 16)

var elapsed_time := 0.0
var digits: Array[Sprite2D] = []


func _ready() -> void:
	if display == null:
		push_error("Assign the timer's Display sprite in the Inspector.")
		stop()
		return
	for child in display.get_children():
		if child is Sprite2D:
			digits.append(child)
	digits.sort_custom(func(a, b): return a.position.x < b.position.x)
	get_viewport().size_changed.connect(update_position)
	update_position()
	reset()


func _input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		start()


func _process(delta: float) -> void:
	elapsed_time += delta
	update_display()


func start() -> void:
	set_process(true)
	set_process_input(false)


func stop() -> void:
	set_process(false)
	set_process_input(false)


func reset() -> void:
	stop()
	elapsed_time = 0.0
	update_display()
	set_process_input(true)


func update_position() -> void:
	if not stick_to_top_right or display == null:
		return
	var bounds := display.global_transform * display.get_rect()
	global_position += Vector2(
		get_viewport_rect().size.x - screen_margin.x - bounds.end.x,
		screen_margin.y - bounds.position.y
	)


func update_display() -> void:
	if digits.is_empty():
		return
	var number := maxi(int(elapsed_time), 0)
	if display_mode == 0 and digits.size() > 2:
		var max_minutes := int(pow(10, digits.size() - 2)) - 1
		number = mini(number, (max_minutes + 1) * 60 - 1)
		number = (number / 60) * 100 + number % 60
	var largest_number := int(pow(10, digits.size())) - 1
	var text := str(mini(number, largest_number)).pad_zeros(digits.size())
	for index in range(digits.size()):
		digits[index].frame = int(text[index])
