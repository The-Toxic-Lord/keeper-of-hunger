extends Node3D

class_name Cable


var cable_material_path := "uid://bfxfhj5bqsel1"
var shader : ShaderMaterial
func _ready() -> void:
	var mesh_inst : MeshInstance3D = get_child(0)
	shader = load(cable_material_path).duplicate(true)
	mesh_inst.material_override = shader

func set_cable_param(wind : Vector2 = Vector2.ZERO, deform := 0.0):
	shader.set_shader_parameter("power", deform)
	shader.set_shader_parameter("wind", wind)





#
