extends AudioStreamPlayer

@export var crazy_music: AudioStream
@export var ultra_music: AudioStream
@export_range(1, 11) var crazy_above_level := 7

@onready var normal_music := stream


func _ready() -> void:
	%ChaosKnob.value_changed.connect(update_music)
	update_music(%ChaosKnob.value)


func update_music(value: int) -> void:
	var next_music := crazy_music if value > crazy_above_level else normal_music
	if value == 11:
		next_music = ultra_music
	if next_music == null or stream == next_music:
		return
	var playback_position := get_playback_position()
	stream = next_music
	play(fmod(playback_position, stream.get_length()))
