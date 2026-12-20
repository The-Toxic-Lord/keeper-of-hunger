extends TileMapLayer

class_name Labyrinth_map

var nodes_hardness : Dictionary[Vector2i, float] = {}

func transfer(_nodes_hardness : Dictionary[Vector2i, float]):
	nodes_hardness = _nodes_hardness

func get_hardness() -> Dictionary[Vector2i, float]:
	return nodes_hardness

func get_size() -> Vector2i:
	return get_used_cells().max()
