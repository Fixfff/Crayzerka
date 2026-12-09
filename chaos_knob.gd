@tool
extends Control

signal value_changed(value: int)

## Add the sprites in order, from 1 to 11.
@export var sprites: Array[Texture2D] = [null, null, null, null, null, null, null, null, null, null, null]:
	set(new_sprites):
		sprites = new_sprites
		update_display()

@export_range(1, 11) var value := 1:
	set(new_value):
		new_value = clampi(new_value, 1, 11)
		if value == new_value:
			return
		value = new_value
		update_display()
		value_changed.emit(value)

var dragging := false
var drag_value := 1.0
var last_angle := 0.0


func _ready() -> void:
	update_display()


func _gui_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return

	# Godot keeps sending drag events here until the mouse is released.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = false
		if event.pressed:
			var offset: Vector2 = event.position - $Dial.get_rect().get_center()
			if offset.length() >= 8.0 and offset.length() <= $Dial.size.x * 0.5:
				dragging = true
				drag_value = value
				last_angle = offset.angle()
		accept_event()

	elif event is InputEventMouseMotion and dragging:
		var offset: Vector2 = event.position - $Dial.get_rect().get_center()
		if offset.length() < 8.0:
			return

		var angle := offset.angle()
		var change := wrapf(angle - last_angle, -PI, PI)
		last_angle = angle
		# Each of the 10 steps takes 27 degrees of rotation.
		drag_value = clampf(drag_value + rad_to_deg(change) / 27.0, 1.0, 11.0)
		value = roundi(drag_value)
		accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		dragging = false


func update_display() -> void:
	if is_node_ready():
		$Dial.texture = sprites[value - 1] if sprites.size() >= value else null
