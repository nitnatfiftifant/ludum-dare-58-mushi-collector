extends Node3D

@export var music: Array[AudioStreamOggVorbis]

func _on_audio_stream_player_3d_finished() -> void:
	$Audio.stream = music.pick_random()
	$Audio.play()
