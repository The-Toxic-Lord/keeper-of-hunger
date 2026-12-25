extends BTState


@onready var animation_tree: AnimationTree = $"../../AnimationTree"
@onready var enemy : Enemy = $"../.."

func _enter() -> void:
	print("idling")
	enemy.rest_time_left = enemy.rest_time
	#animation_tree.set("parameters/walk_blend/blend_amount", 0)
	enemy.idling = true

func _exit() -> void:
	await enemy.set_new_patrol_target()
	enemy.until_attack = 0.0
	enemy.energy_left = enemy.energy
	enemy.idling = false

func enter_chase():
	dispatch(&"idle_chase")

func go_patrol():
	enemy.set_new_patrol_target()
	dispatch(&"patrol_start")
