extends Node3D

class_name Pole

@export var light : OmniLight3D
@export var spot_light : SpotLight3D
var light_material : StandardMaterial3D

func _ready() -> void:
	light_material = %Light.material_override

func turn_on():
	light.show()
	spot_light.show()
	light_material.emission_energy_multiplier = 2.0

func turn_off():
	light.hide()
	spot_light.hide()
	light_material.emission_energy_multiplier = 0.0





#
