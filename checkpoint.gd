extends Area2D

var activated := false


func _ready() -> void:
	$AnimatedSprite2D.play("Nottaken")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is CharacterBody2D or not body.has_method("respawn"):
		return
	if body.dead or $Marker2D.global_position.x <= body.respawn_position.x:
		return
	body.respawn_position = $Marker2D.global_position
	if not activated:
		activated = true
		$AnimatedSprite2D.play("Up")
