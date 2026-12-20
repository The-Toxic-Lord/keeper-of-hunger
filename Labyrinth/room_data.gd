extends Resource

class_name Room_Data

@export var cells : Array[Vector2i] = []
@export var center: Vector2i
@export var connected_paths : Array[Path_Data] = []
@export var player_made := false
var has_key := false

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
var neighbours_side : Array[Vector2i] = [
	Vector2i.LEFT,
	Vector2i.UP,
	Vector2i.RIGHT,
	Vector2i.DOWN
]

func get_border() -> Array[Vector2i]:
	var border : Array[Vector2i] = []
	for cell in cells:
		for n_v in neighbors:
			var v := n_v + cell
			if !cells.has(v) and !border.has(v):
				border.append(v)
	
	var delete : Array[Vector2i] = []
	for path_data in connected_paths:
		for v in path_data.path:
			if border.has(v):
				delete.append(v)
	for v in delete:
		border.erase(v)
	
	return border

func get_outer_border() -> Array[Vector2i]:
	var border : Array[Vector2i] = []
	var ingnore_cells : Array[Vector2i] = []
	corners = [center, center]
	
	for cell in cells:
		# left top
		if corners[0].x > cell.x:
			corners[0].x = cell.x
		if corners[0].y > cell.y:
			corners[0].y = cell.y
		# right bottom
		if corners[1].x < cell.x:
			corners[1].x = cell.x
		if corners[1].y < cell.y:
			corners[1].y = cell.y
	
	var a_star := AStarGrid2D.new()
	var left_corner := corners[0] + Vector2i(-1, -1)
	a_star.region = Rect2i(corners[0] + Vector2i(-1, -1), corners[1] + corners[0] + Vector2i(1, 1))
	a_star.cell_size = Vector2i(1,1)
	a_star.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a_star.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a_star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	a_star.update()
	
	for x in range(corners[0].x, corners[1].x + 1):
		for y in range(corners[0].y, corners[1].y + 1):
			var cell := Vector2i(x, y)
			if cells.has(cell):
				a_star.set_point_solid(cell, true)
	a_star.update()
	
	for x in range(corners[0].x, corners[1].x + 1):
		for y in range(corners[0].y, corners[1].y + 1):
			var cell := Vector2i(x, y)
			if cells.has(cell):
				continue
			var path : PackedVector2Array = a_star.get_point_path(cell, left_corner)
			if path.size() == 0:
				ingnore_cells.append(cell)
	
	for x in range(corners[0].x - 1, corners[1].x + 2):
		for y in range(corners[0].y - 1, corners[1].y + 2):
			var cell := Vector2i(x, y)
			if cells.has(cell):
				continue
			if ingnore_cells.has(cell):
				continue
			var count := 0
			for n_v in neighbors:
				if cells.has(cell + n_v):
					count += 1
					continue
			if count > 0:
				border.append(cell)
	
	a_star.region = Rect2i(corners[0] + Vector2i(-2, -2), corners[1] + corners[0] + Vector2i(2, 2))
	a_star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	a_star.update()
	a_star.fill_solid_region(a_star.region, false)
	a_star.update()
	
	for cell in border:
		a_star.set_point_solid(cell, true)
	a_star.update()
	
	var delete : Array[Vector2i] = []
	for cell in border:
		a_star.set_point_solid(cell, false)
		a_star.update()
		var path : PackedVector2Array = a_star.get_point_path(cell, left_corner + Vector2i(-1, -1))
		if path.size() == 0:
			delete.append(cell)
		a_star.set_point_solid(cell, true)
		a_star.update()
	
	for cell in delete:
		border.erase(cell)
	
	return border

var corners : Array[Vector2i] = []
func get_cell_border() -> Array[Vector2i]:
	var border : Array[Vector2i] = []
	var ingnore_cells : Array[Vector2i] = []
	corners = [center, center]
	
	for cell in cells:
		# left top
		if corners[0].x > cell.x:
			corners[0].x = cell.x
		if corners[0].y > cell.y:
			corners[0].y = cell.y
		# right bottom
		if corners[1].x < cell.x:
			corners[1].x = cell.x
		if corners[1].y < cell.y:
			corners[1].y = cell.y
	
	var a_star := AStarGrid2D.new()
	var left_corner := corners[0] + Vector2i(-1, -1)
	a_star.region = Rect2i(corners[0] + Vector2i(-1, -1), corners[1] + corners[0] + Vector2i(1, 1))
	a_star.cell_size = Vector2i(1,1)
	a_star.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a_star.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	a_star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	a_star.update()
	
	for x in range(corners[0].x, corners[1].x + 1):
		for y in range(corners[0].y, corners[1].y + 1):
			var cell := Vector2i(x, y)
			if cells.has(cell):
				a_star.set_point_solid(cell, true)
	a_star.update()
	
	for x in range(corners[0].x, corners[1].x + 1):
		for y in range(corners[0].y, corners[1].y + 1):
			var cell := Vector2i(x, y)
			if cells.has(cell):
				continue
			var path : PackedVector2Array = a_star.get_point_path(cell, left_corner)
			if path.size() == 0:
				ingnore_cells.append(cell)
	
	for x in range(corners[0].x, corners[1].x + 1):
		for y in range(corners[0].y, corners[1].y + 1):
			var cell := Vector2i(x, y)
			if !cells.has(cell):
				continue
			for n_v in neighbors:
				if cells.has(cell + n_v):
					continue
				if ingnore_cells.has(cell + n_v):
					continue
				border.append(cell)
				break
	
	return border
 
func get_exits() -> Array[Vector2i]:
	var exits : Array[Vector2i] = []
	for path in connected_paths:
		var v : Vector2i = path.path[0]
		var check := false
		for n_v in neighbors:
			if cells.has(v + n_v):
				exits.append(v + n_v)
				check = true
				break
		if check:
			continue
		v = path.path.back()
		for n_v in neighbors:
			if cells.has(v + n_v):
				exits.append(v + n_v)
				break
	return exits




#
