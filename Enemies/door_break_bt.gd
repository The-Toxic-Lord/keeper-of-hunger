extends BTState

class_name Door_break_bt

@onready var enemy: Enemy = $"../.."

@export var door_open := false

func _enter() -> void:
	print("breaking door")
	door_open = false

func _exit() -> void:
	print("broke door")
	enemy.door = null

func door_broken():
	if enemy.target == ObjectLink.player:
		dispatch(&"door_chase")
	else:
		dispatch(&"door_patrol")
