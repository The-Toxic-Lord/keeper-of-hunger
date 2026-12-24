@tool extends Item_scene


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	while ObjectLink.map_manager == null:
		await get_tree().physics_frame
	load_map()

@onready var plane: MeshInstance3D = $Plane
func load_map():
	while ObjectLink.map_manager.map_viewport == null:
		await get_tree().physics_frame
	var mat : ShaderMaterial = plane.mesh.surface_get_material(0)
	var text : ViewportTexture = ObjectLink.map_manager.map_viewport.get_texture()
	mat.set_shader_parameter("texture_albedo", text)
	mat.set_shader_parameter("texture_emission", text)

func drop():
	super()
	var mat : ShaderMaterial = plane.mesh.surface_get_material(0)
	mat.set_shader_parameter("emission_energy", 0.0)

func pick_up():
	super()
	var mat : ShaderMaterial = plane.mesh.surface_get_material(0)
	mat.set_shader_parameter("emission_energy", 1.0)








#
