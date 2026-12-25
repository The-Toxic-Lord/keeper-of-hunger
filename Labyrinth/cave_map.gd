extends Node2D

class_name Cave_map

func start() -> void:
	await prepare()
	await generate_map()


var lab_size : Vector2i = Vector2i(80, 60)
var lab_rect : Rect2i
var lab_size_node : Vector2
var border : Array[Vector2i] = []
var entry_v : Vector2i
var exit_v : Vector2i
var rooms : Array[Room_Data] = []
var passable_cells : Array[Vector2i] = []
var flat_zones : Dictionary[Vector2i, float] = {}
var neighbors : Array[Vector2i] = [
	Vector2i.UP,
	Vector2i.UP + Vector2i.RIGHT,
	Vector2i.RIGHT,
	Vector2i.RIGHT + Vector2i.DOWN,
	Vector2i.DOWN,
	Vector2i.DOWN + Vector2i.LEFT,
	Vector2i.LEFT,
	Vector2i.LEFT + Vector2i.UP
]

var nodes_hardness : Dictionary[Vector2i, float] = {}
var nodes_connections : Dictionary[Vector2i, Array] = {}
var room_cells : Dictionary[Vector2i, Room_Data] = {}
var path_cells : Dictionary[Vector2i, Path_Data] = {}
var paths : Array[Path_Data] = []

@onready var labyrinth_map: Labyrinth_map = %Labyrinth_map

#func _ready() -> void:
#	await prepare()
#	await generate_map()
#	var node: map_drawer = $Node2D
#	node.start(self)

func prepare():
	lab_rect = Rect2i(Vector2i.ZERO, lab_size)
	lab_size_node = lab_size * 64
	for v in %Labyrinth_map.get_used_cells():
		if v.x == 0 or v.y == 0 or v.x == lab_size.x-1 or v.y == lab_size.y-1:
			border.append(v)

func generate_map():
	await make_noise_generation()
	await pick_entry_exit_points()
	
	var main_room_border : Array[Vector2i] = rooms[1].get_outer_border()
	for v in main_room_border:
		set_cell(v, -1)
	
	await make_main_path()
	
	var used_space : float
	var positive_nodes : Array[Vector2i] = get_positive_nodes()
	used_space = positive_nodes.size() as float / nodes_hardness.size()
	while used_space < 0.1:
		await make_more_rooms()
		positive_nodes = get_positive_nodes()
		used_space = positive_nodes.size() as float / nodes_hardness.size()
	
	await better_connect_rooms()
	
	room_cells.clear()
	for room_data in rooms:
		for cell in room_data.cells:
			if !room_cells.has(cell):
				room_cells[cell] = room_data
	
	path_cells.clear()
	for path_data in paths:
			for cell in path_data.path:
				if !path_cells.has(cell):
					path_cells[cell] = path_data
	
	if !check_map_standarts():
		nodes_connections.clear()
		nodes_hardness.clear()
		room_cells.clear()
		path_cells.clear()
		paths.clear()
		flat_zones.clear()
		border.clear()
		rooms.clear()
		passable_cells.clear()
		await prepare()
		await generate_map()
	var node: map_drawer = $Node2D
	node.start(self)

func make_noise_generation():
	var noise_map := FastNoiseLite.new()
	noise_map.seed = randi()
	noise_map.frequency = 0.2
	for x in lab_size.x:
		for z in lab_size.y:
			var v : Vector2i = Vector2i(x, z)
			nodes_hardness[v] = noise_map.get_noise_2d(x, z) / 2 - 0.5
			@warning_ignore("narrowing_conversion")
			var i : int = abs(nodes_hardness[v]) / 0.125
			%Labyrinth_map.set_cell(v, 0, Vector2i(i, 0))

func pick_entry_exit_points():
	var v : Vector2i = Vector2i(1, randi_range(int(lab_size.y * 0.3),int(lab_size.y * 0.7)))
	#var cell_size : int = %Labyrinth_map.tile_set.tile_size.x
	#%Entry_lb.position = Vector2(cell_size*1.5 + (cell_size-%Entry_lb.size.x)/2,cell_size*0.5+v.y*cell_size + (cell_size-%Entry_lb.size.y)/2)
	entry_v = v
	#%Entry_lb.show()
	make_room(v, 50, true, true)
	

	@warning_ignore("integer_division")
	v = Vector2i(int(lab_size.x * 0.75), 
	randi_range(int(lab_size.y * 0.3),int(lab_size.y * 0.7)))
	make_room(v, 30, true)
	#%Exit_lb.position = Vector2(cell_size*0.5+v.x*cell_size + (cell_size-%Exit_lb.size.x)/2,cell_size*0.5+v.y*cell_size + (cell_size-%Exit_lb.size.y)/2)
	exit_v = v

func make_room(cell : Vector2i, size : int, make_flat_zone := true, forse_main := false):
	var room : Array[Vector2i] = [cell]
	var border_cells : Array[Vector2i] = []
	var border_cells_weight : Dictionary[Vector2i, float] = {}
	var next_cell := cell
	var weight : float = 0.0
	@warning_ignore("integer_division")
	var max_dist : int = ceil(sqrt(size))/2 + 2
	while room.size() < size:
		for neib in neighbors:
			var temp_cell := neib + next_cell
			if border.has(temp_cell) or room.has(temp_cell) or border_cells.has(temp_cell):
				continue
			var dist := cell - temp_cell
			if abs(dist.x) < max_dist and abs(dist.y) < max_dist:
				border_cells_weight[temp_cell] = 1.0 / (cell - temp_cell).length()
				border_cells.append(temp_cell)
				weight += border_cells_weight[temp_cell]
		
		var rand := randf_range(0, weight)
		if border_cells_weight.size() == 0:
			break
		while rand > 0:
			next_cell = border_cells.pick_random()
			border_cells.erase(next_cell)
			rand -= border_cells_weight[next_cell]
		room.append(next_cell)
		weight -= border_cells_weight[next_cell]
		border_cells_weight.erase(next_cell)
		border_cells = border_cells_weight.keys().duplicate(true)
	
	if forse_main:
		for v in [Vector2i.RIGHT, Vector2i.RIGHT * 2, Vector2i.RIGHT * 3, 
		Vector2i.RIGHT * 4, Vector2i.RIGHT * 5, Vector2i.RIGHT * 6,\
		Vector2i.RIGHT * 2 + Vector2i.UP, Vector2i.RIGHT * 2 + Vector2i.DOWN,\
		Vector2i.RIGHT * 3 + Vector2i.UP, Vector2i.RIGHT * 3 + Vector2i.DOWN,\
		Vector2i.RIGHT * 4 + Vector2i.UP, Vector2i.RIGHT * 4 + Vector2i.DOWN,\
		Vector2i.RIGHT * 5 + Vector2i.UP, Vector2i.RIGHT * 5 + Vector2i.DOWN,
		Vector2i.RIGHT * 6 + Vector2i.UP, Vector2i.RIGHT * 6 + Vector2i.DOWN]:
			if room.has(v+cell):
				continue
			room.append(v+cell)
	
	var max_length : float = Vector2i(max_dist, max_dist).length() * 2
	var room_data := Room_Data.new()
	room_data.cells = room.duplicate()
	room_data.center = cell
	rooms.append(room_data)
	for v in room:
		set_cell(v, (max_length - (cell - v).length()) / max_length)
	set_cell(cell, 1.0)
	if make_flat_zone:
		flat_zones[cell] = max_length / 2 + 1
		if forse_main:
			flat_zones[cell] = max_length / 2 + 5

func set_cell(cell : Vector2i, value : float, player_input := false):
	nodes_hardness[cell] = clamp(value, -1.0, 1.0)
	if nodes_hardness[cell] == 0.0:
		nodes_hardness[cell] = -0.01
	var y : int = 0
	if value > 0:
		y = 1
		if !passable_cells.has(cell):
			passable_cells.append(cell)
	else:
		if !passable_cells.has(cell):
			passable_cells.erase(cell)
	var i : int = abs(nodes_hardness[cell]) / 0.125 - 1
	%Labyrinth_map.set_cell(cell, 0, Vector2i(i, y))
	if player_input:
		await update_node_connections(cell)
		await analyze_node_position(cell)
	await get_tree().process_frame

func update_node_connections(node : Vector2i):
	if nodes_connections.has(node) and nodes_hardness[node] > 0:
		return
	if !nodes_connections.has(node) and nodes_hardness[node] <= 0:
		return
	var add := true
	if nodes_hardness[node] <= 0:
		add = false
	if add:
		nodes_connections[node] = []
		for v in neighbors:
			var cell : Vector2i = node + v
			if !nodes_connections.has(cell):
				continue
			nodes_connections[cell].append(node)
			nodes_connections[node].append(cell)
	else:
		for cell in nodes_connections[node]:
			nodes_connections[cell].erase(node)
		nodes_connections.erase(node)

func analyze_node_position(node : Vector2i):
	if !nodes_connections.has(node):
		return
	# add removal handle
	
	if room_cells.has(node):
		return
	if path_cells.has(node):
		return
	var rooms_count : Dictionary[Room_Data, int] = {}
	var paths_count : Dictionary[Path_Data, int] = {}
	for cell in nodes_connections[node]:
		if room_cells.has(cell):
			if !rooms_count.has(room_cells[cell]):
				rooms_count[room_cells[cell]] = 1
			else:
				rooms_count[room_cells[cell]] += 1
		if path_cells.has(cell):
			if !paths_count.has(path_cells[cell]):
				paths_count[path_cells[cell]] = 1
			else:
				paths_count[path_cells[cell]] += 1
	var room_count_sum : int = 0
	for i in rooms_count.values():
		room_count_sum += i
	var path_count_sum : int = 0
	for i in paths_count.values():
		path_count_sum += i
	if path_count_sum == 0:
		if room_count_sum == 1:
			# this works when node added next to room with 1 connection and no paths
			# result : new path
			print("cell added to path method 0")
			var path := Path_Data.new()
			path.path = [node]
			path.connected_rooms.append(rooms_count.keys()[0])
			rooms_count.keys()[0].connected_paths.append(path)
			path_cells[node] = path
			paths.append(path)
		else:
			# this works when node added next to room with more than 1 connection or between multiple rooms
			# result : room with most connections to node is expanded into it
			print("cell added to room method 0")
			var room : Room_Data = rooms_count.keys()[0]
			for r in rooms_count:
				if rooms_count[room] < rooms_count[r]:
					room = r
			room_cells[node] = room
			room.cells.append(node)
			return
	else:
		if room_count_sum > 0:
			# this works when node added next to room and path
			# result : room expanded, path shrinks
			print("cell added to room method 1")
			var room : Room_Data = rooms_count.keys()[0]
			room_cells[node] = room
			room.cells.append(node)
			for path : Path_Data in paths_count.keys():
				if !room.connected_paths.has(path):
					room.connected_paths.append(path)
				await meld_path_into_room(room, path, true)
				if path.path.size() == 0:
					paths.erase(path)
				await check_path_split(path)
		elif path_count_sum > 1:
			# this works when node added next to path with more than one connection
			# result : new room created, paths shrink
			print("cell added to room method 2")
			var room_data := Room_Data.new()
			room_data.player_made = true
			room_data.center = node
			room_data.cells.append(node)
			for n_v in neighbors:
				var cell : Vector2i = n_v + node
				if nodes_connections.has(cell):
					room_data.cells.append(cell)
			for cell in room_data.cells:
				if !room_cells.has(cell):
					room_cells[cell] = room_data
			for path : Path_Data in paths_count.keys():
				for cell in room_data.cells:
					if path.path.has(cell):
						path.path.erase(cell)
						path_cells.erase(cell)
				if path.path.size() == 0:
					paths.erase(path)
					continue
				await check_path_split(path)
				room_data.connected_paths.append(path)
			rooms.append(room_data)
		else:
			# this works when node added next to path with 1 connection
			var path : Path_Data = paths_count.keys()[0]
			if nodes_connections[path.path.back()].has(node):
				# extend path
				print("cell added to path method 1")
				path.path.append(node)
				path_cells[node] = path
			else:
				# new path
				print("cell added to path method 2")
				var new_path := Path_Data.new()
				new_path.path = [node]
				paths.append(new_path)
				path_cells[node] = new_path

func meld_path_into_room(room : Room_Data, path : Path_Data, upd_cel := false):
	await make_nodes_connections()
	while true:
		var delete : Array[Vector2i] = []
		for v in path.path:
			var count_1 := 0
			for vv in nodes_connections[v]:
				if room.cells.has(vv):
					count_1 += 1
			if count_1 > 1:
				if !room.cells.has(v):
					room.cells.append(v)
					if upd_cel:
						room_cells[v] = room
				delete.append(v)
		if delete.size() == 0:
			break
		for v in delete:
			path.path.erase(v)
			if upd_cel:
				path_cells.erase(v)

func check_path_split(path : Path_Data):
	var id : Array[int] = []
	for i in path.path.size():
		var count := 0
		for v in nodes_connections[path.path[i]]:
			if path.path.has(v):
				count += 1
		if count == 1 and i != 0 and i != path.path.size() - 1:
			id.append(i)
	if id.size() == 0:
		return
	if id.size() != 2:
		push_error("more than one split")
		push_error(id)
		return
	var path_2 : Path_Data = Path_Data.new()
	path_2.path = path.path.duplicate(true)
	path_2.connected_rooms = path.connected_rooms.duplicate()
	path.path = path.path.slice(0, id[1])
	path_2.path = path_2.path.slice(id[1])
	for v in path_2.path:
		path_cells[v] = path_2
	paths.append(path_2)
	
	var rooms_temp : Array[Room_Data] = []
	for v in nodes_connections[path.path[0]]:
		if room_cells.has(v):
			rooms_temp.append(room_cells[v])
			break
	for v in nodes_connections[path.path.back()]:
		if room_cells.has(v):
			rooms_temp.append(room_cells[v])
			break
	path_2.connected_rooms.erase(rooms_temp[0])
	if path.connected_rooms.size() > 1:
		var delete : Room_Data
		for room_data in path.connected_rooms:
			if !rooms_temp.has(room_data):
				delete = room_data
				break
		path.connected_rooms.erase(delete)
	path.connected_rooms.append(rooms_temp[1])
	path_2.connected_rooms.append(rooms_temp[1])
	rooms_temp[1].connected_paths.append(path_2)

func make_nodes_connections():
	#nodes_connections = {}
	for x in lab_size.x:
		for y in lab_size.y:
			var cell := Vector2i(x, y)
			if nodes_hardness[cell] < 0:
				nodes_connections.erase(cell)
				continue
			if !nodes_connections.has(cell):
				nodes_connections[cell] = []
			for v in neighbors:
				if !nodes_hardness.has(cell + v):
					continue
				elif nodes_hardness[cell + v] > 0 and !nodes_connections[cell].has(cell + v):
					nodes_connections[cell].append((cell + v))

func make_main_path():
	var a := AStarGrid2D.new()
	var main_path : Array[Vector2i] = []
	a.region = Rect2i(0,0,lab_size.x,lab_size.y)
	a.cell_size = Vector2i(1,1)
	a.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	
	a.update()
	
	for x in lab_size.x:
		for y in lab_size.y:
			a.set_point_weight_scale(Vector2i(x, y), abs(nodes_hardness[Vector2i(x, y)]))
			if border.has(Vector2i(x, y)):
				a.set_point_solid(Vector2i(x, y), true)
	a.update()
	
	main_path = a.get_id_path(entry_v, exit_v)
	
	for v in main_path:
		if !check_for_rooms(v):
			set_cell(v, 0.8)
	var path := Path_Data.new()
	path.path_type = Path_Data.path_types.MAIN
	path.path = main_path
	path.connected_rooms.append(rooms[0])
	path.connected_rooms.append(rooms[1])
	paths.append(path)
	
	rooms[0].connected_paths.append(path)
	rooms[1].connected_paths.append(path)
	meld_paths_into_rooms(rooms[0], rooms[1], paths[0])

func check_for_rooms(cell : Vector2i) -> bool:
	var check := false
	for room in rooms:
		if room.cells.has(cell):
			check = true
			break
	return check

func meld_paths_into_rooms(room_1 : Room_Data, room_2 : Room_Data, path : Path_Data, upd_cel := false):
	await make_nodes_connections()
	while true:
		var delete : Array[Vector2i] = []
		for v in path.path:
			var count_1 := 0
			var count_2 := 0
			for vv in nodes_connections[v]:
				if room_1.cells.has(vv):
					count_1 += 1
				if room_2.cells.has(vv):
					count_2 += 1
			if count_1 > 1:
				if !room_1.cells.has(v):
					room_1.cells.append(v)
					if upd_cel:
						room_cells[v] = room_1
				delete.append(v)
			elif count_2 > 1:
				if !room_2.cells.has(v):
					room_2.cells.append(v)
					if upd_cel:
						room_cells[v] = room_2
				delete.append(v)
		if delete.size() == 0:
			break
		for v in delete:
			path.path.erase(v)
			if upd_cel:
				path_cells.erase(v)

func get_positive_nodes() -> Array[Vector2i]:
	var positive_nodes : Array[Vector2i] = []
	for x in lab_size.x:
		for y in lab_size.y:
			var cell := Vector2i(x, y)
			if nodes_hardness[cell] > 0:
				positive_nodes.append(cell)
	return positive_nodes

func make_more_rooms():
	var check := false
	var room_num := randi_range(1, 3)
	var temp_used_nodes : Array[Vector2i] = []
	for x in lab_size.x:
		for y in lab_size.y:
			var cell := Vector2i(x, y)
			if nodes_hardness[cell] > 0:
				temp_used_nodes.append(cell)
	var iter := 0
	while !check and iter < 100:
		iter += 1
		var temp_flat_zones : Dictionary[Vector2i, float] = flat_zones.duplicate(true)
		var temp_room_size : Dictionary[Vector2i, int] = {}
		for i in room_num:
			var room_check := false
			var room_v : Vector2i = Vector2i(randi_range(5, lab_size.x - 5), randi_range(5, lab_size.y - 5))
			var room_size := randi_range(20, 50)
			var max_dist : int = ceil(sqrt(room_size))/2 + 2
			var max_length : float = Vector2i(max_dist, max_dist).length()
			var iter_r := 0
			while !room_check and iter_r < 100:
				iter_r += 1
				room_v = Vector2i(randi_range(5, lab_size.x - 5), randi_range(5, lab_size.y - 5))
				room_check = true
				if border.has(room_v):
					room_check = false
					continue
				for v in temp_flat_zones:
					if (room_v - v).length() < max_length + temp_flat_zones[v]:
						room_check = false
			if iter_r == 100:
				break
			else:
				temp_flat_zones[room_v] = max_length
				temp_room_size[room_v] = room_size
		if temp_flat_zones.size() == flat_zones.size() + room_num:
			check = true
			for room_v in temp_flat_zones:
				if !flat_zones.has(room_v):
					await make_room(room_v, temp_room_size[room_v])

func better_connect_rooms():
	var a := AStarGrid2D.new()
	a.region = Rect2i(0,0,lab_size.x,lab_size.y)
	a.cell_size = Vector2i(1,1)
	a.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	a.update()
	a.fill_solid_region(a.region)
	for v in nodes_hardness:
		if nodes_hardness[v] <= 0:
			a.set_point_solid(v, true)
		else:
			a.set_point_solid(v, false)
	a.update()
	
	var connected_rooms : Dictionary[Room_Data, int] = {}
	var disconnected_rooms : Array[Room_Data] = []
	for i in range(2, rooms.size()):
		var room : Room_Data = rooms[i]
		var path : Array[Vector2i] = a.get_id_path(entry_v, room.center)
		if path.size() != 0:
			connected_rooms[room] = path.size()
		else:
			disconnected_rooms.append(room)
	
	if connected_rooms.size() == 0:
		var selected_room : Room_Data
		var min_dist : float = 99999999
		var selected_v : Vector2i
		for room in disconnected_rooms:
			for v in paths[0].path:
				var dist : float = (room.center - v).length_squared()
				if min_dist > dist:
					selected_room = room
					min_dist = dist
					selected_v = v
		await connect_room_to_main_path(selected_room, selected_v)
		for v in selected_room.cells:
			a.set_point_solid(v, false)
		for v in selected_room.connected_paths[0].path:
			a.set_point_solid(v, false)
		a.update()
		disconnected_rooms.erase(selected_room)
		connected_rooms[selected_room] = a.get_id_path(entry_v, selected_room.center).size()
	
	for room in connected_rooms:
		paths[0].connected_rooms.append(room)
		room.connected_paths.append(paths[0])
	await connect_rooms_to_closest_connected(disconnected_rooms, connected_rooms, a)
	
	for i in range(2, rooms.size()):
		if rooms[i].connected_paths.size() >= 3:
			continue
		var min_dist : float = 9999999
		var selected_room : Room_Data
		var c_r : Array[Room_Data] = []
		for path in rooms[i].connected_paths:
			for room in path.connected_rooms:
				if room != rooms[i]:
					c_r.append(room)
		for ii in range(2, rooms.size()):
			if i == ii:
				continue
			var dist : float = (rooms[i].center - rooms[ii].center).length_squared()
			if  dist < min_dist and !c_r.has(rooms[ii]):
				selected_room = rooms[ii]
				min_dist = dist
		await better_connect_rooms_path(rooms[i], selected_room)

func connect_room_to_main_path(room : Room_Data, vv : Vector2i):
	var a := AStarGrid2D.new()
	a.region = Rect2i(0,0,lab_size.x,lab_size.y)
	a.cell_size = Vector2i(1,1)
	a.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	a.update()
	for v in nodes_hardness:
		if nodes_hardness[v] > 0:
			a.set_point_weight_scale(v, 0)
		else:
			a.set_point_weight_scale(v, abs(nodes_hardness[v]))
	a.update()
	
	var path : Array[Vector2i] = a.get_id_path(room.center, vv)
	for v in path:
		if !check_for_rooms(v):
			if !paths[0].path.has(v):
				set_cell(v, 0.55)
	var path_data := Path_Data.new()
	path_data.path_type = Path_Data.path_types.CONNECTOR
	path_data.path = path
	paths.append(path_data)
	path_data.connected_rooms.append(room)
	room.connected_paths.append(path_data)

func connect_rooms_to_closest_connected(disconnected_rooms : Array[Room_Data], 
connected_rooms : Dictionary[Room_Data, int], a : AStarGrid2D):
	while disconnected_rooms.size() != 0:
		var selected_new_room : Room_Data
		var selected_room : Room_Data
		var min_dist : float = 99999999
		for room in disconnected_rooms:
			for t_r in connected_rooms:
				var dist : float = (room.center - t_r.center).length_squared()
				if dist < min_dist:
					selected_new_room = room
					selected_room = t_r
					min_dist = dist
		await better_connect_rooms_path(selected_new_room, selected_room)
		disconnected_rooms.erase(selected_new_room)
		for v in selected_new_room.cells:
			a.set_point_solid(v, false)
		for v in selected_room.cells:
			a.set_point_solid(v, false)
		for v in selected_new_room.connected_paths[0].path:
			a.set_point_solid(v, false)
		a.update()
		connected_rooms[selected_new_room] = a.get_id_path(entry_v, selected_new_room.center).size()

func better_connect_rooms_path(room_1 : Room_Data, room_2 : Room_Data):
	var a := AStarGrid2D.new()
	a.region = Rect2i(0,0,lab_size.x,lab_size.y)
	a.cell_size = Vector2i(1,1)
	a.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	
	a.update()
	
	for x in lab_size.x:
		for y in lab_size.y:
			a.set_point_weight_scale(Vector2i(x, y), abs(nodes_hardness[Vector2i(x, y)]))
			if border.has(Vector2i(x, y)):
				a.set_point_solid(Vector2i(x, y), true)
	for path in paths:
		for v in path.path:
			a.set_point_solid(v, true)
		for v in path.get_border():
			a.set_point_weight_scale(v, 10)
	for room in rooms:
		if room != room_1 and room != room_2:
			for cell in room.cells:
				a.set_point_solid(cell, true)
			for cell in room.get_border():
				a.set_point_solid(cell, true)
		else:
			for cell in room.cells:
				a.set_point_solid(cell, false)
	
	a.update()
	var start_cell : Vector2i = room_1.center
	var end_cell : Vector2i = room_2.center
	var path : Array[Vector2i] = a.get_id_path(start_cell, end_cell)
	for v in path:
		if !check_for_rooms(v):
			if !paths[0].path.has(v):
				set_cell(v, 0.55)
	
	var path_data := Path_Data.new()
	path_data.path_type = Path_Data.path_types.CONNECTOR
	path_data.path = path
	paths.append(path_data)
	room_1.connected_paths.append(path_data)
	room_2.connected_paths.append(path_data)
	path_data.connected_rooms.append(room_1)
	path_data.connected_rooms.append(room_2)
	meld_paths_into_rooms(room_1, room_2, path_data)

func load_map_data() -> void:
	await %Labyrinth_map.transfer(nodes_hardness)
	labyrinth_map.rooms = rooms
	labyrinth_map.lab_size = lab_size

func check_map_standarts() -> bool:
	var a := AStarGrid2D.new()
	a.region = Rect2i(0,0,lab_size.x,lab_size.y)
	a.cell_size = Vector2i(1,1)
	a.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	a.update()
	a.fill_solid_region(a.region)
	for v in nodes_hardness:
		if nodes_hardness[v] <= 0:
			a.set_point_solid(v, true)
		else:
			a.set_point_solid(v, false)
	a.update()
	
	for room in rooms:
		var path := a.get_id_path(room.center, entry_v)
		if path.is_empty():
			push_error("not all rooms are connected")
			print("not all rooms are connected")
			return false
	
	return true








#
