extends StaticBody3D

class_name Cell_mk4

enum cell_types { ONE_HOLLOW, TWO_HOLLOW_SPLIT, TWO_HOLLOW_MIRROR, THREE_HOLLOW, FOUR_HOLLOW }
var cell_type : cell_types
var top_border : Array[int] = []
var left_border : Array[int] = []
var right_border : Array[int] = []
var bottom_border : Array[int] = []
var wall_border : Array = []
var floor_vertex : PackedVector3Array
var mesh_changed := false
var ceil_vertex : PackedVector3Array
var wall_vertex : Array = []
var resolution : int
var walls : Array[Labyrinth_Wall] = []
var cell_height : float

func make_mesh(corner_hardness : Dictionary[Vector2i, float], count : int,
 height : float, cell_size : float,
_resolution : int = 4, neighbors : Dictionary[Vector2i, Cell_mk4] = {}):
	resolution = _resolution
	mesh_changed = true
	var generator := Dungeon_Floor_Mesh_Generator.new()
	match count:
		1:
			cell_type = cell_types.ONE_HOLLOW
			%Floor.mesh = generator.make_1_hollow_mesh(corner_hardness, cell_size, resolution)
		2:
			if corner_hardness[Vector2i(-1,-1)] < 0:
				if corner_hardness[Vector2i(1,-1)] < 0 or corner_hardness[Vector2i(-1,1)] < 0:
					cell_type = cell_types.TWO_HOLLOW_SPLIT
					%Floor.mesh = generator.make_2_hollow_split_mesh(corner_hardness, cell_size, resolution)
				else:
					cell_type = cell_types.TWO_HOLLOW_MIRROR
					%Floor.mesh = generator.make_2_hollow_mirror_mesh(corner_hardness, cell_size, resolution)
			elif corner_hardness[Vector2i(-1,-1)] > 0:
				if corner_hardness[Vector2i(1,-1)] > 0 or corner_hardness[Vector2i(-1,1)] > 0:
					cell_type = cell_types.TWO_HOLLOW_SPLIT
					%Floor.mesh = generator.make_2_hollow_split_mesh(corner_hardness, cell_size, resolution)
				else:
					cell_type = cell_types.TWO_HOLLOW_MIRROR
					%Floor.mesh = generator.make_2_hollow_mirror_mesh(corner_hardness, cell_size, resolution)
		4:
			cell_type = cell_types.FOUR_HOLLOW
			%Floor.mesh = generator.make_4_hollow_mesh(cell_size, resolution)
		3:
			cell_type = cell_types.THREE_HOLLOW
			%Floor.mesh = generator.make_3_hollow_mesh(corner_hardness, cell_size, resolution)
	
	await set_borders(generator)
	if count != 3:
		%Ceiling.mesh = generator.make_ceiling_mesh(%Floor.mesh, height, cell_type, corner_hardness)
		ceil_vertex = generator.vertex_array
	else:
		%Ceiling.mesh = generator.make_ceiling_mesh(%Floor.mesh, height, cell_type, corner_hardness, neighbors)
		ceil_vertex = generator.vertex_array

func set_borders(gen : Dungeon_Floor_Mesh_Generator):
	top_border = gen.top_border
	left_border = gen.left_border
	right_border = gen.right_border
	bottom_border = gen.bottom_border
	floor_vertex = gen.vertex_array
	if cell_type != cell_types.TWO_HOLLOW_MIRROR:
		wall_border = [gen.wall_border]
	else:
		wall_border.append(gen.wall_border)
		wall_border.append(gen.second_wall)

func get_borders(gen : Dungeon_Floor_Mesh_Generator):
	gen.top_border = top_border
	gen.left_border = left_border
	gen.right_border = right_border
	gen.bottom_border = bottom_border
	gen.vertex_array = floor_vertex

@export var elevation_line : Curve
func add_elevation(noise : FastNoiseLite, height : float, flat_zones : Dictionary[Vector3, float]):
	var generator := Dungeon_Floor_Mesh_Generator.new()
	get_borders(generator)
	
	var zone_center := Vector3.ZERO
	var zone_lenght := 0.0
	for zone in flat_zones:
		if (position - zone).length() < flat_zones[zone] + 2:
			zone_center = zone
			zone_lenght = flat_zones[zone]
			break
	
	
	cell_height = noise.get_noise_2d(position.x, position.z) * height
	if zone_center != Vector3.ZERO:
		cell_height = 0.0
	
	
	%Floor.mesh = generator.change_floor_elevation(%Floor.mesh, noise, height, position, \
	elevation_line, zone_center, zone_lenght)
	%Floor_collision.shape = %Floor.mesh.create_trimesh_shape()
	#var mesh2 : ArrayMesh = %Floor.mesh
	#%Floor_collision.shape = mesh2.create_convex_shape()
	%Ceiling.mesh = generator.change_ceil_elevation(%Ceiling.mesh)
	%Ceiling_collision.shape = %Ceiling.mesh.create_trimesh_shape()
	
	floor_vertex = generator.get_mesh_vertex(%Floor.mesh)
	ceil_vertex = generator.get_mesh_vertex(%Ceiling.mesh)
	
	for wall in wall_border:
		if wall != []:
			var new_wall : Labyrinth_Wall = load("uid://di43dl3hpqy0l").instantiate()
			var mesh : ArrayMesh = generator.make_wall_mesh(floor_vertex, wall, resolution, ceil_vertex)
			wall_vertex.append(generator.vertex_array)
			new_wall.vertex_array = generator.vertex_array
			new_wall.resolution = resolution
			new_wall.make_wall(mesh, wall, floor_vertex)
			add_child(new_wall)
			walls.append(new_wall)

func bake_nav():
	$NavigationRegion3D.bake_navigation_mesh()



#
