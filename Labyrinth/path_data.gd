extends Resource

class_name Path_Data

@export_storage var path : Array[Vector2i] = []
enum path_types { MAIN, BRANCH, LEAF, CONNECTOR }
@export_storage var path_type : path_types = path_types.LEAF
@export_storage var connected_rooms : Array[Room_Data] = []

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

func get_border() -> Array[Vector2i]:
	var border : Array[Vector2i] = []
	for cell in path:
		for n_v in neighbors:
			var v := n_v + cell
			if !path.has(v) and !border.has(v):
				border.append(v)
	return border
