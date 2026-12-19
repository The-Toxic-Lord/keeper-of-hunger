extends BTState

@onready var animation_tree: AnimationTree = $"../../AnimationTree"

func _enter() -> void:
	print("patrolling")
	var enemy : Enemy = $"../.."
	enemy.set_new_patrol_target()
	animation_tree.set("parameters/walk_blend/blend_amount", 1)

func _exit() -> void:
	animation_tree.set("parameters/walk_blend/blend_amount", 0)

func patrol_end():
	dispatch(&"patrol_idle")

func enter_chase():
	dispatch(&"patrol_chase")
