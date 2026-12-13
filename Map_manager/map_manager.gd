@tool extends Node3D

class_name Map_manager

@export var player : Player

@onready var map_holder: Map_holder = %map_holder
@onready var fence_holder: Node3D = %Fence_holder
@onready var street_holder: Node3D = %Street_holder
@onready var navigation_meshes: Node3D = %Navigation_meshes
@onready var pole_holder: Node3D = %Pole_holder
@onready var weather_manager: Weather_manager = %Weather_manager


@export var patrol_nodes : Array[Node3D] = []

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	for child in $Patrol_nodes.get_children():
		patrol_nodes.append(child)
	
	ObjectLink.map_manager = self
	
	move_poles_collisions()
	await load_story_plots()
	
	await load_empty_plots()
	load_main_streets()
	load_side_streets()
	await load_fences()
	await connect_power_to_plots()
	
	for c_l in cab_l:
		c_l.start()
	
	await populate_plots()
	
	await %Weather_manager.get_objects_links()
	
	var transformer: StaticBody3D = $Transformer
	for switch : Switch in transformer.switch_array:
		switch.send()
	
	await set_plot_num()
	
	for fence in fences:
		if fence.fence_finished:
			continue
		while !fence.fence_finished:
			await get_tree().physics_frame
	
	await get_tree().physics_frame
	weather_manager.start()
	
	await ObjectLink.player_ui.deblind()
	
	match player.save.deaths_num:
		0:
			DialogueBalloon.start(load("uid://bdydfhb7rxvsh"), "first_time")
		1:
			DialogueBalloon.start(load("uid://bdydfhb7rxvsh"), "second_time")
		_:
			DialogueBalloon.start(load("uid://bdydfhb7rxvsh"), "more_time")

@export var fences_data : Array[Fence_data] = []
@export var fence_gen : PackedScene

func load_fences():
	for plot_holder in map_holder.plot_holders:
		for child : Node3D in plot_holder.get_children():
			if child.get_child(0) is not Plot:
				continue
			var plot : Plot = child.get_child(0)
			if !plot.has_fence:
				continue
			var fence_data : Fence_data
			if plot.fence == null:
				fence_data = fences_data.pick_random()
			else:
				fence_data = plot.fence
			var new_fence : Fence_generator = fence_gen.duplicate(true).instantiate()
			new_fence.debug = false
			plot.add_child(new_fence)
			new_fence.global_position = child.global_position
			await get_tree().process_frame
			new_fence.name = child.name
			new_fence.start(fence_data)
			fences.append(new_fence)

var fences : Array[Fence_generator] = []

func load_main_streets():
	var count := 0
	var pos : Array[Transform3D] = []
	for street in map_holder.main_street_holders:
		for child : Node3D in street.get_children():
			count += 1
			var street_node : Node3D = preload("res://Map_manager/Street/main_street_collision.tscn").duplicate(true).instantiate()
			street_holder.add_child(street_node)
			street_node.global_position = child.global_position
			for col in street_node.get_children():
				if col is CollisionShape3D:
					col.reparent(street_holder)
				elif col is NavigationRegion3D:
					col.reparent(navigation_meshes)
			street_node.position.y += 0.5
			pos.append(street_node.transform)
			street_node.queue_free()
	var main_street_multimesh: MultiMeshInstance3D = %main_street_multimesh
	main_street_multimesh.multimesh.instance_count = count
	for i in count:
		main_street_multimesh.multimesh.set_instance_transform(i, pos[i])

func load_side_streets():
	var count := 0
	var pos : Array[Transform3D] = []
	for street in map_holder.side_street_holders:
		for child : Node3D in street.get_children():
			count += 1
			var street_node : Node3D = preload("res://Map_manager/Street/side_streen_collision.tscn").duplicate(true).instantiate()
			street_holder.add_child(street_node)
			street_node.global_position = child.global_position
			for col in street_node.get_children():
				if col is CollisionShape3D:
					col.reparent(street_holder)
				elif col is NavigationRegion3D:
					col.reparent(navigation_meshes)
			street_node.position.y += 0.5
			pos.append(street_node.transform)
			street_node.queue_free()
	var side_street_multimesh: MultiMeshInstance3D = %side_street_multimesh
	side_street_multimesh.multimesh.instance_count = count
	for i in count:
		side_street_multimesh.multimesh.set_instance_transform(i, pos[i])

@onready var main_fence: StaticBody3D = %main_fence
@onready var main_fence_multi: MultiMeshInstance3D = %main_fence_multimesh
@onready var main_fence_poles_multi: MultiMeshInstance3D = %main_fence_poles_multimesh

@export_tool_button("draw") var bt = draw_map

@export var targ : Node3D
func draw_map():
	#var chi := targ.get_children()
	#var id := 0
	#for y in 2:
		#for x in 6:
			#var v := Vector2i(x, y+6)
			#chi[id].name = str(v)
			#id += 1
	load_main_streets()
	load_side_streets()
	draw_main_fence()

func draw_main_fence():
	var fence_path: Node3D = %Fence_path
	var transforms : Array[Transform3D] = []
	var node_pos := Node3D.new()
	add_child(node_pos)
	node_pos.rotation.y -= PI/2
	for i in fence_path.get_children().size():
		if i == fence_path.get_children().size()-1:
			break
		var node_1 : Node3D = fence_path.get_child(i)
		var node_2 : Node3D = fence_path.get_child(i+1)
		var dir : Vector3 = node_2.global_position - node_1.global_position
		var step : Vector3 = dir.normalized() * 4
		node_pos.global_position = node_1.global_position + step / 2
		@warning_ignore("narrowing_conversion")
		for ii in absi(dir[abs(dir).max_axis_index()]/4):
			transforms.append(node_pos.transform)
			node_pos.global_position += step
		node_pos.rotation.y -= PI/2
	
	%main_fence_multimesh.multimesh.instance_count = transforms.size()
	for i in transforms.size():
		%main_fence_multimesh.multimesh.set_instance_transform(i, transforms[i])
	
	transforms.clear()
	node_pos.rotation.y = 0
	
	for i in fence_path.get_children().size():
		if i == fence_path.get_children().size()-1:
			break
		var node_1 : Node3D = fence_path.get_child(i)
		var node_2 : Node3D = fence_path.get_child(i+1)
		var dir : Vector3 = node_2.global_position - node_1.global_position
		var step : Vector3 = dir.normalized() * 4
		node_pos.global_position = node_1.global_position
		@warning_ignore("narrowing_conversion")
		for ii in absi(dir[abs(dir).max_axis_index()]/4) + 1:
			transforms.append(node_pos.transform)
			node_pos.global_position += step
	
	%main_fence_poles_multimesh.multimesh.instance_count = transforms.size()
	for i in transforms.size():
		%main_fence_poles_multimesh.multimesh.set_instance_transform(i, transforms[i])

func connect_with_cable(pos_1 : Vector3, pos_2 : Vector3):	
	var pack : PackedScene = load("uid://m11na0upqcbd")
	var cable : Cable = pack.instantiate()
	%Cables.add_child(cable)
	var leng : float = (pos_1 - pos_2).length() / 2
	cable.scale = Vector3(1,1,leng)
	var dir : Vector3 = pos_1 - pos_2
	var pos : Vector3 = pos_2 + dir / 2
	cable.global_position = pos
	cable.look_at(pos_1)
	cable.x_alligned = false

func move_poles_collisions():
	for pole in pole_holder.get_children():
		if pole is Pole:
			var col : CollisionShape3D = pole.get_collision()
			col.reparent(%Poles_body)
	for pole in %Just_poles.get_children():
		if pole is Pole:
			var col : CollisionShape3D = pole.get_collision()
			col.reparent(%Poles_body)

func connect_power_to_plots():
	for node in map_holder.plot_holders:
		var targs = node.find_children("*", "Plot", true, false)
		for child : Plot in targs:
			if !child.power_connector:
				continue
			var pole : Pole = find_closest_pole(child.power_connector.global_position)
			if pole == null:
				continue
			connect_with_cable(child.power_connector.global_position, pole.cable_connector.global_position)

func find_closest_pole(pos : Vector3) -> Pole:
	var dist := 999999.0
	var pole : Pole
	for child : Node3D in pole_holder.find_children("*", "Pole"):
		if child.excluded:
			continue
		if (pos - child.cable_connector.global_position).length_squared() < dist:
			if !check_straight(pos, child.cable_connector.global_position):
				continue
			dist = (pos - child.cable_connector.global_position).length_squared()
			pole = child
	return pole

func check_straight(pos_1 : Vector3, pos_2 : Vector3):
	var query := PhysicsRayQueryParameters3D.create(pos_1, pos_2)
	query.collision_mask = 0x0001
	var space_state = ObjectLink.map_manager.get_world_3d().direct_space_state
	var result = space_state.intersect_ray(query)
	if result.has("collider"):
		return false
	return true

func populate_plots():
	for node in map_holder.plot_holders:
		var targs = node.find_children("*", "Plot", true, false)
		for child : Plot in targs:
			child.populate()

var tr_v := Vector2i(2, 3)
@export var empty_houses : Array[PackedScene] = []
func load_empty_plots():
	for node in map_holder.plot_holders:
		for node_pos in node.get_children():
			if node_pos.get_children().size() > 0:
				continue
			var home : Plot = empty_houses.pick_random().duplicate(true).instantiate()
			place_plot(home, node_pos)
			if node_pos.name == str(tr_v):
				home.fence = load("res://Map_manager/Fence_generator/Fence_datas/Transformer_plot.tres")

func place_plot(home : Plot, node_pos : Node3D):
	node_pos.add_child(home)
	var row : int = node_pos.name.substr(4,1).to_int()
	if row % 2 == 0:
		home.rotation.y = PI

@export var cab_l : Array[Cable_loader] = []

@export_file_path() var story_plots : Array[String] = []
func load_story_plots():
	var occupied : Array[String] = ["21"]
	var v := get_plot_v(occupied)
	var st : String = str(v.y * 6 + v.x + 1)
	
	var plot : Plot = spawn_plot_path(v, 0)
	plot.doors[0].keypad.keyword = st+st+st
	var st_gr : String = "Transformator_switch_"
	match v.y:
		0,1,2:
			st_gr += "2"
		3,4:
			st_gr += "1"
		5,6,7:
			st_gr += "3"
	
	plot.doors[0].add_to_group(st_gr)
	
	occupied.append(st)
	v = get_plot_v(occupied)
	st = str(v.y * 6 + v.x + 1)
	
	plot = spawn_plot_path(v, 1)


func get_plot_v(occupied : Array[String]) -> Vector2i:
	var x : int = randi_range(1, 5)
	var y : int = randi_range(2, 4)
	var v := Vector2i(x, y)
	var st : String = str(y * 6 + x + 1)
	
	while st.length() == 1 or st in occupied:
		x  = randi_range(1, 5)
		y  = randi_range(2, 4)
		v = Vector2i(x, y)
		st = str(y * 6 + x + 1)
	
	return v

func spawn_plot_path(v : Vector2i, id : int) -> Plot:
	for node in map_holder.plot_holders:
		for node_pos in node.get_children():
			if node_pos.name != str(v):
				continue
			var plot : Plot = load(story_plots[id]).instantiate()
			place_plot(plot, node_pos)
			return plot
	return null

@onready var ambient: AudioStreamPlayer = $Ambient
var enemies : Array[Enemy] = []

@export_file_path() var amb : Array[String] = []
@export var ambients : Dictionary[String, float] = {}
func _on_weather_manager_stage_change() -> void:
	var stage : int = weather_manager.prev_stage
	if stage == 0:
		return
	ambient.stop()
	$Bell.play()
	await $Bell.finished
	ambient.stream = load(amb[stage])
	ambient.volume_db = ambients[amb[stage]]
	ambient.play()
	match stage:
		2:
			for enemy in enemies:
				if enemy.initial_state != "frozen":
					enemy.start()
		3:
			for enemy in enemies:
				if enemy.name == "Ded":
					return
			var dist := 999999.0
			var node_pos : Node3D
			for node in patrol_nodes:
				var d : float = (player.global_position - node.global_position).length_squared()
				if d < dist and d > 800:
					dist = d
					node_pos = node
			spawn_ded(node_pos)

func spawn_ded(node_pos : Node3D):
	var ded : Enemy = preload("res://Enemies/Ded.tscn").instantiate()
	add_child(ded)
	ded.global_position = node_pos.global_position
	ded.start()
	ded.player_detected = true

func set_plot_num():
	for plot_holder in map_holder.plot_holders:
		for child : Node3D in plot_holder.get_children():
			if child.get_child(0) is not Plot:
				continue
			var plot : Plot = child.get_child(0)
			if plot.plot_num == null:
				continue
			var st := child.name
			var v : Vector2i = Vector2i(st.substr(1,1).to_int(),\
			 st.substr(4,1).to_int())
			var num : int = v.y * 6 + v.x + 1
			plot.plot_num.set_num(num)






#
