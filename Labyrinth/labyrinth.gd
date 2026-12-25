extends Node3D

class_name Labyrinth

@export var cell : PackedScene
var entry_v : Vector2i
var map : Labyrinth_map
@export var noise := FastNoiseLite.new()
@export var cell_size : float = 1.5
@export var max_height : float = 4.0
var size : Vector2i

@export var teleport_position : Vector3
var cells : Dictionary[Vector2i, Cell_mk4] = {}
var flat_zones : Dictionary[Vector3, float] = {}
var three_hollow_cells : Array[Vector2i] = []
var neighbours_side : Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
	Vector2i(0, -1)
]
var corners : Array[Vector2i] = [
	Vector2i.ZERO,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.RIGHT + Vector2i.DOWN
]

@onready var nav: NavigationRegion3D = $NavigationRegion3D

@onready var entrance: Node3D = $Entrance
@onready var skeleton: Node3D = $Entrance/skeleton33
@onready var cell_holder: Node3D = $cell_holder
var patrol_targets : Array[Node3D] = []

func prep(e_v : Vector2i, _map : Labyrinth_map, _flat_zones : Dictionary[Vector2i, float]):
	entry_v = e_v
	map = _map
	#noise.frequency = 0.01
	noise.seed = randi()
	var i := 0
	for v in _flat_zones:
		if i not in [0,1]:#_flat_zones.size()-1
			i += 1
			continue
		var v3 := vec2_to_vec3_pos(v)
		flat_zones[v3] = _flat_zones[v]
		i += 1

func start():
	var hardness : Dictionary[Vector2i, float] = map.get_hardness()
	size = map.get_size()
	calculate_patrol_targets()
	teleport_position = vec2_to_vec3_pos(entry_v + Vector2i(1, 0)) + global_position + Vector3(0, 0.125, 0)
	entrance.global_position = teleport_position
	
	for x in size.x:
		for y in size.y:
			var corner_hardness : Dictionary[Vector2i, float] = {}
			var count : int = 0
			for corner in corners:
				corner_hardness[corner*2 + Vector2i(-1,-1)] = hardness[Vector2i(x,y) + corner]
				if corner_hardness[corner*2 + Vector2i(-1,-1)] > 0:
					count += 1
			if count > 0 and count != 3:
				var cell_s : Cell_mk4 = cell.instantiate()
				cell_holder.add_child(cell_s)
				cells[Vector2i(x, y)] = cell_s
				cell_s.name = str(Vector2i(x, y))
				cell_s.position = Vector3(cell_size * x, 0, cell_size * y)
				await cell_s.make_mesh(corner_hardness, count, max_height, cell_size, 4)
				await get_tree().process_frame
			elif count == 3:
				three_hollow_cells.append(Vector2i(x, y))
	
	for v in three_hollow_cells:
		var corner_hardness : Dictionary[Vector2i, float] = {}
		for corner in corners:
				corner_hardness[corner*2 + Vector2i(-1,-1)] = hardness[v + corner]
		var cell_s : Cell_mk4 = cell.instantiate()
		cell_holder.add_child(cell_s)
		cells[Vector2i(v.x, v.y)] = cell_s
		cell_s.name = str(Vector2i(v.x, v.y))
		cell_s.position = Vector3(cell_size * v.x, 0, cell_size * v.y)
		var neib : Dictionary[Vector2i, Cell_mk4] = {}
		for vv in neighbours_side:
			if cells.has(v+vv):
				if cells[v+vv].mesh_changed:
					neib[vv] = cells[v+vv]
		await cell_s.make_mesh(corner_hardness, 3, max_height, cell_size, 4, neib)
		await get_tree().process_frame
	
	for cell_s : Cell_mk4 in cells.values():
		if cell_s == cells.values()[0]:
			await cell_s.add_elevation(noise, 3, flat_zones)
			continue
		await cell_s.add_elevation(noise, 3, flat_zones)
		await get_tree().process_frame
	
	
	nav.bake_navigation_mesh()
	print("labirinth finished")
	await find_explorer_place()
	await move_altars()
	#await place_arrows()
	#ObjectLink.player.global_position = teleport_position

func vec2_to_vec3_pos(v : Vector2) -> Vector3:
	return Vector3((v.x - 0.5) * cell_size, 0, (v.y - 0.5) * cell_size)

var ded : Enemy
func activate(_ded : Enemy):
	ded = _ded
	entrance.show()
	ObjectLink.patrol_targets = patrol_targets
	ObjectLink.map_manager.patrol_nodes = patrol_targets
	for child in entrance.get_children():
		child.set_physics_process(true)
	ded.reparent(self)
	ded.position = patrol_targets[1].position
	ded.patrol_targets = patrol_targets
	ObjectLink.map_manager.ambient.stop()
	ObjectLink.map_manager.ambient.stream = preload("uid://djlwcpsrvl0pn")
	ObjectLink.map_manager.ambient.play()
	var player : Player = ObjectLink.player
	player.walk_speed = 2.0
	player.sprint_speed = 6.0
	player.crouch_speed = 1.0
	
	ded.get_closest = true
	await get_tree().create_timer(30).timeout
	ded.set_physics_process(true)
	ded.walk_speed = 3
	ded.sprint_speed = 8
	ded.stun_time = 5.0
	ded.energy_cost = 2.0
	ObjectLink.map_manager.bell.play()

func calculate_patrol_targets():
	patrol_targets = []
	for room in map.rooms:
		var pos : Vector3 = vec2_to_vec3_pos(room.center)
		var node := Node3D.new()
		add_child(node)
		node.position = pos
		patrol_targets.append(node)

func find_explorer_place():
	var room : Room_Data = map.rooms[0]
	var possible_cells := room.get_cell_border()
	var center : Vector2i = room.center
	
	for v in [Vector2i.RIGHT, Vector2i.RIGHT * 2, Vector2i.RIGHT * 3, 
		Vector2i.RIGHT * 4, Vector2i.RIGHT * 5, Vector2i.RIGHT * 6,\
		Vector2i.RIGHT * 2 + Vector2i.UP, Vector2i.RIGHT * 2 + Vector2i.DOWN,\
		Vector2i.RIGHT * 3 + Vector2i.UP, Vector2i.RIGHT * 3 + Vector2i.DOWN,\
		Vector2i.RIGHT * 4 + Vector2i.UP, Vector2i.RIGHT * 4 + Vector2i.DOWN,\
		Vector2i.RIGHT * 5 + Vector2i.UP, Vector2i.RIGHT * 5 + Vector2i.DOWN,
		Vector2i.RIGHT * 6 + Vector2i.UP, Vector2i.RIGHT * 6 + Vector2i.DOWN]:
			possible_cells.erase(center + v)
	
	var selected_cell : Vector2i
	while true:
		selected_cell = possible_cells.pick_random()
		var cell_mk4 := cells[selected_cell]
		if cell_mk4.walls.size() in [0, 2]:
			possible_cells.erase(selected_cell)
			continue
		if cell_mk4.walls[0].dec_l < 1.0:
			possible_cells.erase(selected_cell)
			continue
		break
	
	var _cell := cells[selected_cell]
	var wall : Labyrinth_Wall = _cell.walls[0]
	var pos := wall.decal_pos
	var dir := wall.dir
	
	var angle : float = Vector2.RIGHT.angle_to(dir)
	
	var node : Node3D = $Explorer
	node.reparent(_cell)
	node.position = pos
	node.rotate_y(-angle)
	
	wall.draw_decal(load("uid://vanhee2tvofe"))

func move_altars():
	var a := AStarGrid2D.new()
	a.region = Rect2i(0,0,map.lab_size.x,map.lab_size.y)
	a.cell_size = Vector2i(1,1)
	a.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	a.update()
	for v in map.nodes_hardness:
		if map.nodes_hardness[v] <= 0:
			a.set_point_solid(v, true)
		else:
			a.set_point_solid(v, false)
	a.update()
	
	var altar_positions : Array[Vector2i] = [map.rooms[0].center]
	var altars : Array[Altar] = []
	for alt in $Altars.get_children():
		altars.append(alt)
		var dist : Dictionary[Vector2i, Dictionary] = {}
		for pos in altar_positions:
			dist[pos] = {}
			for room in map.rooms:
				if room.center in altar_positions:
					continue
				var path := a.get_id_path(pos, room.center)
				dist[pos][room.center] = path.size()
		
		var selected_cell : Vector2i
		var max_sum := 0
		for room in map.rooms:
			if room.center in altar_positions:
				continue
			var sum_dist := 0
			for pos in altar_positions:
				sum_dist += dist[pos][room.center]
			
			if sum_dist > max_sum:
				max_sum = sum_dist
				selected_cell = room.center
		
		altar_positions.append(selected_cell)
	
	for i in altar_positions.size()-1:
		var altar := altars[i]
		altar_cells.append(altar_positions[i+1])
		altar.global_position = cells[altar_positions[i+1]].global_position
		altar.global_position.y += cells[altar_positions[i+1]].cell_height

var altar_cells : Array[Vector2i] = []

func place_arrows():
	for room in map.rooms:
		if room.center in altar_cells:
			continue
		var pos_cells := room.get_cell_border()
		var exits := room.get_exits()
		neighbours_side.shuffle()
		for n_v in neighbours_side:
			if !pos_cells.has(n_v + exits[0]):
				continue
			var _cell : Cell_mk4 = cells[n_v + exits[0]]
			if _cell.walls.is_empty():
				continue
			var dir : Vector2 = - n_v
			var wall_dir := _cell.walls[0].dir
			print(exits[0])
			print(n_v + exits[0])
			print(dir)
			print(wall_dir)
			print(dir.angle_to(wall_dir))
			print()
			break







#
