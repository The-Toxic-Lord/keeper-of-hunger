extends Node3D

class_name Labyrinth

@export var cell : PackedScene
var entry_v : Vector2i
var map : Labyrinth_map
@export var noise := FastNoiseLite.new()
@export var cell_size : float = 1.5
@export var max_height : float = 4.0
var size : Vector2i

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

func prep(e_v : Vector2i, _map : Labyrinth_map, _flat_zones : Dictionary[Vector2i, float]):
	entry_v = e_v
	map = _map
	noise.frequency = 0.01
	noise.seed = randi()
	for v in _flat_zones:
		var v3 := Vector3(v.x * cell_size - 0.5, 0, v.y * cell_size - 0.5)
		flat_zones[v3] = _flat_zones[v]

func start():
	var hardness : Dictionary[Vector2i, float] = map.get_hardness()
	size = map.get_size()
	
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
				add_child(cell_s)
				cells[Vector2i(x, y)] = cell_s
				cell_s.position = Vector3(cell_size * x, 0, cell_size * y)
				await cell_s.make_mesh(corner_hardness, count, max_height, cell_size, 4)
			elif count == 3:
				three_hollow_cells.append(Vector2i(x, y))
	
	for v in three_hollow_cells:
		var corner_hardness : Dictionary[Vector2i, float] = {}
		for corner in corners:
				corner_hardness[corner*2 + Vector2i(-1,-1)] = hardness[v + corner]
		var cell_s : Cell_mk4 = cell.instantiate()
		add_child(cell_s)
		cells[Vector2i(v.x, v.y)] = cell_s
		cell_s.position = Vector3(cell_size * v.x, 0, cell_size * v.y)
		var neib : Dictionary[Vector2i, Cell_mk4] = {}
		for vv in neighbours_side:
			if cells.has(v+vv):
				if cells[v+vv].mesh_changed:
					neib[vv] = cells[v+vv]
		await cell_s.make_mesh(corner_hardness, 3, max_height, cell_size, 4, neib)
	
	for cell_s : Cell_mk4 in cells.values():
		await cell_s.add_elevation(noise, 3, flat_zones)












#
