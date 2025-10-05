extends InteractiveObject

@export var data_mushi: DataMushi
@export var min_scale:=Vector2(.5, .5)
@export var max_scale:=Vector2(2.0, 2.0)

@export var sounds: Array[AudioStreamOggVorbis]

@onready var mesh: QuadMesh = $MeshInstance3D.mesh

func interact() -> Object:
	$AudioStreamPlayer3D.stream_paused = true
	return data_mushi

func _on_audio_stream_player_3d_finished() -> void:
	await get_tree().create_timer(randf_range(1, 4)).timeout
	$AudioStreamPlayer3D.stream = sounds.pick_random()
	$AudioStreamPlayer3D.play()
