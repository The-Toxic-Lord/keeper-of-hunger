extends StaticBody3D

class_name Labyrinth_Wall

var vertex_array : PackedVector3Array
var resolution : int
func make_wall(_mesh : ArrayMesh):
	%wall_mesh.mesh = _mesh
	%wall_collision.shape = %wall_mesh.mesh.create_trimesh_shape()

func draw(collision_point : Vector3):
	await set_mesh()
	var point_uv_position : Vector2 = find_uv_coord(find_face(collision_point - global_position), collision_point - global_position)
	var mater : StandardMaterial3D = %wall_mesh.get_surface_override_material(0).duplicate(true)
	var image_add : Image = load("uid://o8th7pgv374x").get_image()
	var image_base : Image = mater.albedo_texture.get_image()
	var image_add_rect : Rect2i = image_add.get_used_rect()
	var image_base_rect : Rect2i = image_base.get_used_rect()
	@warning_ignore("integer_division", "narrowing_conversion")
	image_add_rect.position = Vector2i(point_uv_position.x * image_base_rect.size.x - image_add_rect.size.x / 2,
	point_uv_position.y * image_base_rect.size.y - image_add_rect.size.y / 2)
	var iter := 100
	while !image_base_rect.encloses(image_add_rect) and iter != 0:
		iter -= 1
		var intersection := image_base_rect.intersection(image_add_rect)
		if intersection.size.x < image_add_rect.size.x:
			if image_add_rect.position.x > 0:
				image_add_rect.position.x -= 1
			else:
				image_add_rect.position.x += 1
		if intersection.size.y < image_add_rect.size.y:
			if image_add_rect.position.y > 0:
				image_add_rect.position.y -= 1
			else:
				image_add_rect.position.y += 1
	if image_base.is_compressed():
		image_base.decompress()
	if image_add.is_compressed():
		image_add.decompress()
	image_base.blend_rect(image_add, image_add.get_used_rect(), image_add_rect.position)
	mater.albedo_texture = ImageTexture.create_from_image(image_base)
	mater.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	%wall_mesh.set_surface_override_material(0, mater)

#region get uv vector

#https://tmptesting.godotforums.randommomentania.com/d/30491-how-to-translate-a-world-coordinate-to-uv-coordinate

var meshtool : MeshDataTool
var transform_vertex_to_global := true
@onready var mesh_instance : MeshInstance3D = %wall_mesh
var mesh

func set_mesh():
	mesh = mesh_instance.mesh
	meshtool = MeshDataTool.new()
	meshtool.create_from_surface(mesh, 0)


func find_face(point_position : Vector3):
	var min_lenght : float = 999
	var min_id : int = 0
	for i in meshtool.get_vertex_count():
		var vert : Vector3 = meshtool.get_vertex(i)
		var length : float = (point_position - vert).length()
		if length < min_lenght:
			min_id = i
			min_lenght = length
	
	var temp_faces : PackedInt32Array = meshtool.get_vertex_faces(min_id)
	var min_lenght_2 : float = 999
	var min_id_2 : int = 0
	for face in temp_faces:
		var vert_id_array : Array[int] = []
		for i in 3:
			vert_id_array.append(meshtool.get_face_vertex(face, i))
		for i in vert_id_array:
			if i != min_id:
				var vertex : Vector3 = meshtool.get_vertex(i)
				var length : float = (point_position - vertex).length()
				if length < min_lenght_2:
					min_id_2 = i
					min_lenght_2 = length
	
	var face_id : int = 0
	var faces : Array[int] = []
	for face in meshtool.get_vertex_faces(min_id_2):
		if temp_faces.has(face):
			faces.append(face)
	
	if faces.size() == 1:
		return faces[0]
	
	var min_lenght_3 : float = 999
	for face in faces:
		var vert_id_array : Array[int] = []
		for i in 3:
			vert_id_array.append(meshtool.get_face_vertex(face, i))
		for i in vert_id_array:
			if i != min_id and i != min_id_2:
				var vertex : Vector3 = meshtool.get_vertex(i)
				var length : float = (point_position - vertex).length()
				if length < min_lenght_3:
					face_id = face
					min_lenght_3 = length
	return face_id

func find_uv_coord(face : int, point : Vector3):
	var v1 = meshtool.get_vertex(meshtool.get_face_vertex(face, 0))
	var v2 = meshtool.get_vertex(meshtool.get_face_vertex(face, 1))
	var v3 = meshtool.get_vertex(meshtool.get_face_vertex(face, 2))
	
	var bc = Geometry3D.get_triangle_barycentric_coords(point, v1, v2, v3)
	var uv1 = meshtool.get_vertex_uv(meshtool.get_face_vertex(face, 0))
	var uv2 = meshtool.get_vertex_uv(meshtool.get_face_vertex(face, 1))
	var uv3 = meshtool.get_vertex_uv(meshtool.get_face_vertex(face, 2))
	return (uv1 * bc.x) + (uv2 * bc.y) + (uv3 * bc.z)

#endregion
