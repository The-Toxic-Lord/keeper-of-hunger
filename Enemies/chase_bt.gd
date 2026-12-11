extends BTState

@onready var enemy: Enemy = $"../.."
@onready var animation_tree: AnimationTree = $"../../AnimationTree"

func _enter() -> void:
	print("chasing")
	enemy.target = ObjectLink.player
	enemy.set_target(enemy.target.global_position)
	enemy.chasing = true
	animation_tree.set("parameters/walk_blend/blend_amount", 1)

func _exit() -> void:
	
	enemy.player_detected = false
	enemy.chasing = false

func rest():
	dispatch(&"chase_rest")
