@tool extends MeshInstance3D

class_name snow_layer

@export_tool_button("extract") var bt = extract

func extract():
	print(mesh.get_aabb())
	return
	@warning_ignore("unreachable_code")
	for surf_i in mesh.get_surface_count():
		if surf_i != 1:
			continue
		print(surf_i)
		var mdt := MeshDataTool.new()
		mdt.create_from_surface(mesh, surf_i)
		for i in mdt.get_vertex_count():
			print(mdt.get_vertex(i))
		print()

func _ready() -> void:
	var mat : ShaderMaterial = material_overlay
	var noise : NoiseTexture2D = mat.get_shader_parameter("noise")
	var fast_noise : FastNoiseLite = noise.noise
	fast_noise.seed = randi()
	noise.noise = fast_noise
	mat.set_shader_parameter("noise", noise)
