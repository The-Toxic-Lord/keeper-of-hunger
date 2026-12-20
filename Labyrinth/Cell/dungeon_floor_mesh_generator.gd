extends Resource

class_name Dungeon_Floor_Mesh_Generator

var right_border : Array[int] = []
var bottom_border : Array[int] = []
var top_border : Array[int] = []
var left_border : Array[int] = []
var wall_border : Array[int] = []
var temp_array : Array[int] = [] 

var vertex_array : PackedVector3Array
var index_array : PackedInt32Array
var texture_uv_array : PackedVector2Array

var i := 0
var size : float
var half_size : float
var resolution : int

func normalize(mdt : MeshDataTool, mesh : ArrayMesh) -> ArrayMesh:
	for ii in range(mdt.get_face_count()):
		# Get the index in the vertex array.
		var a = mdt.get_face_vertex(ii, 0)
		var b = mdt.get_face_vertex(ii, 1)
		var c = mdt.get_face_vertex(ii, 2)
		# Get the vertex position using the vertex index.
		var ap = mdt.get_vertex(a)
		var bp = mdt.get_vertex(b)
		var cp = mdt.get_vertex(c)
		# Calculate the normal of the face.
		var n = (bp - cp).cross(ap - bp).normalized()
		# Add this face normal to the current vertex normals.
		# This will not result in perfect normals, but it will be close.
		mdt.set_vertex_normal(a, n + mdt.get_vertex_normal(a))
		mdt.set_vertex_normal(b, n + mdt.get_vertex_normal(b))
		mdt.set_vertex_normal(c, n + mdt.get_vertex_normal(c))
	
	for ii in range(mdt.get_vertex_count()):
		var v := mdt.get_vertex_normal(ii).normalized()
		mdt.set_vertex_normal(ii, v)
	
	mesh.clear_surfaces()
	mdt.commit_to_surface(mesh)
	return mesh

#region 3 hollow

func make_3_hollow_mesh(corners_hardness : Dictionary[Vector2i, float],
 floor_size : float, _resolution : int, is_for_3d := true) -> ArrayMesh:
	var array_mesh := ArrayMesh.new()
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	surface_array[Mesh.ARRAY_INDEX] = PackedInt32Array()
	surface_array[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	
	vertex_array = surface_array[Mesh.ARRAY_VERTEX]
	index_array = surface_array[Mesh.ARRAY_INDEX]
	texture_uv_array = surface_array[Mesh.ARRAY_TEX_UV]
	
	var direction : Vector2i
	for corner in corners_hardness:
		if corners_hardness[corner] < 0:
			direction = corner
	
	size = floor_size
	half_size = size/2
	resolution = _resolution
	
	var ratio_1 : float
	var ratio_2 : float
	
	match direction:
		Vector2i(-1,-1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.DOWN])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.DOWN]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.RIGHT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.RIGHT]) /2 + 0.5
		Vector2i(1, -1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.DOWN])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.DOWN]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.LEFT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.LEFT]) /2 + 0.5
		Vector2i(-1, 1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.UP])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.UP]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.RIGHT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.RIGHT]) /2 + 0.5
		Vector2i(1,1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.UP])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.UP]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.LEFT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.LEFT]) /2 + 0.5
	
	
	if direction.y < 0:
		make_3_hollow_bottom_solid(ratio_1, direction)
		make_3_hollow_top_hollow(ratio_1, ratio_2, direction)
		temp_array.reverse()
		if direction.x < 0:
			for ii in temp_array:
				top_border.append(ii)
		else:
			for ii in temp_array:
				top_border.insert(0,ii)
	else:
		make_3_hollow_bottom_hollow(ratio_1, ratio_2, direction)
		make_3_hollow_top_solid(ratio_1, direction)
		if direction.x < 0:
			for ii in temp_array:
				bottom_border.append(ii)
		else:
			for ii in temp_array:
				bottom_border.insert(0, ii)
	
	move_3_hollow_vertex(direction)
	
	if is_for_3d:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
			vertex_array[ii] = Vector3(vertex.x, 0, vertex.y)
	else:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
	
	
	match direction:
		Vector2i(-1, 1):
			while bottom_border.size() > resolution+1:
				wall_border.append(bottom_border[bottom_border.size() - 1])
				bottom_border.remove_at(bottom_border.size() - 1)
			wall_border.append(bottom_border[bottom_border.size() - 1])
			while left_border.size() > resolution+1:
				left_border.remove_at(0)
		Vector2i(1, 1):
			while bottom_border.size() > resolution+1:
				bottom_border.remove_at(0)
			while right_border.size() > resolution+1:
				wall_border.append(right_border[0])
				right_border.remove_at(0)
			wall_border.append(right_border[0])
		Vector2i(1, -1):
			while top_border.size() > resolution+1:
				wall_border.append(top_border[0])
				top_border.remove_at(0)
			wall_border.append(top_border[0])
			while right_border.size() > resolution+1:
				right_border.remove_at(right_border.size() - 1)
		Vector2i(-1, -1):
			while top_border.size() > resolution+1:
				wall_border.append(top_border[top_border.size() - 1])
				top_border.remove_at(top_border.size() - 1)
			wall_border.append(top_border[top_border.size() - 1])
			wall_border.reverse()
			while left_border.size() > resolution+1:
				left_border.remove_at(left_border.size() - 1)
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	array_mesh = normalize(mdt, array_mesh)
	return array_mesh

func make_3_hollow_bottom_solid(ratio_1 : float, direction : Vector2i):
	var z_1_size := size*(1-ratio_1)
	for z in resolution+1:
		var r_z : float
		var l_z : float
		if direction.x < 0:
			r_z = half_size - half_size*z/resolution
			l_z = half_size - z_1_size*z/resolution
		else:
			r_z = half_size - z_1_size*z/resolution
			l_z = half_size - half_size*z/resolution
		var delta_z : float = (r_z - l_z)/(-resolution*2)
		for x in resolution*2+1:
			@warning_ignore("integer_division")
			var vertex := Vector3.ZERO
			if z == 0:
				bottom_border.append(i)
				vertex = Vector3(half_size - half_size*x/resolution,r_z + delta_z*x,0)
			if x == 0:
				right_border.append(i)
				vertex = Vector3(half_size - half_size*x/resolution,r_z + delta_z*x,0)
				if z == resolution and direction.x > 0:
					temp_array.append(i)
			if x == resolution*2:
				left_border.append(i)
				vertex = Vector3(half_size - half_size*x/resolution,r_z + delta_z*x,0)
				if z == resolution and direction.x < 0:
					temp_array.append(i)
			vertex_array.append(vertex)
			if x == resolution*2 or z == resolution:
				i += 1
				continue
			var index : Array[int] = [] 
			index.append_array([i, i+1, i+resolution*2+1])
			if z != resolution:
				index.append_array([i+1,i+resolution*2+2,i+resolution*2+1])
			index_array.append_array(index)
			i += 1

func make_3_hollow_top_hollow(ratio_1 : float, ratio_2 : float, direction : Vector2i):
	i -= resolution*2+1
	var z_1_size := size*(1-ratio_1)
	var z_2_size := size - z_1_size
	var x_1_size := size*(1-ratio_2)
	var x_2_size := size - x_1_size
	for z in resolution+1:
		var r_z : float
		var l_z : float
		var r_x : float
		var l_x : float
		if direction.x < 0:
			r_x = half_size
			l_x = half_size - x_1_size - x_2_size*(resolution*2 - z-resolution)/resolution
			r_z = -half_size*z/resolution
			l_z = half_size - z_1_size - z_2_size*z/resolution
		else:
			r_x = -half_size + x_1_size + x_2_size*(resolution*2 - z-resolution)/resolution
			l_x = -half_size
			l_z = -half_size*z/resolution
			r_z = half_size - z_1_size - z_2_size*z/resolution
		var delta_x : float = (r_x - l_x)/(-resolution*2 + z)
		var delta_z : float = (r_z - l_z)/(-resolution*2 + z)
		for x in resolution*2+1 - z:
			if z != 0:
				@warning_ignore("integer_division")
				var vertex := Vector3.ZERO
				if x == 0:
					right_border.append(i)
					vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
					if z != resolution and direction.x > 0:
						temp_array.append(i)
						vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				if x == resolution*2 - z:
					left_border.append(i)
					vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
					if z != resolution and direction.x < 0:
						temp_array.append(i)
				if z == resolution:
					top_border.append(i)
					vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				vertex_array.append(vertex)
			if x == resolution*2 - z or z == resolution:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+1, i+resolution*2+1-z])
			if x != resolution*2 - 1 - z and z != resolution:
				index.append_array([i+1,i+resolution*2+2-z,i+resolution*2+1-z])
			index_array.append_array(index)
			i += 1

func make_3_hollow_bottom_hollow(ratio_1 : float, ratio_2 : float, direction : Vector2i):
	var z_1_size := size*(1-ratio_1)
	var z_2_size := size - z_1_size
	var x_1_size := size*(1-ratio_2)
	var x_2_size := size - x_1_size
	for z in resolution+1:
		var r_z : float
		var l_z : float
		var r_x : float
		var l_x : float
		if direction.x < 0:
			r_x = half_size
			l_x = half_size - x_1_size - x_2_size*z/resolution
			r_z = half_size - half_size*z/resolution
			l_z = half_size - z_2_size*z/resolution
		else:
			r_x = -half_size + x_1_size + x_2_size*z/resolution
			l_x = -half_size
			l_z = half_size - half_size*z/resolution
			r_z = half_size - z_2_size*z/resolution
		var delta_x : float = -(r_x - l_x)/(resolution + z)
		var delta_z : float = -(r_z - l_z)/(resolution + z)
		for x in resolution+1 + z:
			var vertex := Vector3.ZERO
			if x == 0:
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				right_border.append(i)
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				if direction.x > 0 and z != 0:
					temp_array.append(i)
			if x == resolution + z:
				left_border.append(i)
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				if z != 0 and direction.x < 0:
					temp_array.append(i)
			if z == 0:
				bottom_border.append(i)
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
			vertex_array.append(vertex)
			if z == resolution:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+resolution+2+z, i+resolution+1+z])
			if x != resolution + z and z != resolution:
				index.append_array([i,i+1,i+resolution+2+z])
			index_array.append_array(index)
			i += 1

func make_3_hollow_top_solid(ratio_1 : float, direction : Vector2i):
	i -= resolution*2+1
	var z_1_size := size*(1-ratio_1)
	var z_2_size := size - z_1_size
	for z in resolution+1:
		var r_z : float
		var l_z : float
		if direction.x < 0:
			r_z = -half_size*z/resolution
			l_z = half_size - z_2_size - z_1_size*z/resolution
		else:
			r_z = -half_size*z/resolution
			l_z = half_size - z_2_size - z_1_size*z/resolution
		var delta_z : float = (r_z - l_z)/(-resolution*2)
		for x in resolution*2+1:
			if z != 0:
				@warning_ignore("integer_division")
				var vertex := Vector3.ZERO
				#vertex = Vector3(half_size - half_sisze*x/resolution,r_z + delta_z*x,0)
				if z == resolution:
					top_border.append(i)
					vertex = Vector3(half_size - half_size*x/resolution,r_z + delta_z*x,0)
				if x == 0:
					right_border.append(i)
					vertex = Vector3(half_size - half_size*x/resolution,r_z + delta_z*x,0)
				if x == resolution*2:
					left_border.append(i)
					vertex = Vector3(half_size - half_size*x/resolution,r_z + delta_z*x,0)
				vertex_array.append(vertex)
			if x == resolution*2 or z == resolution:
				i += 1
				continue
			var index : Array[int] = [] 
			index.append_array([i, i+resolution*2+2, i+resolution*2+1])
			if z != resolution:
				index.append_array([i+1,i+resolution*2+2,i])
			index_array.append_array(index)
			i += 1

func move_3_hollow_vertex(direction : Vector2i):
	i = 0
	for z in resolution*2+1:
		for x in resolution*2+1:
			if direction.y < 0:
				if x >= resolution*3 - z + 1 and direction.x < 0:
					continue
				if x < z - resolution  and direction.x > 0 and z > resolution :
					continue
			else:
				if direction.x < 0 and x > resolution + z:
					continue
				if direction.x > 0 and x < resolution - z:
					continue
			if !bottom_border.has(i) and !right_border.has(i) \
			and !left_border.has(i) and !top_border.has(i):
				var i_bottom : int = bottom_border[x]
				var i_top : int = top_border[x]
				var i_left : int = left_border[z]
				var i_right : int = right_border[z]
				var v_1 := Vector2(vertex_array[i_bottom].x, vertex_array[i_bottom].y)
				var v_2 := Vector2(vertex_array[i_top].x, vertex_array[i_top].y)
				var dir_1 : Vector2 = v_2 - v_1
				var v_3 := Vector2(vertex_array[i_left].x, vertex_array[i_left].y)
				var v_4 := Vector2(vertex_array[i_right].x, vertex_array[i_right].y)
				var dir_2 : Vector2 = v_3 - v_4
				var v : Vector2 = Geometry2D.line_intersects_line(v_1, dir_1, v_3, dir_2)
				var vertex : Vector3 = Vector3(v.x, v.y, 0)
				vertex_array[i] = vertex
			i+=1

#endregion

#region 1 hollow

func make_1_hollow_mesh(corners_hardness : Dictionary[Vector2i, float],
 floor_size : float, _resolution : int, is_for_3d := true) -> ArrayMesh:
	var array_mesh := ArrayMesh.new()
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	surface_array[Mesh.ARRAY_INDEX] = PackedInt32Array()
	surface_array[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	
	vertex_array = surface_array[Mesh.ARRAY_VERTEX]
	index_array = surface_array[Mesh.ARRAY_INDEX]
	texture_uv_array = surface_array[Mesh.ARRAY_TEX_UV]
	
	var direction : Vector2i
	for corner in corners_hardness:
		if corners_hardness[corner] > 0:
			direction = corner
	
	size = floor_size
	half_size = size/2
	resolution = _resolution
	
	var ratio_1 : float
	var ratio_2 : float
	
	match direction:
		Vector2i(-1,-1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.DOWN])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.DOWN]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.RIGHT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.RIGHT]) /2 + 0.5
		Vector2i(1, -1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.DOWN])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.DOWN]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.LEFT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.LEFT]) /2 + 0.5
		Vector2i(-1, 1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.UP])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.UP]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.RIGHT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.RIGHT]) /2 + 0.5
		Vector2i(1,1):
			ratio_1 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.UP])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.UP]) /2 + 0.5
			ratio_2 = (corners_hardness[direction] + corners_hardness[direction + 2*Vector2i.LEFT])/\
			(corners_hardness[direction] - corners_hardness[direction + 2*Vector2i.LEFT]) /2 + 0.5
	
	if direction.y > 0:
		make_1_hollow_bottom_hollow(ratio_1, ratio_2, direction)
	else:
		make_1_hollow_top_hollow(ratio_1, ratio_2, direction)
	
	if is_for_3d:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
			vertex_array[ii] = Vector3(vertex.x, 0, vertex.y)
	else:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
	
	if direction == Vector2i(1, -1) or direction == Vector2i(1, 1):
		wall_border.reverse()
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	array_mesh = normalize(mdt, array_mesh)
	return array_mesh

func make_1_hollow_bottom_hollow(ratio_1 : float, ratio_2 : float, direction : Vector2i):
	var z_1_size := size*(1-ratio_1)
	var z_2_size := size - z_1_size
	var x_1_size := size*(1-ratio_2)
	var x_2_size := size - x_1_size
	i = 0
	for z in resolution+1:
		for x in resolution+1 - z:
			var vertex : Vector3
			if direction.x > 0:
				vertex = Vector3(half_size -x*x_2_size/resolution, 
				half_size - z*z_2_size/resolution, 0)
				if z == 0:
					bottom_border.append(i)
				if x == 0:
					right_border.append(i)
				if x == resolution - z:
					wall_border.append(i)
			else:
				vertex = Vector3(-half_size +x*x_2_size/resolution, 
				half_size - z*z_2_size/resolution, 0)
				if z == 0:
					bottom_border.append(i)
				if x == 0:
					left_border.append(i)
				if x == resolution - z:
					wall_border.append(i)
			vertex_array.append(vertex)
			var index : Array[int] = []
			if x >= resolution - z or z == resolution:
				i += 1
				continue
			if direction.x > 0:
				index.append_array([i, i+1, i + resolution+1-z])
				if x < resolution - z - 1:
					index.append_array([i+1, i+1+resolution+1-z, i +resolution+1-z])
			else:
				index.append_array([i, i + resolution+1-z, i+1])
				if x < resolution - z - 1:
					index.append_array([i+1, i +resolution+1-z, i+1+resolution+1-z])
			index_array.append_array(index)
			i += 1
	if direction.x < 0:
		bottom_border.reverse()

func make_1_hollow_top_hollow(ratio_1 : float, ratio_2 : float, direction : Vector2i):
	i = 0
	var z_1_size := size*(1-ratio_1)
	var z_2_size := size - z_1_size
	var x_1_size := size*(1-ratio_2)
	var x_2_size := size - x_1_size
	for z in resolution+1:
		for x in z+1:
			var vertex : Vector3
			if direction.x > 0:
				vertex = Vector3(half_size -x*x_2_size/resolution, 
				-half_size + z_2_size - z*z_2_size/resolution, 0)
				if x == 0:
					right_border.append(i)
				if x == z:
					wall_border.append(i)
				if z == resolution:
					top_border.append(i)
			else:
				vertex = Vector3(-half_size +x*x_2_size/resolution, 
				-half_size + z_2_size - z*z_2_size/resolution, 0)
				if x == 0:
					left_border.append(i)
				if x == z:
					wall_border.append(i)
				if z == resolution:
					top_border.append(i)
			vertex_array.append(vertex)
			var index : Array[int] = []
			if z == resolution:
				i += 1
				continue
			if direction.x < 0:
				index.append_array([i, i+1+z, i+2+z])
				if x < z:
					index.append_array([i, i+2+z, i + 1])
				index_array.append_array(index)
			else:
				index.append_array([i, i+2+z, i+1+z])
				if x < z:
					index.append_array([i, i+1, i+2+z])
				index_array.append_array(index)
			i += 1
	if direction.x < 0:
		top_border.reverse()

#endregion

#region 2 hollow split
func make_2_hollow_split_mesh(corners_hardness : Dictionary[Vector2i, float],
 floor_size : float, _resolution : int, is_for_3d := true) -> ArrayMesh:
	var array_mesh := ArrayMesh.new()
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	surface_array[Mesh.ARRAY_INDEX] = PackedInt32Array()
	surface_array[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	
	vertex_array = surface_array[Mesh.ARRAY_VERTEX]
	index_array = surface_array[Mesh.ARRAY_INDEX]
	texture_uv_array = surface_array[Mesh.ARRAY_TEX_UV]
	
	var direction : Vector2i
	if corners_hardness[Vector2i(-1,-1)] < 0:
		if corners_hardness[Vector2i(1, -1)] < 0:
			direction = Vector2i.UP
		else:
			direction = Vector2i.LEFT
	else:
		if corners_hardness[Vector2i(1, -1)] < 0:
			direction = Vector2i.RIGHT
		else:
			direction = Vector2i.DOWN
	
	size = floor_size
	half_size = size/2
	resolution = _resolution
	
	var ratio_1 : float
	var ratio_2 : float
	var v : Vector2i
	match direction:
		Vector2i.UP:
			v = Vector2i.LEFT
		Vector2i.RIGHT:
			v = Vector2i.UP
		Vector2i.DOWN:
			v = Vector2i.RIGHT
		Vector2i.LEFT:
			v = Vector2i.DOWN
	
	
	ratio_1 = (corners_hardness[-direction + v] + corners_hardness[direction + v]) /\
	(corners_hardness[-direction + v] - corners_hardness[direction + v]) / 2.0 + 0.5
	ratio_2 = (corners_hardness[-direction - v] + corners_hardness[direction - v]) /\
	 (corners_hardness[-direction - v] - corners_hardness[direction - v]) / 2.0 + 0.5
	
	i = 0
	if direction.x == 0:
		make_2_hollow_horizontal_split(ratio_1, ratio_2, direction)
	else:
		make_2_hollow_vertical_split(ratio_1, ratio_2, direction)
	
	if is_for_3d:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
			vertex_array[ii] = Vector3(vertex.x, 0, vertex.y)
	else:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
	
	match direction:
		Vector2i.LEFT:
			wall_border.reverse()
		Vector2i.DOWN:
			wall_border.reverse()
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	array_mesh = normalize(mdt, array_mesh)
	return array_mesh


func make_2_hollow_horizontal_split(ratio_1 : float, ratio_2 : float, direction : Vector2i):
	var l_z : float 
	var r_z : float 
	if direction.y < 0:
		l_z = ratio_1 * size
		r_z = ratio_2 * size
	else:
		l_z = ratio_2 * size
		r_z = ratio_1 * size
	for z in resolution+1:
		for x in resolution*2+1:
			var vertex : Vector3
			if direction.y < 0:
				var v1 := Vector2(half_size - x*half_size/resolution, 0)
				var v2 := Vector2(half_size, half_size - r_z*z/resolution)
				var dir := v2 - Vector2(-half_size, half_size - l_z*z/resolution)
				var vert : Vector2 = Geometry2D.line_intersects_line(
					v1, Vector2.UP, v2, dir
				)
				vertex = Vector3(vert.x , vert.y, 0)
				if z == 0:
					bottom_border.append(i)
				if z == resolution:
					wall_border.append(i)
			else:
				var v1 := Vector2(half_size - x*half_size/resolution, 0)
				var v2 := Vector2(half_size, -half_size + r_z - r_z*z/resolution)
				var dir := v2 - Vector2(-half_size, -half_size + l_z*(resolution - z)/resolution)
				var vert : Vector2 = Geometry2D.line_intersects_line(
					v1, Vector2.DOWN, v2, dir
				)
				vertex = Vector3(vert.x , vert.y, 0)
				if z == 0:
					wall_border.append(i)
				if z == resolution:
					top_border.append(i)
			if x == 0:
				right_border.append(i)
			if x == resolution*2:
				left_border.append(i)
			vertex_array.append(vertex)
			if x >= resolution*2 or z == resolution:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+1, i+resolution*2+1])
			index.append_array([i+1, i+resolution*2+2, i+resolution*2+1])
			index_array.append_array(index)
			i += 1

func make_2_hollow_vertical_split(ratio_1 : float, ratio_2 : float, direction : Vector2i):
	var b_x : float
	var t_x : float
	if direction.x < 0:
		b_x = ratio_1 * size
		t_x = ratio_2 * size
	else:
		b_x = ratio_2 * size
		t_x = ratio_1 * size
	for z in resolution*2 + 1:
		for x in resolution+1:
			var vertex : Vector3
			if direction.x < 0:
				var v1 : Vector2 = Vector2(half_size, half_size - z * half_size / resolution)
				var v2 : Vector2 = Vector2(half_size - b_x*x / resolution, half_size)
				var dir : Vector2 = v2 - Vector2(half_size - t_x*x / resolution, -half_size)
				var vert : Vector2 = Geometry2D.line_intersects_line(
					v1, Vector2.LEFT, v2, dir
				)
				vertex = Vector3(vert.x , vert.y, 0)
				if x == 0:
					right_border.append(i)
				if x == resolution:
					wall_border.append(i)
			else:
				var v1 : Vector2 = Vector2(-half_size, half_size - z * half_size / resolution)
				var v2 : Vector2 = Vector2(-half_size + b_x - b_x*x / resolution, half_size)
				var dir : Vector2 = v2 - Vector2(-half_size + t_x - t_x*x / resolution, -half_size)
				var vert : Vector2 = Geometry2D.line_intersects_line(
					v1, Vector2.RIGHT, v2, dir
				)
				vertex = Vector3(vert.x , vert.y, 0)
				if x == 0:
					wall_border.append(i)
				if x == resolution:
					left_border.append(i)
			if z == 0:
				bottom_border.append(i)
			if z == resolution*2:
				top_border.append(i)
			vertex_array.append(vertex)
			if x == resolution or z == resolution*2:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+1, i+1+resolution])
			index.append_array([i+1, i+2+resolution, i+1+resolution])
			index_array.append_array(index)
			i += 1

#endregion

#region 4 hollow

func make_4_hollow_mesh(floor_size : float, _resolution : int, is_for_3d := true):
	var array_mesh := ArrayMesh.new()
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	surface_array[Mesh.ARRAY_INDEX] = PackedInt32Array()
	surface_array[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	
	vertex_array = surface_array[Mesh.ARRAY_VERTEX]
	index_array = surface_array[Mesh.ARRAY_INDEX]
	texture_uv_array = surface_array[Mesh.ARRAY_TEX_UV]
	
	size = floor_size
	half_size = size/2
	resolution = _resolution
	
	i = 0
	for z in resolution*2+1:
		for x in resolution*2+1:
			var vertex := Vector3(half_size - x*half_size / resolution, 0,
			half_size - z*half_size / resolution)
			vertex_array.append(vertex)
			if z == 0:
				bottom_border.append(i)
			if x == 0:
				right_border.append(i)
			if x == resolution*2:
				left_border.append(i)
			if z == resolution*2:
				top_border.append(i)
			texture_uv_array.append(Vector2(1.0 - (x as float) / (resolution*2),
			 1.0 - (z as float) / (resolution*2)))
			if z == resolution*2 or x == resolution*2:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+1, i+1+resolution*2])
			index.append_array([i+1, i+2+resolution*2, i+1+resolution*2])
			index_array.append_array(index)
			i += 1
	
	if !is_for_3d:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			vertex_array[ii] = Vector3(vertex.x, vertex.z, 0)
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	array_mesh = normalize(mdt, array_mesh)
	return array_mesh

#endregion

#region 2 hollow mirror

func make_2_hollow_mirror_mesh(corners_hardness : Dictionary[Vector2i, float],
 floor_size : float, _resolution : int, is_for_3d := true):
	var array_mesh := ArrayMesh.new()
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	surface_array[Mesh.ARRAY_INDEX] = PackedInt32Array()
	surface_array[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	
	vertex_array = surface_array[Mesh.ARRAY_VERTEX]
	index_array = surface_array[Mesh.ARRAY_INDEX]
	texture_uv_array = surface_array[Mesh.ARRAY_TEX_UV]
	
	size = floor_size
	half_size = size/2
	resolution = _resolution
	
	var direction : bool = false
	if corners_hardness[Vector2i(-1, -1)] < 0:
		direction = true
	
	
	var ratio_1 : float
	var ratio_2 : float
	var ratio_3 : float
	var ratio_4 : float
	
	if direction:
		ratio_1 = (corners_hardness[Vector2i(1,1)] + corners_hardness[Vector2i(1,-1)])/\
			(corners_hardness[Vector2i(1,1)] - corners_hardness[Vector2i(1,-1)]) /2 + 0.5
		ratio_2 = (corners_hardness[Vector2i(1,1)] + corners_hardness[Vector2i(-1,1)])/\
			(corners_hardness[Vector2i(1,1)] - corners_hardness[Vector2i(-1,1)]) /2 + 0.5
		ratio_3 = (corners_hardness[Vector2i(-1,-1)] + corners_hardness[Vector2i(-1,1)])/\
			(corners_hardness[Vector2i(-1,-1)] - corners_hardness[Vector2i(-1,1)]) /2 + 0.5
		ratio_4 = (corners_hardness[Vector2i(-1,-1)] + corners_hardness[Vector2i(1,-1)])/\
			(corners_hardness[Vector2i(-1,-1)] - corners_hardness[Vector2i(1,-1)]) /2 + 0.5
	else:
		ratio_1 = (corners_hardness[Vector2i(-1,1)] + corners_hardness[Vector2i(-1,-1)])/\
			(corners_hardness[Vector2i(-1,1)] - corners_hardness[Vector2i(-1,-1)]) /2 + 0.5
		ratio_2 = (corners_hardness[Vector2i(-1,1)] + corners_hardness[Vector2i(1,1)])/\
			(corners_hardness[Vector2i(-1,1)] - corners_hardness[Vector2i(1,1)]) /2 + 0.5
		ratio_3 = (corners_hardness[Vector2i(1,-1)] + corners_hardness[Vector2i(1,1)])/\
			(corners_hardness[Vector2i(1,-1)] - corners_hardness[Vector2i(1,1)]) /2 + 0.5
		ratio_4 = (corners_hardness[Vector2i(1,-1)] + corners_hardness[Vector2i(-1,-1)])/\
			(corners_hardness[Vector2i(1,-1)] - corners_hardness[Vector2i(-1,-1)]) /2 + 0.5
	
	if direction:
		make_2_hollow_bottom_mirror(ratio_1, ratio_2, ratio_3, Vector2i(1,1))
		for ii in temp_array:
			bottom_border.insert(0, ii)
		temp_array.clear()
		make_2_hollow_top_mirror(ratio_3, ratio_4, Vector2i(-1,-1), ratio_1)
		temp_array.reverse()
		top_border.append_array(temp_array)
	else:
		make_2_hollow_bottom_mirror(ratio_1, ratio_2, ratio_3, Vector2i(-1,1))
		bottom_border.append_array(temp_array)
		temp_array.clear()
		make_2_hollow_top_mirror(ratio_3, ratio_4, Vector2i(1,-1), ratio_1)
		temp_array.reverse()
		for ii in temp_array:
			top_border.insert(0, ii)
	
	move_2_mirror_vertex(direction)
	
	if is_for_3d:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
			vertex_array[ii] = Vector3(vertex.x, 0, vertex.y)
	else:
		for ii in vertex_array.size():
			var vertex := vertex_array[ii]
			texture_uv_array.append(Vector2(0.5 + vertex.x / size, 0.5 + vertex.y / size))
	
	if direction:
		while bottom_border.size() > resolution + 1:
			wall_border.append(bottom_border[0])
			bottom_border.remove_at(0)
		wall_border.append(bottom_border[0])
		wall_border.reverse()
		while right_border.size() > resolution + 1:
			right_border.remove_at(0)
		while left_border.size() > resolution + 1:
			second_wall.append(left_border[left_border.size() - 1])
			left_border.remove_at(left_border.size() - 1)
		second_wall.append(left_border[left_border.size() - 1])
		while top_border.size() > resolution + 1:
			top_border.remove_at(top_border.size() - 1)
	else:
		while bottom_border.size() > resolution + 1:
			wall_border.append(bottom_border[bottom_border.size() - 1])
			bottom_border.remove_at(bottom_border.size() - 1)
		wall_border.append(bottom_border[bottom_border.size() - 1])
		while left_border.size() > resolution + 1:
			left_border.remove_at(0)
		while right_border.size() > resolution + 1:
			second_wall.append(right_border[right_border.size() - 1])
			right_border.remove_at(right_border.size() - 1)
		second_wall.append(right_border[right_border.size() - 1])
		second_wall.reverse()
		while top_border.size() > resolution + 1:
			top_border.remove_at(0)
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	array_mesh = normalize(mdt, array_mesh)
	return array_mesh

var second_wall : Array[int] = []

func make_2_hollow_bottom_mirror(ratio_1 : float, ratio_2 : float, 
ratio_3 : float, direction : Vector2i):
	var z_1_size := size*(1-ratio_1)
	var z_2_size := size - z_1_size
	var x_1_size := size*(1-ratio_2)
	var x_2_size := size - x_1_size
	var z_3 := size * (1 - ratio_3)
	for z in resolution+1:
		var r_z : float
		var l_z : float
		var r_x : float
		var l_x : float
		if direction.x < 0:
			r_x = half_size
			l_x = half_size - x_1_size - x_2_size*z/resolution
			r_z = half_size - z_3*z/resolution
			l_z = half_size - z_2_size*z/resolution
		else:
			r_x = -half_size + x_1_size + x_2_size*z/resolution
			l_x = -half_size
			l_z = half_size - z_3*z/resolution
			r_z = half_size - z_2_size*z/resolution
		var delta_x : float = -(r_x - l_x)/(resolution + z)
		var delta_z : float = -(r_z - l_z)/(resolution + z)
		for x in resolution+1 + z:
			var vertex := Vector3.ZERO
			if x == 0:
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				right_border.append(i)
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				if direction.x > 0 and z != 0:
					temp_array.append(i)
			if x == resolution + z:
				left_border.append(i)
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				if z != 0 and direction.x < 0:
					temp_array.append(i)
			if z == 0:
				bottom_border.append(i)
				vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
			vertex_array.append(vertex)
			if z == resolution:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+resolution+2+z, i+resolution+1+z])
			if x != resolution + z and z != resolution:
				index.append_array([i,i+1,i+resolution+2+z])
			index_array.append_array(index)
			i += 1

func make_2_hollow_top_mirror(ratio_1 : float, ratio_2 : float, direction : Vector2i, ratio_3 : float):
	i -= resolution*2+1
	var z_1_size := size*(1-ratio_1)
	var z_2_size := size - z_1_size
	var x_1_size := size*(1-ratio_2)
	var x_2_size := size - x_1_size
	var z_3 := size * ratio_3
	var z_4 := size - z_3
	for z in resolution+1:
		var r_z : float
		var l_z : float
		var r_x : float
		var l_x : float
		if direction.x < 0:
			r_x = half_size
			l_x = half_size - x_1_size - x_2_size*(resolution*2 - z-resolution)/resolution
			r_z = half_size - z_3 - z_4*z/resolution
			l_z = half_size - z_1_size - z_2_size*z/resolution
		else:
			r_x = -half_size + x_1_size + x_2_size*(resolution*2 - z-resolution)/resolution
			l_x = -half_size
			l_z = half_size - z_3 - z_4*z/resolution
			r_z = half_size - z_1_size - z_2_size*z/resolution
		var delta_x : float = (r_x - l_x)/(-resolution*2 + z)
		var delta_z : float = (r_z - l_z)/(-resolution*2 + z)
		for x in resolution*2+1 - z:
			if z != 0:
				@warning_ignore("integer_division")
				var vertex := Vector3.ZERO
				if x == 0:
					right_border.append(i)
					vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
					if z != resolution and direction.x > 0:
						temp_array.append(i)
						vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				if x == resolution*2 - z:
					left_border.append(i)
					vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
					if z != resolution and direction.x < 0:
						temp_array.append(i)
				if z == resolution:
					top_border.append(i)
					vertex = Vector3(r_x + delta_x*x,r_z + delta_z*x,0)
				vertex_array.append(vertex)
			elif x == resolution*2 and direction.x < 0:
				temp_array.append(i)
			elif x == 0 and direction.x > 0:
				temp_array.append(i)
			if x == resolution*2 - z or z == resolution:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+1, i+resolution*2+1-z])
			if x != resolution*2 - 1 - z and z != resolution:
				index.append_array([i+1,i+resolution*2+2-z,i+resolution*2+1-z])
			index_array.append_array(index)
			i += 1

func move_2_mirror_vertex(dir : bool):
	i = 0
	for z in resolution:
		var bottom_id : int = 0
		for x in resolution+1 + z:
			if z == 0:
				i+=1
				continue
			if x == 0 or x == resolution+z:
				bottom_id = i
				i += 1
				continue
			var bottom_vertex : Vector3
			var v1 : Vector2
			var top_vertex : Vector3
			var v2 : Vector2
			if dir:
				bottom_vertex = vertex_array[bottom_border[bottom_border.find(bottom_id) + x]]
				v1 = Vector2(bottom_vertex.x, bottom_vertex.y)
				top_vertex = vertex_array[top_border[bottom_border.find(bottom_id) + x]]
				v2 = Vector2(top_vertex.x, top_vertex.y)
			else:
				bottom_vertex = vertex_array[bottom_border[x]]
				v1 = Vector2(bottom_vertex.x, bottom_vertex.y)
				top_vertex = vertex_array[top_border[x]]
				v2 = Vector2(top_vertex.x, top_vertex.y)
			var right_vertex : Vector3 = vertex_array[right_border[z]]
			var v3 := Vector2(right_vertex.x, right_vertex.y)
			var left_vertex : Vector3 = vertex_array[left_border[z]]
			var v4 := Vector2(left_vertex.x, left_vertex.y)
			var vertex : Vector2 = Geometry2D.line_intersects_line(v1, v2-v1, v3, v4-v3)
			vertex_array[i] = Vector3(vertex.x, vertex.y, 0)
			i += 1
	for z in resolution+1:
		var right_id : int = 0
		for x in resolution*2+1 - z:
			if z == resolution:
				i += 1
				continue
			if x == 0 or x == resolution*2 - z:
				right_id = i
				i += 1
				continue
			var bottom_vertex : Vector3
			var v1 : Vector2
			var top_vertex : Vector3
			var v2 : Vector2
			if dir:
				bottom_vertex = vertex_array[bottom_border[x]]
				v1 = Vector2(bottom_vertex.x, bottom_vertex.y)
				top_vertex  = vertex_array[top_border[x]]
				v2 = Vector2(top_vertex.x, top_vertex.y)
			else:
				bottom_vertex = vertex_array[bottom_border[top_border.find(right_id) + x]]
				v1 = Vector2(bottom_vertex.x, bottom_vertex.y)
				top_vertex  = vertex_array[top_border[top_border.find(right_id) + x]]
				v2 = Vector2(top_vertex.x, top_vertex.y)
			var right_vertex : Vector3 = vertex_array[right_border[right_border.find(right_id)]]
			var v3 := Vector2(right_vertex.x, right_vertex.y)
			var left_vertex : Vector3 = vertex_array[left_border[right_border.find(right_id)]]
			var v4 := Vector2(left_vertex.x, left_vertex.y)
			var vertex : Vector2 = Geometry2D.line_intersects_line(v1, v2-v1, v3, v4-v3)
			vertex_array[i] = Vector3(vertex.x, vertex.y, 0)
			i += 1

#endregion

#region ceiling

func make_ceiling_mesh(floor_mesh : ArrayMesh, height : float,
cell_type : Cell_mk4.cell_types, corner_hardness : Dictionary[Vector2i, float],
neighbors : Dictionary[Vector2i, Cell_mk4] = {}) -> ArrayMesh:
	var array_mesh := ArrayMesh.new()
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array = floor_mesh.surface_get_arrays(0)
	vertex_array = surface_array[Mesh.ARRAY_VERTEX]
	index_array = surface_array[Mesh.ARRAY_INDEX]
	
	match cell_type:
		Cell_mk4.cell_types.TWO_HOLLOW_SPLIT:
			ceiling_2_split(corner_hardness, height)
		Cell_mk4.cell_types.ONE_HOLLOW:
			ceiling_1(corner_hardness, height)
		Cell_mk4.cell_types.FOUR_HOLLOW:
			ceiling_4(corner_hardness, height)
		Cell_mk4.cell_types.THREE_HOLLOW:
			ceiling_3(corner_hardness, height, neighbors)
		Cell_mk4.cell_types.TWO_HOLLOW_MIRROR:
			ceiling_2_mirror(corner_hardness, height)
	
	@warning_ignore("integer_division")
	for ii in index_array.size() / 3:
		var temp_index : int = index_array[ii*3 + 1]
		index_array[ii*3 + 1] = index_array[ii*3 + 2]
		index_array[ii*3 + 2] = temp_index
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	array_mesh = normalize(mdt, array_mesh)
	return array_mesh

func ceiling_2_split(corners_hardness : Dictionary[Vector2i, float], height : float):
	var direction : Vector2i
	if corners_hardness[Vector2i(-1,-1)] < 0:
		if corners_hardness[Vector2i(1, -1)] < 0:
			direction = Vector2i.UP
		else:
			direction = Vector2i.LEFT
	else:
		if corners_hardness[Vector2i(1, -1)] < 0:
			direction = Vector2i.RIGHT
		else:
			direction = Vector2i.DOWN
	
	var ratio_1 : float
	var ratio_2 : float
	var v : Vector2i
	match direction:
		Vector2i.UP:
			v = Vector2i.LEFT
		Vector2i.RIGHT:
			v = Vector2i.UP
		Vector2i.DOWN:
			v = Vector2i.RIGHT
		Vector2i.LEFT:
			v = Vector2i.DOWN
	
	ratio_1 = corners_hardness[v - direction]
	ratio_2 = corners_hardness[-v - direction]
	
	match direction:
		Vector2i.UP:
			var v1 : Vector3 = vertex_array[bottom_border[0]] + Vector3(0, height * ratio_2, 0)
			var v2 : Vector3 = vertex_array[bottom_border[resolution*2]] + Vector3(0, height * ratio_1, 0)
			var v3 : Vector3 = vertex_array[wall_border[resolution*2]] + Vector3(0, height * ratio_1,0)
			var plane := Plane(v1, v2, v3)
			for ii in vertex_array.size():
				var vertex : Vector3 = vertex_array[ii]
				vertex_array[ii] = plane.intersects_ray(vertex, Vector3.UP)
		Vector2i.DOWN:
			var v1 : Vector3 = vertex_array[top_border[0]] + Vector3(0, height * ratio_1, 0)
			var v2 : Vector3 = vertex_array[top_border[resolution*2]] + Vector3(0, height * ratio_2, 0)
			var v3 : Vector3 = vertex_array[wall_border[resolution*2]] + Vector3(0, height * ratio_1,0)
			var plane := Plane(v1, v2, v3)
			for ii in vertex_array.size():
				var vertex : Vector3 = vertex_array[ii]
				vertex_array[ii] = plane.intersects_ray(vertex, Vector3.UP)
		Vector2i.RIGHT:
			var v1 : Vector3 = vertex_array[left_border[0]] + Vector3(0, height * ratio_2, 0)
			var v2 : Vector3 = vertex_array[left_border[resolution*2]] + Vector3(0, height * ratio_1, 0)
			var v3 : Vector3 = vertex_array[wall_border[resolution*2]] + Vector3(0, height * ratio_1,0)
			var plane := Plane(v1, v2, v3)
			for ii in vertex_array.size():
				var vertex : Vector3 = vertex_array[ii]
				vertex_array[ii] = plane.intersects_ray(vertex, Vector3.UP)
		Vector2i.LEFT:
			var v1 : Vector3 = vertex_array[right_border[0]] + Vector3(0, height * ratio_1, 0)
			var v2 : Vector3 = vertex_array[right_border[resolution*2]] + Vector3(0, height * ratio_2, 0)
			var v3 : Vector3 = vertex_array[wall_border[resolution*2]] + Vector3(0, height * ratio_1,0)
			var plane := Plane(v1, v2, v3)
			for ii in vertex_array.size():
				var vertex : Vector3 = vertex_array[ii]
				vertex_array[ii] = plane.intersects_ray(vertex, Vector3.UP)

func ceiling_1(corners_hardness : Dictionary[Vector2i, float], height : float):
	var ratio : float
	for corner in corners_hardness:
		if corners_hardness[corner] > 0:
			ratio = corners_hardness[corner]
			break
	
	for ii in vertex_array.size():
		vertex_array[ii] += Vector3(0, height * ratio, 0)

func ceiling_4(corners_hardness : Dictionary[Vector2i, float], height : float):
	vertex_array[bottom_border[0]] += Vector3(0,height * corners_hardness[Vector2i(1,1)],0)
	vertex_array[bottom_border[resolution*2]] += Vector3(0,height * corners_hardness[Vector2i(-1,1)],0)
	vertex_array[top_border[0]] += Vector3(0,height * corners_hardness[Vector2i(1,-1)],0)
	vertex_array[top_border[resolution*2]] += Vector3(0,height * corners_hardness[Vector2i(-1,-1)],0)
	
	var sum : float = 0
	for value in corners_hardness.values():
		sum += value
	var center : float = sum * height / 4
	vertex_array[resolution+1 + (resolution*2+1)*resolution] += Vector3(0, center, 0)
	var c : int = resolution+1 + (resolution*2+1)*resolution
	var bottom_plane := Plane(vertex_array[0], vertex_array[resolution*2], vertex_array[c])
	var left_plane := Plane(vertex_array[resolution*2], vertex_array[vertex_array.size()-1], vertex_array[c])
	var right_plane := Plane(vertex_array[0], vertex_array[c], vertex_array[right_border[resolution*2]])
	var top_plane := Plane(vertex_array[top_border[0]], vertex_array[c], vertex_array[vertex_array.size()-1])
	
	i = 0
	for z in resolution*2+1:
		for x in resolution*2+1:
			if x == z:
				if z < resolution:
					var h := vertex_array[0].y
					vertex_array[i].y = h + (center - h) * z / resolution
				else:
					var h := vertex_array[vertex_array.size()-1].y
					vertex_array[i].y = h + (center - h) * (resolution*2 - z) / resolution
			elif x == resolution*2 - z:
				if z < resolution:
					var h := vertex_array[resolution*2].y
					vertex_array[i].y = h + (center - h) * z / resolution
				else:
					var h := vertex_array[right_border[resolution*2]].y
					vertex_array[i].y = h + (center - h) * (resolution*2 - z) / resolution
			elif x > z:
				if x < resolution*2 - z:
					vertex_array[i] = bottom_plane.intersects_ray(vertex_array[i], Vector3.UP)
				elif x > resolution*2 - z:
					vertex_array[i] = left_plane.intersects_ray(vertex_array[i], Vector3.UP)
			elif x < z:
				if x < resolution*2 - z:
					vertex_array[i] = right_plane.intersects_ray(vertex_array[i], Vector3.UP)
				elif x > resolution*2 - z:
					vertex_array[i] = top_plane.intersects_ray(vertex_array[i], Vector3.UP)
			i +=1

func ceiling_3(corners_hardness : Dictionary[Vector2i, float], height : float,
 neighbors : Dictionary[Vector2i, Cell_mk4]):
	var direction : Vector2i
	for corner in corners_hardness:
		if corners_hardness[corner] < 0:
			direction = corner
	
	var v1 : Vector3
	var v2 : Vector3
	var v3 : Vector3
	
	if direction.x + direction.y != 0:
		v2 = vertex_array[bottom_border[bottom_border.size()-1]]
		v2.y += height * corners_hardness[Vector2i(-1, 1)]
		v3 = vertex_array[top_border[0]]
		v3.y += height * corners_hardness[Vector2i(1, -1)]
		if direction == Vector2i(-1, -1):
			v1 = vertex_array[0]
			v1.y += height * corners_hardness[-direction]
		else:
			v1 = vertex_array[vertex_array.size()-1]
			v1.y += height * corners_hardness[-direction]
	else:
		v2 = vertex_array[0]
		v2.y += height * corners_hardness[Vector2i(1, 1)]
		v3 = vertex_array[vertex_array.size()-1]
		v3.y += height * corners_hardness[Vector2i(-1, -1)]
		if direction == Vector2i(1, -1):
			v1 = vertex_array[bottom_border[bottom_border.size()-1]]
			v1.y += height * corners_hardness[-direction]
		else:
			v1 = vertex_array[right_border[right_border.size()-1]]
			v1.y += height * corners_hardness[-direction]
	
	var plane := Plane(v1,v2,v3)
	
	var temp_vertex : PackedVector3Array = vertex_array.duplicate()
	
	var zone_1 : Array[int] = []
	var zone_2 : Array[int] = []
	var zone_3 : Array[int] = []
	var center_i : int
	match direction.y:
		-1:
			center_i = (resolution*2 + 1) * resolution + resolution
			i = 0
			for z in resolution+1:
				for x in resolution*2+1:
					if direction.x < 0:
						if x < resolution*2 - z:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						else:
							zone_1.append(i)
					if direction.x > 0:
						if x > z:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						else:
							zone_1.append(i)
					i += 1
			i -= resolution*2+1
			for z in resolution+1:
				for x in resolution*2+1 - z:
					if z == 0:
						i += 1
						continue
					if direction.x < 0:
						if x < resolution - z:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						elif x > resolution:
							zone_2.append(i)
						else:
							zone_3.append(i)
					if direction.x > 0:
						if x > resolution:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						elif x < resolution - z:
							zone_2.append(i)
						else:
							zone_3.append(i)
					i += 1
		1:
			center_i = i - ((resolution*2 + 1) * resolution + resolution) - 1
			i = 0
			for z in resolution+1:
				for x in resolution+1 + z:
					if z == resolution:
						i += 1
						continue
					if direction.x < 0:
						if x < z:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						elif x > resolution:
							zone_2.append(i)
						else:
							zone_3.append(i)
					if direction.x > 0:
						if x > resolution:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						elif x - z < 0:
							zone_2.append(i)
						else:
							zone_3.append(i)
					i += 1
			i -= resolution*2+1
			for z in resolution+1:
				for x in resolution*2+1:
					if direction.x < 0:
						if x < resolution + z:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						else:
							zone_1.append(i)
					if direction.x > 0:
						if x > resolution - z:
							vertex_array[i] = plane.intersects_ray(vertex_array[i], Vector3.UP)
						else:
							zone_1.append(i)
					i += 1
	
	vertex_array[center_i] = plane.intersects_ray(vertex_array[center_i], Vector3.UP)
	v3 = vertex_array[center_i]
	
	match direction:
		Vector2i(-1, -1):
			vertex_array[left_border[0]] = plane.intersects_ray(vertex_array[left_border[0]], Vector3.UP)
			vertex_array[top_border[0]] = plane.intersects_ray(vertex_array[top_border[0]], Vector3.UP)
			if neighbors.has(Vector2i(-1, 0)):
				for ii in left_border:
					var neib_index : int = neighbors[Vector2i(-1, 0)].right_border[left_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(-1, 0)].ceil_vertex[neib_index] + Vector3(-size, 0, 0)
			if neighbors.has(Vector2i(0, -1)):
				for ii in top_border:
					var neib_index : int = neighbors[Vector2i(0, -1)].bottom_border[top_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(0, -1)].ceil_vertex[neib_index] + Vector3(0, 0, -size)
		Vector2i(1, -1):
			vertex_array[bottom_border[0]] = plane.intersects_ray(vertex_array[bottom_border[0]], Vector3.UP)
			vertex_array[top_border[top_border.size()-1]] = plane.intersects_ray(vertex_array[top_border[top_border.size()-1]], Vector3.UP)
			vertex_array[right_border[right_border.size()-1]] = plane.intersects_ray(vertex_array[right_border[right_border.size()-1]], Vector3.UP)
			if neighbors.has(Vector2i(1, 0)):
				for ii in right_border:
					var neib_index : int = neighbors[Vector2i(1, 0)].left_border[right_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(1, 0)].ceil_vertex[neib_index] + Vector3(size, 0, 0)
			if neighbors.has(Vector2i(0, -1)):
				for ii in top_border:
					var neib_index : int = neighbors[Vector2i(0, -1)].bottom_border[top_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(0, -1)].ceil_vertex[neib_index] + Vector3(0, 0, -size)
		Vector2i(-1, 1):
			vertex_array[bottom_border[0]] = plane.intersects_ray(vertex_array[bottom_border[0]], Vector3.UP)
			vertex_array[top_border[top_border.size()-1]] = plane.intersects_ray(vertex_array[top_border[top_border.size()-1]], Vector3.UP)
			vertex_array[bottom_border[bottom_border.size()-1]] = plane.intersects_ray(vertex_array[bottom_border[bottom_border.size()-1]], Vector3.UP)
			if neighbors.has(Vector2i(0, 1)):
				for ii in bottom_border:
					var neib_index : int = neighbors[Vector2i(0, 1)].top_border[bottom_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(0, 1)].ceil_vertex[neib_index] + Vector3(0, 0, size)
			if neighbors.has(Vector2i(-1, 0)):
				for ii in left_border:
					var neib_index : int = neighbors[Vector2i(-1, 0)].right_border[left_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(-1, 0)].ceil_vertex[neib_index] + Vector3(-size, 0, 0)
		Vector2i(1, 1):
			vertex_array[left_border[0]] = plane.intersects_ray(vertex_array[left_border[0]], Vector3.UP)
			vertex_array[top_border[0]] = plane.intersects_ray(vertex_array[top_border[0]], Vector3.UP)
			vertex_array[right_border[0]] = plane.intersects_ray(vertex_array[right_border[0]], Vector3.UP)
			vertex_array[bottom_border[0]] = plane.intersects_ray(vertex_array[bottom_border[0]], Vector3.UP)
			if neighbors.has(Vector2i(0, 1)):
				for ii in bottom_border:
					var neib_index : int = neighbors[Vector2i(0, 1)].top_border[bottom_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(0, 1)].ceil_vertex[neib_index] + Vector3(0, 0, size)
			if neighbors.has(Vector2i(1, 0)):
				for ii in right_border:
					var neib_index : int = neighbors[Vector2i(1, 0)].left_border[right_border.find(ii)]
					vertex_array[ii] = neighbors[Vector2i(1, 0)].ceil_vertex[neib_index] + Vector3(size, 0, 0)
	
	match direction:
		Vector2i(-1, -1):
			v1 = vertex_array[bottom_border[bottom_border.size()-1]]
			v2 = vertex_array[left_border[left_border.size()-1]]
		Vector2i(1, -1):
			v1 = vertex_array[bottom_border[0]]
			v2 = vertex_array[right_border[right_border.size()-1]]
		Vector2i(-1, 1):
			v1 = vertex_array[top_border[top_border.size()-1]]
			v2 = vertex_array[left_border[0]]
		Vector2i(1, 1):
			v1 = vertex_array[top_border[0]]
			v2 = vertex_array[right_border[0]]
	plane = Plane(v1, v2, v3)
	for ii in zone_1:
		var temp = plane.intersects_ray(temp_vertex[ii], Vector3.UP)
		vertex_array[ii] = temp if temp != null else vertex_array[ii]
	
	match direction:
		Vector2i(-1, -1):
			v1 = vertex_array[top_border[top_border.size()-1]]
		Vector2i(1, -1):
			v1 = vertex_array[top_border[0]]
		Vector2i(-1, 1):
			v1 = vertex_array[bottom_border[bottom_border.size()-1]]
		Vector2i(1, 1):
			v1 = vertex_array[bottom_border[0]]
	if direction == Vector2i(1,1) and v1.y == 0:
		v1 = plane.intersects_ray(temp_vertex[0], Vector3.UP)
	plane = Plane(v1, v2, v3)
	for ii in zone_2:
		var temp = plane.intersects_ray(temp_vertex[ii], Vector3.UP)
		vertex_array[ii] = temp if temp != null else vertex_array[ii]
	
	match direction:
		Vector2i(-1, -1):
			v2 = vertex_array[top_border[0]]
		Vector2i(1, -1):
			v2 = vertex_array[top_border[top_border.size()-1]]
		Vector2i(-1, 1):
			v2 = vertex_array[bottom_border[0]]
		Vector2i(1, 1):
			v2 = vertex_array[bottom_border[bottom_border.size()-1]]
	plane = Plane(v1, v2, v3)
	for ii in zone_3:
		var temp = plane.intersects_ray(temp_vertex[ii], Vector3.UP)
		vertex_array[ii] = temp if temp != null else vertex_array[ii]

func ceiling_2_mirror(corners_hardness : Dictionary[Vector2i, float], height : float):
	var direction : bool = false
	var ratio_1 : float
	var ratio_2 : float
	if corners_hardness[Vector2i(-1, -1)] < 0:
		direction = true
		ratio_1 = corners_hardness[Vector2i(-1, 1)]
		ratio_2 = corners_hardness[Vector2i(1, -1)]
	else:
		ratio_1 = corners_hardness[Vector2i(1, 1)]
		ratio_2 = corners_hardness[Vector2i(-1, -1)]
	
	var zone : Array[int] = []
	i = 0
	for z in resolution+1 :
		for x in resolution+1 + z:
			if direction:
				if x >= z*2:
					vertex_array[i] += Vector3(0, height * ratio_1, 0)
				else:
					zone.append(i)
			else:
				if x <= resolution - z:
					vertex_array[i] += Vector3(0, height * ratio_1, 0)
				else:
					zone.append(i)
			i += 1
	i -= resolution*2+1
	for z in resolution+1:
		for x in resolution*2+1 - z:
			if z == 0 and !direction and x != resolution*2:
				i += 1
				continue
			if direction:
				if x <= z:
					vertex_array[i] += Vector3(0, height * ratio_2, 0)
				elif !zone.has(i):
					zone.append(i)
			else:
				if x >= (resolution - z)*2:
					vertex_array[i] += Vector3(0, height * ratio_2, 0)
				elif !zone.has(i):
					zone.append(i)
			i += 1
	
	var v1 : Vector3
	var v2 : Vector3
	var v3 : Vector3
	if direction:
		v1 = vertex_array[bottom_border[0]]
		v2 = vertex_array[left_border[left_border.size()-1]]
		v3 = vertex_array[right_border[0]]
	else:
		v1 = vertex_array[bottom_border[bottom_border.size()-1]]
		v2 = vertex_array[left_border[0]]
		v3 = vertex_array[top_border[0]]
	
	var plane := Plane(v1, v2, v3)
	for ii in zone:
		vertex_array[ii] = plane.intersects_ray(vertex_array[ii], Vector3.UP)

#endregion

#region wall

func make_wall_mesh(floor_vertex : PackedVector3Array, _wall_border : Array[int],
 _resolution : int, ceil_vertex : PackedVector3Array) -> ArrayMesh:
	var array_mesh := ArrayMesh.new()
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	surface_array[Mesh.ARRAY_INDEX] = PackedInt32Array()
	surface_array[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	
	vertex_array = surface_array[Mesh.ARRAY_VERTEX]
	index_array = surface_array[Mesh.ARRAY_INDEX]
	texture_uv_array = surface_array[Mesh.ARRAY_TEX_UV]
	
	resolution = _resolution
	
	i = 0
	for z in _resolution*2 +1:
		for x in _wall_border.size():
			var vertex : Vector3 = floor_vertex[_wall_border[x]]
			vertex.y = floor_vertex[_wall_border[x]].y + \
			(ceil_vertex[_wall_border[x]].y - floor_vertex[_wall_border[x]].y) * z / (resolution*2)
			vertex_array.append(vertex)
			texture_uv_array.append(Vector2(1.0 - (x as float) / (_wall_border.size() - 1),
			 1.0 - (z as float) / (resolution*2)))
			if x == _wall_border.size() - 1 or z == resolution*2:
				i += 1
				continue
			var index : Array[int] = []
			index.append_array([i, i+1, i+_wall_border.size()])
			index.append_array([i+1, i+1+_wall_border.size(), i+_wall_border.size()])
			index_array.append_array(index)
			i += 1
	
	add_noise(_wall_border.size())
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(array_mesh, 0)
	array_mesh = normalize(mdt, array_mesh)
	return array_mesh

func add_noise(length : int):
	i = 0
	var noise := FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 1
	
	var v1 := Vector2(vertex_array[0].x, vertex_array[0].z)
	var v2 := Vector2(vertex_array[1].x, vertex_array[1].z)
	var normal : Vector2 = (v1 - v2).orthogonal().normalized()
	
	for z in resolution*2 +1:
		for x in length:
			if z == 0 or z == resolution*2 or x == 0 or x == length-1:
				i += 1
				continue
			var vertex : Vector3 = vertex_array[i]
			var d : Vector2 = noise.get_noise_3dv(vertex) * normal * 0.1
			vertex.x += d.x
			vertex.z += d.y
			vertex_array[i] = vertex
			i += 1

#endregion

#region noise

var floor_elevation : Dictionary[int, float] = {}
func change_floor_elevation(mesh : ArrayMesh, noise : FastNoiseLite, 
height : float, node_position : Vector3,
curve : Curve = null, zone_center : Vector3 = Vector3.ZERO, zone_length := 0.0) -> ArrayMesh:
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(mesh, 0)
	
	var noise_s := FastNoiseLite.new()
	noise_s.frequency = 1
	noise_s.seed = randi()
	
	for ii in mdt.get_vertex_count():
		var vertex : Vector3 = mdt.get_vertex(ii)
		var y : float = noise.get_noise_2d(node_position.x + vertex.x, 
		node_position.z + vertex.z) * height
		
		if zone_center != Vector3.ZERO:
			var dist : float = (node_position + vertex - zone_center).length()
			if dist < zone_length:
				var modulation : float = curve.sample(dist / zone_length)
				y *= modulation
		
		if !right_border.has(ii) and !left_border.has(ii) and !top_border.has(ii) and !bottom_border.has(ii):
			y += noise_s.get_noise_2d(vertex.x, vertex.z) * 0.15
		vertex.y += y
		floor_elevation[ii] = y
		mdt.set_vertex(ii, vertex)
	
	mesh = normalize(mdt, mesh)
	return mesh

func change_ceil_elevation(mesh : ArrayMesh) -> ArrayMesh:
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(mesh, 0)
	
	for ii in mdt.get_vertex_count():
		var vertex : Vector3 = mdt.get_vertex(ii)
		vertex.y += floor_elevation[ii]
		mdt.set_vertex(ii, vertex)
	
	mesh = normalize(mdt, mesh)
	return mesh

#endregion

func get_mesh_vertex(mesh : ArrayMesh) -> PackedVector3Array:
	var surface_array := []
	surface_array.resize(Mesh.ARRAY_MAX)
	surface_array = mesh.surface_get_arrays(0)
	return surface_array[Mesh.ARRAY_VERTEX]

func editor_mesh_move(mesh : ArrayMesh, pos : Vector2) -> ArrayMesh:
	var mdt := MeshDataTool.new()
	mdt.create_from_surface(mesh, 0)
	
	for ii in mdt.get_vertex_count():
		mdt.set_vertex(ii, mdt.get_vertex(ii) + Vector3(pos.x, pos.y, 0))
	
	mesh = normalize(mdt, mesh)
	return mesh



#
