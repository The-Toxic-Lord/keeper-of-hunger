extends StaticBody3D

class_name Altar

var active := false

func _ready() -> void:
	ObjectLink.altars_left += 1

func hit():
	if active:
		return
	active = true
	var animation_player: AnimationPlayer = $AnimationPlayer
	animation_player.play("collapse")
	$AudioStreamPlayer3D.play()
	await animation_player.animation_finished
	ObjectLink.altars_left -= 1
	ObjectLink.map_manager.labyrinth.ded.player_detected = true
