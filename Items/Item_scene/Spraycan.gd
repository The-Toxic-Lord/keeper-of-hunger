@tool extends Item_scene

class_name Spraycan

@export var discharge_speed := 1.0
@export var energy := 100.0
var ray : RayCast3D

func _ready() -> void:
	super()
	set_physics_process(false)
	if Engine.is_editor_hint():
		return
	ray = ObjectLink.player.interact_check
	if item_data.loaded:
		return
	item_data.charge = energy
	item_data.rate = discharge_speed
	item_data.loaded = true

func write_data():
	item_data.charge = energy
	item_data.rate = discharge_speed

func load_data():
	energy = item_data.charge
	discharge_speed = item_data.rate

@onready var animation_player: AnimationPlayer = $Spraycan/AnimationPlayer

func activate():
	super()
	animation_player.play("Start")
	set_physics_process(true)
	var hand := get_hand()
	match hand:
		ObjectLink.hand_right:
			event_check = "hand_right"
		ObjectLink.hand_left:
			event_check = "hand_left"

var event_check : String = ""
func _input(event: InputEvent) -> void:
	if event_check == "":
		return
	if event.is_action_released(event_check):
		sfx_player.stop()
		animation_player.play("Stop")
		set_physics_process(false)
		event_check = ""

func _physics_process(_delta: float) -> void:
	
	var targ = ray.get_collider()
	if targ == null:
		return
	
	#var player := ObjectLink.player
	#var query := PhysicsRayQueryParameters3D.create(player.camera.global_position,\
	# player.camera.project_ray_normal(get_viewport().get_visible_rect().size * 0.5) * 100)
	#query.collision_mask = 1
	#var space_state = ObjectLink.map_manager.get_world_3d().direct_space_state
	#var result := space_state.intersect_ray(query)
	#if !result.has("collider"):
	#	return
	#var targ = result["collider"]
	#print(result)
	#if targ is not Decal_test:
	#	make_decal(result["position"], result["normal"])
	#	return
	#
	#query.collision_mask = 1
	#var result_2 := space_state.intersect_ray(query)
	#
	#if !result_2.has("collider"):
	#	return
	
	if targ is Labyrinth_Wall:
		targ.draw_spray(ray.get_collision_point())

#func make_decal(collision_point, normal):
#	var decal : Decal_test = preload("uid://bt4kb67gkiq2k").duplicate(true).instantiate()
#	await decal.ready
#	ObjectLink.map_manager.add_child(decal)
#	decal.global_position = collision_point
#	decal.look_at(collision_point + normal, Vector3.UP)
#	decal.rotate_object_local(Vector3.RIGHT, PI / 2.0)




#
