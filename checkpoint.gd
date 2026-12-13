extends Area2D

@export var is_finish := false

var activated := false


func _ready() -> void:
	$AnimatedSprite2D.play("Nottaken")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is CharacterBody2D or not body.has_method("respawn"):
		return
	if body.dead:
		return
	if is_finish:
		get_tree().call_group("run_timer", "stop")
	if $Marker2D.global_position.x <= body.respawn_position.x:
		return
	body.respawn_position = $Marker2D.global_position
	if not activated:
		activated = true
		$AnimatedSprite2D.play("Up")
		$ActivationSound.play()
