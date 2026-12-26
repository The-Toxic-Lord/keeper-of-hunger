@tool extends Item_scene

class_name Rifle

@export var charges := 5
@onready var trail_start: Node3D = $Trail_start

var trail_scene : PackedScene
func _ready() -> void:
	super()
	trail_scene = load("res://Items/Item_scene/rifle_trail.tscn")
	if Engine.is_editor_hint():
		return
	if item_data.loaded:
		return
	item_data.charge = charges
	item_data.loaded = true

var shooting := false
func activate():
	if charges == 0 or shooting or reloading:
		return
	shooting = true
	super()
	charges -= 1
	item_data.charge = charges
	var ray_pos := Node3D.new()
	var player : Player = ObjectLink.player
	player.camera.add_child(ray_pos)
	ray_pos.position = Vector3(0, 0, -100)
	var query := PhysicsRayQueryParameters3D.create(player.camera.global_position, ray_pos.global_position)
	query.collision_mask = 33
	query.collide_with_areas = true
	var space_state = ObjectLink.map_manager.get_world_3d().direct_space_state
	var result = space_state.intersect_ray(query)
	ray_pos.queue_free()
	if !result.has("collider"):
		return
	if result["collider"] is Hit_box or result["collider"] is Altar:
		result["collider"].hit()
	#elif result["collider"] is Win:
	#	result["collider"].start()
	
	var shot_trail: GPUTrail3D = trail_scene.instantiate()
	ObjectLink.map_manager.add_child(shot_trail)
	shot_trail.global_position = trail_start.global_position
	shot_trail.scale = Vector3(0.05, 0.05, 0.05)
	await get_tree().physics_frame
	var shot_tween := create_tween()
	shot_tween.tween_property(shot_trail, "global_position", result["position"], 0.1)
	shot_tween.tween_callback(shot_trail.queue_free)
	
	var tween := create_tween()
	var pre_deg := rotation_degrees
	tween.tween_property(self, "rotation_degrees", rotation_degrees + Vector3(0,0,40), 0.1)
	tween.tween_property(self, "rotation_degrees", pre_deg, 0.5)
	await tween.finished
	shooting = false

@onready var reload_player: AudioStreamPlayer3D = $reload
@onready var charger: MeshInstance3D = $hunting_rifle/Charger
var reloading := false
func reload(value := 5, drop_remaining := true):
	reloading = true
	reload_player.stream = preload("uid://crl0fukbcilbr")
	reload_player.play()
	
	var tween := create_tween()
	tween.set_parallel()
	tween.tween_property(self, "rotation_degrees", rotation_degrees + Vector3(0,0,30), 0.25)
	tween.tween_property(charger, "position", charger.position + Vector3(0, -0.01, 0), 0.25)
	await get_tree().create_timer(0.8).timeout
	
	tween = create_tween()
	tween.tween_property(self, "rotation_degrees", rotation_degrees - Vector3(0,0,30), 0.25)
	tween.tween_property(charger, "position", charger.position + Vector3(0, 0.01, 0), 0.25)
	await tween.finished
	
	if drop_remaining:
		charges = value
	else:
		charges += value
	reloading = false


func write_data():
	item_data.charge = charges

func load_data():
	charges = item_data.charge as int

#
