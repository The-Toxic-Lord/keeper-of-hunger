extends Node

class_name Weather_manager

var cables : Array[Cable] = []


func get_objects_links():
	for child in %Pole_holder.get_children():
		if child is Cable:
			cables.append(child)

@export var cable_param_sets : Dictionary[String, Dictionary] = {}
func set_cables_sway(_set_name : String):
	var wind : Vector2 = cable_param_sets[_set_name]["wind"]
	var deform : float = cable_param_sets[_set_name]["deform"]
	for cable in cables:
		cable.set_cable_param(wind, deform)













#
