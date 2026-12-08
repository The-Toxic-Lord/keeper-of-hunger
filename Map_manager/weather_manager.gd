extends Node

class_name Weather_manager

var cables : Array[Cable] = []
var snow : GPUParticles3D

func get_objects_links():
	for child in %Cables.get_children():
		if child is Cable:
			cables.append(child)
	snow = %Snow

@export var cable_param_sets : Dictionary[String, Dictionary] = {}
func set_cables_sway(_set_name : String):
	var wind : Vector2 = cable_param_sets[_set_name]["wind"]
	var deform : float = cable_param_sets[_set_name]["deform"]
	for cable in cables:
		cable.set_cable_param(wind, deform)

@export var snow_str : Dictionary[String, int] = {}
func set_snow(_set_name : String):
	var tween := create_tween()
	tween.tween_property(snow, "amount", snow_str[_set_name], 5.0)

func set_set(_set_name : String):
	set_cables_sway(_set_name)
	set_snow(_set_name)









#
