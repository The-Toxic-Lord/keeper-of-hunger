@tool extends Node3D

class_name Door_node

@export var open_time : float = 0.5
@export var tween_ease : Tween.EaseType = Tween.EaseType.EASE_IN_OUT
@export var tween_trans : Tween.TransitionType = Tween.TransitionType.TRANS_LINEAR

@export_range(-180, 180, 1.0) var rot_y : float = 0.0:
	set(value):
		rot_y = value
		set_rot(value)

@export_range(-180, 180, 1.0) var rot_y_open : float = 0.0:
	set(value):
		rot_y_open = value
		set_rot(value)

@export var door_open_pos : Vector3 = Vector3.ZERO:
	set(value):
		door_open_pos = value
		if Engine.is_editor_hint() and door:
			door.position = value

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
	if keyword != "":
		set_keyword(keyword)

func set_rot(value : float):
	if !Engine.is_editor_hint() or !door:
		return
	door.rotation.y = deg_to_rad(value)

func set_door_data():
	door.q_closed = Quaternion.IDENTITY * Quaternion(Vector3.UP, deg_to_rad(rot_y_open))
	door.q_open = Quaternion.IDENTITY * Quaternion(Vector3.UP, deg_to_rad(rot_y))
	door.pos_open = door_open_pos
	door.locked = locked
	door.lock_id = lock_id
	door.powered = powered
	door.switch_time = open_time
	door.tween_ease = tween_ease
	door.tween_trans = tween_trans


func lock():
	door.locked = true

func unlock():
	door.locked = false

func turn_on():
	powered = true
	door.powered = true

func turn_off():
	powered = false
	door.powered = false
	door.locked = true



signal open
signal close
func open_pass():
	open.emit()

func close_pass():
	close.emit()

@export var keypads : Array[Keypad] = []
@export var keyword : String
func set_keypad(keypad : Keypad):
	keypad.keyword = keyword

func set_keyword(key : String):
	keyword = key
	for keypad in keypads:
		set_keypad(keypad)



#
