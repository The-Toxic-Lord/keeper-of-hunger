extends StaticBody3D

class_name Switch

@warning_ignore("native_method_override")
func get_class() -> String:
	return "Switch"

@onready var animation_player: AnimationPlayer = $AnimationPlayer
signal turn_on
signal turn_off

@export var state := false
@export var power := false
@onready var sfx: AudioStreamPlayer3D = $AudioStreamPlayer3D

@export var group_name : String = ""

func send():
	if state and power:
		turn_on.emit()
		if group_name != "":
			get_tree().call_group(group_name, "turn_on")
	else:
		if group_name != "":
			get_tree().call_group(group_name, "turn_off")
		turn_off.emit()

func switch():
	if !state:
		animation_player.play("turn_on")
		state = true
	else:
		animation_player.play("turn_off")
		state = false
	send()
	sfx.play()

func switch_on():
	if state:
		return
	switch()

func switch_off():
	if !state:
		return
	switch()
