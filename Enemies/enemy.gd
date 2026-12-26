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
@onready var door_break_bt: Door_break_bt = $Enemy_SM/Door_break_bt

@export var patrol_targets : Array[Node3D] = []

@onready var detection: AudioStreamPlayer3D = %Detection
@onready var attack: AudioStreamPlayer3D = %Attack


@export_group("state_props")
@export var target : Node3D
@export var nav_target_reached : bool = false
@export var target_distance : float = 9999.0
@export var player_detected : bool = false:
	set(value):
		player_detected = value
		if value:
			detection.play()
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
	stunned_timer = Timer.new()
	add_child(stunned_timer)
	stunned_timer.one_shot = true
	stunned_timer.start(0.1)
	set_physics_process(false)
	while ObjectLink.map_manager == null:
		await get_tree().process_frame
	ObjectLink.map_manager.enemies.append(self)
	await _init_state_machine()
	match initial_state:
		"play_dead":
			animation_tree.set("parameters/play_dead/blend_amount", 1.0)

func _init_state_machine():
	enemy_hsm.add_transition(idle, patrol_bt, &"patrol_start")
	enemy_hsm.add_transition(patrol_bt, idle, &"patrol_idle")
	enemy_hsm.add_transition(patrol_bt, chase_bt, &"patrol_chase")
	enemy_hsm.add_transition(chase_bt, idle, &"chase_rest")
	enemy_hsm.add_transition(idle, chase_bt, &"idle_chase")
	
	enemy_hsm.add_transition(chase_bt, door_break_bt, &"chase_door")
	enemy_hsm.add_transition(door_break_bt, chase_bt, &"door_chase")
	enemy_hsm.add_transition(patrol_bt, door_break_bt, &"patrol_door")
	enemy_hsm.add_transition(door_break_bt, patrol_bt, &"door_patrol")

func start():
	if rise:
		return
	rise = true
	if initial_state == "play_dead":
		var tween := create_tween()
		tween.tween_property(animation_tree, "parameters/play_dead/blend_amount", 0.0, 0.5)
		await tween.finished
	patrol_targets = ObjectLink.patrol_targets
	enemy_hsm.initialize(self)
	enemy_hsm.set_active(true)
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	if idling:
		rest_time_left -= delta
		return
	if chasing:
		energy_left -= delta * energy_cost
	if chasing or door != null:
		if until_attack > 0:
			until_attack -= delta
	if door:
		door_break_bt.door_open = door.opened
		return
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
	handle_step_sfx(delta, speed)
	
	
	velocity = current_agent_position.direction_to(next_path_position) * speed
	move_and_slide()
	check_for_doors()

func set_target(target_pos : Vector3):
	if (nav.target_position - target_pos).length() < 1.0:
		return
	nav.target_position = target_pos
	target_distance = (target_pos - global_position).length()

func detect_player():
	#return false
	if !rise:
		return false
	if player_detected:
		return
	#return false
	if (global_position - ObjectLink.player.global_position).length_squared() > detect_distance * detect_distance:
		player_detected = false
		return
	
	if (global_position - ObjectLink.player.global_position).length_squared() < 10.0:
		player_detected = true
		return
	
	var dir : Vector3 = ObjectLink.player.camera.global_position - global_position
	dir = dir.normalized()
	var query := PhysicsRayQueryParameters3D.create(global_position + dir * 2,\
	 ObjectLink.player.camera.global_position)
	query.collision_mask = 0x0001
	var space_state = ObjectLink.map_manager.get_world_3d().direct_space_state
	var result = space_state.intersect_ray(query)
	if result.has("collider"):
		if result.collider is Player:
			player_detected = true
			print("got them!")
			return
	
	player_detected = false

var get_closest := false
func set_new_patrol_target():
	#if target and (target.global_position - global_position).length() > 1.0 and target != ObjectLink.player:
	#	return
	if dies_on_hit and !get_closest:
		target = patrol_targets.pick_random()
		while true:
			if (target.global_position - global_position).length() > 1.0:
				break
			target = patrol_targets.pick_random()
	else:
		target = ObjectLink.map_manager.find_patrol_node_closest(get_closest)
		if (target.global_position - global_position).length() < 1.0:
			target = patrol_targets.pick_random()
	set_target(target.global_position)
	nav_target_reached = false

@onready var animation_tree: AnimationTree = $AnimationTree

func do_attack():
	attack.play()
	animation_tree.set("parameters/OneShot/request", 1)
	until_attack = attack_cooldown
	await get_tree().create_timer(0.1).timeout
	if chasing:
		ObjectLink.player.hit(damage)
	elif door != null:
		door.hit(damage)

var stunned_timer : Timer
func stun(time : float = 5.0):
	if stunned_timer.time_left != 0:
		stunned_timer.start(time)
		return
	#print("stunned")
	set_physics_process(false)
	var tween := create_tween()
	tween.tween_property(animation_tree, "parameters/stun/blend_amount", 1.0, 0.5)
	stunned_timer.start(time)
	await stunned_timer.timeout
	tween = create_tween()
	tween.tween_property(animation_tree, "parameters/stun/blend_amount", 0.0, 0.5)
	set_physics_process(true)
	if !rise:
		start()

@export var dies_on_hit := true
var killed := false
@warning_ignore("unused_parameter")
func hit(value := 0.0):
	if killed:
		return
	killed = true
	player_detected = false
	#print("Ouch!")
	if dies_on_hit:
		var tween := create_tween()
		tween.tween_property(animation_tree, "parameters/play_dead/blend_amount", 1.0, 0.5)
		await stun(30)
		if rise:
			tween = create_tween()
			tween.tween_property(animation_tree, "parameters/play_dead/blend_amount", 0.0, 0.5)
		else:
			start()
	else:
		if ObjectLink.altars_left != 0:
			await stun(stun_time)
			set_to_idle()
		else:
			die()
	killed = false

var stun_time := 10.0

func _on_hunger_3_body_entered(body: Node3D) -> void:
	if body is Player:
		body.set_hunger(3)

func _on_hunger_3_body_exited(body: Node3D) -> void:
	if body is Player:
		body.set_hunger(2)

func _on_hunger_2_body_entered(body: Node3D) -> void:
	if body is Player:
		body.set_hunger(2)

func _on_hunger_2_body_exited(body: Node3D) -> void:
	if body is Player:
		body.set_hunger(1)

@export var initial_state : String = ""
var rise := false
func play_dead_stop(body: Node3D) -> void:
	if killed:
		return
	if rise:
		return
	if ObjectLink.player.save.deaths_num == 0:
		return
	if body is not Player:
		return
	start()


@onready var footsteps: Player_Footsteps = %Footsteps
var until_next_step := 0.5
@export var step_delay := 0.5
func handle_step_sfx(delta : float, speed := 0.0):
	if speed == 0.0:
		return
	var value := 1.0
	if speed == sprint_speed:
			value = 2
	
	until_next_step -= delta * value
	if until_next_step <= 0.0:
		until_next_step = step_delay
		footsteps.play()

func set_to_idle():
	enemy_hsm.change_active_state(idle)

func die():
	killed = true
	set_physics_process(false)
	#animation_tree.active = false
	#var animation_player: AnimationPlayer = $Ded/AnimationPlayer
	set_to_idle()
	var tween := create_tween()
	tween.tween_property(animation_tree, "parameters/fallen/blend_amount", 1.0, 1.0)
	#animation_player.play("")
	detection.play()
	await tween.finished
	#await animation_player.animation_finished
	ObjectLink.map_manager.ambient.stop()
	DialogueBalloon.start(preload("res://Dialogue stuff/All_stuff.dialogue"), "win")
	await DialogueManager.dialogue_ended
	ObjectLink.player.win()


@export var door : Door_test
@onready var door_check: RayCast3D = $Door_check
func check_for_doors():
	if door != null:
		return
	if !door_check.is_colliding():
		#enable_collision()
		return
	var targ = door_check.get_collider()
	if targ is Door_test:
		if targ.opened:
			#disable_collision()
			return
		door = targ
		enemy_hsm.change_active_state(door_break_bt)

func disable_collision():
	if collision_layer == 0:
		return
	collision_layer = 0
	collision_mask = 0

func enable_collision():
	if collision_layer == 1:
		return
	collision_layer = 1
	collision_mask = 1


#
