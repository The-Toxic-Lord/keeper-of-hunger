@tool extends Node3D

class_name Door_node

@export_range(-180, 180, 1.0) var rot_y : float = 0.0:
	set(value):
		rot_y = value
		set_rot(value)

@export_range(-180, 180, 1.0) var rot_y_open : float = 0.0:
	set(value):
		rot_y_open = value
		set_rot(value)

@export var powered := true
@export var locked := false
@export var lock_id : int = 0

@onready var door: Door_test = $Door

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	set_door_data()
	door.open.connect(open_pass)
	door.close.connect(close_pass)

func set_rot(value : float):
	if !Engine.is_editor_hint() or !door:
		return
	door.rotation.y = deg_to_rad(value)

func set_door_data():
	door.q_closed = Quaternion.IDENTITY * Quaternion(Vector3.UP, deg_to_rad(rot_y_open))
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


signal open
signal close
func open_pass():
	open.emit()

func close_pass():
	close.emit()


#
