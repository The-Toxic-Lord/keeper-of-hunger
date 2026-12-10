extends Resource

class_name Fence_data


@export var skip_sides : Array[int] = []
@export var mesh : Mesh
@export var mesh_length := 2.0
@export var mesh_collision := Vector3.ZERO
@export var plot_size := Vector2(30, 40)
@export var plot_offset := Vector2(0, 0)

@export var gates_pos : Array[Vector3] = []
@export var gates_size : Array[Vector3] = []
@export var gates_q : Array[Quaternion] = []

@export var pole_mesh : Mesh
@export_file_path() var gate_scene : String
