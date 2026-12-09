@tool extends Node3D

class_name Door_node

@export_range(-180, 180, 1.0) var rot_y : float = 0.0:
	set(value):
		rot_y = value
		set_rot()

@export var powered := true
@export var locked := false
@export var lock_id : int = 0

@onready var door: Door_test = $Door

func _ready() -> void:
	set_door_data()

func set_rot():
	if !Engine.is_editor_hint() or !door:
		return
	door.rotation.y = deg_to_rad(rot_y)

func set_door_data():
	door.q_open = Quaternion.IDENTITY * Quaternion(Vector3.UP, deg_to_rad(rot_y))
	door.locked = locked
	door.lock_id = lock_id
	door.powered = powered

func lock():
	door.locked = true

func unlock():
	door.locked = false

func turn_on():
	door.powered = true

func turn_off():
	door.powered = false





#
