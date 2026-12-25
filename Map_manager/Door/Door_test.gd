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

@export var door_health := 80.0
@export var defence := 0.0
@export var lockes_on_close := false
@export var broken := false

var tween : Tween

var sfx_player : AudioStreamPlayer3D
var stuck: AudioStreamPlayer3D

func _ready() -> void:
	position = Vector3.ZERO
	quaternion = q_closed if !opened else q_open
	set_collision_layer_value(3, true)
	set_collision_mask_value(3, true)
	if find_child("AudioStreamPlayer3D") != null:
		sfx_player = find_child("AudioStreamPlayer3D")
	if find_child("stuck") != null:
		stuck = find_child("stuck")

func switch():
	if !powered:
		if stuck:
			stuck.play()
		return
	if locked:
		if stuck:
			stuck.play()
		return
	if broken:
		if stuck:
			stuck.play()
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
	tween.tween_property(self, "quaternion", targ_q, delta)
	tween.parallel().tween_property(self, "position", pos, delta)
	opened = !opened
	if !opened and lockes_on_close:
		locked = true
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

func hit(value : float):
	if broken:
		return
	stuck.play()
	door_health -= clampf(value - defence, 0, 9999)
	if door_health <= 0.0:
		if opened:
			broken = true
			return
		locked = false
		powered = true
		switch()
		await get_tree().process_frame
		broken = true






#
