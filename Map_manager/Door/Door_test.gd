extends StaticBody3D

class_name Door_test

@warning_ignore("native_method_override")
func get_class() -> String:
	return "Door_test"

signal open
signal close

@export var q_closed : Quaternion:
	set(value):
		q_closed = value
		quaternion = value
@export var q_open : Quaternion
@export var pos_open  : Vector3 = Vector3.ZERO
@export var switch_time : float = 0.5

@export var opened := false
@export var locked := false
@export var lock_id : int = 0
@export var powered := true

@export var tween_ease : Tween.EaseType = Tween.EaseType.EASE_IN_OUT
@export var tween_trans : Tween.TransitionType = Tween.TransitionType.TRANS_LINEAR

var tween : Tween

var sfx_player : AudioStreamPlayer3D

func _ready() -> void:
	position = Vector3.ZERO
	quaternion = q_closed if !opened else q_open
	set_collision_layer_value(3, true)
	set_collision_mask_value(3, true)
	if find_child("AudioStreamPlayer3D") != null:
		sfx_player = find_child("AudioStreamPlayer3D")

func switch():
	if !powered:
		return
	if locked:
		return
	var delta := switch_time
	if tween and tween.is_running():
		delta = tween.get_total_elapsed_time()
		tween.kill()
	tween = create_tween()
	tween.set_ease(tween_ease)
	tween.set_trans(tween_trans)
	var targ_q : Quaternion = q_closed if opened else q_open
	var pos : Vector3 = Vector3.ZERO if opened else pos_open
	tween.set_parallel()
	tween.tween_property(self, "quaternion", targ_q, delta)
	tween.tween_property(self, "position", pos, delta)
	opened = !opened
	tween.tween_callback(send_signal)
	if sfx_player != null:
		sfx_player.play()

func switch_lock_id(id : int = 0):
	if lock_id == id:
		locked = !locked

func send_signal():
	if opened:
		open.emit()
	else:
		close.emit()





#
