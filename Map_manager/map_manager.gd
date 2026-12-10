@tool extends Node3D

class_name Map_manager

@export var player : Player

@onready var map_holder: Map_holder = %map_holder
@onready var fence_holder: Node3D = %Fence_holder
@onready var street_holder: Node3D = %Street_holder
@onready var navigation_meshes: Node3D = %Navigation_meshes


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	ObjectLink.map_manager = self
	
	move_poles_collisions()
	
	load_main_streets()
	load_side_streets()
	await load_fences()
	
	#connect_cables
	#await connect_with_cable($Node3D2.position, $Node3D3.position)
	await %Weather_manager.get_objects_links()
	%Weather_manager.set_set("strong")
	
	var transformer: StaticBody3D = $Transformer
	for switch : Switch in transformer.switch_array:
		switch.send()

@export var fences_data : Array[Fence_data] = []
@export var fence_gen : PackedScene

@export var fence_data_preset : Dictionary[Vector2i, Fence_data] = {}
func load_fences():
	for plot_holder in map_holder.plot_holders:
		for child : Node3D in plot_holder.get_children():
			var v : Vector2i = Vector2i(child.name.substr(1,1).to_int(), child.name.substr(4,1).to_int())
			var fence_data : Fence_data
			if fence_data_preset.has(v):
				if !fence_data_preset[v]:
					continue
				fence_data = fence_data_preset[v]
			else:
				fence_data = fences_data.pick_random()
			var new_fence : Fence_generator = fence_gen.duplicate(true).instantiate()
			new_fence.debug = false
			fence_holder.add_child(new_fence)
			new_fence.global_position = child.global_position
			await get_tree().process_frame
			new_fence.name = child.name
			new_fence.start(fence_data)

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
	for pole in %Pole_holder.get_children():
		if pole is Pole:
			var col : CollisionShape3D = pole.get_collision()
			col.reparent(%Poles_body)
	for pole in %Just_poles.get_children():
		if pole is Pole:
			var col : CollisionShape3D = pole.get_collision()
			col.reparent(%Poles_body)









#
