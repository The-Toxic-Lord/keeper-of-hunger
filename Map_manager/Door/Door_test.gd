extends StaticBody3D

class_name Door_test

signal open
signal close

@export var q_closed : Quaternion:
	set(value):
		q_closed = value
		quaternion = value
@export var q_open : Quaternion
@export var switch_time : float = 0.5

@export var opened := false
@export var locked := false
@export var lock_id : int = 0
@export var powered := true

var tween : Tween

func _ready() -> void:
	quaternion = q_closed if !opened else q_open

func switch(id : int = 0):
	if !powered:
		return
	if locked:
		check_lock_id(id)
		return
	var delta := switch_time
	if tween and tween.is_running():
		delta = tween.get_total_elapsed_time()
		tween.kill()
	tween = create_tween()
	var targ_q : Quaternion = q_closed if opened else q_open
	tween.tween_property(self, "quaternion", targ_q, delta)
	opened = !opened
	tween.tween_callback(send_signal)

func check_lock_id(id : int = 0):
	if lock_id == id:
		locked = false
		switch(id)

func send_signal():
	print("sending signal")
	if opened:
		open.emit()
	else:
		close.emit()





#
