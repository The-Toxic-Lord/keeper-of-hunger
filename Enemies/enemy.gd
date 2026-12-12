extends CharacterBody3D

class_name Enemy

@onready var nav: NavigationAgent3D = $NavigationAgent3D

@export var walk_speed := 3.0
@export var sprint_speed := 10.0
@export var attack_distance := 1.0
@export var detect_distance : float = 10.0
@export var damage := 25.0

@onready var enemy_hsm: LimboHSM = $Enemy_SM
@onready var idle: BTState = $Enemy_SM/Idle
@onready var patrol_bt: BTState = $Enemy_SM/Patrol_bt
@onready var chase_bt: BTState = $Enemy_SM/Chase_bt

@export var patrol_targets : Array[Node3D] = []

@export_group("state_props")
@export var target : Node3D
@export var nav_target_reached : bool = false
@export var target_distance : float = 9999.0
@export var player_detected : bool = false
var idling := true
@export var rest_time : float = 5.0
@export var rest_time_left := 0.0
@export var attack_cooldown := 3.0
@export var until_attack := 0.0
@export var energy : float = 100.0
@export var energy_cost : float = 10.0
@export var energy_left : float = 100.0
var chasing := false


func _ready() -> void:
	await _init_state_machine()
	start()

func _init_state_machine():
	enemy_hsm.add_transition(idle, patrol_bt, &"patrol_start")
	enemy_hsm.add_transition(patrol_bt, idle, &"patrol_idle")
	enemy_hsm.add_transition(patrol_bt, chase_bt, &"patrol_chase")
	enemy_hsm.add_transition(chase_bt, idle, &"chase_rest")
	enemy_hsm.add_transition(idle, chase_bt, &"idle_chase")

func start():
	enemy_hsm.initialize(self)
	enemy_hsm.set_active(true)

func _physics_process(delta: float) -> void:
	if idling:
		rest_time_left -= delta
		return
	if chasing:
		energy_left -= delta * energy_cost
		if until_attack > 0:
			until_attack -= delta
	if nav.is_navigation_finished():
		set_target(target.global_position)
		nav_target_reached = true
		return
	
	nav_target_reached = false
	set_target(target.global_position)
	
	var current_agent_position: Vector3 = global_position
	var next_path_position: Vector3 = nav.get_next_path_position()
	
	if (next_path_position - global_position).length() > 0.25:
		look_at(Vector3(next_path_position.x, global_position.y, next_path_position.z))
	
	var speed : float = walk_speed if !chasing else sprint_speed
	
	velocity = current_agent_position.direction_to(next_path_position) * speed
	move_and_slide()

func set_target(target_pos : Vector3):
	if (nav.target_position - target_pos).length() < 1.0:
		return
	nav.target_position = target_pos
	target_distance = (target_pos - global_position).length()

func detect_player():
	#return false
	if (global_position - ObjectLink.player.global_position).length() < detect_distance:
		player_detected = true
		return
	player_detected = false

func set_new_patrol_target():
	if target and (target.global_position - global_position).length() > 1.0 and target != ObjectLink.player:
		return
	target = patrol_targets.pick_random()
	while true:
		if (target.global_position - global_position).length() > 1.0:
			break
		target = patrol_targets.pick_random()
	set_target(target.global_position)
	nav_target_reached = false

@onready var animation_tree: AnimationTree = $AnimationTree

func do_attack():
	print("Attack!")
	animation_tree.set("parameters/OneShot/request", 1)
	until_attack = attack_cooldown
	await get_tree().create_timer(0.1).timeout
	ObjectLink.player.hit(damage)

func stun(time : float = 5.0):
	print("stunned")

func hit(damage := 0.0):
	print("Ouch!")





#
