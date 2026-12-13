extends Node3D

class_name Cable

@export var x_alligned := true

var cable_material_path := "uid://bfxfhj5bqsel1"
var shader : ShaderMaterial
func _ready() -> void:
	var mesh_inst : MeshInstance3D = get_child(0)
	shader = load(cable_material_path).duplicate(true)
	shader.set_shader_parameter("Time_shift", randf_range(0, PI))
	mesh_inst.material_override = shader

func set_cable_param(wind : Vector2 = Vector2.ZERO, deform := 0.0):
	if !x_alligned:
		wind.x *= -1
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(shader, "shader_parameter/power", deform, 2.0)
	tween.tween_property(shader, "shader_parameter/wind", wind, 2.0)





#
