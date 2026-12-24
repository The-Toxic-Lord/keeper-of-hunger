extends StaticBody3D

class_name Labyrinth_Wall

var vertex_array : PackedVector3Array
var resolution : int
func make_wall(_mesh : ArrayMesh, wall, floor_vert):
	%wall_mesh.mesh = _mesh
	%wall_collision.shape = %wall_mesh.mesh.create_trimesh_shape()
	
	var v1 = floor_vert[wall[0]]
	var v2 = floor_vert[wall.back()]
	decal_pos = v1 + (v2 - v1) * 0.5
	dir = -Vector2(floor_vert[wall[0]].x, floor_vert[wall[0]].z) +\
	Vector2(floor_vert[wall.back()].x, floor_vert[wall.back()].z)
	dec_l = dir.length()
	dir = dir.rotated(deg_to_rad(90))
	dir = -dir.normalized()
	
	var ab = _mesh.get_aabb()
	dec_h = ab.size.y
	
	plane = Plane(Vector3(dir.x, 0.0, dir.y))

var dir : Vector2
var decal : Decal
var dec_l : float
var dec_h : float
var decal_pos : Vector3
var canvas : DrawableTexture2D
var spray_texture : Texture2D
var plane : Plane

var query : PhysicsShapeQueryParameters3D
var rid : RID

func spawn_decal(collision_point : Vector3):
	if decal:
		decal.queue_free()
	decal = Decal.new()
	add_child(decal)
	decal.size.x = dec_l
	decal.size.z = dec_h
	decal.size.y = 0.2
	decal.global_position = collision_point
	decal.look_at(collision_point - Vector3(dir.x , 0.0, dir.y), Vector3.UP)
	decal.rotate_object_local(Vector3.RIGHT, PI / 2.0)
	var pos : Vector3 = decal_pos
	decal.position = pos
	decal.position.y = decal.size.z * 0.5
	
	canvas = DrawableTexture2D.new()
	var h : float = dec_h / 2.0
	var l : float = dec_l / 2.0
	
	canvas.setup(roundi(1024.0 * l), roundi(1024.0 * h), DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color(0.678, 0.0, 0.184, 0.0))
	decal.texture_albedo = canvas
	
	#var area := Area3D.new()
	#var shape := BoxShape3D.new()
	#shape.size = decal.size
	#add_child(area)
	#area.shape = shape
	#area.transform = decal.transform

func draw_spray(collision_point : Vector3):
	if decal == null:
		await spawn_decal(collision_point)
		await set_mesh()
		spray_texture = load("uid://bptcfvtcmwuwg")
		await get_tree().process_frame
	
	var point : Vector3 = plane.project(collision_point - global_position)
	var angle : float = Vector2.DOWN.angle_to(dir)
	point = point.rotated(Vector3.UP, angle)
	
	var s := canvas.get_size()
	var spr_size : Vector2i = spray_texture.get_size()
	
	var hor : int = roundi((dec_l * 0.5 + point.x) / dec_l * s.x)
	var vert : int = roundi((dec_h - point.y) / dec_h * s.y)
	
	@warning_ignore("narrowing_conversion")
	var pos : Vector2i = Vector2i(hor, vert) - Vector2i(spr_size * 0.5)
	canvas.blit_rect(Rect2i(pos, spr_size), spray_texture)
	
	
	#var space_state := get_world_3d().get_direct_space_state()
	#print(space_state)
	#space_state.intersect_point()

func draw_decal(texture : Texture2D):
	if decal == null:
		await spawn_decal(global_position + decal_pos)
		await set_mesh()
		spray_texture = load("uid://bptcfvtcmwuwg")
		await get_tree().process_frame
	
	var canv_size := canvas.get_size()
	var text_size := texture.get_size()
	canvas.blit_rect(Rect2(canv_size/2 - text_size/2, text_size), texture)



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

func get_overlay_mat() -> ShaderMaterial:
	return %wall_mesh.material_overlay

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
