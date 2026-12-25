extends Node3D

class_name Pole

@export var excluded := false

@export var spot_light : SpotLight3D
@export var cable_connector : Node3D
@export var collision : CollisionShape3D
var light_material : StandardMaterial3D

func _ready() -> void:
	if spot_light:
		light_material = %Light.material_override

func turn_on():
	if !spot_light:
		return
	spot_light.show()
	light_material.emission_energy_multiplier = 2.0

func turn_off():
	if !spot_light:
		return
	spot_light.hide()
	light_material.emission_energy_multiplier = 0.0

func get_collision() -> CollisionShape3D:
	return collision



#
