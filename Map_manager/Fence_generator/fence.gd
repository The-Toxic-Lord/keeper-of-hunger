@tool extends Node3D

class_name Fence_generator

@export_tool_button("redraw") var bt = make_multi

@onready var multi_mesh_instance_3d: MultiMeshInstance3D = $MultiMeshInstance3D

@export var mesh : Mesh
@export var mesh_length := 2.0
@export var plot_size := Vector2(30, 40)
@export var plot_offset := Vector2(0, 0)
@export var skip_sides : Array[int] = []

@export var gate_nodes : Array[Area3D] = []
@onready var pos_node: Node3D = %node_pos
@onready var node_pose_shape: CollisionShape3D = %Node_pose_shape

var fence_finished := false

@export var debug := false
func _ready() -> void:
	var multi := MultiMeshInstance3D.new()
	add_child(multi)
	if debug:
		start(gate_data)
	elif !Engine.is_editor_hint():
		$Camera3D.queue_free()

func start(_gate_data : Fence_data = null) -> void:
	if _gate_data:
		await set_data(_gate_data)
	else:
		await set_data(Fence_data.new())
	await get_tree().process_frame
	gate_nodes = []
	for child in %Gates_holder.get_children():
		gate_nodes.append(child)
	await make_multi()
	fence_finished = true
	 
	if _gate_data.pole_mesh:
		make_multi_poles(_gate_data.pole_mesh)

@export var mesh_collision := Vector3(2, 2, 0.05)
@onready var fence_collision: StaticBody3D = %Fence_collision

@export_tool_button("load_gates") var gate_load_bt = set_data
func set_data(_gate_data : Fence_data = gate_data):
	var multimesh : MultiMesh = multi_mesh_instance_3d.multimesh
	multimesh.mesh = _gate_data.mesh
	for child : Area3D in %Gates_holder.get_children():
		if Engine.is_editor_hint():
			break
		child.queue_free()
	for i in _gate_data.gates_pos.size():
		await make_gate_node(_gate_data.gates_pos[i], _gate_data.gates_size[i], _gate_data.gates_q[i])
	for prop_name in export_props:
		set(prop_name, _gate_data.get(prop_name))

var export_props : Array[String] = [
	"mesh", "mesh_length", "plot_offset", "plot_size", "mesh_collision", "skip_sides"
]
@export_tool_button("bake_gates") var gate_bt = bake_data
@export var gate_data : Fence_data
func bake_data():
	gate_data = Fence_data.new()
	for child : Area3D in %Gates_holder.get_children():
		gate_data.gates_pos.append(child.position)
		var gate_shape_col : CollisionShape3D = child.get_child(0)
		gate_data.gates_size.append(gate_shape_col.shape.size)
		gate_data.gates_q.append(child.quaternion)
	for prop_name in export_props:
		gate_data.set(prop_name, get(prop_name))

func make_multi():
	var multimesh : MultiMesh = multi_mesh_instance_3d.multimesh
	multimesh.instance_count = 0
	await get_tree().process_frame
	var area : Rect2 = Rect2(plot_size / 2 - plot_size + plot_offset, plot_size)
	
	node_pose_shape.shape.size.x = mesh_length
	
	var transforms : Array[Transform3D] = []
	
	for i in 4:
		if skip_sides.has(i):
			continue
		transforms.append_array(await make_wall(i, area))
	
	multimesh.instance_count = transforms.size()
	for id in transforms.size():
		multimesh.set_instance_transform(id, transforms[id])
	
	if !Engine.is_editor_hint():
		%Gates_holder.queue_free()
		pos_node.queue_free()

func make_wall(wall_id : int, area : Rect2) -> Array[Transform3D]:
	var transforms : Array[Transform3D] = []
	var wall_range : Array
	match wall_id:
		0:
			wall_range = range(area.position.x + mesh_length / 2, area.position.x + area.size.x, mesh_length)
			pos_node.rotation.y = 0
		1:
			wall_range = range(area.position.x + mesh_length / 2, area.position.x + area.size.x, mesh_length)
			pos_node.rotation.y = PI
		2:
			wall_range = range(area.position.y + mesh_length / 2, area.position.y + area.size.y, mesh_length)
			pos_node.rotation.y = PI/2
		3:
			wall_range = range(area.position.y + mesh_length / 2, area.position.y + area.size.y, mesh_length)
			pos_node.rotation.y = -PI/2
	var missed_id : Array[int] = []
	var id := 0
	for i in wall_range:
		var pos : Vector3
		match wall_id:
			0:
				pos = Vector3(i, 0, plot_size.y / 2 + plot_offset.y)
			1:
				pos = Vector3(i, 0, -plot_size.y / 2 + plot_offset.y)
			2:
				pos = Vector3(plot_size.x / 2 + plot_offset.x, 0, i)
			3:
				pos = Vector3(-plot_size.x / 2 + plot_offset.x, 0, i)
		pos_node.position = pos
		await get_tree().physics_frame
		if check_gate_node():
			transforms.append(pos_node.transform)
		else:
			missed_id.append(id)
		id += 1
	if wall_range.size() == transforms.size():
		match wall_id:
			0:
				make_solid_wall(Vector3(plot_offset.x, 0, plot_size.y / 2.0 + plot_offset.y), wall_range.size())
			1:
				make_solid_wall(Vector3(plot_offset.x, 0, -plot_size.y / 2.0 + plot_offset.y), wall_range.size())
			2:
				make_solid_wall(Vector3(plot_size.x / 2.0 + plot_offset.x, 0, plot_offset.y), wall_range.size(), true)
			3:
				make_solid_wall(Vector3(-plot_size.x / 2.0 + plot_offset.x, 0, plot_offset.y), wall_range.size(), true)
	else:
		for transf in transforms:
			var col := get_new_collision()
			match  wall_id:
				0, 1:
					col.shape.size = mesh_collision
				2, 3:
					col.shape.size = Vector3(mesh_collision.z, mesh_collision.y, mesh_collision.x)
			col.position = transf.origin
			col.position.y += mesh_collision.y / 2.0
	return transforms

func check_gate_node() -> bool:
	if gate_nodes.is_empty():
		return true
	for gate in gate_nodes:
		var bod := gate.get_overlapping_bodies()
		if bod.size() != 0:
			if bod.has(pos_node.get_child(0)):
				return false
	return true

func make_solid_wall(wall_pos : Vector3, mesh_num : int, turned := false):
	var coll_shape := get_new_collision()
	if !turned:
		coll_shape.shape.size = mesh_collision
	else:
		coll_shape.shape.size = Vector3(mesh_collision.z, mesh_collision.y, mesh_collision.x)
	if !turned:
		coll_shape.shape.size.x *= mesh_num
	else:
		coll_shape.shape.size.z *= mesh_num
	coll_shape.position = wall_pos
	coll_shape.position.y += mesh_collision.y / 2.0

func get_new_collision() -> CollisionShape3D:
	var coll_shape := CollisionShape3D.new()
	coll_shape.shape = BoxShape3D.new()
	coll_shape.shape.size = Vector3.ZERO
	fence_collision.add_child(coll_shape)
	return coll_shape

func make_gate_node(pos : Vector3, size : Vector3, q : Quaternion):
	var gate_node := Area3D.new()
	%Gates_holder.add_child(gate_node)
	gate_node.collision_layer = 2
	gate_node.collision_mask = 2
	var gate_col := CollisionShape3D.new()
	gate_node.add_child(gate_col)
	gate_col.shape = BoxShape3D.new()
	gate_node.position = pos
	gate_col.shape.size = size
	gate_node.quaternion = q

func make_multi_poles(pole_mesh : Mesh):
	var multi := MultiMeshInstance3D.new()
	add_child(multi)
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = pole_mesh
	multi.multimesh = multimesh
	
	var fence_multimesh : MultiMesh = multi_mesh_instance_3d.multimesh
	
	var pos : Array[Vector3] = []
	for i in fence_multimesh.instance_count:
		var fence_tr : Transform3D = fence_multimesh.get_instance_transform(i)
		pos_node.transform = fence_tr
		var fence_pos := fence_tr.origin
		var pole_pos := fence_pos + Vector3(mesh_length/2, 0, 0).rotated(Vector3.UP, pos_node.rotation.y)
		if !pos.has(pole_pos):
			pos.append(pole_pos)
		pole_pos = fence_pos - Vector3(mesh_length/2, 0, 0).rotated(Vector3.UP, pos_node.rotation.y)
		if !pos.has(pole_pos):
			pos.append(pole_pos)
	multimesh.instance_count = pos.size()
	for i in pos.size():
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos[i]))

@export_tool_button("cut_children") var cut_bt = cut_children
func cut_children():
	var children : Array[Node] = %Gates_holder.get_children()
	if children.size() == 1:
		return
	for i in children.size():
		if i == 0:
			continue
		children[i].queue_free()







#
