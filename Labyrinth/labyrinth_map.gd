extends TileMapLayer

class_name Labyrinth_map

var lab_size : Vector2i
var nodes_hardness : Dictionary[Vector2i, float] = {}
var rooms : Array[Room_Data] = []

func transfer(_nodes_hardness : Dictionary[Vector2i, float]):
	nodes_hardness = _nodes_hardness

func get_hardness() -> Dictionary[Vector2i, float]:
	return nodes_hardness

func get_size() -> Vector2i:
	return get_used_cells().max()
