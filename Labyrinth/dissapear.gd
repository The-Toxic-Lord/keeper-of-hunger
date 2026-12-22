extends Node3D

class_name Dissapear

@export var main := false
@export var can_dissapear := false

var player_check : Area3D
func _ready() -> void:
	set_physics_process(false)
	if find_child("player_check") != null:
		player_check = find_child("player_check")

@onready var vis: VisibleOnScreenNotifier3D = $VisibleOnScreenNotifier3D

var lock := true
func _physics_process(_delta: float) -> void:
	if vis.is_on_screen():
		lock = false
		return
	if lock:
		return
	if player_check != null:
		var things := player_check.get_overlapping_bodies()
		if !things.is_empty():
			return
	if !can_dissapear:
		return
	set_physics_process(false)
	activate_others()
	queue_free()

func activate_others():
	ObjectLink.map_manager.labyrinth.cell_holder.show()
	var node : Node3D = get_parent()
	for child in node.get_children():
		if child is Dissapear:
			child.can_dissapear = true






#
